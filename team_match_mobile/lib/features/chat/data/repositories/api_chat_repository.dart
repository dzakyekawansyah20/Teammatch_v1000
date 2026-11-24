import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/models/conversation.dart';
import '../../domain/models/message.dart';
import '../../domain/repositories/chat_repository.dart';

class ApiChatRepository implements ChatRepository {
  final Set<String> _pinnedConversationIds = <String>{};
  final Set<String> _deletedConversationIds = <String>{};
  final Map<String, Conversation> _conversationCache = <String, Conversation>{};

  @override
  Future<List<Conversation>> getConversations(String studentId) async {
    final cleanId = studentId.replaceAll(RegExp(r'[^0-9]'), '');
    final effectiveId = cleanId.isNotEmpty ? cleanId : studentId;

    try {
      final response = await ApiService.get('/chat/conversations/$effectiveId');

      if (response['success'] == true && response['data'] is List) {
        final list = (response['data'] as List).map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          final conv = Conversation.fromJson(map);
          _conversationCache[conv.id] = conv;
          return conv.copyWith(
            isPinned: _pinnedConversationIds.contains(conv.id),
          );
        }).where((conv) => !_deletedConversationIds.contains(conv.id)).toList();

        list.sort((a, b) {
          if (a.isPinned != b.isPinned) {
            return a.isPinned ? -1 : 1;
          }
          return b.updatedAt.compareTo(a.updatedAt);
        });

        return list;
      }
    } catch (_) {
      // Fallback lokal / seed jika server tidak terjangkau (misal saat offline atau widget test)
      try {
        final seedList = MockSeedData.seedConversations
            .where((c) =>
                c.participantIds.contains(studentId) ||
                (cleanId.isNotEmpty &&
                    c.participantIds
                        .map((p) => p.replaceAll(RegExp(r'[^0-9]'), ''))
                        .contains(cleanId)))
            .map((c) {
              _conversationCache[c.id] = c;
              return c.copyWith(
                isPinned: _pinnedConversationIds.contains(c.id),
              );
            })
            .where((c) => !_deletedConversationIds.contains(c.id))
            .toList();

        if (seedList.isNotEmpty) {
          seedList.sort((a, b) {
            if (a.isPinned != b.isPinned) {
              return a.isPinned ? -1 : 1;
            }
            return b.updatedAt.compareTo(a.updatedAt);
          });
          return seedList;
        }
      } catch (_) {}
    }

    return [];
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    final ids = _extractParticipantIds(conversationId);
    if (ids.length < 2) {
      return [];
    }

    final id1 = ids[0].replaceAll(RegExp(r'[^0-9]'), '');
    final id2 = ids[1].replaceAll(RegExp(r'[^0-9]'), '');
    final p1 = id1.isNotEmpty ? id1 : ids[0];
    final p2 = id2.isNotEmpty ? id2 : ids[1];

    try {
      final response = await ApiService.get('/chat/$p1/$p2');

      if (response['success'] == true && response['data'] is List) {
        final list = (response['data'] as List).map((item) {
          return Message.fromApiJson(
            Map<String, dynamic>.from(item as Map),
            conversationId: conversationId,
          );
        }).toList();

        list.sort((a, b) => a.sentAt.compareTo(b.sentAt));
        return list;
      }
    } catch (_) {
      // Fallback lokal jika ada di seed
      try {
        final messages = MockSeedData.seedMessages
            .where((m) => m.conversationId == conversationId)
            .toList();
        if (messages.isNotEmpty) {
          messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
          return messages;
        }
      } catch (_) {}
    }

    return [];
  }

  @override
  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    required String body,
  }) async {
    final cleanBody = body.trim();
    if (cleanBody.isEmpty) {
      throw const ValidationException('Pesan tidak boleh kosong');
    }

    final cachedConv = _conversationCache[conversationId];
    final participants = (cachedConv != null && cachedConv.participantIds.length >= 2)
        ? cachedConv.participantIds
        : _extractParticipantIds(conversationId);

    String receiverId = '';
    final cleanSender = senderId.replaceAll(RegExp(r'[^0-9]'), '');

    if (participants.length >= 2) {
      receiverId = participants.firstWhere(
        (p) =>
            p != senderId &&
            p.replaceAll(RegExp(r'[^0-9]'), '') != cleanSender,
        orElse: () =>
            (participants[0].replaceAll(RegExp(r'[^0-9]'), '') == cleanSender)
                ? participants[1]
                : participants[0],
      );
    } else {
      throw const ValidationException('Percakapan tidak valid');
    }

    final senderInt = int.tryParse(cleanSender.isNotEmpty ? cleanSender : senderId);
    final cleanReceiver = receiverId.replaceAll(RegExp(r'[^0-9]'), '');
    final receiverInt = int.tryParse(cleanReceiver.isNotEmpty ? cleanReceiver : receiverId);

    if (senderInt == null || receiverInt == null) {
      throw const ValidationException('ID pengirim atau penerima tidak valid');
    }

    final response = await ApiService.post('/chat', {
      'pengirim_id': senderInt,
      'penerima_id': receiverInt,
      'pesan': cleanBody,
    });

    if (response['success'] != true || response['data'] == null) {
      throw Exception(response['message'] ?? 'Gagal mengirim pesan');
    }

    final data = Map<String, dynamic>.from(response['data'] as Map);
    final message = Message.fromApiJson(data, conversationId: conversationId);

    // Update timestamp di cache percakapan
    if (cachedConv != null) {
      _conversationCache[conversationId] = cachedConv.copyWith(
        lastMessage: message,
        updatedAt: message.sentAt,
      );
    }

    return message;
  }

  @override
  Future<Conversation> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  }) async {
    final cInt = int.tryParse(currentUserId.replaceAll(RegExp(r'[^0-9]'), ''));
    final oInt = int.tryParse(otherUserId.replaceAll(RegExp(r'[^0-9]'), ''));
    final convId = (cInt != null && oInt != null)
        ? (cInt < oInt ? '$cInt-$oInt' : '$oInt-$cInt')
        : '$currentUserId-$otherUserId';

    try {
      final conversations = await getConversations(currentUserId);
      for (final conv in conversations) {
        final pClean = conv.participantIds
            .map((p) => p.replaceAll(RegExp(r'[^0-9]'), ''))
            .toList();
        final cClean = currentUserId.replaceAll(RegExp(r'[^0-9]'), '');
        final oClean = otherUserId.replaceAll(RegExp(r'[^0-9]'), '');
        if ((conv.participantIds.contains(currentUserId) || pClean.contains(cClean)) &&
            (conv.participantIds.contains(otherUserId) || pClean.contains(oClean))) {
          _conversationCache[conv.id] = conv;
          return conv;
        }
      }
    } catch (_) {}

    List<Message> messages = [];
    try {
      messages = await getMessages(convId);
    } catch (_) {}

    final lastMsg = messages.isNotEmpty ? messages.last : null;

    final conv = Conversation(
      id: convId,
      participantIds: [currentUserId, otherUserId],
      lastMessage: lastMsg,
      updatedAt: lastMsg?.sentAt ?? DateTime.now(),
      isPinned: _pinnedConversationIds.contains(convId),
    );
    _conversationCache[convId] = conv;
    return conv;
  }

  @override
  Future<void> togglePinConversation(String conversationId) async {
    if (_pinnedConversationIds.contains(conversationId)) {
      _pinnedConversationIds.remove(conversationId);
    } else {
      _pinnedConversationIds.add(conversationId);
    }
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    _deletedConversationIds.add(conversationId);
  }

  @override
  Future<void> deleteMessage(String messageId, {String? currentUserId}) async {
    final cleanId = messageId.replaceAll(RegExp(r'[^0-9]'), '');
    final cleanUser = currentUserId?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';

    try {
      final response = await ApiService.post('/chat/message/$cleanId/delete', {
        if (cleanUser.isNotEmpty) 'user_id': int.tryParse(cleanUser),
      });

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Gagal menghapus pesan');
      }
    } catch (e) {
      // Offline fallback: hapus dari MockSeedData jika ada
      try {
        MockSeedData.seedMessages.removeWhere((m) => m.id == messageId);
      } catch (_) {}
      if (e is! Exception) {
        throw Exception(e.toString());
      }
      rethrow;
    }
  }

  @override
  Future<void> markConversationAsRead(
    String conversationId, {
    String? currentUserId,
    String? partnerId,
  }) async {
    String senderId = partnerId ?? '';
    String receiverId = currentUserId ?? '';

    if (senderId.isEmpty || receiverId.isEmpty) {
      final cachedConv = _conversationCache[conversationId];
      final parts = (cachedConv != null && cachedConv.participantIds.length >= 2)
          ? cachedConv.participantIds
          : _extractParticipantIds(conversationId);
      if (parts.length >= 2) {
        if (receiverId.isNotEmpty) {
          final cleanReceiver = receiverId.replaceAll(RegExp(r'[^0-9]'), '');
          senderId = parts.firstWhere(
            (p) =>
                p != receiverId &&
                p.replaceAll(RegExp(r'[^0-9]'), '') != cleanReceiver,
            orElse: () => parts[0],
          );
        } else if (senderId.isNotEmpty) {
          final cleanSender = senderId.replaceAll(RegExp(r'[^0-9]'), '');
          receiverId = parts.firstWhere(
            (p) =>
                p != senderId &&
                p.replaceAll(RegExp(r'[^0-9]'), '') != cleanSender,
            orElse: () => parts[1],
          );
        }
      }
    }

    final senderInt = int.tryParse(senderId.replaceAll(RegExp(r'[^0-9]'), ''));
    final receiverInt = int.tryParse(receiverId.replaceAll(RegExp(r'[^0-9]'), ''));

    if (senderInt != null && receiverInt != null) {
      try {
        await ApiService.post('/chat/read', {
          'pengirim_id': senderInt,
          'penerima_id': receiverInt,
        });
      } catch (_) {}
    }
  }

  List<String> _extractParticipantIds(String conversationId) {
    if (_conversationCache.containsKey(conversationId)) {
      final cached = _conversationCache[conversationId]!;
      if (cached.participantIds.length >= 2) {
        return cached.participantIds;
      }
    }
    final clean = conversationId.replaceFirst('conv-', '');
    final parts = clean.split('-');
    return parts;
  }
}

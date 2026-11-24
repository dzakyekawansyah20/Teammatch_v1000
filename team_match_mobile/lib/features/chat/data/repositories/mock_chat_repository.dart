import 'dart:async';
import 'package:uuid/uuid.dart';
import '../../../../core/data/mock_seed_data.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/models/conversation.dart';
import '../../domain/models/message.dart';
import '../../domain/repositories/chat_repository.dart';

class MockChatRepository implements ChatRepository {
  final List<Conversation> _conversations;
  final List<Message> _messages;
  final _uuid = const Uuid();

  MockChatRepository({
    List<Conversation>? initialConversations,
    List<Message>? initialMessages,
  }) : _conversations =
           initialConversations ?? List.from(MockSeedData.seedConversations),
       _messages = initialMessages ?? List.from(MockSeedData.seedMessages);

  List<Conversation> get currentConversations =>
      List.unmodifiable(_conversations);
  List<Message> get currentMessages => List.unmodifiable(_messages);

  @override
  Future<List<Conversation>> getConversations(String studentId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _conversations
        .where((c) => c.participantIds.contains(studentId))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<List<Message>> getMessages(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 150));
    return _messages.where((m) => m.conversationId == conversationId).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  @override
  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    required String body,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final cleanBody = body.trim();
    if (cleanBody.isEmpty) {
      throw const ValidationException('Pesan tidak boleh kosong');
    }

    final message = Message(
      id: 'msg-${_uuid.v4().substring(0, 8)}',
      conversationId: conversationId,
      senderId: senderId,
      body: cleanBody,
      sentAt: DateTime.now(),
      localStatus: MessageStatus.sent,
    );
    _messages.add(message);

    // Update conversation lastMessage
    final convIndex = _conversations.indexWhere((c) => c.id == conversationId);
    if (convIndex != -1) {
      _conversations[convIndex] = _conversations[convIndex].copyWith(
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
    await Future.delayed(const Duration(milliseconds: 150));

    // Cari conversation 1-on-1 yang sudah ada
    for (final conv in _conversations) {
      if (!conv.isGroup &&
          conv.participantIds.contains(currentUserId) &&
          conv.participantIds.contains(otherUserId)) {
        return conv;
      }
    }

    // Buat percakapan baru jika belum ada
    final newConv = Conversation(
      id: 'conv-${_uuid.v4().substring(0, 8)}',
      participantIds: [currentUserId, otherUserId],
      lastMessage: null,
      updatedAt: DateTime.now(),
    );
    _conversations.insert(0, newConv);
    return newConv;
  }

  @override
  Future<void> togglePinConversation(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      final current = _conversations[index];
      _conversations[index] = current.copyWith(isPinned: !current.isPinned);
    }
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _conversations.removeWhere((c) => c.id == conversationId);
    _messages.removeWhere((m) => m.conversationId == conversationId);
  }

  @override
  Future<void> deleteMessage(String messageId, {String? currentUserId}) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final msgIndex = _messages.indexWhere((m) => m.id == messageId);
    if (msgIndex != -1) {
      final msg = _messages[msgIndex];
      if (currentUserId != null && msg.senderId != currentUserId) {
        throw Exception('Tidak memiliki izin untuk menghapus pesan ini');
      }
      _messages.removeAt(msgIndex);
    }
  }

  @override
  Future<void> markConversationAsRead(
    String conversationId, {
    String? currentUserId,
    String? partnerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index != -1) {
      _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
    }
  }
}

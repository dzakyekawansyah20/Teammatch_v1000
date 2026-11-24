import 'package:flutter/foundation.dart';
import '../../domain/models/conversation.dart';
import '../../domain/models/message.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepository _chatRepository;

  List<Conversation> _conversations = [];
  Conversation? _activeConversation;
  List<Message> _activeMessages = [];
  bool _isLoading = false;
  bool _isDeleting = false;
  String? _errorMessage;

  ChatProvider({required ChatRepository chatRepository})
    : _chatRepository = chatRepository;

  List<Conversation> get conversations => _conversations;
  List<Conversation> get sortedConversations {
    final list = List<Conversation>.from(_conversations);
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  Conversation? get activeConversation => _activeConversation;
  List<Message> get activeMessages => _activeMessages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadConversations(String studentId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _conversations = await _chatRepository.getConversations(studentId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectConversation(Conversation conversation) async {
    _activeConversation = conversation;
    _activeMessages = [];
    _isLoading = true;
    notifyListeners();

    try {
      _activeMessages = await _chatRepository.getMessages(conversation.id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Conversation> openChatWith({
    required String currentUserId,
    required String otherUserId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final conv = await _chatRepository.getOrCreateConversation(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      );
      _activeConversation = conv;
      _activeMessages = await _chatRepository.getMessages(conv.id);
      _isLoading = false;
      notifyListeners();
      return conv;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> sendMessage({
    required String senderId,
    required String body,
  }) async {
    if (_activeConversation == null) return false;

    try {
      final msg = await _chatRepository.sendMessage(
        conversationId: _activeConversation!.id,
        senderId: senderId,
        body: body,
      );
      _activeMessages.add(msg);

      // Update conversations list entry
      final index = _conversations.indexWhere(
        (c) => c.id == _activeConversation!.id,
      );
      if (index != -1) {
        _conversations[index] = _conversations[index].copyWith(
          lastMessage: msg,
          updatedAt: msg.sentAt,
        );
      } else {
        _conversations.insert(
          0,
          _activeConversation!.copyWith(
            lastMessage: msg,
            updatedAt: msg.sentAt,
          ),
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> togglePin(String conversationId) async {
    try {
      await _chatRepository.togglePinConversation(conversationId);
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final current = _conversations[index];
        _conversations[index] = current.copyWith(isPinned: !current.isPinned);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteConversation(String conversationId) async {
    try {
      await _chatRepository.deleteConversation(conversationId);
      _conversations.removeWhere((c) => c.id == conversationId);
      if (_activeConversation?.id == conversationId) {
        _activeConversation = null;
        _activeMessages = [];
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> deleteMessage(String messageId, {String? currentUserId}) async {
    _isDeleting = true;
    try {
      await _chatRepository.deleteMessage(
        messageId,
        currentUserId: currentUserId,
      );
      _activeMessages.removeWhere((m) => m.id == messageId);

      // Sinkronkan lastMessage di _conversations jika pesan yang dihapus adalah pesan terakhir
      if (_activeConversation != null) {
        final lastMsg = _activeMessages.isNotEmpty ? _activeMessages.last : null;
        final index = _conversations.indexWhere((c) => c.id == _activeConversation!.id);
        if (index != -1) {
          _conversations[index] = _conversations[index].copyWith(
            lastMessage: lastMsg,
            updatedAt: lastMsg?.sentAt ?? _conversations[index].updatedAt,
          );
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isDeleting = false;
    }
  }

  Future<void> markAsRead(
    String conversationId, {
    String? currentUserId,
    String? partnerId,
  }) async {
    try {
      await _chatRepository.markConversationAsRead(
        conversationId,
        currentUserId: currentUserId,
        partnerId: partnerId,
      );
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
      }
      if (_activeConversation?.id == conversationId) {
        _activeMessages = _activeMessages.map((m) {
          if (partnerId != null && m.senderId == partnerId) {
            return m.copyWith(localStatus: MessageStatus.read);
          }
          return m;
        }).toList();
      }
      notifyListeners();
    } catch (e) {
      // Silently ignore
    }
  }

  Future<void> refreshActiveMessages() async {
    if (_activeConversation == null || _isDeleting) return;
    try {
      final updated = await _chatRepository.getMessages(_activeConversation!.id);
      if (_isDeleting) return;
      _activeMessages = updated;
      notifyListeners();
    } catch (_) {}
  }
}

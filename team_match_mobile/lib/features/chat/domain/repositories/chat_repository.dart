import '../models/conversation.dart';
import '../models/message.dart';

abstract class ChatRepository {
  Future<List<Conversation>> getConversations(String studentId);
  Future<List<Message>> getMessages(String conversationId);
  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    required String body,
  });
  Future<Conversation> getOrCreateConversation({
    required String currentUserId,
    required String otherUserId,
  });
  Future<void> togglePinConversation(String conversationId);
  Future<void> deleteConversation(String conversationId);
  Future<void> deleteMessage(String messageId, {String? currentUserId});
  Future<void> markConversationAsRead(
    String conversationId, {
    String? currentUserId,
    String? partnerId,
  });
}

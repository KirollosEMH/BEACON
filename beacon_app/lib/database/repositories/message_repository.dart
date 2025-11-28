import '../dao/message_dao.dart';
import '../models/message_model.dart';

/// Repository for message operations
/// Provides business logic layer between ViewModels and DAO
class MessageRepository {
  final MessageDao _messageDao = MessageDao();

  /// Send a message (insert into database)
  Future<int> sendMessage(MessageModel message) async {
    return await _messageDao.insertMessage(message);
  }

  /// Get all messages
  Future<List<MessageModel>> getAllMessages() async {
    return await _messageDao.getMessages();
  }

  /// Get conversation between two devices
  Future<List<MessageModel>> getConversation(String deviceId1, String deviceId2) async {
    return await _messageDao.getConversationMessages(deviceId1, deviceId2);
  }

  /// Get broadcast messages
  Future<List<MessageModel>> getBroadcastMessages() async {
    return await _messageDao.getBroadcastMessages();
  }

  /// Get messages by type (text, alert, system)
  Future<List<MessageModel>> getMessagesByType(String type) async {
    return await _messageDao.getMessagesByType(type);
  }

  /// Get text messages
  Future<List<MessageModel>> getTextMessages() async {
    return await getMessagesByType('text');
  }

  /// Get alert messages
  Future<List<MessageModel>> getAlertMessages() async {
    return await getMessagesByType('alert');
  }

  /// Get system messages
  Future<List<MessageModel>> getSystemMessages() async {
    return await getMessagesByType('system');
  }

  /// Get messages from a sender
  Future<List<MessageModel>> getMessagesFromSender(String senderDeviceId) async {
    return await _messageDao.getMessagesFromSender(senderDeviceId);
  }

  /// Get undelivered messages
  Future<List<MessageModel>> getUndeliveredMessages() async {
    return await _messageDao.getUndeliveredMessages();
  }

  /// Mark message as delivered
  Future<void> markMessageDelivered(int messageId) async {
    await _messageDao.markDelivered(messageId);
  }

  /// Mark multiple messages as delivered
  Future<void> markMultipleDelivered(List<int> messageIds) async {
    await _messageDao.markMultipleDelivered(messageIds);
  }

  /// Get a specific message
  Future<MessageModel?> getMessage(int id) async {
    return await _messageDao.getMessage(id);
  }

  /// Update a message
  Future<void> updateMessage(MessageModel message) async {
    await _messageDao.updateMessage(message);
  }

  /// Delete a message
  Future<void> deleteMessage(int id) async {
    await _messageDao.deleteMessage(id);
  }

  /// Delete a conversation
  Future<void> deleteConversation(String deviceId1, String deviceId2) async {
    await _messageDao.deleteConversation(deviceId1, deviceId2);
  }

  /// Delete all messages
  Future<void> deleteAllMessages() async {
    await _messageDao.deleteAllMessages();
  }

  /// Get count of undelivered messages
  Future<int> getUndeliveredCount() async {
    final messages = await _messageDao.getUndeliveredMessages();
    return messages.length;
  }
}

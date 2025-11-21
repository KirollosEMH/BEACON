import 'package:flutter/foundation.dart';
import '../models/message_model.dart';
import '../repositories/message_repository.dart';

/// ViewModel for message management
/// Handles UI state and business logic for peer-to-peer messaging
class MessageViewModel extends ChangeNotifier {
  final MessageRepository _repository = MessageRepository();

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get broadcast messages
  List<MessageModel> get broadcastMessages =>
      _messages.where((msg) => msg.isBroadcast).toList();

  /// Get undelivered messages
  List<MessageModel> get undeliveredMessages =>
      _messages.where((msg) => !msg.isDelivered).toList();

  /// Get message count
  int get messageCount => _messages.length;

  /// Get undelivered message count
  int get undeliveredCount => undeliveredMessages.length;

  /// Load all messages from database
  Future<void> loadMessages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _repository.getAllMessages();
      debugPrint('[MessageVM] Loaded ${_messages.length} messages');
    } catch (e) {
      _error = 'Failed to load messages: $e';
      debugPrint('[MessageVM] Error loading messages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send a message
  Future<int?> sendMessage({
    required String senderDeviceId,
    String? receiverDeviceId,
    required String message,
    required String messageType,
  }) async {
    try {
      final newMessage = MessageModel(
        senderDeviceId: senderDeviceId,
        receiverDeviceId: receiverDeviceId,
        message: message,
        timestamp: DateTime.now().toIso8601String(),
        messageType: messageType,
        delivered: 0,
      );

      final id = await _repository.sendMessage(newMessage);
      await loadMessages();
      debugPrint('[MessageVM] Message sent: ID $id, Type: $messageType');
      return id;
    } catch (e) {
      _error = 'Failed to send message: $e';
      debugPrint('[MessageVM] Error sending message: $e');
      notifyListeners();
      return null;
    }
  }

  /// Send a text message
  Future<int?> sendTextMessage(
    String senderDeviceId,
    String receiverDeviceId,
    String message,
  ) async {
    return await sendMessage(
      senderDeviceId: senderDeviceId,
      receiverDeviceId: receiverDeviceId,
      message: message,
      messageType: 'text',
    );
  }

  /// Send a broadcast message
  Future<int?> sendBroadcast(String senderDeviceId, String message) async {
    return await sendMessage(
      senderDeviceId: senderDeviceId,
      receiverDeviceId: null,
      message: message,
      messageType: 'text',
    );
  }

  /// Send an alert message
  Future<int?> sendAlert(
    String senderDeviceId,
    String receiverDeviceId,
    String message,
  ) async {
    return await sendMessage(
      senderDeviceId: senderDeviceId,
      receiverDeviceId: receiverDeviceId,
      message: message,
      messageType: 'alert',
    );
  }

  /// Load conversation between two devices
  Future<void> loadConversation(String deviceId1, String deviceId2) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _repository.getConversation(deviceId1, deviceId2);
      debugPrint('[MessageVM] Loaded ${_messages.length} conversation messages');
    } catch (e) {
      _error = 'Failed to load conversation: $e';
      debugPrint('[MessageVM] Error loading conversation: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load broadcast messages
  Future<void> loadBroadcastMessages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _repository.getBroadcastMessages();
      debugPrint('[MessageVM] Loaded ${_messages.length} broadcast messages');
    } catch (e) {
      _error = 'Failed to load broadcast messages: $e';
      debugPrint('[MessageVM] Error loading broadcast messages: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load messages by type
  Future<void> loadMessagesByType(String type) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _messages = await _repository.getMessagesByType(type);
      debugPrint('[MessageVM] Loaded ${_messages.length} messages of type: $type');
    } catch (e) {
      _error = 'Failed to load messages: $e';
      debugPrint('[MessageVM] Error loading messages by type: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mark message as delivered
  Future<void> markDelivered(int messageId) async {
    try {
      await _repository.markMessageDelivered(messageId);
      await loadMessages();
      debugPrint('[MessageVM] Message marked as delivered: $messageId');
    } catch (e) {
      _error = 'Failed to mark message delivered: $e';
      debugPrint('[MessageVM] Error marking delivered: $e');
      notifyListeners();
    }
  }

  /// Mark multiple messages as delivered
  Future<void> markMultipleDelivered(List<int> messageIds) async {
    try {
      await _repository.markMultipleDelivered(messageIds);
      await loadMessages();
      debugPrint('[MessageVM] ${messageIds.length} messages marked as delivered');
    } catch (e) {
      _error = 'Failed to mark messages delivered: $e';
      debugPrint('[MessageVM] Error marking multiple delivered: $e');
      notifyListeners();
    }
  }

  /// Delete a message
  Future<void> deleteMessage(int id) async {
    try {
      await _repository.deleteMessage(id);
      _messages.removeWhere((msg) => msg.id == id);
      debugPrint('[MessageVM] Message deleted: $id');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete message: $e';
      debugPrint('[MessageVM] Error deleting message: $e');
      notifyListeners();
    }
  }

  /// Delete a conversation
  Future<void> deleteConversation(String deviceId1, String deviceId2) async {
    try {
      await _repository.deleteConversation(deviceId1, deviceId2);
      await loadMessages();
      debugPrint('[MessageVM] Conversation deleted');
    } catch (e) {
      _error = 'Failed to delete conversation: $e';
      debugPrint('[MessageVM] Error deleting conversation: $e');
      notifyListeners();
    }
  }

  /// Clear all messages
  Future<void> clearAllMessages() async {
    try {
      await _repository.deleteAllMessages();
      _messages.clear();
      debugPrint('[MessageVM] All messages cleared');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear messages: $e';
      debugPrint('[MessageVM] Error clearing messages: $e');
      notifyListeners();
    }
  }

  /// Get messages from a sender
  Future<List<MessageModel>> getMessagesFromSender(String senderDeviceId) async {
    try {
      return await _repository.getMessagesFromSender(senderDeviceId);
    } catch (e) {
      debugPrint('[MessageVM] Error getting messages from sender: $e');
      return [];
    }
  }

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

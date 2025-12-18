import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:nearby_connections/nearby_connections.dart';
import '../../services/nearby_connections_service.dart';
import '../../services/local_notification_service.dart';
import '../../widgets/in_app_notification.dart';
import '../models/resource_model.dart';
import '../models/notification_model.dart';
import '../models/chat_history_model.dart';
import '../models/saved_resource_model.dart';
import '../models/emergency_alert_model.dart';
import '../models/room_history_model.dart';
import '../repositories/chat_history_repository.dart';
import '../repositories/saved_resource_repository.dart';
import '../repositories/emergency_alert_repository.dart';
import '../repositories/room_history_repository.dart';
import 'notification_viewmodel.dart';

/// Callback type for showing in-app notifications
typedef InAppNotificationCallback = void Function({
  required String title,
  required String message,
  required InAppNotificationType type,
  VoidCallback? onTap,
});


class ChatMessage {
  final String id; // Unique message ID
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final bool isSent; // true if sent by current user
  final String type; // 'text', 'voice', 'image', 'location', 'emergency', 'system'
  final String? audioPath; // path to audio file for voice messages
  final int? audioDuration; // duration in seconds for voice messages
  final Uint8List? audioData; // audio bytes for transmission
  final String? imagePath; // path to image file for image messages
  final Uint8List? imageData; // image bytes for transmission
  final double? latitude; // latitude for location messages
  final double? longitude; // longitude for location messages
  final double? locationAccuracy; // accuracy in meters
  String? transcript; // Transcript of voice message (mutable for updates)

  ChatMessage({
    String? id,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    required this.isSent,
    this.type = 'text',
    this.audioPath,
    this.audioDuration,
    this.audioData,
    this.imagePath,
    this.imageData,
    this.latitude,
    this.longitude,
    this.locationAccuracy,
    this.transcript,
  }) : id = id ?? '${timestamp.millisecondsSinceEpoch}_$senderId';

  bool get isVoiceMessage => type == 'voice';
  bool get isTextMessage => type == 'text';
  bool get isImageMessage => type == 'image';
  bool get isLocationMessage => type == 'location';
  bool get isSystemMessage => type == 'system' || senderId == 'system';
}

class ConnectedDevice {
  final String endpointId;
  final String name;
  final DateTime connectedAt;

  ConnectedDevice({
    required this.endpointId,
    required this.name,
    required this.connectedAt,
  });
}

class RoomViewModel extends ChangeNotifier with WidgetsBindingObserver {
  final NearbyConnectionsService _nearbyService = NearbyConnectionsService();
  final LocalNotificationService _notificationService = LocalNotificationService();
  
  // New repositories for persistence
  final ChatHistoryRepository _chatHistoryRepository = ChatHistoryRepository();
  final SavedResourceRepository _savedResourceRepository = SavedResourceRepository();
  final EmergencyAlertRepository _emergencyAlertRepository = EmergencyAlertRepository();
  final RoomHistoryRepository _roomHistoryRepository = RoomHistoryRepository();
  
  // Current room history entry ID (for updating when leaving)
  int? _currentRoomHistoryId;
  
  // Notification ViewModel (set externally)
  NotificationViewModel? _notificationViewModel;
  
  // In-app notification callback (set by the UI layer)
  InAppNotificationCallback? _onInAppNotification;
  
  // Setter for NotificationViewModel
  void setNotificationViewModel(NotificationViewModel viewModel) {
    _notificationViewModel = viewModel;
  }
  
  // Setter for in-app notification callback
  void setInAppNotificationCallback(InAppNotificationCallback callback) {
    _onInAppNotification = callback;
  }
  
  // Helper to show in-app notification
  void _showInAppNotification({
    required String title,
    required String message,
    required InAppNotificationType type,
    VoidCallback? onTap,
  }) {
    if (_onInAppNotification != null) {
      _onInAppNotification!(
        title: title,
        message: message,
        type: type,
        onTap: onTap,
      );
    } else {
      // Fallback to global notification if callback not set
      InAppNotificationService.showGlobal(
        title: title,
        message: message,
        type: type,
        onTap: onTap,
      );
    }
  }

  // App lifecycle state
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;
  bool get isAppActive => _lifecycleState == AppLifecycleState.resumed;

  // Room state
  String? _roomName;
  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserPhoneNumber;
  bool _isHost = false;
  bool _isRoomActive = false;
  bool _isRoomClosed = false;

  // Connected devices
  final Map<String, ConnectedDevice> _connectedDevices = {};
  
  // Pending connections (for host approval)
  final Map<String, ConnectionInfo> _pendingConnections = {};

  // Messages
  final List<ChatMessage> _messages = [];

  // Resources
  final List<ResourceModel> _offeredResources = [];
  final List<ResourceModel> _requestedResources = [];

  // Discovered endpoints (for joining)
  final Map<String, String> _discoveredEndpoints = {}; // id -> name

  // Getters
  String? get roomName => _roomName;
  String? get currentUserId => _currentUserId;
  String? get currentUserName => _currentUserName;
  bool get isHost => _isHost;
  bool get isRoomActive => _isRoomActive;
  bool get isRoomClosed => _isRoomClosed;
  List<ConnectedDevice> get connectedDevices => _connectedDevices.values.toList();
  int get connectedDevicesCount => _connectedDevices.length + (_isHost ? 1 : 0); // +1 for host
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<ResourceModel> get offeredResources => List.unmodifiable(_offeredResources);
  List<ResourceModel> get requestedResources => List.unmodifiable(_requestedResources);
  List<ResourceModel> get myOfferedResources => _offeredResources.where((r) => r.deviceId == _currentUserId).toList();
  List<ResourceModel> get myRequestedResources => _requestedResources.where((r) => r.deviceId == _currentUserId).toList();
  // Resources from others (excludes current user's own resources)
  List<ResourceModel> get othersOfferedResources => _offeredResources.where((r) => r.deviceId != _currentUserId).toList();
  List<ResourceModel> get othersRequestedResources => _requestedResources.where((r) => r.deviceId != _currentUserId).toList();
  Map<String, ConnectionInfo> get pendingConnections => Map.unmodifiable(_pendingConnections);
  Map<String, String> get discoveredEndpoints => Map.unmodifiable(_discoveredEndpoints);

  // Get offers for a specific request
  List<ResourceModel> getOffersForRequest(String requestId) {
    debugPrint("[Get Offers] Looking for offers with requestId: $requestId");
    debugPrint("[Get Offers] Total offers in list: ${_offeredResources.length}");
    for (var offer in _offeredResources) {
      debugPrint("[Get Offers] - Offer: ${offer.item} (requestId: ${offer.requestId})");
    }
    final matches = _offeredResources.where((offer) => offer.requestId == requestId).toList();
    debugPrint("[Get Offers] Found ${matches.length} matching offers");
    return matches;
  }

  // Accept an offer for a request
  Future<void> acceptOffer(ResourceModel offer, ResourceModel request) async {
    if (_isRoomClosed) return;

    try {
      debugPrint("[Accept Offer] Accepting offer from ${offer.deviceName} for request ${request.item}");
      
      // Remove the request from the list
      _requestedResources.removeWhere((r) => 
        r.deviceId == request.deviceId && 
        r.timestamp == request.timestamp
      );
      
      // Mark the offer as accepted
      final offerIndex = _offeredResources.indexWhere((o) => 
        o.deviceId == offer.deviceId && 
        o.timestamp == offer.timestamp
      );
      
      if (offerIndex != -1) {
        _offeredResources[offerIndex] = offer.copyWith(responseStatus: 'accepted');
      }
      
      notifyListeners();
      
      // Send acceptance message to the room chat
      _addSystemMessage(
        "${_currentUserName} accepted ${offer.deviceName}'s offer for ${request.item}"
      );
      
      // Broadcast the acceptance to all participants
      Map<String, dynamic> acceptanceData = {
        'type': 'offer_accepted',
        'offerId': offer.timestamp,
        'offerDeviceId': offer.deviceId,
        'requestId': request.timestamp,
        'requestDeviceId': request.deviceId,
        'acceptedBy': _currentUserName,
        'item': request.item,
      };
      
      String acceptanceJson = json.encode(acceptanceData);
      await _nearbyService.sendMessage("OFFER_ACCEPTED:$acceptanceJson");
      
      debugPrint("[Accept Offer] Acceptance broadcasted successfully");
    } catch (e) {
      debugPrint("[Accept Offer] Error accepting offer: $e");
      rethrow;
    }
  }

  // Initialize service callbacks
  void _initializeCallbacks() {
    _nearbyService.onPayloadReceived = (endpointId, bytes) {
      _handleIncomingMessage(endpointId, bytes);
    };
  }
  
  // Track if we've already initialized
  bool _isInitialized = false;

  // Create room (Host)
  Future<bool> createRoom(String roomName, String userName, String phoneNumber) async {
    try {
      _initializeCallbacks();
      
      // Only do heavy initialization once
      if (!_isInitialized) {
        WidgetsFlutterBinding.ensureInitialized();
        WidgetsBinding.instance.addObserver(this);
        // Initialize notification service but DON'T request permissions yet
        // to avoid conflicting with nearby connection permissions
        _notificationService.initialize();
        _isInitialized = true;
      }
      
      _roomName = roomName;
      _currentUserName = userName;
      _currentUserPhoneNumber = phoneNumber;
      _currentUserId = DateTime.now().millisecondsSinceEpoch.toString();
      _isHost = true;
      _isRoomActive = false;
      _isRoomClosed = false;
      
      bool success = await _nearbyService.startAdvertising(
        userName: roomName,
        onConnectionInit: _handleConnectionInitiated,
        onConnectionRes: _handleConnectionResult,
        onDisconnect: _handleDisconnection,
      );

      if (success) {
        _isRoomActive = true;
        _addSystemMessage("Room '$roomName' created. Waiting for participants...");
        
        // Save room to history
        final roomHistory = RoomHistoryModel(
          roomName: roomName,
          hostName: userName,
          joinedAt: DateTime.now(),
        );
        _currentRoomHistoryId = await _roomHistoryRepository.saveRoomJoin(roomHistory);
        debugPrint("[DB] Room creation saved to history");
        
        // NOW request notification permissions (after nearby permissions are done)
        Future.delayed(const Duration(milliseconds: 500), () {
          _notificationService.requestPermissions();
        });
      }

      notifyListeners();
      return success;
    } catch (e) {
      debugPrint("Error creating room: $e");
      return false;
    }
  }

  // Start discovery (Join existing rooms)
  Future<bool> startDiscovery(String userName, String phoneNumber) async {
    try {
      _initializeCallbacks();
      
      // Only do heavy initialization once
      if (!_isInitialized) {
        WidgetsFlutterBinding.ensureInitialized();
        WidgetsBinding.instance.addObserver(this);
        // Initialize notification service but DON'T request permissions yet
        // to avoid conflicting with nearby connection permissions
        _notificationService.initialize();
        _isInitialized = true;
      }
      
      _currentUserName = userName;
      _currentUserPhoneNumber = phoneNumber;
      _currentUserId = DateTime.now().millisecondsSinceEpoch.toString();
      _isHost = false;
      _discoveredEndpoints.clear();
      notifyListeners(); // Update UI immediately to show loading

      bool success = await _nearbyService.startDiscovery(
        userName: userName,
        onEndpointDiscovered: (id, name, serviceId) {
          debugPrint('[Discovery] Found endpoint: $id - $name');
          _discoveredEndpoints[id] = name;
          notifyListeners();
        },
        onEndpointGone: (id) {
          debugPrint('[Discovery] Lost endpoint: $id');
          _discoveredEndpoints.remove(id);
          notifyListeners();
        },
      );

      debugPrint('[Discovery] Started: $success');
      
      if (success) {
        // NOW request notification permissions (after nearby permissions are done)
        Future.delayed(const Duration(milliseconds: 500), () {
          _notificationService.requestPermissions();
        });
      }
      
      notifyListeners();
      return success;
    } catch (e) {
      debugPrint("Error starting discovery: $e");
      return false;
    }
  }

  // Stop discovery
  Future<void> stopDiscovery() async {
    await _nearbyService.stopDiscovery();
    _discoveredEndpoints.clear();
    notifyListeners();
  }

  // Join room (Guest)
  Future<void> joinRoom(String endpointId, String roomName) async {
    try {
      _roomName = roomName;
      _isRoomActive = true;
      _isRoomClosed = false;

      // Save room join to history
      final roomHistory = RoomHistoryModel(
        roomName: roomName,
        hostName: null, // Unknown for guest
        joinedAt: DateTime.now(),
      );
      _currentRoomHistoryId = await _roomHistoryRepository.saveRoomJoin(roomHistory);
      debugPrint("[DB] Room join saved to history");

      await _nearbyService.requestConnection(
        userName: _currentUserName!,
        endpointId: endpointId,
        onConnectionInit: _handleConnectionInitiated,
        onConnectionRes: _handleConnectionResult,
        onDisconnect: _handleDisconnection,
      );

      notifyListeners();
    } catch (e) {
      debugPrint("Error joining room: $e");
    }
  }

  // Handle connection initiated
  void _handleConnectionInitiated(String endpointId, ConnectionInfo info) {
    debugPrint("Connection initiated with: ${info.endpointName}");
    
    if (_isHost) {
      // Host receives connection request
      _pendingConnections[endpointId] = info;
      
      // Notify host about join request
      final guestName = info.endpointName;
      _notificationViewModel?.createNotification(
        DateTime.now().millisecondsSinceEpoch.toString(),
        '📥 Join Request',
        '$guestName wants to join $_roomName',
        NotificationType.info,
      );
      
      // Show in-app notification
      _showInAppNotification(
        title: '📥 Join Request',
        message: '$guestName wants to join $_roomName',
        type: InAppNotificationType.joinRequest,
      );
      
      // Show system notification (for when app is in background)
      _notificationService.showMessageNotification(
        senderName: guestName,
        message: 'Wants to join your room',
        roomName: _roomName ?? 'Room',
      );
      
      notifyListeners();
    } else {
      // Guest automatically accepts
      _nearbyService.acceptConnection(endpointId);
    }
  }

  // Accept connection (Host only)
  Future<void> acceptConnection(String endpointId, ConnectionInfo info) async {
    await _nearbyService.acceptConnection(endpointId);
    _pendingConnections.remove(endpointId);
    
    // Send notification to the guest that they were accepted
    // This will be received after connection is established
    Future.delayed(const Duration(milliseconds: 500), () async {
      try {
        await _nearbyService.sendMessage(
          "SYSTEM_NOTIFY:JOIN_ACCEPTED:$_roomName",
          specificEndpointId: endpointId,
        );
      } catch (e) {
        debugPrint('Error sending join accepted notification: $e');
      }
    });
    
    notifyListeners();
  }

  // Reject connection (Host only)
  Future<void> rejectConnection(String endpointId) async {
    await _nearbyService.rejectConnection(endpointId);
    _pendingConnections.remove(endpointId);
    notifyListeners();
  }

  // Handle connection result
  void _handleConnectionResult(String endpointId, Status status) async {
    if (status == Status.CONNECTED) {
      String deviceName = _nearbyService.connectedEndpoints[endpointId]?.endpointName ?? "Unknown";
      
      _connectedDevices[endpointId] = ConnectedDevice(
        endpointId: endpointId,
        name: deviceName,
        connectedAt: DateTime.now(),
      );

      // For guest, show "You joined the room", for host show the guest's name
      if (_isHost) {
        _addSystemMessage("${deviceName} joined the room");
        _sendSystemMessageToEndpoint(endpointId, "Welcome to $_roomName!");
      } else {
        _addSystemMessage("You joined $_roomName");
      }
    } else if (status == Status.REJECTED) {
      _addSystemMessage("Connection rejected");
    } else if (status == Status.ERROR) {
      _addSystemMessage("Connection error");
    }

    notifyListeners();
  }

  // Handle disconnection
  void _handleDisconnection(String endpointId) {
    ConnectedDevice? device = _connectedDevices.remove(endpointId);
    if (device != null) {
      _addSystemMessage("${device.name} left the room");
    }
    notifyListeners();
  }

  // Handle incoming message
  Future<void> _handleIncomingMessage(String endpointId, Uint8List bytes) async {
    try {
      String messageText = String.fromCharCodes(bytes);
      
      // Check if it's an emergency alert
      if (messageText.startsWith("ALERT:")) {
        String alertJson = messageText.substring(6);
        Map<String, dynamic> alertData = json.decode(alertJson);
        String senderName = alertData['senderName'] ?? 'Someone';
        String alertMessage = alertData['message'] ?? '';
        
        // Add system message
        _addSystemMessage("🚨 Emergency Alert from $senderName: $alertMessage");
        
        // Create notification
        _notificationViewModel?.createNotification(
          DateTime.now().millisecondsSinceEpoch.toString(),
          '🚨 Emergency Alert',
          alertMessage,
          NotificationType.alert,
        );
        
        // Show in-app notification (always for emergency)
        _showInAppNotification(
          title: '🚨 Emergency Alert',
          message: '$senderName: $alertMessage',
          type: InAppNotificationType.alert,
        );
        
        // Show system notification if app is not active
        if (!isAppActive) {
          await _notificationService.showMessageNotification(
            senderName: senderName,
            message: "🚨 Emergency Alert: $alertMessage",
            roomName: _roomName ?? 'Emergency',
          );
        }
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }
      
      // Check if it's a voice message
      if (messageText.startsWith("VOICE:")) {
        String voiceJson = messageText.substring(6);
        Map<String, dynamic> voiceData = json.decode(voiceJson);
        String senderId = voiceData['senderId'] ?? '';
        String senderName = voiceData['senderName'] ?? 'Unknown';
        int audioDuration = voiceData['audioDuration'] ?? 0;
        String audioBase64 = voiceData['audioData'] ?? '';
        
        // Decode audio data
        Uint8List audioBytes = base64Decode(audioBase64);
        
        // Create voice message
        ChatMessage voiceMessage = ChatMessage(
          senderId: senderId,
          senderName: senderName,
          message: '[Voice Message]',
          timestamp: DateTime.parse(voiceData['timestamp'] ?? DateTime.now().toIso8601String()),
          isSent: false,
          type: 'voice',
          audioDuration: audioDuration,
          audioData: audioBytes,
        );
        
        _messages.add(voiceMessage);
        
        // Save to chat history
        if (_roomName != null) {
          final chatHistory = ChatHistoryModel(
            roomId: _currentUserId!,
            roomName: _roomName!,
            senderName: senderName,
            message: '[Voice Message - ${audioDuration}s]',
            messageType: 'voice',
            isOwnMessage: false,
            timestamp: voiceMessage.timestamp,
          );
          await _chatHistoryRepository.saveMessage(chatHistory);
        }
        
        // Show in-app notification if app is active
        if (isAppActive) {
          _showInAppNotification(
            title: senderName,
            message: '🎤 Voice message (${audioDuration}s)',
            type: InAppNotificationType.message,
          );
        } else {
          // Show system notification if app is not active
          await _notificationService.showMessageNotification(
            senderName: senderName,
            message: '🎤 Voice message',
            roomName: _roomName ?? 'Room',
          );
        }
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }
      
      // Check if it's an image message
      if (messageText.startsWith("IMAGE:")) {
        String imageJson = messageText.substring(6);
        Map<String, dynamic> imageData = json.decode(imageJson);
        String senderId = imageData['senderId'] ?? '';
        String senderName = imageData['senderName'] ?? 'Unknown';
        String imageBase64 = imageData['imageData'] ?? '';
        
        // Decode image data
        Uint8List imageBytes = base64Decode(imageBase64);
        
        // Create image message
        ChatMessage imageMessage = ChatMessage(
          senderId: senderId,
          senderName: senderName,
          message: '[Image]',
          timestamp: DateTime.parse(imageData['timestamp'] ?? DateTime.now().toIso8601String()),
          isSent: false,
          type: 'image',
          imageData: imageBytes,
        );
        
        _messages.add(imageMessage);
        
        // Save to chat history
        if (_roomName != null) {
          final chatHistory = ChatHistoryModel(
            roomId: _currentUserId!,
            roomName: _roomName!,
            senderName: senderName,
            message: '[Image]',
            messageType: 'image',
            isOwnMessage: false,
            timestamp: imageMessage.timestamp,
          );
          await _chatHistoryRepository.saveMessage(chatHistory);
        }
        
        // Show notification if app is not active
        if (!isAppActive) {
          await _notificationService.showMessageNotification(
            senderName: senderName,
            message: '📷 Image',
            roomName: _roomName ?? 'Room',
          );
        }
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }
      
      // Check if it's a location message
      if (messageText.startsWith("LOCATION:")) {
        String locationJson = messageText.substring(9);
        Map<String, dynamic> locationData = json.decode(locationJson);
        String senderId = locationData['senderId'] ?? '';
        String senderName = locationData['senderName'] ?? 'Unknown';
        double latitude = (locationData['latitude'] ?? 0).toDouble();
        double longitude = (locationData['longitude'] ?? 0).toDouble();
        double accuracy = (locationData['accuracy'] ?? 0).toDouble();
        
        // Create location message
        ChatMessage locationMessage = ChatMessage(
          senderId: senderId,
          senderName: senderName,
          message: '📍 Location shared',
          timestamp: DateTime.parse(locationData['timestamp'] ?? DateTime.now().toIso8601String()),
          isSent: false,
          type: 'location',
          latitude: latitude,
          longitude: longitude,
          locationAccuracy: accuracy,
        );
        
        _messages.add(locationMessage);
        
        // Save to chat history
        if (_roomName != null) {
          final chatHistory = ChatHistoryModel(
            roomId: _currentUserId!,
            roomName: _roomName!,
            senderName: senderName,
            message: '📍 Location: $latitude, $longitude',
            messageType: 'location',
            isOwnMessage: false,
            timestamp: locationMessage.timestamp,
          );
          await _chatHistoryRepository.saveMessage(chatHistory);
        }
        
        // Show notification if app is not active
        if (!isAppActive) {
          await _notificationService.showMessageNotification(
            senderName: senderName,
            message: '📍 Location shared',
            roomName: _roomName ?? 'Room',
          );
        }
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }
      
      // Check if it's a system notification (for specific events like join accepted)
      if (messageText.startsWith("SYSTEM_NOTIFY:")) {
        String notifyData = messageText.substring(14);
        if (notifyData.startsWith("JOIN_ACCEPTED:")) {
          String roomName = notifyData.substring(14);
          
          // Create notification for the guest who was accepted
          _notificationViewModel?.createNotification(
            DateTime.now().millisecondsSinceEpoch.toString(),
            'Joined Room',
            'You have been accepted to join $roomName',
            NotificationType.info,
          );
          
          // Show in-app notification
          _showInAppNotification(
            title: 'Joined Room',
            message: 'You have been accepted to join $roomName',
            type: InAppNotificationType.joinAccepted,
          );
          
          // Show system notification (for when app is in background)
          await _notificationService.showMessageNotification(
            senderName: roomName,
            message: 'You have been accepted to join the room',
            roomName: roomName,
          );
        }
        return;
      }
      
      // Check if it's a system message
      if (messageText.startsWith("SYSTEM:")) {
        String systemMsg = messageText.substring(7);
        if (systemMsg == "ROOM_CLOSED") {
          _handleRoomClosed();
          return;
        }
        _addSystemMessage(systemMsg);
        return;
      }

      // Check if it's a resource message
      if (messageText.startsWith("RESOURCE:")) {
        String resourceJson = messageText.substring(9);
        Map<String, dynamic> resourceData = json.decode(resourceJson);
        
        String resourceType = resourceData['type'] ?? '';
        String deviceName = resourceData['deviceName'] ?? 'Unknown';
        String item = resourceData['item'] ?? '';
        
        // Handle resource deletion
        if (resourceType == 'RESOURCE_DELETE') {
          int resourceId = resourceData['resourceId'];
          String deleteType = resourceData['resourceType'] ?? '';
          String? deleteDeviceId = resourceData['deviceId'];
          String? deleteItem = resourceData['item'];
          String? deleteCategory = resourceData['category'];
          
          debugPrint('[Resource Delete] Received: deviceId=$deleteDeviceId, item=$deleteItem, category=$deleteCategory, type=$deleteType');
          
          if (deleteType == 'offer') {
            final beforeCount = _offeredResources.length;
            _offeredResources.removeWhere((r) {
              final match = (r.deviceId == deleteDeviceId && 
                (r.item == deleteItem || r.type == deleteItem || r.category == deleteCategory)) ||
                r.id == resourceId;
              if (match) {
                debugPrint('[Resource Delete] Removing offer: ${r.item} from ${r.deviceId}');
              }
              return match;
            });
            debugPrint('[Resource Delete] Removed ${beforeCount - _offeredResources.length} offers');
          } else if (deleteType == 'request') {
            final beforeCount = _requestedResources.length;
            _requestedResources.removeWhere((r) {
              final match = (r.deviceId == deleteDeviceId && 
                (r.item == deleteItem || r.type == deleteItem || r.category == deleteCategory)) ||
                r.id == resourceId;
              if (match) {
                debugPrint('[Resource Delete] Removing request: ${r.item} from ${r.deviceId}');
              }
              return match;
            });
            debugPrint('[Resource Delete] Removed ${beforeCount - _requestedResources.length} requests');
          }
          
          // If host, broadcast to other participants
          if (_isHost) {
            _broadcastMessageToOthers(endpointId, bytes);
          }
          
          notifyListeners();
          return;
        }
        
        // Create ResourceModel from incoming data - use resourceId from sender if available
        ResourceModel resource = ResourceModel(
          id: resourceData['resourceId'] ?? DateTime.now().millisecondsSinceEpoch,
          type: resourceData['category'] ?? '',
          quantity: resourceData['quantity'] ?? 1,
          status: 'pending',
          timestamp: resourceData['timestamp'] ?? DateTime.now().toIso8601String(),
          deviceId: resourceData['deviceId'],
          deviceName: deviceName,
          senderPhoneNumber: resourceData['senderPhoneNumber'],
          item: item,
          action: resourceType == 'RESOURCE_OFFER' ? 'offer' : 'request',
          category: resourceData['category'],
          description: resourceData['description'],
          responseStatus: 'pending',
          requestId: resourceData['requestId'], // Parse requestId for linking offers to requests
        );
        
        // Handle resource quantity update
        if (resourceType == 'RESOURCE_UPDATE') {
          int resourceId = resourceData['resourceId'];
          int newQuantity = resourceData['quantity'] ?? 0;
          String? updateDeviceId = resourceData['deviceId'];
          String? updateItem = resourceData['item'];
          String? updateCategory = resourceData['category'];
          
          debugPrint('[Resource Update] Received: deviceId=$updateDeviceId, item=$updateItem, category=$updateCategory, newQuantity=$newQuantity');
          debugPrint('[Resource Update] Current offers count: ${_offeredResources.length}');
          
          // Update or remove the resource - match by deviceId and item/category for cross-device sync
          final index = _offeredResources.indexWhere((r) {
            final match = (r.deviceId == updateDeviceId && 
              (r.item == updateItem || r.type == updateItem || r.category == updateCategory)) ||
              r.id == resourceId;
            if (match) {
              debugPrint('[Resource Update] Found matching resource: ${r.item} (id=${r.id}, deviceId=${r.deviceId})');
            }
            return match;
          });
          
          debugPrint('[Resource Update] Found at index: $index');
          
          if (index != -1) {
            if (newQuantity > 0) {
              debugPrint('[Resource Update] Updating quantity to $newQuantity');
              _offeredResources[index] = ResourceModel(
                id: _offeredResources[index].id,
                type: _offeredResources[index].type,
                quantity: newQuantity,
                status: _offeredResources[index].status,
                timestamp: _offeredResources[index].timestamp,
                deviceId: _offeredResources[index].deviceId,
                deviceName: _offeredResources[index].deviceName,
                senderPhoneNumber: _offeredResources[index].senderPhoneNumber,
                item: _offeredResources[index].item,
                action: _offeredResources[index].action,
                category: _offeredResources[index].category,
                description: _offeredResources[index].description,
                responseStatus: _offeredResources[index].responseStatus,
              );
            } else {
              debugPrint('[Resource Update] Removing resource (quantity 0)');
              _offeredResources.removeAt(index);
            }
          } else {
            debugPrint('[Resource Update] WARNING: Resource not found in local list!');
            // Log all current resources for debugging
            for (var r in _offeredResources) {
              debugPrint('[Resource Update] - ${r.item} (id=${r.id}, deviceId=${r.deviceId}, category=${r.category})');
            }
          }
          
          // If host, broadcast to other participants
          if (_isHost) {
            _broadcastMessageToOthers(endpointId, bytes);
          }
          
          notifyListeners();
          return;
        }
        
        // Handle resource accepted notification
        if (resourceType == 'RESOURCE_ACCEPTED') {
          String acceptedBy = resourceData['acceptedBy'] ?? 'Someone';
          String resourceType = resourceData['resourceType'] ?? 'resource';
          String? offererDeviceId = resourceData['offererDeviceId'];
          
          // Check if this notification is for us (we're the offerer)
          if (offererDeviceId == _currentUserId) {
            // Create notification for the offerer
            _notificationViewModel?.createNotification(
              DateTime.now().millisecondsSinceEpoch.toString(),
              'Resource Accepted',
              '$acceptedBy accepted your $resourceType offer',
              NotificationType.info,
            );
            
            // Show in-app notification
            _showInAppNotification(
              title: 'Resource Accepted',
              message: '$acceptedBy accepted your $resourceType offer',
              type: InAppNotificationType.resourceAccepted,
            );
            
            // Show system notification if app is in background
            if (!isAppActive) {
              await _notificationService.showMessageNotification(
                senderName: acceptedBy,
                message: 'Accepted your $resourceType offer',
                roomName: _roomName ?? 'Room',
              );
            }
          }
          
          // If host, broadcast to other participants
          if (_isHost) {
            _broadcastMessageToOthers(endpointId, bytes);
          }
          
          notifyListeners();
          return;
        }
        
        // Store the resource
        if (resourceType == 'RESOURCE_OFFER') {
          debugPrint("[Resource Received] Adding OFFER to list: $item (requestId: ${resource.requestId})");
          _offeredResources.add(resource);
          _addSystemMessage("$deviceName offered: $item");
          
          // Show in-app notification
          _showInAppNotification(
            title: '🎁 Resource Offered',
            message: '$deviceName is offering: $item',
            type: InAppNotificationType.resourceOffer,
          );
        } else if (resourceType == 'RESOURCE_REQUEST') {
          debugPrint("[Resource Received] Adding REQUEST to list: $item (timestamp: ${resource.timestamp})");
          _requestedResources.add(resource);
          _addSystemMessage("$deviceName requested: $item");
          
          // Show in-app notification
          _showInAppNotification(
            title: '🆘 Resource Needed',
            message: '$deviceName needs: $item',
            type: InAppNotificationType.resourceRequest,
          );
        }
        
        // Show system notification if app is not active
        if (!isAppActive) {
          String notificationMsg = resourceType == 'RESOURCE_OFFER' 
              ? "$deviceName offered $item"
              : "$deviceName requested $item";
          await _notificationService.showMessageNotification(
            senderName: deviceName,
            message: notificationMsg,
            roomName: _roomName ?? 'Room',
          );
        }
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }

      // Check if it's an offer acceptance
      if (messageText.startsWith("OFFER_ACCEPTED:")) {
        String acceptanceJson = messageText.substring(15);
        Map<String, dynamic> acceptanceData = json.decode(acceptanceJson);
        
        String requestId = acceptanceData['requestId'] ?? '';
        String requestDeviceId = acceptanceData['requestDeviceId'] ?? '';
        String acceptedBy = acceptanceData['acceptedBy'] ?? 'Someone';
        String item = acceptanceData['item'] ?? 'resource';
        
        debugPrint("[Offer Accepted] Received acceptance notification for request $requestId");
        
        // Remove the accepted request from the list
        _requestedResources.removeWhere((r) => 
          r.deviceId == requestDeviceId && 
          r.timestamp == requestId
        );
        
        // Add system message
        _addSystemMessage("$acceptedBy accepted an offer for $item");
        
        // If host, broadcast to other participants
        if (_isHost) {
          _broadcastMessageToOthers(endpointId, bytes);
        }
        
        notifyListeners();
        return;
      }

      // Parse regular message
      Map<String, dynamic> messageData = json.decode(messageText);
      
      ChatMessage message = ChatMessage(
        senderId: messageData['senderId'] ?? endpointId,
        senderName: messageData['senderName'] ?? 'Unknown',
        message: messageData['message'] ?? '',
        timestamp: DateTime.parse(messageData['timestamp']),
        isSent: false,
      );

      _messages.add(message);
      
      // Save incoming message to chat history
      if (_roomName != null && _currentUserId != null) {
        final chatHistory = ChatHistoryModel(
          roomId: _currentUserId!,
          roomName: _roomName!,
          senderName: message.senderName,
          senderPhone: null,
          message: message.message,
          messageType: 'text',
          isOwnMessage: false,
          timestamp: message.timestamp,
        );
        await _chatHistoryRepository.saveMessage(chatHistory);
        debugPrint("[DB] Incoming message saved to chat history");
      }
      
      // Show in-app notification if app is active
      if (isAppActive) {
        _showInAppNotification(
          title: message.senderName,
          message: message.message,
          type: InAppNotificationType.message,
        );
      } else {
        // Show system notification if app is not active
        await _notificationService.showMessageNotification(
          senderName: message.senderName,
          message: message.message,
          roomName: _roomName ?? 'Room',
        );
      }
      
      // If host, broadcast to other participants
      if (_isHost) {
        _broadcastMessageToOthers(endpointId, bytes);
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint("Error handling incoming message: $e");
    }
  }

  // Send emergency alert
  Future<void> sendEmergencyAlert(String alertMessage, String senderName) async {
    if (_isRoomClosed) return;

    try {
      // Add system message to chat
      _addSystemMessage("🚨 Emergency Alert from $senderName: $alertMessage");

      // Save emergency alert to database
      final alert = EmergencyAlertModel(
        alertType: 'sos',
        message: alertMessage,
        senderName: senderName,
        senderPhone: _currentUserPhoneNumber,
        roomId: _currentUserId,
        timestamp: DateTime.now(),
      );
      await _emergencyAlertRepository.saveAlert(alert);
      debugPrint("[DB] Emergency alert saved to database");

      // Prepare alert payload
      Map<String, dynamic> alertData = {
        'senderName': senderName,
        'message': alertMessage,
        'timestamp': DateTime.now().toIso8601String(),
      };

      String alertJson = json.encode(alertData);
      await _nearbyService.sendMessage("ALERT:$alertJson");
      debugPrint("Emergency alert broadcasted: $alertMessage");
    } catch (e) {
      debugPrint("Error sending emergency alert: $e");
    }
  }

  // Send message
  Future<void> sendMessage(String messageText) async {
    if (messageText.trim().isEmpty || _isRoomClosed) return;

    try {
      ChatMessage message = ChatMessage(
        senderId: _currentUserId!,
        senderName: _currentUserName!,
        message: messageText,
        timestamp: DateTime.now(),
        isSent: true,
      );

      _messages.add(message);
      notifyListeners();

      // Save to chat history
      if (_roomName != null) {
        final chatHistory = ChatHistoryModel(
          roomId: _currentUserId!,
          roomName: _roomName!,
          senderName: message.senderName,
          senderPhone: _currentUserPhoneNumber,
          message: message.message,
          messageType: 'text',
          isOwnMessage: true,
          timestamp: message.timestamp,
        );
        await _chatHistoryRepository.saveMessage(chatHistory);
        debugPrint("[DB] Sent message saved to chat history");
      }

      // Send to network only if there are connected endpoints
      
      // Prepare message payload
      Map<String, dynamic> messageData = {
        'senderId': message.senderId,
        'senderName': message.senderName,
        'message': message.message,
        'timestamp': message.timestamp.toIso8601String(),
      };

      String messageJson = json.encode(messageData);
      await _nearbyService.sendMessage(messageJson);
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  // Send voice message
  Future<void> sendVoiceMessage(String audioPath, int durationSeconds) async {
    if (_isRoomClosed) return;

    try {
      // Read audio file as bytes
      final file = File(audioPath);
      if (!await file.exists()) {
        debugPrint("Error: Audio file not found at $audioPath");
        return;
      }
      
      final audioBytes = await file.readAsBytes();
      final timestamp = DateTime.now();
      
      // Create voice message
      ChatMessage message = ChatMessage(
        senderId: _currentUserId!,
        senderName: _currentUserName!,
        message: '[Voice Message]',
        timestamp: timestamp,
        isSent: true,
        type: 'voice',
        audioPath: audioPath,
        audioDuration: durationSeconds,
        audioData: audioBytes,
      );

      _messages.add(message);
      notifyListeners();

      // Save to chat history
      if (_roomName != null) {
        final chatHistory = ChatHistoryModel(
          roomId: _currentUserId!,
          roomName: _roomName!,
          senderName: message.senderName,
          senderPhone: _currentUserPhoneNumber,
          message: '[Voice Message - ${durationSeconds}s]',
          messageType: 'voice',
          isOwnMessage: true,
          timestamp: message.timestamp,
        );
        await _chatHistoryRepository.saveMessage(chatHistory);
        debugPrint("[DB] Voice message saved to chat history");
      }

      // Prepare voice message payload with base64 encoded audio
      Map<String, dynamic> messageData = {
        'type': 'voice',
        'senderId': message.senderId,
        'senderName': message.senderName,
        'message': '[Voice Message]',
        'timestamp': message.timestamp.toIso8601String(),
        'audioDuration': durationSeconds,
        'audioData': base64Encode(audioBytes),
      };

      String messageJson = json.encode(messageData);
      await _nearbyService.sendMessage("VOICE:$messageJson");
      debugPrint("Voice message sent: ${durationSeconds}s");
    } catch (e) {
      debugPrint("Error sending voice message: $e");
    }
  }

  // Send image message
  Future<void> sendImageMessage(String imagePath) async {
    if (_isRoomClosed) return;

    try {
      // Read image file as bytes
      final file = File(imagePath);
      if (!await file.exists()) {
        debugPrint("Error: Image file not found at $imagePath");
        return;
      }
      
      final imageBytes = await file.readAsBytes();
      final timestamp = DateTime.now();
      
      // Create image message
      ChatMessage message = ChatMessage(
        senderId: _currentUserId!,
        senderName: _currentUserName!,
        message: '[Image]',
        timestamp: timestamp,
        isSent: true,
        type: 'image',
        imagePath: imagePath,
        imageData: imageBytes,
      );

      _messages.add(message);
      notifyListeners();

      // Save to chat history
      if (_roomName != null) {
        final chatHistory = ChatHistoryModel(
          roomId: _currentUserId!,
          roomName: _roomName!,
          senderName: message.senderName,
          senderPhone: _currentUserPhoneNumber,
          message: '[Image]',
          messageType: 'image',
          isOwnMessage: true,
          timestamp: message.timestamp,
        );
        await _chatHistoryRepository.saveMessage(chatHistory);
        debugPrint("[DB] Image message saved to chat history");
      }

      // Prepare image message payload with base64 encoded image
      Map<String, dynamic> messageData = {
        'type': 'image',
        'senderId': message.senderId,
        'senderName': message.senderName,
        'message': '[Image]',
        'timestamp': message.timestamp.toIso8601String(),
        'imageData': base64Encode(imageBytes),
      };

      String messageJson = json.encode(messageData);
      await _nearbyService.sendMessage("IMAGE:$messageJson");
      debugPrint("Image message sent: ${imageBytes.length} bytes");
    } catch (e) {
      debugPrint("Error sending image message: $e");
    }
  }

  // Send location message
  Future<void> sendLocationMessage(double latitude, double longitude, double accuracy) async {
    if (_isRoomClosed) {
      debugPrint("Cannot send location: room is closed");
      throw Exception("Room is closed");
    }
    
    if (!_isRoomActive) {
      debugPrint("Cannot send location: room is not active");
      throw Exception("Room is not active");
    }

    try {
      final timestamp = DateTime.now();
      
      debugPrint("[Location] Preparing to send location: $latitude, $longitude");
      debugPrint("[Location] Connected devices in ViewModel: ${_connectedDevices.length}");
      debugPrint("[Location] Connected endpoints in Service: ${_nearbyService.connectedEndpoints.length}");
      
      // Create location message
      ChatMessage message = ChatMessage(
        senderId: _currentUserId!,
        senderName: _currentUserName!,
        message: '📍 Location shared',
        timestamp: timestamp,
        isSent: true,
        type: 'location',
        latitude: latitude,
        longitude: longitude,
        locationAccuracy: accuracy,
      );

      _messages.add(message);
      notifyListeners();

      // Save to chat history
      if (_roomName != null) {
        final chatHistory = ChatHistoryModel(
          roomId: _currentUserId!,
          roomName: _roomName!,
          senderName: message.senderName,
          senderPhone: _currentUserPhoneNumber,
          message: '📍 Location: $latitude, $longitude',
          messageType: 'location',
          isOwnMessage: true,
          timestamp: message.timestamp,
        );
        await _chatHistoryRepository.saveMessage(chatHistory);
        debugPrint("[DB] Location message saved to chat history");
      }

      // Send to network only if there are connected endpoints
      
      // Prepare location message payload
      Map<String, dynamic> messageData = {
        'type': 'location',
        'senderId': message.senderId,
        'senderName': message.senderName,
        'message': '📍 Location shared',
        'timestamp': message.timestamp.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
      };

      String messageJson = json.encode(messageData);
      debugPrint("[Location] Sending location message to nearby devices...");
      await _nearbyService.sendMessage("LOCATION:$messageJson");
      debugPrint("[Location] Location message sent successfully: $latitude, $longitude (±${accuracy}m)");
    } catch (e) {
      debugPrint("[Location] Error sending location message: $e");
      rethrow;
    }
  }

  // Broadcast message to other participants (Host only)
  Future<void> _broadcastMessageToOthers(String excludeEndpointId, Uint8List bytes) async {
    for (String endpointId in _connectedDevices.keys) {
      if (endpointId != excludeEndpointId) {
        await _nearbyService.sendMessage(String.fromCharCodes(bytes), specificEndpointId: endpointId);
      }
    }
  }

  // Send system message to specific endpoint
  Future<void> _sendSystemMessageToEndpoint(String endpointId, String message) async {
    await _nearbyService.sendMessage("SYSTEM:$message", specificEndpointId: endpointId);
  }

  // Add system message
  void _addSystemMessage(String message) {
    _messages.add(ChatMessage(
      senderId: "system",
      senderName: "System",
      message: message,
      timestamp: DateTime.now(),
      isSent: false,
    ));
    notifyListeners();
  }

  // Close room (Host only)
  Future<void> closeRoom() async {
    if (!_isHost) return;

    _isRoomClosed = true;
    
    // Update room history with leave time
    if (_currentRoomHistoryId != null) {
      await _roomHistoryRepository.recordRoomLeave(
        _currentRoomHistoryId!,
        participantCount: _connectedDevices.length + 1,
      );
      debugPrint("[DB] Room close recorded in history");
    }
    
    // Notify all participants
    await _nearbyService.sendMessage("SYSTEM:ROOM_CLOSED");
    
    _addSystemMessage("Room closed by host");
    
    // Disconnect all
    await _nearbyService.stopAllEndpoints();
    await _nearbyService.stopAdvertising();
    
    _connectedDevices.clear();
    _isRoomActive = false;
    
    notifyListeners();
  }

  // Handle room closed (Guest)
  void _handleRoomClosed() {
    _isRoomClosed = true;
    _isRoomActive = false;
    _addSystemMessage("Room has been closed by the host");
    
    // Create notification for guest
    _notificationViewModel?.createNotification(
      DateTime.now().millisecondsSinceEpoch.toString(),
      '🚪 Room Closed',
      '${_roomName ?? "Room"} has been closed by the host',
      NotificationType.info,
    );
    
    // Show system notification
    _notificationService.showMessageNotification(
      senderName: 'Host',
      message: 'Room has been closed',
      roomName: _roomName ?? 'Room',
    );
    
    notifyListeners();
  }

  // Leave room (Guest only)
  Future<void> leaveRoom() async {
    if (_isHost) return;

    // Update room history with leave time
    if (_currentRoomHistoryId != null) {
      await _roomHistoryRepository.recordRoomLeave(_currentRoomHistoryId!);
      debugPrint("[DB] Room leave recorded in history");
    }

    await _nearbyService.stopAllEndpoints();
    await _nearbyService.stopDiscovery();
    
    _connectedDevices.clear();
    _isRoomActive = false;
    _messages.clear();
    
    notifyListeners();
  }

  // Send resource offer
  Future<void> sendResourceOffer({
    required String category,
    required String item,
    required int quantity,
    required String description,
  }) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      final timestamp = DateTime.now();
      final resourceId = timestamp.millisecondsSinceEpoch;
      
      // Create ResourceModel for local list
      final resource = ResourceModel(
        id: resourceId,
        type: category,
        quantity: quantity,
        status: 'active',
        timestamp: timestamp.toIso8601String(),
        deviceId: _currentUserId,
        deviceName: _currentUserName,
        senderPhoneNumber: _currentUserPhoneNumber,
        item: item,
        action: 'offer',
        category: category,
        description: description,
        responseStatus: 'pending',
      );
      
      // Add to local list
      _offeredResources.add(resource);
      notifyListeners();
      
      // Save to database
      final savedResource = SavedResourceModel(
        roomId: _currentUserId,
        type: 'offer',
        category: category,
        item: item,
        quantity: quantity,
        description: description,
        ownerName: _currentUserName!,
        ownerPhone: _currentUserPhoneNumber,
        status: 'active',
        timestamp: timestamp,
      );
      await _savedResourceRepository.saveResource(savedResource);
      debugPrint("[DB] Resource offer saved to database");
      
      
      
      // Prepare and send network message
      Map<String, dynamic> resourceData = {
        'type': 'RESOURCE_OFFER',
        'resourceId': resourceId,  // Include ID for cross-device sync
        'deviceId': _currentUserId!,
        'deviceName': _currentUserName!,
        'senderPhoneNumber': _currentUserPhoneNumber!,
        'category': category,
        'item': item,
        'quantity': quantity,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
      };

      String resourceJson = json.encode(resourceData);
      await _nearbyService.sendMessage("RESOURCE:$resourceJson");
      
      debugPrint("Resource offer sent: $item");
    } catch (e) {
      debugPrint("Error sending resource offer: $e");
      rethrow;
    }
  }

  // Send resource request
  Future<void> sendResourceRequest({
    required String category,
    required String item,
    required int quantity,
    required String description,
    required String urgency,
  }) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      final timestamp = DateTime.now();
      final resourceId = timestamp.millisecondsSinceEpoch;
      
      // Create ResourceModel for local list
      final resource = ResourceModel(
        id: resourceId,
        type: category,
        quantity: quantity,
        status: 'active',
        timestamp: timestamp.toIso8601String(),
        deviceId: _currentUserId,
        deviceName: _currentUserName,
        senderPhoneNumber: _currentUserPhoneNumber,
        item: item,
        action: 'request',
        category: category,
        description: description,
        responseStatus: 'pending',
      );
      
      // Add to local list
      _requestedResources.add(resource);
      notifyListeners();
      
      // Save to database
      final savedResource = SavedResourceModel(
        roomId: _currentUserId,
        type: 'request',
        category: category,
        item: item,
        quantity: quantity,
        description: description,
        urgency: urgency,
        ownerName: _currentUserName!,
        ownerPhone: _currentUserPhoneNumber,
        status: 'active',
        timestamp: timestamp,
      );
      await _savedResourceRepository.saveResource(savedResource);
      debugPrint("[DB] Resource request saved to database");
      
      // Send to network only if there are connected endpoints
      
      
      // Prepare and send network message
      Map<String, dynamic> resourceData = {
        'type': 'RESOURCE_REQUEST',
        'resourceId': resourceId,  // Include ID for cross-device sync
        'deviceId': _currentUserId!,
        'deviceName': _currentUserName!,
        'senderPhoneNumber': _currentUserPhoneNumber!,
        'category': category,
        'item': item,
        'quantity': quantity,
        'description': description,
        'urgency': urgency,
        'timestamp': timestamp.toIso8601String(),
      };

      String resourceJson = json.encode(resourceData);
      await _nearbyService.sendMessage("RESOURCE:$resourceJson");
      
      debugPrint("Resource request sent: $item");
    } catch (e) {
      debugPrint("Error sending resource request: $e");
      rethrow;
    }
  }

  // Delete resource offer
  Future<void> deleteResourceOffer(ResourceModel resource) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      // Remove from local list
      _offeredResources.removeWhere((r) => r.id == resource.id);
      notifyListeners();
      
      // Send to network only if there are connected endpoints
      
      // Broadcast deletion message - use the resource's original deviceId for proper matching
      Map<String, dynamic> deleteData = {
        'type': 'RESOURCE_DELETE',
        'resourceId': resource.id,
        'resourceType': 'offer',
        'deviceId': resource.deviceId,  // Use resource's deviceId, not current user's
        'deviceName': resource.deviceName,
        'item': resource.item ?? resource.type,
        'category': resource.category,
      };
      
      String deleteJson = json.encode(deleteData);
      await _nearbyService.sendMessage("RESOURCE:$deleteJson");
      debugPrint("[Resource Delete] Broadcasting: $deleteJson");
      
      // Send system message
      String deleteMessage = "$_currentUserName deleted ${resource.item ?? resource.type} offer";
      await _nearbyService.sendMessage("SYSTEM:$deleteMessage");
      _addSystemMessage(deleteMessage);
      
      debugPrint("Resource offer deleted: ${resource.item ?? resource.type}");
    } catch (e) {
      debugPrint("Error deleting resource offer: $e");
      rethrow;
    }
  }

  // Delete resource request
  Future<void> deleteResourceRequest(ResourceModel resource) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      // Remove from local list
      _requestedResources.removeWhere((r) => r.id == resource.id);
      notifyListeners();
      
      
      
      // Broadcast deletion message - use the resource's original deviceId for proper matching
      Map<String, dynamic> deleteData = {
        'type': 'RESOURCE_DELETE',
        'resourceId': resource.id,
        'resourceType': 'request',
        'deviceId': resource.deviceId,  // Use resource's deviceId, not current user's
        'deviceName': resource.deviceName,
        'item': resource.item ?? resource.type,
        'category': resource.category,
      };
      
      String deleteJson = json.encode(deleteData);
      await _nearbyService.sendMessage("RESOURCE:$deleteJson");
      debugPrint("[Resource Delete] Broadcasting: $deleteJson");
      
      // Send system message
      String deleteMessage = "$_currentUserName deleted ${resource.item ?? resource.type} request";
      await _nearbyService.sendMessage("SYSTEM:$deleteMessage");
      _addSystemMessage(deleteMessage);
      
      debugPrint("Resource request deleted: ${resource.item ?? resource.type}");
    } catch (e) {
      debugPrint("Error deleting resource request: $e");
      rethrow;
    }
  }

  // Accept resource offer
  Future<void> acceptResourceOffer(ResourceModel resource) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      // Find the resource and decrement quantity
      final index = _offeredResources.indexWhere((r) => r.id == resource.id);
      if (index != -1) {
        final newQuantity = _offeredResources[index].quantity - 1;
        
        if (newQuantity > 0) {
          // Decrease quantity by 1
          _offeredResources[index] = ResourceModel(
            id: _offeredResources[index].id,
            type: _offeredResources[index].type,
            quantity: newQuantity,
            status: _offeredResources[index].status,
            timestamp: _offeredResources[index].timestamp,
            deviceId: _offeredResources[index].deviceId,
            deviceName: _offeredResources[index].deviceName,
            senderPhoneNumber: _offeredResources[index].senderPhoneNumber,
            item: _offeredResources[index].item,
            action: _offeredResources[index].action,
            category: _offeredResources[index].category,
            description: _offeredResources[index].description,
            responseStatus: _offeredResources[index].responseStatus,
          );
        } else {
          // Remove if quantity reaches 0
          _offeredResources.removeAt(index);
        }
        
        notifyListeners();
        
        
        
        // Broadcast quantity update to all participants
        Map<String, dynamic> updateData = {
          'type': 'RESOURCE_UPDATE',
          'resourceId': resource.id,
          'deviceId': resource.deviceId,
          'item': resource.item ?? resource.type,
          'category': resource.category,
          'quantity': newQuantity,
        };
        String updateJson = json.encode(updateData);
        await _nearbyService.sendMessage("RESOURCE:$updateJson");
      }
      
      // Notify the offerer that their resource was accepted
      Map<String, dynamic> acceptNotification = {
        'type': 'RESOURCE_ACCEPTED',
        'resourceId': resource.id,
        'resourceType': resource.type,
        'acceptedBy': _currentUserName,
        'acceptedByPhone': _currentUserPhoneNumber,
        'offererDeviceId': resource.deviceId,
      };
      String notificationJson = json.encode(acceptNotification);
      await _nearbyService.sendMessage("RESOURCE:$notificationJson");
      
      // Send system message
      String acceptMessage = "$_currentUserName accepted ${resource.type} offer from ${resource.deviceName}";
      await _nearbyService.sendMessage("SYSTEM:$acceptMessage");
      _addSystemMessage(acceptMessage);
      
      notifyListeners();
      debugPrint("Resource offer accepted: ${resource.type}");
    } catch (e) {
      debugPrint("Error accepting resource offer: $e");
      rethrow;
    }
  }

  // Offer help for resource request
  Future<void> offerHelpForRequest(ResourceModel request) async {
    if (_isRoomClosed || !_isRoomActive) {
      throw Exception('Room is not active');
    }

    try {
      final timestamp = DateTime.now();
      final resourceId = timestamp.millisecondsSinceEpoch;
      
      // Create ResourceModel for the offer, linking it to the request
      final offer = ResourceModel(
        id: resourceId,
        type: request.type,
        quantity: request.quantity,
        status: 'active',
        timestamp: timestamp.toIso8601String(),
        deviceId: _currentUserId,
        deviceName: _currentUserName,
        senderPhoneNumber: _currentUserPhoneNumber,
        category: request.category,
        item: request.item,
        description: 'Offering to help with ${request.item}',
        requestId: '${request.timestamp}', // Link to original request
      );
      
      // Add to local list
      _offeredResources.add(offer);
      debugPrint("[Offer Help] Added offer to local list (requestId: ${offer.requestId})");
      notifyListeners();
      
      // Save to database
      final savedResource = SavedResourceModel(
        roomId: _currentUserId,
        type: 'offer',
        category: request.category ?? 'other',
        item: request.item ?? request.type,
        quantity: request.quantity,
        description: offer.description,
        ownerName: _currentUserName!,
        ownerPhone: _currentUserPhoneNumber,
        status: 'active',
        timestamp: timestamp,
      );
      await _savedResourceRepository.saveResource(savedResource);
      debugPrint("[DB] Help offer saved to database");
      
      
      // Prepare and send network message
      Map<String, dynamic> resourceData = {
        'type': 'RESOURCE_OFFER',
        'resourceId': resourceId,
        'deviceId': _currentUserId!,
        'deviceName': _currentUserName!,
        'senderPhoneNumber': _currentUserPhoneNumber!,
        'category': request.category,
        'item': request.item,
        'quantity': request.quantity,
        'description': offer.description,
        'timestamp': timestamp.toIso8601String(),
        'requestId': '${request.timestamp}', // Include requestId for linking
      };

      String resourceJson = json.encode(resourceData);
      await _nearbyService.sendMessage("RESOURCE:$resourceJson");
      
      // Send system message
      String helpMessage = "$_currentUserName offered to help with ${request.item} request from ${request.deviceName}";
      await _nearbyService.sendMessage("SYSTEM:$helpMessage");
      _addSystemMessage(helpMessage);
      
      debugPrint("Help offered for resource request: ${request.item} (requestId: ${request.timestamp})");
    } catch (e) {
      debugPrint("Error offering help: $e");
      rethrow;
    }
  }

  // Track if disposed
  bool _isDisposed = false;

  // Cleanup
  Future<void> cleanup() async {
    await _nearbyService.cleanup();
    
    _roomName = null;
    _currentUserId = null;
    _currentUserName = null;
    _currentUserPhoneNumber = null;
    _isHost = false;
    _isRoomActive = false;
    _isRoomClosed = false;
    _connectedDevices.clear();
    _pendingConnections.clear();
    _messages.clear();
    _offeredResources.clear();
    _requestedResources.clear();
    _discoveredEndpoints.clear();
    
    // Only notify if not disposed
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Lifecycle observer callback
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleState = state;
    debugPrint('[RoomViewModel] App lifecycle changed to: ${state.name}');
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    cleanup();
    super.dispose();
  }
}

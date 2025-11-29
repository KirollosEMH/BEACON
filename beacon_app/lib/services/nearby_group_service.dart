import 'dart:convert';
import 'dart:async';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/chat_room.dart';
import '../models/group_message.dart';
import '../models/peer_profile.dart';
import 'device_id_service.dart';

enum ConnectionRole { none, host, participant }

class NearbyGroupService {
  static final NearbyGroupService instance = NearbyGroupService._();
  NearbyGroupService._();

  final Strategy _strategy = Strategy.P2P_CLUSTER; // supports multiple

  // Streams
  final _messageController = StreamController<GroupMessage>.broadcast();
  final _roomEventController = StreamController<String>.broadcast(); // e.g. roomClosed, peerJoined:deviceId
  final _peerProfileController = StreamController<PeerProfile>.broadcast();
  final _discoveredController = StreamController<Map<String, String>>.broadcast(); // id -> endpointName

  Stream<GroupMessage> get messages => _messageController.stream;
  Stream<String> get roomEvents => _roomEventController.stream;
  Stream<PeerProfile> get peerProfiles => _peerProfileController.stream;
  Stream<Map<String, String>> get discoveredEndpoints => _discoveredController.stream;

  // State
  ConnectionRole role = ConnectionRole.none;
  String? currentRoomId;
  final Map<String, ConnectionInfo> _connectedEndpoints = {};
  bool _isAdvertising = false;
  bool _isDiscovering = false;
  bool _permissionsChecked = false; // Cache permission check result

  // serviceId must uniquely identify app
  static const String _serviceId = 'com.beaconapp.p2p';

  bool get isHost => role == ConnectionRole.host;
  bool get isParticipant => role == ConnectionRole.participant;

  Future<bool> startHosting(ChatRoom room) async {
    // Stop any existing advertising first
    if (_isAdvertising) {
      print('[NearbyGroupService] Stopping existing advertising before starting new one');
      try {
        await Nearby().stopAdvertising();
        _isAdvertising = false;
      } catch (e) {
        print('[NearbyGroupService] Error stopping existing advertising: $e');
      }
      // Reset state
      role = ConnectionRole.none;
      currentRoomId = null;
      _connectedEndpoints.clear();
    }
    
    if (role != ConnectionRole.none) {
      print('[NearbyGroupService] Cannot host while already in role $role');
      return false;
    }
    
    // Ensure all permissions are granted
    final perms = await _ensurePermissions();
    if (!perms) {
      print('[NearbyGroupService] Permissions not granted, cannot start hosting');
      return false;
    }
    
    currentRoomId = room.id;
    role = ConnectionRole.host;
    print('[NearbyGroupService] Starting advertising with name="${room.name}" serviceId=$_serviceId');
    try {
      final ok = await Nearby().startAdvertising(
        room.name, // Use room name as endpoint name for easy identification
        _strategy,
        serviceId: _serviceId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
      _isAdvertising = ok;
      print('[NearbyGroupService] Hosting room ${room.id} started=$ok');
      if (!ok) {
        print('[NearbyGroupService] Advertising returned false but room state preserved');
      }
      return ok;
    } catch (e) {
      print('[NearbyGroupService] Hosting failed: $e');
      // Keep room state even if advertising fails - user can still send messages locally
      // and the room is already created in database
      _isAdvertising = false;
      print('[NearbyGroupService] Room state preserved despite advertising failure');
      return false;
    }
  }

  Future<void> stopDiscovery() async {
    try {
      await Nearby().stopDiscovery();
      _isDiscovering = false;
      print('[NearbyGroupService] Discovery stopped');
    } catch (e) {
      print('[NearbyGroupService] Error stopping discovery: $e');
    }
  }

  Future<bool> startDiscovery() async {
    // Stop any existing discovery first
    if (_isDiscovering) {
      print('[NearbyGroupService] Stopping existing discovery before starting new one');
      try {
        await Nearby().stopDiscovery();
        _isDiscovering = false;
      } catch (e) {
        print('[NearbyGroupService] Error stopping existing discovery: $e');
      }
    }
    
    final perms = await _ensurePermissions();
    if (!perms) {
      print('[NearbyGroupService] Discovery failed - permissions denied');
      return false;
    }
    print('[NearbyGroupService] Starting discovery with serviceId=$_serviceId');
    try {
      final ok = await Nearby().startDiscovery(
        'discoverer',
        _strategy,
        serviceId: _serviceId,
        onEndpointFound: (id, userName, serviceId) {
          print('[NearbyGroupService] *** ENDPOINT FOUND *** id=$id userName=$userName serviceId=$serviceId');
          _discoveredController.add({'id': id, 'name': userName});
        },
        onEndpointLost: (id) {
          print('[NearbyGroupService] Endpoint lost $id');
        },
      );
      _isDiscovering = ok;
      print('[NearbyGroupService] Discovery started=$ok, isAdvertising=$_isAdvertising, role=$role');
      return ok;
    } catch (e) {
      print('[NearbyGroupService] Discovery failed: $e');
      _isDiscovering = false;
      return false;
    }
  }

  Future<void> requestConnection(String endpointId) async {
    if (role != ConnectionRole.none) {
      print('[NearbyGroupService] Already in role=$role cannot request connection');
      return;
    }
    final perms = await _ensurePermissions();
    if (!perms) return;
    try {
      await Nearby().requestConnection(
        'participant',
        endpointId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
    } catch (e) {
      print('[NearbyGroupService] requestConnection error: $e');
    }
  }

  void _onConnectionInitiated(String id, ConnectionInfo info) {
    print('[NearbyGroupService] Connection initiated id=$id endpointName=${info.endpointName}');
    _connectedEndpoints[id] = info; // store full info
    Nearby().acceptConnection(
      id,
      onPayLoadRecieved: (endpointId, payload) {
        _handlePayload(endpointId, payload);
      },
      onPayloadTransferUpdate: (endpointId, update) {
        // future: track file progress
      },
    );
  }

  void _onConnectionResult(String id, Status status) {
    print('[NearbyGroupService] Connection result id=$id status=$status');
    if (status == Status.CONNECTED) {
      // Determine role based on existing state; if host we keep role, else participant
      if (role == ConnectionRole.none) {
        role = ConnectionRole.participant;
        currentRoomId = _connectedEndpoints[id]?.endpointName;
      }
      // Emit peer joined event
      _roomEventController.add('peerJoined:$id');
      
      // Send our profile to the newly connected peer
      _sendProfile(id);
      
      // If we're the host, send our profile to all other connected peers
      // so everyone stays in sync
      if (role == ConnectionRole.host) {
        for (final otherEndpointId in _connectedEndpoints.keys) {
          if (otherEndpointId != id) {
            print('[NearbyGroupService] Broadcasting new peer to $otherEndpointId');
          }
        }
      }
    }
  }

  void _onDisconnected(String id) {
    print('[NearbyGroupService] Disconnected id=$id');
    _connectedEndpoints.remove(id);
  }

  Future<void> _sendProfile(String endpointId) async {
    final deviceId = await DeviceIdService.instance.getDeviceId();
    final shortId = await DeviceIdService.instance.getShortDeviceId();
    final profile = PeerProfile(
      deviceId: deviceId,
      displayName: 'User-$shortId',
      bloodType: null,
      primaryPhone: null,
      lastSeen: DateTime.now(),
    );
    final envelope = jsonEncode({
      'type': 'profile',
      'data': profile.toMap(),
    });
    print('[NearbyGroupService] Sending profile to $endpointId');
    await _sendBytes(endpointId, envelope);
  }

  Future<void> sendMessage(String text) async {
    if (currentRoomId == null) {
      print('[NearbyGroupService] Cannot send message - no room ID');
      return;
    }
    final deviceId = await DeviceIdService.instance.getDeviceId();
    final msg = GroupMessage(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      roomId: currentRoomId!,
      senderDeviceId: deviceId,
      senderName: 'Me',
      body: text,
      timestamp: DateTime.now(),
      status: GroupMessageStatus.pending,
    );
    print('[NearbyGroupService] Emitting message (pending): ${msg.id} - ${msg.body}');
    _messageController.add(msg);
    final payload = jsonEncode({
      'type': 'message',
      'data': msg.toMap(),
    });
    for (final endpointId in _connectedEndpoints.keys) {
      await _sendBytes(endpointId, payload);
    }
    // locally mark as sent
    print('[NearbyGroupService] Emitting message (sent): ${msg.id}');
    _messageController.add(msg.copyWith(status: GroupMessageStatus.sent));
  }

  Future<void> closeRoom() async {
    if (!isHost || currentRoomId == null) return;
    final payload = jsonEncode({'type': 'close', 'roomId': currentRoomId});
    for (final endpointId in _connectedEndpoints.keys) {
      await _sendBytes(endpointId, payload);
    }
    _roomEventController.add('roomClosed:${currentRoomId!}');
    await stopAll();
  }

  Future<void> leaveRoom() async {
    await stopAll();
    _roomEventController.add('leftRoom');
  }

  Future<void> stopAll() async {
    try { 
      await Nearby().stopDiscovery();
      _isDiscovering = false;
    } catch (_) {}
    try { 
      await Nearby().stopAdvertising();
      _isAdvertising = false;
    } catch (_) {}
    role = ConnectionRole.none;
    currentRoomId = null;
    _connectedEndpoints.clear();
    print('[NearbyGroupService] Stopped all nearby activities');
  }

  void _handlePayload(String endpointId, Payload payload) async {
    if (payload.type == PayloadType.BYTES) {
      final dataStr = String.fromCharCodes(payload.bytes!);
      try {
        final jsonObj = jsonDecode(dataStr);
        switch (jsonObj['type']) {
          case 'profile':
            final profileData = Map<String, dynamic>.from(jsonObj['data']);
            // Use the endpoint ID as the actual device ID for tracking connections
            profileData['deviceId'] = endpointId;
            final profile = PeerProfile.fromMap(profileData);
            print('[NearbyGroupService] Received profile from $endpointId: ${profile.displayName}');
            _peerProfileController.add(profile);
            
            // If we're the host, relay the profile to all other connected peers
            if (role == ConnectionRole.host) {
              print('[NearbyGroupService] Relaying profile to other peers');
              for (final otherEndpointId in _connectedEndpoints.keys) {
                if (otherEndpointId != endpointId) {
                  await _sendBytes(otherEndpointId, dataStr);
                }
              }
            }
            break;
          case 'message':
            final message = GroupMessage.fromMap(Map<String, dynamic>.from(jsonObj['data']));
            _messageController.add(message.copyWith(status: GroupMessageStatus.delivered));
            // send ack back
            final ack = jsonEncode({'type': 'ack', 'id': message.id});
            await _sendBytes(endpointId, ack);
            
            // If we're the host, relay the message to all other connected peers
            if (role == ConnectionRole.host) {
              print('[NearbyGroupService] Relaying message to other peers');
              for (final otherEndpointId in _connectedEndpoints.keys) {
                if (otherEndpointId != endpointId) {
                  await _sendBytes(otherEndpointId, dataStr);
                }
              }
            }
            break;
          case 'ack':
            final id = jsonObj['id'] as String?;
            if (id != null) {
              // update status to delivered (already emitted sent earlier)
              final deviceId = await DeviceIdService.instance.getDeviceId();
              _messageController.add(GroupMessage(
                id: id,
                roomId: currentRoomId ?? '',
                senderDeviceId: deviceId,
                senderName: 'Me',
                body: '',
                timestamp: DateTime.now(),
                status: GroupMessageStatus.delivered,
              ));
            }
            break;
          case 'close':
            final roomId = jsonObj['roomId'] as String?;
            if (roomId != null) {
              print('[NearbyGroupService] Received room close event for $roomId');
              _roomEventController.add('roomClosed:$roomId');
              await stopAll();
            }
            break;
        }
      } catch (e) {
        print('[NearbyGroupService] Failed to parse payload: $e');
      }
    }
  }

  Future<void> _sendBytes(String endpointId, String data) async {
    try {
      await Nearby().sendBytesPayload(endpointId, utf8.encode(data));
      print('[NearbyGroupService] Sent bytes to $endpointId length=${data.length}');
    } catch (e) {
      print('[NearbyGroupService] sendBytes error: $e');
    }
  }

  void dispose() {
    _messageController.close();
    _roomEventController.close();
    _peerProfileController.close();
    _discoveredController.close();
  }

  Future<bool> _ensurePermissions() async {
    // If already checked this session, skip the slow checks
    if (_permissionsChecked) {
      print('[NearbyGroupService] ✓ Using cached permission status');
      return true;
    }
    
    // Base permissions for all Android versions
    final List<Permission> needed = [
      Permission.location,
    ];
    
    // Android 12+ (API 31+) requires new Bluetooth permissions
    // For older versions, the old BLUETOOTH and BLUETOOTH_ADMIN in manifest are sufficient
    bool isAndroid12Plus = false;
    try {
      // Try to check if these permissions are available (Android 12+)
      final status = await Permission.bluetoothAdvertise.status;
      isAndroid12Plus = status == PermissionStatus.granted || 
                        status == PermissionStatus.denied || 
                        status == PermissionStatus.restricted ||
                        status == PermissionStatus.limited;
      
      if (isAndroid12Plus) {
        // On Android 12+, use granular Bluetooth permissions (NOT Permission.bluetooth)
        needed.addAll([
          Permission.bluetoothAdvertise,
          Permission.bluetoothConnect,
          Permission.bluetoothScan,
          Permission.nearbyWifiDevices,
        ]);
        print('[NearbyGroupService] Android 12+ detected, requesting new Bluetooth permissions');
      } else {
        // On older Android, use legacy bluetooth permission
        needed.add(Permission.bluetooth);
        print('[NearbyGroupService] Android <12 detected, using legacy Bluetooth permissions');
      }
    } catch (e) {
      // On older Android, use legacy bluetooth permission
      needed.add(Permission.bluetooth);
      print('[NearbyGroupService] Running on Android <12, using legacy Bluetooth permissions');
    }
    
    print('[NearbyGroupService] Checking ${needed.length} permissions...');
    
    // Request permissions and check results
    bool allGranted = true;
    final List<String> missingPermissions = [];
    
    for (final permission in needed) {
      try {
        final status = await permission.status;
        if (status.isGranted) {
          print('[NearbyGroupService] ✓ ${permission.toString()} already granted');
        } else {
          print('[NearbyGroupService] Requesting ${permission.toString()}...');
          final result = await permission.request();
          if (result.isGranted) {
            print('[NearbyGroupService] ✓ ${permission.toString()} granted');
          } else {
            print('[NearbyGroupService] ✗ ${permission.toString()} denied: $result');
            missingPermissions.add(permission.toString());
            allGranted = false;
          }
        }
      } catch (e) {
        // Permission not available on this Android version
        print('[NearbyGroupService] ⚠ ${permission.toString()} not available (OK for older Android)');
      }
    }
    
    if (!allGranted) {
      print('[NearbyGroupService] ✗ Missing permissions: ${missingPermissions.join(", ")}');
      print('[NearbyGroupService] ✗ Please grant all permissions in Settings > Apps > beacon_app > Permissions');
      return false;
    }
    
    final locEnabled = await Permission.location.serviceStatus.isEnabled;
    print('[NearbyGroupService] Location service: ${locEnabled ? "enabled" : "DISABLED"}');
    if (!locEnabled) {
      print('[NearbyGroupService] ✗ Location service disabled - please enable in settings');
      return false;
    }
    
    _permissionsChecked = true; // Cache the result
    print('[NearbyGroupService] ✓ All permissions granted and location enabled');
    return true;
  }
}
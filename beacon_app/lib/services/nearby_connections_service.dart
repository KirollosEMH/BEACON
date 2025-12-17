import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:location/location.dart' as loc;

class NearbyConnectionsService {
  static final NearbyConnectionsService _instance = NearbyConnectionsService._internal();
  factory NearbyConnectionsService() => _instance;
  NearbyConnectionsService._internal();

  final Strategy strategy = Strategy.P2P_CLUSTER;
  final Nearby _nearby = Nearby();
  
  // Callbacks
  Function(String id, String name, String serviceId)? onEndpointFound;
  Function(String id)? onEndpointLost;
  Function(String id, ConnectionInfo info)? onConnectionInitiated;
  Function(String id, Status status)? onConnectionResult;
  Function(String id)? onDisconnected;
  Function(String endpointId, Uint8List bytes)? onPayloadReceived;

  bool isAdvertising = false;
  bool isDiscovering = false;
  Map<String, ConnectionInfo> connectedEndpoints = {};
  
  // Cache permission status to avoid repeated checks
  bool? _permissionsGranted;
  DateTime? _lastPermissionCheck;
  static const _permissionCacheDuration = Duration(minutes: 5);

  // Check and request all necessary permissions (with caching)
  Future<bool> checkAndRequestPermissions({bool forceRecheck = false}) async {
    // Return cached result if still valid
    if (!forceRecheck && 
        _permissionsGranted != null && 
        _lastPermissionCheck != null &&
        DateTime.now().difference(_lastPermissionCheck!) < _permissionCacheDuration) {
      debugPrint("Using cached permission status: $_permissionsGranted");
      return _permissionsGranted!;
    }
    
    try {
      // Request all permissions in parallel for speed
      final results = await Future.wait([
        Permission.locationWhenInUse.request(),
        Permission.bluetoothAdvertise.request(),
        Permission.bluetoothConnect.request(),
        Permission.bluetoothScan.request(),
        Permission.nearbyWifiDevices.request(),
      ]);
      
      // Check location permission (required)
      if (!results[0].isGranted) {
        debugPrint("Location permission not granted");
        _permissionsGranted = false;
        _lastPermissionCheck = DateTime.now();
        return false;
      }

      // Check if location service is enabled (do this in background)
      loc.Location location = loc.Location();
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          debugPrint("Location service not enabled");
          _permissionsGranted = false;
          _lastPermissionCheck = DateTime.now();
          return false;
        }
      }

      debugPrint("Location: ${results[0].isGranted}");
      debugPrint("Bluetooth Advertise: ${results[1].isGranted}");
      debugPrint("Bluetooth Connect: ${results[2].isGranted}");
      debugPrint("Bluetooth Scan: ${results[3].isGranted}");

      _permissionsGranted = true;
      _lastPermissionCheck = DateTime.now();
      return true;
    } catch (e) {
      debugPrint("Error checking permissions: $e");
      _permissionsGranted = false;
      _lastPermissionCheck = DateTime.now();
      return false;
    }
  }
  
  // Quick permission check (uses cache, doesn't request)
  Future<bool> hasPermissions() async {
    if (_permissionsGranted == true && 
        _lastPermissionCheck != null &&
        DateTime.now().difference(_lastPermissionCheck!) < _permissionCacheDuration) {
      return true;
    }
    
    // Quick check without requesting
    final locationGranted = await Permission.locationWhenInUse.isGranted;
    return locationGranted;
  }

  // Start advertising (Host creates a room)
  Future<bool> startAdvertising({
    required String userName,
    required Function(String id, ConnectionInfo info) onConnectionInit,
    required Function(String id, Status status) onConnectionRes,
    required Function(String id) onDisconnect,
  }) async {
    try {
      bool permissionsGranted = await checkAndRequestPermissions();
      if (!permissionsGranted) {
        debugPrint("Permissions not granted");
        return false;
      }

      bool result = await _nearby.startAdvertising(
        userName,
        strategy,
        onConnectionInitiated: (id, info) {
          debugPrint("Connection initiated: $id with name: ${info.endpointName}");
          // Store connection info immediately
          connectedEndpoints[id] = info;
          onConnectionInit(id, info);
          if (onConnectionInitiated != null) {
            onConnectionInitiated!(id, info);
          }
        },
        onConnectionResult: (id, status) {
          debugPrint("Connection result: $id - ${status.name}");
          if (status != Status.CONNECTED) {
            // Remove connection info if not connected
            connectedEndpoints.remove(id);
          }
          onConnectionRes(id, status);
          if (onConnectionResult != null) {
            onConnectionResult!(id, status);
          }
        },
        onDisconnected: (id) {
          debugPrint("Disconnected: $id");
          connectedEndpoints.remove(id);
          onDisconnect(id);
          if (onDisconnected != null) {
            onDisconnected!(id);
          }
        },
      );

      isAdvertising = result;
      debugPrint("Start advertising: $result");
      return result;
    } catch (e) {
      debugPrint("Error starting advertising: $e");
      return false;
    }
  }

  // Stop advertising
  Future<void> stopAdvertising() async {
    await _nearby.stopAdvertising();
    isAdvertising = false;
    debugPrint("Stopped advertising");
  }

  // Start discovery (Join existing rooms)
  Future<bool> startDiscovery({
    required String userName,
    required Function(String id, String name, String serviceId) onEndpointDiscovered,
    required Function(String id) onEndpointGone,
  }) async {
    try {
      bool permissionsGranted = await checkAndRequestPermissions();
      if (!permissionsGranted) {
        debugPrint("Permissions not granted");
        return false;
      }

      bool result = await _nearby.startDiscovery(
        userName,
        strategy,
        onEndpointFound: (id, name, serviceId) {
          debugPrint("Endpoint found: $id - $name");
          onEndpointDiscovered(id, name, serviceId);
          if (onEndpointFound != null) {
            onEndpointFound!(id, name, serviceId);
          }
        },
        onEndpointLost: (id) {
          debugPrint("Endpoint lost: $id");
          if (id != null) {
            onEndpointGone(id);
            if (onEndpointLost != null) {
              onEndpointLost!(id);
            }
          }
        },
      );

      isDiscovering = result;
      debugPrint("Start discovery: $result");
      return result;
    } catch (e) {
      debugPrint("Error starting discovery: $e");
      return false;
    }
  }

  // Stop discovery
  Future<void> stopDiscovery() async {
    await _nearby.stopDiscovery();
    isDiscovering = false;
    debugPrint("Stopped discovery");
  }

  // Request connection to discovered endpoint
  Future<void> requestConnection({
    required String userName,
    required String endpointId,
    required Function(String id, ConnectionInfo info) onConnectionInit,
    required Function(String id, Status status) onConnectionRes,
    required Function(String id) onDisconnect,
  }) async {
    try {
      await _nearby.requestConnection(
        userName,
        endpointId,
        onConnectionInitiated: (id, info) {
          debugPrint("Connection initiated: $id with name: ${info.endpointName}");
          // Store connection info immediately
          connectedEndpoints[id] = info;
          onConnectionInit(id, info);
          if (onConnectionInitiated != null) {
            onConnectionInitiated!(id, info);
          }
        },
        onConnectionResult: (id, status) {
          debugPrint("Connection result: $id - ${status.name}");
          if (status != Status.CONNECTED) {
            // Remove connection info if not connected
            connectedEndpoints.remove(id);
          }
          onConnectionRes(id, status);
          if (onConnectionResult != null) {
            onConnectionResult!(id, status);
          }
        },
        onDisconnected: (id) {
          debugPrint("Disconnected: $id");
          connectedEndpoints.remove(id);
          onDisconnect(id);
          if (onDisconnected != null) {
            onDisconnected!(id);
          }
        },
      );
    } catch (e) {
      debugPrint("Error requesting connection: $e");
    }
  }

  // Accept connection
  Future<bool> acceptConnection(String endpointId) async {
    try {
      bool result = await _nearby.acceptConnection(
        endpointId,
        onPayLoadRecieved: (endpointId, payload) {
          debugPrint("Payload received from $endpointId");
          if (payload.type == PayloadType.BYTES && payload.bytes != null) {
            if (onPayloadReceived != null) {
              onPayloadReceived!(endpointId, payload.bytes!);
            }
          }
        },
      );
      debugPrint("Accept connection: $result");
      return result;
    } catch (e) {
      debugPrint("Error accepting connection: $e");
      return false;
    }
  }

  // Reject connection
  Future<bool> rejectConnection(String endpointId) async {
    try {
      bool result = await _nearby.rejectConnection(endpointId);
      debugPrint("Reject connection: $result");
      return result;
    } catch (e) {
      debugPrint("Error rejecting connection: $e");
      return false;
    }
  }

  // Send bytes payload (message)
  Future<void> sendMessage(String message, {String? specificEndpointId}) async {
    try {
      Uint8List bytes = Uint8List.fromList(message.codeUnits);
      
      if (specificEndpointId != null) {
        // Send to specific endpoint
        await _nearby.sendBytesPayload(specificEndpointId, bytes);
        debugPrint("Message sent to $specificEndpointId: $message");
      } else {
        // Send to all connected endpoints
        for (String endpointId in connectedEndpoints.keys) {
          await _nearby.sendBytesPayload(endpointId, bytes);
          debugPrint("Message sent to $endpointId: $message");
        }
      }
    } catch (e) {
      debugPrint("Error sending message: $e");
    }
  }

  // Disconnect from specific endpoint
  Future<void> disconnectFromEndpoint(String endpointId) async {
    try {
      await _nearby.disconnectFromEndpoint(endpointId);
      connectedEndpoints.remove(endpointId);
      debugPrint("Disconnected from $endpointId");
    } catch (e) {
      debugPrint("Error disconnecting from endpoint: $e");
    }
  }

  // Stop all endpoints (close room)
  Future<void> stopAllEndpoints() async {
    try {
      await _nearby.stopAllEndpoints();
      connectedEndpoints.clear();
      debugPrint("Stopped all endpoints");
    } catch (e) {
      debugPrint("Error stopping all endpoints: $e");
    }
  }

  // Cleanup
  Future<void> cleanup() async {
    await stopAdvertising();
    await stopDiscovery();
    await stopAllEndpoints();
    connectedEndpoints.clear();
    isAdvertising = false;
    isDiscovering = false;
  }
}

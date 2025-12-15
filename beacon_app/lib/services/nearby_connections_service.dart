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

  // Check and request all necessary permissions
  Future<bool> checkAndRequestPermissions() async {
    try {
      // Request location permission (required for all Android versions)
      var locationStatus = await Permission.locationWhenInUse.request();
      if (!locationStatus.isGranted) {
        debugPrint("Location permission not granted");
        return false;
      }

      // Request Bluetooth permissions for Android 12+ (API 31+)
      await Permission.bluetoothAdvertise.request();
      await Permission.bluetoothConnect.request();
      await Permission.bluetoothScan.request();

      // Request Nearby WiFi Devices permission for Android 13+ (API 33+)
      await Permission.nearbyWifiDevices.request();

      // Check if location service is enabled
      loc.Location location = loc.Location();
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          debugPrint("Location service not enabled");
          return false;
        }
      }

      // Verify critical permissions are granted
      bool locationGranted = await Permission.locationWhenInUse.isGranted;
      
      // For Android 12+, check Bluetooth permissions
      bool bluetoothAdvertiseGranted = await Permission.bluetoothAdvertise.isGranted;
      bool bluetoothConnectGranted = await Permission.bluetoothConnect.isGranted;
      bool bluetoothScanGranted = await Permission.bluetoothScan.isGranted;

      debugPrint("Location: $locationGranted");
      debugPrint("Bluetooth Advertise: $bluetoothAdvertiseGranted");
      debugPrint("Bluetooth Connect: $bluetoothConnectGranted");
      debugPrint("Bluetooth Scan: $bluetoothScanGranted");

      // At minimum, we need location and basic bluetooth permissions
      if (!locationGranted) {
        debugPrint("Critical permissions not granted");
        return false;
      }

      return true;
    } catch (e) {
      debugPrint("Error checking permissions: $e");
      return false;
    }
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

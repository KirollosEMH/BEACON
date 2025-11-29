import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../models/chat_room.dart';
import '../../models/group_message.dart';
import '../../models/peer_profile.dart';
import '../repositories/chat_room_repository.dart';
import '../repositories/group_message_repository.dart';
import '../repositories/peer_profile_repository.dart';
import '../../services/nearby_group_service.dart';
import '../../services/device_id_service.dart';

class GroupChatViewModel extends ChangeNotifier {
  final _roomRepo = ChatRoomRepository();
  final _msgRepo = GroupMessageRepository();
  final _peerRepo = PeerProfileRepository();
  final _nearby = NearbyGroupService.instance;

  ChatRoom? currentRoom;
  List<GroupMessage> messages = [];
  List<PeerProfile> peers = [];
  List<Map<String, String>> discovered = []; // {'id':..., 'name':...}
  bool loading = false;

  StreamSubscription? _msgSub;
  StreamSubscription? _peerSub;
  StreamSubscription? _roomEventSub;
  StreamSubscription? _discoverSub;

  Future<void> initialize() async {
    // Check if there's an active room in the database
    final activeRooms = await _roomRepo.activeRooms();
    
    if (activeRooms.isNotEmpty) {
      final activeRoom = activeRooms.first;
      currentRoom = activeRoom;
      
      final myDeviceId = await DeviceIdService.instance.getDeviceId();
      // If we're the host, restart advertising so others can find us
      if (activeRoom.hostDeviceId == myDeviceId) {
        debugPrint('[GroupChatVM] Restoring host - restarting advertising');
        await _nearby.startHosting(activeRoom);
        // Add host as peer
        final shortId = await DeviceIdService.instance.getShortDeviceId();
        final hostPeer = PeerProfile(
          deviceId: myDeviceId,
          displayName: 'Me-$shortId (Host)',
          bloodType: null,
          primaryPhone: null,
          lastSeen: DateTime.now(),
        );
        peers.add(hostPeer);
        await _peerRepo.upsert(hostPeer);
      } else {
        // Participant - just restore state without reconnecting
        _nearby.currentRoomId = activeRoom.id;
        _nearby.role = ConnectionRole.participant;
      }
      
      // Load messages for this room
      messages = await _msgRepo.forRoom(activeRoom.id);
      // Load all peers
      peers = await _peerRepo.all();
      debugPrint('[GroupChatVM] Restored active room: ${activeRoom.name} (${_nearby.role.name}) with ${messages.length} messages');
      _bindStreams();
      notifyListeners();
    }
  }

  Future<void> hostRoom(String name, String hostDeviceId) async {
    if (currentRoom != null) return;
    final myDeviceId = await DeviceIdService.instance.getDeviceId();
    final shortId = await DeviceIdService.instance.getShortDeviceId();
    final room = ChatRoom(
      id: '${myDeviceId}_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      hostDeviceId: myDeviceId,
      createdAt: DateTime.now(),
      isHost: true, // Host flag
    );
    await _roomRepo.createRoom(room);
    final ok = await _nearby.startHosting(room);
    if (ok) {
      currentRoom = room;
      // Add host as first peer
      final hostPeer = PeerProfile(
        deviceId: myDeviceId,
        displayName: 'Me-$shortId (Host)',
        bloodType: null,
        primaryPhone: null,
        lastSeen: DateTime.now(),
      );
      peers.add(hostPeer);
      await _peerRepo.upsert(hostPeer);
      _bindStreams();
      debugPrint('[GroupChatVM] Hosting room ${room.id}');
      notifyListeners();
    }
  }

  Future<void> discoverRooms() async {
    // Clear old discovered endpoints
    discovered.clear();
    debugPrint('[GroupChatVM] Cleared old discovered endpoints, starting fresh discovery');
    // Bind streams first to receive discovered endpoints
    _bindStreams();
    await _nearby.startDiscovery();
    debugPrint('[GroupChatVM] Discovery started, streams bound');
    notifyListeners();
  }

  Future<void> joinEndpoint(String endpointId, String roomName) async {
    // Stop discovery first
    await _nearby.stopDiscovery();
    await _nearby.requestConnection(endpointId);
    
    final myDeviceId = await DeviceIdService.instance.getDeviceId();
    final shortId = await DeviceIdService.instance.getShortDeviceId();
    
    // Create room entry for the participant and save to database
    currentRoom = ChatRoom(
      id: roomName,
      name: roomName,
      hostDeviceId: endpointId,
      createdAt: DateTime.now(),
      isHost: false, // Participant flag
    );
    await _roomRepo.createRoom(currentRoom!);
    
    // Add participant as peer
    final participantPeer = PeerProfile(
      deviceId: myDeviceId,
      displayName: 'Me-$shortId',
      bloodType: null,
      primaryPhone: null,
      lastSeen: DateTime.now(),
    );
    peers.add(participantPeer);
    await _peerRepo.upsert(participantPeer);
    
    _bindStreams();
    debugPrint('[GroupChatVM] Joined room $roomName as participant');
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    debugPrint('[GroupChatVM] Sending message: $text');
    await _nearby.sendMessage(text.trim());
    debugPrint('[GroupChatVM] Message sent. Current messages count: ${messages.length}');
  }

  Future<void> closeRoom() async {
    await _nearby.closeRoom();
    if (currentRoom != null) {
      await _roomRepo.closeRoom(currentRoom!.id);
      currentRoom = null; // Clear current room
      messages.clear();
      peers.clear();
      debugPrint('[GroupChatVM] Room closed and cleared');
      notifyListeners();
    }
  }

  Future<void> leaveRoom() async {
    await _nearby.leaveRoom();
    currentRoom = null;
    messages.clear();
    peers.clear();
    debugPrint('[GroupChatVM] Left room');
    notifyListeners();
  }

  void _bindStreams() {
    _msgSub?.cancel();
    _peerSub?.cancel();
    _roomEventSub?.cancel();
    _discoverSub?.cancel();
    _msgSub = _nearby.messages.listen((m) async {
      debugPrint('[GroupChatVM] Received message: ${m.id} - ${m.body} - ${m.status.name}');
      final existingIndex = messages.indexWhere((x) => x.id == m.id);
      
      if (existingIndex != -1) {
        // Message already exists - update status
        messages[existingIndex] = messages[existingIndex].copyWith(status: m.status);
        debugPrint('[GroupChatVM] Updated message status: ${m.id} -> ${m.status.name}');
      } else if (m.body.isNotEmpty) {
        // New message with content - add it
        messages.add(m);
        try {
          await _msgRepo.add(m);
          debugPrint('[GroupChatVM] Message added: ${m.id} - ${m.body}');
        } catch (e) {
          debugPrint('[GroupChatVM] Error saving message: $e');
        }
      }
      notifyListeners();
    });
    _peerSub = _nearby.peerProfiles.listen((p) async {
      debugPrint('[GroupChatVM] Received peer profile: ${p.deviceId} - ${p.displayName}');
      peers.removeWhere((x) => x.deviceId == p.deviceId);
      peers.add(p);
      await _peerRepo.upsert(p);
      debugPrint('[GroupChatVM] Peers count: ${peers.length}');
      notifyListeners();
    });
    _roomEventSub = _nearby.roomEvents.listen((event) async {
      debugPrint('[GroupChatVM] RoomEvent $event');
      if (event.startsWith('roomClosed:')) {
        final roomId = event.split(':')[1];
        if (currentRoom != null && currentRoom!.id == roomId) {
          // Clear room for participants when host closes
          await _roomRepo.closeRoom(roomId);
          currentRoom = null;
          messages.clear();
          peers.clear();
          debugPrint('[GroupChatVM] Room closed by host, cleared local state');
          notifyListeners();
        }
      }
    });
    _discoverSub = _nearby.discoveredEndpoints.listen((map) {
      final id = map['id'];
      final name = map['name'];
      debugPrint('[GroupChatVM] Discovered endpoint: id=$id, name=$name');
      if (id == null) return;
      discovered.removeWhere((e) => e['id'] == id);
      discovered.add(map);
      debugPrint('[GroupChatVM] Total discovered endpoints: ${discovered.length}');
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    _peerSub?.cancel();
    _roomEventSub?.cancel();
    _discoverSub?.cancel();
    super.dispose();
  }
}
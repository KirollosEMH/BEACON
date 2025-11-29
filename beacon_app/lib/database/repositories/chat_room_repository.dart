import '../dao/chat_room_dao.dart';
import '../../models/chat_room.dart';

class ChatRoomRepository {
  final _dao = ChatRoomDao.instance;

  Future<void> createRoom(ChatRoom room) => _dao.insert(room);
  Future<List<ChatRoom>> activeRooms() => _dao.getAllActive();
  Future<void> closeRoom(String id) => _dao.updateStatus(id, RoomStatus.closed);
  Future<ChatRoom?> get(String id) => _dao.getById(id);
}
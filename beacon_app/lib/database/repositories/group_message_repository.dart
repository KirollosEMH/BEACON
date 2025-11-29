import '../dao/group_message_dao.dart';
import '../../models/group_message.dart';

class GroupMessageRepository {
  final _dao = GroupMessageDao.instance;

  Future<void> add(GroupMessage message) => _dao.insert(message);
  Future<void> updateStatus(String id, GroupMessageStatus status) => _dao.updateStatus(id, status);
  Future<List<GroupMessage>> forRoom(String roomId) => _dao.getByRoom(roomId);
}
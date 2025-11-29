import '../dao/peer_profile_dao.dart';
import '../../models/peer_profile.dart';

class PeerProfileRepository {
  final _dao = PeerProfileDao.instance;

  Future<void> upsert(PeerProfile profile) => _dao.upsert(profile);
  Future<PeerProfile?> get(String deviceId) => _dao.getById(deviceId);
  Future<List<PeerProfile>> all() => _dao.getAll();
}
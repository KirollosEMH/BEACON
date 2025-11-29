import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static final DeviceIdService instance = DeviceIdService._();
  DeviceIdService._();

  static const _key = 'device_unique_id';
  String? _cachedId;

  /// Gets or generates a unique device ID that persists across app restarts
  Future<String> getDeviceId() async {
    if (_cachedId != null) return _cachedId!;

    final prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString(_key);

    if (id == null) {
      // Generate new UUID
      id = const Uuid().v4();
      await prefs.setString(_key, id);
      print('[DeviceIdService] Generated new device ID: $id');
    } else {
      print('[DeviceIdService] Loaded existing device ID: $id');
    }

    _cachedId = id;
    return id;
  }

  /// Gets a short version of the device ID (first 8 characters)
  Future<String> getShortDeviceId() async {
    final fullId = await getDeviceId();
    return fullId.substring(0, 8);
  }
}

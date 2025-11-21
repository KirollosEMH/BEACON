import '../dao/user_dao.dart';
import '../models/user_model.dart';

class UserRepository {
  final UserDao _userDao = UserDao();

  Future<int> createUser(UserModel user) async {
    return await _userDao.insertUser(user);
  }

  Future<UserModel?> getUser() async {
    return await _userDao.getUser();
  }

  Future<int> updateUser(UserModel user) async {
    return await _userDao.updateUser(user);
  }

  Future<int> deleteUser(int id) async {
    return await _userDao.deleteUser(id);
  }

  Future<int> addEmergencyContact(EmergencyContactModel contact) async {
    return await _userDao.insertEmergencyContact(contact);
  }

  Future<List<EmergencyContactModel>> getEmergencyContacts(int userId) async {
    return await _userDao.getEmergencyContacts(userId);
  }

  Future<int> updateEmergencyContact(EmergencyContactModel contact) async {
    return await _userDao.updateEmergencyContact(contact);
  }

  Future<int> deleteEmergencyContact(int id) async {
    return await _userDao.deleteEmergencyContact(id);
  }

  Future<void> reorderEmergencyContacts(List<EmergencyContactModel> contacts) async {
    await _userDao.updateEmergencyContactsOrder(contacts);
  }
}

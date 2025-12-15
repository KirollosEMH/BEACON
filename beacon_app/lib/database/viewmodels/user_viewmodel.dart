import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _repository = UserRepository();
  
  UserModel? _user;
  List<EmergencyContactModel> _emergencyContacts = [];
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  List<EmergencyContactModel> get emergencyContacts => _emergencyContacts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Check if user profile is complete
  bool get isProfileComplete {
    if (_user == null) return false;
    return _user!.name.isNotEmpty && 
           _user!.bloodType.isNotEmpty && 
           _user!.primaryPhone.isNotEmpty;
  }

  // Get missing profile fields
  List<String> get missingFields {
    List<String> missing = [];
    if (_user == null) {
      return ['Complete profile'];
    }
    if (_user!.name.isEmpty) missing.add('Name');
    if (_user!.bloodType.isEmpty) missing.add('Blood Type');
    if (_user!.primaryPhone.isEmpty) missing.add('Phone Number');
    return missing;
  }

  Future<void> loadUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _repository.getUser();
      if (_user != null) {
        await loadEmergencyContacts();
      }
    } catch (e) {
      _error = 'Failed to load user: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createUser(String name, String bloodType, String primaryPhone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newUser = UserModel(
        name: name,
        bloodType: bloodType,
        primaryPhone: primaryPhone,
      );
      final id = await _repository.createUser(newUser);
      _user = newUser.copyWith(id: id);
    } catch (e) {
      _error = 'Failed to create user: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUser(String name, String bloodType, String primaryPhone) async {
    if (_user == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = _user!.copyWith(
        name: name,
        bloodType: bloodType,
        primaryPhone: primaryPhone,
      );
      await _repository.updateUser(updatedUser);
      _user = updatedUser;
    } catch (e) {
      _error = 'Failed to update user: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEmergencyContacts() async {
    if (_user == null) return;

    try {
      _emergencyContacts = await _repository.getEmergencyContacts(_user!.id!);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load emergency contacts: $e';
      notifyListeners();
    }
  }

  Future<void> addEmergencyContact(String name, String phone) async {
    if (_user == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final contact = EmergencyContactModel(
        userId: _user!.id!,
        name: name,
        phone: phone,
        displayOrder: _emergencyContacts.length,
      );
      final id = await _repository.addEmergencyContact(contact);
      _emergencyContacts.add(contact.copyWith(id: id));
    } catch (e) {
      _error = 'Failed to add emergency contact: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateEmergencyContact(int id, String name, String phone) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _emergencyContacts.indexWhere((c) => c.id == id);
      if (index != -1) {
        final updatedContact = _emergencyContacts[index].copyWith(
          name: name,
          phone: phone,
        );
        await _repository.updateEmergencyContact(updatedContact);
        _emergencyContacts[index] = updatedContact;
      }
    } catch (e) {
      _error = 'Failed to update emergency contact: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteEmergencyContact(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteEmergencyContact(id);
      _emergencyContacts.removeWhere((c) => c.id == id);
      await _updateContactsOrder();
    } catch (e) {
      _error = 'Failed to delete emergency contact: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> reorderEmergencyContacts(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    
    final contact = _emergencyContacts.removeAt(oldIndex);
    _emergencyContacts.insert(newIndex, contact);
    
    await _updateContactsOrder();
    notifyListeners();
  }

  Future<void> _updateContactsOrder() async {
    try {
      final updatedContacts = <EmergencyContactModel>[];
      for (var i = 0; i < _emergencyContacts.length; i++) {
        updatedContacts.add(_emergencyContacts[i].copyWith(displayOrder: i));
      }
      await _repository.reorderEmergencyContacts(updatedContacts);
      _emergencyContacts = updatedContacts;
    } catch (e) {
      _error = 'Failed to reorder contacts: $e';
    }
  }
}

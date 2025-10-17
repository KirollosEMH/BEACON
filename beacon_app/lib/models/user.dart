class EmergencyContact {
  final String name;
  final String phone;

  EmergencyContact({
    required this.name,
    required this.phone,
  });
}

class User {
  final String name;
  final String bloodType;
  final String primaryPhone;
  final List<EmergencyContact> emergencyContacts;

  User({
    required this.name,
    required this.bloodType,
    required this.primaryPhone,
    required this.emergencyContacts,
  });
}

class UserModel {
  final int? id;
  final String name;
  final String bloodType;
  final String primaryPhone;

  UserModel({
    this.id,
    required this.name,
    required this.bloodType,
    required this.primaryPhone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'bloodType': bloodType,
      'primaryPhone': primaryPhone,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      bloodType: map['bloodType'] as String,
      primaryPhone: map['primaryPhone'] as String,
    );
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? bloodType,
    String? primaryPhone,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bloodType: bloodType ?? this.bloodType,
      primaryPhone: primaryPhone ?? this.primaryPhone,
    );
  }
}

class EmergencyContactModel {
  final int? id;
  final int userId;
  final String name;
  final String phone;
  final int displayOrder;

  EmergencyContactModel({
    this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.displayOrder,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'phone': phone,
      'displayOrder': displayOrder,
    };
  }

  factory EmergencyContactModel.fromMap(Map<String, dynamic> map) {
    return EmergencyContactModel(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      name: map['name'] as String,
      phone: map['phone'] as String,
      displayOrder: map['displayOrder'] as int,
    );
  }

  EmergencyContactModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? phone,
    int? displayOrder,
  }) {
    return EmergencyContactModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}

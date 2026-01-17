class Doctor {
  String? id;
  String name;
  String specialty;
  String phone;
  String email;
  String licenseNumber;
  bool isActive;
  DateTime createdAt;

  Doctor({
    this.id,
    required this.name,
    required this.specialty,
    this.phone = '',
    this.email = '',
    this.licenseNumber = '',
    this.isActive = true,
    required this.createdAt,
  });

  static fromMap(Map<String, dynamic> data, String id) {}

  // ... نفس طريقة fromMap/toMap
}

class Patient {
  String? id; // سيكون null عند الإنشاء، ثم نضيفه من Firebase
  String name; // اسم المريض
  String age; // العمر
  String illness; // المرض
  String phone; // الهاتف
  String address; // العنوان
  DateTime createdAt; // تاريخ الإنشاء

  // Constructor
  Patient({
    this.id,
    required this.name,
    required this.age,
    required this.illness,
    this.phone = '',
    this.address = '',
    required this.createdAt,
  });

  // New: Convert Patient object to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'illness': illness,
      'phone': phone,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // New: Create a Patient object from a JSON map
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      name: json['name'] ?? '',
      age: json['age']?.toString() ?? '', // Ensure age is a string
      illness: json['illness'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

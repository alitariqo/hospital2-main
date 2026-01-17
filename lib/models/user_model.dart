// user_model.dart
// User Model for Role-Based Access Control System
// Commit: feat(model): add role field to UserModel for RBAC support

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String? uid;
  final String? email;
  final String? name;
  final String? role;
  final Timestamp? createdAt;

  UserModel({
    this.uid,
    this.email,
    this.name,
    this.role,
    this.createdAt,
  });

  // Factory constructor to create UserModel from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'employ', // Default role if not specified
      createdAt: data['createdAt'],
    );
  }

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  // Get human-readable role in Arabic
  String getRoleDisplayName() {
    switch (role) {
      case 'admin':
        return 'مدير';
      case 'doctor':
        return 'طبيب';
      case 'employ':
        return 'موظف';
      default:
        return 'موظف';
    }
  }

  // Check if user has admin privileges
  bool get isAdmin => role == 'admin';

  // Check if user has doctor privileges
  bool get isDoctor => role == 'doctor';

  // Check if user has employee privileges
  bool get isEmploy => role == 'employ';

  // Copy with updated fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? role,
    Timestamp? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// Role constants for consistency across the app
class UserRole {
  static const String admin = 'admin';
  static const String doctor = 'doctor';
  static const String employ = 'employ';

  // Get all available roles
  static List<String> getAllRoles() {
    return [admin, doctor, employ];
  }

  // Get role display names in Arabic
  static Map<String, String> getDisplayNames() {
    return {
      admin: 'مدير',
      doctor: 'طبيب',
      employ: 'موظف',
    };
  }
}

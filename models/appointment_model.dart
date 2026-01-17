import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  String? id;
  String patientId;
  String patientName;
  String doctorId;
  String doctorName;
  DateTime date;
  String status; // pending, confirmed, completed, cancelled
  String notes;
  DateTime createdAt;

  Appointment({
    this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.date,
    this.status = 'pending',
    this.notes = '',
    required this.createdAt,
  });

  factory Appointment.fromMap(Map<String, dynamic> map, String docId) {
    return Appointment(
      id: docId,
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      status: map['status'] ?? 'pending',
      notes: map['notes'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'date': Timestamp.fromDate(date),
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

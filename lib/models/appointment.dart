// lib/models/appointment.dart

import 'package:firebase_auth/firebase_auth.dart';

class Appointment {
  final String id;
  final String patientId;
  final String patientName;
  final DateTime date;
  final String time;
  final String reason;
  final String status; // "Scheduled", "Completed", "Cancelled"

  Appointment({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.date,
    required this.time,
    required this.reason,
    this.status = "Scheduled",
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      patientId: json['patientId'],
      patientName: json['patientName'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      reason: json['reason'],
      status: json['status'] ?? "Scheduled",
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'date': date.toIso8601String().split('T')[0],
        'time': time,
        'reason': reason,
        'status': status,
        'userId': FirebaseAuth.instance.currentUser?.uid,
      };
}
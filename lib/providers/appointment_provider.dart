// lib/providers/appointment_provider.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/appointment.dart';

class AppointmentProvider extends ChangeNotifier {
  List<Appointment> _appointments = [];

  List<Appointment> get appointments => _appointments;
  List<Appointment> get upcoming => _appointments
      .where((a) => a.date.isAfter(DateTime.now().subtract(const Duration(days: 1))) && a.status == "Scheduled")
      .toList();

  AppointmentProvider() {
    _listen();
  }

  Future<void> addAppointment(Appointment appt) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(appt.id)
        .set(appt.toJson());
  }

  Future<void> updateStatus(String id, String status) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(id)
        .update({'status': status});
  }

  void _listen() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    FirebaseFirestore.instance
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      _appointments = snapshot.docs
          .map((doc) => Appointment.fromJson(doc.data()))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
      notifyListeners();
    });
  }
}
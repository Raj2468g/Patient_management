import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/patient.dart';

class PatientProvider extends ChangeNotifier {
  List<Patient> _patients = [];
  String _searchQuery = '';

  List<Patient> get patients => _patients
      .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
      .toList();

  PatientProvider() {
    _listenToPatients();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addPatient(Patient patient, {String? localPhotoPath}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? photoUrl = patient.photoPath;
    if (localPhotoPath != null && File(localPhotoPath).existsSync()) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('patients/${user.uid}/${patient.id}.jpg');
      await ref.putFile(File(localPhotoPath));
      photoUrl = await ref.getDownloadURL();
    }

    final doc = patient.toJson()..['photoPath'] = photoUrl;
    await FirebaseFirestore.instance
        .collection('patients')
        .doc(patient.id)
        .set(doc);
  }

  Future<void> updatePatient(Patient patient, {String? localPhotoPath}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    String? photoUrl = patient.photoPath;
    if (localPhotoPath != null && File(localPhotoPath).existsSync()) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('patients/${user.uid}/${patient.id}.jpg');
      await ref.putFile(File(localPhotoPath));
      photoUrl = await ref.getDownloadURL();
    }

    final doc = patient.toJson()..['photoPath'] = photoUrl;
    await FirebaseFirestore.instance
        .collection('patients')
        .doc(patient.id)
        .update(doc);
  }

  Future<void> deletePatient(String id) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('patients').doc(id).delete();
    await FirebaseStorage.instance
        .ref()
        .child('patients/${user.uid}/$id.jpg')
        .delete()
        .catchError((_) => null);
  }

  void _listenToPatients() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection('patients')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .listen((snapshot) {
      _patients = snapshot.docs
          .map((doc) => Patient.fromJson(doc.data()))
          .toList();
      notifyListeners();
    });
  }
}
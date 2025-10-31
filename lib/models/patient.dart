import 'package:firebase_auth/firebase_auth.dart';

class Patient {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String phone;
  final String email;
  final String address;
  final String notes;
  final String? photoPath;
  final DateTime? dateOfBirth;
  final List<String> medicalTags;
  final String heroTag;

  Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.notes = '',
    this.photoPath,
    this.dateOfBirth,
    this.medicalTags = const [],
    String? heroTag,
  }) : heroTag = heroTag ?? 'patient_$id';

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      name: json['name'],
      age: json['age'],
      gender: json['gender'],
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      notes: json['notes'] ?? '',
      photoPath: json['photoPath'],
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      medicalTags: List<String>.from(json['medicalTags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'phone': phone,
        'email': email,
        'address': address,
        'notes': notes,
        'photoPath': photoPath,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'medicalTags': medicalTags,
        'userId': FirebaseAuth.instance.currentUser?.uid,
      };
}
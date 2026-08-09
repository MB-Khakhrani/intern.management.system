import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String department;
  final DateTime joinDate;
  final List<String> skills;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.department,
    required this.joinDate,
    required this.skills,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': id,
      'name': name,
      'email': email,
      'role': role,
      'department': department,
      'joinDate': Timestamp.fromDate(joinDate),
      'skills': skills,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    DateTime parsedDate = DateTime.now();
    if (map['joinDate'] != null) {
      if (map['joinDate'] is Timestamp) {
        parsedDate = (map['joinDate'] as Timestamp).toDate();
      } else if (map['joinDate'] is String) {
        parsedDate = DateTime.tryParse(map['joinDate']) ?? DateTime.now();
      }
    }

    List<String> parsedSkills = [];

    if (map['skills'] != null) {
      parsedSkills = List<String>.from(map['skills']);
    }

    return UserModel(
      id: documentId,
      name: map['name'],
      email: map['email'],
      role: map['role'],
      department: map['department'],
      joinDate: parsedDate,
      skills: parsedSkills,
    );
  }
}

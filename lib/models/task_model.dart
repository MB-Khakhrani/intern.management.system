import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String assignedTo;
  final String status;
  final DateTime dueDate;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.status,
    required this.dueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'assignedTo': assignedTo,
      'status': status,
      'dueDate': Timestamp.fromDate(dueDate),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String documentId) {
    DateTime parsedDate = DateTime.now();
    if (map['dueDate'] != null) {
      if (map['dueDate'] is Timestamp) {
        parsedDate = (map['dueDate'] as Timestamp).toDate();
      } else if (map['dueDate'] is String) {
        parsedDate = DateTime.tryParse(map['dueDate']) ?? DateTime.now();
      }
    }

    return TaskModel(
      id: documentId,
      title: map['title'] ?? 'Untitled Task',
      description: map['description'] ?? 'No description provided.',
      assignedTo: map['assignedTo'] ?? '',
      status: map['status'] ?? 'pending',
      dueDate: parsedDate,
    );
  }
}

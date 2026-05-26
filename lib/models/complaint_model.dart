import 'package:cloud_firestore/cloud_firestore.dart';

enum ComplaintPriority { low, medium, high }

class ComplaintModel {
  const ComplaintModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.roomId,
    this.adminNote,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String title;
  final String description;
  final String category;
  final ComplaintPriority priority;
  final String status;
  final DateTime createdAt;
  final String? roomId;
  final String? adminNote;

  factory ComplaintModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ComplaintModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: data['category'] as String? ?? 'General',
      priority: _priorityFromString(data['priority'] as String? ?? 'medium'),
      status: data['status'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      roomId: data['roomId'] as String?,
      adminNote: data['adminNote'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'title': title,
      'description': description,
      'category': category,
      'priority': priority.name,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      if (roomId != null) 'roomId': roomId,
      if (adminNote != null) 'adminNote': adminNote,
    };
  }

  static ComplaintPriority _priorityFromString(String value) {
    return ComplaintPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => ComplaintPriority.medium,
    );
  }
}

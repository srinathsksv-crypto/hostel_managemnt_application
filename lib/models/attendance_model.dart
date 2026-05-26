import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  const AttendanceModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.status,
    required this.createdAt,
    this.checkIn,
    this.checkOut,
  });

  final String id;
  final String studentId;
  final String studentName;
  final DateTime date;
  final String status;
  final DateTime createdAt;
  final DateTime? checkIn;
  final DateTime? checkOut;

  factory AttendanceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return AttendanceModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] as String? ?? 'present',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkIn: (data['checkIn'] as Timestamp?)?.toDate(),
      checkOut: (data['checkOut'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'date': Timestamp.fromDate(date),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      if (checkIn != null) 'checkIn': Timestamp.fromDate(checkIn!),
      if (checkOut != null) 'checkOut': Timestamp.fromDate(checkOut!),
    };
  }
}

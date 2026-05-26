import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveRequestModel {
  const LeaveRequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.studentRollId,
    required this.reason,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
    this.adminNote,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String? studentRollId;
  final String reason;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final DateTime createdAt;
  final String? adminNote;

  int get durationDays => endDate.difference(startDate).inDays + 1;

  factory LeaveRequestModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return LeaveRequestModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      studentRollId: data['studentRollId'] as String?,
      reason: data['reason'] as String? ?? '',
      startDate:
          (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] as String? ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      adminNote: data['adminNote'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      if (studentRollId != null) 'studentRollId': studentRollId,
      'reason': reason,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      if (adminNote != null) 'adminNote': adminNote,
    };
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/attendance_model.dart';

class AttendanceRepository {
  AttendanceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _attendance =>
      _firestore.collection(FirestoreCollections.attendance);

  /// Fetches by studentId only (no composite index), sorts in memory.
  Stream<List<AttendanceModel>> watchByStudent(String studentId) {
    return _attendance
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final list =
              snapshot.docs.map(AttendanceModel.fromFirestore).toList();
          list.sort((a, b) => b.date.compareTo(a.date));
          if (list.length > 30) {
            return list.sublist(0, 30);
          }
          return list;
        });
  }

  Future<AttendanceModel?> getTodayForStudent(String studentId) async {
    final snapshot =
        await _attendance.where('studentId', isEqualTo: studentId).get();

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    for (final doc in snapshot.docs) {
      final record = AttendanceModel.fromFirestore(doc);
      final recordDay = DateTime(
        record.date.year,
        record.date.month,
        record.date.day,
      );
      if (recordDay == todayStart) {
        return record;
      }
    }
    return null;
  }
}

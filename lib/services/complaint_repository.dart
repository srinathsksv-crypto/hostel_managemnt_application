import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/complaint_model.dart';
import 'package:hostel_management_application/services/notification_repository.dart';

class ComplaintRepository {
  ComplaintRepository({
    FirebaseFirestore? firestore,
    NotificationRepository? notificationRepository,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _notifications =
            notificationRepository ?? NotificationRepository();

  final FirebaseFirestore _firestore;
  final NotificationRepository _notifications;

  CollectionReference<Map<String, dynamic>> get _complaints =>
      _firestore.collection(FirestoreCollections.complaints);

  Stream<List<ComplaintModel>> watchAll() {
    return _complaints
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ComplaintModel.fromFirestore).toList());
  }

  Stream<List<ComplaintModel>> watchByStudent(String studentId) {
    return _complaints
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(ComplaintModel.fromFirestore).toList());
  }

  Future<void> submit(ComplaintModel complaint) async {
    await _complaints.doc(complaint.id).set(complaint.toFirestore());
  }

  Future<void> updateStatus({
    required String complaintId,
    required String status,
    String? adminNote,
    String? studentId,
  }) async {
    await _complaints.doc(complaintId).update({
      'status': status,
      if (adminNote != null) 'adminNote': adminNote,
    });
    if (studentId != null) {
      await _notifications.createForUser(
        userId: studentId,
        title: 'Complaint updated',
        body: 'Your complaint status is now: $status',
        type: 'complaint',
        referenceId: complaintId,
      );
    }
  }

  Future<int> countPending() async {
    final snapshot =
        await _complaints.where('status', isEqualTo: 'pending').get();
    return snapshot.docs.length;
  }
}

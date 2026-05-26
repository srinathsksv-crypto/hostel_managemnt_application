import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/leave_request_model.dart';
import 'package:hostel_management_application/services/notification_repository.dart';

class LeaveRepository {
  LeaveRepository({
    FirebaseFirestore? firestore,
    NotificationRepository? notificationRepository,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _notifications =
            notificationRepository ?? NotificationRepository();

  final FirebaseFirestore _firestore;
  final NotificationRepository _notifications;

  CollectionReference<Map<String, dynamic>> get _leave =>
      _firestore.collection(FirestoreCollections.leaveRequests);

  Stream<List<LeaveRequestModel>> watchAll() {
    return _leave
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(LeaveRequestModel.fromFirestore).toList());
  }

  Stream<List<LeaveRequestModel>> watchByStudent(String studentId) {
    return _leave
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(LeaveRequestModel.fromFirestore).toList());
  }

  Future<void> submit(LeaveRequestModel request) async {
    await _leave.doc(request.id).set(request.toFirestore());
  }

  Future<void> updateStatus({
    required String requestId,
    required String status,
    String? adminNote,
    required String studentId,
  }) async {
    await _leave.doc(requestId).update({
      'status': status,
      if (adminNote != null) 'adminNote': adminNote,
    });
    await _notifications.createForUser(
      userId: studentId,
      title: 'Leave request $status',
      body: adminNote ?? 'Your leave request has been $status.',
      type: 'leave',
      referenceId: requestId,
    );
  }

  Future<int> countPending() async {
    final snapshot = await _leave.where('status', isEqualTo: 'pending').get();
    return snapshot.docs.length;
  }
}

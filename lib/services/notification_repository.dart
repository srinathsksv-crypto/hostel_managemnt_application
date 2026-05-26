import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/notification_model.dart';
import 'package:uuid/uuid.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(FirestoreCollections.notifications);

  Stream<List<NotificationModel>> watchByUser(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(NotificationModel.fromFirestore).toList());
  }

  Future<void> createForUser({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? referenceId,
  }) async {
    final notification = NotificationModel(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      body: body,
      type: type,
      createdAt: DateTime.now(),
      referenceId: referenceId,
    );
    await _notifications.doc(notification.id).set(notification.toFirestore());
  }

  Future<void> markAsRead(String id) async {
    await _notifications.doc(id).update({'isRead': true});
  }

  Future<int> countUnread(String userId) async {
    final snapshot =
        await _notifications.where('userId', isEqualTo: userId).get();
    return snapshot.docs
        .where((doc) => doc.data()['isRead'] != true)
        .length;
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/announcement_model.dart';

class AnnouncementRepository {
  AnnouncementRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _announcements =>
      _firestore.collection(FirestoreCollections.announcements);

  Stream<List<AnnouncementModel>> watchAll() {
    return _announcements
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(AnnouncementModel.fromFirestore).toList());
  }

  Future<void> create(AnnouncementModel announcement) async {
    await _announcements.doc(announcement.id).set(announcement.toFirestore());
  }

  Future<void> delete(String id) async {
    await _announcements.doc(id).delete();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/user_model.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);

  Future<UserModel?> getUser(String id) async {
    final doc = await _users.doc(id).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> watchUser(String id) {
    return _users.doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<void> createUser(UserModel user) async {
    await _users.doc(user.id).set(user.toFirestore());
  }

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.id).update(user.toFirestore());
  }

  Future<void> deleteUser(String id) async {
    await _users.doc(id).delete();
  }

  Stream<List<UserModel>> watchStudents() {
    return _users
        .where('role', isEqualTo: UserRole.student.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map(UserModel.fromFirestore).toList());
  }

  Future<int> countStudents() async {
    final snapshot =
        await _users.where('role', isEqualTo: UserRole.student.name).get();
    return snapshot.docs.length;
  }
}

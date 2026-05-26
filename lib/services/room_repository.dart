import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_management_application/core/constants/firestore_collections.dart';
import 'package:hostel_management_application/models/room_model.dart';

class RoomRepository {
  RoomRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection(FirestoreCollections.rooms);

  Stream<List<RoomModel>> watchRooms() {
    return _rooms
        .orderBy('block')
        .snapshots()
        .map((s) => s.docs.map(RoomModel.fromFirestore).toList());
  }

  Future<RoomModel?> getRoom(String id) async {
    final doc = await _rooms.doc(id).get();
    if (!doc.exists) return null;
    return RoomModel.fromFirestore(doc);
  }

  Future<void> createRoom(RoomModel room) async {
    await _rooms.doc(room.id).set(room.toFirestore());
  }

  Future<void> updateRoom(RoomModel room) async {
    await _rooms.doc(room.id).update(room.toFirestore());
  }

  Future<void> deleteRoom(String id) async {
    await _rooms.doc(id).delete();
  }

  Future<void> assignStudentToRoom({
    required String roomId,
    required String studentId,
    required String previousRoomId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final roomRef = _rooms.doc(roomId);
      final roomSnap = await transaction.get(roomRef);
      if (!roomSnap.exists) {
        throw Exception('Room not found');
      }
      final room = RoomModel.fromFirestore(roomSnap);
      if (!room.isAvailable) {
        throw Exception('Room is full');
      }
      if (room.studentIds.contains(studentId)) {
        throw Exception('Student already assigned to this room');
      }

      if (previousRoomId.isNotEmpty) {
        final prevRef = _rooms.doc(previousRoomId);
        final prevSnap = await transaction.get(prevRef);
        if (prevSnap.exists) {
          final prev = RoomModel.fromFirestore(prevSnap);
          final updatedIds =
              prev.studentIds.where((id) => id != studentId).toList();
          transaction.update(prevRef, {
            'studentIds': updatedIds,
            'occupied': updatedIds.length,
          });
        }
      }

      final newIds = [...room.studentIds, studentId];
      transaction.update(roomRef, {
        'studentIds': newIds,
        'occupied': newIds.length,
      });
    });
  }

  Future<int> countAvailableRooms() async {
    final snapshot = await _rooms.get();
    return snapshot.docs
        .map(RoomModel.fromFirestore)
        .where((r) => r.isAvailable)
        .length;
  }
}

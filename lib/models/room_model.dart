import 'package:cloud_firestore/cloud_firestore.dart';

class RoomModel {
  const RoomModel({
    required this.id,
    required this.roomNumber,
    required this.block,
    required this.floor,
    required this.capacity,
    required this.occupied,
    required this.createdAt,
    this.studentIds = const [],
  });

  final String id;
  final String roomNumber;
  final String block;
  final int floor;
  final int capacity;
  final int occupied;
  final DateTime createdAt;
  final List<String> studentIds;

  bool get isAvailable => occupied < capacity;

  String get displayName => 'Block $block · Room $roomNumber · Floor $floor';

  factory RoomModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return RoomModel(
      id: doc.id,
      roomNumber: data['roomNumber'] as String? ?? '',
      block: data['block'] as String? ?? '',
      floor: (data['floor'] as num?)?.toInt() ?? 0,
      capacity: (data['capacity'] as num?)?.toInt() ?? 1,
      occupied: (data['occupied'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      studentIds: List<String>.from(data['studentIds'] as List? ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'roomNumber': roomNumber,
      'block': block,
      'floor': floor,
      'capacity': capacity,
      'occupied': occupied,
      'studentIds': studentIds,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

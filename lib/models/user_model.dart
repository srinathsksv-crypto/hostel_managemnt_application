import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, warden, admin }

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.createdAt,
    this.studentId,
    this.phone,
    this.roomId,
    this.profileImageUrl,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final DateTime createdAt;
  final String? studentId;
  final String? phone;
  final String? roomId;
  final String? profileImageUrl;

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserModel(
      id: doc.id,
      email: data['email'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      role: _roleFromString(data['role'] as String? ?? 'student'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      studentId: data['studentId'] as String?,
      phone: data['phone'] as String?,
      roomId: data['roomId'] as String?,
      profileImageUrl: data['profileImageUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'role': role.name,
      'createdAt': Timestamp.fromDate(createdAt),
      if (studentId != null) 'studentId': studentId,
      if (phone != null) 'phone': phone,
      if (roomId != null) 'roomId': roomId,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
    };
  }

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? roomId,
    String? profileImageUrl,
  }) {
    return UserModel(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      role: role,
      createdAt: createdAt,
      studentId: studentId,
      phone: phone ?? this.phone,
      roomId: roomId ?? this.roomId,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }

  static UserRole _roleFromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.name == value,
      orElse: () => UserRole.student,
    );
  }
}

import 'package:hostel_management_application/models/user_model.dart';

bool isStaffRole(UserRole role) =>
    role == UserRole.admin || role == UserRole.warden;

String roleLabel(UserRole role) {
  switch (role) {
    case UserRole.student:
      return 'Student';
    case UserRole.warden:
      return 'Warden';
    case UserRole.admin:
      return 'Admin';
  }
}

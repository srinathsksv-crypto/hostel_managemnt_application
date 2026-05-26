import 'package:flutter/material.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/theme/app_theme.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/features/auth/screens/forgot_password_screen.dart';
import 'package:hostel_management_application/features/auth/screens/login_screen.dart';
import 'package:hostel_management_application/features/auth/screens/register_screen.dart';
import 'package:hostel_management_application/features/auth/screens/splash_screen.dart';
import 'package:hostel_management_application/features/admin/screens/admin_shell_screen.dart';
import 'package:hostel_management_application/features/student/screens/student_shell_screen.dart';
import 'package:hostel_management_application/features/profile/screens/profile_screen.dart';
import 'package:hostel_management_application/features/notifications/screens/notifications_screen.dart';
import 'package:hostel_management_application/features/complaints/screens/submit_complaint_screen.dart';
import 'package:hostel_management_application/features/leave/screens/submit_leave_screen.dart';
import 'package:hostel_management_application/features/admin/screens/admin_students_screen.dart';
import 'package:hostel_management_application/features/admin/screens/admin_rooms_screen.dart';
import 'package:hostel_management_application/features/admin/screens/admin_announcements_screen.dart';

class HostelApp extends StatelessWidget {
  const HostelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.register: (_) => const RegisterScreen(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        AppRoutes.studentHome: (_) => const StudentShellScreen(),
        AppRoutes.adminHome: (_) => const AdminShellScreen(),
        AppRoutes.profile: (_) => const ProfileScreen(),
        AppRoutes.notifications: (_) => const NotificationsScreen(),
        AppRoutes.submitComplaint: (_) => const SubmitComplaintScreen(),
        AppRoutes.submitLeave: (_) => const SubmitLeaveScreen(),
        AppRoutes.adminStudents: (_) => const AdminStudentsScreen(),
        AppRoutes.adminRooms: (_) => const AdminRoomsScreen(),
        AppRoutes.adminAnnouncements: (_) => const AdminAnnouncementsScreen(),
      },
    );
  }
}

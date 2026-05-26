import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/widgets/stat_card.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/complaint_repository.dart';
import 'package:hostel_management_application/services/leave_repository.dart';
import 'package:hostel_management_application/services/room_repository.dart';
import 'package:hostel_management_application/services/user_repository.dart';

class AdminDashboardTab extends StatefulWidget {
  const AdminDashboardTab({super.key});

  @override
  State<AdminDashboardTab> createState() => _AdminDashboardTabState();
}

class _AdminDashboardTabState extends State<AdminDashboardTab> {
  int _students = 0;
  int _availableRooms = 0;
  int _pendingLeave = 0;
  int _pendingComplaints = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final students = await UserRepository().countStudents();
    final rooms = await RoomRepository().countAvailableRooms();
    final leave = await LeaveRepository().countPending();
    final complaints = await ComplaintRepository().countPending();
    if (!mounted) return;
    setState(() {
      _students = students;
      _availableRooms = rooms;
      _pendingLeave = leave;
      _pendingComplaints = complaints;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Hello, ${user?.fullName ?? 'Admin'}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            StatCard(
              title: 'Total students',
              value: '$_students',
              icon: Icons.groups_outlined,
            ),
            StatCard(
              title: 'Available rooms',
              value: '$_availableRooms',
              icon: Icons.meeting_room_outlined,
            ),
            StatCard(
              title: 'Pending leave requests',
              value: '$_pendingLeave',
              icon: Icons.pending_actions,
            ),
            StatCard(
              title: 'Pending complaints',
              value: '$_pendingComplaints',
              icon: Icons.build_circle_outlined,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text(
                'Management',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            _AdminMenuTile(
              icon: Icons.person_add_alt_1,
              title: AppStrings.students,
              subtitle: 'Add, edit, assign rooms',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.adminStudents),
            ),
            _AdminMenuTile(
              icon: Icons.meeting_room,
              title: AppStrings.rooms,
              subtitle: 'Availability and occupancy',
              onTap: () => Navigator.pushNamed(context, AppRoutes.adminRooms),
            ),
            _AdminMenuTile(
              icon: Icons.campaign_outlined,
              title: AppStrings.announcements,
              subtitle: 'Post hostel notices',
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.adminAnnouncements,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminMenuTile extends StatelessWidget {
  const _AdminMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

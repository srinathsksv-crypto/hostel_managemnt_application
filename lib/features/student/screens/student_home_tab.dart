import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_colors.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/utils/role_utils.dart';
import 'package:hostel_management_application/core/widgets/stat_card.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/attendance_repository.dart';
import 'package:hostel_management_application/services/notification_repository.dart';

class StudentHomeTab extends StatefulWidget {
  const StudentHomeTab({super.key});

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab> {
  final _attendanceRepo = AttendanceRepository();
  final _notificationRepo = NotificationRepository();
  String _attendanceStatus = '—';
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    try {
      final today = await _attendanceRepo.getTodayForStudent(user.id);
      final unread = await _notificationRepo.countUnread(user.id);
      if (!mounted) return;
      setState(() {
        _attendanceStatus = today?.status ?? 'not_marked';
        _unreadCount = unread;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _attendanceStatus = 'unavailable';
        _unreadCount = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.dashboard),
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$_unreadCount'),
              isLabelVisible: _unreadCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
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
        onRefresh: _loadSummary,
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Welcome, ${user?.fullName ?? 'Student'}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            StatCard(
              title: "Today's attendance",
              value: _attendanceStatus.replaceAll('_', ' ').toUpperCase(),
              icon: Icons.fact_check_outlined,
              color: AppColors.accent,
            ),
            StatCard(
              title: 'Role',
              value: user != null ? roleLabel(user.role) : '—',
              icon: Icons.badge_outlined,
            ),
            StatCard(
              title: 'Unread notifications',
              value: '$_unreadCount',
              icon: Icons.notifications_active_outlined,
              color: AppColors.secondary,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text(
                'Quick actions',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            _QuickActionTile(
              icon: Icons.add_circle_outline,
              title: 'Submit leave request',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.submitLeave),
            ),
            _QuickActionTile(
              icon: Icons.build_circle_outlined,
              title: 'Report a complaint',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.submitComplaint),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/utils/role_utils.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/attendance_repository.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final attendanceRepo = AttendanceRepository();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.profile)),
      body: user == null
          ? const Center(child: Text('Not signed in'))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                CircleAvatar(
                  radius: 40,
                  child: Text(
                    user.fullName.isNotEmpty
                        ? user.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _ProfileTile(label: 'Name', value: user.fullName),
                _ProfileTile(label: 'Email', value: user.email),
                _ProfileTile(label: 'Role', value: roleLabel(user.role)),
                if (user.studentId != null)
                  _ProfileTile(label: 'Student ID', value: user.studentId!),
                if (user.phone != null)
                  _ProfileTile(label: 'Phone', value: user.phone!),
                _ProfileTile(
                  label: 'Member since',
                  value: DateFormat('dd MMM yyyy').format(user.createdAt),
                ),
                const Divider(height: AppSpacing.xl),
                const Text(
                  'Recent attendance',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: AppSpacing.sm),
                StreamBuilder(
                  stream: attendanceRepo.watchByStudent(user.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Could not load attendance');
                    }
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(8),
                        child: LinearProgressIndicator(),
                      );
                    }
                    final records = snapshot.data ?? [];
                    if (records.isEmpty) {
                      return const Text('No attendance records yet');
                    }
                    return Column(
                      children: records.take(7).map((r) {
                        return ListTile(
                          dense: true,
                          title: Text(
                            DateFormat('dd MMM yyyy').format(r.date),
                          ),
                          trailing: Text(r.status.toUpperCase()),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_colors.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/notification_repository.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final repo = NotificationRepository();

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Sign in to view notifications')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.notifications)),
      body: StreamBuilder(
        stream: repo.watchByUser(user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              message: 'No notifications yet',
              icon: Icons.notifications_none,
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final n = items[index];
              return ListTile(
                tileColor: n.isRead ? null : AppColors.primary.withValues(alpha: 0.05),
                leading: Icon(
                  n.isRead
                      ? Icons.notifications_outlined
                      : Icons.notifications_active,
                  color: AppColors.primary,
                ),
                title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(n.body),
                trailing: Text(
                  DateFormat('dd/MM').format(n.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                onTap: () => repo.markAsRead(n.id),
              );
            },
          );
        },
      ),
    );
  }
}

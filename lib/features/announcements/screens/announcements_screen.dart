import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/models/announcement_model.dart';
import 'package:hostel_management_application/services/announcement_repository.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AnnouncementRepository();
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.announcements)),
      body: StreamBuilder<List<AnnouncementModel>>(
        stream: repo.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              message: 'No announcements posted yet',
              icon: Icons.campaign_outlined,
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final a = items[index];
              return Card(
                child: ListTile(
                  title: Text(
                    a.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.xs),
                      Text(a.body),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${a.authorName} · ${DateFormat('dd MMM yyyy').format(a.createdAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  leading: Icon(
                    a.isPinned ? Icons.push_pin : Icons.campaign_outlined,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

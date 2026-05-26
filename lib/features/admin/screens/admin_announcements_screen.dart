import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/models/announcement_model.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/announcement_repository.dart';

class AdminAnnouncementsScreen extends StatelessWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = AnnouncementRepository();
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.announcements)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPostDialog(context, repo),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<AnnouncementModel>>(
        stream: repo.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              message: 'Post your first announcement',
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${a.body}\n${DateFormat('dd MMM yyyy').format(a.createdAt)}',
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => repo.delete(a.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _showPostDialog(
    BuildContext context,
    AnnouncementRepository repo,
  ) async {
    final title = TextEditingController();
    final body = TextEditingController();
    final user = context.read<AuthProvider>().user;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final screenWidth = MediaQuery.sizeOf(ctx).width;
        final dialogWidth = (screenWidth * 0.88).clamp(300.0, 420.0);

        return AlertDialog(
          title: const Text('New Announcement'),
          content: SizedBox(
            width: dialogWidth,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Title'),
                    maxLines: 2,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: body,
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                    ),
                    minLines: 4,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                  ),
                ],
              ),
            ),
          ),
          actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (user == null || title.text.trim().isEmpty) return;
              final announcement = AnnouncementModel(
                id: const Uuid().v4(),
                title: title.text.trim(),
                body: body.text.trim(),
                authorId: user.id,
                authorName: user.fullName,
                createdAt: DateTime.now(),
              );
              await repo.create(announcement);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Post'),
          ),
        ],
        );
      },
    );

    title.dispose();
    body.dispose();
  }
}

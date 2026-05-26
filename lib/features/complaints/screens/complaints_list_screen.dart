import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/core/widgets/status_chip.dart';
import 'package:hostel_management_application/models/complaint_model.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/complaint_repository.dart';

class ComplaintsListScreen extends StatelessWidget {
  const ComplaintsListScreen({super.key, this.isStudent = false});

  final bool isStudent;

  @override
  Widget build(BuildContext context) {
    final repo = ComplaintRepository();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.complaints),
        actions: isStudent
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.submitComplaint,
                  ),
                ),
              ]
            : null,
      ),
      body: StreamBuilder<List<ComplaintModel>>(
        stream: isStudent && user != null
            ? repo.watchByStudent(user.id)
            : repo.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const EmptyState(
              message: 'No complaints yet',
              icon: Icons.report_problem_outlined,
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final c = items[index];
              return _ComplaintCard(
                complaint: c,
                showActions: !isStudent,
                onStatusChange: (status) => repo.updateStatus(
                  complaintId: c.id,
                  status: status,
                  studentId: c.studentId,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard({
    required this.complaint,
    required this.showActions,
    required this.onStatusChange,
  });

  final ComplaintModel complaint;
  final bool showActions;
  final void Function(String status) onStatusChange;

  @override
  Widget build(BuildContext context) {
    final status = complaint.status.toLowerCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    complaint.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                StatusChip(
                  label: complaint.status,
                  color: statusColor(complaint.status),
                ),
              ],
            ),
            if (showActions) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                complaint.studentName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (!showActions) ...[
              const SizedBox(height: 4),
              Text(
                'Priority: ${complaint.priority.name}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(complaint.description),
            const SizedBox(height: AppSpacing.xs),
            Text(
              DateFormat('dd MMM yyyy · HH:mm').format(complaint.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (showActions && status == 'pending') ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onStatusChange('in_progress'),
                      child: const Text('In Progress'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => onStatusChange('resolved'),
                      child: const Text('Completed'),
                    ),
                  ),
                ],
              ),
            ],
            if (showActions && status == 'in_progress') ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => onStatusChange('resolved'),
                  icon: const Icon(Icons.check_circle_outline, size: 20),
                  label: const Text('Mark as Completed'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

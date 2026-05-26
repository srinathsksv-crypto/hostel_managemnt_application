import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/core/widgets/status_chip.dart';
import 'package:hostel_management_application/models/leave_request_model.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/leave_repository.dart';

class LeaveListScreen extends StatefulWidget {
  const LeaveListScreen({super.key, this.isStudent = false});

  final bool isStudent;

  @override
  State<LeaveListScreen> createState() => _LeaveListScreenState();
}

class _LeaveListScreenState extends State<LeaveListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LeaveRequestModel> _filterItems(List<LeaveRequestModel> items) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return items;
    return items.where((item) {
      final name = item.studentName.toLowerCase();
      final rollId = (item.studentRollId ?? '').toLowerCase();
      return name.contains(query) || rollId.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final repo = LeaveRepository();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.leave),
        actions: widget.isStudent
            ? [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.submitLeave),
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          if (!widget.isStudent) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by student name or ID',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
          ],
          Expanded(
            child: StreamBuilder<List<LeaveRequestModel>>(
              stream: widget.isStudent && user != null
                  ? repo.watchByStudent(user.id)
                  : repo.watchAll(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allItems = snapshot.data ?? [];
                final items = widget.isStudent
                    ? allItems
                    : _filterItems(allItems);

                if (allItems.isEmpty) {
                  return EmptyState(
                    message: widget.isStudent
                        ? 'No leave requests yet'
                        : 'No leave requests to review',
                    icon: Icons.event_busy_outlined,
                  );
                }
                if (items.isEmpty) {
                  return const EmptyState(
                    message: 'No leave requests match your search',
                    icon: Icons.search_off,
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _LeaveCard(
                      request: item,
                      showActions: !widget.isStudent,
                      showStudentId: !widget.isStudent,
                      onApprove: () => repo.updateStatus(
                        requestId: item.id,
                        status: 'approved',
                        studentId: item.studentId,
                      ),
                      onReject: () => repo.updateStatus(
                        requestId: item.id,
                        status: 'rejected',
                        studentId: item.studentId,
                        adminNote: 'Rejected by admin',
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({
    required this.request,
    required this.showActions,
    this.showStudentId = false,
    this.onApprove,
    this.onReject,
  });

  final LeaveRequestModel request;
  final bool showActions;
  final bool showStudentId;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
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
                    request.studentName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                StatusChip(
                  label: request.status,
                  color: statusColor(request.status),
                ),
              ],
            ),
            if (showStudentId && request.studentRollId != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Student ID: ${request.studentRollId}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(request.reason),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${dateFormat.format(request.startDate)} → ${dateFormat.format(request.endDate)} (${request.durationDays} days)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (showActions && request.status == 'pending') ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      child: const Text(AppStrings.reject),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onApprove,
                      child: const Text(AppStrings.approve),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

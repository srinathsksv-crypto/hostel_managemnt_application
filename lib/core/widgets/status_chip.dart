import 'package:flutter/material.dart';
import 'package:hostel_management_application/core/constants/app_colors.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'approved':
    case 'resolved':
    case 'completed':
    case 'present':
    case 'available':
      return AppColors.success;
    case 'pending':
    case 'open':
    case 'in_progress':
      return AppColors.warning;
    case 'rejected':
    case 'closed':
    case 'absent':
    case 'occupied':
      return AppColors.error;
    default:
      return AppColors.info;
  }
}

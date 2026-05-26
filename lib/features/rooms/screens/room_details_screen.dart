import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/core/widgets/status_chip.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/room_repository.dart';

class RoomDetailsScreen extends StatelessWidget {
  const RoomDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final repo = RoomRepository();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.room)),
      body: user?.roomId == null || user!.roomId!.isEmpty
          ? const EmptyState(
              message: 'No room assigned yet. Contact your warden.',
              icon: Icons.meeting_room_outlined,
            )
          : FutureBuilder(
              future: repo.getRoom(user.roomId!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final room = snapshot.data;
                if (room == null) {
                  return const EmptyState(message: 'Room details not found');
                }
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            room.displayName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _InfoRow(label: 'Room number', value: room.roomNumber),
                          _InfoRow(label: 'Block', value: room.block),
                          _InfoRow(label: 'Floor', value: '${room.floor}'),
                          _InfoRow(
                            label: 'Occupancy',
                            value: '${room.occupied} / ${room.capacity}',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          StatusChip(
                            label: room.isAvailable ? 'available' : 'occupied',
                            color: statusColor(
                              room.isAvailable ? 'available' : 'occupied',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Expanded(
            flex: 3,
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

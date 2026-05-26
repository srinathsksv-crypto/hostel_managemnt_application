import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/core/widgets/status_chip.dart';
import 'package:hostel_management_application/models/room_model.dart';
import 'package:hostel_management_application/services/room_repository.dart';

class AdminRoomsScreen extends StatelessWidget {
  const AdminRoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = RoomRepository();
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.rooms)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRoomDialog(context, repo),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<RoomModel>>(
        stream: repo.watchRooms(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final rooms = snapshot.data ?? [];
          if (rooms.isEmpty) {
            return const EmptyState(
              message: 'No rooms added yet',
              icon: Icons.meeting_room_outlined,
            );
          }
          return ListView.builder(
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final r = rooms[index];
              return Card(
                child: ListTile(
                  title: Text(r.displayName),
                  subtitle: Text('Capacity: ${r.occupied}/${r.capacity}'),
                  trailing: StatusChip(
                    label: r.isAvailable ? 'available' : 'full',
                    color: statusColor(r.isAvailable ? 'available' : 'occupied'),
                  ),
                  onLongPress: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete room?'),
                        content: const Text('This cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text(AppStrings.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text(AppStrings.delete),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) await repo.deleteRoom(r.id);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _showAddRoomDialog(
    BuildContext context,
    RoomRepository repo,
  ) async {
    final roomNumber = TextEditingController();
    final block = TextEditingController();
    final floor = TextEditingController(text: '1');
    final capacity = TextEditingController(text: '2');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Room'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: roomNumber,
                decoration: const InputDecoration(labelText: 'Room number'),
              ),
              TextField(
                controller: block,
                decoration: const InputDecoration(labelText: 'Block'),
              ),
              TextField(
                controller: floor,
                decoration: const InputDecoration(labelText: 'Floor'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: capacity,
                decoration: const InputDecoration(labelText: 'Capacity'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final room = RoomModel(
                id: const Uuid().v4(),
                roomNumber: roomNumber.text.trim(),
                block: block.text.trim(),
                floor: int.tryParse(floor.text) ?? 1,
                capacity: int.tryParse(capacity.text) ?? 2,
                occupied: 0,
                createdAt: DateTime.now(),
              );
              await repo.createRoom(room);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(AppStrings.add),
          ),
        ],
      ),
    );

    roomNumber.dispose();
    block.dispose();
    floor.dispose();
    capacity.dispose();
  }
}

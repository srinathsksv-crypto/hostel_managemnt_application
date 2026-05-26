import 'package:flutter/material.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/widgets/empty_state.dart';
import 'package:hostel_management_application/models/room_model.dart';
import 'package:hostel_management_application/models/user_model.dart';
import 'package:hostel_management_application/services/room_repository.dart';
import 'package:hostel_management_application/services/user_repository.dart';

class AdminStudentsScreen extends StatelessWidget {
  const AdminStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userRepo = UserRepository();
    final roomRepo = RoomRepository();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.students)),
      body: StreamBuilder<List<UserModel>>(
        stream: userRepo.watchStudents(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final students = snapshot.data ?? [];
          if (students.isEmpty) {
            return const EmptyState(
              message: 'No students registered yet',
              icon: Icons.groups_outlined,
            );
          }
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final s = students[index];
              return Card(
                child: ListTile(
                  title: Text(s.fullName),
                  subtitle: Text(
                    '${s.studentId ?? '—'} · ${s.email}\nRoom: ${s.roomId ?? 'Not assigned'}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'assign') {
                        await _showAssignRoomDialog(
                          context,
                          student: s,
                          roomRepo: roomRepo,
                          userRepo: userRepo,
                        );
                      } else if (action == 'delete') {
                        await userRepo.deleteUser(s.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'assign',
                        child: Text('Assign room'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(AppStrings.delete),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Future<void> _showAssignRoomDialog(
    BuildContext context, {
    required UserModel student,
    required RoomRepository roomRepo,
    required UserRepository userRepo,
  }) async {
    final rooms = await roomRepo.watchRooms().first;
    final available = rooms.where((r) => r.isAvailable).toList();
    if (!context.mounted) return;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No available rooms')),
      );
      return;
    }

    RoomModel? selected = available.first;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Assign room to ${student.fullName}'),
        content: DropdownButtonFormField<RoomModel>(
          initialValue: selected,
          items: available
              .map(
                (r) => DropdownMenuItem(
                  value: r,
                  child: Text(r.displayName),
                ),
              )
              .toList(),
          onChanged: (r) => selected = r,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              if (selected == null) return;
              try {
                await roomRepo.assignStudentToRoom(
                  roomId: selected!.id,
                  studentId: student.id,
                  previousRoomId: student.roomId ?? '',
                );
                await userRepo.updateUser(
                  student.copyWith(roomId: selected!.id),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Room assigned')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }
}

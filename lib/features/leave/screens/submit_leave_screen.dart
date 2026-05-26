import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/utils/validators.dart';
import 'package:hostel_management_application/core/widgets/custom_text_field.dart';
import 'package:hostel_management_application/core/widgets/primary_button.dart';
import 'package:hostel_management_application/models/leave_request_model.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';
import 'package:hostel_management_application/services/leave_repository.dart';

class SubmitLeaveScreen extends StatefulWidget {
  const SubmitLeaveScreen({super.key});

  @override
  State<SubmitLeaveScreen> createState() => _SubmitLeaveScreenState();
}

class _SubmitLeaveScreenState extends State<SubmitLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  DateTime? _start;
  DateTime? _end;
  bool _loading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    final dateError = Validators.leaveDates(start: _start, end: _end);
    if (dateError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(dateError)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      final request = LeaveRequestModel(
        id: const Uuid().v4(),
        studentId: user.id,
        studentName: user.fullName,
        studentRollId: user.studentId,
        reason: _reasonController.text.trim(),
        startDate: _start!,
        endDate: _end!,
        status: 'pending',
        createdAt: DateTime.now(),
      );
      await LeaveRepository().submit(request);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Leave request submitted')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Leave')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              CustomTextField(
                controller: _reasonController,
                label: 'Reason',
                maxLines: 4,
                validator: (v) =>
                    Validators.requiredField(v, fieldName: 'Reason'),
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                title: Text(
                  _start == null
                      ? 'Select start date'
                      : 'Start: ${dateFormat.format(_start!)}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(true),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                title: Text(
                  _end == null
                      ? 'Select end date'
                      : 'End: ${dateFormat.format(_end!)}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(false),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Submit Request',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

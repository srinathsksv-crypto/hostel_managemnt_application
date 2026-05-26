import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/utils/role_utils.dart';
import 'package:hostel_management_application/core/utils/validators.dart';
import 'package:hostel_management_application/core/widgets/custom_text_field.dart';
import 'package:hostel_management_application/core/widgets/primary_button.dart';
import 'package:hostel_management_application/models/user_model.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _phoneController = TextEditingController();
  UserRole _role = UserRole.student;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _studentIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.signUp(
      email: _emailController.text,
      password: _passwordController.text,
      fullName: _nameController.text,
      role: _role,
      studentId:
          _role == UserRole.student ? _studentIdController.text : null,
      phone: _phoneController.text,
    );
    if (!mounted) return;
    if (success && auth.user != null) {
      final route = isStaffRole(auth.user!.role)
          ? AppRoutes.adminHome
          : AppRoutes.studentHome;
      Navigator.pushReplacementNamed(context, route);
    } else if (auth.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.register)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                CustomTextField(
                  controller: _nameController,
                  label: AppStrings.fullName,
                  prefixIcon: Icons.person_outline,
                  validator: (v) =>
                      Validators.requiredField(v, fieldName: 'Full name'),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _emailController,
                  label: AppStrings.email,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _passwordController,
                  label: AppStrings.password,
                  obscureText: true,
                  prefixIcon: Icons.lock_outline,
                  validator: Validators.password,
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _phoneController,
                  label: AppStrings.phone,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  validator: Validators.phone,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<UserRole>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: AppStrings.role),
                  items: UserRole.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(roleLabel(r)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _role = v ?? UserRole.student),
                ),
                if (_role == UserRole.student) ...[
                  const SizedBox(height: AppSpacing.md),
                  CustomTextField(
                    controller: _studentIdController,
                    label: AppStrings.studentId,
                    prefixIcon: Icons.badge_outlined,
                    validator: (v) =>
                        Validators.requiredField(v, fieldName: 'Student ID'),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: AppStrings.register,
                  isLoading: auth.status == AuthStatus.loading,
                  onPressed: _register,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

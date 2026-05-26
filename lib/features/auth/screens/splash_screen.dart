import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_management_application/core/constants/app_colors.dart';
import 'package:hostel_management_application/core/constants/app_strings.dart';
import 'package:hostel_management_application/core/constants/app_spacing.dart';
import 'package:hostel_management_application/core/routes/app_routes.dart';
import 'package:hostel_management_application/core/utils/role_utils.dart';
import 'package:hostel_management_application/providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), _navigate);
  }

  void _navigate() {
    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    if (auth.isAuthenticated && auth.user != null) {
      final route = isStaffRole(auth.user!.role)
          ? AppRoutes.adminHome
          : AppRoutes.studentHome;
      Navigator.pushReplacementNamed(context, route);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment_rounded,
              size: 80,
              color: Colors.white.withValues(alpha: 0.95),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.tagline,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

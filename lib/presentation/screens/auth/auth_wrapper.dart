// lib/presentation/screens/auth/auth_wrapper.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:delivery_app/domain/providers/auth_provider.dart';
import 'package:delivery_app/presentation/screens/auth/login_screen.dart';
import 'package:delivery_app/presentation/screens/auth/complete_profile_screen.dart';
import 'package:delivery_app/presentation/screens/main/home_screen.dart';


class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // ✅ تحميل البيانات
    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // ✅ غير مسجل دخول
    if (!authProvider.isAuthenticated) {
      return const LoginScreen();
    }

    // ✅ مسجل دخول ولكن يحتاج إكمال الملف الشخصي (سائق)
    // if (authProvider.shouldCompleteProfile) {
    //   return const CompleteProfileScreen();
    // }

    // ✅ مسجل دخول وملفه مكتمل
    if (authProvider.user?.userType == 'driver') {
      return const DriverHomeScreen();
    } else {
      return const DriverHomeScreen();
    }
  }
}
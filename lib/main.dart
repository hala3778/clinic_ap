import 'package:clinic_app/core/constants/app_colors.dart';
import 'package:clinic_app/features/auth/data/providers/auth_provider.dart';
import 'package:clinic_app/features/auth/presentation/login_screen.dart';
import 'package:clinic_app/features/clinic/presentation/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider()..restoreSession(),
      child: MaterialApp(
        title: 'Clinic App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryBlue),
          scaffoldBackgroundColor: AppColors.background,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.isLoggedIn && auth.user != null) {
      return MainShell(
        userName: auth.user!.fullName,
        role: auth.user!.role,
        userId: auth.user!.id,
        doctorId: auth.user!.doctorId,
      );
    }

    return const LoginScreen();
  }
}

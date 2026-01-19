import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/data/repositories/auth_repository.dart';
import '../../../../core/services/biometric_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final authBloc = context.read<AuthBloc>();
    authBloc.add(AuthCheckRequested());

    // We need to wait for AuthBloc to yield a state, or check logic here?
    // AuthCheckRequested is async but Bloc state change happens on next tick.
    // Better to listen to Bloc in build, but for Splash we can just use repository directly?
    // Using Bloc is cleaner but requires StreamSubscription.
    // Let's use Repository directly for "Launch Decision" to allow sync-like flow.

    final authRepo = context.read<AuthRepository>();
    final token = await authRepo.getToken();

    if (token != null) {
      // User is logged in. Check Biometrics.
      final bioService = BiometricService();
      final bioEnabled = await bioService.isBiometricEnabled();
      if (bioEnabled) {
        if (mounted) context.go('/biometric-login');
      } else {
        if (mounted) context.go('/');
      }
    } else {
      if (mounted) context.go('/language');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sports_soccer, size: 80, color: Colors.deepPurple),
            SizedBox(height: 20),
            Text(
              'Game Prediction',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

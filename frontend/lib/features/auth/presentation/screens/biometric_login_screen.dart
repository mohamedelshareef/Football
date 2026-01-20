import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import '../../../../core/services/biometric_service.dart';
import '../bloc/auth_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BiometricLoginScreen extends StatefulWidget {
  final BiometricService? biometricService;
  const BiometricLoginScreen({super.key, this.biometricService});

  @override
  State<BiometricLoginScreen> createState() => _BiometricLoginScreenState();
}

class _BiometricLoginScreenState extends State<BiometricLoginScreen> {
  late final BiometricService _biometricService;

  @override
  void initState() {
    super.initState();
    _biometricService = widget.biometricService ?? BiometricService();
    _authenticate();
  }

  String _message = 'Authenticate to continue';

  Future<void> _authenticate() async {
    bool authenticated = await _biometricService.authenticate();
    if (authenticated) {
      if (mounted) context.go('/');
    } else {
      if (mounted) {
        setState(() {
          _message = 'Authentication failed. Tap to retry.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fingerprint, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 20),
            Text(_message, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _authenticate,
              child: const Text('Retry'),
            ),
            TextButton(
              onPressed: () {
                context.read<AuthBloc>().add(AuthLogout());
                context.go('/login');
              },
              child: const Text('Use different account'),
            ),
          ],
        ),
      ),
    );
  }
}

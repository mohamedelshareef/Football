import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/settings_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return ListView(
            children: [
              const _SectionHeader(title: 'General'),
              ListTile(
                leading: const Icon(Icons.language),
                title: const Text('Language'),
                subtitle: Text(
                  state.locale.languageCode == 'en' ? 'English' : 'Arabic',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final newLocale = state.locale.languageCode == 'en'
                      ? const Locale('ar')
                      : const Locale('en');
                  context.read<SettingsBloc>().add(ChangeLocale(newLocale));
                },
              ),
              const Divider(),
              const _SectionHeader(title: 'Security'),
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('Biometric Login'),
                value: state.isBiometricEnabled,
                onChanged: (value) async {
                  final service = context.read<BiometricService>();
                  final available = await service.isBiometricAvailable();
                  if (available) {
                    // ignore: use_build_context_synchronously
                    if (!context.mounted) return;
                    context.read<SettingsBloc>().add(ToggleBiometric(value));
                  } else {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Biometrics not available on device'),
                      ),
                    );
                  }
                },
              ),
              const Divider(),
              const _SectionHeader(title: 'Information'),
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help & Support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/support'),
              ),
              ListTile(
                leading: const Icon(Icons.rule),
                title: const Text('Game Rules'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/settings/rules'),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip),
                title: const Text('Privacy Policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  context.push('/settings/privacy');
                },
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<AuthBloc>().add(AuthLogout());
                    context.go('/login'); // Force navigation to login
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

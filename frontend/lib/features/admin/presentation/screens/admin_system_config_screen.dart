import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class AdminSystemConfigScreen extends StatefulWidget {
  const AdminSystemConfigScreen({super.key});

  @override
  State<AdminSystemConfigScreen> createState() =>
      _AdminSystemConfigScreenState();
}

class _AdminSystemConfigScreenState extends State<AdminSystemConfigScreen> {
  // Mock settings for now, in real app fetch from /system-settings
  List<Map<String, dynamic>> _settings = [
    {
      'key': 'maintenance_mode',
      'value': 'false',
      'type': 'boolean',
      'desc': 'Enable Maintenance Mode',
    },
    {
      'key': 'allow_signups',
      'value': 'true',
      'type': 'boolean',
      'desc': 'Allow New User Signups',
    },
    {
      'key': 'max_teams_per_user',
      'value': '1',
      'type': 'number',
      'desc': 'Max Teams Per User',
    },
    {
      'key': 'feature_joker',
      'value': 'true',
      'type': 'boolean',
      'desc': 'Enable Joker Feature',
    },
    {
      'key': 'feature_chat',
      'value': 'true',
      'type': 'boolean',
      'desc': 'Enable Team Chat',
    },
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchSettings();
  }

  Future<void> _fetchSettings() async {
    setState(() => _isLoading = true);
    try {
      final client = context.read<ApiClient>();
      final response = await client.get('/system-settings');
      if (response is List) {
        setState(() {
          _settings = response.map((e) => e as Map<String, dynamic>).toList();
        });
      }
    } catch (e) {
      // Allow fallback to mock if empty or error (e.g. first run)
      debugPrint('Failed to load settings: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateSetting(String key, String value) async {
    try {
      final client = context.read<ApiClient>();
      await client.patch('/system-settings/$key', {'value': value});
      await _fetchSettings(); // Refresh
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Setting updated')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'System Configuration',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _settings.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final setting = _settings[index];
                return _buildSettingItem(setting);
              },
            ),
    );
  }

  Widget _buildSettingItem(Map<String, dynamic> setting) {
    final type = setting['type'] ?? 'string';
    final key = setting['key'];
    final value = setting['value'].toString();
    final desc = setting['description'] ?? setting['desc'] ?? key;

    final isBoolean = type == 'boolean';

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: isBoolean
          ? SwitchListTile(
              activeThumbColor: AppTheme.primary,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              title: Text(
                desc,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                key,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
              value: value == 'true',
              onChanged: (newValue) => _updateSetting(key, newValue.toString()),
            )
          : ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              title: Text(
                desc,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '$key: $value',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
              trailing: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.edit,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                  onPressed: () {
                    _showEditDialog(key, value);
                  },
                ),
              ),
            ),
    );
  }

  void _showEditDialog(String key, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: Text('Edit $key', style: const TextStyle(color: Colors.white)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.white.withOpacity(0.5)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateSetting(key, controller.text);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Save', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}

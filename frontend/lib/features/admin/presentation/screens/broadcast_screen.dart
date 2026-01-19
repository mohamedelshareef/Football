import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class BroadcastScreen extends StatelessWidget {
  const BroadcastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        title: const Text('Broadcast Center'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'New Broadcast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Message Body',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              // Rule 2: No Non-Functional UI.
              // ElevatedButton.icon(
              //   onPressed: () {},
              //   icon: const Icon(Icons.send),
              //   label: const Text('SEND BROADCAST'),
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: AppTheme.primary,
              //     foregroundColor: Colors.white,
              //   ),
              // ),const EdgeInsets.symmetric(vertical: 16),
              // The original button was here. It is commented out as per instruction.
              // child: ElevatedButton.icon(
              //   icon: const Icon(Icons.send),
              //   label: const Text('SEND BROADCAST'),
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: AppTheme.primary,
              //     foregroundColor: Colors.black,
              //     padding: const EdgeInsets.symmetric(vertical: 16),
              //   ),
              //   onPressed: () {},
              // ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Rules'),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go('/'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '1. Prediction Rules',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Exact Score: 3 Points\n'
              '• Correct Outcome (Win/Draw/Loss): 1 Point\n'
              '• Incorrect Outcome: 0 Points',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 24),
            Text(
              '2. Submission Deadline',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Predictions must be submitted before the official match start time.\n'
              '• Once the match starts, predictions are locked.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 24),
            Text(
              '3. Leaderboard',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Global Leaderboard ranks all users by total points.\n'
              '• Tie-breakers are typically based on number of exact scores (future feature).',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

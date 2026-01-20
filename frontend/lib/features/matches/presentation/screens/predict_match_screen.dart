import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/repositories/matches_repository.dart';
import '../../data/models/match.dart';
import '../widgets/joker_confirm_modal.dart';

class PredictMatchScreen extends StatefulWidget {
  final TournamentMatch match;

  const PredictMatchScreen({super.key, required this.match});

  @override
  State<PredictMatchScreen> createState() => _PredictMatchScreenState();
}

class _PredictMatchScreenState extends State<PredictMatchScreen> {
  int _homeScore = 0;
  int _awayScore = 0;
  bool _isJoker = false;
  bool _isSubmitting = false;
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _checkLockStatus();
  }

  void _checkLockStatus() {
    // Lock if match starts in less than 15 minutes or has started
    final now = DateTime.now();
    // Assuming widget.match.startTime is DateTime. If string, parse it.
    // Based on repository it seems to be passed as DateTime or String.
    // Let's rely on the model definition.
    // If logic needed:
    if (widget.match.startTime.difference(now).inMinutes < 15) {
      setState(() => _isLocked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: Stack(
        children: [
          // Ambient Glow
          Positioned(
            top: -100,
            left: -100,
            child: Opacity(
              opacity: 0.1,
              child: Container(
                width: 400,
                height: 400,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primary,
                ).withBlur(radius: 100),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                        onPressed: () => context.pop(),
                      ),
                      Column(
                        children: [
                          const Text(
                            'World Cup 2026',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'MATCHDAY 12',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: AppTheme.surfaceDark,
                            builder: (context) => Container(
                              padding: const EdgeInsets.all(24),
                              height: 250,
                              child: Column(
                                children: [
                                  const Text(
                                    'Match Insights',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Mock Stats Table
                                  Table(
                                    border: TableBorder.all(
                                      color: Colors.white.withOpacity(0.1),
                                    ),
                                    children: [
                                      TableRow(
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary.withOpacity(
                                            0.2,
                                          ),
                                        ),
                                        children: const [
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Text(
                                              'Head-to-Head',
                                              style: TextStyle(
                                                color: AppTheme.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Center(
                                              child: Text(
                                                'Wins',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const TableRow(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Text(
                                              'Home Team',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Center(
                                              child: Text(
                                                '4',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const TableRow(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Text(
                                              'Away Team',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.all(8.0),
                                            child: Center(
                                              child: Text(
                                                '2',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  ElevatedButton(
                                    onPressed: () => context.pop(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppTheme.primary,
                                    ),
                                    child: const Text(
                                      'Close',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceDark,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.insights,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      bottom: 100,
                    ), // Space for FAB
                    child: Column(
                      children: [
                        // Section Header
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Text(
                            'GROUP C • KICK-OFF IN 2H 15M',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),

                        // Match Identity
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildTeamColumn(widget.match.homeTeam.name),
                              const Text(
                                'VS',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              _buildTeamColumn(widget.match.awayTeam.name),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),
                        const Text(
                          'PREDICT THE SCORE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),

                        if (_isLocked)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.lock,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'PREDICTIONS LOCKED',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 32),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: AbsorbPointer(
                            absorbing: _isLocked,
                            child: Opacity(
                              opacity: _isLocked ? 0.5 : 1.0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildScoreControl(
                                    _homeScore,
                                    (val) => setState(() => _homeScore = val),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: Text(
                                      ':',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 32,
                                        fontWeight: FontWeight.w300,
                                      ),
                                    ),
                                  ),
                                  _buildScoreControl(
                                    _awayScore,
                                    (val) => setState(() => _awayScore = val),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Joker
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: AbsorbPointer(
                            absorbing: _isLocked,
                            child: Opacity(
                              opacity: _isLocked ? 0.5 : 1.0,
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceDark,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primary.withValues(
                                          alpha: 0.2,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.casino,
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'APPLY JOKER',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            'DOUBLE YOUR POINTS ON THIS MATCH',
                                            style: TextStyle(
                                              color: Colors.white.withValues(
                                                alpha: 0.5,
                                              ),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: _isJoker,
                                      activeThumbColor: AppTheme.primary,
                                      onChanged: (val) {
                                        if (val) {
                                          showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            isScrollControlled: true,
                                            builder: (context) =>
                                                JokerConfirmModal(
                                                  onConfirm: () => setState(
                                                    () => _isJoker = true,
                                                  ),
                                                  onCancel: () => setState(
                                                    () => _isJoker = false,
                                                  ),
                                                ),
                                          );
                                        } else {
                                          setState(() => _isJoker = false);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Stats Bar
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatBox('Global Win %', 'USA 42%'),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildStatBox('Avg. Score', '2.1 - 1.4'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Fixed Bottom CTA
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppTheme.backgroundDark,
                    AppTheme.backgroundDark.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: ElevatedButton(
                onPressed: (_isSubmitting || _isLocked)
                    ? null
                    : _submitPrediction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLocked
                      ? Colors.grey
                      : const Color(0xFFD9C377), // Premium Gold
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: Colors.black.withValues(alpha: 0.5),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isLocked
                                ? 'PREDICTIONS CLOSED'
                                : 'SAVE PREDICTION',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                            ),
                          ),
                          if (!_isLocked) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.bolt),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamColumn(String name) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 2,
            ),
            image: _getFlagAsset(name) != null
                ? DecorationImage(
                    image: AssetImage(_getFlagAsset(name)!),
                    fit: BoxFit.cover,
                    scale: 3, // Adjust scale if needed, or stick to child
                  )
                : null,
          ),
          child: _getFlagAsset(name) == null
              ? const Icon(Icons.flag, size: 40, color: Colors.white)
              : null, // If asset exists, show nothing child (bg image handles it) or use child Image
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreControl(int score, Function(int) onChanged) {
    return Column(
      children: [
        _buildControlButton(Icons.add, () => onChanged(score + 1)),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primary, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.3),
                blurRadius: 20,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            score.toString(),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 40,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        _buildControlButton(Icons.remove, () {
          if (score > 0) onChanged(score - 1);
        }),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Icon(
          icon,
          color: icon == Icons.add ? AppTheme.primary : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.backgroundDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitPrediction() async {
    setState(() => _isSubmitting = true);
    try {
      await context.read<MatchesRepository>().predictMatch(
        widget.match.id,
        _homeScore,
        _awayScore,
        isJoker: _isJoker,
      );

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Prediction Saved! ⚡️'),
          backgroundColor: AppTheme.primary,
        ),
      );
      context.pop();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
      setState(() => _isSubmitting = false);
    }
  }

  String? _getFlagAsset(String teamName) {
    switch (teamName.toUpperCase()) {
      case 'USA':
        return 'assets/images/flags/usa.png';
      case 'ENGLAND':
        return 'assets/images/flags/england.png';
      case 'ARGENTINA':
        return 'assets/images/flags/argentina.png';
      case 'FRANCE':
        return 'assets/images/flags/france.png';
      case 'BRAZIL':
        return 'assets/images/flags/brazil.png';
      case 'JAPAN':
        return 'assets/images/flags/japan.png';
      default:
        return null;
    }
  }
}

extension TextStyleExt on TextStyle {
  // Quick fix for uppercase property which does not exist directly
  // ignored
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/match.dart';

class MatchCard extends StatelessWidget {
  final TournamentMatch match;
  final VoidCallback onTap;
  final String? homeFlagPath;
  final String? awayFlagPath;

  MatchCard({
    super.key,
    required this.match,
    required this.onTap,
    this.homeFlagPath,
    this.awayFlagPath,
  });

  @override
  Widget build(BuildContext context) {
    // Cyberpunk Gradient
    // Cyberpunk Gradient
    final gradient = AppTheme.surfaceGradient;

    final isLive = match.status == 'LIVE';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: gradient,
          border: Border.all(color: AppTheme.textWhite.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.2,
              ), // Black is fine for shadow
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Live Indicator
              if (isLive)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppTheme.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'LIVE 75\'', // Text should be dynamic in reality
                          style: TextStyle(
                            color: AppTheme.error,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Notification Icon (Upcoming)
              if (!isLive && match.status == 'SCHEDULED')
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    icon: Icon(
                      Icons.notifications_active_outlined,
                      color: AppTheme.textLight,
                      size: 20,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Match notifications enabled'),
                        ),
                      );
                    },
                  ),
                ),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Home Team
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  shape: BoxShape.circle,
                                ),
                                child: homeFlagPath != null
                                    ? Image.asset(
                                        homeFlagPath!,
                                        width: 32,
                                        height: 32,
                                      )
                                    : const Icon(
                                        Icons.flag,
                                        color: AppTheme.textWhite,
                                        size: 32,
                                      ), // Flag placeholder
                              ),
                              const SizedBox(height: 12),
                              Text(
                                match.homeTeam.name,
                                style: const TextStyle(
                                  color: AppTheme.textWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Score or Time
                        Expanded(
                          child: Column(
                            children: [
                              if (match.status == 'FINISHED' ||
                                  match.status == 'LIVE')
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      match.homeScore.toString(),
                                      style: const TextStyle(
                                        color: AppTheme.textWhite,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                      ),
                                      child: Text(
                                        ':',
                                        style: TextStyle(
                                          color: AppTheme.textLight,
                                          fontSize: 24,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      match.awayScore.toString(),
                                      style: const TextStyle(
                                        color: AppTheme.textWhite,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isLive
                                        ? Colors.transparent
                                        : AppTheme.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    DateFormat('HH:mm').format(match.startTime),
                                    style: TextStyle(
                                      color: isLive
                                          ? AppTheme.textWhite
                                          : AppTheme.primary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 8),
                              Text(
                                'GROUP A', // Dynamic Group needed
                                style: TextStyle(
                                  color: AppTheme.textLight,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Away Team
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  shape: BoxShape.circle,
                                ),
                                child: awayFlagPath != null
                                    ? Image.asset(
                                        awayFlagPath!,
                                        width: 32,
                                        height: 32,
                                      )
                                    : const Icon(
                                        Icons.flag,
                                        color: AppTheme.textWhite,
                                        size: 32,
                                      ), // Flag placeholder
                              ),
                              const SizedBox(height: 12),
                              Text(
                                match.awayTeam.name,
                                style: const TextStyle(
                                  color: AppTheme.textWhite,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(color: Colors.white.withValues(alpha: 0.05)),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 12,
                          color: AppTheme.textLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Stadium Name, City', // Dynamic needed
                          style: TextStyle(
                            color: AppTheme.textLight,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

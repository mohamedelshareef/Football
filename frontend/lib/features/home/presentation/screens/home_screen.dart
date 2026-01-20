import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../bloc/home_bloc.dart';
import '../../data/models/home_feed_item.dart';
import '../../../leaderboard/presentation/bloc/leaderboard_bloc.dart';

class HomeScreen extends StatefulWidget {
  final FlutterSecureStorage? storage;
  const HomeScreen({super.key, this.storage});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FlutterSecureStorage _storage;

  @override
  void initState() {
    super.initState();
    _storage = widget.storage ?? const FlutterSecureStorage();
    _checkTutorial();
    // Trigger data refresh if needed
    context.read<AuthBloc>().add(AuthCheckRequested());
  }

  Future<void> _checkTutorial() async {
    final hasSeen = await _storage.read(key: 'hasSeenTutorial');
    if (hasSeen != 'true') {
      if (mounted) _showTutorial();
    }
  }

  void _showTutorial() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text(
          'Welcome to the Arena! ⚽️',
          style: TextStyle(color: Colors.white),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Here is how to play:',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              '1. Select a Tournament',
              style: TextStyle(color: Colors.white),
            ),
            Text(
              '2. Create or Join a Team',
              style: TextStyle(color: Colors.white),
            ),
            Text('3. Predict & Win!', style: TextStyle(color: Colors.white)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await _storage.write(key: 'hasSeenTutorial', value: 'true');
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text(
              'Let\'s Go!',
              style: TextStyle(color: AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Fallback for loading/unauth
        final user = state is AuthAuthenticated ? state.user : null;
        final displayName = user?.displayName ?? 'Player';
        final totalPoints = user?.totalPoints ?? 0;
        final avatarUrl = user?.avatarUrl;

        return Scaffold(
          backgroundColor: AppTheme.backgroundDark,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, displayName, avatarUrl),
                  _buildStatsGrid(context, totalPoints),
                  _buildFeaturedMatch(context),
                  _buildQuickActions(context, user),
                  _buildLiveFeed(context),
                  const SizedBox(height: 100), // Spacing for bottom nav
                ],
              ),
            ),
          ),
          bottomNavigationBar: _buildBottomNav(context, user),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    String displayName,
    String? avatarUrl,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
                child: ClipOval(child: _buildAvatar(avatarUrl)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back',
                    style: TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () => context.push('/notifications'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? url) {
    if (url == null || url.isEmpty) {
      return Image.asset(
        'assets/images/user_avatar_high_res.png',
        fit: BoxFit.cover,
      );
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Image.asset('assets/images/user_avatar_high_res.png'),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => const CircularProgressIndicator(),
      errorWidget: (context, url, error) =>
          Image.asset('assets/images/user_avatar_high_res.png'),
    );
  }

  Widget _buildStatsGrid(BuildContext context, int totalPoints) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: BlocBuilder<LeaderboardBloc, LeaderboardState>(
              builder: (context, state) {
                String rank = '#-';
                String badge = 'UNRANKED';

                if (state is LeaderboardLoaded) {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    final index = state.users.indexWhere(
                      (u) => u.id == authState.user.id,
                    );
                    if (index != -1) {
                      rank = '#${index + 1}';
                      if (index < 10)
                        badge = 'TOP 10';
                      else if (index < 100)
                        badge = 'TOP 100';
                      else
                        badge = 'RISING STAR';
                    }
                  }
                }

                return GestureDetector(
                  onTap: () => context.push('/leaderboard'),
                  child: _buildStatCard(
                    context,
                    icon: Icons.emoji_events,
                    iconColor: const Color(0xFFFFD700), // Gold
                    badgeText: badge,
                    value: rank,
                    label: 'Global Rank',
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildStatCard(
              context,
              icon: Icons.bolt,
              iconColor: AppTheme.primary,
              badgeText: '+XP', // Dynamic?
              value: totalPoints.toString(),
              label: 'Total Points',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String badgeText,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderDark),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppTheme.textLight,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedMatch(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'FEATURED MATCH',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 350,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: AppTheme.surfaceDark,
              image: const DecorationImage(
                image: AssetImage('assets/images/stadium_bg.png'), // Stadium
                fit: BoxFit.cover,
                opacity: 0.4,
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Stack(
              children: [
                // Gradient Overlay
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppTheme.backgroundDark.withValues(alpha: 0.3),
                        AppTheme.backgroundDark.withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Teams
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTeamNode('USA', 'assets/images/flags/usa.png'),
                          const Text(
                            'VS',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 24,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          _buildTeamNode(
                            'ENG',
                            'assets/images/flags/england.png',
                          ),
                        ],
                      ),

                      // Match Info & Button
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'USA vs. ENGLAND',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Predictions close soon',
                                      style: TextStyle(
                                        color: AppTheme.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  // Navigate to tournaments to find the match
                                  context.push('/tournaments');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: AppTheme.backgroundDark,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('PREDICT'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Timer (Mock)
                          Row(
                            children: [
                              _buildTimerUnit('02', 'HRS'),
                              const SizedBox(width: 8),
                              _buildTimerUnit('45', 'MIN'),
                              const SizedBox(width: 8),
                              _buildTimerUnit('12', 'SEC', isPrimary: true),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamNode(String code, String flagUrl) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Image.asset(flagUrl, fit: BoxFit.contain),
        ),
        const SizedBox(height: 8),
        Text(
          code,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTimerUnit(String value, String label, {bool isPrimary = false}) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.backgroundDark.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: isPrimary ? AppTheme.primary : Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, dynamic user) {
    final hasSquad = user?.squads != null && user!.squads!.isNotEmpty;
    final squadRoute = hasSquad
        ? '/squad/lobby/${user.squads![0]['id']}'
        : '/squad/join';

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _buildQuickActionItem(
            context,
            Icons.card_giftcard,
            'Rewards',
            '/prizes',
          ),
          const SizedBox(width: 16),
          _buildQuickActionItem(
            context,
            Icons.menu_book,
            'Rules',
            '/settings/rules',
          ),
          const SizedBox(width: 16),
          _buildQuickActionItem(context, Icons.group, 'My Squad', squadRoute),
          const SizedBox(width: 16),
          _buildQuickActionItem(
            context,
            Icons.history,
            'History',
            '/profile/edit',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: AppTheme.primary),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textLight,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveFeed(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live Feed',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/notifications'),
                child: Text(
                  'VIEW ALL',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state is HomeLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is HomeLoaded) {
                return Column(
                  children: state.feedItems.map((item) {
                    // Simple mapped icon logic for demo
                    IconData icon = Icons.info;
                    Color color = Colors.grey;
                    if (item.iconName == 'trending_up') {
                      icon = Icons.trending_up;
                      color = AppTheme.primary;
                    } else if (item.iconName == 'military_tech') {
                      icon = Icons.workspace_premium;
                      color = const Color(0xFFFFD700);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildFeedItem(
                        icon,
                        color,
                        item.title,
                        item.description,
                      ),
                    );
                  }).toList(),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeedItem(
    IconData icon,
    Color color,
    String title,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.backgroundDark,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, dynamic user) {
    final hasSquad = user?.squads != null && user!.squads!.isNotEmpty;
    final squadRoute = hasSquad
        ? '/squad/lobby/${user.squads![0]['id']}'
        : '/squad/join';

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, Icons.home, 'Home', true, '/'),
          _buildNavItem(
            context,
            Icons.sports_soccer,
            'Matches',
            false,
            '/tournaments',
          ),
          _buildNavItem(
            context,
            Icons.leaderboard,
            'Rank',
            false,
            '/leaderboard',
          ),
          _buildNavItem(context, Icons.forum, 'Chat', false, squadRoute),
          _buildNavItem(context, Icons.person, 'Profile', false, '/profile'),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String label,
    bool isActive,
    String route,
  ) {
    return GestureDetector(
      onTap: () {
        if (!isActive) context.go(route);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? AppTheme.primary : AppTheme.textLight),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: isActive ? AppTheme.primary : AppTheme.textLight,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

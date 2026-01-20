import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/tournament_bloc.dart';
import '../../data/models/tournament.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TournamentSelectScreen extends StatefulWidget {
  const TournamentSelectScreen({super.key});

  @override
  State<TournamentSelectScreen> createState() => _TournamentSelectScreenState();
}

class _TournamentSelectScreenState extends State<TournamentSelectScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TournamentBloc>().add(LoadTournaments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Premium TopAppBar
            const _PremiumTopAppBar(),

            Expanded(
              child: BlocBuilder<TournamentBloc, TournamentState>(
                builder: (context, state) {
                  if (state is TournamentLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TournamentError) {
                    return Center(
                      child: Text(
                        'Error: ${state.message}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  } else if (state is TournamentLoaded) {
                    if (state.tournaments.isEmpty) {
                      return const Center(
                        child: Text(
                          'No active tournaments found.',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    // Split into Featured (first) and Grid (others)
                    final featured = state.tournaments.first;
                    final others = state.tournaments.length > 1
                        ? state.tournaments.sublist(1)
                        : [];

                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Greeting Section
                          const SizedBox(height: 16),
                          RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                              children: [
                                const TextSpan(text: 'Welcome back,\n'),
                                TextSpan(
                                  text: 'Champion',
                                  style: TextStyle(color: AppTheme.primary),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Select a global arena to start your predictions.',
                            style: TextStyle(
                              color: Colors.white.withOpacity( 0.6),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Featured Tournament Card
                          _buildFeaturedCard(context, featured),

                          const SizedBox(height: 24),

                          // Secondary Grid
                          if (others.isNotEmpty)
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 0.85,
                                  ),
                              itemCount: others.length,
                              itemBuilder: (context, index) {
                                return _buildSecondaryCard(
                                  context,
                                  others[index],
                                );
                              },
                            ),

                          const SizedBox(height: 32),

                          // Stats Snippet Section
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity( 0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.primary.withOpacity( 0.1),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Your Season Stats',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => context.go('/profile'),
                                      child: Text(
                                        'VIEW PROFILE',
                                        style: TextStyle(
                                          color: AppTheme.primary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStatItem('Accuracy', '84%'),
                                    _buildVerticalDivider(),
                                    _buildStatItem('Rank', '#1,104'),
                                    _buildVerticalDivider(),
                                    _buildStatItem('Wins', '12'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    );
                  }
                  return const Center(
                    child: Text(
                      'Please wait...',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedCard(BuildContext context, Tournament tournament) {
    return GestureDetector(
      onTap: () {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          final userSquads = authState.user.squads ?? [];
          final existingSquad = userSquads.firstWhere(
            (s) => s['tournamentId'] == tournament.id,
            orElse: () => null,
          );

          if (existingSquad != null) {
            // User Request: Go straight to matches/predictions
            context.go('/matches/${tournament.id}');
          } else {
            context.push('/squad/options', extra: tournament.id);
          }
        } else {
          context.push('/squad/options', extra: tournament.id);
        }
      },
      child: Container(
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity( 0.1)),
          color: AppTheme.surfaceDark,
          image: DecorationImage(
            image: AssetImage(_getTournamentImage(tournament.name)),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity( 0.1),
              blurRadius: 20,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Gradient Overlay
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity( 0.0),
                    Colors.black.withOpacity( 0.8),
                  ],
                ),
              ),
            ),
            // Featured Badge
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'FEATURED',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GLOBAL STAGE',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tournament.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            'REGISTRATION OPEN',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity( 0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: const Text(
                          'ENTER',
                          style: TextStyle(
                            color: AppTheme.backgroundDark,
                            fontWeight: FontWeight.bold,
                          ),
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
    );
  }

  Widget _buildSecondaryCard(BuildContext context, Tournament tournament) {
    return GestureDetector(
      onTap: () {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          final userSquads = authState.user.squads ?? [];
          final existingSquad = userSquads.firstWhere(
            (s) => s['tournamentId'] == tournament.id,
            orElse: () => null,
          );

          if (existingSquad != null) {
            // User Request: Go straight to matches/predictions
            context.go('/matches/${tournament.id}');
          } else {
            context.push('/squad/options', extra: tournament.id);
          }
        } else {
          context.push('/squad/options', extra: tournament.id);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity( 0.1)),
          color: AppTheme.surfaceDark,
          image: DecorationImage(
            image: AssetImage(_getTournamentImage(tournament.name)),
            fit: BoxFit.cover,
            opacity: 0.6,
          ),
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity( 0.9),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    tournament.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'UPCOMING',
                        style: TextStyle(
                          color: Colors.white30,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.lock_outline,
                        color: Colors.white.withOpacity( 0.3),
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity( 0.4),
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withOpacity( 0.1),
    );
  }

  String _getTournamentImage(String name) {
    if (name.contains('FIFA') || name.contains('World')) {
      return 'assets/images/tournaments/world_cup.png';
    } else if (name.contains('UEFA') || name.contains('Champions')) {
      return 'assets/images/tournaments/ucl.png';
    } else if (name.contains('NBA') || name.contains('Basket')) {
      return 'assets/images/tournaments/nba.png';
    }
    return 'assets/images/tournaments/world_cup.png'; // Fallback
  }
}

class _PremiumTopAppBar extends StatelessWidget {
  const _PremiumTopAppBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primary.withOpacity( 0.2),
                  ),
                  color: AppTheme.primary.withOpacity( 0.1),
                  image: const DecorationImage(
                    image: CachedNetworkImageProvider(
                      'https://i.pravatar.cc/150?img=12',
                    ), // Mock
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Arena',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'PRO SERIES',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () {
              context.read<AuthBloc>().add(AuthLogout());
              context.go('/login');
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity( 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.logout, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

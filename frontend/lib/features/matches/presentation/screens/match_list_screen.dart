import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/match_bloc.dart';
import '../widgets/match_card.dart';

class MatchListScreen extends StatefulWidget {
  final String tournamentId;

  const MatchListScreen({super.key, required this.tournamentId});

  @override
  State<MatchListScreen> createState() => _MatchListScreenState();
}

class _MatchListScreenState extends State<MatchListScreen> {
  final String _selectedFilter = 'All Matches';

  @override
  void initState() {
    super.initState();
    context.read<MatchBloc>().add(LoadMatches(widget.tournamentId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: BlocBuilder<MatchBloc, MatchState>(
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(context),

                // Search & Filter
                _buildSearchAndFilter(),

                // Tabs
                _buildStageTabs(),

                // Main Content
                Expanded(child: _buildMatchContent(state)),

                // Bottom Nav Placeholder (handled by Shell in real app, but visual logic here)
                // Keeping it clean for now as per design
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.sports_soccer,
                  color: AppTheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'World Cup 2026',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'MATCH CENTER',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () => context.push('/notifications'), // Notifications
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF26292d),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.notifications_none,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF273a39).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(Icons.search, color: AppTheme.textLight, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search teams...',
                        hintStyle: TextStyle(color: AppTheme.textLight),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildStageTabs() {
    // Mock Tabs
    final tabs = ['Group Stage', 'Round of 16', 'Quarter-finals', 'Finals'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = index == 0; // Mock selection
          return Container(
            margin: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected ? AppTheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Center(
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textLight,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMatchContent(MatchState state) {
    if (state is MatchLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is MatchError) {
      return Center(
        child: Text(
          'Error: ${state.message}',
          style: const TextStyle(color: Colors.white),
        ),
      );
    } else if (state is MatchLoaded) {
      if (state.matches.isEmpty) {
        return Center(
          child: Text(
            'No matches found.',
            style: TextStyle(color: AppTheme.textLight),
          ),
        );
      }

      return Column(
        children: [
          // Filter Chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildFilterChip('All Matches', true),
                const SizedBox(width: 8),
                _buildFilterChip('Live', false),
                const SizedBox(width: 8),
                _buildFilterChip('Upcoming', false),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.matches.length,
              itemBuilder: (context, index) {
                final match = state.matches[index];
                final showDateHeader =
                    index == 0 ||
                    !_isSameDay(
                      state.matches[index - 1].startTime,
                      match.startTime,
                    );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showDateHeader)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12, top: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              DateFormat('EEEE, MMM d').format(match.startTime),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF26292d),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'GROUP STAGE',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    MatchCard(
                      match: match,
                      onTap: () {
                        context.push('/matches/predict', extra: match);
                      },
                      homeFlagPath: _getFlagAsset(match.homeTeam.name),
                      awayFlagPath: _getFlagAsset(match.awayTeam.name),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary : const Color(0xFF26292d),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppTheme.backgroundDark : Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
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

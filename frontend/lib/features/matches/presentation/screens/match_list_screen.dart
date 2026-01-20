import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/match_bloc.dart';
import '../../../predictions/presentation/bloc/prediction_bloc.dart';
import '../../../predictions/data/models/prediction.dart';
import '../widgets/match_card.dart';

class MatchListScreen extends StatefulWidget {
  final String tournamentId;

  const MatchListScreen({super.key, required this.tournamentId});

  @override
  State<MatchListScreen> createState() => _MatchListScreenState();
}

class _MatchListScreenState extends State<MatchListScreen> {
  String _selectedFilter = 'All Matches';
  String _selectedStage = 'Group Stage';
  String _searchQuery = '';
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<MatchBloc>().add(LoadMatches(widget.tournamentId));
    context.read<PredictionBloc>().add(LoadMyPredictions());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Navigation
            _buildHeader(context),

            // Search & Filter
            _buildSearchAndFilter(),

            // Tabs
            _buildStageTabs(),

            // Main Content
            Expanded(
              child: BlocBuilder<MatchBloc, MatchState>(
                builder: (context, matchState) {
                  return BlocBuilder<PredictionBloc, PredictionState>(
                    builder: (context, predictionState) {
                      List<Prediction> myPredictions = [];
                      if (predictionState is PredictionLoaded) {
                        myPredictions = predictionState.predictions;
                      }

                      return _buildMatchContent(matchState, myPredictions);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1))),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppTheme.backgroundDark,
          selectedItemColor: AppTheme.primary,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          currentIndex: 1, // Matches
          onTap: (index) {
            switch (index) {
              case 0:
                context.go('/');
                break;
              case 1:
                // Already here
                break;
              case 2:
                context.go('/squad/join');
                break;
              case 3:
                context.go('/profile');
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.sports_soccer),
              label: 'Matches',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Squad'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/tournaments');
                  }
                },
              ),
              const SizedBox(width: 4),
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
          Row(
            children: [
              IconButton(
                onPressed: () => context.go('/'),
                tooltip: 'Home',
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.home_filled,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // History Button
              IconButton(
                onPressed: () => context.push('/predictions/history'),
                tooltip: 'My Predictions',
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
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
                color: const Color(0xFF273a39).withOpacity(0.4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Icon(Icons.search, color: AppTheme.textLight, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search teams...',
                        hintStyle: TextStyle(color: AppTheme.textLight),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: AppTheme.textLight,
                        size: 20,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStageTabs() {
    final tabs = ['Group Stage', 'Round of 16', 'Quarter-finals', 'Finals'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final isSelected = tabs[index] == _selectedStage;
          return InkWell(
            onTap: () {
              setState(() {
                _selectedStage = tabs[index];
              });
            },
            child: Container(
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
            ),
          );
        },
      ),
    );
  }

  Widget _buildMatchContent(MatchState state, List<Prediction> predictions) {
    if (state is MatchLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is MatchError) {
      // ... error handling
      return Center(
        child: Text(
          'Error: ${state.message}',
          style: const TextStyle(color: Colors.white),
        ),
      );
    } else if (state is MatchLoaded) {
      // Create a map for fast lookup
      final predictionMap = {for (var p in predictions) p.match.id: p};

      // Filter Logic
      final filteredMatches = state.matches.where((match) {
        // ... (existing filter logic preserved)
        // 1. Stage (Default null to Group Stage)
        final matchStage = match.stage ?? 'Group Stage';
        if (matchStage != _selectedStage) return false;

        // 2. Status
        if (_selectedFilter == 'Live') {
          if (match.status != 'LIVE') return false;
        } else if (_selectedFilter == 'Upcoming') {
          if (match.status == 'FINISHED') return false;
        }

        // 3. Search
        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase();
          final home = match.homeTeam.name.toLowerCase();
          final away = match.awayTeam.name.toLowerCase();
          return home.contains(query) || away.contains(query);
        }

        return true;
      }).toList();

      if (filteredMatches.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sports_soccer, size: 48, color: AppTheme.textLight),
              const SizedBox(height: 16),
              Text(
                'No matches found for $_selectedStage',
                style: TextStyle(color: AppTheme.textLight),
              ),
              if (_selectedFilter != 'All Matches')
                Text(
                  'in $_selectedFilter',
                  style: TextStyle(color: AppTheme.textLight, fontSize: 12),
                ),
            ],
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
                _buildFilterChip(
                  'All Matches',
                  _selectedFilter == 'All Matches',
                ),
                const SizedBox(width: 8),
                _buildFilterChip('Live', _selectedFilter == 'Live'),
                const SizedBox(width: 8),
                _buildFilterChip('Upcoming', _selectedFilter == 'Upcoming'),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredMatches.length,
              itemBuilder: (context, index) {
                final match = filteredMatches[index];

                // Group by Date header logic - requires matching against *filtered* list
                final showDateHeader =
                    index == 0 ||
                    !_isSameDay(
                      filteredMatches[index - 1].startTime,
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
                              _formatDateHeader(match.startTime),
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
                              child: Text(
                                (match.stage ?? 'GROUP STAGE').toUpperCase(),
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
                      userPrediction: predictionMap[match.id],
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

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final matchDate = DateTime(date.year, date.month, date.day);

    if (matchDate == today) {
      return 'Today';
    } else if (matchDate == tomorrow) {
      return 'Tomorrow';
    } else {
      return DateFormat('EEEE, MMM d').format(date);
    }
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary : const Color(0xFF26292d),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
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

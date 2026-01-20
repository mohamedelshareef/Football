import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/squad_bloc.dart';
import '../../data/repositories/squads_repository.dart';

class SquadLobbyScreen extends StatefulWidget {
  final String teamId;

  const SquadLobbyScreen({super.key, required this.teamId});

  @override
  State<SquadLobbyScreen> createState() => _SquadLobbyScreenState();
}

class _SquadLobbyScreenState extends State<SquadLobbyScreen> {
  Squad? _selectedSquad;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    context.read<SquadBloc>().add(LoadMySquads());
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _currentUserId = authState.user.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      body: BlocBuilder<SquadBloc, SquadState>(
        builder: (context, state) {
          if (state is SquadLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is SquadLoaded) {
            if (state.squads.isEmpty) {
              return _buildEmptyState(context);
            }

            // Auto-select squad if only one exists or if teamId is passed (and valid)
            Squad? squadToShow;

            // Try to find the requested teamId
            if (widget.teamId.isNotEmpty && widget.teamId != 'lobby') {
              squadToShow = state.squads
                  .where((s) => s.id == widget.teamId)
                  .firstOrNull;
            }

            // Fallback to selected squad in state
            squadToShow ??= _selectedSquad;

            // Fallback to first squad if only one exists and none selected
            if (squadToShow == null && state.squads.length == 1) {
              squadToShow = state.squads.first;
            }

            // If we have a squad to show, show detail. Otherwise show list.
            if (squadToShow != null) {
              return _buildSquadDetail(context, squadToShow);
            } else {
              return _buildMySquadsList(context, state.squads);
            }
          } else if (state is SquadError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${state.message}',
                    style: const TextStyle(color: AppTheme.textWhite),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_off, size: 64, color: AppTheme.textLight),
          const SizedBox(height: 16),
          const Text(
            "No Squads Found",
            style: TextStyle(
              color: AppTheme.textWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Join or create a squad to get started.",
            style: TextStyle(color: AppTheme.textLight),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/squads/create'),
            child: const Text("Create Squad"),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/squads/join'),
            child: const Text("Join Existing Squad"),
          ),
        ],
      ),
    );
  }

  Widget _buildMySquadsList(BuildContext context, List<Squad> squads) {
    return Stack(
      children: [
        _buildBackground(),
        SafeArea(
          child: Column(
            children: [
              _buildHeader(
                context,
                title: "My Squads",
                showBack: true,
                onBackPressed: () => context.go('/'),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: squads.length,
                  itemBuilder: (context, index) {
                    final squad = squads[index];
                    final memberCount = squad.members?.length ?? 0;
                    final totalPoints =
                        squad.members?.fold(
                          0,
                          (sum, m) => sum! + (m.user?.totalPoints ?? 0),
                        ) ??
                        0;

                    return Card(
                      color: AppTheme.surfaceDark,
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedSquad = squad;
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppTheme.primary.withValues(
                                    alpha: 0.2,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.shield,
                                  color: AppTheme.primary,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      squad.name,
                                      style: const TextStyle(
                                        color: AppTheme.textWhite,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "$memberCount Members",
                                      style: TextStyle(
                                        color: AppTheme.textWhite.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    totalPoints.toString(),
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    "PTS",
                                    style: TextStyle(
                                      color: AppTheme.textLight,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/squads/create'),
                  icon: const Icon(Icons.add),
                  label: const Text("Create New Squad"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSquadDetail(BuildContext context, Squad team) {
    // Sort members by total points descending
    final sortedMembers = List<SquadMember>.from(team.members ?? []);
    sortedMembers.sort(
      (a, b) => (b.user?.totalPoints ?? 0).compareTo(a.user?.totalPoints ?? 0),
    );

    final isCaptain =
        _currentUserId != null && team.captainId == _currentUserId;
    final totalSquadPoints = sortedMembers.fold(
      0,
      (sum, m) => sum + (m.user?.totalPoints ?? 0),
    );

    // Back logic: if we have multiple squads, go back to list. Else go home.
    final canGoBackToList =
        widget.teamId ==
        'lobby'; // If entered via /squads/lobby, assume browsing

    return Stack(
      children: [
        _buildBackground(),
        SafeArea(
          child: Column(
            children: [
              _buildHeader(
                context,
                title: team.name,
                showBack: true,
                onBackPressed: () {
                  if (_selectedSquad != null) {
                    setState(() {
                      _selectedSquad = null;
                    });
                  } else {
                    context.go('/');
                  }
                },
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Total Points Card
                      _buildTotalPointsCard(totalSquadPoints),
                      const SizedBox(height: 24),

                      // Captain Invite Code (Only if Captain)
                      if (isCaptain) ...[
                        _buildCaptainHero(context, team.code),
                        const SizedBox(height: 24),
                      ],

                      // Recruit Progress
                      _buildRecruitProgress(team),

                      const SizedBox(height: 32),

                      // Members Header
                      const Text(
                        "Leaderboard",
                        style: TextStyle(
                          color: AppTheme.textWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dynamic Members List sorted by Rank
                      if (sortedMembers.isNotEmpty) ...[
                        ...sortedMembers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final member = entry.value;
                          final isMe = member.userId == _currentUserId;
                          final isMemberCaptain = member.role == 'CAPTAIN';

                          return _buildMemberTile(
                            rank: index + 1,
                            name: isMe
                                ? 'You'
                                : (member.user?.displayName ?? 'Unknown'),
                            points: member.user?.totalPoints ?? 0,
                            isCaptain: isMemberCaptain,
                            isMe: isMe,
                            squadId: team.id,
                            memberId: member.id,
                            avatarPath: member.user?.photoUrl,
                            canRemove:
                                isCaptain &&
                                !isMe, // Captain can remove others, not self here
                          );
                        }),
                        // Fill remaining slots
                        ...List.generate(
                          5 - sortedMembers.length,
                          (index) => _buildEmptySlot(),
                        ),
                      ] else ...[
                        // Fallback (Should not happen if data is correct)
                        const Text(
                          "No members found.",
                          style: TextStyle(color: AppTheme.textLight),
                        ),
                      ],

                      const SizedBox(height: 32),

                      // Actions
                      ElevatedButton.icon(
                        onPressed: () => context.push('/chat/${team.id}'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.surfaceDark,
                          foregroundColor: AppTheme.textWhite,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: AppTheme.textWhite.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: const Text('SQUAD CHAT'),
                      ),
                      const SizedBox(height: 16),
                      if (!isCaptain)
                        TextButton.icon(
                          icon: const Icon(
                            Icons.exit_to_app,
                            color: AppTheme.error,
                          ),
                          label: const Text(
                            'Leave Squad',
                            style: TextStyle(color: AppTheme.error),
                          ),
                          onPressed: () => _confirmLeaveSquad(context, team.id),
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackground() {
    return Positioned(
      top: -100,
      right: -100,
      child: Opacity(
        opacity: 0.1,
        child: Container(
          width: 400,
          height: 400,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.primary,
            boxShadow: const [
              BoxShadow(blurRadius: 100, color: AppTheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required String title,
    required bool showBack,
    VoidCallback? onBackPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (showBack)
            IconButton(
              onPressed: onBackPressed ?? () => context.pop(),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppTheme.textWhite,
              ),
            )
          else
            const SizedBox(width: 48),

          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textWhite,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings, color: AppTheme.textWhite),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPointsCard(int totalPoints) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primary.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "TOTAL SQUAD POINTS",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            totalPoints.toString(),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 48,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecruitProgress(Squad team) {
    final memberCount = team.members?.length ?? 0;
    final progress = memberCount / 5;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MEMBERS',
                    style: TextStyle(
                      color: AppTheme.primary.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$memberCount/5 Joined',
                    style: const TextStyle(
                      color: AppTheme.textWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.black,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptainHero(BuildContext context, String code) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.textWhite.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  'UNLOCKED',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              Text(
                'Captain Controls',
                style: TextStyle(
                  color: AppTheme.textWhite.withValues(alpha: 0.4),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Squad Access Code',
            style: TextStyle(
              color: AppTheme.textWhite.withValues(alpha: 0.4),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                code,
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4.0,
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Copied!')));
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.copy,
                    color: AppTheme.textWhite,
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

  Widget _buildMemberTile({
    required int rank,
    required String name,
    required int points,
    required bool isCaptain,
    required bool isMe,
    required String squadId,
    required String memberId,
    String? avatarPath,
    bool canRemove = false,
  }) {
    ImageProvider? imageProvider;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      if (avatarPath.startsWith('http')) {
        imageProvider = CachedNetworkImageProvider(avatarPath);
      } else {
        imageProvider = AssetImage(avatarPath);
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMe
            ? AppTheme.primary.withValues(alpha: 0.1)
            : AppTheme.surfaceDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe
              ? AppTheme.primary.withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 30,
            child: Text(
              "#$rank",
              style: TextStyle(
                color: rank == 1 ? const Color(0xFFFFD700) : AppTheme.textLight,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[800],
              border: isCaptain
                  ? Border.all(color: AppTheme.primary, width: 2)
                  : null,
              image: imageProvider != null
                  ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
                  : null,
            ),
            child: imageProvider == null
                ? const Icon(Icons.person, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          decoration: isMe ? TextDecoration.underline : null,
                          decorationColor: AppTheme.primary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCaptain) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'CAPTAIN',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  "$points pts",
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          if (canRemove)
            IconButton(
              icon: const Icon(
                Icons.remove_circle_outline,
                color: Colors.redAccent,
              ),
              onPressed: () =>
                  _confirmRemoveMember(context, squadId, memberId, name),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptySlot() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          // Empty Rank Space
          const SizedBox(width: 30),

          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: Icon(
              Icons.person_add,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Empty Slot',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Waiting for member',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.2),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmLeaveSquad(BuildContext context, String squadId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: const Text(
          'Leave Squad?',
          style: TextStyle(color: AppTheme.textWhite),
        ),
        content: Text(
          'Are you sure you want to leave this squad? You will need an invite code to rejoin.',
          style: TextStyle(color: AppTheme.textWhite.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppTheme.textWhite),
            ),
          ),
          TextButton(
            onPressed: () {
              context.pop();
              context.read<SquadBloc>().add(LeaveSquad(squadId));
              // We let the BLoc listener logic handle navigation if needed,
              // but since we refresh the list, we can just clear selection and go to list.
              setState(() {
                _selectedSquad = null;
              });
            },
            child: const Text('LEAVE', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveMember(
    BuildContext context,
    String squadId,
    String memberId,
    String name,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        title: Text(
          'Remove $name?',
          style: const TextStyle(color: AppTheme.textWhite),
        ),
        content: Text(
          'Are you sure you want to remove this member?',
          style: TextStyle(color: AppTheme.textWhite.withValues(alpha: 0.7)),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppTheme.textWhite),
            ),
          ),
          TextButton(
            onPressed: () {
              context.pop();
              context.read<SquadBloc>().add(RemoveMember(squadId, memberId));
            },
            child: const Text(
              'REMOVE',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

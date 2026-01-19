import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/squad_bloc.dart';

class SquadLobbyScreen extends StatefulWidget {
  final String teamId;

  const SquadLobbyScreen({super.key, required this.teamId});

  @override
  State<SquadLobbyScreen> createState() => _SquadLobbyScreenState();
}

class _SquadLobbyScreenState extends State<SquadLobbyScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SquadBloc>().add(LoadMySquads());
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
            final team = state.squads.firstWhere(
              (t) => t.id == widget.teamId,
              orElse: () => state.squads.first,
            );

            // Determine if current user is captain (mock logic for now or derive from ID)
            // Ideally: final isCaptain = team.captainId == currentUserId;
            // For UI demo, we'll assume TRUE for now to show controls,
            // or we need auth state to get userId.
            // Let's get userId from AuthBloc
            final authState = context.read<AuthBloc>().state;
            String? currentUserId;
            if (authState is AuthAuthenticated) {
              currentUserId = authState.user.id;
            }

            final isCaptain =
                currentUserId != null && team.captainId == currentUserId;

            return Stack(
              children: [
                // Background Mesh/Glow
                Positioned(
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
                      ).withBlur(radius: 100),
                    ),
                  ),
                ),

                SafeArea(
                  child: Column(
                    children: [
                      // Nav Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => context.go('/'), // Home
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                color: AppTheme.textWhite,
                              ),
                            ),
                            Column(
                              children: [
                                const Text(
                                  'Squad Lobby',
                                  style: TextStyle(
                                    color: AppTheme.textWhite,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.success,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'ACTIVE TOURNAMENT',
                                      style: TextStyle(
                                        color: AppTheme.textWhite.withValues(
                                          alpha: 0.5,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            IconButton(
                              onPressed: () => context.push('/settings'),
                              icon: const Icon(
                                Icons.settings,
                                color: AppTheme.textWhite,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Captain / Member Status Card
                              if (isCaptain) ...[
                                _buildCaptainHero(context, team.code),
                              ] else ...[
                                _buildMemberStatus(context),
                              ],

                              const SizedBox(height: 32),

                              // Members Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textWhite,
                                      ),
                                      children: [
                                        const TextSpan(text: 'Squad Members '),
                                        TextSpan(
                                          text: '1/6',
                                          style: TextStyle(
                                            color: AppTheme.primary,
                                          ),
                                        ), // Mock count
                                      ],
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      'Waiting for 5 more',
                                      style: TextStyle(
                                        color: AppTheme.textWhite.withValues(
                                          alpha: 0.4,
                                        ),
                                        fontSize: 12,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Mock Members List
                              _buildMemberTile(
                                name: isCaptain ? 'You' : 'Captain',
                                isCaptain: true,
                                isOnline: true,
                                avatarPath: 'assets/images/avatars/captain.png',
                              ),
                              // We can assume user is alone for now if new team
                              _buildEmptySlot(),
                              _buildEmptySlot(),
                              _buildEmptySlot(),
                              _buildEmptySlot(),
                              _buildEmptySlot(),

                              const SizedBox(height: 32),

                              // Actions
                              if (isCaptain) ...[
                                // Captain Actions if any specifically
                              ],

                              ElevatedButton.icon(
                                onPressed: () =>
                                    context.push('/chat/${team.id}'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.surfaceDark,
                                  foregroundColor: AppTheme.textWhite,
                                  minimumSize: const Size(double.infinity, 56),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: AppTheme.textWhite.withValues(
                                        alpha: 0.1,
                                      ),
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
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: AppTheme.surfaceDark,
                                        title: const Text(
                                          'Leave Squad?',
                                          style: TextStyle(
                                            color: AppTheme.textWhite,
                                          ),
                                        ),
                                        content: Text(
                                          'Are you sure you want to leave this squad? You will need an invite code to rejoin.',
                                          style: TextStyle(
                                            color: AppTheme.textWhite
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () => context.pop(),
                                            child: const Text(
                                              'CANCEL',
                                              style: TextStyle(
                                                color: AppTheme.textWhite,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              context.pop();
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Left squad (Simulated)',
                                                  ),
                                                ),
                                              );
                                              context.go('/');
                                            },
                                            child: const Text(
                                              'LEAVE',
                                              style: TextStyle(
                                                color: AppTheme.error,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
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
          } else if (state is SquadError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                style: const TextStyle(color: AppTheme.textWhite),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.surfaceDark, const Color(0xFF151b1c)],
        ),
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
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: 'Join my squad on GamePrediction! Code: $code',
                ),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Squad Link Copied to Clipboard!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.backgroundDark,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.share),
            label: const Text(
              'Share Squad Link',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberStatus(BuildContext context) {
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECRUITMENT',
                      style: TextStyle(
                        color: AppTheme.primary.withValues(alpha: 0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '1 of 6 Members Joined',
                      style: TextStyle(
                        color: AppTheme.textWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Flexible(
                child: RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: '16',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: '%',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              value: 0.16,
              minHeight: 6,
              backgroundColor: Colors.black,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberTile({
    required String name,
    required bool isCaptain,
    required bool isOnline,
    String? avatarPath,
  }) {
    ImageProvider? imageProvider;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      if (avatarPath.startsWith('http')) {
        imageProvider = CachedNetworkImageProvider(avatarPath);
      } else if (avatarPath.startsWith('assets/')) {
        imageProvider = AssetImage(avatarPath);
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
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
                if (isOnline)
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0BDA54),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Online',
                        style: TextStyle(
                          color: Color(0xFF0BDA54),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Offline',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppTheme.surfaceDark,
                builder: (context) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person, color: Colors.white),
                        title: const Text(
                          'View Profile',
                          style: TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          context.pop();
                          context.push('/profile'); // Could pass userId
                        },
                      ),
                      if (isCaptain)
                        ListTile(
                          leading: const Icon(
                            Icons.remove_circle_outline,
                            color: Colors.redAccent,
                          ),
                          title: const Text(
                            'Remove from Team',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                          onTap: () {
                            context.pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Remove member functionality coming soon',
                                ),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.more_vert,
              color: Colors.white.withValues(alpha: 0.4),
            ),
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
}

extension BlurExtension on BoxDecoration {
  BoxDecoration blur({double radius = 0}) {
    return this; // Placeholder
  }
}

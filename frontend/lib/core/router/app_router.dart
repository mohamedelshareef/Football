import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/settings/presentation/screens/language_select_screen.dart';
import '../../features/onboarding/presentation/screens/permissions_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/settings/presentation/screens/terms_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/verification_screen.dart';
import '../../features/profile/presentation/screens/profile_setup_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/screens/biometric_login_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/tournaments/presentation/screens/tournament_select_screen.dart';
import '../../features/squads/presentation/screens/team_options_screen.dart';
import '../../features/squads/presentation/screens/create_squad_screen.dart';
import '../../features/squads/presentation/screens/join_squad_screen.dart';
import '../../features/squads/presentation/screens/squad_lobby_screen.dart';
import '../../features/matches/presentation/screens/match_list_screen.dart';
import '../../features/matches/presentation/screens/predict_match_screen.dart';
import '../../features/leaderboard/presentation/screens/global_leaderboard_screen.dart';
import '../../features/chat/presentation/screens/team_chat_screen.dart'; // Is chat still in chat folder? Yes.
import '../../features/squads/presentation/screens/team_details_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/rules_screen.dart';
import '../../features/admin/presentation/screens/admin_login_screen.dart';
import '../../features/admin/presentation/widgets/admin_layout.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_tournament_list_screen.dart';
import '../../features/admin/presentation/screens/admin_tournament_wizard_screen.dart';
import '../../features/tournaments/data/models/tournament.dart';
import '../../features/matches/data/models/match.dart' show TournamentMatch;
// Using show to be explicit? Or assuming file exports TournamentMatch.
// File contains TournamentMatch class now.
import '../../features/admin/presentation/screens/admin_match_list_screen.dart';
import '../../features/admin/presentation/screens/admin_match_wizard_screen.dart';
import '../../features/admin/presentation/screens/admin_user_list_screen.dart';
import '../../features/admin/presentation/screens/admin_analytics_screen.dart';
import '../../features/admin/presentation/screens/admin_system_config_screen.dart'; // Fixed import path - Wait. It was features/admin...
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/social/presentation/screens/prizes_screen.dart';
import '../../features/matches/presentation/screens/match_result_screen.dart';

// Check JoinSquadScreen import - FIXED
import '../../features/squads/presentation/screens/public_leagues_screen.dart';
import '../../features/support/presentation/screens/support_screen.dart';
import '../../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../../features/admin/presentation/screens/admin_payouts_screen.dart';
import '../../features/admin/presentation/screens/admin_support_list_screen.dart';
import '../../features/admin/presentation/screens/moderation_queue_screen.dart';
import '../../features/admin/presentation/screens/prize_manager_screen.dart';
import '../../features/admin/presentation/screens/cms_banners_screen.dart';
import '../../features/admin/presentation/screens/broadcast_screen.dart';
import '../../features/admin/presentation/screens/audit_logs_screen.dart';
import '../../features/wallet/presentation/screens/wallet_screen.dart';
import '../../features/wallet/presentation/screens/transactions_screen.dart';

import '../../features/predictions/presentation/screens/prediction_history_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    // ... existing routes
    GoRoute(
      path: '/predictions/history',
      builder: (context, state) => const PredictionHistoryScreen(),
    ),
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(
      path: '/language',
      builder: (context, state) => const LanguageSelectScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => OnboardingScreen(),
    ),
    GoRoute(
      path: '/permissions',
      builder: (context, state) => const PermissionsScreen(),
    ),
    GoRoute(path: '/terms', builder: (context, state) => const TermsScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/verify',
      builder: (context, state) {
        final phone = state.extra as String;
        return VerificationScreen(phone: phone);
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/profile/setup',
      builder: (context, state) => const ProfileSetupScreen(),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/biometric-login',
      builder: (context, state) => const BiometricLoginScreen(),
    ),
    GoRoute(path: '/wallet', builder: (context, state) => const WalletScreen()),
    GoRoute(
      path: '/wallet/transactions',
      builder: (context, state) => const TransactionsScreen(),
    ),
    GoRoute(
      path: '/tournaments',
      builder: (context, state) => const TournamentSelectScreen(),
    ),
    GoRoute(
      path: '/squad/options',
      builder: (context, state) {
        final tournamentId = state.extra as String;
        return TeamOptionsScreen(tournamentId: tournamentId);
      },
    ),
    GoRoute(
      path: '/squad/create',
      builder: (context, state) {
        final tournamentId = state.extra as String;
        return CreateSquadScreen(tournamentId: tournamentId);
      },
    ),

    GoRoute(
      path: '/squad/join',
      builder: (context, state) {
        final code = state.uri.queryParameters['code'];
        return JoinSquadScreen(initialCode: code);
      },
    ),
    GoRoute(
      path: '/squad/lobby/:squadId',
      builder: (context, state) {
        final squadId = state.pathParameters['squadId']!;
        return SquadLobbyScreen(
          teamId: squadId,
        ); // Will rename TeamLobby to SquadLobby
      },
    ),
    GoRoute(
      path: '/squad/:squadId/details',
      builder: (context, state) {
        final squadId = state.pathParameters['squadId']!;
        return TeamDetailsScreen(teamId: squadId);
      },
    ),
    GoRoute(
      path: '/matches/predict',
      builder: (context, state) {
        final match = state.extra as TournamentMatch;
        return PredictMatchScreen(match: match);
      },
    ),
    GoRoute(
      path: '/matches/result',
      builder: (context, state) {
        final match = state.extra as TournamentMatch?;
        return MatchResultScreen(match: match);
      },
    ),
    GoRoute(
      path: '/matches/:tournamentId',
      builder: (context, state) {
        final tournamentId = state.pathParameters['tournamentId']!;
        return MatchListScreen(tournamentId: tournamentId);
      },
    ),
    GoRoute(
      path: '/leaderboard',
      builder: (context, state) => const GlobalLeaderboardScreen(),
    ),
    GoRoute(
      path: '/chat/:teamId',
      builder: (context, state) {
        final teamId = state.pathParameters['teamId']!;
        return TeamChatScreen(teamId: teamId);
      },
    ),
    GoRoute(
      path: '/settings/rules',
      builder: (context, state) => const RulesScreen(),
    ),
    GoRoute(
      path: '/settings/privacy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/support',
      builder: (context, state) => const SupportScreen(),
    ),
    GoRoute(
      path: '/admin/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return AdminLayout(child: child);
      },
      routes: [
        GoRoute(
          path: '/admin/dashboard',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
        GoRoute(
          path: '/admin/analytics',
          builder: (context, state) => const AdminAnalyticsScreen(),
        ),
        GoRoute(
          path: '/admin/settings',
          builder: (context, state) => const AdminSystemConfigScreen(),
        ),
        GoRoute(
          path: '/admin/tournaments',
          builder: (context, state) => const AdminTournamentListScreen(),
        ),
        GoRoute(
          path: '/admin/tournaments/new',
          builder: (context, state) => const AdminTournamentWizardScreen(),
        ),
        GoRoute(
          path: '/admin/tournaments/:tournamentId/edit',
          builder: (context, state) {
            final tournament = state.extra as Tournament?;
            return AdminTournamentWizardScreen(tournament: tournament);
          },
        ),
        GoRoute(
          path: '/admin/matches',
          builder: (context, state) => const AdminMatchListScreen(),
        ),
        GoRoute(
          path: '/admin/matches/new',
          builder: (context, state) => const AdminMatchWizardScreen(),
        ),
        GoRoute(
          path: '/admin/matches/:matchId/edit',
          builder: (context, state) {
            final match = state.extra as TournamentMatch?;
            return AdminMatchWizardScreen(match: match);
          },
        ),
        GoRoute(
          path: '/admin/users',
          builder: (context, state) => const AdminUserListScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/prizes',
          builder: (context, state) => const PrizesScreen(),
        ),
        GoRoute(
          path: '/admin/payouts',
          builder: (context, state) => const AdminPayoutsScreen(),
        ),
        GoRoute(
          path: '/admin/support',
          builder: (context, state) => const AdminSupportListScreen(),
        ),
        GoRoute(
          path: '/admin/moderation',
          builder: (context, state) => const ModerationQueueScreen(),
        ),
        GoRoute(
          path: '/admin/prize_mgr',
          builder: (context, state) => const PrizeManagerScreen(),
        ),
        GoRoute(
          path: '/admin/cms',
          builder: (context, state) => const CMSBannersScreen(),
        ),
        GoRoute(
          path: '/admin/broadcasts',
          builder: (context, state) => const BroadcastScreen(),
        ),
        GoRoute(
          path: '/admin/audit',
          builder: (context, state) => const AuditLogsScreen(),
        ),
      ],
    ),
  ],
);

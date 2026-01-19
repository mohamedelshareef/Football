import 'package:flutter/material.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/tournaments/data/repositories/tournaments_repository.dart';
import 'features/tournaments/presentation/bloc/tournament_bloc.dart';
import 'features/squads/data/repositories/squads_repository.dart';
import 'features/squads/presentation/bloc/squad_bloc.dart';
import 'features/matches/data/repositories/matches_repository.dart';
import 'features/matches/presentation/bloc/match_bloc.dart';
import 'features/admin/presentation/bloc/admin_users_bloc.dart';
import 'features/admin/data/repositories/admin_users_repository.dart';
import 'features/leaderboard/data/repositories/leaderboard_repository.dart';
import 'features/chat/data/repositories/chat_repository.dart';
import 'features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'core/services/biometric_service.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/support/data/repositories/support_repository.dart';
import 'features/support/presentation/bloc/support_bloc.dart';
import 'features/home/data/repositories/home_repository.dart';
import 'features/home/presentation/bloc/home_bloc.dart';

void main() {
  runApp(const GamePredictionApp());
}

class GamePredictionApp extends StatelessWidget {
  const GamePredictionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => ApiClient()), // Added ApiClient
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => TournamentsRepository()),
        RepositoryProvider(create: (context) => SquadsRepository()),
        RepositoryProvider(
          create: (context) =>
              MatchesRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider(
          create: (context) =>
              AdminUsersRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider(
          create: (context) => ChatRepository(context.read<ApiClient>()),
        ),
        RepositoryProvider(
          create: (context) =>
              LeaderboardRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider(
          create: (context) =>
              SupportRepository(apiClient: context.read<ApiClient>()),
        ),
        RepositoryProvider(create: (context) => HomeRepository()),
        RepositoryProvider(create: (context) => BiometricService()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                AuthBloc(authRepository: context.read<AuthRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                SettingsBloc(context.read<BiometricService>())
                  ..add(LoadSettings()),
          ),
          BlocProvider(
            create: (context) => TournamentBloc(
              repository: context.read<TournamentsRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                SquadBloc(repository: context.read<SquadsRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                MatchBloc(repository: context.read<MatchesRepository>()),
          ),
          BlocProvider(
            create: (context) => AdminUsersBloc(
              repository: context.read<AdminUsersRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                LeaderboardBloc(context.read<LeaderboardRepository>())
                  ..add(LoadLeaderboard()),
          ),
          BlocProvider(
            create: (context) =>
                SupportBloc(repository: context.read<SupportRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                HomeBloc(context.read<HomeRepository>())..add(LoadHomeData()),
          ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            return MaterialApp.router(
              title: 'Game Prediction',
              theme: AppTheme.darkTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.dark,
              routerConfig: appRouter,
              locale: state.locale, // Dynamic Locale
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
  }
}

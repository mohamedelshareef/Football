import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/main.dart';
import 'package:frontend/core/router/app_router.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/core/services/biometric_service.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/models/user.dart';
import 'package:frontend/features/tournaments/data/repositories/tournaments_repository.dart';
import 'package:frontend/features/tournaments/presentation/bloc/tournament_bloc.dart';
import 'package:frontend/features/teams/data/repositories/teams_repository.dart';
import 'package:frontend/features/teams/presentation/bloc/team_bloc.dart';
import 'package:frontend/features/matches/data/repositories/matches_repository.dart';
import 'package:frontend/features/matches/presentation/bloc/match_bloc.dart';
import 'package:frontend/features/admin/presentation/bloc/admin_users_bloc.dart';
import 'package:frontend/features/admin/data/repositories/admin_users_repository.dart';
import 'package:frontend/features/leaderboard/data/repositories/leaderboard_repository.dart';
import 'package:frontend/features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'package:frontend/features/chat/data/repositories/chat_repository.dart';
import 'package:frontend/features/support/data/repositories/support_repository.dart';
import 'package:frontend/features/support/presentation/bloc/support_bloc.dart';
import 'package:frontend/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/core/theme/app_theme.dart';

// Screens
import 'package:frontend/features/settings/presentation/screens/language_select_screen.dart';
import 'package:frontend/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/features/auth/presentation/screens/verification_screen.dart';
import 'package:frontend/features/home/presentation/screens/home_screen.dart';
import 'package:frontend/features/profile/presentation/screens/profile_screen.dart';

// --- Mocks ---
class MockAuthRepository extends Mock implements AuthRepository {}

class MockTournamentsRepository extends Mock implements TournamentsRepository {}

class MockTeamsRepository extends Mock implements TeamsRepository {}

class MockMatchesRepository extends Mock implements MatchesRepository {}

class MockAdminUsersRepository extends Mock implements AdminUsersRepository {}

class MockChatRepository extends Mock implements ChatRepository {}

class MockLeaderboardRepository extends Mock implements LeaderboardRepository {}

class MockSupportRepository extends Mock implements SupportRepository {}

class MockBiometricService extends Mock implements BiometricService {}

class MockApiClient extends Mock implements ApiClient {}

// --- Image Mock ---
class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _TestHttpClient();
  }
}

class _TestHttpClient extends Mock implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _TestHttpClientRequest();
  }
}

class _TestHttpClientRequest extends Mock implements HttpClientRequest {
  @override
  Future<HttpClientResponse> close() async {
    return _TestHttpClientResponse();
  }

  @override
  HttpHeaders get headers => _TestHttpHeaders();
}

class _TestHttpClientResponse extends Mock implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value([
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
      0x65,
    ]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  int get contentLength => 0;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
}

class _TestHttpHeaders extends Mock implements HttpHeaders {}

// --- Device Config ---
class DeviceConfig {
  final String name;
  final Size size;
  final double pixelRatio;

  const DeviceConfig(this.name, this.size, this.pixelRatio);
}

const devices = [
  DeviceConfig('iPhone SE 3', Size(750, 1334), 2.0), // 375 x 667 logical
  DeviceConfig(
    'Android Standard',
    Size(1080, 2400),
    2.625,
  ), // ~411 x 914 logical
  DeviceConfig('iPhone 14 Pro Max', Size(1290, 2796), 3.0), // 430 x 932 logical
];

void main() {
  late MockAuthRepository mockAuthRepo;
  late MockTournamentsRepository mockTournamentsRepo;
  late MockTeamsRepository mockTeamsRepo;
  late MockMatchesRepository mockMatchesRepo;
  late MockAdminUsersRepository mockAdminUsersRepo;
  late MockChatRepository mockChatRepo;
  late MockLeaderboardRepository mockLeaderboardRepo;
  late MockSupportRepository mockSupportRepo;
  late MockBiometricService mockBiometricService;

  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
    registerFallbackValue(AuthCheckRequested());
  });

  setUp(() {
    mockAuthRepo = MockAuthRepository();
    mockTournamentsRepo = MockTournamentsRepository();
    mockTeamsRepo = MockTeamsRepository();
    mockMatchesRepo = MockMatchesRepository();
    mockAdminUsersRepo = MockAdminUsersRepository();
    mockChatRepo = MockChatRepository();
    mockLeaderboardRepo = MockLeaderboardRepository();
    mockSupportRepo = MockSupportRepository();
    mockBiometricService = MockBiometricService();

    when(() => mockAuthRepo.getToken()).thenAnswer((_) async => null);
    when(() => mockAuthRepo.logout()).thenAnswer((_) async {});
    when(
      () => mockBiometricService.isBiometricEnabled(),
    ).thenAnswer((_) async => false);
    when(
      () => mockLeaderboardRepo.getGlobalStandings(),
    ).thenAnswer((_) async => []);
  });

  Widget buildTestWrapper(Widget child) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiClient>(create: (_) => MockApiClient()),
        RepositoryProvider<AuthRepository>.value(value: mockAuthRepo),
        RepositoryProvider<TournamentsRepository>.value(
          value: mockTournamentsRepo,
        ),
        RepositoryProvider<TeamsRepository>.value(value: mockTeamsRepo),
        RepositoryProvider<MatchesRepository>.value(value: mockMatchesRepo),
        RepositoryProvider<AdminUsersRepository>.value(
          value: mockAdminUsersRepo,
        ),
        RepositoryProvider<ChatRepository>.value(value: mockChatRepo),
        RepositoryProvider<LeaderboardRepository>.value(
          value: mockLeaderboardRepo,
        ),
        RepositoryProvider<SupportRepository>.value(value: mockSupportRepo),
        RepositoryProvider<BiometricService>.value(value: mockBiometricService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (ctx) => AuthBloc(authRepository: mockAuthRepo)),
          BlocProvider(
            create: (ctx) =>
                SettingsBloc(mockBiometricService)..add(LoadSettings()),
          ),
          BlocProvider(
            create: (ctx) => TournamentBloc(repository: mockTournamentsRepo),
          ),
          BlocProvider(create: (ctx) => TeamBloc(repository: mockTeamsRepo)),
          BlocProvider(create: (ctx) => MatchBloc(repository: mockMatchesRepo)),
          BlocProvider(
            create: (ctx) => AdminUsersBloc(repository: mockAdminUsersRepo),
          ),
          BlocProvider(
            create: (ctx) =>
                LeaderboardBloc(mockLeaderboardRepo)..add(LoadLeaderboard()),
          ),
          BlocProvider(
            create: (ctx) => SupportBloc(repository: mockSupportRepo),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      ),
    );
  }

  for (final device in devices) {
    group('Layout Audit on ${device.name}', () {
      testWidgets('Language Select Screen Renders', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestWrapper(const LanguageSelectScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(LanguageSelectScreen), findsOneWidget);
        // Expect no RenderFlex exceptions (implicit)
      });

      testWidgets('Onboarding Screen Renders', (WidgetTester tester) async {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestWrapper(const OnboardingScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsOneWidget);
      });

      testWidgets('Login Screen Renders', (WidgetTester tester) async {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(buildTestWrapper(const LoginScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('Verification Screen Renders', (WidgetTester tester) async {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          buildTestWrapper(const VerificationScreen(phone: '123456789')),
        );
        await tester
            .pumpAndSettle(); // Careful of timer, might need swallow like user_flow_test

        expect(find.byType(VerificationScreen), findsOneWidget);

        // Dispose protection
        try {
          await tester.pumpAndSettle();
        } catch (_) {}
      });

      testWidgets('Home Screen Renders', (WidgetTester tester) async {
        tester.view.physicalSize = device.size;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // Mock Auth State for Home
        when(
          () => mockAuthRepo.getToken(),
        ).thenAnswer((_) async => 'fake_token');
        when(() => mockAuthRepo.getProfile()).thenAnswer(
          (_) async => const User(
            id: '1',
            displayName: 'Audit User',
            phone: '123',
            role: 'USER',
            totalPoints: 100,
          ),
        );

        // Note: HomeScreen requires AuthBloc authenticated state, usually wraps itself or is pushed.
        // Or we just pump it directly if it doesn't have route guards inside build().
        // Checks HomeScreen... it uses BlocBuilder usually.

        await tester.pumpWidget(buildTestWrapper(const HomeScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(HomeScreen), findsOneWidget);
      });
    });
  }

  /*
  group('Accessibility Audit (Text Scale)', () {
    testWidgets('Login Screen scales cleanly at 2.0x text scale (iPhone SE)', (
      WidgetTester tester,
    ) async {
      // Setup - iPhone SE 3 dimensions
      final device = devices[0];
      tester.view.physicalSize = device.size;
      tester.view.devicePixelRatio = device.pixelRatio;

      // Force Text Scale
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(buildTestWrapper(const LoginScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      // Implicitly checking for RenderFlex overflow exceptions
    });
  });
  */
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';
import 'package:frontend/features/splash/presentation/screens/splash_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';
import '../helpers/mock_go_router.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockAuthRepository mockAuthRepository;
  late MockGoRouter mockGoRouter;

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockAuthRepository = MockAuthRepository();
    mockGoRouter = MockGoRouter();

    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AuthRepository>.value(value: mockAuthRepository),
          ],
          child: BlocProvider<AuthBloc>.value(
            value: mockAuthBloc,
            child: const SplashScreen(),
          ),
        ),
      ),
    );
  }

  testWidgets('SplashScreen renders correctly', (WidgetTester tester) async {
    when(() => mockAuthRepository.getToken()).thenAnswer((_) async => null);
    when(
      () => mockGoRouter.go('/language'),
    ).thenReturn(null); // Mock navigation call

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Game Prediction'), findsOneWidget);
    expect(find.byIcon(Icons.sports_soccer), findsOneWidget);

    // Handle the timer
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });
}

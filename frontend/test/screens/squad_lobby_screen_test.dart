import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/squads/presentation/screens/squad_lobby_screen.dart';
import 'package:frontend/features/squads/presentation/bloc/squad_bloc.dart';
import 'package:frontend/features/squads/data/repositories/squads_repository.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/models/user.dart';
import '../helpers/mock_go_router.dart';

class MockSquadBloc extends Mock implements SquadBloc {}

class MockAuthBloc extends Mock implements AuthBloc {}

class FakeSquadEvent extends Fake implements SquadEvent {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockSquadBloc mockSquadBloc;
  late MockAuthBloc mockAuthBloc;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeSquadEvent());
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockSquadBloc = MockSquadBloc();
    mockAuthBloc = MockAuthBloc();
    mockGoRouter = MockGoRouter();

    when(
      () => mockSquadBloc.stream,
    ).thenAnswer((_) => Stream.value(SquadLoading()));
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.value(AuthInitial()));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<SquadBloc>.value(value: mockSquadBloc),
            BlocProvider<AuthBloc>.value(value: mockAuthBloc),
          ],
          child: const SquadLobbyScreen(teamId: '123'),
        ),
      ),
    );
  }

  testWidgets('SquadLobbyScreen renders squad info', (
    WidgetTester tester,
  ) async {
    final squad = Squad(
      id: '123',
      name: 'Best Squad',
      code: 'ABCD',
      captainId: '1',
      tournamentId: 't1',
    );
    final user = User(
      id: '1',
      displayName: 'Captain',
      role: 'user',
      phone: '123',
    );

    when(() => mockSquadBloc.state).thenReturn(SquadLoaded([squad]));
    when(
      () => mockSquadBloc.stream,
    ).thenAnswer((_) => Stream.value(SquadLoaded([squad])));
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('Squad Lobby'), findsOneWidget);
    expect(find.text('ABCD'), findsOneWidget); // Access Code
    expect(
      find.text('Captain Controls'),
      findsOneWidget,
    ); // Since user is captain
    expect(find.text('SQUAD CHAT'), findsOneWidget);
  });
}

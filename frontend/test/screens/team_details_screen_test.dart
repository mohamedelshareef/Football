import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/squads/presentation/screens/team_details_screen.dart';
import '../helpers/mock_go_router.dart';

void main() {
  late MockGoRouter mockGoRouter;

  setUp(() {
    mockGoRouter = MockGoRouter();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: const TeamDetailsScreen(teamId: '123'),
      ),
    );
  }

  testWidgets('TeamDetailsScreen renders details', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('TEAM DETAILS'), findsOneWidget);
    expect(find.text('Golden Strikers'), findsOneWidget); // Static mock data
    expect(find.text('FOLLOW TEAM'), findsOneWidget);
  });

  testWidgets('TeamDetailsScreen toggles follow', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    await tester.tap(find.text('FOLLOW TEAM'));
    await tester.pump();

    expect(find.text('FOLLOWING'), findsOneWidget);
  });
}

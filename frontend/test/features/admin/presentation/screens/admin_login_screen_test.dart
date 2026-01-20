import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/admin/presentation/screens/admin_login_screen.dart';
import '../../../../helpers/mock_go_router.dart';

void main() {
  late MockGoRouter mockGoRouter;

  setUp(() {
    mockGoRouter = MockGoRouter();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: const Scaffold(
          body: AdminLoginScreen(),
        ), // Wrap in scaffold helper
      ),
    );
  }

  testWidgets('AdminLoginScreen renders login form', (
    WidgetTester tester,
  ) async {
    // Set a large surface size to prevent overflow
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('ADMIN ACCESS'), findsOneWidget);
    expect(find.text('Secure Login'), findsOneWidget);
    expect(find.text('ADMIN IDENTIFIER'), findsOneWidget);
    expect(find.text('SECURITY KEY'), findsOneWidget);
    expect(find.text('AUTHENTICATE'), findsOneWidget);

    // Reset size
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('AdminLoginScreen navigates to dashboard on authenticate', (
    WidgetTester tester,
  ) async {
    // Set a large surface size to prevent overflow
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    // Use specific indices or better finders
    final textFields = find.byType(TextFormField);
    expect(textFields, findsNWidgets(2));

    // First field is Identifier
    await tester.enterText(textFields.at(0), 'admin');
    // Second field is Password
    await tester.enterText(textFields.at(1), 'password');

    await tester.tap(find.text('AUTHENTICATE'));
    await tester.pump();

    verify(() => mockGoRouter.go('/admin/dashboard')).called(1);

    // Reset size
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}

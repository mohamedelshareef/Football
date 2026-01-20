import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:frontend/core/network/api_client.dart';
import '../helpers/mock_go_router.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient mockApiClient;
  late MockGoRouter mockGoRouter;

  setUp(() {
    mockApiClient = MockApiClient();
    mockGoRouter = MockGoRouter();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: RepositoryProvider<ApiClient>.value(
          value: mockApiClient,
          child: const NotificationsScreen(),
        ),
      ),
    );
  }

  testWidgets('NotificationsScreen renders list', (WidgetTester tester) async {
    final notifications = [
      {
        'id': '1',
        'title': 'Welcome',
        'body': 'Welcome to the app!',
        'type': 'ALERT',
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      },
    ];

    when(
      () => mockApiClient.get('/notifications'),
    ).thenAnswer((_) async => notifications);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(); // Start InitState
    await tester.pump(); // Future completes

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Welcome to the app!'), findsOneWidget);
  });

  testWidgets('NotificationsScreen handles empty state', (
    WidgetTester tester,
  ) async {
    when(() => mockApiClient.get('/notifications')).thenAnswer((_) async => []);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();
    await tester.pump();

    expect(find.text('No notifications yet'), findsOneWidget);
  });
}

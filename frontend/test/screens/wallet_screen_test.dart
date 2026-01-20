import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/wallet/presentation/screens/wallet_screen.dart';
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
        child: const WalletScreen(),
      ),
    );
  }

  testWidgets('WalletScreen renders static content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('My Wallet'), findsOneWidget);
    expect(find.text('TOTAL BALANCE'), findsOneWidget);
    expect(find.text('Deposit'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);
  });
}

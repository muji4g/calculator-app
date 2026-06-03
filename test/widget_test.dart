import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:test_app_1_for_dev_ops/main.dart';

void main() {
  testWidgets('Calculator adds numbers', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CalculatorProvider(),
        child: const CalculatorApp(),
      ),
    );

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('8'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(find.text('15'), findsOneWidget);
  });
}

import 'package:arthai/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ArthAIApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ArthAIApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(ArthAIApp), findsOneWidget);
  });
}

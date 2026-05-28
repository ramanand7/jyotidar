import 'package:flutter_test/flutter_test.dart';
import 'package:jyotish_darshan/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RashifalApp());
    expect(find.byType(RashifalApp), findsOneWidget);
  });
}

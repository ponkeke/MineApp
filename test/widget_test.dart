import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('App launches with splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MineSafetyApp());
    expect(find.text('MineSafety'), findsOneWidget);
  });
}

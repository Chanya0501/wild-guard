// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:wild_guard/main.dart';

void main() {
  testWidgets('Wild Guard app class exists and can be instantiated', (WidgetTester tester) async {
    // Verify that WildGuardApp can be instantiated
    const app = WildGuardApp();
    expect(app, isNotNull);
    expect(app, isA<WildGuardApp>());
  });
}

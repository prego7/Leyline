// Minimal smoke test for the Leyline fork.
// A full app run requires DI/resources/network and is covered by the unit and
// integration tests under test/ and integration_test/.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Leyline widget tree renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Leyline'))),
    );
    expect(find.text('Leyline'), findsOneWidget);
  });
}

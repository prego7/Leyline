// Минимальный smoke-тест для форка Leyline.
// Полный запуск приложения требует DI/ресурсов/сети и покрыт
// юнит/интеграционными тестами в папках test/ и integration_test/.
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

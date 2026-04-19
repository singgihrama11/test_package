import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singgih_counter_widget_xyz/singgih_counter_widget_xyz.dart';

void main() {
  testWidgets('Counter starts at zero', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CounterPage(title: 'Test')),
    );

    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('Counter increments when button is tapped',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: CounterPage(title: 'Test')),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}

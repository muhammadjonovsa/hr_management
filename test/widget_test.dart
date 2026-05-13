// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hr_management/main.dart';

void main() {
  testWidgets('App boots and shows shell', (WidgetTester tester) async {
    await tester.pumpWidget(const HrManagementApp());
    await tester.pumpAndSettle();

    expect(find.text('HR Management'), findsOneWidget);
    expect(find.byIcon(Icons.dashboard_outlined), findsOneWidget);
  });
}

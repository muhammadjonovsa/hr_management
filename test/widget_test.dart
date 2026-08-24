import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/ui/screens/login_screen.dart';

void main() {
  testWidgets('Login screen shows form fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onLoginSuccess: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('HR Management System'), findsOneWidget);
    expect(find.text('Кириш'), findsWidgets);
  });
}

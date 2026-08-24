import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/core/app_config.dart';
import 'package:hr_management/ui/screens/login_screen.dart';

void main() {
  group('AppConfig.ensureScheme', () {
    test('adds https:// when the scheme is missing', () {
      expect(AppConfig.ensureScheme('10.64.110.57:8081'),
          'https://10.64.110.57:8081');
    });

    test('keeps an existing scheme and strips trailing slash', () {
      expect(AppConfig.ensureScheme('https://10.64.110.57/'),
          'https://10.64.110.57');
      expect(AppConfig.ensureScheme('http://10.64.110.57:8081/'),
          'http://10.64.110.57:8081');
      expect(AppConfig.ensureScheme('http://10.64.110.57:8081'),
          'http://10.64.110.57:8081');
    });

    test('trims surrounding whitespace', () {
      expect(AppConfig.ensureScheme('  10.64.110.57:8081  '),
          'https://10.64.110.57:8081');
    });
  });

  group('AppConfig.findReachableBaseUrl', () {
    testWidgets('tries https first for scheme-less input',
        (WidgetTester tester) async {
      // flutter_test's fake HttpClient answers every request with HTTP 400,
      // so the first candidate always "works" -> proves https is tried first.
      final result = await AppConfig.findReachableBaseUrl('10.64.110.57:8081');
      expect(result, 'https://10.64.110.57:8081');
    });

    testWidgets('keeps an explicit http:// scheme',
        (WidgetTester tester) async {
      final result =
          await AppConfig.findReachableBaseUrl('http://localhost:8081');
      expect(result, 'http://localhost:8081');
    });
  });

  Future<void> openSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onLoginSuccess: () {})),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Server sozlamalari'));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings icon opens the server settings dialog',
      (WidgetTester tester) async {
    await openSettings(tester);

    expect(find.text('Server sozlamalari'), findsOneWidget);
    expect(find.text('Test ulanish'), findsOneWidget);
    expect(find.text('Saqlash'), findsOneWidget);
    expect(find.text('Bekor qilish'), findsOneWidget);
  });

  testWidgets('Empty API URL shows "Manzil kiritilmagan"',
      (WidgetTester tester) async {
    await openSettings(tester);

    await tester.enterText(find.byType(TextField).last, '');
    await tester.tap(find.text('Test ulanish'));
    await tester.pump();

    expect(find.text('Manzil kiritilmagan'), findsOneWidget);
  });

  testWidgets('Malformed API URL (no host) shows a validation error',
      (WidgetTester tester) async {
    await openSettings(tester);

    await tester.enterText(find.byType(TextField).last, 'http://');
    await tester.tap(find.text('Saqlash'));
    await tester.pump();

    expect(
      find.text('Manzil noto\'g\'ri — misol: https://10.64.110.57:8081'),
      findsOneWidget,
    );
  });

  testWidgets('Cancel closes the dialog without saving',
      (WidgetTester tester) async {
    await openSettings(tester);

    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();

    expect(find.text('Server sozlamalari'), findsNothing);
  });
}

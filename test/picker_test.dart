import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/ui/widgets/desktop_picker_field.dart';

void main() {
  testWidgets('picker overlay opens and shows items when tapped',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ctl = TextEditingController();
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DesktopPickerField<String>(
              hint: 'hint',
              label: 'label',
              controller: ctl,
              items: const [
                DesktopPickerItem(label: 'Alpha', value: 'alpha'),
                DesktopPickerItem(label: 'Beta', value: 'beta'),
                DesktopPickerItem(label: 'Gamma', value: 'gamma'),
              ],
              onSelected: (v) => selected = v,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Alpha'), findsNothing);

    await tester.tap(find.text('label'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);

    await tester.tap(find.text('Beta'));
    await tester.pumpAndSettle();
    expect(selected, 'beta');
    expect(ctl.text, 'Beta');
  });
}

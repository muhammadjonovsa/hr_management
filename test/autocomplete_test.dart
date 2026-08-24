import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/ui/widgets/desktop_autocomplete_field.dart';

void main() {
  testWidgets('autocomplete filters while typing and shows all on arrow',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ctl = TextEditingController();
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: DesktopAutocompleteField<String>(
                hint: 'hint',
                label: 'label',
                controller: ctl,
                items: const [
                  DesktopAutocompleteItem(label: 'Бош менежер', value: 'Бош менежер'),
                  DesktopAutocompleteItem(label: 'Кадрлар мутахассиси', value: 'Кадрлар мутахассиси'),
                  DesktopAutocompleteItem(label: 'Ҳисобчи', value: 'Ҳисобчи'),
                ],
                onSelected: (v) => selected = v,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Бош менежер'), findsNothing);

    // Type to filter
    await tester.enterText(find.byType(TextField), 'кадр');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Кадрлар мутахассиси'), findsOneWidget);
    expect(find.text('Ҳисобчи'), findsNothing);

    // Select filtered item
    await tester.tap(find.text('Кадрлар мутахассиси'));
    await tester.pumpAndSettle();
    expect(selected, 'Кадрлар мутахассиси');
    expect(ctl.text, 'Кадрлар мутахассиси');

    // Overlay should be closed after selection
    expect(find.text('Ҳисобчи'), findsNothing);

    // Arrow shows all items
    await tester.tap(find.byIcon(Icons.arrow_drop_down));
    await tester.pumpAndSettle();
    expect(find.text('Бош менежер'), findsOneWidget);
    expect(find.text('Ҳисобчи'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/ui/widgets/desktop_table.dart';

void main() {
  testWidgets('awards action menu does not overflow at minimum width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DesktopTable(
              columnWidths: const {
                0: FlexColumnWidth(0.5),
                1: FlexColumnWidth(2.5),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
                4: FlexColumnWidth(1),
              },
              headers: const ['Т/П', 'ФИО', 'Мукофот тури', 'Санаси', ''],
              rows: [
                [
                  const DesktopTableCellText('1'),
                  const DesktopTableCellText("Aliyev Alisher Baxtiyor o'g'li"),
                  const DesktopTableCellText('Фахрий ёрлиқ'),
                  const DesktopTableCellText('05.08.2026'),
                  _actionMenu(),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('disciplinary action menu does not overflow at minimum width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DesktopTable(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(0.7),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
                4: FlexColumnWidth(0.8),
              },
              headers: const ['ФИО', 'Жазо сони', 'Жазо тури', 'Жазо қўланилган санаси', ''],
              rows: [
                [
                  const DesktopTableCellText("Aliyev Alisher Baxtiyor o'g'li"),
                  const DesktopTableCellText('1'),
                  const DesktopTableCellText('Қаттиқ танбеҳ'),
                  const DesktopTableCellText('05.08.2026'),
                  _actionMenu(),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('employees action menu does not overflow at minimum width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DesktopTable(
              columnWidths: const {
                0: FlexColumnWidth(0.5),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(1.2),
                3: FlexColumnWidth(1.2),
                4: FlexColumnWidth(1.2),
                5: FlexColumnWidth(1.2),
                6: FlexColumnWidth(0.7),
                7: FlexColumnWidth(1.2),
              },
              headers: const ['Т/Р', 'ФИО', 'Унвон', 'Бўлим', 'Лавозим', 'Туғилган кун', 'Стаж', ''],
              rows: [
                [
                  const DesktopTableCellText('1'),
                  const DesktopTableCellText("Aliyev Alisher Baxtiyor o'g'li"),
                  const DesktopTableCellText('Унвон'),
                  const DesktopTableCellText('Бўлим'),
                  const DesktopTableCellText('Лавозим'),
                  const DesktopTableCellText('01.01.1990'),
                  const DesktopTableCellText('10 йил'),
                  _actionMenu(),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}

Widget _actionMenu() {
  return PopupMenuButton<String>(
    tooltip: 'Амаллар',
    icon: const Icon(Icons.more_vert),
    iconSize: 20,
    padding: const EdgeInsets.all(6),
    onSelected: (_) {},
    itemBuilder: (context) => const [
      PopupMenuItem(value: 'edit', child: Text('Таҳрирлаш')),
      PopupMenuItem(
        value: 'delete',
        child: Text('Ўчириш', style: TextStyle(color: Colors.red)),
      ),
    ],
  );
}

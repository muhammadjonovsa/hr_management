import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/ui/widgets/desktop_table.dart';

void main() {
  testWidgets('row action menu does not overflow at minimum table width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: DesktopTable(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(1.2),
                4: FlexColumnWidth(1),
              },
              headers: const ['ФИО', 'Лавозим', 'Бўлим', 'Стаж', ''],
              rows: [
                [
                  const DesktopTableCellText("Aliyev Alisher Baxtiyor o'g'li"),
                  const DesktopTableCellText('Bosh yurist'),
                  const DesktopTableCellText('Test Bo\'lim'),
                  const DesktopTableCellText('5 йил'),
                  PopupMenuButton<String>(
                    tooltip: 'Амаллар',
                    icon: const Icon(Icons.more_vert),
                    iconSize: 20,
                    padding: const EdgeInsets.all(6),
                    onSelected: (_) {},
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                          value: 'archive', child: Text('Архивга ўтказиш')),
                      PopupMenuItem(
                          value: 'delete',
                          child: Text('Ўчириш',
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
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

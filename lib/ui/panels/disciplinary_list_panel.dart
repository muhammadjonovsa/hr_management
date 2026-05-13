import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';

class DisciplinaryListPanel extends StatelessWidget {
  const DisciplinaryListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Интизомий жазоланганлар'),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
              },
              headers: const [
                'ФИО',
                'Жазо сони',
                'Жазо тури',
                'Жазо қўлланилган санаси',
              ],
              rows: [
                [
                  const ModernTableCellText('Абдуллаев А.А.'),
                  const ModernTableCellText('4'),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      ModernTableCellText('1. Танбеҳ', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('2. Хайфсан', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('3. Қаттиқ хайфсан', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('4. Жарима', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      ModernTableCellText('01.06.2026', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('12.07.2026', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('19.09.2026', style: TextStyle(fontSize: 14)),
                      ModernTableCellText('21.11.2026', style: TextStyle(fontSize: 14)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

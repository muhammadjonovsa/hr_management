import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';

class VacationPanel extends StatelessWidget {
  const VacationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Меҳнат таътили жадвали',
            trailing: ModernButton(
              text: 'Архив',
              icon: Icons.archive_outlined,
              color: const Color(0xFF9CCC65),
              onPressed: () {},
            ),
          ),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1.5),
              },
              headers: const [
                'ФИО',
                'Таътилга чиқиш ойи',
                'Бўлим',
              ],
              rows: [
                [
                  const ModernTableCellText('Аббос'),
                  const ModernTableCellText('Январь'),
                  const ModernTableCellText('Техника'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

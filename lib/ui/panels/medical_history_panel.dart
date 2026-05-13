import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';

class MedicalHistoryPanel extends StatelessWidget {
  const MedicalHistoryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Касаллик тарихи жадвали',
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
                0: FlexColumnWidth(1.5),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1.5),
              },
              headers: const [
                'ФИО',
                'Бошланган сана',
                'Тугаган сана',
                'Касаллик номи',
              ],
              rows: [
                [
                  const ModernTableCellText('Аббос'),
                  const ModernTableCellText('22.01.2026'),
                  const ModernTableCellText('30.01.2026'),
                  const ModernTableCellText('Гайморит'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

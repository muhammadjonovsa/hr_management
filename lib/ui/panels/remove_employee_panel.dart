import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';

class RemoveEmployeePanel extends StatelessWidget {
  const RemoveEmployeePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Ходимни ўчириш'),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1.2),
                3: FlexColumnWidth(1),
              },
              headers: const [
                'ФИО',
                'Стажи',
                'Ишдан кетиш сабаби',
                'Архивга қўшиш',
              ],
              rows: [
                [
                  const ModernTableCellText('Абдуллаев А.А.'),
                  const ModernTableCellText('3 йил'),
                  const ModernTableCellText('Ўз хоҳишига кўра ▼'), // placeholder for dropdown
                  ModernButton(
                    text: 'Ўчириш',
                    icon: Icons.delete_outline,
                    color: Colors.red.shade400,
                    onPressed: () {},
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

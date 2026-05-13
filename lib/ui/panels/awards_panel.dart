import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';
import '../core/design_system.dart';

class AwardsPanel extends StatelessWidget {
  const AwardsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Мукофотланганлар',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppDesign.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppDesign.primaryBlue.withOpacity(0.2)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: const [
                      Text('Тақдирлаш тури: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppDesign.textDark)),
                      SizedBox(width: 8),
                      Text('Республика миқёсида ▼', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ModernButton(
                  text: 'Қўшиш',
                  icon: Icons.add,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FixedColumnWidth(50),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(2),
                3: FlexColumnWidth(1.5),
              },
              headers: const [
                'Т/П',
                'ФИО',
                'Мукофот тури',
                'Санаси',
              ],
              rows: [
                [
                  const ModernTableCellText('1'),
                  const ModernTableCellText('Абдуллаев А.А.'),
                  const ModernTableCellText('Фахрий ёрлиқ'),
                  const ModernTableCellText('01.09.2025'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

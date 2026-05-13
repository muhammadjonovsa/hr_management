import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';

class PensionersListPanel extends StatelessWidget {
  const PensionersListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Нафақадаги ходимлар',
            trailing: ModernButton(
              text: 'Салбий сабабга кўра бўшатилганлар',
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFFECA322),
              onPressed: () {},
            ),
          ),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FixedColumnWidth(50),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(1.5),
                3: FlexColumnWidth(1.5),
                4: FlexColumnWidth(1.5),
                5: FlexColumnWidth(1.5),
                6: FlexColumnWidth(2),
              },
              headers: const [
                'Т/Р',
                'ФИО',
                'Туғилган сана',
                'Нафақага чиққан сана',
                'Бўлим',
                'Тел рақам',
                'Нафақага чиқиш сабаби',
              ],
              rows: [
                [
                  const ModernTableCellText('1'),
                  const ModernTableCellText('Абдуллаев А.А.'),
                  const ModernTableCellText('01.01.1960'),
                  const ModernTableCellText('01.01.2026'),
                  const ModernTableCellText('Техника'),
                  const ModernTableCellText('+998901234567'),
                  const ModernTableCellText('Ёшга доир'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

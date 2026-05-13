import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';

class EmployeesListPanel extends StatelessWidget {
  const EmployeesListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Ходимлар рўйхати'),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FixedColumnWidth(50),
                1: FixedColumnWidth(150),
                2: FixedColumnWidth(120),
                3: FixedColumnWidth(100),
                4: FixedColumnWidth(100),
                5: FixedColumnWidth(100),
                6: FixedColumnWidth(100),
                7: FixedColumnWidth(60),
                8: FixedColumnWidth(120),
                9: FixedColumnWidth(100),
                10: FixedColumnWidth(100),
                11: FixedColumnWidth(120),
                12: FixedColumnWidth(80),
              },
              headers: const [
                'Т/П',
                'ФИО',
                'Унвон',
                'Бўлим',
                'Лавозим',
                'Туғилган кун',
                'Манзил',
                'Стаж',
                'Унвонга тайинланган санаси',
                'Тақдирланиш (Ишхона)',
                'Тақдирланиш (Тошкент)',
                'Ўқишга бориш санаси',
                'Ўзгартириш',
              ],
              rows: [
                [
                  const ModernTableCellText('1'),
                  const ModernTableCellText('Абдуллаев А.А.'),
                  const ModernTableCellText('Лейтенант'),
                  const ModernTableCellText('Техника'),
                  const ModernTableCellText('Тез.ход'),
                  const ModernTableCellText('01.01.1999'),
                  const ModernTableCellText('Фарғона'),
                  const ModernTableCellText('3'),
                  const ModernTableCellText('30.12.2024'),
                  const ModernTableCellText('3'),
                  const ModernTableCellText('3'),
                  const ModernTableCellText('30.12.2026'),
                  Center(
                    child: IconButton(
                      icon: const Icon(Icons.edit, color: Color(0xFF0F4A96), size: 20),
                      onPressed: () {},
                    ),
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

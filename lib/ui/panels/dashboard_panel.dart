import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_table.dart';
import '../core/design_system.dart';

class DashboardPanel extends StatelessWidget {
  const DashboardPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildDashboardCard(
                  title: 'Ўқишга борувчилар',
                  headers: const ['ФИО', 'Ўқишга бориш санаси'],
                  rows: const [
                    ['Абдуллаев А.А.', '05.05.2026'],
                    ['Абдуллаев А.А.', '05.05.2026'],
                  ],
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1),
                  },
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildDashboardCard(
                  title: 'Ёш ходимлар',
                  headers: const ['ФИО', 'Ишга кирган санаси'],
                  rows: const [
                    ['Абдуллаев А.А.', '05.05.2026'],
                    ['Абдуллаев А.А.', '05.05.2026'],
                  ],
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1),
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _buildDashboardCard(
                  title: 'Меҳнат таътилидагилар',
                  headers: const ['ФИО'],
                  rows: const [
                    ['Абдуллаев А.А.'],
                    ['Абдуллаев А.А.'],
                  ],
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                  },
                  hideHeaders: true,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildDashboardCard(
                  title: 'Амалда жазоси борлар',
                  headers: const ['ФИО', 'Жазо олган санаси', 'Жазо тури'],
                  rows: const [
                    ['Абдуллаев А.А.', '05.05.2026', 'Танбеҳ'],
                    ['Абдуллаев А.А.', '05.05.2026', 'Хайфсан'],
                  ],
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(1),
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required List<String> headers,
    required List<List<String>> rows,
    required Map<int, TableColumnWidth> columnWidths,
    bool hideHeaders = false,
  }) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              title,
              style: AppDesign.sectionTitleStyle,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              height: 2,
              width: 250,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppDesign.primaryBlue.withOpacity(0.0),
                    AppDesign.primaryBlue.withOpacity(0.5),
                    AppDesign.primaryBlue.withOpacity(0.0),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ModernTable(
              columnWidths: columnWidths,
              headers: hideHeaders ? [] : headers,
              rows: rows.map((row) {
                return row.map((cell) => ModernTableCellText(cell)).toList();
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

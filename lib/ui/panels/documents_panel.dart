import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_table.dart';
import '../widgets/modern_button.dart';

class DocumentsPanel extends StatelessWidget {
  final VoidCallback onViewDocument;

  const DocumentsPanel({super.key, required this.onViewDocument});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Ходимлар ҳужжатлари'),
          Expanded(
            child: ModernTable(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1.5),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1.5),
              },
              headers: const [
                'ФИО',
                'Ҳужжатларни кўриш',
                'Ҳужжат сони',
                'Ҳужжат қўшиш',
              ],
              rows: [
                [
                  const ModernTableCellText('Абдуллаев А.А.'),
                  Center(
                    child: IconButton(
                      onPressed: onViewDocument,
                      icon: const Icon(Icons.visibility, color: Color(0xFF0F4A96)),
                      tooltip: 'Ҳужжатларни кўриш',
                    ),
                  ),
                  const ModernTableCellText('4'),
                  Center(
                    child: ModernButton(
                      text: 'Қўшиш',
                      icon: Icons.add,
                      onPressed: () {
                        // Popup for adding doc
                      },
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

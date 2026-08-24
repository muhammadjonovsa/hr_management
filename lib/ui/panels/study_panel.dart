import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';

class StudyPanel extends StatelessWidget {
  const StudyPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final students = data.employees
        .where((e) => e.rank.contains('ўқиш') || e.rank.contains('курсант'))
        .toList();

    return Panel(
      title: 'Ўқишга юборилган ходимлар',
      child: students.isEmpty
            ? Center(child: Text('Ўқишга юборилган ходимлар мавжуд эмас', style: TextStyle(color: AppDesign.textMuted, fontSize: 16)))
            : DesktopTable(
                columnWidths: const {0: FlexColumnWidth(0.5), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1.5), 3: FlexColumnWidth(1.5), 4: FlexColumnWidth(1.5)},
                headers: const ['Т/Р', 'ФИО', 'Унвон', 'Бўлим', 'Лавозим'],
                rows: students.asMap().entries.map((entry) {
                  final i = entry.key + 1;
                  final e = entry.value;
                  return [
                    DesktopTableCellText('$i'),
                    DesktopTableCellText(e.fullName),
                    DesktopTableCellText(e.rank),
                    DesktopTableCellText(e.departmentNameStr),
                    DesktopTableCellText(e.staffPositionNameStr),
                  ];
                }).toList(),
              ),
    );
  }
}

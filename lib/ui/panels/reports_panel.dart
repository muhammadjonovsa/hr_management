import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';

class ReportsPanel extends StatelessWidget {
  const ReportsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final active = data.employees.where((e) => e.status == 'active').toList();
    final activeDisciplines = data.disciplinaryActions.where((d) => d.status == 'active').toList();
    final approvedVacations = data.vacations.where((v) => v.status == 'approved').toList();

    final deptStats = data.departments.map((d) {
      final count = active.where((e) => e.departmentNameStr == d.name).length;
      return [d.name, '$count'];
    }).toList();

    final rankStats = <String, int>{};
    for (final e in active) {
      if (e.rank.isNotEmpty) {
        rankStats[e.rank] = (rankStats[e.rank] ?? 0) + 1;
      }
    }
    final rankRows = rankStats.entries
        .map((e) => [e.key, '${e.value}'])
        .toList()
      ..sort((a, b) => int.parse(b[1]).compareTo(int.parse(a[1])));

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Panel(
            title: 'Ходимлар статистикаси',
            child: DesktopTable(
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
              headers: const ['Кўрсаткич', 'Қиймат'],
              rows: [
                ['Жами ходимлар', '${data.employees.length}'],
                ['Фаол ходимлар', '${active.length}'],
                ['Нафақадагилар', '${data.pensioners.length}'],
                ['Фаол жазоланганлар', '${activeDisciplines.length}'],
                ['Тасдиқланган таътиллар', '${approvedVacations.length}'],
                ['Мукофотлар сони', '${data.awards.length}'],
                ['Тиббий ёзувлар', '${data.medicalRecords.length}'],
                ['Ҳужжатлар сони', '${data.backendDocuments.length}'],
              ].map((r) => r.map((c) => DesktopTableCellText(c)).toList()).toList(),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Panel(
                  title: 'Бўлимлар бўйича',
                  child: DesktopTable(
                    columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
                    headers: const ['Бўлим', 'Ходимлар'],
                    rows: deptStats
                        .map((r) => r.map((c) => DesktopTableCellText(c)).toList())
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Panel(
                  title: 'Унвонлар бўйича',
                  child: DesktopTable(
                    columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1)},
                    headers: const ['Унвон', 'Сони'],
                    rows: rankRows
                        .map((r) => r.map((c) => DesktopTableCellText(c)).toList())
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

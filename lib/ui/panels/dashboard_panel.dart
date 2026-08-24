import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/desktop_table.dart';

class DashboardPanel extends StatelessWidget {
  const DashboardPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final students = data.employees.where((e) => e.rank.contains('ўқиш') || e.rank.contains('курсант')).toList();
    final young = data.youngEmployees;
    final onVacation = data.vacations
        .where((v) => v.status == 'approved')
        .map((v) => v.employeeNameDisplay)
        .where((n) => n.isNotEmpty)
        .toSet()
        .map((n) => [DesktopTableCellText(n)])
        .toList();
    final withDisciplinary = data.disciplinaryActions
        .where((d) => d.status == 'active')
        .map((d) => [
              DesktopTableCellText(d.employeeNameDisplay),
              DesktopTableCellText(d.date),
              DesktopTableCellText(d.type),
            ])
        .toList();

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: DashboardCard(
                  title: 'Ўқишга борувчилар',
                  headers: const ['ФИО', 'Ўқишга бориш санаси'],
                  columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1)},
                  rows: students.isEmpty
                      ? [[const DesktopTableCellText('Маълумот йўқ'), const DesktopTableCellText('')]]
                      : students
                          .map((e) => [
                                DesktopTableCellText(e.fullName),
                                DesktopTableCellText(e.hireDate),
                              ])
                          .toList(),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: DashboardCard(
                  title: 'Ёш ходимлар',
                  headers: const ['ФИО', 'Ишга кирган санаси'],
                  columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1)},
                  rows: young.isEmpty
                      ? [[const DesktopTableCellText('Маълумот йўқ'), const DesktopTableCellText('')]]
                      : young
                          .map((e) => [
                                DesktopTableCellText(e.employeeFullName),
                                DesktopTableCellText(e.employmentDate),
                              ])
                          .toList(),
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
                child: DashboardCard(
                  title: 'Меҳнат таътилидагилар',
                  headers: const ['ФИО'],
                  columnWidths: const {0: FlexColumnWidth(1)},
                  hideHeaders: true,
                  rows: onVacation.isEmpty
                      ? [[const DesktopTableCellText('Маълумот йўқ')]]
                      : onVacation,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: DashboardCard(
                  title: 'Амалда жазоси борлар',
                  headers: const ['ФИО', 'Жазо олган санаси', 'Жазо тури'],
                  columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1)},
                  rows: withDisciplinary.isEmpty
                      ? [
                          [
                            const DesktopTableCellText('Маълумот йўқ'),
                            const DesktopTableCellText(''),
                            const DesktopTableCellText(''),
                          ]
                        ]
                      : withDisciplinary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

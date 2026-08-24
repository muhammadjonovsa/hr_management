import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dto/vacation_dto.dart';
import '../../data/models/vacation.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../core/export_helper.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_dialog.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class VacationPanel extends StatelessWidget {
  const VacationPanel({super.key});

  void _showAddDialog(BuildContext context) {
    final empCtl = TextEditingController();
    String selectedMonth = vacationMonths.first;
    String selectedEmp = '';

    showDesktopDialog(
      context: context,
      title: 'Ҳужжат қўшиш',
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DesktopTextField(
              label: 'ФИО',
              hint: 'Ходимни танланг',
              isDropdown: true,
              controller: empCtl,
              onTap: () async {
                final employees = context.read<AppDataProvider>().employees.where((e) => e.status == 'active').toList();
                final result = await showDesktopPickerDialog<int?>(
                  context: context,
                  title: 'Ходимни танланг',
                  items: employees
                      .map((e) => DesktopPickerDialogItem(label: e.fullName, value: e.id))
                      .toList(),
                );
                if (result != null) {
                  final emp = employees.where((e) => e.id == result).firstOrNull;
                  if (emp != null) {
                    empCtl.text = emp.fullName;
                    selectedEmp = '${emp.id}';
                  }
                }
              },
            ),
            const SizedBox(height: 12),
            DesktopTextField(
              label: 'Таътил ойи',
              hint: 'Ойни танланг',
              isDropdown: true,
              controller: TextEditingController(text: vacationMonthRu(selectedMonth)),
              onTap: () async {
                final result = await showDesktopPickerDialog<String>(
                  context: context,
                  title: 'Ойни танланг',
                  items: vacationMonths
                      .map((m) => DesktopPickerDialogItem(label: vacationMonthRu(m), value: m))
                      .toList(),
                );
                if (result != null) {
                  selectedMonth = result;
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            if (selectedEmp.isEmpty) return;
            final provider = context.read<AppDataProvider>();
            final empName = provider.employeeName(int.tryParse(selectedEmp));
            final emp = provider.employees.where((e) => '${e.id}' == selectedEmp).firstOrNull;
            try {
              await provider.createVacation(VacationScheduleCreateDTO(
                employeeName: empName.isNotEmpty ? empName : emp?.fullName ?? '',
                departmentName: emp != null ? provider.departmentNameStr(emp) : '',
                vacationMonth: selectedMonth,
              ));
              final navCtx = context;
              if (navCtx.mounted) {
                Navigator.pop(navCtx);
                navCtx.read<AppDataProvider>().loadAll();
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                );
              }
            }
          },
          child: Text('Сақлаш', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, Vacation v) {
    String selectedMonth = v.startDate;
    showDesktopDialog(
      context: context,
      title: 'Таътилни таҳрирлаш',
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${v.employeeNameDisplay} - Таътил ойини ўзгартириш', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 16),
            DesktopTextField(
              label: 'Таътил ойи',
              hint: 'Ойни танланг',
              isDropdown: true,
              controller: TextEditingController(text: vacationMonthRu(selectedMonth)),
              onTap: () async {
                final result = await showDesktopPickerDialog<String>(
                  context: context,
                  title: 'Ойни танланг',
                  items: vacationMonths
                      .map((m) => DesktopPickerDialogItem(label: vacationMonthRu(m), value: m))
                      .toList(),
                );
                if (result != null) {
                  selectedMonth = result;
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            if (v.id == null) return;
            final provider = context.read<AppDataProvider>();
            try {
              await provider.updateVacation(v.id!, VacationScheduleCreateDTO(
                employeeName: v.employeeNameDisplay,
                departmentName: v.departmentNameDisplay,
                vacationMonth: selectedMonth,
              ));
              final navCtx = context;
              if (navCtx.mounted) {
                Navigator.pop(navCtx);
                navCtx.read<AppDataProvider>().loadAll();
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                );
              }
            }
          },
          child: Text('Сақлаш', style: TextStyle(color: AppDesign.primaryBlue, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    return Panel(
      title: 'Меҳнат таътили жадвали',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomButton(
            text: 'Экспорт',
            icon: Icons.download,
            onPressed: () => _exportCsv(context),
          ),
          const SizedBox(width: 8),
          CustomButton(
            text: 'Қўшиш',
            icon: Icons.add,
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(2.5), 1: FlexColumnWidth(2), 2: FlexColumnWidth(2), 3: FlexColumnWidth(1.5)},
          headers: const ['ФИО', 'Бўлим', 'Таътил ойи', ''],
          rows: data.vacations.map((v) {
            final empName = v.employeeNameDisplay.isNotEmpty ? v.employeeNameDisplay : data.employeeName(v.employeeId);
            final deptName = v.departmentNameDisplay.isNotEmpty ? v.departmentNameDisplay : '';
            return [
              DesktopTableCellText(empName),
              DesktopTableCellText(deptName),
              DesktopTableCellText(vacationMonthRu(v.startDate)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: AppDesign.primaryBlue, size: 20),
                    tooltip: 'Таҳрирлаш',
                    onPressed: () => _showEditDialog(context, v),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AppDesign.dangerRed, size: 20),
                    onPressed: () async {
                      if (v.id != null) {
                        await context.read<AppDataProvider>().deleteVacation(v.id!);
                        if (context.mounted) context.read<AppDataProvider>().loadAll();
                      }
                    },
                  ),
                ],
              ),
            ];
          }).toList(),
      ),
    );
  }

  void _exportCsv(BuildContext context) {
    final data = context.read<AppDataProvider>();
    ExportHelper.exportToPdf(
      context,
      'Таътиллар',
      ['ФИО', 'Бўлим', 'Таътил ойи'],
      data.vacations.map((v) => [
        v.employeeNameDisplay,
        v.departmentNameDisplay,
        vacationMonthRu(v.startDate),
      ]).toList(),
    );
  }
}

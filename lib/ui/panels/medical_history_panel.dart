import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dto/sick_leave_dto.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_dialog.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class MedicalHistoryPanel extends StatelessWidget {
  const MedicalHistoryPanel({super.key});

  void _showAddDialog(BuildContext context) {
    final empCtl = TextEditingController();
    final diagCtl = TextEditingController();
    final startCtl = TextEditingController();
    final endCtl = TextEditingController();
    final daysCtl = TextEditingController(text: '1');
    String selectedEmp = '';

    showDesktopDialog(
      context: context,
      title: 'Касаллик тарихи қўшиш',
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
                    selectedEmp = emp.fullName;
                  }
                }
              },
            ),
            const SizedBox(height: 12),
            DesktopTextField(label: 'Ташхис', hint: 'Ташхис', controller: diagCtl),
            const SizedBox(height: 12),
            DesktopTextField(label: 'Бошланган сана', hint: 'КК.ОО.ЙЙЙЙ', controller: startCtl),
            const SizedBox(height: 12),
            DesktopTextField(label: 'Тугаган сана', hint: 'КК.ОО.ЙЙЙЙ', controller: endCtl),
            const SizedBox(height: 12),
            DesktopTextField(label: 'Кунлар сони', hint: '1', controller: daysCtl),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            if (diagCtl.text.trim().isEmpty) return;
            try {
              await context.read<AppDataProvider>().createSickLeave(SickLeaveCreateDTO(
                employeeFullName: selectedEmp,
                startDate: startCtl.text.trim(),
                endDate: endCtl.text.trim(),
                days: int.tryParse(daysCtl.text) ?? 1,
                diseaseName: diagCtl.text.trim(),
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
      title: 'Касаллик тарихи жадвали',
      trailing: CustomButton(
        text: 'Қўшиш',
        icon: Icons.add,
        onPressed: () => _showAddDialog(context),
      ),
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(1.5), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1), 4: FlexColumnWidth(1.5), 5: FlexColumnWidth(0.8)},
          headers: const ['ФИО', 'Ташхис', 'Бошланган', 'Тугаган', 'Кунлар', ''],
          rows: data.medicalRecords.map((mr) {
            final empName = mr.employeeNameDisplay.isNotEmpty ? mr.employeeNameDisplay : 'Ходим #${mr.employeeId}';
            return [
              DesktopTableCellText(empName),
              DesktopTableCellText(mr.diagnosis),
              DesktopTableCellText(mr.startDate),
              DesktopTableCellText(mr.endDate),
              DesktopTableCellText(mr.notes),
              IconButton(
                icon: Icon(Icons.delete_outline, color: AppDesign.dangerRed, size: 20),
                onPressed: () async {
                  final confirmed = await showDesktopConfirmDialog(
                    context: context,
                    title: 'Ўчириш',
                    message: '${mr.diagnosis} ни ўчиришни тасдиқлайсизми?',
                  );
                  if (!context.mounted) return;
                  if (confirmed == true && mr.id != null) {
                    try {
                      await context.read<AppDataProvider>().deleteSickLeave(mr.id!);
                      if (context.mounted) context.read<AppDataProvider>().loadAll();
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
                        );
                      }
                    }
                  }
                },
              ),
            ];
          }).toList(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/award.dart';
import '../../data/dto/award_dto.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../../core/date_utils.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_dialog.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class AwardsPanel extends StatelessWidget {
  const AwardsPanel({super.key});

  void _showAddDialog(BuildContext context, {Award? editAward}) {
    final isEditing = editAward != null;
    final empCtl = TextEditingController(text: editAward?.employeeNameDisplay ?? '');
    String selectedType = editAward?.type ?? awardTypes.first;
    final dateCtl = TextEditingController(text: toDisplayDate(editAward?.date ?? ''));
    final countCtl = TextEditingController(text: editAward?.description ?? '1');
    String selectedEmp = editAward?.employeeNameDisplay ?? '';
    showDesktopDialog(
      context: context,
      title: isEditing ? 'Мукофотни таҳрирлаш' : 'Мукофот қўшиш',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DesktopTextField(
            label: 'ФИО',
            hint: 'Ходимни танланг',
            isDropdown: !isEditing,
            enabled: !isEditing,
            controller: empCtl,
            onTap: isEditing ? null : () async {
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
          DesktopTextField(
            label: 'Ўринлар сони',
            hint: 'Турни танланг',
            isDropdown: true,
            controller: TextEditingController(text: awardTypeRu(selectedType)),
            onTap: () async {
              final result = await showDesktopPickerDialog<String>(
                context: context,
                title: 'Мукофот тури',
                items: awardTypes
                    .map((t) => DesktopPickerDialogItem(label: awardTypeRu(t), value: t))
                    .toList(),
              );
              if (result != null) selectedType = result;
            },
          ),
          const SizedBox(height: 12),
          DesktopTextField(label: 'Сони', hint: '1', controller: countCtl),
          const SizedBox(height: 12),
          DesktopTextField(label: 'Сана', hint: 'КК.ОО.ЙЙЙЙ', controller: dateCtl),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            if (selectedEmp.isEmpty) return;
            final dto = AwardCreateDTO(
              employeeFullName: selectedEmp,
              awardCount: int.tryParse(countCtl.text) ?? 1,
              awardType: selectedType,
              awardDate: dateCtl.text.trim(),
            );
            
            final provider = context.read<AppDataProvider>();
            try {
              if (editAward != null) {
                await provider.updateAward(editAward.id!, dto);
              } else {
                await provider.createAward(dto);
              }
              if (context.mounted) {
                Navigator.pop(context);
                context.read<AppDataProvider>().loadAll();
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
      title: 'Мукофотланганлар',
      trailing: CustomButton(
        text: 'Қўшиш',
        icon: Icons.add,
        onPressed: () => _showAddDialog(context),
      ),
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(0.5), 1: FlexColumnWidth(2.5), 2: FlexColumnWidth(2), 3: FlexColumnWidth(1.5), 4: FlexColumnWidth(1)},
          headers: const ['Т/П', 'ФИО', 'Мукофот тури', 'Санаси', ''],
          rows: data.awards.asMap().entries.map((entry) {
            final i = entry.key + 1;
            final a = entry.value;
            final empName = a.employeeNameDisplay.isNotEmpty ? a.employeeNameDisplay : 'Ходим #${a.employeeId}';
            return [
              DesktopTableCellText('$i'),
              DesktopTableCellText(empName),
              DesktopTableCellText(awardTypeRu(a.type)),
              DesktopTableCellText(a.date),
              PopupMenuButton<String>(
                tooltip: 'Амаллар',
                icon: const Icon(Icons.more_vert),
                iconSize: 20,
                padding: const EdgeInsets.all(6),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showAddDialog(context, editAward: a);
                  } else if (value == 'delete' && a.id != null) {
                    _deleteAward(context, a);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Таҳрирлаш'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Ўчириш', style: TextStyle(color: AppDesign.dangerRed)),
                  ),
                ],
              ),
            ];
          }).toList(),
        ),
    );
  }

  Future<void> _deleteAward(BuildContext context, Award a) async {
    final confirmed = await showDesktopConfirmDialog(
      context: context,
      title: 'Ўчириш',
      message: '${awardTypeRu(a.type)} ни ўчиришни тасдиқлайсизми?',
    );
    if (!context.mounted) return;
    if (confirmed == true && a.id != null) {
      await context.read<AppDataProvider>().deleteAward(a.id!);
      if (context.mounted) context.read<AppDataProvider>().loadAll();
    }
  }
}

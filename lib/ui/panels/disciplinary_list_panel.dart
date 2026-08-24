import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/dto/punishment_dto.dart';
import '../../data/models/disciplinary_action.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../../core/date_utils.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_dialog.dart';
import '../widgets/desktop_dialog.dart';

class DisciplinaryListPanel extends StatelessWidget {
  const DisciplinaryListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final active = data.disciplinaryActions.where((d) => d.status == 'active').toList();
    
    return Panel(
      title: 'Интизомий жазоланганлар',
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(1.5), 1: FlexColumnWidth(0.7), 2: FlexColumnWidth(2), 3: FlexColumnWidth(1.5), 4: FlexColumnWidth(0.8)},
          headers: const ['ФИО', 'Жазо сони', 'Жазо тури', 'Жазо қўланилган санаси', ''],
          rows: active.map((d) {
            final name = d.employeeNameDisplay.isNotEmpty ? d.employeeNameDisplay : 'Номаълум';
            return [
              DesktopTableCellText(name),
              DesktopTableCellText('1'),
              DesktopTableCellText(punishmentTypeLabel(d.type)),
              DesktopTableCellText(d.date),
              PopupMenuButton<String>(
                tooltip: 'Амаллар',
                icon: const Icon(Icons.more_vert),
                iconSize: 20,
                padding: const EdgeInsets.all(6),
                onSelected: (value) {
                  if (value == 'edit') {
                    _showEditDialog(context, d);
                  } else if (value == 'delete' && d.id != null) {
                    _deletePunishment(context, d);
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

  Future<void> _deletePunishment(BuildContext context, DisciplinaryAction d) async {
    final provider = context.read<AppDataProvider>();
    final confirmed = await showDesktopConfirmDialog(
      context: context,
      title: 'Ўчириш',
      message: '${punishmentTypeLabel(d.type)} ни ўчиришни тасдиқлайсизми?',
    );
    if (confirmed != true || d.id == null) return;
    await provider.deletePunishment(d.id!);
    if (context.mounted) provider.loadAll();
  }

  void _showEditDialog(BuildContext context, DisciplinaryAction d) {
    String selectedType = punishmentTypeKey(d.type);
    final dateCtl = TextEditingController(text: toDisplayDate(d.date));
    final countCtl = TextEditingController(text: d.description);
    
    showDesktopDialog(
      context: context,
      title: 'Жазони таҳрирлаш',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Ходим: ${d.employeeNameDisplay}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          DesktopTextField(
            label: 'Жазо тури',
            hint: 'Турни танланг',
            isDropdown: true,
            controller: TextEditingController(text: punishmentTypeLabel(selectedType)),
            onTap: () async {
              final result = await showDesktopPickerDialog<String>(
                context: context,
                title: 'Жазо тури',
                items: punishmentTypes
                    .map((t) => DesktopPickerDialogItem(label: punishmentTypeLabel(t), value: t))
                    .toList(),
              );
              if (result != null) selectedType = result;
            },
          ),
          const SizedBox(height: 12),
          DesktopTextField(label: 'Сони/Изоҳ', hint: '1', controller: countCtl),
          const SizedBox(height: 12),
          DesktopTextField(label: 'Сана', hint: 'КК.ОО.ЙЙЙЙ', controller: dateCtl),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted))),
        TextButton(
          onPressed: () async {
            final provider = context.read<AppDataProvider>();
            try {
              await provider.updatePunishment(d.id!, PunishmentCreateDTO(
                employeeFullName: d.employeeNameDisplay,
                punishmentCount: int.tryParse(countCtl.text) ?? 1,
                punishmentType: selectedType,
                punishmentDate: dateCtl.text.trim(),
              ));
              if (context.mounted) {
                Navigator.pop(context);
                provider.loadAll();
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
}

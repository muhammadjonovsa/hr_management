import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/custom_button.dart';

class PensionersListPanel extends StatefulWidget {
  const PensionersListPanel({super.key});

  @override
  State<PensionersListPanel> createState() => _PensionersListPanelState();
}

class _PensionersListPanelState extends State<PensionersListPanel> {
  bool _showNegativeOnly = false;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final negativeReasons = ['Хизмат вазифасини суиистеъмол қилиш', 'Ишдан бўшатилган', 'Салбий сабаб'];
    final filtered = _showNegativeOnly
        ? data.pensioners.where((p) => negativeReasons.any((r) => p.reason.contains(r))).toList()
        : data.pensioners;
    return Panel(
      title: 'Нафақадаги ходимлар',
      trailing: CustomButton(
        text: _showNegativeOnly ? 'Барча нафақачилар' : 'Салбий сабабга кўра бўшатилганлар',
        icon: Icons.warning_amber_rounded,
        backgroundColor: _showNegativeOnly ? AppDesign.dangerRed : const Color(0xFFECA322),
        textColor: _showNegativeOnly ? Colors.white : AppDesign.textDark,
        onPressed: () => setState(() => _showNegativeOnly = !_showNegativeOnly),
      ),
      child: DesktopTable(
          columnWidths: const {0: FlexColumnWidth(0.5), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1.5), 3: FlexColumnWidth(1.5), 4: FlexColumnWidth(1.5), 5: FlexColumnWidth(1.5), 6: FlexColumnWidth(2)},
          headers: const ['Т/Р', 'ФИО', 'Туғилган сана', 'Нафақага чиққан сана', 'Бўлим', 'Тел рақам', 'Нафақага чиқиш сабаби'],
          rows: filtered.asMap().entries.map((entry) {
            final i = entry.key + 1;
            final p = entry.value;
            return [
              DesktopTableCellText('$i'),
              DesktopTableCellText(p.fullNameDisplay.isNotEmpty ? p.fullNameDisplay : 'Номаълум'),
              DesktopTableCellText(p.birthDateDisplay),
              DesktopTableCellText(p.pensionDate),
              DesktopTableCellText(p.departmentNameDisplay),
              DesktopTableCellText(p.phoneNumberDisplay),
              DesktopTableCellText(p.reason),
            ];
          }).toList(),
        ),
    );
  }
}

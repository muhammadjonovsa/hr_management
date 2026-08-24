import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/dto/staff_position_dto.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../core/responsive.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/desktop_table.dart';

class VacanciesPanel extends StatefulWidget {
  const VacanciesPanel({super.key});

  @override
  State<VacanciesPanel> createState() => _VacanciesPanelState();
}

class _VacanciesPanelState extends State<VacanciesPanel> {
  final _positionCtl = TextEditingController();
  final _departmentCtl = TextEditingController();
  final _slotsCtl = TextEditingController(text: '1');
  bool _saving = false;

  @override
  void dispose() {
    _positionCtl.dispose();
    _departmentCtl.dispose();
    _slotsCtl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!messenger.mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? AppDesign.dangerRed : AppDesign.successGreen,
    ));
  }

  Future<void> _create() async {
    final position = _positionCtl.text.trim();
    final department = _departmentCtl.text.trim();
    final slots = int.tryParse(_slotsCtl.text.trim());

    if (position.isEmpty) {
      _showSnack('Лавозим киритилмаган', isError: true);
      return;
    }
    if (department.isEmpty) {
      _showSnack('Бўлим номи киритилмаган', isError: true);
      return;
    }
    if (slots == null || slots <= 0) {
      _showSnack('Одамлар сони нотўғри', isError: true);
      return;
    }

    final data = context.read<AppDataProvider>();
    setState(() => _saving = true);
    try {
      final deptExists = data.departments
          .any((d) => d.name.trim().toLowerCase() == department.toLowerCase());
      if (!deptExists) {
        await data.createDepartment(department);
      }
      await data.createStaffPosition(StaffPositionCreateDTO(
        positionName: position,
        departmentName: department,
        totalSlots: slots,
        occupiedSlots: 0,
      ));
      await data.loadAll();
      if (!mounted) return;
      _positionCtl.clear();
      _departmentCtl.clear();
      _slotsCtl.text = '1';
      _showSnack('Вакансия қўшилди');
    } catch (e) {
      _showSnack('Хатолик: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Panel(
                title: 'Вакансия яратиш',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Бўлим номи',
                      style: AppDesign.inputLabelStyle,
                    ),
                    const SizedBox(height: 8),
                    DesktopTextField(
                      hint: 'Масалан: Кадрлар бўлими',
                      controller: _departmentCtl,
                    ),
                    const SizedBox(height: 16),
                    Text('Лавозим', style: AppDesign.inputLabelStyle),
                    const SizedBox(height: 8),
                    DesktopTextField(
                      hint: 'Масалан: Бош менежер',
                      controller: _positionCtl,
                    ),
                    const SizedBox(height: 16),
                    Text('Неча одам қўшиш керак', style: AppDesign.inputLabelStyle),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 200,
                      child: DesktopTextField(
                        hint: 'Масалан: 20',
                        controller: _slotsCtl,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: _saving ? 'Қўшилмоқда...' : 'Вакансия қўшиш',
                      icon: Icons.add_business,
                      backgroundColor: AppDesign.primaryBlue,
                      textColor: Colors.white,
                      onPressed: _saving ? () {} : _create,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Panel(
                title: 'Мавжуд вакансиялар',
                child: data.availablePositions.isEmpty
                    ? Text(
                        'Вакансиялар мавжуд эмас',
                        style: TextStyle(color: AppDesign.textMuted, fontSize: 14),
                      )
                    : DesktopTable(
                        headers: const ['Лавозим', 'Бўлим', 'Жами ўрин', 'Банд', 'Бўш'],
                        rows: data.availablePositions
                            .map((v) => [
                                  DesktopTableCellText(v.positionName),
                                  DesktopTableCellText(v.departmentName),
                                  DesktopTableCellText('${v.totalSlots}'),
                                  DesktopTableCellText('${v.occupiedSlots}'),
                                  DesktopTableCellText('${v.vacantSlots}'),
                                ])
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

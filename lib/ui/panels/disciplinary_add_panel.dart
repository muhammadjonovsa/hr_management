import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../../data/dto/punishment_dto.dart';
import '../core/design_system.dart';
import '../core/responsive.dart';
import '../core/validators.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/custom_button.dart';

class DisciplinaryAddPanel extends StatefulWidget {
  const DisciplinaryAddPanel({super.key});

  @override
  State<DisciplinaryAddPanel> createState() => _DisciplinaryAddPanelState();
}

class _DisciplinaryAddPanelState extends State<DisciplinaryAddPanel> {
  final _typeCtl = TextEditingController();
  final _dateCtl = TextEditingController();
  final _descCtl = TextEditingController();
  final _employeeCtl = TextEditingController();
  String _selectedEmployee = '';
  String _selectedType = '';
  bool _saving = false;

  @override
  void dispose() {
    _typeCtl.dispose();
    _dateCtl.dispose();
    _descCtl.dispose();
    _employeeCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedEmployee.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ходимни танланг'), backgroundColor: AppDesign.dangerRed));
      return;
    }
    if (_selectedType.isEmpty || _dateCtl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Мажбурий майдонларни тўлдиринг'), backgroundColor: AppDesign.dangerRed));
      return;
    }
    setState(() => _saving = true);
    try {
      final data = context.read<AppDataProvider>();
      final empId = int.tryParse(_selectedEmployee) ?? 0;
      final emp = data.employees.where((e) => e.id == empId).firstOrNull;
      final empName = emp?.fullName ?? _selectedEmployee;
      await data.createPunishment(PunishmentCreateDTO(
        employeeFullName: empName,
        punishmentType: _selectedType,
        punishmentDate: _dateCtl.text.trim(),
        punishmentCount: 1,
      ));
      if (mounted) {
        context.read<AppDataProvider>().loadAll();
        _typeCtl.clear();
        _dateCtl.clear();
        _descCtl.clear();
        _employeeCtl.clear();
        setState(() {
          _selectedEmployee = '';
          _selectedType = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Жазо қўшилди'), backgroundColor: AppDesign.successGreen));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final employees = data.employees.where((e) => e.status == 'active').toList();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
          child: Panel(
            title: 'Жазоланганларни қўшиш',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DesktopPickerField<int?>(
                  label: 'ФИО',
                  hint: 'Ходимни танланг',
                  controller: _employeeCtl,
                  items: employees.map((e) =>
                    DesktopPickerItem<int?>(label: e.fullName, value: e.id),
                  ).toList(),
                  onSelected: (value) => setState(() => _selectedEmployee = '$value'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DesktopPickerField<String>(
                        label: 'Жазо тури',
                        hint: 'Турни танланг',
                        controller: _typeCtl,
                        items: punishmentTypes
                            .map((t) => DesktopPickerItem<String>(label: punishmentTypeLabel(t), value: t))
                            .toList(),
                        onSelected: (value) => setState(() {
                          _selectedType = value;
                          _typeCtl.text = punishmentTypeLabel(value);
                        }),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DesktopTextField(label: 'Жазо қўлланилган сана', hint: 'КК.ОО.ЙЙЙЙ', controller: _dateCtl, validator: AppValidators.date),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DesktopTextField(label: 'Жазо сабаби (Изоҳ)', hint: 'Батафсил маълумот...', controller: _descCtl),
                const SizedBox(height: 32),
                Center(
                  child: CustomButton(
                    text: 'Сақлаш',
                    icon: Icons.save,
                    onPressed: _saving ? () {} : () { _save(); },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}

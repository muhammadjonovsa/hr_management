import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../core/responsive.dart';
import '../core/validators.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/custom_button.dart';

class DisciplinaryRemovePanel extends StatefulWidget {
  const DisciplinaryRemovePanel({super.key});

  @override
  State<DisciplinaryRemovePanel> createState() => _DisciplinaryRemovePanelState();
}

class _DisciplinaryRemovePanelState extends State<DisciplinaryRemovePanel> {
  final _employeeCtl = TextEditingController();
  final _actionCtl = TextEditingController();
  final _dateCtl = TextEditingController();
  String _selectedEmployee = '';
  String _selectedAction = '';
  bool _saving = false;

  @override
  void dispose() {
    _employeeCtl.dispose();
    _actionCtl.dispose();
    _dateCtl.dispose();
    super.dispose();
  }

  Future<void> _remove() async {
    if (_selectedAction.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Жазо турини танланг'), backgroundColor: AppDesign.dangerRed));
      return;
    }
    setState(() => _saving = true);
    try {
      final id = int.tryParse(_selectedAction);
      if (id != null) {
        await context.read<AppDataProvider>().deletePunishment(id);
      }
      if (mounted) {
        context.read<AppDataProvider>().refreshDisciplinary();
        _employeeCtl.clear();
        _actionCtl.clear();
        _dateCtl.clear();
        setState(() {
          _selectedEmployee = '';
          _selectedAction = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Жазо ечилди'), backgroundColor: AppDesign.successGreen));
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
    final activeActions = data.disciplinaryActions.where((d) => d.status == 'active').toList();

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
          child: Panel(
            title: 'Жазони ечиш',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DesktopPickerField<String>(
                  label: 'ФИО',
                  hint: 'Ходимни танланг',
                  controller: _employeeCtl,
                  items: employees.map((e) =>
                    DesktopPickerItem<String>(label: e.fullName, value: e.fullName),
                  ).toList(),
                  onSelected: (value) {
                    _actionCtl.clear();
                    setState(() {
                      _selectedEmployee = value;
                      _selectedAction = '';
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DesktopPickerField<int?>(
                        label: 'Жазо тури',
                        hint: 'Ечиладиган жазони танланг',
                        controller: _actionCtl,
                        items: activeActions
                            .where((d) => d.employeeNameDisplay == _selectedEmployee)
                            .map((a) => DesktopPickerItem<int?>(
                              label: '${a.type} - ${a.date}',
                              value: a.id,
                            ))
                            .toList(),
                        onSelected: (value) => setState(() => _selectedAction = '$value'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DesktopTextField(label: 'Жазо ечилган сана', hint: 'КК.ОО.ЙЙЙЙ', controller: _dateCtl, validator: AppValidators.date),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Center(
                  child: CustomButton(
                    text: 'Жазони ечиш',
                    icon: Icons.check_circle_outline,
                    backgroundColor: const Color(0xFFECA322),
                    textColor: AppDesign.textDark,
                    onPressed: _saving ? () {} : () { _remove(); },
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

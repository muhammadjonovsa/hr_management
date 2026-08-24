import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../../data/dto/pensioner_dto.dart';
import '../core/design_system.dart';
import '../../core/date_utils.dart';
import '../core/responsive.dart';
import '../core/validators.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/custom_button.dart';

class PensionersAddPanel extends StatefulWidget {
  const PensionersAddPanel({super.key});

  @override
  State<PensionersAddPanel> createState() => _PensionersAddPanelState();
}

class _PensionersAddPanelState extends State<PensionersAddPanel> {
  final _employeeCtl = TextEditingController();
  final _birthDateCtl = TextEditingController();
  final _pensionDateCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _reasonCtl = TextEditingController();
  final _departmentCtl = TextEditingController();
  String _selectedEmployee = '';
  String _selectedReason = '';
  bool _saving = false;

  @override
  void dispose() {
    _employeeCtl.dispose();
    _birthDateCtl.dispose();
    _pensionDateCtl.dispose();
    _phoneCtl.dispose();
    _reasonCtl.dispose();
    _departmentCtl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final empId = int.tryParse(_selectedEmployee);
    if (empId == null || empId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ходимни танланг'), backgroundColor: AppDesign.dangerRed));
      return;
    }
    if (_pensionDateCtl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Нафақага чиққан сана мажбурий'), backgroundColor: AppDesign.dangerRed));
      return;
    }
    setState(() => _saving = true);
    try {
      final data = context.read<AppDataProvider>();
      final emp = data.employees.where((e) => e.id == empId).firstOrNull;
      final empName = emp?.fullName ?? _employeeCtl.text.trim();
      final empBirth = emp?.birthDate ?? _birthDateCtl.text.trim();
      final dept = emp != null ? data.departmentNameStr(emp) : _departmentCtl.text.trim();
      final reasonMap = {
        'Ёшга доир': 'PENSIYA',
        'Ногиронлик': 'PENSIYA',
        'Боқувчисини йўқотиш': 'PENSIYA',
        'Хизмат муддати': 'ROTATSIYA',
      };
      final reason = reasonMap[_selectedReason] ?? 'PENSIYA';
      await data.createPensioner(PensionerCreateDTO(
        fullName: empName,
        birthDate: empBirth,
        retirementDate: _pensionDateCtl.text.trim(),
        departmentName: dept,
        phoneNumber: _phoneCtl.text.trim(),
        retirementReason: reason,
        employeeId: empId,
      ));
      if (mounted) {
        data.loadAll();
        _employeeCtl.clear();
        _birthDateCtl.clear();
        _pensionDateCtl.clear();
        _phoneCtl.clear();
        _reasonCtl.clear();
        _departmentCtl.clear();
        setState(() {
          _selectedEmployee = '';
          _selectedReason = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Нафақачи қўшилди'), backgroundColor: AppDesign.successGreen));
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
            title: 'Нафақага чиққан ходим қўшиш',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DesktopPickerField<int?>(
                  label: 'ФИО',
                  hint: 'Ходимни танланг',
                  controller: _employeeCtl,
                  items: employees.map((e) =>
                    DesktopPickerItem<int?>(
                      label: e.fullName,
                      value: e.id,
                      subtitle: e.departmentNameStr,
                    ),
                  ).toList(),
                  onSelected: (value) {
                    final emp = employees.where((e) => e.id == value).firstOrNull;
                    if (emp != null) {
                      _birthDateCtl.text = toDisplayDate(emp.birthDate);
                      _phoneCtl.text = emp.phone;
                      _departmentCtl.text = emp.departmentNameStr;
                    }
                    setState(() => _selectedEmployee = '$value');
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: DesktopTextField(label: 'Туғилган сана', hint: 'КК.ОО.ЙЙЙЙ', controller: _birthDateCtl, validator: AppValidators.date)),
                    const SizedBox(width: 16),
                    Expanded(child: DesktopTextField(label: 'Нафақага чиққан сана', hint: 'КК.ОО.ЙЙЙЙ', controller: _pensionDateCtl, validator: AppValidators.date)),
                  ],
                ),
                const SizedBox(height: 16),
                DesktopTextField(
                  label: 'Бўлим',
                  hint: 'Бўлим',
                  isDropdown: true,
                  controller: _departmentCtl,
                ),
                const SizedBox(height: 16),
                DesktopTextField(label: 'Тел рақам', hint: '+998...', controller: _phoneCtl),
                const SizedBox(height: 16),
                DesktopPickerField<String>(
                  label: 'Нафақага чиқиш сабаби',
                  hint: 'Ходимни танланг',
                  controller: _reasonCtl,
                  items: ['Ёшга доир', 'Ногиронлик', 'Боқувчисини йўқотиш', 'Хизмат муддати']
                    .map((r) => DesktopPickerItem(label: r, value: r))
                    .toList(),
                  onSelected: (value) => setState(() => _selectedReason = value),
                ),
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

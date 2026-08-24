import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/rank_utils.dart';
import '../../data/dto/employee_dto.dart';
import '../../data/dto/staff_position_dto.dart';
import '../../data/models/employee.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../../core/date_utils.dart';
import '../../core/api_exception.dart';
import '../core/responsive.dart';
import '../core/validators.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/desktop_picker_field.dart';
import '../widgets/desktop_autocomplete_field.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/custom_button.dart';

class AddEmployeePanel extends StatefulWidget {
  final Employee? editEmployee;
  final VoidCallback? onSaved;

  const AddEmployeePanel({super.key, this.editEmployee, this.onSaved});

  @override
  State<AddEmployeePanel> createState() => _AddEmployeePanelState();
}

class _AddEmployeePanelState extends State<AddEmployeePanel> {
  final _formKey = GlobalKey<FormState>();
  final _lastNameCtl = TextEditingController();
  final _firstNameCtl = TextEditingController();
  final _patronymicCtl = TextEditingController();
  final _birthDateCtl = TextEditingController();
  final _addressCtl = TextEditingController();
  final _phoneCtl = TextEditingController();
  final _rankCtl = TextEditingController();
  final _hireDateCtl = TextEditingController();
  final _departmentCtl = TextEditingController();
  final _positionCtl = TextEditingController();

  String _selectedDepartment = '';
  String _selectedRank = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editEmployee;
    if (e != null) {
      _lastNameCtl.text = e.lastName;
      _firstNameCtl.text = e.firstName;
      _patronymicCtl.text = e.patronymic;
      _birthDateCtl.text = toDisplayDate(e.birthDate);
      _addressCtl.text = e.address;
      _phoneCtl.text = e.phone;
      _rankCtl.text = rankDisplay(e.rank);
      _selectedRank = rankKey(e.rank);
      _hireDateCtl.text = toDisplayDate(e.hireDate);
      _selectedDepartment = '${e.departmentId}';
      _departmentCtl.text = e.departmentNameStr;
      _positionCtl.text = e.staffPositionNameStr;
    }
  }

  @override
  void dispose() {
    _lastNameCtl.dispose();
    _firstNameCtl.dispose();
    _patronymicCtl.dispose();
    _birthDateCtl.dispose();
    _addressCtl.dispose();
    _phoneCtl.dispose();
    _rankCtl.dispose();
    _hireDateCtl.dispose();
    _departmentCtl.dispose();
    _positionCtl.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.editEmployee != null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final data = context.read<AppDataProvider>();
    if (data.departments.isEmpty) {
      _showError('Бўлимлар рўйхати бўш. Аввал бўлимларни яратиш керак');
      return;
    }
    if (_departmentCtl.text.trim().isEmpty) {
      _showError('Бўлим танланмаган');
      return;
    }
    if (_positionCtl.text.trim().isEmpty) {
      _showError('Лавозим киритилмаган');
      return;
    }
    if (_selectedRank.isEmpty) {
      _showError('Унвон танланмаган');
      return;
    }
    final positionName = _positionCtl.text.trim();
    if (!_isEditing) {
      final existing = data.availablePositions
          .where((p) => p.positionName == positionName)
          .toList();
      if (existing.isEmpty) {
        final slots = await _askSlotCount(context, positionName);
        if (slots == null) return;
        setState(() => _saving = true);
        try {
          await data.createStaffPosition(StaffPositionCreateDTO(
            positionName: positionName,
            departmentName: _departmentCtl.text.trim(),
            totalSlots: slots,
            occupiedSlots: 0,
          ));
          await data.loadVacancies();
        } catch (e) {
          if (mounted) {
            setState(() => _saving = false);
            _showError('Лавозим яратишда хатолик: $e');
          }
          return;
        }
      } else if (existing.every((p) => p.vacantSlots <= 0)) {
        _showError('«$positionName» лавозими тўлган');
        return;
      }
    }
    setState(() => _saving = true);
    try {
      final emp = Employee(
        id: widget.editEmployee?.id,
        lastName: _lastNameCtl.text.trim(),
        firstName: _firstNameCtl.text.trim(),
        patronymic: _patronymicCtl.text.trim(),
        birthDate: _birthDateCtl.text.trim(),
        address: _addressCtl.text.trim(),
        phone: _phoneCtl.text.trim(),
        rank: _selectedRank,
        departmentId: int.tryParse(_selectedDepartment) ?? 0,
        positionId: 0,
        hireDate: _hireDateCtl.text.trim(),
        status: widget.editEmployee?.status ?? 'active',
      );
      if (_isEditing) {
        await data.updateEmployee(
          widget.editEmployee!.id!,
          EmployeeCreateDTO(
            fullName: emp.fullName,
            rank: emp.rank,
            departmentName: _departmentCtl.text.trim(),
            staffPositionName: _positionCtl.text.trim(),
            birthDate: emp.birthDate,
            address: emp.address,
            phoneNumber: emp.phone,
            employmentDate: emp.hireDate,
            rankAssignedDate: emp.hireDate,
          ),
        );
      } else {
        await data.createEmployee(EmployeeCreateDTO(
          fullName: emp.fullName,
          rank: emp.rank,
          departmentName: _departmentCtl.text.trim(),
          staffPositionName: _positionCtl.text.trim(),
          birthDate: emp.birthDate,
          address: emp.address,
          phoneNumber: emp.phone,
          employmentDate: emp.hireDate,
          rankAssignedDate: emp.hireDate,
        ));
      }
      if (mounted) {
        data.loadAll();
        widget.onSaved?.call();
        if (!_isEditing) _reset();
        _showInfo('Ходим ${_isEditing ? 'таҳрирланди' : 'қўшилди'}');
      }
    } catch (e) {
      if (mounted) {
        String msg = 'Хатолик: $e';
        if (e is ApiException && e.detail != null && e.detail!.isNotEmpty) {
          final d = e.detail!.trim();
          msg = 'Хатолик (${e.statusCode}): '
              '${d.length > 200 ? d.substring(0, 200) : d}';
        }
        _showError(msg);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showInfo(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!messenger.mounted) return;
    try {
      messenger.showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppDesign.successGreen),
      );
    } catch (_) {}
  }

  void _showError(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!messenger.mounted) return;
    try {
      messenger.showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppDesign.dangerRed),
      );
    } catch (_) {}
  }

  void _reset() {
    _lastNameCtl.clear();
    _firstNameCtl.clear();
    _patronymicCtl.clear();
    _birthDateCtl.clear();
    _addressCtl.clear();
    _phoneCtl.clear();
    _rankCtl.clear();
    _hireDateCtl.clear();
    _departmentCtl.clear();
    _positionCtl.clear();
    setState(() {
      _selectedDepartment = '';
      _selectedRank = '';
    });
  }

  Future<int?> _askSlotCount(BuildContext context, String positionName) {
    final ctl = TextEditingController(text: '1');
    return showDesktopDialog<int>(
      context: context,
      title: 'Янги лавозим',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '«$positionName» лавозими сштат жадвалида йўқ.',
            style: TextStyle(fontSize: 14, color: AppDesign.textMuted),
          ),
          const SizedBox(height: 4),
          Text(
            'Янги лавозимни яратамиз. Қанча ўрин ажратамиз?',
            style: TextStyle(fontSize: 13, color: AppDesign.textMuted),
          ),
          const SizedBox(height: 12),
          DesktopTextField(
            label: 'Ўринлар сони',
            hint: '1',
            controller: ctl,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child:
              Text('Бекор қилиш', style: TextStyle(color: AppDesign.textMuted)),
        ),
        TextButton(
          onPressed: () {
            final v = int.tryParse(ctl.text.trim());
            if (v == null || v <= 0) return;
            Navigator.pop(context, v);
          },
          child: Text(
            'Яратиш',
            style: TextStyle(
                color: AppDesign.primaryBlue, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppDataProvider>();

    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _save(),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (_isEditing) {
            widget.onSaved?.call();
          } else {
            _reset();
          }
        },
      },
      child: Focus(
        autofocus: true,
        child: SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: Responsive.formMaxWidth(context)),
          child: Panel(
            title: _isEditing ? 'Ходимни таҳрирлаш' : 'Ходим қўшиш',
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DesktopTextField(
                          label: 'Фамилия',
                          hint: 'Фамилия',
                          controller: _lastNameCtl,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Фамилия мажбурий' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopTextField(
                          label: 'Исм',
                          hint: 'Исм',
                          controller: _firstNameCtl,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Исм мажбурий' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopTextField(label: 'Отасини исми', hint: 'Отасини исми', controller: _patronymicCtl),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DesktopPickerField<String>(
                          label: 'Унвон',
                          hint: 'Унвонни танланг',
                          controller: _rankCtl,
                          items: kRankOptions
                              .map((e) => DesktopPickerItem<String>(label: e.value, value: e.key))
                              .toList(),
                          onSelected: (value) => setState(() => _selectedRank = value),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopTextField(
                          label: 'Туғилган санаси',
                          hint: 'КК.ОО.ЙЙЙЙ',
                          controller: _birthDateCtl,
                          validator: AppValidators.date,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DesktopTextField(label: 'Манзили', hint: 'Манзил', controller: _addressCtl),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopTextField(
                          label: 'Тел рақам',
                          hint: '+998...',
                          controller: _phoneCtl,
                          validator: AppValidators.phone,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DesktopTextField(
                    label: 'Ишга қабул қилинган сана',
                    hint: 'КК.ОО.ЙЙЙЙ',
                    controller: _hireDateCtl,
                    validator: AppValidators.date,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DesktopPickerField<int?>(
                          label: 'Бўлим',
                          hint: 'Бўлимни танланг',
                          controller: _departmentCtl,
                          items: context.read<AppDataProvider>().departments
                              .map((d) => DesktopPickerItem<int?>(label: d.name, value: d.id))
                              .toList(),
                          onSelected: (value) => setState(() => _selectedDepartment = '${value ?? 0}'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DesktopAutocompleteField<String>(
                          label: 'Лавозим',
                          hint: 'Лавозимни ёзинг ёки танланг',
                          controller: _positionCtl,
                          items: context.read<AppDataProvider>().availablePositions
                              .map((p) => DesktopAutocompleteItem<String>(
                                    label: p.positionName,
                                    value: p.positionName,
                                    subtitle: p.departmentName,
                                  ))
                              .toList(),
                          onOpen: () {
                            final data = context.read<AppDataProvider>();
                            if (data.availablePositions.isEmpty) {
                              data.loadFullPositions();
                            }
                          },
                          onSelected: (value) {
                            final data = context.read<AppDataProvider>();
                            final match = data.availablePositions
                                .where((p) => p.positionName == value)
                                .firstOrNull;
                            setState(() {
                              _positionCtl.text = value;
                              if (match != null && match.departmentName.isNotEmpty) {
                                _departmentCtl.text = match.departmentName;
                                final dept = data.departments
                                    .where((d) => d.name == match.departmentName)
                                    .firstOrNull;
                                _selectedDepartment = '${dept?.id ?? 0}';
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomButton(
                        text: 'Бекор қилиш',
                        icon: Icons.close,
                        onPressed: widget.onSaved ?? () => _reset(),
                      ),
                      const SizedBox(width: 16),
                      CustomButton(
                        text: _isEditing ? 'Сақлаш' : 'Қўшиш',
                        icon: Icons.save,
                        backgroundColor: AppDesign.primaryBlue,
                        textColor: Colors.white,
                        onPressed: _saving ? () {} : () { _save(); },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
        ),
      ),
    );
  }
}

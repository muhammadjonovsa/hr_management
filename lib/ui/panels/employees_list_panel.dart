import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../../data/dto/employee_dto.dart';
import '../../data/models/employee.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_dialog.dart';
import '../widgets/desktop_text_field.dart';
import '../widgets/custom_button.dart';
import '../core/export_helper.dart';
import 'add_employee_panel.dart';

class EmployeesListPanel extends StatefulWidget {
  const EmployeesListPanel({super.key});

  @override
  State<EmployeesListPanel> createState() => _EmployeesListPanelState();
}

class _EmployeesListPanelState extends State<EmployeesListPanel> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  int _sortColumnIndex = -1;
  bool _sortAscending = true;
  int? _editEmployeeId;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  String _searchQuery = '';

  void _onSearch(String q) {
    setState(() => _searchQuery = q);
  }

  void _exportCsv(BuildContext context) {
    final data = context.read<AppDataProvider>();
    final employees = data.employees.where((e) => e.status == 'active').toList();
    ExportHelper.exportToPdf(
      context,
      'Ходимлар',
      ['ФИО', 'Унвон', 'Бўлим', 'Лавозим', 'Туғилган кун', 'Стаж'],
      employees.map((e) => [
        e.fullName,
        e.rank,
        e.departmentNameStr,
        e.staffPositionNameStr,
        e.birthDate,
        _calcYears(e.hireDate),
      ]).toList(),
    );
  }

  void _toggleSort(int col, bool asc) {
    setState(() {
      _sortColumnIndex = col;
      _sortAscending = asc;
    });
  }

  List<Employee> _sorted(List<Employee> list) {
    if (_sortColumnIndex < 0) return list;
    final sorted = List<Employee>.from(list);
    sorted.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0: cmp = a.fullName.compareTo(b.fullName);
        case 1: cmp = a.rank.compareTo(b.rank);
        case 2: cmp = a.departmentNameStr.compareTo(b.departmentNameStr);
        case 3: cmp = a.staffPositionNameStr.compareTo(b.staffPositionNameStr);
        case 4: cmp = a.birthDate.compareTo(b.birthDate);
        default: cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });
    return sorted;
  }

  Future<void> _deleteEmployee(int id, String name) async {
    final confirmed = await showDesktopConfirmDialog(
      context: context,
      title: 'Ходимни ўчириш',
      message: '$name ни ўчиришни тасдиқлайсизми?',
    );
    if (!mounted) return;
    if (confirmed == true) {
      try {
        await context.read<AppDataProvider>().deleteEmployee(EmployeeDeleteDTO(
          employeeFullName: name,
          retirementReason: 'SABAB_TUFAYLI',
          archive: true,
        ));
        if (!mounted) return;
        context.read<AppDataProvider>().loadAll();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final activeEmployees = data.employees.where((e) => e.status == 'active').toList();
    final employees = _sorted(
      _searchQuery.isEmpty
          ? activeEmployees
          : activeEmployees.where((e) => e.fullName.toLowerCase().contains(_searchQuery.toLowerCase())).toList()
    );

    if (_editEmployeeId != null) {
      final emp = data.employees.where((e) => e.id == _editEmployeeId).firstOrNull;
      if (emp != null) {
        return AddEmployeePanel(editEmployee: emp, onSaved: () {
          setState(() => _editEmployeeId = null);
          data.refreshEmployees();
        });
      }
    }

    return CallbackShortcuts(
      bindings: {
        SingleActivator(LogicalKeyboardKey.keyF, control: true): () => _searchFocusNode.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: Panel(
      title: 'Ходимлар рўйхати',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DesktopTextField(
        hint: 'Қидириш...',
        width: 280,
        controller: _searchController,
        focusNode: _searchFocusNode,
        prefixIcon: Icon(Icons.search, color: AppDesign.textMuted, size: 20),
        fillColor: AppDesign.backgroundLight,
        onChanged: _onSearch,
      ),
          const SizedBox(width: 8),
          CustomButton(
            text: 'Экспорт',
            icon: Icons.download,
            onPressed: () => _exportCsv(context),
          ),
        ],
      ),
        child: DesktopTable(
          columnWidths: const {
            0: FlexColumnWidth(0.5),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(1.2),
            3: FlexColumnWidth(1.2),
            4: FlexColumnWidth(1.2),
            5: FlexColumnWidth(1.2),
            6: FlexColumnWidth(0.7),
            7: FlexColumnWidth(1.2),
          },
          headers: const ['Т/Р', 'ФИО', 'Унвон', 'Бўлим', 'Лавозим', 'Туғилган кун', 'Стаж', ''],
          sortColumnIndex: _sortColumnIndex,
          sortAscending: _sortAscending,
          onSort: _toggleSort,
          rows: employees.asMap().entries.map((entry) {
            final i = entry.key + 1;
            final e = entry.value;
            final years = _calcYears(e.hireDate);
            return [
              DesktopTableCellText('$i'),
              DesktopTableCellText(e.fullName),
              DesktopTableCellText(e.rank),
              DesktopTableCellText(e.departmentNameStr),
              DesktopTableCellText(e.staffPositionNameStr),
              DesktopTableCellText(e.birthDate),
              DesktopTableCellText(years),
              PopupMenuButton<String>(
                tooltip: 'Амаллар',
                icon: const Icon(Icons.more_vert),
                iconSize: 20,
                padding: const EdgeInsets.all(6),
                onSelected: (value) {
                  if (value == 'edit') {
                    setState(() => _editEmployeeId = e.id);
                  } else if (value == 'delete' && e.id != null) {
                    _deleteEmployee(e.id!, e.fullName);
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
      ),
      ),
    );
  }

  String _calcYears(String hireDate) {
    final parts = hireDate.split('.');
    if (parts.length != 3) return '';
    final year = int.tryParse(parts[2]);
    if (year == null) return '';
    final diff = DateTime.now().year - year;
    return '$diff йил';
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/providers/app_data_provider.dart';
import '../../data/dto/pensioner_dto.dart';
import '../../data/dto/employee_dto.dart';
import '../core/design_system.dart';
import '../widgets/panel.dart';
import '../widgets/desktop_table.dart';
import '../widgets/desktop_dialog.dart';

class RemoveEmployeePanel extends StatelessWidget {
  const RemoveEmployeePanel({super.key});

  Future<void> _removeOrArchive(BuildContext context, int employeeId, String name, {bool toArchive = false}) async {
    final action = toArchive ? 'Архивга ўтказиш' : 'Ўчириш';
    final confirmed = await showDesktopConfirmDialog(
      context: context,
      title: action,
      message: '$name ни $action ни тасдиқлайсизми?',
      confirmText: action,
    );
    if (confirmed != true || context.mounted == false) return;
    try {
      final provider = context.read<AppDataProvider>();
      if (toArchive) {
        await provider.createPensioner(
          await _buildPensionerDto(provider, employeeId, name),
        );
      } else {
        await provider.deleteEmployee(EmployeeDeleteDTO(
          employeeFullName: name,
          retirementReason: toArchive ? 'SABAB_TUFAYLI' : 'OZ_XOXISHIGA_KORA',
          archive: toArchive,
        ));
      }
      if (context.mounted) {
        provider.loadAll();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name $action қилинди'), backgroundColor: AppDesign.successGreen),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Хатолик: $e'), backgroundColor: AppDesign.dangerRed),
        );
      }
    }
  }

  Future<PensionerCreateDTO> _buildPensionerDto(AppDataProvider provider, int employeeId, String name) async {
    final emp = provider.employees.where((e) => e.id == employeeId).firstOrNull;
    final now = DateTime.now();
    final date = '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
    return PensionerCreateDTO(
      fullName: name,
      birthDate: emp?.birthDate ?? '',
      retirementDate: date,
      departmentName: emp != null ? provider.departmentNameStr(emp) : '',
      phoneNumber: '',
      retirementReason: 'SABAB_TUFAYLI',
      employeeId: employeeId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final employees = data.employees.where((e) => e.status == 'active').toList();

    return Panel(
      title: 'Ходимни ўчириш',
      child: DesktopTable(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1.5),
            3: FlexColumnWidth(1.2),
            4: FlexColumnWidth(1),
          },
          headers: const ['ФИО', 'Лавозим', 'Бўлим', 'Стаж', ''],
          rows: employees.map((e) {
            final years = _calcYears(e.hireDate);
            return [
              DesktopTableCellText(e.fullName),
              DesktopTableCellText(data.staffPositionNameStr(e)),
              DesktopTableCellText(data.departmentNameStr(e)),
              DesktopTableCellText(years),
              PopupMenuButton<String>(
                tooltip: 'Амаллар',
                icon: const Icon(Icons.more_vert),
                iconSize: 20,
                padding: const EdgeInsets.all(6),
                onSelected: (value) {
                  if (e.id == null) return;
                  if (value == 'archive') {
                    _removeOrArchive(context, e.id!, e.fullName, toArchive: true);
                  } else if (value == 'delete') {
                    _removeOrArchive(context, e.id!, e.fullName);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'archive',
                    child: Text('Архивга ўтказиш'),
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

  String _calcYears(String hireDate) {
    final parts = hireDate.split('.');
    if (parts.length != 3) return '';
    final year = int.tryParse(parts[2]);
    if (year == null) return '';
    final diff = DateTime.now().year - year;
    return '$diff йил';
  }
}

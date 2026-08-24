import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/org/org_tree_controller.dart';
import '../../data/models/department.dart';
import '../../data/models/employee.dart';
import '../../data/models/position.dart';
import '../../data/providers/app_data_provider.dart';
import '../core/design_system.dart';
import '../widgets/classic_org_chart.dart';
import '../widgets/panel.dart';

class StaffChartPanel extends StatefulWidget {
  final int? highlightEmployeeId;
  final ValueChanged<int>? onViewProfile;
  final ValueChanged<int>? onEditEmployee;
  final ValueChanged<int>? onViewDocuments;
  final ValueChanged<int>? onTransferEmployee;
  final ValueChanged<int>? onVacation;
  final ValueChanged<int>? onAwards;
  final ValueChanged<int>? onDisciplinary;
  final ValueChanged<int>? onMedicalHistory;
  final ValueChanged<int>? onDeleteEmployee;

  const StaffChartPanel({
    super.key,
    this.highlightEmployeeId,
    this.onViewProfile,
    this.onEditEmployee,
    this.onViewDocuments,
    this.onTransferEmployee,
    this.onVacation,
    this.onAwards,
    this.onDisciplinary,
    this.onMedicalHistory,
    this.onDeleteEmployee,
  });

  @override
  State<StaffChartPanel> createState() => _StaffChartPanelState();
}

class _StaffChartPanelState extends State<StaffChartPanel> {
  final OrgTreeController _treeController = OrgTreeController();
  final TextEditingController _searchCtl = TextEditingController();
  List<Employee> _searchResults = [];
  bool _showSearch = false;
  int? _highlightEmployeeId;

  List<Employee>? _lastEmployees;
  List<Department>? _lastDepartments;
  List<Position>? _lastPositions;

  @override
  void initState() {
    super.initState();
    _rebuildTree();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rebuildTree();
  }

  @override
  void dispose() {
    _treeController.dispose();
    _searchCtl.dispose();
    super.dispose();
  }

  void _rebuildTree() {
    final data = context.read<AppDataProvider>();
    if (identical(data.employees, _lastEmployees) &&
        identical(data.departments, _lastDepartments) &&
        identical(data.positions, _lastPositions)) {
      return;
    }
    _lastEmployees = data.employees;
    _lastDepartments = data.departments;
    _lastPositions = data.positions;
    _treeController.rebuild(
      employees: data.employees,
      departments: data.departments,
      positions: data.positions,
    );
  }

  void _onSearch(String q) {
    final data = context.read<AppDataProvider>();
    if (q.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearch = false;
      });
      return;
    }
    final ql = q.toLowerCase();
    setState(() {
      _showSearch = true;
      _searchResults = data.employees
          .where((e) =>
              e.status == 'active' && e.fullName.toLowerCase().contains(ql))
          .toList();
    });
  }

  void _selectSearchResult(int employeeId) {
    setState(() {
      _showSearch = false;
      _searchCtl.clear();
      _highlightEmployeeId = employeeId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    _rebuildTree();

    return Panel(
      title: 'Штат тузилмаси',
      trailing: SizedBox(
        width: 280,
        child: TextField(
          controller: _searchCtl,
          decoration: InputDecoration(
            hintText: 'Ходим қидириш...',
            prefixIcon: Icon(Icons.search,
                size: 20, color: AppDesign.textMuted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: AppDesign.backgroundLight,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            isDense: true,
            suffixIcon: _searchCtl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _searchCtl.clear();
                      _onSearch('');
                    },
                  )
                : null,
          ),
          onChanged: _onSearch,
        ),
      ),
      child: Column(
        children: [
          if (_showSearch && _searchResults.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _searchResults.length,
                itemBuilder: (ctx, i) {
                  final e = _searchResults[i];
                  return InkWell(
                    onTap:
                        e.id != null ? () => _selectSearchResult(e.id!) : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppDesign.borderColor.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person,
                              size: 18, color: AppDesign.primaryBlue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.fullName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13)),
                                Text(
                                  '${e.staffPositionNameStr} · ${e.departmentNameStr}',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppDesign.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          if (_showSearch &&
              _searchResults.isEmpty &&
              _searchCtl.text.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Ходим топилмади',
                style: TextStyle(color: AppDesign.textMuted),
              ),
            ),
          Expanded(child: _buildChartArea(data)),
        ],
      ),
    );
  }

  Widget _buildChartArea(AppDataProvider data) {
    if (data.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (data.employees.isEmpty) {
      return Center(
        child: Text(
          'Ходимлар маълумотлари йўқ',
          style: TextStyle(color: AppDesign.textMuted, fontSize: 15),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ClassicOrgChart(
        controller: _treeController,
        highlightEmployeeId:
            widget.highlightEmployeeId ?? _highlightEmployeeId,
        onViewProfile: widget.onViewProfile,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_settings.dart';
import 'panels/dashboard_panel.dart';
import 'panels/documents_panel.dart';
import 'panels/view_document_panel.dart';
import 'panels/employees_list_panel.dart';
import 'panels/add_employee_panel.dart';
import 'panels/vacation_panel.dart';
import 'panels/pensioners_list_panel.dart';
import 'panels/pensioners_add_panel.dart';
import 'panels/staff_chart_panel.dart';
import 'panels/employee_profile_panel.dart';
import 'panels/medical_history_panel.dart';
import 'panels/remove_employee_panel.dart';
import 'panels/disciplinary_list_panel.dart';
import 'panels/disciplinary_add_panel.dart';
import 'panels/disciplinary_remove_panel.dart';
import 'panels/awards_panel.dart';
import 'panels/reports_panel.dart';
import 'panels/settings_panel.dart';
import 'panels/vacancies_panel.dart';
import 'core/design_system.dart';
import 'core/responsive.dart';
import 'widgets/header_banner.dart';
import 'widgets/desktop_dropdown_menu.dart';
import 'widgets/desktop_dialog.dart';
import '../data/dto/employee_dto.dart';
import '../data/providers/app_data_provider.dart';

enum ActivePanel {
  dashboard,
  employeesList,
  addEmployee,
  vacancies,
  documents,
  viewDocument,
  vacation,
  pensionersList,
  pensionersAdd,
  staffChart,
  employeeProfile,
  medicalHistory,
  removeEmployee,
  disciplinaryList,
  disciplinaryAdd,
  disciplinaryRemove,
  awards,
  reports,
  settings,
  placeholder,
}

class MainPresentationScreen extends StatefulWidget {
  const MainPresentationScreen({super.key});

  @override
  State<MainPresentationScreen> createState() => _MainPresentationScreenState();
}

class _MainPresentationScreenState extends State<MainPresentationScreen> {
  ActivePanel _currentPanel = ActivePanel.dashboard;
  int _selectedEmployeeId = 0;
  int? _editEmployeeId;
  int? _viewEmployeeId;

  void _navigateTo(ActivePanel panel) {
    setState(() {
      _currentPanel = panel;
      _editEmployeeId = null;
      _viewEmployeeId = null;
    });
  }

  void _viewEmployeeDocuments(int employeeId) {
    setState(() {
      _selectedEmployeeId = employeeId;
      _currentPanel = ActivePanel.viewDocument;
    });
  }

  void _viewEmployeeProfile(int employeeId) {
    setState(() {
      _viewEmployeeId = employeeId;
      _editEmployeeId = null;
      _currentPanel = ActivePanel.employeeProfile;
    });
  }

  void _editEmployee(int employeeId) {
    setState(() {
      _editEmployeeId = employeeId;
      _viewEmployeeId = null;
      _currentPanel = ActivePanel.addEmployee;
    });
  }

  bool _isInXodimlarGroup(ActivePanel p) =>
      p == ActivePanel.employeesList ||
      p == ActivePanel.addEmployee ||
      p == ActivePanel.removeEmployee ||
      p == ActivePanel.documents;

  bool _isInNafaqaGroup(ActivePanel p) =>
      p == ActivePanel.pensionersList ||
      p == ActivePanel.pensionersAdd;

  bool _isInIntizomiyGroup(ActivePanel p) =>
      p == ActivePanel.disciplinaryList ||
      p == ActivePanel.disciplinaryAdd ||
      p == ActivePanel.disciplinaryRemove;

  @override
  Widget build(BuildContext context) {
    final loadError = context.watch<AppDataProvider>().loadError;
    return Scaffold(
      backgroundColor: AppDesign.backgroundLight,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              const HeaderBanner(),
              Positioned(
                top: 16,
                left: 16,
                child: _NavIconButton(
                  icon: Icons.logout,
                  isSelected: false,
                  color: AppDesign.dangerRed,
                  onTap: () async {
                    final provider = context.read<AppDataProvider>();
                    final confirmed = await showDesktopConfirmDialog(
                      context: context,
                      title: S.t('Тизимдан чиқиш'),
                      message: S.t('Ҳақиқатан ҳам тизимдан чиқмоқчимисиз?'),
                      confirmText: S.t('Chiqish'),
                    );
                    if (confirmed == true && mounted) {
                      provider.logout();
                    }
                  },
                ),
              ),
            ],
          ),
          _buildTopNavigationBar(),
          if (loadError != null) _buildErrorBanner(loadError),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: Responsive.contentPadding(context),
                child: SizedBox(
                  width: Responsive.maxContentWidth(context),
                  child: _buildRightContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNavigationBar() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: AppDesign.navButtonSpacing,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _NavIconButton(
            icon: Icons.home,
            isSelected: _currentPanel == ActivePanel.dashboard,
            onTap: () => _navigateTo(ActivePanel.dashboard),
          ),
          _NavButtonWithDropdown(
            title: S.t('Ходимлар'),
            isSelected: _isInXodimlarGroup(_currentPanel),
            items: [
              DesktopDropdownItem(
                title: S.t('Рўйхат'),
                onTap: () => _navigateTo(ActivePanel.employeesList),
              ),
              DesktopDropdownItem(
                title: S.t('Ходим қўшиш'),
                onTap: () => _navigateTo(ActivePanel.addEmployee),
              ),
              DesktopDropdownItem(
                title: S.t('Вакансия'),
                onTap: () => _navigateTo(ActivePanel.vacancies),
              ),
              DesktopDropdownItem(
                title: S.t('Ходимни ўчириш'),
                onTap: () => _navigateTo(ActivePanel.removeEmployee),
              ),
              DesktopDropdownItem(
                title: S.t('Ҳужжатлар'),
                onTap: () => _navigateTo(ActivePanel.documents),
              ),
            ],
          ),
          _NavButton(
            title: S.t('Меҳнат таътили'),
            isSelected: _currentPanel == ActivePanel.vacation,
            onTap: () => _navigateTo(ActivePanel.vacation),
          ),
          _NavButtonWithDropdown(
            title: S.t('Нафақа'),
            isSelected: _isInNafaqaGroup(_currentPanel),
            items: [
              DesktopDropdownItem(
                title: S.t('Рўйхат'),
                onTap: () => _navigateTo(ActivePanel.pensionersList),
              ),
              DesktopDropdownItem(
                title: S.t('Қўшиш'),
                onTap: () => _navigateTo(ActivePanel.pensionersAdd),
              ),
            ],
          ),
          _NavButton(
            title: S.t('Штат'),
            isSelected: _currentPanel == ActivePanel.staffChart,
            onTap: () => _navigateTo(ActivePanel.staffChart),
          ),
          _NavButton(
            title: S.t('Касаллик тарихи'),
            isSelected: _currentPanel == ActivePanel.medicalHistory,
            onTap: () => _navigateTo(ActivePanel.medicalHistory),
          ),
          _NavButton(
            title: S.t('Мукофот'),
            isSelected: _currentPanel == ActivePanel.awards,
            onTap: () => _navigateTo(ActivePanel.awards),
          ),
          _NavButton(
            title: S.t('Ҳисобот'),
            isSelected: _currentPanel == ActivePanel.reports,
            onTap: () => _navigateTo(ActivePanel.reports),
          ),
          _NavButtonWithDropdown(
            title: S.t('Интизомий жазо'),
            isSelected: _isInIntizomiyGroup(_currentPanel),
            items: [
              DesktopDropdownItem(
                title: S.t('Рўйхат'),
                onTap: () => _navigateTo(ActivePanel.disciplinaryList),
              ),
              DesktopDropdownItem(
                title: S.t('Қўшиш'),
                onTap: () => _navigateTo(ActivePanel.disciplinaryAdd),
              ),
              DesktopDropdownItem(
                title: S.t('Ечиш'),
                onTap: () => _navigateTo(ActivePanel.disciplinaryRemove),
              ),
            ],
          ),
          _NavIconButton(
            icon: Icons.settings_outlined,
            isSelected: _currentPanel == ActivePanel.settings,
            onTap: () => _navigateTo(ActivePanel.settings),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String error) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppDesign.dangerRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppDesign.dangerRed.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppDesign.dangerRed, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error,
              style: TextStyle(color: AppDesign.dangerRed, fontSize: 13),
            ),
          ),
          InkWell(
            onTap: () => context.read<AppDataProvider>().clearLoadError(),
            child: Icon(Icons.close, color: AppDesign.dangerRed, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildRightContent() {
    switch (_currentPanel) {
      case ActivePanel.dashboard:
        return const DashboardPanel();
      case ActivePanel.employeesList:
        return const EmployeesListPanel();
      case ActivePanel.addEmployee:
        final editEmp = _editEmployeeId != null
            ? context.read<AppDataProvider>().employees.where((e) => e.id == _editEmployeeId).firstOrNull
            : null;
        return AddEmployeePanel(
          editEmployee: editEmp,
          onSaved: () => _navigateTo(ActivePanel.staffChart),
        );
      case ActivePanel.vacancies:
        return const VacanciesPanel();
      case ActivePanel.documents:
        return DocumentsPanel(
          onViewDocument: _viewEmployeeDocuments,
        );
      case ActivePanel.viewDocument:
        return ViewDocumentPanel(
          onBack: () => _navigateTo(ActivePanel.documents),
          employeeId: _selectedEmployeeId,
        );
      case ActivePanel.vacation:
        return const VacationPanel();
      case ActivePanel.pensionersList:
        return const PensionersListPanel();
      case ActivePanel.pensionersAdd:
        return const PensionersAddPanel();
      case ActivePanel.staffChart:
        return StaffChartPanel(
          onViewProfile: _viewEmployeeProfile,
          onEditEmployee: _editEmployee,
          onViewDocuments: _viewEmployeeDocuments,
          onTransferEmployee: (id) => _editEmployee(id),
          onVacation: (id) => _navigateTo(ActivePanel.vacation),
          onAwards: (id) => _navigateTo(ActivePanel.awards),
          onDisciplinary: (id) => _navigateTo(ActivePanel.disciplinaryList),
          onMedicalHistory: (id) => _navigateTo(ActivePanel.medicalHistory),
          onDeleteEmployee: (id) async {
            final navCtx = context;
            final emp = navCtx.read<AppDataProvider>().employees.where((e) => e.id == id).firstOrNull;
            if (emp == null) return;
            final confirmed = await showDesktopConfirmDialog(context: navCtx, title: S.t('Ўчириш'), message: S.t('Ходимни ўчиришни тасдиқлайсизми?'));
            if (!navCtx.mounted) return;
            if (confirmed == true) {
              try {
                await navCtx.read<AppDataProvider>().deleteEmployee(EmployeeDeleteDTO(
                  employeeFullName: emp.fullName,
                  retirementReason: 'SABAB_TUFAYLI',
                  archive: true,
                ));
                if (!navCtx.mounted) return;
                navCtx.read<AppDataProvider>().loadAll();
              } catch (e) {
                if (navCtx.mounted) {
                  ScaffoldMessenger.of(navCtx).showSnackBar(
                    SnackBar(content: Text(S.f('Хатолик: {0}', [e])), backgroundColor: AppDesign.dangerRed),
                  );
                }
              }
            }
          },
        );
      case ActivePanel.employeeProfile:
        return EmployeeProfilePanel(
          employeeId: _viewEmployeeId ?? 0,
          onBack: () => _navigateTo(ActivePanel.staffChart),
          onEdit: _viewEmployeeId != null ? () => _editEmployee(_viewEmployeeId!) : null,
          onVacation: () => _navigateTo(ActivePanel.vacation),
          onAwards: () => _navigateTo(ActivePanel.awards),
          onDisciplinary: () => _navigateTo(ActivePanel.disciplinaryList),
          onMedicalHistory: () => _navigateTo(ActivePanel.medicalHistory),
        );
      case ActivePanel.medicalHistory:
        return const MedicalHistoryPanel();
      case ActivePanel.removeEmployee:
        return const RemoveEmployeePanel();
      case ActivePanel.disciplinaryList:
        return const DisciplinaryListPanel();
      case ActivePanel.disciplinaryAdd:
        return const DisciplinaryAddPanel();
      case ActivePanel.disciplinaryRemove:
        return const DisciplinaryRemovePanel();
      case ActivePanel.awards:
        return const AwardsPanel();
      case ActivePanel.reports:
        return const ReportsPanel();
      case ActivePanel.settings:
        return const SettingsPanel();
      case ActivePanel.placeholder:
        return const Center(child: Text("Hozircha bo'sh...", style: TextStyle(fontSize: 20, color: Colors.grey)));
    }
  }
}

class _NavIconButton extends StatefulWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _NavIconButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  State<_NavIconButton> createState() => _NavIconButtonState();
}

class _NavIconButtonState extends State<_NavIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppDesign.primaryBlue;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: AppDesign.navButtonVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(
              color: widget.isSelected ? color : AppDesign.borderColor,
              width: widget.isSelected ? 1.5 : 1,
            ),
            boxShadow: _isHovered ? AppDesign.buttonHoverShadow : AppDesign.buttonShadow,
          ),
          child: Icon(
            widget.icon,
            color: color,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDesign.navButtonHorizontalPadding,
            vertical: AppDesign.navButtonVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(
              color: widget.isSelected ? AppDesign.primaryBlue : AppDesign.borderColor,
              width: widget.isSelected ? 1.5 : 1,
            ),
            boxShadow: _isHovered ? AppDesign.buttonHoverShadow : AppDesign.buttonShadow,
          ),
          child: Text(
            widget.title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppDesign.primaryBlue,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButtonWithDropdown extends StatelessWidget {
  final String title;
  final bool isSelected;
  final List<DesktopDropdownItem> items;

  const _NavButtonWithDropdown({
    required this.title,
    required this.isSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return DesktopDropdownMenu(
      isSelected: isSelected,
      items: items,
      button: _DropdownNavButton(title: title, isSelected: isSelected),
    );
  }
}

class _DropdownNavButton extends StatefulWidget {
  final String title;
  final bool isSelected;

  const _DropdownNavButton({required this.title, required this.isSelected});

  @override
  State<_DropdownNavButton> createState() => _DropdownNavButtonState();
}

class _DropdownNavButtonState extends State<_DropdownNavButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesign.navButtonHorizontalPadding,
          vertical: AppDesign.navButtonVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppDesign.borderRadiusButton,
          border: Border.all(
            color: widget.isSelected ? AppDesign.primaryBlue : AppDesign.borderColor,
            width: widget.isSelected ? 1.5 : 1,
          ),
          boxShadow: _isHovered ? AppDesign.buttonHoverShadow : AppDesign.buttonShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppDesign.primaryBlue,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: AppDesign.primaryBlue, size: 22),
          ],
        ),
      ),
    );
  }
}

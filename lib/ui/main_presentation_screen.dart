import 'package:flutter/material.dart';

import 'panels/dashboard_panel.dart';
import 'panels/documents_panel.dart';
import 'panels/view_document_panel.dart';
import 'panels/employees_list_panel.dart';
import 'panels/add_employee_panel.dart';
import 'panels/vacation_panel.dart';
import 'panels/pensioners_list_panel.dart';
import 'panels/pensioners_add_panel.dart';
import 'panels/staff_chart_panel.dart';
import 'panels/medical_history_panel.dart';
import 'panels/remove_employee_panel.dart';
import 'panels/disciplinary_list_panel.dart';
import 'panels/disciplinary_add_panel.dart';
import 'panels/disciplinary_remove_panel.dart';
import 'panels/awards_panel.dart';

enum ActivePanel {
  dashboard,
  employeesList,
  addEmployee,
  documents,
  viewDocument,
  vacation,
  pensionersList,
  pensionersAdd,
  staffChart,
  medicalHistory,
  removeEmployee,
  disciplinaryList,
  disciplinaryAdd,
  disciplinaryRemove,
  awards,
  placeholder,
}

class MainPresentationScreen extends StatefulWidget {
  const MainPresentationScreen({super.key});

  @override
  State<MainPresentationScreen> createState() => _MainPresentationScreenState();
}

class _MainPresentationScreenState extends State<MainPresentationScreen> {
  ActivePanel _currentPanel = ActivePanel.dashboard;

  void _navigateTo(ActivePanel panel) {
    setState(() {
      _currentPanel = panel;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // TOP BANNER
          _buildTopBanner(),

          // TOP NAVIGATION BAR
          _buildTopNavigationBar(),

          // MAIN CONTENT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildRightContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBanner() {
    return GestureDetector(
      onTap: () => _navigateTo(ActivePanel.dashboard),
      child: Container(
        height: 260,
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Image.asset(
          'assets/banner.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFECA322), Color(0xFFD63124), Color(0xFF1995AD)],
                  stops: [0.2, 0.5, 0.9],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: AbstractShapesPainter()),
                  ),
                  const Center(
                    child: Icon(Icons.people_alt, size: 100, color: Colors.white54),
                  ),
                  const Positioned(
                    bottom: 10,
                    right: 20,
                    child: Text(
                      'Banner rasmini "assets/banner.png" ga joylang',
                      style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopNavigationBar() {
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildNavButtonWithMenu(
            'Ходимлар',
            isSelected: _currentPanel == ActivePanel.employeesList || _currentPanel == ActivePanel.addEmployee || _currentPanel == ActivePanel.removeEmployee || _currentPanel == ActivePanel.documents || _currentPanel == ActivePanel.viewDocument,
            items: [
              _MenuEntry('Рўйхат', ActivePanel.employeesList),
              _MenuEntry('Ходим қўшиш', ActivePanel.addEmployee),
              _MenuEntry('Ходимни ўчириш', ActivePanel.removeEmployee),
              _MenuEntry('Ҳужжатлар', ActivePanel.documents),
            ],
          ),
          _buildNavButton(
            'Ўқиш',
            isSelected: _currentPanel == ActivePanel.placeholder,
            onTap: () => _navigateTo(ActivePanel.placeholder),
          ),
          _buildNavButton(
            'Меҳнат таътили',
            isSelected: _currentPanel == ActivePanel.vacation,
            onTap: () => _navigateTo(ActivePanel.vacation),
          ),
          _buildNavButtonWithMenu(
            'Нафақа',
            isSelected: _currentPanel == ActivePanel.pensionersList || _currentPanel == ActivePanel.pensionersAdd,
            items: [
              _MenuEntry('Рўйхат', ActivePanel.pensionersList),
              _MenuEntry('Қўшиш', ActivePanel.pensionersAdd),
            ],
          ),
          _buildNavButton(
            'Штат',
            isSelected: _currentPanel == ActivePanel.staffChart,
            onTap: () => _navigateTo(ActivePanel.staffChart),
          ),
          _buildNavButton(
            'Касаллик тарихи',
            isSelected: _currentPanel == ActivePanel.medicalHistory,
            onTap: () => _navigateTo(ActivePanel.medicalHistory),
          ),
          _buildNavButton(
            'Мукофот',
            isSelected: _currentPanel == ActivePanel.awards,
            onTap: () => _navigateTo(ActivePanel.awards),
          ),
          _buildNavButtonWithMenu(
            'Интизомий жазо',
            isSelected: _currentPanel == ActivePanel.disciplinaryList ||
                _currentPanel == ActivePanel.disciplinaryAdd ||
                _currentPanel == ActivePanel.disciplinaryRemove,
            items: [
              _MenuEntry('Рўйхат', ActivePanel.disciplinaryList),
              _MenuEntry('Қўшиш', ActivePanel.disciplinaryAdd),
              _MenuEntry('Ечиш', ActivePanel.disciplinaryRemove),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton(String title, {bool isSelected = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: isSelected ? Border.all(color: const Color(0xFF0F4A96), width: 1.5) : Border.all(color: Colors.transparent, width: 1.5),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F4A96), // Dark blue from the image
          ),
        ),
      ),
    );
  }

  Widget _buildNavButtonWithMenu(String title, {bool isSelected = false, required List<_MenuEntry> items}) {
    return PopupMenuButton<_MenuEntry>(
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onSelected: (entry) => _navigateTo(entry.panel),
      itemBuilder: (BuildContext context) {
        return items.map((entry) {
          return PopupMenuItem<_MenuEntry>(
            value: entry,
            child: Text(
              entry.title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: isSelected ? Border.all(color: const Color(0xFF0F4A96), width: 1.5) : Border.all(color: Colors.transparent, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F4A96),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: Color(0xFF0F4A96), size: 20),
          ],
        ),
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
        return const AddEmployeePanel();
      case ActivePanel.documents:
        return DocumentsPanel(
          onViewDocument: () => _navigateTo(ActivePanel.viewDocument),
        );
      case ActivePanel.viewDocument:
        return ViewDocumentPanel(
          onBack: () => _navigateTo(ActivePanel.documents),
        );
      case ActivePanel.vacation:
        return const VacationPanel();
      case ActivePanel.pensionersList:
        return const PensionersListPanel();
      case ActivePanel.pensionersAdd:
        return const PensionersAddPanel();
      case ActivePanel.staffChart:
        return const StaffChartPanel();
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
      case ActivePanel.placeholder:
        return const Center(child: Text("Hozircha bo'sh...", style: TextStyle(fontSize: 20, color: Colors.grey)));
    }
  }
}

class _MenuEntry {
  final String title;
  final ActivePanel panel;
  _MenuEntry(this.title, this.panel);
}

// A simple custom painter to draw some abstract shapes resembling the banner design
class AbstractShapesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    paint.color = Colors.white.withOpacity(0.1);
    var path = Path();
    path.moveTo(0, size.height * 0.5);
    path.lineTo(size.width * 0.3, size.height * 0.5);
    path.lineTo(size.width * 0.4, size.height * 0.2);
    path.lineTo(size.width, size.height * 0.2);
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    canvas.drawPath(path, paint);

    paint.color = Colors.black.withOpacity(0.1);
    var path2 = Path();
    path2.moveTo(size.width * 0.2, size.height);
    path2.lineTo(size.width * 0.3, size.height * 0.6);
    path2.lineTo(size.width * 0.6, size.height * 0.6);
    path2.lineTo(size.width * 0.7, size.height);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

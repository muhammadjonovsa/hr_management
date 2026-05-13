import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';
import 'pages/employees_page.dart';
import 'pages/add_employee_page.dart';

enum AppPage {
  dashboard('Асосий ойна'),
  employees('Ходимлар рўйхати'),
  addEmployee('Янги ходим қўшиш');

  const AppPage(this.title);
  final String title;
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppPage _page = AppPage.dashboard;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: Row(
        children: [
          Container(
            width: 260,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                right: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'HR Management',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Texnik topshiriq (PPTX) bo‘yicha desktop UI',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.black.withValues(alpha: 0.55),
                          ),
                    ),
                    const SizedBox(height: 16),
                    _NavItem(
                      title: AppPage.dashboard.title,
                      selected: _page == AppPage.dashboard,
                      icon: Icons.dashboard_outlined,
                      onTap: () => setState(() => _page = AppPage.dashboard),
                    ),
                    _NavItem(
                      title: AppPage.employees.title,
                      selected: _page == AppPage.employees,
                      icon: Icons.people_alt_outlined,
                      onTap: () => setState(() => _page = AppPage.employees),
                    ),
                    _NavItem(
                      title: AppPage.addEmployee.title,
                      selected: _page == AppPage.addEmployee,
                      icon: Icons.person_add_alt_1_outlined,
                      onTap: () => setState(() => _page = AppPage.addEmployee),
                    ),
                    const Spacer(),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.logout),
                      label: const Text('Chiqish'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                _TopBar(
                  title: _page.title,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: _PageBody(page: _page),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});
  final AppPage page;

  @override
  Widget build(BuildContext context) {
    return switch (page) {
      AppPage.dashboard => const DashboardPage(),
      AppPage.employees => const EmployeesPage(),
      AppPage.addEmployee => const AddEmployeePage(),
    };
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const Spacer(),
          SizedBox(
            width: 320,
            child: TextField(
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Qidiruv…',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.title,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? cs.primary.withValues(alpha: 0.10) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, color: selected ? cs.primary : null),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected ? cs.primary : null,
                    ),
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


import 'package:flutter/material.dart';
import '../core/design_system.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final List<String> headers;
  final List<List<Widget>> rows;
  final Map<int, TableColumnWidth> columnWidths;
  final bool hideHeaders;

  const DashboardCard({
    super.key,
    required this.title,
    required this.headers,
    required this.rows,
    required this.columnWidths,
    this.hideHeaders = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDesign.borderRadiusCard,
        border: Border.all(color: AppDesign.borderColor, width: 1),
        boxShadow: AppDesign.cardShadow,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              title,
              style: AppDesign.sectionTitleStyle,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          FractionallySizedBox(
            widthFactor: 0.5,
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                  AppDesign.primaryBlue.withValues(alpha: 0.0),
                  AppDesign.primaryBlue.withValues(alpha: 0.4),
                  AppDesign.primaryBlue.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                columnWidths: columnWidths,
                border: TableBorder(
                  horizontalInside: BorderSide(
                    color: AppDesign.primaryBlue.withValues(alpha: 0.08),
                    width: 1,
                  ),
                ),
                children: [
                  if (!hideHeaders && headers.isNotEmpty)
                    TableRow(
                      decoration: BoxDecoration(
                        color: AppDesign.tableHeaderBg,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      children: headers.map((h) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          child: Text(
                            h,
                            textAlign: TextAlign.center,
                            style: AppDesign.tableHeaderStyle,
                          ),
                        );
                      }).toList(),
                    ),
                  ...rows.asMap().entries.map((entry) {
                    final index = entry.key;
                    final rowWidgets = entry.value;
                    return TableRow(
                      decoration: BoxDecoration(
                        color: index.isEven
                            ? AppDesign.rowAltColor
                            : Colors.white,
                      ),
                      children: rowWidgets.map((cellWidget) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                          child: cellWidget,
                        );
                      }).toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

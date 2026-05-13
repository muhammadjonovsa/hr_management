import 'package:flutter/material.dart';
import '../core/design_system.dart';

class ModernTable extends StatefulWidget {
  final List<String> headers;
  final List<List<Widget>> rows;
  final Map<int, TableColumnWidth>? columnWidths;

  const ModernTable({
    super.key,
    required this.headers,
    required this.rows,
    this.columnWidths,
  });

  @override
  State<ModernTable> createState() => _ModernTableState();
}

class _ModernTableState extends State<ModernTable> {
  int? _hoveredRowIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width * 0.7, // minimum width to prevent cramping
        ),
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: widget.columnWidths,
          children: [
            // Header Row
            if (widget.headers.isNotEmpty)
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFF0F4A96), width: 1.5)),
                ),
                children: widget.headers.map((h) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0, top: 12.0),
                    child: Text(
                      h,
                      textAlign: TextAlign.center,
                      style: AppDesign.tableHeaderStyle,
                    ),
                  );
                }).toList(),
              ),
            // Data Rows
            ...widget.rows.asMap().entries.map((entry) {
              final index = entry.key;
              final rowWidgets = entry.value;
              final isHovered = _hoveredRowIndex == index;

              return TableRow(
                decoration: BoxDecoration(
                  color: isHovered ? AppDesign.primaryBlue.withOpacity(0.05) : Colors.transparent,
                  border: Border(bottom: BorderSide(color: AppDesign.primaryBlue.withOpacity(0.1), width: 1)),
                ),
                children: rowWidgets.map((cellWidget) {
                  return MouseRegion(
                    onEnter: (_) => setState(() => _hoveredRowIndex = index),
                    onExit: (_) => setState(() => _hoveredRowIndex = null),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
                      child: cellWidget,
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class ModernTableCellText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const ModernTableCellText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: style ?? AppDesign.tableDataStyle,
    );
  }
}

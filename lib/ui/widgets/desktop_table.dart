import 'package:flutter/material.dart';
import '../core/design_system.dart';

class DesktopTable extends StatefulWidget {
  final List<String> headers;
  final List<List<Widget>> rows;
  final Map<int, TableColumnWidth>? columnWidths;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function(int column, bool ascending)? onSort;

  const DesktopTable({
    super.key,
    required this.headers,
    required this.rows,
    this.columnWidths,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.onSort,
  });

  @override
  State<DesktopTable> createState() => _DesktopTableState();
}

class _DesktopTableState extends State<DesktopTable> {
  int? _hoveredRowIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: (MediaQuery.of(context).size.width * 0.7).clamp(400, 1200),
          ),
          child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: widget.columnWidths,
          border: TableBorder(
            horizontalInside: BorderSide(
              color: AppDesign.primaryBlue.withValues(alpha: 0.10),
              width: 1,
            ),
          ),
          children: [
            if (widget.headers.isNotEmpty)
              TableRow(
                decoration: BoxDecoration(
                  color: AppDesign.tableHeaderBg,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                children: widget.headers.asMap().entries.map((entry) {
                  final colIndex = entry.key;
                  final header = entry.value;
                  final isSorted = widget.sortColumnIndex == colIndex;
                  final isSortable = widget.onSort != null;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    child: GestureDetector(
                      onTap: isSortable
                          ? () {
                              final asc = isSorted ? !widget.sortAscending : true;
                              widget.onSort!(colIndex, asc);
                            }
                          : null,
                      child: MouseRegion(
                        cursor: isSortable ? SystemMouseCursors.click : SystemMouseCursors.basic,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                header,
                                textAlign: TextAlign.center,
                                style: AppDesign.tableHeaderStyle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isSortable)
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Icon(
                                  isSorted
                                      ? (widget.sortAscending
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward)
                                      : Icons.unfold_more,
                                  size: 14,
                                  color: isSorted
                                      ? AppDesign.primaryBlue
                                      : AppDesign.primaryBlue.withValues(alpha: 0.3),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ...widget.rows.asMap().entries.map((entry) {
              final index = entry.key;
              final rowWidgets = entry.value;
              final isHovered = _hoveredRowIndex == index;
              final isLastRow = index == widget.rows.length - 1;

              return TableRow(
                decoration: BoxDecoration(
                  color: isHovered
                      ? AppDesign.hoverColor
                      : (index.isEven
                          ? AppDesign.rowAltColor
                          : Colors.white),
                  borderRadius: isLastRow
                      ? const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        )
                      : null,
                ),
                children: rowWidgets.map((cellWidget) {
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    onEnter: (_) => setState(() => _hoveredRowIndex = index),
                    onExit: (_) => setState(() => _hoveredRowIndex = null),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                      child: cellWidget,
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    ),
  );
  }
}

class DesktopTableCellText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const DesktopTableCellText(this.text, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: style ?? AppDesign.tableDataStyle,
    );
  }
}

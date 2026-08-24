import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/org/org_tree.dart';
import '../../core/org/org_tree_controller.dart';
import '../core/design_system.dart';

const double _kRankW = 220;
const double _kRankH = 40;
const double _kEmpW = 180;
const double _kEmpH = 46;
const double _kHGap = 20;
const double _kVGap1 = 26;
const double _kVGap2 = 34;
const double _kPadding = 32;

class _Level {
  final OrgTreeNode node;
  final List<OrgTreeNode> employees;
  _Level(this.node, this.employees);
}

class ClassicOrgChart extends StatefulWidget {
  final OrgTreeController controller;
  final int? highlightEmployeeId;
  final ValueChanged<int>? onViewProfile;

  const ClassicOrgChart({
    super.key,
    required this.controller,
    this.highlightEmployeeId,
    this.onViewProfile,
  });

  @override
  State<ClassicOrgChart> createState() => _ClassicOrgChartState();
}

class _ClassicOrgChartState extends State<ClassicOrgChart> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant ClassicOrgChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChanged);
      widget.controller.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final root = widget.controller.root;
    if (root == null) {
      return const Center(child: Text('Маълумот йўқ'));
    }

    final levels = <_Level>[];
    OrgTreeNode? node = root;
    while (node != null) {
      final emps = node.children.where((c) => c.isEmployee).toList();
      levels.add(_Level(node, emps));
      node = node.children.where((c) => !c.isEmployee).firstOrNull;
    }

    var canvasW = 0.0;
    for (final l in levels) {
      final rowW = l.employees.isNotEmpty
          ? l.employees.length * _kEmpW + (l.employees.length - 1) * _kHGap
          : 0.0;
      canvasW = math.max(canvasW, math.max(_kRankW, rowW));
    }
    canvasW += _kPadding * 2;
    final cx = canvasW / 2;

    var y = _kPadding;
    final rankRects = <Rect>[];
    final empRects = <List<Rect>>[];
    for (final l in levels) {
      rankRects.add(Rect.fromLTWH(cx - _kRankW / 2, y, _kRankW, _kRankH));
      final rowW = l.employees.isNotEmpty
          ? l.employees.length * _kEmpW + (l.employees.length - 1) * _kHGap
          : 0.0;
      final empTop = y + _kRankH + _kVGap1;
      final row = <Rect>[];
      if (l.employees.isNotEmpty) {
        var ex = cx - rowW / 2;
        for (var i = 0; i < l.employees.length; i++) {
          row.add(Rect.fromLTWH(ex, empTop, _kEmpW, _kEmpH));
          ex += _kEmpW + _kHGap;
        }
      }
      empRects.add(row);
      y = l.employees.isNotEmpty ? empTop + _kEmpH + _kVGap2 : y + _kRankH + _kVGap2;
    }
    final canvasH = y;

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: canvasW,
          height: canvasH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ClassicChartPainter(cx: cx, rankRects: rankRects, empRects: empRects),
                ),
              ),
              for (var i = 0; i < levels.length; i++) ...[
                _buildRankBox(levels[i], rankRects[i]),
                for (var j = 0; j < levels[i].employees.length; j++)
                  _buildEmpBox(
                    levels[i].employees[j],
                    empRects[i][j],
                    rankLabel: levels[i].node.label,
                    index: j + 1,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankBox(_Level level, Rect rect) {
    final node = level.node;
    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: Container(
        decoration: BoxDecoration(
          color: AppDesign.primaryBlue,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          child: Text(
            node.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmpBox(OrgTreeNode node, Rect rect,
      {required String rankLabel, required int index}) {
    final isHighlighted =
        node.employeeId != null && node.employeeId == widget.highlightEmployeeId;
    final showRanked = rankLabel != 'Унвони йўқ';
    final mainText = showRanked ? '$rankLabel $index' : node.label;
    final subText = showRanked ? node.label : node.subtitle;
    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: node.employeeId != null && widget.onViewProfile != null
              ? () => widget.onViewProfile!(node.employeeId!)
              : null,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isHighlighted
                    ? AppDesign.successGreen
                    : AppDesign.primaryBlue.withValues(alpha: 0.4),
                width: isHighlighted ? 2.5 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mainText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppDesign.textDark,
                  ),
                ),
                if (subText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppDesign.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ClassicChartPainter extends CustomPainter {
  final double cx;
  final List<Rect> rankRects;
  final List<List<Rect>> empRects;

  const _ClassicChartPainter({
    required this.cx,
    required this.rankRects,
    required this.empRects,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A90D9).withValues(alpha: 0.4)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < rankRects.length; i++) {
      final rank = rankRects[i];
      if (i + 1 < rankRects.length) {
        final next = rankRects[i + 1];
        canvas.drawLine(Offset(cx, rank.bottom), Offset(cx, next.top), paint);
      }
      final emps = empRects[i];
      if (emps.isEmpty) continue;
      final midY = emps.first.top - 10;
      canvas.drawLine(Offset(cx, rank.bottom), Offset(cx, midY), paint);
      canvas.drawLine(
        Offset(emps.first.center.dx, midY),
        Offset(emps.last.center.dx, midY),
        paint,
      );
      for (final e in emps) {
        canvas.drawLine(Offset(e.center.dx, midY), Offset(e.center.dx, e.top), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ClassicChartPainter oldDelegate) =>
      oldDelegate.cx != cx ||
      oldDelegate.rankRects != rankRects ||
      oldDelegate.empRects != empRects;
}

import 'package:flutter/material.dart';

import 'org_tree.dart';

/// Draws animated elbow connectors between every visible parent and child.
///
/// Each connector is a "path" from the parent's bottom-center down to a mid
/// line, horizontally to the child's center, then down to the child's top.
/// Edges are revealed in a staggered sweep driven by [progress], with a small
/// dot riding the reveal head so the tree visibly draws itself in.
class OrgTreeConnectorPainter extends CustomPainter {
  final Map<int, OrgRect> rects;
  final List<OrgTreeEdge> edges;
  final double progress;

  const OrgTreeConnectorPainter({
    required this.rects,
    required this.edges,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF4A90D9).withValues(alpha: 0.32)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = const Color(0xFF4A90D9).withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < edges.length; i++) {
      final parent = rects[edges[i].from];
      final child = rects[edges[i].to];
      if (parent == null || child == null) continue;

      final pBottom = Offset(parent.centerX, parent.bottom);
      final cTop = Offset(child.centerX, child.top);
      final midY = parent.bottom + kOrgVSpacing * 0.5;

      final path = Path()
        ..moveTo(pBottom.dx, pBottom.dy)
        ..lineTo(pBottom.dx, midY)
        ..lineTo(cTop.dx, midY)
        ..lineTo(cTop.dx, cTop.dy);

      final local =
          ((progress * (edges.length + 1)) - (i + 1)).clamp(0.0, 1.0);
      if (local <= 0) continue;

      final metrics = path.computeMetrics().first;
      final drawn = metrics.length * local;
      canvas.drawPath(metrics.extractPath(0, drawn), linePaint);

      if (local < 1) {
        final head = metrics.getTangentForOffset(drawn)?.position;
        if (head != null) {
          canvas.drawCircle(head, 2.5, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant OrgTreeConnectorPainter oldDelegate) =>
      oldDelegate.rects != rects ||
      oldDelegate.edges != edges ||
      oldDelegate.progress != progress;
}

 import 'dart:ui' show Color;

import '../../data/models/employee.dart';

const double kOrgNodeWidth = 236;
const double kOrgNodeHeight = 62;
const double kOrgHeaderHeight = 26;
const double kOrgHSpacing = 44;
const double kOrgVSpacing = 56;
const double kOrgPadding = 48;

/// Horizontal gap between a node and the child rows hanging on its sides.
const double kOrgSideGap = 40;

const List<Color> kOrgDepthColors = [
  Color(0xFF0D47A1),
  Color(0xFF1565C0),
  Color(0xFF1976D2),
  Color(0xFF42A5F5),
  Color(0xFF78909C),
];

Color orgDepthColor(int depth) =>
    kOrgDepthColors[depth.clamp(0, kOrgDepthColors.length - 1)];

/// A single node in the organization tree. Positions are computed by the
/// layout algorithm, never hardcoded.
class OrgTreeNode {
  final int nodeId;
  final int? employeeId;
  final String label;
  final String subtitle;
  final Employee? employee;
  final List<OrgTreeNode> children;

  int? parentNodeId;
  int depth;

  /// Whether this node's children are currently shown.
  bool isExpanded;

  /// Layout cache. Assigned by [OrgTreeLayout], never hardcoded.
  double subtreeW;
  double x;
  double y;

  OrgTreeNode({
    required this.nodeId,
    this.employeeId,
    required this.label,
    this.subtitle = '',
    this.employee,
    List<OrgTreeNode>? children,
    this.parentNodeId,
    this.depth = 0,
    this.isExpanded = true,
  })  : children = children ?? [],
        subtreeW = 0,
        x = 0,
        y = 0;

  double get w => kOrgNodeWidth;
  double get h => kOrgNodeHeight;
  bool get isLeaf => children.isEmpty;
  bool get isEmployee => employeeId != null;

  OrgTreeNode? findById(int id) {
    if (nodeId == id) return this;
    for (final child in children) {
      final found = child.findById(id);
      if (found != null) return found;
    }
    return null;
  }

  OrgTreeNode? findByEmployeeId(int id) {
    if (employeeId == id) return this;
    for (final child in children) {
      final found = child.findByEmployeeId(id);
      if (found != null) return found;
    }
    return null;
  }

  int get totalDescendants {
    int count = 0;
    for (final child in children) {
      count += 1 + child.totalDescendants;
    }
    return count;
  }
}

/// Axis-aligned rectangle of a laid-out node.
class OrgRect {
  final double x;
  final double y;
  final double w;
  final double h;

  const OrgRect(this.x, this.y, this.w, this.h);

  double get left => x;
  double get top => y;
  double get right => x + w;
  double get bottom => y + h;
  double get centerX => x + w / 2;
  double get centerY => y + h / 2;
}

/// Parent -> child connector between two node ids.
class OrgTreeEdge {
  final int from;
  final int to;

  const OrgTreeEdge(this.from, this.to);
}

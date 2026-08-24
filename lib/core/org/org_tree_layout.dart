import 'org_tree.dart';

/// Result of laying out the visible part of the tree.
class OrgTreeLayoutResult {
  final Map<int, OrgRect> rects;
  final List<OrgTreeEdge> edges;
  final double totalWidth;
  final double totalHeight;

  const OrgTreeLayoutResult({
    required this.rects,
    required this.edges,
    required this.totalWidth,
    required this.totalHeight,
  });
}

/// Two-sided hanging layout.
///
/// Every node sits centred between two child groups: the first half of its
/// children hang below-left and the rest hang below-right, so e.g. four
/// captains under one rank split two on each side. The next-rank child (the
/// official ladder) keeps descending on the right, so the chain stays
/// readable. Collapsed nodes hide their whole subtree from the layout, which
/// shrinks the canvas and guarantees no two visible nodes overlap. Positions
/// are computed from data only - nothing is hardcoded.
class OrgTreeLayout {
  const OrgTreeLayout._();

  static OrgTreeLayoutResult compute(
    OrgTreeNode root,
    Set<int> collapsedIds,
  ) {
    _measure(root, collapsedIds);
    _place(root, kOrgPadding + root.w / 2, kOrgPadding, collapsedIds);

    final rects = <int, OrgRect>{};
    final edges = <OrgTreeEdge>[];
    _collect(root, collapsedIds, rects, edges);

    var minLeft = double.infinity;
    var minTop = double.infinity;
    var maxRight = 0.0;
    var maxBottom = 0.0;
    for (final r in rects.values) {
      if (r.left < minLeft) minLeft = r.left;
      if (r.right > maxRight) maxRight = r.right;
      if (r.top < minTop) minTop = r.top;
      if (r.bottom > maxBottom) maxBottom = r.bottom;
    }
    if (rects.isEmpty) {
      minLeft = kOrgPadding;
      minTop = kOrgPadding;
      maxRight = kOrgPadding + root.w;
      maxBottom = kOrgPadding + root.h;
    }

    final dx = kOrgPadding - minLeft;
    final dy = kOrgPadding - minTop;
    final shifted = <int, OrgRect>{};
    for (final entry in rects.entries) {
      final r = entry.value;
      shifted[entry.key] = OrgRect(r.x + dx, r.y + dy, r.w, r.h);
    }

    return OrgTreeLayoutResult(
      rects: shifted,
      edges: edges,
      totalWidth: (maxRight - minLeft) + kOrgPadding * 2,
      totalHeight: (maxBottom - minTop) + kOrgPadding * 2,
    );
  }

  static bool _collapsed(OrgTreeNode node, Set<int> collapsedIds) =>
      collapsedIds.contains(node.nodeId);

  static List<OrgTreeNode> _leftGroup(List<OrgTreeNode> children) =>
      children.length <= 1
          ? const <OrgTreeNode>[]
          : children.sublist(0, children.length ~/ 2);

  static List<OrgTreeNode> _rightGroup(List<OrgTreeNode> children) =>
      children.length <= 1
          ? children
          : children.sublist(children.length ~/ 2);

  static double _rowSlotWidth(List<OrgTreeNode> group) {
    if (group.isEmpty) return 0;
    var total = kOrgHSpacing * (group.length - 1);
    for (final child in group) {
      total += child.subtreeW;
    }
    return total;
  }

  /// Fills [OrgTreeNode.subtreeW] (horizontal slot width) bottom-up.
  static double _measure(OrgTreeNode node, Set<int> collapsedIds) {
    if (node.isLeaf || _collapsed(node, collapsedIds)) {
      node.subtreeW = node.w;
      return node.subtreeW;
    }
    for (final child in node.children) {
      _measure(child, collapsedIds);
    }
    final leftW = _rowSlotWidth(_leftGroup(node.children));
    final rightW = _rowSlotWidth(_rightGroup(node.children));
    node.subtreeW = node.w +
        (leftW > 0 ? leftW + kOrgSideGap : 0) +
        (rightW > 0 ? rightW + kOrgSideGap : 0);
    return node.subtreeW;
  }

  /// Places nodes top-down; [cx] is this node's horizontal centre.
  static void _place(
    OrgTreeNode node,
    double cx,
    double y,
    Set<int> collapsedIds,
  ) {
    node.x = cx - node.w / 2;
    node.y = y;
    if (node.isLeaf || _collapsed(node, collapsedIds)) return;

    final left = _leftGroup(node.children);
    final right = _rightGroup(node.children);

    if (left.isNotEmpty) {
      var childCx = cx - node.w / 2 - kOrgSideGap - _rowSlotWidth(left);
      for (var i = 0; i < left.length; i++) {
        final child = left[i];
        childCx += child.subtreeW / 2;
        _place(child, childCx, y + node.h + kOrgVSpacing, collapsedIds);
        if (i < left.length - 1) {
          childCx += child.subtreeW / 2 + kOrgHSpacing;
        }
      }
    }

    if (right.isNotEmpty) {
      var childCx = cx + node.w / 2 + kOrgSideGap;
      for (var i = 0; i < right.length; i++) {
        final child = right[i];
        childCx += child.subtreeW / 2;
        _place(child, childCx, y + node.h + kOrgVSpacing, collapsedIds);
        if (i < right.length - 1) {
          childCx += child.subtreeW / 2 + kOrgHSpacing;
        }
      }
    }
  }

  static void _collect(
    OrgTreeNode node,
    Set<int> collapsedIds,
    Map<int, OrgRect> rects,
    List<OrgTreeEdge> edges,
  ) {
    rects[node.nodeId] = OrgRect(node.x, node.y, node.w, node.h);
    if (_collapsed(node, collapsedIds)) return;
    for (final child in node.children) {
      edges.add(OrgTreeEdge(node.nodeId, child.nodeId));
      _collect(child, collapsedIds, rects, edges);
    }
  }
}

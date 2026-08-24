import 'package:flutter/foundation.dart';

import '../../data/models/department.dart';
import '../../data/models/employee.dart';
import '../../data/models/position.dart';
import 'org_tree.dart';
import 'org_tree_builder.dart';
import 'org_tree_layout.dart';

/// State management for the organization tree.
///
/// Holds the [OrgTreeNode] hierarchy, the set of collapsed nodes and the
/// latest computed layout. UI listens via [ChangeNotifier].
class OrgTreeController extends ChangeNotifier {
  OrgTreeNode? _root;
  final Set<int> _collapsed = {};
  OrgTreeLayoutResult _layout = const OrgTreeLayoutResult(
    rects: {},
    edges: [],
    totalWidth: kOrgNodeWidth + kOrgPadding * 2,
    totalHeight: kOrgNodeHeight + kOrgPadding * 2,
  );

  OrgTreeNode? get root => _root;
  Map<int, OrgRect> get rects => _layout.rects;
  List<OrgTreeEdge> get edges => _layout.edges;
  double get totalWidth => _layout.totalWidth;
  double get totalHeight => _layout.totalHeight;

  bool isCollapsed(int nodeId) => _collapsed.contains(nodeId);

  /// Rebuilds the whole hierarchy from backend data. Any new employee is
  /// automatically placed under the correct parent - no manual wiring needed.
  void rebuild({
    required List<Employee> employees,
    required List<Department> departments,
    required List<Position> positions,
  }) {
    _root = OrgTreeBuilder.build(
      employees: employees,
      departments: departments,
      positions: positions,
    );
    _collapsed.clear();
    _relayout();
  }

  /// Expands or collapses [nodeId] and smoothly re-lays out visible nodes.
  void toggle(int nodeId) {
    final node = _root?.findById(nodeId);
    if (node == null || node.isLeaf) return;
    if (!_collapsed.add(nodeId)) {
      _collapsed.remove(nodeId);
    }
    _relayout();
  }

  /// Expands every ancestor of [employeeId] so the employee's node becomes
  /// visible, then recomputes the layout.
  void revealEmployee(int employeeId) {
    final root = _root;
    if (root == null) return;
    bool found = false;
    void visit(OrgTreeNode node, List<OrgTreeNode> path) {
      if (found) return;
      if (node.employeeId == employeeId) {
        found = true;
        for (final ancestor in path) {
          _collapsed.remove(ancestor.nodeId);
        }
        return;
      }
      path.add(node);
      for (final child in node.children) {
        visit(child, path);
      }
      path.removeLast();
    }

    visit(root, []);
    if (found) _relayout();
  }

  void _relayout() {
    final root = _root;
    if (root == null) return;
    _layout = OrgTreeLayout.compute(root, _collapsed);
    notifyListeners();
  }
}

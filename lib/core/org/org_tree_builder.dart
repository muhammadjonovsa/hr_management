import '../../data/models/department.dart';
import '../../data/models/employee.dart';
import '../../data/models/position.dart';
import '../rank_utils.dart';
import 'org_tree.dart';

/// Builds the organization hierarchy dynamically from backend data.
///
/// The tree is the full official rank ladder, always visible from top to
/// bottom: POLKOVNIK -> PODPOLKOVNIK -> MAYOR -> KAPITAN -> KATTA LEYTENANT ->
/// LEYTENANT -> KATTA SERJANT -> SERJANT -> KICHIK SERJANT.
///
/// Every rank is a group node; employees sharing a rank sit side by side under
/// it. Ranks with nobody assigned still appear (subtitle shows 0). Employees
/// without a rank are grouped in a trailing «Унвони йўқ» node.
class OrgTreeBuilder {
  const OrgTreeBuilder();

  static String posOf(Employee e) =>
      e.staffPositionNameStr.isNotEmpty ? e.staffPositionNameStr : 'Ходим';

  static OrgTreeNode build({
    required List<Employee> employees,
    required List<Department> departments,
    required List<Position> positions,
  }) {
    final active = employees.where((e) => e.status == 'active').toList();
    var nextId = 0;
    int nid() => nextId++;

    final byRank = <String, List<Employee>>{};
    for (final emp in active) {
      byRank.putIfAbsent(emp.rank, () => []).add(emp);
    }

    OrgTreeNode? chain;
    // kRankOptions is ordered lowest -> highest; each rank wraps the previous
    // chain as its child, so the last one built (POLKOVNIK) becomes the root.
    for (final entry in kRankOptions) {
      final key = entry.key;
      final emps = (byRank.remove(key) ?? const <Employee>[]).toList()
        ..sort((a, b) => a.fullName.compareTo(b.fullName));

      chain = OrgTreeNode(
        nodeId: nid(),
        label: entry.value,
        subtitle: '${emps.length} нафар',
        children: <OrgTreeNode>[
          for (final emp in emps)
            OrgTreeNode(
              nodeId: nid(),
              employeeId: emp.id,
              label: emp.fullName,
              subtitle: posOf(emp),
              employee: emp,
            ),
          ?chain,
        ],
      );
    }

    // Ranks not in the official ladder (e.g. empty) hang off a trailing group.
    final extra = <String, List<Employee>>{};
    for (final entry in byRank.entries) {
      if (entry.key == '' || rankOrder(entry.key) == -1) {
        extra.putIfAbsent(entry.key, () => []).addAll(entry.value);
      }
    }
    final unranked = <OrgTreeNode>[
      for (final entry in extra.entries)
        for (final emp in entry.value.toList()
          ..sort((a, b) => a.fullName.compareTo(b.fullName)))
          OrgTreeNode(
            nodeId: nid(),
            employeeId: emp.id,
            label: emp.fullName,
            subtitle: posOf(emp),
            employee: emp,
          ),
    ];
    if (unranked.isNotEmpty) {
      chain = OrgTreeNode(
        nodeId: nid(),
        label: 'Унвони йўқ',
        subtitle: '${unranked.length} нафар',
        children: <OrgTreeNode>[
          ...unranked,
          ?chain,
        ],
      );
    }

    final root = chain ??
        OrgTreeNode(
          nodeId: nid(),
          label: 'Бошлиқ',
          subtitle: 'F.I.O.',
        );

    void assignParent(OrgTreeNode node, int? parentId, int depth) {
      node.parentNodeId = parentId;
      node.depth = depth;
      for (final child in node.children) {
        assignParent(child, node.nodeId, depth + 1);
      }
    }

    assignParent(root, null, 0);
    return root;
  }
}

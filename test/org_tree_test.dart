import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/core/org/org_tree.dart';
import 'package:hr_management/core/org/org_tree_builder.dart';
import 'package:hr_management/core/org/org_tree_controller.dart';
import 'package:hr_management/core/org/org_tree_layout.dart';
import 'package:hr_management/data/models/department.dart';
import 'package:hr_management/data/models/employee.dart';
import 'package:hr_management/data/models/position.dart';

Employee _emp(
  int id,
  String fullName,
  String position,
  String dept, {
  String status = 'active',
  String rank = '',
}) =>
    Employee(
      id: id,
      firstName: fullName,
      lastName: '',
      patronymic: '',
      status: status,
      rank: rank,
      departmentNameStr: dept,
      staffPositionNameStr: position,
      fullNameOverride: fullName,
    );

void main() {
  final departments = [
    Department(id: 1, name: 'Test Bo\'lim'),
    Department(id: 2, name: 'Diagnostika Dept'),
  ];

  final positions = const <Position>[];

  final employees = [
    _emp(1, 'Polkovnik Aliyev', 'Boshliq', 'Test Bo\'lim', rank: 'POLKOVNIK'),
    _emp(2, 'Mayor Karimov', 'Mudir', 'Test Bo\'lim', rank: 'MAYOR'),
    _emp(3, 'Serjant Aliyev', 'Yurist', 'Test Bo\'lim', rank: 'SERJANT'),
    _emp(4, 'Leytenant Qoxxoraliyev', 'Dasturchi', 'Diagnostika Dept',
        rank: 'LEYTENANT'),
    _emp(5, 'Kichik serjant Muhammadi', 'Xodim', 'Diagnostika Dept',
        rank: 'KICHIK_SERJANT'),
    _emp(6, 'Arxivlangan', 'Dasturchi', 'Diagnostika Dept',
        status: 'archived', rank: 'MAYOR'),
  ];

  OrgTreeNode buildTree() => OrgTreeBuilder.build(
        employees: employees,
        departments: departments,
        positions: positions,
      );

  OrgTreeNode groupOf(OrgTreeNode node, String rankLabel) {
    return node.children.firstWhere((c) => c.label == rankLabel);
  }

  OrgTreeNode walkChain(OrgTreeNode root, String rankLabel) {
    var node = root;
    while (node.label != rankLabel) {
      node = node.children.last;
    }
    return node;
  }

  test('full official rank ladder is always present, highest -> lowest', () {
    final root = buildTree();

    expect(root.employeeId, isNull, reason: 'root is a rank group, not a person');
    expect(root.label, 'Полковник');

    final expectedChain = [
      'Полковник',
      'Подполковник',
      'Майор',
      'Капитан',
      'Катта лейтенант',
      'Лейтенант',
      'Катта сержант',
      'Сержант',
      'Кичик сержант',
    ];
    final chainLabels = <String>[];
    var node = root;
    while (chainLabels.length < expectedChain.length) {
      chainLabels.add(node.label);
      node = node.children.last;
    }

    expect(chainLabels, expectedChain);
  });

  test('employees sit side by side under their rank, empty ranks still show',
      () {
    final root = buildTree();

    expect(root.children.first.employeeId, 1,
        reason: 'the POLKOVNIK employee sits beside the next rank');
    expect(root.subtitle, '1 нафар');

    final podpolkovnik = groupOf(root, 'Подполковник');
    expect(podpolkovnik.children.length, 1,
        reason: 'empty rank has no employees, only the next rank child');
    expect(podpolkovnik.subtitle, '0 нафар');
    expect(podpolkovnik.children.single.employeeId, isNull);

    final mayor = groupOf(podpolkovnik, 'Майор');
    expect(mayor.subtitle, '1 нафар');
    expect(mayor.children.first.employeeId, 2);
    expect(mayor.children.any((c) => c.label == 'Капитан'), isTrue);

    final leyt = groupOf(groupOf(mayor, 'Капитан'), 'Катта лейтенант');
    expect(leyt.subtitle, '0 нафар');
    expect(leyt.children.any((c) => c.label == 'Лейтенант'), isTrue);

    final serjant = groupOf(leyt, 'Лейтенант');
    expect(serjant.children.first.employeeId, 4);
    expect(serjant.children.any((c) => c.label == 'Катта сержант'), isTrue);

    final kichik = groupOf(
        groupOf(groupOf(serjant, 'Катта сержант'), 'Сержант'), 'Кичик сержант');
    expect(kichik.children.single.employeeId, 5,
        reason: 'lowest rank is a leaf rank node holding the KICHIK_SERJANT');

    expect(root.findByEmployeeId(6), isNull,
        reason: 'non-active employees are excluded');
  });

  test('layout produces non-overlapping, padded rects for every visible node',
      () {
    final root = buildTree();
    final result = OrgTreeLayout.compute(root, {});

    expect(result.rects.length, 14, reason: '9 rank groups + 5 employees');
    expect(result.edges.length, 13);

    final rects = result.rects.values.toList();
    for (var i = 0; i < rects.length; i++) {
      final a = rects[i];
      for (var j = i + 1; j < rects.length; j++) {
        final b = rects[j];
        final overlap = !(a.right <= b.left ||
            b.right <= a.left ||
            a.bottom <= b.top ||
            b.bottom <= a.top);
        expect(overlap, isFalse,
            reason: 'nodes $i and $j must not overlap');
      }
    }

    expect(result.totalWidth,
        greaterThanOrEqualTo(kOrgNodeWidth + kOrgPadding * 2));
    expect(result.totalHeight,
        greaterThanOrEqualTo(kOrgNodeHeight + kOrgPadding * 2));
    for (final r in rects) {
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.top, greaterThanOrEqualTo(0));
    }
  });

  test('collapsed node removes its subtree from layout and shrinks canvas',
      () {
    final root = buildTree();
    final serjant = walkChain(root, 'Сержант');
    final collapsed = {serjant.nodeId};

    final expanded = OrgTreeLayout.compute(root, {});
    final collapsedResult = OrgTreeLayout.compute(root, collapsed);

    expect(collapsedResult.rects.containsKey(serjant.nodeId), isTrue);
    expect(collapsedResult.rects.containsKey(serjant.children.first.nodeId),
        isFalse);
    expect(collapsedResult.rects.length, lessThan(expanded.rects.length));
    expect(collapsedResult.totalWidth, lessThanOrEqualTo(expanded.totalWidth));
    expect(collapsedResult.totalHeight,
        lessThanOrEqualTo(expanded.totalHeight));

    final rootCollapsed = OrgTreeLayout.compute(root, {root.nodeId});
    expect(rootCollapsed.rects.length, 1);
    expect(rootCollapsed.totalWidth, lessThan(expanded.totalWidth));
    expect(rootCollapsed.totalHeight, lessThan(expanded.totalHeight));
  });

  test('OrgTreeController toggle and revealEmployee work end-to-end', () {
    final controller = OrgTreeController();
    controller.rebuild(
      employees: employees,
      departments: departments,
      positions: positions,
    );

    final root = controller.root!;
    final serjant = walkChain(root, 'Сержант');
    final serjantEmp = serjant.children.first;

    controller.toggle(serjant.nodeId);
    expect(controller.isCollapsed(serjant.nodeId), isTrue);
    expect(controller.rects.containsKey(serjantEmp.nodeId), isFalse);

    controller.toggle(serjant.nodeId);
    expect(controller.isCollapsed(serjant.nodeId), isFalse);
    expect(controller.rects.containsKey(serjantEmp.nodeId), isTrue);

    controller.toggle(serjant.nodeId);
    expect(controller.isCollapsed(serjant.nodeId), isTrue);
    controller.revealEmployee(serjantEmp.employeeId!);
    expect(controller.isCollapsed(serjant.nodeId), isFalse);
    expect(controller.rects.containsKey(serjantEmp.nodeId), isTrue);
  });

  test('same-rank employees split left and right of their rank node', () {
    final emps = [
      for (var i = 1; i <= 4; i++)
        _emp(i, 'Kichik serjant $i', 'Xodim', 'Test Bo\'lim',
            rank: 'KICHIK_SERJANT'),
    ];
    final root = OrgTreeBuilder.build(
      employees: emps,
      departments: departments,
      positions: positions,
    );
    final kichik = walkChain(root, 'Кичик сержант');
    expect(kichik.children.length, 4, reason: 'no next rank, only employees');

    final result = OrgTreeLayout.compute(root, {});
    final parent = result.rects[kichik.nodeId]!;
    final centers = kichik.children
        .map((c) => result.rects[c.nodeId]!.centerX)
        .toList();

    expect(centers[0], lessThan(centers[1]),
        reason: 'left pair ordered');
    expect(centers[1], lessThan(parent.centerX),
        reason: 'first half hangs left of the rank node');
    expect(parent.centerX, lessThan(centers[2]),
        reason: 'second half hangs right of the rank node');
    expect(centers[2], lessThan(centers[3]), reason: 'right pair ordered');
  });

  test('unranked employees hang off a trailing fallback node', () {
    final unranked = employees.map((e) => e.copyWith(rank: '')).toList();
    final root = OrgTreeBuilder.build(
      employees: unranked,
      departments: departments,
      positions: positions,
    );

    expect(root.label, 'Унвони йўқ');
    expect(root.subtitle, '5 нафар');
    expect(root.children.length, 6,
        reason: '5 employees + the full rank ladder below');
    expect(root.children.take(5).every((c) => c.employeeId != null), isTrue);
    expect(root.children.last.label, 'Полковник',
        reason: 'the official ladder still renders underneath');
  });
}

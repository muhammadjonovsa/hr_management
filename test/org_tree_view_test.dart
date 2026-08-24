import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hr_management/core/org/org_tree_controller.dart';
import 'package:hr_management/data/models/department.dart';
import 'package:hr_management/data/models/employee.dart';
import 'package:hr_management/ui/widgets/org_tree_view.dart';

Employee _emp(int id, String fullName, String position, String dept,
        {String rank = ''}) =>
    Employee(
      id: id,
      firstName: fullName,
      lastName: '',
      patronymic: '',
      status: 'active',
      rank: rank,
      departmentNameStr: dept,
      staffPositionNameStr: position,
      fullNameOverride: fullName,
    );

void main() {
  final controller = OrgTreeController();

  setUp(() {
    controller.rebuild(
      employees: [
        _emp(1, 'Polkovnik Aliyev', 'Boshliq', 'Test Bo\'lim',
            rank: 'POLKOVNIK'),
        _emp(2, 'Mayor Karimov', 'Mudir', 'Test Bo\'lim', rank: 'MAYOR'),
        _emp(3, 'Serjant Aliyev', 'Yurist', 'Test Bo\'lim', rank: 'SERJANT'),
        _emp(4, 'Leytenant Qoxxoraliyev', 'Dasturchi', 'Diagnostika Dept',
            rank: 'LEYTENANT'),
        _emp(5, 'Kichik serjant Muhammadi', 'Xodim', 'Diagnostika Dept',
            rank: 'KICHIK_SERJANT'),
      ],
      departments: [
        Department(id: 1, name: 'Test Bo\'lim'),
        Department(id: 2, name: 'Diagnostika Dept'),
      ],
      positions: const [],
    );
  });

  testWidgets('OrgTreeView renders a bounded chart without layout assertions',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: OrgTreeView(controller: controller),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(OrgTreeView), findsOneWidget);
  });

  testWidgets('OrgTreeView collapse keeps layout valid (no assertions)',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: OrgTreeView(controller: controller),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final root = controller.root!;
    final rankNode = root.children.last;
    expect(rankNode.isLeaf, isFalse);
    expect(controller.isCollapsed(rankNode.nodeId), isFalse);
    controller.toggle(rankNode.nodeId);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(controller.isCollapsed(rankNode.nodeId), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OrgTreeView handles reveal + highlight without assertions',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 600,
            child: OrgTreeView(
              controller: controller,
              highlightEmployeeId: 5,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final _rows = const [
    _EmployeeRow(
      tr: 1,
      fio: 'A.A.A.',
      unvon: 'Лейтенант',
      bolim: 'Техника',
      lavozim: 'Тез.ход',
      tugilganKun: '01.01.1999',
      manzil: 'Фар',
      staj: '3',
      unvonSana: '30.12.2024',
      taqdirIshxona: '3',
      taqdirToshkent: '3',
      keyingiOqish: '30.12.2026',
      edit: '+',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Panel(
      title: 'ХОДИМЛАР РЎЙХАТИ',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.tonalIcon(
            onPressed: () {},
            icon: const Icon(Icons.download),
            label: const Text('Export'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add),
            label: const Text('Янги ходим'),
          ),
        ],
      ),
      padding: const EdgeInsets.all(0),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
            ),
            columns: const [
              DataColumn(label: Center(child: Text('Т/Р'))),
              DataColumn(label: Text('ФИО')),
              DataColumn(label: Text('Унвон')),
              DataColumn(label: Text('Бўлим')),
              DataColumn(label: Text('Лавозим')),
              DataColumn(label: Text('Туғилган кун')),
              DataColumn(label: Text('Манзил')),
              DataColumn(label: Text('Стаж')),
              DataColumn(label: Text('Унвон санаси')),
              DataColumn(label: Text('Тақдирланиш ишхона')),
              DataColumn(label: Text('Тақдирланиш Тошкент')),
              DataColumn(label: Text('Кейинги ўқиш')),
              DataColumn(label: Center(child: Text('Ўзгартириш'))),
            ],
            rows: [
              for (final r in _rows)
                DataRow(
                  cells: [
                    DataCell(Center(child: Text('${r.tr}'))),
                    DataCell(Text(r.fio)),
                    DataCell(Text(r.unvon)),
                    DataCell(Text(r.bolim)),
                    DataCell(Text(r.lavozim)),
                    DataCell(Text(r.tugilganKun)),
                    DataCell(Text(r.manzil)),
                    DataCell(Text(r.staj)),
                    DataCell(Text(r.unvonSana)),
                    DataCell(Text(r.taqdirIshxona)),
                    DataCell(Text(r.taqdirToshkent)),
                    DataCell(Text(r.keyingiOqish)),
                    DataCell(
                      Center(
                        child: IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.edit),
                          tooltip: 'Ходимга ўзгартириш киритиш',
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmployeeRow {
  const _EmployeeRow({
    required this.tr,
    required this.fio,
    required this.unvon,
    required this.bolim,
    required this.lavozim,
    required this.tugilganKun,
    required this.manzil,
    required this.staj,
    required this.unvonSana,
    required this.taqdirIshxona,
    required this.taqdirToshkent,
    required this.keyingiOqish,
    required this.edit,
  });

  final int tr;
  final String fio;
  final String unvon;
  final String bolim;
  final String lavozim;
  final String tugilganKun;
  final String manzil;
  final String staj;
  final String unvonSana;
  final String taqdirIshxona;
  final String taqdirToshkent;
  final String keyingiOqish;
  final String edit;
}


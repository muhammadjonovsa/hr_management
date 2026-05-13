import 'package:flutter/material.dart';

import '../widgets/panel.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final isNarrow = c.maxWidth < 1100;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: const [
                  _StatCard(title: 'Ёш ходимлар', value: '…'),
                  _StatCard(title: 'Бўш вакантлар', value: '…'),
                  _StatCard(title: 'Мехнат таътилидагилар', value: '…'),
                  _StatCard(title: 'Амалда жазоси борлар', value: '…'),
                ],
              ),
              const SizedBox(height: 16),
              if (isNarrow) ...[
                Panel(
                  title: '',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: const [
                      _ActionButton(label: 'Ходимлар'),
                      _ActionButton(label: 'Xodimlar hujjatlari'),
                      _ActionButton(label: 'Mehnat ta’tili'),
                      _ActionButton(label: 'Pensionerlar'),
                      _ActionButton(label: 'Штат'),
                      _ActionButton(label: 'Ходимни ўчириш'),
                      _ActionButton(label: 'Касаллик тарихи'),
                      _ActionButton(label: 'Мукофотланганлар'),
                      _ActionButton(label: 'Интизомий жазо'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Panel(
                  title: '',
                  trailing: FilledButton.tonalIcon(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh),
                    label: const Text('Yangilash'),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SimpleTable(
                        headers: const ['t/r', 'Lavozim'],
                        rows: const [
                          ['1', '1 bo’lim hodimi'],
                          ['2', 'Qoqon qorovul'],
                          ['3', '2 bo’lim hodimi'],
                          ['..', '..'],
                        ],
                      ),
                      const SizedBox(height: 12),
                      _SimpleTable(
                        headers: const ['t/r', 'FIO'],
                        rows: const [
                          ['1', 'Abdullayev A.A.'],
                          ['2', 'Mirzayev D.B'],
                          ['..', '..'],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Panel(
                  title: 'Интизомий жазо рўйхати (намуна)',
                  child: _SimpleTable(
                    headers: const [
                      't/r',
                      'FIO',
                      'Sana',
                      'Turi',
                    ],
                    rows: const [
                      ['1', 'Abdullayev A.A.', '21.01.2026', 'Tanbeh'],
                      ['2', 'Mirzayev D.B', '21.01.2025', 'Havfsan'],
                      ['..', '..', '..', '..'],
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Panel(
                        title: '',
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: const [
                            _ActionButton(label: 'Ходимлар'),
                            _ActionButton(label: 'Xodimlar hujjatlari'),
                            _ActionButton(label: 'Mehnat ta’tili'),
                            _ActionButton(label: 'Pensionerlar'),
                            _ActionButton(label: 'Штат'),
                            _ActionButton(label: 'Ходимни ўчириш'),
                            _ActionButton(label: 'Касаллик тарихи'),
                            _ActionButton(label: 'Мукофотланганлар'),
                            _ActionButton(label: 'Интизомий жазо'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 6,
                      child: Column(
                        children: [
                          Panel(
                            title: 'Рўйхатлар',
                            trailing: FilledButton.tonalIcon(
                              onPressed: () {},
                              icon: const Icon(Icons.refresh),
                              label: const Text('Yangilash'),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _SimpleTable(
                                  headers: const ['t/r', 'Lavozim'],
                                  rows: const [
                                    ['1', '1 bo’lim hodimi'],
                                    ['2', 'Qoqon qorovul'],
                                    ['3', '2 bo’lim hodimi'],
                                    ['..', '..'],
                                  ],
                                ),
                                const SizedBox(height: 12),
                                _SimpleTable(
                                  headers: const ['t/r', 'FIO'],
                                  rows: const [
                                    ['1', 'Abdullayev A.A.'],
                                    ['2', 'Mirzayev D.B'],
                                    ['..', '..'],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Panel(
                            title: 'Интизомий жазо рўйхати',
                            child: _SimpleTable(
                              headers: const [
                                't/r',
                                'FIO',
                                'Sana',
                                'Turi',
                              ],
                              rows: const [
                                ['1', 'Abdullayev A.A.', '21.01.2026', 'Tanbeh'],
                                ['2', 'Mirzayev D.B', '21.01.2025', 'Havfsan'],
                                ['..', '..', '..', '..'],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      height: 96,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      height: 44,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SimpleTable extends StatelessWidget {
  const _SimpleTable({required this.headers, required this.rows});
  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w800,
        );
    final cellStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        );

    return Table(
      border: TableBorder.all(color: Colors.black.withValues(alpha: 0.14)),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: {
        0: const FixedColumnWidth(56),
        for (int i = 1; i < headers.length; i++) i: const FlexColumnWidth(),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.04)),
          children: [
            for (final h in headers)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Center(child: Text(h, style: headerStyle)),
              ),
          ],
        ),
        for (final r in rows)
          TableRow(
            children: [
              for (final cell in r)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Center(child: Text(cell, style: cellStyle)),
                ),
            ],
          ),
      ],
    );
  }
}


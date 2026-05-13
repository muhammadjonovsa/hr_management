import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../core/design_system.dart';

class StaffChartPanel extends StatelessWidget {
  const StaffChartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Штат жадвали'),
          Expanded(
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0),
                    child: Column(
                      children: [
                        // ROW 1
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildChartButton('Бошлиқ', width: 250, height: 50, isPrimary: true),
                          ],
                        ),
                        _buildConnectorLine(),
                        // ROW 2
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildChartButton('ММИ бўйича ўринбосар', width: 250),
                            _buildChartButton('Бошлиқ ўринбосари', width: 250),
                          ],
                        ),
                        _buildConnectorLine(),
                        // ROW 3
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildChartButton('1-бўлим\nбошлиғи'),
                            _buildChartButton('2-бўлим\nбошлиғи'),
                            _buildChartButton('3-бўлим\nбошлиғи'),
                            const SizedBox(width: 24),
                            _buildChartButton('Канцелярия'),
                            _buildChartButton('Кадр'),
                            _buildChartButton('Аналитик'),
                          ],
                        ),
                        _buildConnectorLine(),
                        // ROW 4
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildChartButton('Бухгалтер'),
                            _buildChartButton('Техника'),
                            _buildChartButton('Техника'),
                            const SizedBox(width: 24),
                            _buildChartButton('Завхоз'),
                            _buildChartButton('Авто'),
                            _buildChartButton('Авто'),
                          ],
                        ),
                        _buildConnectorLine(),
                        // Center block
                        _buildChartButton('Аналитик', width: 140),
                        _buildConnectorLine(),
                        // 1 bolim orinbosar blocks
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildChartButton('1-бўлим\nўринбосари'),
                            const SizedBox(width: 32),
                            _buildChartButton('1-бўлим\nўринбосари'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // 4x3 Grid for 1 bo'lim
                        ...List.generate(3, (rowIndex) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(4, (colIndex) {
                                String text = rowIndex == 0 ? '1-бўлим катта\nходим' : '1-бўлим\nходим';
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                  child: _buildChartButton(text),
                                );
                              }),
                            ),
                          );
                        }),
                        _buildConnectorLine(),
                        // 2 bolim boshligi blocks
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildChartButton('2-бўлим\nбошлиғи'),
                            const SizedBox(width: 32),
                            _buildChartButton('2-бўлим қўриқ.\nбошлиғи'),
                          ],
                        ),
                        const SizedBox(height: 16),
                         // 4x2 Grid for 2 bo'lim
                        ...List.generate(2, (rowIndex) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(4, (colIndex) {
                                String text = rowIndex == 0 ? '2-бўлим катта\nходим' : '2-бўлим\nходим';
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                  child: _buildChartButton(text),
                                );
                              }),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectorLine() {
    return Container(
      width: 2,
      height: 24,
      color: AppDesign.primaryBlue.withOpacity(0.3),
    );
  }

  Widget _buildChartButton(String title, {double width = 120, double height = 56, bool isPrimary = false}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isPrimary ? AppDesign.primaryBlue : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppDesign.primaryBlue.withOpacity(0.5), width: 1.5),
        boxShadow: AppDesign.modernShadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isPrimary ? Colors.white : AppDesign.primaryBlue,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

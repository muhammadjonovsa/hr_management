import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_text_field.dart';
import '../widgets/modern_button.dart';

class DisciplinaryRemovePanel extends StatelessWidget {
  const DisciplinaryRemovePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ModernCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(title: 'Жазони ечиш'),
                
                ModernTextField(label: 'ФИО', hint: 'Ходимни танланг', isDropdown: true),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(child: ModernTextField(label: 'Жазо тури', hint: 'Ечиладиган жазони танланг', isDropdown: true)),
                    const SizedBox(width: 16),
                    Expanded(child: ModernTextField(label: 'Жазо ечилган сана', hint: 'КК.ОО.ЙЙЙЙ')),
                  ],
                ),
                const SizedBox(height: 32),

                Center(
                  child: ModernButton(
                    text: 'Жазони ечиш',
                    icon: Icons.check_circle_outline,
                    color: const Color(0xFFECA322),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

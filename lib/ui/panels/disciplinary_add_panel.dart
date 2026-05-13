import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_text_field.dart';
import '../widgets/modern_button.dart';

class DisciplinaryAddPanel extends StatelessWidget {
  const DisciplinaryAddPanel({super.key});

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
                const PageHeader(title: 'Жазоланганларни қўшиш'),
                
                ModernTextField(label: 'ФИО', hint: 'Ходимни танланг', isDropdown: true),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(child: ModernTextField(label: 'Жазо тури', hint: 'Жазо турини танланг', isDropdown: true)),
                    const SizedBox(width: 16),
                    Expanded(child: ModernTextField(label: 'Жазо қўлланилган сана', hint: 'КК.ОО.ЙЙЙЙ')),
                  ],
                ),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Жазо сабаби (Изоҳ)', hint: 'Батафсил маълумот...'),
                const SizedBox(height: 32),

                Center(
                  child: ModernButton(
                    text: 'Сақлаш',
                    icon: Icons.save,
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

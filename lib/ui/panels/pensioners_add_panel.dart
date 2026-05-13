import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_text_field.dart';
import '../widgets/modern_button.dart';

class PensionersAddPanel extends StatelessWidget {
  const PensionersAddPanel({super.key});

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
                const PageHeader(title: 'Нафақага чиққан ходим қўшиш'),
                
                ModernTextField(label: 'ФИО', hint: 'ФИО киритинг'),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(child: ModernTextField(label: 'Туғилган сана', hint: 'КК.ОО.ЙЙЙЙ')),
                    const SizedBox(width: 16),
                    Expanded(child: ModernTextField(label: 'Нафақага чиққан сана', hint: 'КК.ОО.ЙЙЙЙ')),
                  ],
                ),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Бўлим', hint: 'Бўлимни танланг', isDropdown: true),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Тел рақам', hint: '+998...'),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Нафақага чиқиш сабаби', hint: 'Сабабни танланг', isDropdown: true),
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

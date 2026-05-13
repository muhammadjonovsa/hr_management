import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../widgets/modern_text_field.dart';
import '../widgets/modern_button.dart';

class AddEmployeePanel extends StatelessWidget {
  const AddEmployeePanel({super.key});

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
                const PageHeader(title: 'Ходим қўшиш'),
                
                Row(
                  children: [
                    Expanded(child: ModernTextField(label: 'ФИО', hint: 'Фамилия')),
                    const SizedBox(width: 16),
                    Expanded(child: ModernTextField(label: '', hint: 'Исм')),
                    const SizedBox(width: 16),
                    Expanded(child: ModernTextField(label: '', hint: 'Отасини исми')),
                  ],
                ),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Унвон', hint: '', isDropdown: true),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Бўлим', hint: '', isDropdown: true),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Лавозим', hint: '', isDropdown: true),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Туғилган санаси', hint: 'КК.ОО.ЙЙЙЙ', width: 300),
                const SizedBox(height: 16),
                
                ModernTextField(label: 'Манзили', hint: ''),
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

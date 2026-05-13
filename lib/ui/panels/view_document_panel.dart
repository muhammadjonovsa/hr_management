import 'package:flutter/material.dart';
import '../widgets/modern_card.dart';
import '../widgets/page_header.dart';
import '../core/design_system.dart';

class ViewDocumentPanel extends StatelessWidget {
  final VoidCallback onBack;

  const ViewDocumentPanel({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Ҳужжатларни кўриш',
            trailing: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppDesign.primaryBlue),
              onPressed: onBack,
              tooltip: 'Орқага',
            ),
          ),
          const SizedBox(height: 16),
          
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.4,
              decoration: BoxDecoration(
                color: AppDesign.primaryBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppDesign.primaryBlue.withOpacity(0.1)),
              ),
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: const [
                  Text(
                    'Ф.И.О.',
                    style: TextStyle(
                      color: AppDesign.primaryBlue,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Жазолар: Йўқ (ёки Танбеҳ 21.11.2026)',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 48),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDocButton('Анкета', Icons.contact_mail_outlined),
              _buildDocButton('Касаллик варақаси', Icons.medical_services_outlined),
              _buildDocButton('A4 Расм', Icons.image_outlined),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDocButton('Диплом', Icons.school_outlined),
              _buildDocButton('Тилхатлари', Icons.assignment_outlined),
              _buildDocButton('Бошқа ҳужжатлар', Icons.folder_open_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocButton(String title, IconData icon) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        hoverColor: AppDesign.primaryBlue.withOpacity(0.1),
        child: Container(
          width: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppDesign.primaryBlue.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: AppDesign.primaryBlue),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppDesign.primaryBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

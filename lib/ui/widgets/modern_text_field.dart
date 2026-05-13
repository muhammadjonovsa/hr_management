import 'package:flutter/material.dart';
import '../core/design_system.dart';

class ModernTextField extends StatelessWidget {
  final String hint;
  final String? label;
  final double? width;
  final TextEditingController? controller;
  final bool isDropdown;
  final VoidCallback? onTap;

  const ModernTextField({
    super.key,
    required this.hint,
    this.label,
    this.width,
    this.controller,
    this.isDropdown = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget field = Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppDesign.borderRadiusInput,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDesign.borderRadiusInput,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: !isDropdown && onTap == null, // disable if it acts as a button
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      color: AppDesign.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontWeight: FontWeight.normal,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14), // center vertically
                    ),
                  ),
                ),
                if (isDropdown)
                  const Icon(Icons.arrow_drop_down, color: AppDesign.primaryBlue),
              ],
            ),
          ),
        ),
      ),
    );

    Widget content = field;

    if (label != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
            child: Text(
              label!,
              style: AppDesign.inputLabelStyle,
            ),
          ),
          field,
        ],
      );
    }

    if (width != null) {
      return SizedBox(width: width, child: content);
    }
    return content;
  }
}

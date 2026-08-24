import 'package:flutter/material.dart';
import '../core/design_system.dart';

Future<T?> showDesktopPickerDialog<T>({
  required BuildContext context,
  required String title,
  required List<DesktopPickerDialogItem<T>> items,
}) {
  return showDialog<T>(
    context: context,
    builder: (ctx) => AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      contentPadding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      content: SizedBox(
        width: 300,
        child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _StyledPickerOption<T>(
              item: item,
              onTap: () => Navigator.pop(ctx, item.value),
            );
          },
        ),
      ),
    ),
  );
}

class DesktopPickerDialogItem<T> {
  final String label;
  final T value;

  const DesktopPickerDialogItem({required this.label, required this.value});
}

class _StyledPickerOption<T> extends StatefulWidget {
  final DesktopPickerDialogItem<T> item;
  final VoidCallback onTap;

  const _StyledPickerOption({required this.item, required this.onTap});

  @override
  State<_StyledPickerOption<T>> createState() => _StyledPickerOptionState<T>();
}

class _StyledPickerOptionState<T> extends State<_StyledPickerOption<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 44,
          margin: const EdgeInsets.symmetric(vertical: 1),
          decoration: BoxDecoration(
            color: _hovered ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? AppDesign.primaryBlue.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 1,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppDesign.primaryBlue.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppDesign.textDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

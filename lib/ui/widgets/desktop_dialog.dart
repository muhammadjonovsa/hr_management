import 'package:flutter/material.dart';
import '../core/design_system.dart';

Future<T?> showDesktopDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  List<Widget>? actions,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) => AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppDesign.textDark)),
      content: content,
      actions: actions,
    ),
  );
}

Future<bool?> showDesktopConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'Ҳа',
  String cancelText = 'Бекор қилиш',
  Color? confirmColor,
}) {
  return showDesktopDialog<bool>(
    context: context,
    title: title,
    content: Text(message, style: TextStyle(fontSize: 14, color: AppDesign.textMuted)),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(cancelText, style: TextStyle(color: AppDesign.textMuted)),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(confirmText, style: TextStyle(color: confirmColor ?? AppDesign.dangerRed, fontWeight: FontWeight.w600)),
      ),
    ],
  );
}

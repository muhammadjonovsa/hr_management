import 'package:flutter/material.dart';
import '../core/design_system.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _isPressed
                ? AppDesign.pressedColor
                : (widget.backgroundColor ?? Colors.white),
            borderRadius: AppDesign.borderRadiusButton,
            border: Border.all(
              color: _isHovered ? AppDesign.primaryBlue : AppDesign.borderColor,
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isPressed
                ? AppDesign.buttonShadow
                : (_isHovered ? AppDesign.buttonHoverShadow : AppDesign.buttonShadow),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 20,
                  color: widget.textColor ?? AppDesign.primaryBlue,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor ?? AppDesign.primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

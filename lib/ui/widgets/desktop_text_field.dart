import 'package:flutter/material.dart';
import '../core/design_system.dart';

class DesktopTextField extends StatefulWidget {
  final String hint;
  final String? label;
  final double? width;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool isDropdown;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Color? fillColor;
  final bool enabled;

  const DesktopTextField({
    super.key,
    required this.hint,
    this.label,
    this.width,
    this.controller,
    this.focusNode,
    this.isDropdown = false,
    this.onTap,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.fillColor,
    this.enabled = true,
  });

  @override
  State<DesktopTextField> createState() => _DesktopTextFieldState();
}

class _DesktopTextFieldState extends State<DesktopTextField> {
  bool _isHovered = false;
  bool _hasFocus = false;
  final FocusNode _focusNode = FocusNode();
  String? _errorText;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _focusNode;

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(DesktopTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      widget.focusNode?.addListener(_onFocusChange);
      _hasFocus = widget.focusNode?.hasFocus ?? false;
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) _focusNode.dispose();
    _effectiveFocusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
  }

  void _validate(String value) {
    if (widget.validator != null) {
      setState(() => _errorText = widget.validator!(value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _errorText != null;

    Widget field = MouseRegion(
      cursor: !widget.enabled
          ? SystemMouseCursors.basic
          : (widget.isDropdown ? SystemMouseCursors.click : SystemMouseCursors.text),
      onEnter: (_) => setState(() => _isHovered = widget.enabled),
      onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          decoration: BoxDecoration(
            color: !widget.enabled
                ? AppDesign.backgroundLight
                : (widget.fillColor ?? Colors.white),
            borderRadius: AppDesign.borderRadiusInput,
            border: Border.all(
            color: !widget.enabled
                ? AppDesign.borderColor
                : (hasError
                    ? AppDesign.dangerRed
                    : (_hasFocus
                        ? AppDesign.primaryBlue
                        : (_isHovered ? AppDesign.primaryBlue : AppDesign.borderColor))),
            width: hasError || _hasFocus || _isHovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: widget.enabled ? () => widget.onTap?.call() : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                if (widget.prefixIcon != null) ...[
                  widget.prefixIcon!,
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: widget.isDropdown
                      ? IgnorePointer(
                          child: TextField(
                            controller: widget.controller,
                            readOnly: true,
                            enabled: widget.enabled,
                            showCursor: false,
                            textAlign: TextAlign.start,
                            style: TextStyle(
                              color: AppDesign.textDark,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                            decoration: InputDecoration(
                              hintText: widget.hint,
                              hintStyle: AppDesign.hintStyle,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                              errorText: null,
                            ),
                          ),
                        )
                      : TextField(
                          controller: widget.controller,
                          focusNode: _effectiveFocusNode,
                          readOnly: false,
                          enabled: widget.enabled,
                          textAlign: TextAlign.start,
                          keyboardType: widget.keyboardType,
                          style: TextStyle(
                            color: AppDesign.textDark,
                            fontWeight: FontWeight.w500,
                            fontSize: 15,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hint,
                            hintStyle: AppDesign.hintStyle,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            errorText: null,
                          ),
                          onChanged: (v) {
                            _validate(v);
                            widget.onChanged?.call(v);
                          },
                        ),
                ),
                if (widget.isDropdown)
                  Icon(Icons.arrow_drop_down, color: AppDesign.primaryBlue, size: 24),
                if (!widget.isDropdown && widget.suffixIcon != null) ...[
                  const SizedBox(width: 4),
                  widget.suffixIcon!,
                ],
              ],
            ),
          ),
        ),
      ),
    );

    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(_errorText!, style: TextStyle(color: AppDesign.dangerRed, fontSize: 12)),
          ),
      ],
    );

    if (widget.label != null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(widget.label!, style: AppDesign.inputLabelStyle),
          ),
          content,
        ],
      );
    }

    if (widget.width != null) {
      return SizedBox(width: widget.width, child: content);
    }
    return content;
  }
}

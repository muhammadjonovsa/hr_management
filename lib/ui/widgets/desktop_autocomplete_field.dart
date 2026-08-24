import 'package:flutter/material.dart';
import '../core/design_system.dart';
import 'desktop_text_field.dart';

class DesktopAutocompleteItem<T> {
  final String label;
  final T value;
  final String? subtitle;

  const DesktopAutocompleteItem({
    required this.label,
    required this.value,
    this.subtitle,
  });
}

/// Editable text field that shows a live-filtered suggestion list below the
/// input as the user types. Pressing the dropdown arrow shows every item.
/// Selecting an entry fills the field and calls [onSelected]. If the user
/// types text with no exact match, [onTextChanged] is still invoked so the
/// parent can decide how to handle free text.
class DesktopAutocompleteField<T> extends StatefulWidget {
  final String hint;
  final String? label;
  final TextEditingController controller;
  final List<DesktopAutocompleteItem<T>> items;
  final ValueChanged<String>? onTextChanged;
  final ValueChanged<T>? onSelected;
  final bool Function(T value, String query)? filter;
  final VoidCallback? onOpen;
  final TextInputType? keyboardType;

  const DesktopAutocompleteField({
    super.key,
    required this.hint,
    this.label,
    required this.controller,
    required this.items,
    this.onTextChanged,
    this.onSelected,
    this.filter,
    this.onOpen,
    this.keyboardType,
  });

  @override
  State<DesktopAutocompleteField<T>> createState() =>
      _DesktopAutocompleteFieldState<T>();
}

class _DesktopAutocompleteFieldState<T>
    extends State<DesktopAutocompleteField<T>> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  List<DesktopAutocompleteItem<T>> _shown = [];
  bool _programmatic = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant DesktopAutocompleteField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _overlayEntry?.remove();
    _overlayEntry = null;
    super.dispose();
  }

  void _onTextChanged() {
    if (_programmatic) {
      _programmatic = false;
      return;
    }
    final q = widget.controller.text.trim().toLowerCase();
    if (q.isEmpty) {
      _closeOverlay();
      widget.onTextChanged?.call(widget.controller.text);
      return;
    }
    _shown = widget.items.where((item) {
      if (widget.filter != null) return widget.filter!(item.value, q);
      return item.label.toLowerCase().contains(q) ||
          (item.subtitle?.toLowerCase().contains(q) ?? false);
    }).toList();
    widget.onTextChanged?.call(widget.controller.text);
    if (_shown.isEmpty) {
      _closeOverlay();
      return;
    }
    _openOverlay();
  }

  void _showAllItems() {
    widget.onOpen?.call();
    setState(() {
      _shown = widget.items;
    });
    if (_shown.isEmpty) {
      _closeOverlay();
      return;
    }
    _openOverlay();
  }

  void _openOverlay() {
    if (_overlayEntry != null) _closeOverlay();
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final pos = box.localToGlobal(Offset.zero);
    final fieldTop = pos.dy;
    final fieldBottom = pos.dy + box.size.height;
    final fieldW = box.size.width;
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    const overlayW = 340.0;
    final maxLeft = screenW - overlayW - 8;
    final left = (pos.dx + fieldW / 2 - overlayW / 2)
        .clamp(8.0, maxLeft < 8 ? 8 : maxLeft)
        .toDouble();
    final openUp = fieldBottom + 8 + 320 > screenH;

    final entries = _shown.take(30).toList();
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeOverlay,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: left,
            width: overlayW,
            top: openUp ? null : fieldBottom + 8,
            bottom: openUp ? screenH - fieldTop + 8 : null,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 320),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: const Color(0xFFE0E0E0), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final item = entries[index];
                      return _AutocompleteItemWidget<T>(
                        item: item,
                        onTap: () {
                          _programmatic = true;
                          widget.controller.text = item.label;
                          widget.controller.selection =
                              TextSelection.collapsed(
                                  offset: item.label.length);
                          widget.onSelected?.call(item.value);
                          _closeOverlay();
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: DesktopTextField(
        hint: widget.hint,
        label: widget.label,
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        suffixIcon: GestureDetector(
          onTap: _showAllItems,
          child: Icon(
            Icons.arrow_drop_down,
            color: AppDesign.primaryBlue,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _AutocompleteItemWidget<T> extends StatefulWidget {
  final DesktopAutocompleteItem<T> item;
  final VoidCallback onTap;

  const _AutocompleteItemWidget({required this.item, required this.onTap});

  @override
  State<_AutocompleteItemWidget<T>> createState() =>
      _AutocompleteItemWidgetState<T>();
}

class _AutocompleteItemWidgetState<T>
    extends State<_AutocompleteItemWidget<T>> {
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
          duration: const Duration(milliseconds: 120),
          color: _hovered
              ? AppDesign.primaryBlue.withValues(alpha: 0.08)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppDesign.textDark,
                ),
              ),
              if (widget.item.subtitle != null)
                Text(
                  widget.item.subtitle!,
                  style: TextStyle(
                      fontSize: 11, color: AppDesign.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

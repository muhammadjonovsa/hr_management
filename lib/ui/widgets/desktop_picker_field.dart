import 'package:flutter/material.dart';
import '../core/design_system.dart';
import 'desktop_text_field.dart';

class DesktopPickerItem<T> {
  final String label;
  final T value;
  final String? subtitle;

  const DesktopPickerItem({
    required this.label,
    required this.value,
    this.subtitle,
  });
}

class DesktopPickerField<T> extends StatefulWidget {
  final String hint;
  final String? label;
  final double? width;
  final TextEditingController controller;
  final List<DesktopPickerItem<T>> items;
  final ValueChanged<T> onSelected;
  final bool Function(T value, String query)? filter;

  const DesktopPickerField({
    super.key,
    required this.hint,
    this.label,
    this.width,
    required this.controller,
    required this.items,
    required this.onSelected,
    this.filter,
  });

  @override
  State<DesktopPickerField<T>> createState() => _DesktopPickerFieldState<T>();
}

class _DesktopPickerFieldState<T> extends State<DesktopPickerField<T>>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      duration: const Duration(milliseconds: 180),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, -6),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _animCtrl.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _closeOverlay();
    } else {
      _openOverlay();
    }
  }

  void _openOverlay() {
    if (_overlayEntry != null) return;

    const double maxWidth = 400;
    const double minWidth = 220;

    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return;
    final pos = box.localToGlobal(Offset.zero);
    final fieldTop = pos.dy;
    final fieldBottom = pos.dy + box.size.height;
    final fieldW = box.size.width;
    final screenH = MediaQuery.of(context).size.height;
    final screenW = MediaQuery.of(context).size.width;

    final overlayW = fieldW.clamp(220.0, 400.0);
    final maxLeft = screenW - overlayW - 8;
    final left = (pos.dx + fieldW / 2 - overlayW / 2)
        .clamp(8.0, maxLeft < 8 ? 8 : maxLeft)
        .toDouble();
    final openUp = fieldBottom + 8 + 360 > screenH;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        _animCtrl.forward();
        return Stack(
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
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Material(
                    color: Colors.transparent,
                    child: _DesktopPickerOverlay<T>(
                      items: widget.items,
                      minWidth: minWidth,
                      maxWidth: maxWidth,
                      onSelected: (value, label) {
                        widget.controller.text = label;
                        widget.onSelected(value);
                        _closeOverlay();
                      },
                      filter: widget.filter,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeOverlay() {
    if (!mounted) return;
    _animCtrl.reverse().then((_) {
      if (!mounted) return;
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
    setState(() => _isOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggle,
        child: ExcludeFocus(
          child: DesktopTextField(
            hint: widget.hint,
            label: widget.label,
            width: widget.width,
            controller: widget.controller,
            isDropdown: true,
          ),
        ),
      ),
    );
  }
}

class _DesktopPickerOverlay<T> extends StatefulWidget {
  final List<DesktopPickerItem<T>> items;
  final double minWidth;
  final double maxWidth;
  final void Function(T value, String label) onSelected;
  final bool Function(T value, String query)? filter;

  const _DesktopPickerOverlay({
    required this.items,
    required this.minWidth,
    required this.maxWidth,
    required this.onSelected,
    this.filter,
  });

  @override
  State<_DesktopPickerOverlay<T>> createState() => _DesktopPickerOverlayState<T>();
}

class _DesktopPickerOverlayState<T> extends State<_DesktopPickerOverlay<T>> {
  final _searchCtrl = TextEditingController();
  List<DesktopPickerItem<T>> _filtered = [];
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    if (widget.items.length > 8) _showSearch = true;
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = widget.items;
      } else {
        _filtered = widget.items.where((item) {
          if (widget.filter != null) return widget.filter!(item.value, q);
          return item.label.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minWidth: widget.minWidth,
        maxWidth: widget.maxWidth,
        maxHeight: 360,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Қидириш...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppDesign.primaryBlue.withValues(alpha: 0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: const Color(0xFFE0E0E0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: AppDesign.primaryBlue, width: 1.5),
                    ),
                  ),
                ),
              ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final item = _filtered[index];
                  return _PickerItemWidget<T>(
                    item: item,
                    onTap: () => widget.onSelected(item.value, item.label),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerItemWidget<T> extends StatefulWidget {
  final DesktopPickerItem<T> item;
  final VoidCallback onTap;

  const _PickerItemWidget({required this.item, required this.onTap});

  @override
  State<_PickerItemWidget<T>> createState() => _PickerItemWidgetState<T>();
}

class _PickerItemWidgetState<T> extends State<_PickerItemWidget<T>> {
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
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                        fontSize: 11,
                        color: AppDesign.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

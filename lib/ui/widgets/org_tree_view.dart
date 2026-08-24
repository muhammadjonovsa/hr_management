import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/design_system.dart';
import '../../core/org/org_tree.dart';
import '../../core/org/org_tree_connector_painter.dart';
import '../../core/org/org_tree_controller.dart';

const double _kMinScale = 0.15;
const double _kMaxScale = 3.0;

/// Interactive, animated organization chart.
///
/// Layout and hierarchy come from [OrgTreeController]; this widget only
/// renders positions, animates transitions and handles gestures.
class OrgTreeView extends StatefulWidget {
  final OrgTreeController controller;
  final int? highlightEmployeeId;
  final ValueChanged<int>? onViewProfile;
  final ValueChanged<int>? onEditEmployee;
  final ValueChanged<int>? onViewDocuments;
  final ValueChanged<int>? onTransferEmployee;
  final ValueChanged<int>? onVacation;
  final ValueChanged<int>? onAwards;
  final ValueChanged<int>? onDisciplinary;
  final ValueChanged<int>? onMedicalHistory;
  final ValueChanged<int>? onDeleteEmployee;

  const OrgTreeView({
    super.key,
    required this.controller,
    this.highlightEmployeeId,
    this.onViewProfile,
    this.onEditEmployee,
    this.onViewDocuments,
    this.onTransferEmployee,
    this.onVacation,
    this.onAwards,
    this.onDisciplinary,
    this.onMedicalHistory,
    this.onDeleteEmployee,
  });

  @override
  State<OrgTreeView> createState() => _OrgTreeViewState();
}

class _OrgTreeViewState extends State<OrgTreeView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  final TransformationController _transformation = TransformationController();
  Size _viewport = Size.zero;

  Map<int, OrgRect> _displayed = {};
  Map<int, Offset> _from = {};
  Map<int, Offset> _to = {};
  final Map<int, Offset> _leavingStart = {};
  final Map<int, Offset> _leavingEnd = {};
  final Set<int> _entering = {};
  int? _pendingHighlight;
  Timer? _highlightClearTimer;

  OrgTreeController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(_onTick)
      ..addStatusListener(_onAnimationStatus);
    _controller.addListener(_onControllerChanged);
    _pendingHighlight = widget.highlightEmployeeId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _beginTransition();
    });
  }

  @override
  void didUpdateWidget(OrgTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _controller.addListener(_onControllerChanged);
      _beginTransition();
    }
    if (oldWidget.highlightEmployeeId != widget.highlightEmployeeId &&
        widget.highlightEmployeeId != null) {
      _pendingHighlight = widget.highlightEmployeeId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToHighlight();
      });
    }
  }

  @override
  void dispose() {
    _highlightClearTimer?.cancel();
    _controller.removeListener(_onControllerChanged);
    _anim.dispose();
    _transformation.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _beginTransition();
    });
  }

  void _beginTransition() {
    final rects = _controller.rects;
    final to = <int, Offset>{};
    for (final entry in rects.entries) {
      to[entry.key] = Offset(entry.value.x, entry.value.y);
    }
    final parentOf = <int, int>{};
    for (final edge in _controller.edges) {
      parentOf[edge.to] = edge.from;
    }

    final from = <int, Offset>{};
    final entering = <int>{};
    final leavingStart = <int, Offset>{};
    final leavingEnd = <int, Offset>{};

    if (_displayed.isEmpty) {
      for (final entry in to.entries) {
        final parentId = parentOf[entry.key];
        from[entry.key] =
            parentId != null ? (to[parentId] ?? entry.value) : entry.value;
        entering.add(entry.key);
      }
    } else {
      for (final entry in to.entries) {
        final id = entry.key;
        if (_displayed.containsKey(id)) {
          from[id] = Offset(_displayed[id]!.x, _displayed[id]!.y);
        } else {
          final parentId = parentOf[id];
          final parentRect = parentId != null ? rects[parentId] : null;
          from[id] = parentRect != null
              ? Offset(parentRect.x, parentRect.y)
              : entry.value;
          entering.add(id);
        }
      }
      for (final id in _displayed.keys) {
        if (!to.containsKey(id)) {
          final parentId = parentOf[id];
          final parentRect = parentId != null ? rects[parentId] : null;
          leavingStart[id] = Offset(_displayed[id]!.x, _displayed[id]!.y);
          leavingEnd[id] = parentRect != null
              ? Offset(parentRect.x, parentRect.y)
              : Offset(_displayed[id]!.x, _displayed[id]!.y);
        }
      }
    }

    _from = from;
    _to = to;
    _entering
      ..clear()
      ..addAll(entering);
    _leavingStart
      ..clear()
      ..addAll(leavingStart);
    _leavingEnd
      ..clear()
      ..addAll(leavingEnd);
    _anim.forward(from: 0);
  }

  void _onTick() {
    final t = Curves.easeInOut.transform(_anim.value);
    final rects = <int, OrgRect>{};
    _to.forEach((id, end) {
      final start = _from[id] ?? end;
      final pos = Offset.lerp(start, end, t)!;
      rects[id] = OrgRect(pos.dx, pos.dy, kOrgNodeWidth, kOrgNodeHeight);
    });
    _leavingStart.forEach((id, start) {
      final end = _leavingEnd[id] ?? start;
      final pos = Offset.lerp(start, end, t)!;
      rects[id] = OrgRect(pos.dx, pos.dy, kOrgNodeWidth, kOrgNodeHeight);
    });
    setState(() => _displayed = rects);
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _leavingStart.clear();
      _leavingEnd.clear();
      if (_pendingHighlight != null) {
        final nodeId = _pendingHighlight;
        _pendingHighlight = null;
        _scrollToNode(nodeId!);
      }
    }
  }

  // -- Transform helpers ----------------------------------------------------

  void _applyTransform(double scale, double tx, double ty) {
    _transformation.value = Matrix4.identity()
      ..setTranslationRaw(tx, ty, 0)
      ..scaleByDouble(scale, scale, scale, 1);
  }

  void _zoomBy(double factor) {
    if (_viewport == Size.zero) return;
    final m = _transformation.value;
    final s1 = m.getMaxScaleOnAxis();
    final s2 = (s1 * factor).clamp(_kMinScale, _kMaxScale);
    final t = m.getTranslation();
    final center = Offset(_viewport.width / 2, _viewport.height / 2);
    final cx = (center.dx - t.x) / s1;
    final cy = (center.dy - t.y) / s1;
    _applyTransform(s2, center.dx - s2 * cx, center.dy - s2 * cy);
  }

  void _fitToCanvas() {
    if (_viewport == Size.zero || _controller.totalWidth <= 0) return;
    final scale = math
        .min(_viewport.width / _controller.totalWidth,
            _viewport.height / _controller.totalHeight)
        .clamp(_kMinScale, _kMaxScale);
    final tx = (_viewport.width - _controller.totalWidth * scale) / 2;
    final ty = (_viewport.height - _controller.totalHeight * scale) / 2;
    _applyTransform(scale, tx, ty);
  }

  void _scrollToNode(int nodeId) {
    final rect = _controller.rects[nodeId];
    if (rect == null || _viewport == Size.zero) return;
    final scale = 1.0;
    final tx = _viewport.width / 2 - rect.centerX * scale;
    final ty = _viewport.height / 2 - rect.centerY * scale;
    _applyTransform(scale, tx, ty);
    _highlightClearTimer?.cancel();
    setState(() => _highlightedNodeId = nodeId);
    _highlightClearTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _highlightedNodeId = null);
    });
  }

  void _scrollToHighlight() {
    final id = widget.highlightEmployeeId;
    if (id == null) return;
    final node = _controller.root?.findByEmployeeId(id);
    if (node == null) return;
    _controller.revealEmployee(id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollToNode(node.nodeId);
    });
  }

  int? _highlightedNodeId;

  // -- Gestures / actions ---------------------------------------------------

  void _showContextMenu(OrgTreeNode node, BuildContext nodeContext) {
    if (!node.isEmployee) return;
    final box = nodeContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final pos = box.localToGlobal(Offset.zero);

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
          pos.dx, pos.dy + node.h, pos.dx + 220, pos.dy + node.h + 240),
      items: [
        PopupMenuItem(
            value: 'view',
            child: _ContextMenuItem(Icons.person, 'Ходимни кўриш')),
        PopupMenuItem(
            value: 'edit', child: _ContextMenuItem(Icons.edit, 'Таҳрирлаш')),
        PopupMenuItem(
            value: 'transfer',
            child: _ContextMenuItem(Icons.swap_horiz, 'Бошқа бўлимга ўтказиш')),
        PopupMenuItem(
            value: 'documents',
            child: _ContextMenuItem(Icons.folder, 'Ҳужжатлар')),
        PopupMenuItem(
            value: 'vacation',
            child: _ContextMenuItem(Icons.beach_access, 'Таътил')),
        PopupMenuItem(
            value: 'awards',
            child: _ContextMenuItem(Icons.emoji_events, 'Мукофотлар')),
        PopupMenuItem(
            value: 'disciplinary',
            child: _ContextMenuItem(Icons.gavel, 'Жазолар')),
        PopupMenuItem(
            value: 'medical',
            child: _ContextMenuItem(Icons.local_hospital, 'Тиббий маълумотлар')),
        PopupMenuItem(
            value: 'delete',
            child: _ContextMenuItem(Icons.delete, 'Ўчириш')),
      ],
    ).then((result) {
      if (result == null || !mounted) return;
      final id = node.employeeId!;
      switch (result) {
        case 'view':
          widget.onViewProfile?.call(id);
        case 'edit':
          widget.onEditEmployee?.call(id);
        case 'transfer':
          widget.onTransferEmployee?.call(id);
        case 'documents':
          widget.onViewDocuments?.call(id);
        case 'vacation':
          widget.onVacation?.call(id);
        case 'awards':
          widget.onAwards?.call(id);
        case 'disciplinary':
          widget.onDisciplinary?.call(id);
        case 'medical':
          widget.onMedicalHistory?.call(id);
        case 'delete':
          widget.onDeleteEmployee?.call(id);
      }
    });
  }

  // -- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final showStatic = _displayed.isEmpty;
    final rects = showStatic ? _controller.rects : _displayed;
    final nodes = _controller.root == null
        ? const <OrgTreeNode>[]
        : rects.keys
            .map((id) => _controller.root!.findById(id))
            .whereType<OrgTreeNode>()
            .toList();
    final animT = Curves.easeInOut.transform(_anim.value);

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewport = constraints.biggest;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _transformation,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(200),
                minScale: _kMinScale,
                maxScale: _kMaxScale,
                clipBehavior: Clip.none,
                child: SizedBox(
                  width: math.max(_controller.totalWidth, 1),
                  height: math.max(_controller.totalHeight, 1),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: OrgTreeConnectorPainter(
                            rects: rects,
                            edges: _controller.edges,
                            progress: showStatic ? 0 : animT,
                          ),
                        ),
                      ),
                      for (final node in nodes)
                        _buildNode(node, rects[node.nodeId]!, showStatic, animT),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _buildToolbar(),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: _buildLegend(),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNode(
      OrgTreeNode node, OrgRect rect, bool showStatic, double animT) {
    final isLeaving = _leavingStart.containsKey(node.nodeId);
    final isEntering = _entering.contains(node.nodeId);
    final opacity = showStatic
        ? 0.0
        : (isLeaving
            ? (1 - animT).clamp(0.0, 1.0)
            : (isEntering ? animT : 1.0));

    return Positioned(
      left: rect.x,
      top: rect.y,
      width: rect.w,
      height: rect.h,
      child: Opacity(
        opacity: opacity,
        child: _OrgNodeCard(
          node: node,
          isExpanded: !_controller.isCollapsed(node.nodeId),
          isHighlighted:
              node.employeeId != null && node.employeeId == widget.highlightEmployeeId ||
                  node.nodeId == _highlightedNodeId,
          onTap: () => _controller.toggle(node.nodeId),
          onSecondaryTapUp: (ctx) => _showContextMenu(node, ctx),
          onDoubleTap: node.isEmployee ? () => widget.onViewProfile?.call(node.employeeId!) : null,
          onHoverStart: (ctx) => _showHoverCard(node, ctx),
          onHoverEnd: () => _removeHoverOverlay(),
        ),
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesign.borderColor),
        boxShadow: AppDesign.buttonShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToolbarButton(
            icon: Icons.remove,
            tooltip: 'Узоқлаштириш',
            onTap: () => _zoomBy(1 / 1.2),
          ),
          _ToolbarButton(
            icon: Icons.add,
            tooltip: 'Узоқлаштириш',
            onTap: () => _zoomBy(1.2),
          ),
          _ToolbarButton(
            icon: Icons.fit_screen,
            tooltip: 'Тўлиқ кўриниш',
            onTap: _fitToCanvas,
          ),
          _ToolbarButton(
            icon: Icons.center_focus_strong,
            tooltip: 'Марказ',
            onTap: () => _applyTransform(1.0, 0, 0),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppDesign.borderColor),
        boxShadow: AppDesign.buttonShadow,
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          _legendItem(kOrgDepthColors[0], 'Юқори унвон'),
          _legendItem(kOrgDepthColors[1], 'Урта унвон'),
          _legendItem(kOrgDepthColors[2], 'Қуйи унвон'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(fontSize: 11, color: AppDesign.textMuted)),
      ],
    );
  }

  // -- Hover card -----------------------------------------------------------

  OverlayEntry? _hoverOverlay;
  Timer? _hoverTimer;

  void _showHoverCard(OrgTreeNode node, BuildContext nodeContext) {
    if (!node.isEmployee) return;
    _hoverTimer?.cancel();
    _hoverTimer = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      _openHoverCard(node, nodeContext);
    });
  }

  void _removeHoverOverlay() {
    _hoverTimer?.cancel();
    _hoverOverlay?.remove();
    _hoverOverlay = null;
  }

  void _openHoverCard(OrgTreeNode node, BuildContext nodeContext) {
    _hoverOverlay?.remove();
    final box = nodeContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final pos = box.localToGlobal(Offset.zero);
    final size = box.size;

    final screen = MediaQuery.of(context).size;
    final cardW = 300.0;
    final cardH = 380.0;
    final showAbove = pos.dy + size.height + cardH + 20 > screen.height;
    final cardY =
        showAbove ? pos.dy - cardH - 8 : pos.dy + size.height + 8;
    final cardX = (pos.dx + cardW + 20 > screen.width)
        ? pos.dx - cardW + size.width
        : pos.dx;

    _hoverOverlay = OverlayEntry(
      builder: (_) => _OrgHoverCard(
        node: node,
        left: cardX.clamp(8.0, math.max(8.0, screen.width - cardW - 8.0)),
        top: cardY.clamp(8.0, math.max(8.0, screen.height - cardH - 8.0)),
        onViewProfile: () {
          _removeHoverOverlay();
          widget.onViewProfile?.call(node.employeeId!);
        },
        onEditEmployee: () {
          _removeHoverOverlay();
          widget.onEditEmployee?.call(node.employeeId!);
        },
        onViewDocuments: () {
          _removeHoverOverlay();
          widget.onViewDocuments?.call(node.employeeId!);
        },
        onContact: () {
          _removeHoverOverlay();
          _showContactDialog(node);
        },
        onDelete: () {
          _removeHoverOverlay();
          widget.onDeleteEmployee?.call(node.employeeId!);
        },
      ),
    );
    Overlay.of(context).insert(_hoverOverlay!);
  }

  void _showContactDialog(OrgTreeNode node) {
    final emp = node.employee;
    if (emp == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Алоқа маълумотлари'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Тел: ${emp.phone.isNotEmpty ? emp.phone : "Кўрсатилмаган"}'),
            const SizedBox(height: 4),
            Text('Email: ${emp.email.isNotEmpty ? emp.email : "Кўрсатилмаган"}'),
            const SizedBox(height: 4),
            Text('Манзил: ${emp.address.isNotEmpty ? emp.address : "Кўрсатилмаган"}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Ёпиш')),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, size: 18, color: AppDesign.primaryBlue),
        onPressed: onTap,
      ),
    );
  }
}

class _ContextMenuItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ContextMenuItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppDesign.primaryBlue),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _OrgNodeCard extends StatefulWidget {
  final OrgTreeNode node;
  final bool isExpanded;
  final bool isHighlighted;
  final VoidCallback onTap;
  final ValueChanged<BuildContext>? onSecondaryTapUp;
  final VoidCallback? onDoubleTap;
  final ValueChanged<BuildContext>? onHoverStart;
  final VoidCallback? onHoverEnd;

  const _OrgNodeCard({
    required this.node,
    required this.isExpanded,
    required this.isHighlighted,
    required this.onTap,
    this.onSecondaryTapUp,
    this.onDoubleTap,
    this.onHoverStart,
    this.onHoverEnd,
  });

  @override
  State<_OrgNodeCard> createState() => _OrgNodeCardState();
}

class _OrgNodeCardState extends State<_OrgNodeCard> {
  bool _hovered = false;

  Widget _buildSubtitle(OrgTreeNode node) {
    final phone = node.isEmployee ? (node.employee?.phone ?? '') : '';
    if (phone.isNotEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            node.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.2,
              color: AppDesign.textDark,
            ),
          ),
          Text(
            phone,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, height: 1.2, color: AppDesign.textMuted),
          ),
        ],
      );
    }
    return Text(
      node.subtitle,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: node.subtitle.isEmpty || node.subtitle == 'F.I.O.'
            ? AppDesign.textMuted.withValues(alpha: 0.6)
            : AppDesign.textDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final color = orgDepthColor(node.depth);
    final borderColor = widget.isHighlighted
        ? AppDesign.successGreen
        : _hovered
            ? color
            : color.withValues(alpha: 0.35);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (!_hovered) {
          setState(() => _hovered = true);
          widget.onHoverStart?.call(context);
        }
      },
      onExit: (_) {
        if (_hovered) {
          setState(() => _hovered = false);
          widget.onHoverEnd?.call();
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onSecondaryTapUp: widget.node.isEmployee && widget.onSecondaryTapUp != null
            ? (_) => widget.onSecondaryTapUp!(context)
            : null,
        onDoubleTap: widget.node.isEmployee ? widget.onDoubleTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: borderColor,
              width: widget.isHighlighted ? 2.5 : (_hovered ? 2.0 : 1.0),
            ),
            boxShadow: _hovered || widget.isHighlighted
                ? [
                    BoxShadow(
                      color: (widget.isHighlighted
                              ? AppDesign.successGreen
                              : color)
                          .withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Column(
              children: [
                Container(
                  height: kOrgHeaderHeight,
                  width: double.infinity,
                  color: color,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          node.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      if (node.children.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Icon(
                            widget.isExpanded
                                ? Icons.expand_more
                                : Icons.chevron_right,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person,
                            size: 13,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildSubtitle(node),
                        ),
                      ],
                    ),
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

class _OrgHoverCard extends StatelessWidget {
  final OrgTreeNode node;
  final double left;
  final double top;
  final VoidCallback? onViewProfile;
  final VoidCallback? onEditEmployee;
  final VoidCallback? onViewDocuments;
  final VoidCallback? onContact;
  final VoidCallback? onDelete;

  const _OrgHoverCard({
    required this.node,
    required this.left,
    required this.top,
    this.onViewProfile,
    this.onEditEmployee,
    this.onViewDocuments,
    this.onContact,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final emp = node.employee;
    return Positioned(
      left: left,
      top: top,
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppDesign.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.person,
                        size: 22, color: AppDesign.primaryBlue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(node.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppDesign.textDark)),
                        if (emp != null)
                          Text(emp.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12, color: AppDesign.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (emp != null) ...[
                _detailRow('Бўлим', emp.departmentNameStr),
                _detailRow('Тел', emp.phone),
                _detailRow('Email', emp.email),
                _detailRow('Ҳолат', _statusLabel(emp.status)),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _hoverButton('Профиль', Icons.person, onViewProfile),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _hoverButton('Таҳрир', Icons.edit, onEditEmployee),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child:
                        _hoverButton('Ҳужжат', Icons.folder, onViewDocuments),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _hoverButton('Алоқа', Icons.phone, onContact),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _hoverButton('Ўчириш', Icons.delete, onDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    final v = value.isNotEmpty ? value : 'Кўрсатилмаган';
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(fontSize: 11, color: AppDesign.textMuted)),
          Flexible(
            child: Text(v,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppDesign.textDark)),
          ),
        ],
      ),
    );
  }

  Widget _hoverButton(String label, IconData icon, VoidCallback? onPressed) {
    return SizedBox(
      height: 32,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          side: BorderSide(color: AppDesign.primaryBlue.withValues(alpha: 0.3)),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: AppDesign.primaryBlue),
            const SizedBox(width: 3),
            Text(label,
                style:
                    TextStyle(fontSize: 10, color: AppDesign.primaryBlue)),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'active':
        return 'Фаол';
      case 'vacation':
        return 'Таътилда';
      case 'sick_leave':
        return 'Касалда';
      case 'pensioner':
        return 'Таътилда';
      default:
        return status;
    }
  }
}

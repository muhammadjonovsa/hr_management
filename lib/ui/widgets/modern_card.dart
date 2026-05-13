import 'package:flutter/material.dart';
import '../core/design_system.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;

  const ModernCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24.0),
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDesign.borderRadiusCard,
        boxShadow: AppDesign.modernShadow,
      ),
      padding: padding,
      child: child,
    );
  }
}

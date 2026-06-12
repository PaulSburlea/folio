import 'package:flutter/material.dart';

class FolioCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? color;

  const FolioCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final result = Card(
      clipBehavior: Clip.antiAlias,
      color: color,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16),
        child: child,
      ),
    );

    if (onTap == null) return result;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: result,
    );
  }
}

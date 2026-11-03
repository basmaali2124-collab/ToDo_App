import 'package:flutter/material.dart';
import 'package:to_do_app/core/theme/app_palette.dart';

class SectionCard extends StatelessWidget {
  final List<Widget> children;
  final Color? color;
  final Color? borderColor;

  const SectionCard({
    super.key,
    required this.children,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color ?? context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';

/// Container base no estilo Neobrutalism com borda preta sólida e sombra dura sem blur.
class NbBox extends StatelessWidget {
  const NbBox({
    super.key,
    required this.child,
    this.color = NbColors.white,
    this.padding = const EdgeInsets.all(12),
    this.shadow = 6,
    this.radius = 14,
    this.borderWidth = 3,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double shadow;
  final double radius;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: NbColors.ink, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: NbColors.ink,
            offset: Offset(shadow, shadow),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }
}

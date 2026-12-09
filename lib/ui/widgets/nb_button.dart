import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';

/// Botão no estilo Neobrutalism com feedback tátil de pressão sobre a sombra.
class NbButton extends StatefulWidget {
  const NbButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.depth = 5,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    this.fontSize = 16,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final double depth;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  @override
  State<NbButton> createState() => _NbButtonState();
}

class _NbButtonState extends State<NbButton> {
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  @override
  void didUpdateWidget(covariant NbButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _pressed) {
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPressed = _pressed && _enabled;
    final offset = isPressed ? widget.depth : 0.0;

    return MouseRegion(
      cursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: _enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onTap?.call();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 70),
          transform: Matrix4.translationValues(offset, offset, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: NbColors.ink, width: 3),
            boxShadow: [
              BoxShadow(
                color: NbColors.ink,
                offset: isPressed
                    ? Offset.zero
                    : Offset(widget.depth, widget.depth),
                blurRadius: 0,
              ),
            ],
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';

/// Botão Neobrutalism amarelo com "?" para abrir o modal "Como jogar?".
class HowToPlayButton extends StatefulWidget {
  const HowToPlayButton({
    super.key,
    required this.onTap,
    this.size = 48,
    this.depth = 4,
  });

  final VoidCallback onTap;
  final double size;
  final double depth;

  @override
  State<HowToPlayButton> createState() => _HowToPlayButtonState();
}

class _HowToPlayButtonState extends State<HowToPlayButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? widget.depth : 0.0;

    return Semantics(
      button: true,
      label: 'Como jogar',
      child: Tooltip(
        message: 'Como jogar?',
        triggerMode: TooltipTriggerMode.manual,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onTap();
            },
            child: Padding(
              // Mantém a mesma caixa externa do SoundToggleButton para alinhamento simétrico.
              padding: const EdgeInsets.only(right: 8, bottom: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 70),
                transform: Matrix4.translationValues(offset, offset, 0),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: NbColors.board,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: NbColors.ink, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: NbColors.ink,
                      offset: _pressed
                          ? Offset.zero
                          : Offset(widget.depth, widget.depth),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '?',
                    style: TextStyle(
                      fontSize: widget.size * 0.58,
                      fontWeight: FontWeight.w900,
                      color: NbColors.ink,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

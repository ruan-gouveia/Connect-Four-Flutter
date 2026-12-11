import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';

/// Botão Neobrutalism de liga/desliga som com badge inclinado ON/OFF.
class SoundToggleButton extends StatefulWidget {
  const SoundToggleButton({
    super.key,
    required this.isSoundEnabled,
    required this.onToggle,
    this.size = 48,
    this.depth = 4,
  });

  final bool isSoundEnabled;
  final VoidCallback onToggle;
  final double size;
  final double depth;

  @override
  State<SoundToggleButton> createState() => _SoundToggleButtonState();
}

class _SoundToggleButtonState extends State<SoundToggleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? widget.depth : 0.0;
    final fillColor = widget.isSoundEnabled ? NbColors.mint : NbColors.white;
    final iconData = widget.isSoundEnabled
        ? Icons.volume_up_rounded
        : Icons.volume_off_rounded;
    final badgeLabel = widget.isSoundEnabled ? 'ON' : 'OFF';

    return Semantics(
      button: true,
      toggled: widget.isSoundEnabled,
      label: widget.isSoundEnabled ? 'Desativar som' : 'Ativar som',
      child: Tooltip(
        message: widget.isSoundEnabled ? 'Som ligado' : 'Som desligado',
        triggerMode: TooltipTriggerMode.manual,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) {
              setState(() => _pressed = false);
              widget.onToggle();
            },
            child: Padding(
              // Reserva folga para o badge inclinado e a sombra dura sem overflow.
              padding: const EdgeInsets.only(right: 8, bottom: 6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 70),
                transform: Matrix4.translationValues(offset, offset, 0),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        color: fillColor,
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
                        child: Icon(
                          iconData,
                          color: NbColors.ink,
                          size: widget.size * 0.56,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -8,
                      bottom: -6,
                      child: Transform.rotate(
                        angle: 0.08,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: NbColors.board,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: NbColors.ink, width: 2.5),
                            boxShadow: const [
                              BoxShadow(
                                color: NbColors.ink,
                                offset: Offset(2, 2),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            badgeLabel,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: NbColors.ink,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

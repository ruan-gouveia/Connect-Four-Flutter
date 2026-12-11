import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

/// Exibe o modal Neobrutalism "Como jogar?".
///
/// Retorna `true` quando fechado pelo botão "Entendi!" e `null` quando fechado
/// pela tecla `Esc` ou tocando fora do card.
Future<bool?> showHowToPlayModal({required BuildContext context}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar instruções de como jogar',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, _) {
      return HowToPlayModal(
        onDismissButton: () => Navigator.of(dialogContext).pop(true),
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final scale = Tween<double>(begin: 0.86, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}

/// Conteúdo visual do modal "Como jogar?" no padrão Neobrutalism.
class HowToPlayModal extends StatefulWidget {
  const HowToPlayModal({
    super.key,
    required this.onDismissButton,
  });

  final VoidCallback onDismissButton;

  @override
  State<HowToPlayModal> createState() => _HowToPlayModalState();
}

class _HowToPlayModalState extends State<HowToPlayModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;

  static const _steps = <String>[
    'Você joga de vermelho e começa. A CPU joga de azul.',
    'Toque numa coluna (ou use as teclas 1 a 7) e a ficha cai até a casa livre mais baixa.',
    'Alinhe 4 fichas da sua cor na horizontal, vertical ou diagonal para vencer.',
    'Se as 42 casas forem preenchidas sem ninguém alinhar 4, é empate.',
  ];

  static const _discColors = <Color>[
    NbColors.humanRed,
    NbColors.cpuBlue,
    NbColors.humanRed,
    NbColors.cpuBlue,
  ];

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Material(
              color: Colors.transparent,
              child: Padding(
                // Espaço reservado para o adesivo inclinado no topo e a sombra dura.
                padding: const EdgeInsets.only(top: 28, right: 8, bottom: 8),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 44, 20, 22),
                      decoration: BoxDecoration(
                        color: NbColors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: NbColors.ink, width: 3.5),
                        boxShadow: const [
                          BoxShadow(
                            color: NbColors.ink,
                            offset: Offset(8, 8),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 4 fichas alternadas (vermelho/azul) pulando em fila
                          SizedBox(
                            height: 44,
                            child: AnimatedBuilder(
                              animation: _bounceController,
                              builder: (context, _) {
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: List.generate(_discColors.length, (
                                    index,
                                  ) {
                                    // Onda em fila: cada ficha salta suavemente em sequência.
                                    final phase =
                                        (_bounceController.value -
                                            index * 0.14) %
                                        1.0;
                                    final wave = phase < 0.45
                                        ? math.sin((phase / 0.45) * math.pi)
                                        : 0.0;
                                    final jumpY = -10.0 * wave;

                                    return Padding(
                                      padding: EdgeInsets.only(
                                        left: index == 0 ? 0 : 8,
                                      ),
                                      child: Transform.translate(
                                        offset: Offset(0, jumpY),
                                        child: Container(
                                          key: Key('how_to_play_disc_$index'),
                                          width: 30,
                                          height: 30,
                                          decoration: BoxDecoration(
                                            color: _discColors[index],
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: NbColors.ink,
                                              width: 3,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 4 passos numerados em círculos menta
                          for (var i = 0; i < _steps.length; i++) ...[
                            _RuleStepRow(number: i + 1, text: _steps[i]),
                            if (i < _steps.length - 1)
                              const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 20),

                          // Botão "Entendi!" em verde-menta
                          SizedBox(
                            width: double.infinity,
                            child: NbButton(
                              label: 'Entendi!',
                              color: NbColors.mint,
                              depth: 5,
                              fontSize: 17,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              onTap: widget.onDismissButton,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Adesivo amarelo inclinado "Como jogar?" no topo
                    Positioned(
                      top: -28,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Transform.rotate(
                          angle: -0.04,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: NbColors.board,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: NbColors.ink,
                                width: 3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: NbColors.ink,
                                  offset: Offset(5, 5),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Como jogar?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: NbColors.ink,
                                  letterSpacing: 0.4,
                                ),
                              ),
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

class _RuleStepRow extends StatelessWidget {
  const _RuleStepRow({
    required this.number,
    required this.text,
  });

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: NbColors.mint,
            shape: BoxShape.circle,
            border: Border.all(color: NbColors.ink, width: 2.5),
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: NbColors.ink,
                height: 1.0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: NbColors.ink,
                height: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

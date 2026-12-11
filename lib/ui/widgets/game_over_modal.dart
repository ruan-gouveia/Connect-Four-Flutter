import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

/// Ações retornadas pelo modal de fim de partida.
enum GameOverModalAction { playAgain, viewBoard }

/// Exibe o modal Neobrutalism de fim de partida (vitória, derrota ou empate).
///
/// Fecha ao pressionar `Esc`, tocar fora do card ou escolher uma das ações.
Future<GameOverModalAction?> showGameOverModal({
  required BuildContext context,
  required Player winner,
  required int moves,
  required int humanWins,
  required int draws,
  required int cpuWins,
}) {
  return showGeneralDialog<GameOverModalAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar resultado da partida',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, _, _) {
      return GameOverModal(
        winner: winner,
        moves: moves,
        humanWins: humanWins,
        draws: draws,
        cpuWins: cpuWins,
        onPlayAgain: () =>
            Navigator.of(dialogContext).pop(GameOverModalAction.playAgain),
        onViewBoard: () =>
            Navigator.of(dialogContext).pop(GameOverModalAction.viewBoard),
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

/// Conteúdo visual do modal Neobrutalism de fim de partida.
class GameOverModal extends StatelessWidget {
  const GameOverModal({
    super.key,
    required this.winner,
    required this.moves,
    required this.humanWins,
    required this.draws,
    required this.cpuWins,
    required this.onPlayAgain,
    required this.onViewBoard,
  });

  final Player winner;
  final int moves;
  final int humanWins;
  final int draws;
  final int cpuWins;
  final VoidCallback onPlayAgain;
  final VoidCallback onViewBoard;

  String get _stickerTitle => switch (winner) {
    Player.human => 'Você venceu!',
    Player.cpu => 'A CPU venceu!',
    Player.none => 'Empate!',
  };

  Color get _stickerColor => switch (winner) {
    Player.human => NbColors.mint,
    Player.cpu => NbColors.pink,
    Player.none => NbColors.board,
  };

  String get _subtitle => switch (winner) {
    Player.human => 'Quatro em linha em $moves jogadas. Mandou bem!',
    Player.cpu => 'Quase! Tente outra estratégia na próxima.',
    Player.none => 'Tabuleiro cheio! Partida super equilibrada.',
  };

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
                      padding: const EdgeInsets.fromLTRB(20, 46, 20, 22),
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
                          Text(
                            _subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: NbColors.ink,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: _MiniScoreCard(
                                  label: 'Você',
                                  value: humanWins,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _MiniScoreCard(
                                  label: 'Empates',
                                  value: draws,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _MiniScoreCard(
                                  label: 'CPU',
                                  value: cpuWins,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: NbButton(
                                  label: 'Jogar de novo',
                                  color: NbColors.mint,
                                  depth: 5,
                                  fontSize: 16,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 10,
                                  ),
                                  onTap: onPlayAgain,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: NbButton(
                                  label: 'Ver tabuleiro',
                                  color: NbColors.white,
                                  depth: 5,
                                  fontSize: 16,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                    horizontal: 10,
                                  ),
                                  onTap: onViewBoard,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: -28,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 330),
                        child: Transform.rotate(
                          angle: -0.04,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _stickerColor,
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
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _stickerTitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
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

class _MiniScoreCard extends StatelessWidget {
  const _MiniScoreCard({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: NbColors.board,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: NbColors.ink, width: 2.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: NbColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: NbColors.ink,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

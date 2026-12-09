import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Banner dinâmico de status exibindo turno atual ou resultado da partida.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.isGameOver,
    required this.isCpuThinking,
    required this.winner,
  });

  final bool isGameOver;
  final bool isCpuThinking;
  final Player winner;

  @override
  Widget build(BuildContext context) {
    final (String text, Color color) = switch ((
      isGameOver,
      winner,
      isCpuThinking,
    )) {
      (true, Player.human, _) => ('Você venceu!', NbColors.mint),
      (true, Player.cpu, _) => ('A CPU venceu!', NbColors.pink),
      (true, _, _) => ('Empate! Tabuleiro cheio.', NbColors.board),
      (false, _, true) => ('CPU pensando...', NbColors.white),
      _ => ('Sua vez: toque numa coluna', NbColors.white),
    };

    return SizedBox(
      width: double.infinity,
      child: NbBox(
        color: color,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

/// Barra inferior com ações rápidas para iniciar nova partida ou zerar o placar.
class ActionButtonsRow extends StatelessWidget {
  const ActionButtonsRow({
    super.key,
    required this.onNewGame,
    required this.onResetScore,
  });

  final VoidCallback onNewGame;
  final VoidCallback onResetScore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: NbButton(
            label: 'Nova partida',
            color: NbColors.mint,
            onTap: onNewGame,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: NbButton(
            label: 'Zerar placar',
            color: NbColors.white,
            onTap: onResetScore,
          ),
        ),
      ],
    );
  }
}

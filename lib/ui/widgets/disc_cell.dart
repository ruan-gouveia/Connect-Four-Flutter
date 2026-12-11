import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/constants/game_constants.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/player.dart';

/// Célula do tabuleiro 7x6 responsável por renderizar a ficha, prévia e queda animada.
class DiscCell extends StatelessWidget {
  const DiscCell({
    super.key,
    required this.row,
    required this.cellSize,
    required this.player,
    required this.isWinningCell,
    required this.animateDrop,
    required this.moveKey,
    this.isPreview = false,
  });

  /// Cor da ficha fantasma (prévia de queda): vermelho suave e levemente apagado.
  static const Color previewColor = Color(0xFFFF9B8E);

  final int row;
  final double cellSize;
  final Player player;
  final bool isWinningCell;
  final bool animateDrop;
  final int moveKey;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final fill = switch (player) {
      Player.human => NbColors.humanRed,
      Player.cpu => NbColors.cpuBlue,
      Player.none => isPreview ? previewColor : NbColors.white,
    };

    final disc = Container(
      margin: EdgeInsets.all(cellSize * 0.07),
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(
          color: NbColors.ink,
          width: isWinningCell ? 5 : 3,
        ),
      ),
      child: isWinningCell
          ? Center(
              child: Container(
                width: cellSize * 0.26,
                height: cellSize * 0.26,
                decoration: BoxDecoration(
                  color: NbColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: NbColors.ink, width: 3),
                ),
              ),
            )
          : null,
    );

    if (animateDrop && player != Player.none) {
      return TweenAnimationBuilder<double>(
        key: ValueKey('drop_$moveKey'),
        tween: Tween(begin: -(row + 1.0), end: 0.0),
        duration: Duration(
          milliseconds:
              GameConstants.baseDropDurationMs +
              row * GameConstants.perRowDropDurationMs,
        ),
        curve: Curves.bounceOut,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, t * cellSize),
          child: child,
        ),
        child: disc,
      );
    }

    return disc;
  }
}

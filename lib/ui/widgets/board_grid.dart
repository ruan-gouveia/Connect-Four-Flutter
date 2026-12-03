import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/constants/game_constants.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/logic/board_engine.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/disc_cell.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Grade interativa 7x6 no estilo Neobrutalism com suporte a toque e mouse.
class BoardGrid extends StatelessWidget {
  const BoardGrid({
    super.key,
    required this.board,
    required this.winCells,
    required this.lastMoveIndex,
    required this.movesCount,
    required this.onColumnTap,
    this.interactive = true,
  });

  final List<Player> board;
  final Set<int> winCells;
  final int lastMoveIndex;
  final int movesCount;
  final ValueChanged<int> onColumnTap;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    return NbBox(
      color: NbColors.board,
      padding: const EdgeInsets.all(8),
      radius: 18,
      shadow: 8,
      child: AspectRatio(
        aspectRatio: GameConstants.cols / GameConstants.rows,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellSize = constraints.maxWidth / GameConstants.cols;
            return ClipRect(
              child: Row(
                children: List.generate(GameConstants.cols, (col) {
                  return SizedBox(
                    width: cellSize,
                    child: MouseRegion(
                      cursor: interactive
                          ? SystemMouseCursors.click
                          : SystemMouseCursors.basic,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: interactive ? () => onColumnTap(col) : null,
                        child: Column(
                          children: List.generate(GameConstants.rows, (row) {
                            final idx = BoardEngine.indexOf(row, col);
                            return SizedBox(
                              width: cellSize,
                              height: cellSize,
                              child: DiscCell(
                                row: row,
                                cellSize: cellSize,
                                player: board[idx],
                                isWinningCell: winCells.contains(idx),
                                animateDrop: idx == lastMoveIndex,
                                moveKey: movesCount,
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          },
        ),
      ),
    );
  }
}

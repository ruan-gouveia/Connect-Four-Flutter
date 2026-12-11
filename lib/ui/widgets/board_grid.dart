import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/constants/game_constants.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/logic/board_engine.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/disc_cell.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Grade interativa 7x6 no estilo Neobrutalism com suporte a hover no mouse
/// e toque pressionado com arraste no celular, exibindo destaque da coluna e
/// prévia da casa onde a ficha vai cair.
class BoardGrid extends StatefulWidget {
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
  State<BoardGrid> createState() => _BoardGridState();
}

class _BoardGridState extends State<BoardGrid> {
  int? _hoveredCol;
  int? _activePointer;

  @override
  void didUpdateWidget(covariant BoardGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.interactive && _activePointer != null) {
      _activePointer = null;
    }
  }

  int? _columnFromPosition(Offset localPosition, Size gridSize) {
    if (localPosition.dx < 0 ||
        localPosition.dx >= gridSize.width ||
        localPosition.dy < 0 ||
        localPosition.dy >= gridSize.height) {
      return null;
    }
    final colWidth = gridSize.width / GameConstants.cols;
    return (localPosition.dx / colWidth).floor().clamp(
      0,
      GameConstants.cols - 1,
    );
  }

  void _setHoveredCol(int? col) {
    if (_hoveredCol != col) {
      setState(() => _hoveredCol = col);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCol = widget.interactive ? _hoveredCol : null;
    final previewRow = activeCol != null
        ? BoardEngine.dropRow(widget.board, activeCol)
        : -1;
    final validHighlightCol = previewRow >= 0 ? activeCol : null;

    return NbBox(
      color: NbColors.board,
      padding: const EdgeInsets.all(8),
      radius: 18,
      shadow: 8,
      child: AspectRatio(
        aspectRatio: GameConstants.cols / GameConstants.rows,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gridSize = constraints.biggest;
            final cellSize = constraints.maxWidth / GameConstants.cols;

            return ClipRect(
              child: MouseRegion(
                cursor:
                    widget.interactive &&
                        (_hoveredCol == null || validHighlightCol != null)
                    ? SystemMouseCursors.click
                    : SystemMouseCursors.basic,
                onHover: (event) {
                  if (!widget.interactive) return;
                  _setHoveredCol(
                    _columnFromPosition(event.localPosition, gridSize),
                  );
                },
                onExit: (_) {
                  if (_activePointer == null) {
                    _setHoveredCol(null);
                  }
                },
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (event) {
                    if (!widget.interactive) return;
                    _activePointer = event.pointer;
                    _setHoveredCol(
                      _columnFromPosition(event.localPosition, gridSize),
                    );
                  },
                  onPointerMove: (event) {
                    if (!widget.interactive ||
                        event.pointer != _activePointer) {
                      return;
                    }
                    _setHoveredCol(
                      _columnFromPosition(event.localPosition, gridSize),
                    );
                  },
                  onPointerUp: (event) {
                    if (event.pointer != _activePointer) return;
                    _activePointer = null;
                    final col = _columnFromPosition(
                      event.localPosition,
                      gridSize,
                    );
                    if (event.kind != PointerDeviceKind.mouse) {
                      _setHoveredCol(null);
                    } else {
                      _setHoveredCol(col);
                    }
                    if (widget.interactive && col != null) {
                      widget.onColumnTap(col);
                    }
                  },
                  onPointerCancel: (event) {
                    if (event.pointer != _activePointer) return;
                    _activePointer = null;
                    _setHoveredCol(null);
                  },
                  child: Row(
                    children: List.generate(GameConstants.cols, (col) {
                      final isColHighlighted = col == validHighlightCol;
                      return SizedBox(
                        width: cellSize,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 90),
                          decoration: BoxDecoration(
                            color: isColHighlighted
                                ? NbColors.ink.withValues(alpha: 0.13)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: List.generate(GameConstants.rows, (row) {
                              final idx = BoardEngine.indexOf(row, col);
                              final isPreview =
                                  isColHighlighted && row == previewRow;
                              return SizedBox(
                                width: cellSize,
                                height: cellSize,
                                child: DiscCell(
                                  row: row,
                                  cellSize: cellSize,
                                  player: widget.board[idx],
                                  isWinningCell: widget.winCells.contains(idx),
                                  animateDrop: idx == widget.lastMoveIndex,
                                  moveKey: widget.movesCount,
                                  isPreview: isPreview,
                                ),
                              );
                            }),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

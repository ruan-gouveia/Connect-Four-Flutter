import 'dart:async';

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/ui/widgets/action_buttons_row.dart';
import 'package:connect_four_flutter/ui/widgets/board_grid.dart';
import 'package:connect_four_flutter/ui/widgets/difficulty_selector.dart';
import 'package:connect_four_flutter/ui/widgets/header_title.dart';
import 'package:connect_four_flutter/ui/widgets/scoreboard_row.dart';
import 'package:connect_four_flutter/ui/widgets/status_banner.dart';

/// Tela principal do Lig 4 com layout adaptativo para retrato, paisagem e desktop/web.
class GamePage extends StatefulWidget {
  const GamePage({super.key, this.controller});

  final GameController? controller;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const double _portraitMaxWidth = 760;
  static const double _landscapeMaxWidth = 1120;
  static const double _minFullHeightPortrait = 600;

  late final GameController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GameController();
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final isWideLandscape =
                    (constraints.maxWidth > 720 &&
                        constraints.maxHeight < 680) ||
                    (constraints.maxWidth >= 560 &&
                        constraints.maxWidth > constraints.maxHeight * 1.2 &&
                        constraints.maxHeight < 520);

                if (isWideLandscape) {
                  return _buildLandscapeLayout(constraints);
                }
                return _buildPortraitLayout(constraints);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(BoxConstraints constraints) {
    final canFitWithoutScroll = constraints.maxHeight >= _minFullHeightPortrait;

    if (canFitWithoutScroll) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _portraitMaxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 22, 20),
            child: Column(
              children: [
                const HeaderTitle(),
                const SizedBox(height: 14),
                _buildScoreboard(),
                const SizedBox(height: 12),
                _buildDifficultySelector(),
                const SizedBox(height: 12),
                _buildStatusBanner(),
                const SizedBox(height: 16),
                Expanded(child: Center(child: _buildBoardGrid())),
                const SizedBox(height: 16),
                _buildActionButtons(),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 24, 22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _portraitMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HeaderTitle(),
              const SizedBox(height: 14),
              _buildScoreboard(),
              const SizedBox(height: 12),
              _buildDifficultySelector(),
              const SizedBox(height: 12),
              _buildStatusBanner(),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: _buildBoardGrid(),
              ),
              const SizedBox(height: 16),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(BoxConstraints constraints) {
    final effectiveWidth = constraints.maxWidth.clamp(0.0, _landscapeMaxWidth);
    final sidePanelWidth = (effectiveWidth * 0.42).clamp(240.0, 420.0);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _landscapeMaxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 22, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: sidePanelWidth,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 8, bottom: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HeaderTitle(),
                      const SizedBox(height: 12),
                      _buildScoreboard(),
                      const SizedBox(height: 10),
                      _buildDifficultySelector(),
                      const SizedBox(height: 10),
                      _buildStatusBanner(),
                      const SizedBox(height: 12),
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 8),
                    child: _buildBoardGrid(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreboard() {
    return ScoreboardRow(
      humanWins: _controller.humanWins,
      draws: _controller.draws,
      cpuWins: _controller.cpuWins,
    );
  }

  Widget _buildDifficultySelector() {
    return DifficultySelector(
      selected: _controller.difficulty,
      onChanged: _controller.setDifficulty,
    );
  }

  Widget _buildStatusBanner() {
    return StatusBanner(
      isGameOver: _controller.isGameOver,
      isCpuThinking: _controller.isCpuThinking,
      winner: _controller.winner,
    );
  }

  Widget _buildBoardGrid() {
    return BoardGrid(
      board: _controller.board,
      winCells: _controller.winCells,
      lastMoveIndex: _controller.lastMoveIndex,
      movesCount: _controller.moves,
      interactive: !_controller.isGameOver && !_controller.isCpuThinking,
      onColumnTap: _controller.playHumanColumn,
    );
  }

  Widget _buildActionButtons() {
    return ActionButtonsRow(
      onNewGame: _controller.newGame,
      onResetScore: _controller.resetScore,
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/ui/widgets/action_buttons_row.dart';
import 'package:connect_four_flutter/ui/widgets/board_grid.dart';
import 'package:connect_four_flutter/ui/widgets/difficulty_selector.dart';
import 'package:connect_four_flutter/ui/widgets/header_title.dart';
import 'package:connect_four_flutter/ui/widgets/scoreboard_row.dart';
import 'package:connect_four_flutter/ui/widgets/status_banner.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, this.controller});

  final GameController? controller;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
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
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HeaderTitle(),
                      const SizedBox(height: 16),
                      ScoreboardRow(
                        humanWins: _controller.humanWins,
                        draws: _controller.draws,
                        cpuWins: _controller.cpuWins,
                      ),
                      const SizedBox(height: 14),
                      DifficultySelector(
                        selected: _controller.difficulty,
                        onChanged: _controller.setDifficulty,
                      ),
                      const SizedBox(height: 14),
                      StatusBanner(
                        isGameOver: _controller.isGameOver,
                        isCpuThinking: _controller.isCpuThinking,
                        winner: _controller.winner,
                      ),
                      const SizedBox(height: 16),
                      BoardGrid(
                        board: _controller.board,
                        winCells: _controller.winCells,
                        lastMoveIndex: _controller.lastMoveIndex,
                        movesCount: _controller.moves,
                        interactive:
                            !_controller.isGameOver &&
                            !_controller.isCpuThinking,
                        onColumnTap: _controller.playHumanColumn,
                      ),
                      const SizedBox(height: 16),
                      ActionButtonsRow(
                        onNewGame: _controller.newGame,
                        onResetScore: _controller.resetScore,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

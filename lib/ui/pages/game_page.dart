import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/action_buttons_row.dart';
import 'package:connect_four_flutter/ui/widgets/board_grid.dart';
import 'package:connect_four_flutter/ui/widgets/difficulty_selector.dart';
import 'package:connect_four_flutter/ui/widgets/game_over_modal.dart';
import 'package:connect_four_flutter/ui/widgets/header_title.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_button.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_modal.dart';
import 'package:connect_four_flutter/ui/widgets/scoreboard_row.dart';
import 'package:connect_four_flutter/ui/widgets/sound_toggle_button.dart';
import 'package:connect_four_flutter/ui/widgets/status_banner.dart';
import 'package:connect_four_flutter/ui/widgets/victory_confetti_overlay.dart';

/// Tela principal do Lig 4 com layout adaptativo para retrato, paisagem e desktop/web.
class GamePage extends StatefulWidget {
  const GamePage({
    super.key,
    this.controller,
    this.gameOverModalDelay = const Duration(milliseconds: 1500),
    this.confettiDuration = const Duration(seconds: 5),
  });

  final GameController? controller;
  final Duration gameOverModalDelay;
  final Duration confettiDuration;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  static const double _portraitMaxWidth = 760;
  static const double _landscapeMaxWidth = 1120;
  static const double _minFullHeightPortrait = 600;

  late final GameController _controller;
  late final bool _ownsController;
  late final AnimationController _confettiController;

  bool _wasGameOver = false;
  bool _isModalOpen = false;
  Timer? _modalTimer;
  List<ConfettiParticle> _confettiParticles = const [];
  OverlayEntry? _confettiOverlayEntry;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GameController();
    _wasGameOver = _controller.isGameOver;
    _confettiController = AnimationController(
      vsync: this,
      duration: widget.confettiDuration,
    )..addStatusListener(_onConfettiStatusChanged);
    _controller.addListener(_onControllerChanged);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    _modalTimer?.cancel();
    _modalTimer = null;
    _removeConfettiOverlay();
    _confettiController.removeStatusListener(_onConfettiStatusChanged);
    _confettiController.dispose();
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _onConfettiStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _removeConfettiOverlay();
    }
  }

  void _onControllerChanged() {
    final isGameOver = _controller.isGameOver;
    if (!_wasGameOver && isGameOver) {
      _wasGameOver = true;
      if (!_controller.isRestoring) {
        if (_controller.winner == Player.human) {
          _startVictoryConfetti();
        }
        _scheduleGameOverModal();
      }
    } else if (_wasGameOver && !isGameOver) {
      _wasGameOver = false;
      _modalTimer?.cancel();
      _modalTimer = null;
      _stopVictoryConfetti();
    }
  }

  void _startVictoryConfetti() {
    if (!mounted) return;
    _confettiParticles = generateVictoryConfettiParticles();
    _removeConfettiOverlay();

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final entry = OverlayEntry(
      builder: (_) => VictoryConfettiOverlay(
        animation: _confettiController,
        duration: widget.confettiDuration,
        particles: _confettiParticles,
      ),
    );
    _confettiOverlayEntry = entry;
    overlay.insert(entry);
    _confettiController.forward(from: 0);
  }

  void _bringConfettiToFront() {
    final entry = _confettiOverlayEntry;
    if (!mounted || entry == null || !_confettiController.isAnimating) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    if (entry.mounted) {
      entry.remove();
    }
    overlay.insert(entry);
  }

  void _stopVictoryConfetti() {
    _confettiController.stop();
    _confettiController.reset();
    _removeConfettiOverlay();
  }

  void _removeConfettiOverlay() {
    final entry = _confettiOverlayEntry;
    _confettiOverlayEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  void _scheduleGameOverModal() {
    _modalTimer?.cancel();
    _modalTimer = Timer(widget.gameOverModalDelay, () {
      if (!mounted || !_controller.isGameOver || _isModalOpen) return;
      unawaited(_openGameOverModal());
    });
  }

  Future<void> _openGameOverModal() async {
    _isModalOpen = true;
    final modalFuture = showGameOverModal(
      context: context,
      winner: _controller.winner,
      moves: _controller.moves,
      humanWins: _controller.humanWins,
      draws: _controller.draws,
      cpuWins: _controller.cpuWins,
    );

    // Mantém o confete voando acima do backdrop e do modal enquanto durar os 5s.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bringConfettiToFront();
    });

    final action = await modalFuture;
    _isModalOpen = false;
    if (!mounted) return;

    switch (action) {
      case GameOverModalAction.playAgain:
        _stopVictoryConfetti();
        _controller.newGame();
      case GameOverModalAction.viewBoard:
        _controller.playUiClick();
      case null:
        break;
    }
  }

  Future<void> _openHowToPlayModal() async {
    if (!mounted || _isModalOpen) return;
    _controller.playToggleSound();
    _isModalOpen = true;
    final closedByButton = await showHowToPlayModal(context: context);
    _isModalOpen = false;
    if (!mounted) return;
    if (closedByButton == true) {
      _controller.playUiClick();
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (!mounted || _isModalOpen || event is! KeyDownEvent) return false;
    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;

    final col = _columnFromKey(event.logicalKey);
    if (col == null) return false;

    _controller.playHumanColumn(col);
    return true;
  }

  int? _columnFromKey(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.digit1 || key == LogicalKeyboardKey.numpad1) {
      return 0;
    }
    if (key == LogicalKeyboardKey.digit2 || key == LogicalKeyboardKey.numpad2) {
      return 1;
    }
    if (key == LogicalKeyboardKey.digit3 || key == LogicalKeyboardKey.numpad3) {
      return 2;
    }
    if (key == LogicalKeyboardKey.digit4 || key == LogicalKeyboardKey.numpad4) {
      return 3;
    }
    if (key == LogicalKeyboardKey.digit5 || key == LogicalKeyboardKey.numpad5) {
      return 4;
    }
    if (key == LogicalKeyboardKey.digit6 || key == LogicalKeyboardKey.numpad6) {
      return 5;
    }
    if (key == LogicalKeyboardKey.digit7 || key == LogicalKeyboardKey.numpad7) {
      return 6;
    }
    return null;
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
                _buildHeaderRow(),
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
              _buildHeaderRow(),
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
                      _buildHeaderRow(compact: sidePanelWidth < 300),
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

  Widget _buildHeaderRow({bool compact = false}) {
    final buttonSize = compact ? 42.0 : 48.0;
    final helpButton = HowToPlayButton(
      onTap: _openHowToPlayModal,
      size: buttonSize,
    );
    final soundButton = SoundToggleButton(
      isSoundEnabled: _controller.isSoundEnabled,
      onToggle: _controller.toggleSound,
      size: buttonSize,
    );

    return Row(
      children: [
        helpButton,
        const SizedBox(width: 6),
        const Expanded(
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: HeaderTitle()),
          ),
        ),
        const SizedBox(width: 6),
        soundButton,
      ],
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

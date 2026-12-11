import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/logic/board_engine.dart';
import 'package:connect_four_flutter/ui/pages/game_page.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

/// Envolve o aplicativo com a tela splash animada Neobrutalism enquanto
/// inicializa estado persistido, pré-aquece os players de áudio e carrega o jogo.
class AppSplashShell extends StatefulWidget {
  const AppSplashShell({
    super.key,
    this.controller,
    this.minSplashDuration = const Duration(milliseconds: 3200),
    this.wipeDuration = const Duration(milliseconds: 1920),
  });

  final GameController? controller;
  final Duration minSplashDuration;
  final Duration wipeDuration;

  @override
  State<AppSplashShell> createState() => _AppSplashShellState();
}

class _AppSplashShellState extends State<AppSplashShell>
    with TickerProviderStateMixin {
  late final GameController _controller;
  late final bool _ownsController;

  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final AnimationController _wipeController;

  bool _showSplash = true;
  bool _showGame = false;
  bool _isWiping = false;
  bool _preloadDone = false;
  bool _startedExit = false;

  double _progress = 0.0;
  int _filledSlots = 0;
  Timer? _progressDelayTimer;
  Timer? _progressTimer;
  Timer? _exitDelayTimer;
  Timer? _preloadStartTimer;

  static const _statusSteps = <(double, String)>[
    (0.0, 'Montando o tabuleiro…'),
    (0.20, 'Afinando os efeitos sonoros…'),
    (0.45, 'Treinando a CPU…'),
    (0.70, 'Espalhando confete…'),
    (0.92, 'Quase lá!'),
  ];

  static const _stripeColors = <Color>[
    NbColors.humanRed,
    NbColors.board,
    NbColors.mint,
    NbColors.cpuBlue,
    NbColors.pink,
  ];

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GameController();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2150),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5800),
    )..repeat();

    _wipeController = AnimationController(
      vsync: this,
      duration: widget.wipeDuration,
    )..addListener(_onWipeTick)
     ..addStatusListener(_onWipeStatus);

    // Só inicia a animação de entrada após o primeiro frame ser realmente
    // pintado, garantindo que o usuário veja o ícone cair do topo e os pop-ups.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_beginSplashSequence());
    });
  }

  Future<void> _beginSplashSequence() async {
    try {
      await precacheImage(
        const AssetImage('assets/icons/app_icon.png'),
        context,
      ).timeout(const Duration(milliseconds: 250), onTimeout: () {});
    } catch (_) {
      // Em ambientes sem asset de imagem, segue imediatamente.
    }
    if (!mounted) return;

    _introController.forward(from: 0);

    // Adia o pré-carregamento pesado em ~120ms para não competir com os
    // primeiros quadros da queda do ícone na thread principal.
    _preloadStartTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        unawaited(_runPreload());
      }
    });

    // Inicia o preenchimento dos 7 slots logo após o mini-tabuleiro e o texto surgirem.
    final slotStartDelay = Duration(
      milliseconds: math.min(
        1350,
        (widget.minSplashDuration.inMilliseconds * 0.42).round(),
      ),
    );
    _progressDelayTimer = Timer(slotStartDelay, () {
      if (mounted) {
        _startProgressTicker(
          remainingMs: math.max(
            500,
            widget.minSplashDuration.inMilliseconds -
                slotStartDelay.inMilliseconds,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _preloadStartTimer?.cancel();
    _progressDelayTimer?.cancel();
    _progressTimer?.cancel();
    _exitDelayTimer?.cancel();
    _introController.dispose();
    _ambientController.dispose();
    _wipeController.removeListener(_onWipeTick);
    _wipeController.removeStatusListener(_onWipeStatus);
    _wipeController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _runPreload() async {
    try {
      // Aquece a tabela de 69 janelas vencedoras do motor de regras.
      BoardEngine.windows;
      await Future.wait<void>([
        _controller.initialize().timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        ),
        _controller.warmUpAudio().timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        ),
      ]);
    } catch (_) {
      // Nunca impede o usuário de entrar no jogo.
    } finally {
      if (mounted) {
        _preloadDone = true;
      }
    }
  }

  void _startProgressTicker({required int remainingMs}) {
    const tick = Duration(milliseconds: 45);
    var elapsedMs = 0;

    _progressTimer = Timer.periodic(tick, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      elapsedMs += tick.inMilliseconds;

      // Mantém progresso fluido até 92% enquanto aguarda pré-carregamento real;
      // conclui até 100% assim que o tempo mínimo + pré-carregamento fecharem.
      final timeRatio = (elapsedMs / remainingMs).clamp(0.0, 1.0);
      final cap = _preloadDone ? 1.0 : 0.92;
      final eased = Curves.easeOutCubic.transform(timeRatio);
      final nextProgress = (eased * cap).clamp(_progress, 1.0);
      final nextFilled = (nextProgress * 7).floor().clamp(0, 7);

      if (nextProgress != _progress || nextFilled != _filledSlots) {
        setState(() {
          _progress = nextProgress;
          _filledSlots = nextFilled;
        });
      }

      if (_preloadDone && _progress >= 0.999 && !_startedExit) {
        _startedExit = true;
        timer.cancel();
        setState(() {
          _progress = 1.0;
          _filledSlots = 7;
        });
        _exitDelayTimer = Timer(const Duration(milliseconds: 650), () {
          if (!mounted) return;
          setState(() => _isWiping = true);
          _wipeController.forward(from: 0);
        });
      }
    });
  }

  void _onWipeTick() {
    // Troca a splash pela GamePage exatamente aos 900/1680 (~53.6%), quando
    // todas as 5 faixas já cobriram 100% da tela (idêntico ao lig4-splash.html).
    if (!_showGame && _wipeController.value >= _StripeCurtainWipe.swapFraction) {
      setState(() {
        _showGame = true;
        _showSplash = false;
      });
    }
  }

  void _onWipeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      _ambientController.stop();
      setState(() {
        _showSplash = false;
        _showGame = true;
        _isWiping = false;
      });
    }
  }

  String get _statusMessage {
    if (_progress >= 1.0) return 'Bora jogar!';
    var label = _statusSteps.first.$2;
    for (final step in _statusSteps) {
      if (_progress >= step.$1) {
        label = step.$2;
      }
    }
    return label;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_showGame) GamePage(controller: _controller),
        if (_showSplash)
          SplashContent(
            introAnimation: _introController,
            ambientAnimation: _ambientController,
            progress: _progress,
            filledSlots: _filledSlots,
            statusMessage: _statusMessage,
          ),
        if (_isWiping)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _wipeController,
              builder: (context, _) {
                return _StripeCurtainWipe(
                  progress: _wipeController.value,
                  colors: _stripeColors,
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Conteúdo visual da tela splash Neobrutalism do Connect 4.
class SplashContent extends StatelessWidget {
  const SplashContent({
    super.key,
    required this.introAnimation,
    required this.ambientAnimation,
    required this.progress,
    required this.filledSlots,
    required this.statusMessage,
  });

  final Animation<double> introAnimation;
  final Animation<double> ambientAnimation;
  final double progress;
  final int filledSlots;
  final String statusMessage;

  @override
  Widget build(BuildContext context) {
    // 1) Ícone cai de fora do topo da tela com quique realista (0%..42%)
    final logoDrop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.0, 0.42, curve: Curves.bounceOut),
    );
    final logoRotateIn = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
    );

    // 2) Elementos decorativos surgem com pop-up logo no começo (8%..42%)
    final decPop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.08, 0.42, curve: Curves.elasticOut),
    );

    // 3) Título "Connect 4" surge em Motion Graphics Pop-up (34%..68%)
    final titlePop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.34, 0.68, curve: Curves.elasticOut),
    );
    final titleOpacity = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.34, 0.43, curve: Curves.easeOut),
    );

    // 4) Mini-tabuleiro amarelo surge em Motion Graphics Pop-up (48%..80%)
    final slotsPop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.48, 0.80, curve: Curves.elasticOut),
    );
    final slotsOpacity = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.48, 0.57, curve: Curves.easeOut),
    );

    // 5) Mensagem de status surge em Motion Graphics Pop-up na ordem (60%..88%)
    final msgPop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.60, 0.88, curve: Curves.elasticOut),
    );
    final msgOpacity = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.60, 0.69, curve: Curves.easeOut),
    );

    // 6) Badge de porcentagem surge em Motion Graphics Pop-up por último (72%..100%)
    final pctPop = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.72, 1.0, curve: Curves.elasticOut),
    );
    final pctOpacity = CurvedAnimation(
      parent: introAnimation,
      curve: const Interval(0.72, 0.81, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: NbColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact =
                constraints.maxHeight < 580 || constraints.maxWidth < 360;
            final logoSize = compact ? 132.0 : 182.0;
            final slotSize = compact ? 28.0 : 34.0;
            final titleFontSize = compact ? 34.0 : 42.0;
            final pctFontSize = compact ? 18.0 : 22.0;
            final pctText = '${(progress * 100).round().clamp(0, 100)}%';

            // Distância vertical garantindo que o ícone comece 100% fora da tela (topo)
            final offScreenTopY = -(constraints.maxHeight * 0.5 + logoSize);

            return Stack(
              fit: StackFit.expand,
              children: [
                // 4 elementos decorativos maiores e mais próximos do bloco central
                _FloatingDecorations(
                  ambientAnimation: ambientAnimation,
                  popAnimation: decPop,
                  viewportSize: constraints.biggest,
                  compact: compact,
                ),

                // Bloco central: logo, título Connect 4, mini-tabuleiro, status e porcentagem
                Center(
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo caindo de fora do topo + balanço contínuo
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            introAnimation,
                            ambientAnimation,
                          ]),
                          builder: (context, child) {
                            final dropT = logoDrop.value;
                            final fallY = offScreenTopY * (1.0 - dropT);
                            final fallRot = -0.48 * (1.0 - logoRotateIn.value);

                            // Só inicia o balanço suave depois que o ícone pousa
                            final landed = introAnimation.value >= 0.42;
                            final wigWave = landed
                                ? math.sin(ambientAnimation.value * math.pi * 4)
                                : 0.0;
                            final wigY = landed ? -6.0 * (0.5 - 0.5 * wigWave) : 0.0;
                            final wigRot = landed ? 0.05 * wigWave : 0.0;

                            return Transform.translate(
                              offset: Offset(0, fallY + wigY),
                              child: Transform.rotate(
                                angle: fallRot + wigRot,
                                child: child,
                              ),
                            );
                          },
                          child: Container(
                            width: logoSize,
                            height: logoSize,
                            decoration: BoxDecoration(
                              color: NbColors.background,
                              borderRadius: BorderRadius.circular(
                                logoSize * 0.23,
                              ),
                              border: Border.all(
                                color: NbColors.ink,
                                width: 3.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: NbColors.ink,
                                  offset: Offset(8, 8),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                logoSize * 0.23 - 3,
                              ),
                              child: Image.asset(
                                'assets/icons/app_icon.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 18 : 24),

                        // Título "Connect 4" — Motion Graphics Pop-up (overshoot elástico + kick vertical + snap de rotação)
                        AnimatedBuilder(
                          animation: introAnimation,
                          builder: (context, child) {
                            final t = titlePop.value;
                            final scale = t.clamp(0.0, 1.35);
                            final kickY = 26.0 * (1.0 - t);
                            final angle = -0.24 + (0.205 * t); // encaixa em -0.035 rad (-2°)
                            return Opacity(
                              opacity: titleOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, kickY),
                                child: Transform.rotate(
                                  angle: angle,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: NbBox(
                            color: NbColors.pink,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 22 : 28,
                              vertical: compact ? 6 : 8,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Connect 4',
                                style: TextStyle(
                                  fontSize: titleFontSize,
                                  fontWeight: FontWeight.w900,
                                  color: NbColors.ink,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 16 : 22),

                        // Mini-tabuleiro amarelo — Motion Graphics Pop-up com overshoot elástico + rotação oposta
                        AnimatedBuilder(
                          animation: introAnimation,
                          builder: (context, child) {
                            final t = slotsPop.value;
                            final scale = t.clamp(0.0, 1.35);
                            final kickY = 28.0 * (1.0 - t);
                            final angle = 0.14 * (1.0 - t);
                            return Opacity(
                              opacity: slotsOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, kickY),
                                child: Transform.rotate(
                                  angle: angle,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: NbBox(
                              color: NbColors.board,
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(7, (index) {
                                  final filled = index < filledSlots;
                                  final discColor = index.isEven
                                      ? NbColors.humanRed
                                      : NbColors.cpuBlue;
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      left: index == 0 ? 0 : 8,
                                    ),
                                    child: _SplashDiscSlot(
                                      size: slotSize,
                                      filled: filled,
                                      discColor: discColor,
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 12 : 16),

                        // Mensagem de status entrando em sequência logo após o mini-tabuleiro
                        AnimatedBuilder(
                          animation: introAnimation,
                          builder: (context, child) {
                            final t = msgPop.value;
                            final scale = t.clamp(0.0, 1.25);
                            final kickY = 18.0 * (1.0 - t);
                            return Opacity(
                              opacity: msgOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, kickY),
                                child: Transform.scale(
                                  scale: scale,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: SizedBox(
                            height: 24,
                            child: Center(
                              child: Text(
                                statusMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: NbColors.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 14),

                        // Badge de porcentagem MAIOR, bem visível e próximo do bloco central
                        AnimatedBuilder(
                          animation: introAnimation,
                          builder: (context, child) {
                            final t = pctPop.value;
                            final scale = t.clamp(0.0, 1.3);
                            final kickY = 18.0 * (1.0 - t);
                            return Opacity(
                              opacity: pctOpacity.value,
                              child: Transform.translate(
                                offset: Offset(0, kickY),
                                child: Transform.rotate(
                                  angle: 0.055,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: child,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 16 : 20,
                              vertical: compact ? 5 : 7,
                            ),
                            decoration: BoxDecoration(
                              color: NbColors.mint,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: NbColors.ink, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                  color: NbColors.ink,
                                  offset: Offset(4, 4),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Text(
                              pctText,
                              style: TextStyle(
                                fontSize: pctFontSize,
                                fontWeight: FontWeight.w900,
                                color: NbColors.ink,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Slot circular com ficha perfeitamente redonda que cai de cima ao preencher.
class _SplashDiscSlot extends StatelessWidget {
  const _SplashDiscSlot({
    required this.size,
    required this.filled,
    required this.discColor,
  });

  final double size;
  final bool filled;
  final Color discColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: NbColors.white,
        shape: BoxShape.circle,
        border: Border.all(color: NbColors.ink, width: 3),
      ),
      child: ClipOval(
        child: filled
            ? TweenAnimationBuilder<double>(
                key: ValueKey<bool>(filled),
                tween: Tween<double>(begin: -size * 1.4, end: 0),
                duration: const Duration(milliseconds: 520),
                curve: Curves.bounceOut,
                builder: (context, offsetY, child) {
                  return Transform.translate(
                    offset: Offset(0, offsetY),
                    child: child,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: discColor,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _FloatingDecorations extends StatelessWidget {
  const _FloatingDecorations({
    required this.ambientAnimation,
    required this.popAnimation,
    required this.viewportSize,
    required this.compact,
  });

  final Animation<double> ambientAnimation;
  final Animation<double> popAnimation;
  final Size viewportSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cx = viewportSize.width / 2;
    final cy = viewportSize.height / 2;

    // Tamanhos maiores e bem presentes no estilo Neobrutalism
    final pinkSize = compact ? 52.0 : 68.0;
    final triW = compact ? 62.0 : 80.0;
    final triH = compact ? 56.0 : 72.0;
    final squareSize = compact ? 48.0 : 62.0;
    final blueSize = compact ? 42.0 : 54.0;

    // Posições propositalmente assimétricas para parecerem dispersas/soltas no espaço
    final pinkLeft = (cx - viewportSize.width * 0.37 - pinkSize / 2)
        .clamp(12.0, viewportSize.width - pinkSize - 12);
    final pinkTop = (cy - (viewportSize.height * 0.31).clamp(150.0, 265.0) - pinkSize / 2)
        .clamp(12.0, viewportSize.height - pinkSize - 12);

    final triLeft = (cx + viewportSize.width * 0.32 - triW / 2)
        .clamp(12.0, viewportSize.width - triW - 12);
    final triTop = (cy - (viewportSize.height * 0.22).clamp(115.0, 195.0) - triH / 2)
        .clamp(12.0, viewportSize.height - triH - 12);

    // Quadrado branco trocado para baixo-esquerdo (mais próximo e solto)
    final squareLeft = (cx - viewportSize.width * 0.30 - squareSize / 2)
        .clamp(12.0, viewportSize.width - squareSize - 12);
    final squareTop = (cy + (viewportSize.height * 0.24).clamp(125.0, 210.0) - squareSize / 2)
        .clamp(12.0, viewportSize.height - squareSize - 12);

    // Círculo azul trocado para baixo-direito (mais aberto e mais abaixo)
    final blueLeft = (cx + viewportSize.width * 0.37 - blueSize / 2)
        .clamp(12.0, viewportSize.width - blueSize - 12);
    final blueTop = (cy + (viewportSize.height * 0.32).clamp(155.0, 275.0) - blueSize / 2)
        .clamp(12.0, viewportSize.height - blueSize - 12);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge([ambientAnimation, popAnimation]),
        builder: (context, _) {
          final t = ambientAnimation.value * math.pi * 2;
          final popScale = popAnimation.value.clamp(0.0, 1.3);
          Offset driftOffset(double phase, double ampX, double ampY) => Offset(
            ampX * math.sin(t + phase * 1.3),
            -ampY * (0.5 - 0.5 * math.cos(t + phase)),
          );
          double floatAngle(double phase, double amp) =>
              amp * math.sin(t + phase);

          return Stack(
            children: [
              // Círculo rosa (topo esquerdo mais alto)
              Positioned(
                left: pinkLeft,
                top: pinkTop,
                child: Transform.translate(
                  offset: driftOffset(0.0, 7, 15),
                  child: Transform.rotate(
                    angle: floatAngle(0.0, 0.22),
                    child: Transform.scale(
                      scale: popScale,
                      child: Container(
                        width: pinkSize,
                        height: pinkSize,
                        decoration: BoxDecoration(
                          color: NbColors.pink,
                          shape: BoxShape.circle,
                          border: Border.all(color: NbColors.ink, width: 3.5),
                          boxShadow: const [
                            BoxShadow(
                              color: NbColors.ink,
                              offset: Offset(4, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Triângulo verde-menta (topo direito mais próximo do logo) COM contorno preto
              Positioned(
                left: triLeft,
                top: triTop,
                child: Transform.translate(
                  offset: driftOffset(2.1, -9, 13),
                  child: Transform.rotate(
                    angle: 0.12 + floatAngle(2.1, 0.26),
                    child: Transform.scale(
                      scale: popScale,
                      child: CustomPaint(
                        key: const Key('splash_mint_triangle'),
                        size: Size(triW, triH),
                        painter: const SplashMintTrianglePainter(),
                      ),
                    ),
                  ),
                ),
              ),

              // Quadrado branco arredondado (baixo esquerdo — trocou com o círculo azul)
              Positioned(
                left: squareLeft,
                top: squareTop,
                child: Transform.translate(
                  offset: driftOffset(1.2, 8, 16),
                  child: Transform.rotate(
                    angle: -0.24 + floatAngle(1.2, 0.28),
                    child: Transform.scale(
                      scale: popScale,
                      child: Container(
                        width: squareSize,
                        height: squareSize,
                        decoration: BoxDecoration(
                          color: NbColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: NbColors.ink, width: 3.5),
                          boxShadow: const [
                            BoxShadow(
                              color: NbColors.ink,
                              offset: Offset(4, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Círculo azul (baixo direito — trocou com o quadrado branco)
              Positioned(
                left: blueLeft,
                top: blueTop,
                child: Transform.translate(
                  offset: driftOffset(3.6, -7, 14),
                  child: Transform.rotate(
                    angle: floatAngle(3.6, 0.20),
                    child: Transform.scale(
                      scale: popScale,
                      child: Container(
                        width: blueSize,
                        height: blueSize,
                        decoration: BoxDecoration(
                          color: NbColors.cpuBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: NbColors.ink, width: 3.5),
                          boxShadow: const [
                            BoxShadow(
                              color: NbColors.ink,
                              offset: Offset(4, 4),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Pinta o triângulo decorativo verde-menta com sombra dura e contorno preto Neobrutalism.
class SplashMintTrianglePainter extends CustomPainter {
  const SplashMintTrianglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 4.0;
    const shadow = Offset(4, 4);

    Path buildTriangle(Offset offset) {
      final usableW = size.width - shadow.dx;
      final usableH = size.height - shadow.dy;
      return Path()
        ..moveTo(usableW / 2 + offset.dx, pad + offset.dy)
        ..lineTo(usableW - pad + offset.dx, usableH - pad + offset.dy)
        ..lineTo(pad + offset.dx, usableH - pad + offset.dy)
        ..close();
    }

    final shadowPaint = Paint()
      ..color = NbColors.ink
      ..style = PaintingStyle.fill;

    final fillPaint = Paint()
      ..color = NbColors.mint
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = NbColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(buildTriangle(shadow), shadowPaint);
    final shapePath = buildTriangle(Offset.zero);
    canvas.drawPath(shapePath, fillPaint);
    canvas.drawPath(shapePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cortina de 5 faixas horizontais coloridas fiel ao `lig4-splash.html`:
/// - Fase `go` (0..900ms): cada faixa desliza de -101% até 0% em 500ms com
///   atraso escalonado de 70ms e curva `Cubic(0.7, 0.0, 0.3, 1.0)`.
/// - Trava breve cobrindo 100% da tela até 900ms (quando ocorre a troca).
/// - Fase `out` (900..1680ms): cada faixa desliza de 0% até +101% em 500ms com
///   o mesmo atraso escalonado de 70ms e curva `Cubic(0.7, 0.0, 0.3, 1.0)`.
class _StripeCurtainWipe extends StatelessWidget {
  const _StripeCurtainWipe({
    required this.progress,
    required this.colors,
  });

  static const double _totalMs = 1680.0;
  static const double _swapMs = 900.0;
  static const double _slideMs = 500.0;
  static const double _staggerMs = 70.0;
  static const double swapFraction = _swapMs / _totalMs;
  static const Cubic _curve = Cubic(0.7, 0.0, 0.3, 1.0);

  final double progress;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final elapsedMs = progress * _totalMs;

    return Column(
      children: List.generate(colors.length, (i) {
        final delayMs = i * _staggerMs;
        final double dxFraction;

        if (elapsedMs < _swapMs) {
          // Entrada da esquerda (-1.02 -> 0.0) + trava até 900ms
          final local = ((elapsedMs - delayMs) / _slideMs).clamp(0.0, 1.0);
          final eased = _curve.transform(local);
          dxFraction = -1.02 * (1.0 - eased);
        } else {
          // Saída para a direita (0.0 -> +1.02)
          final outElapsed = elapsedMs - _swapMs;
          final local = ((outElapsed - delayMs) / _slideMs).clamp(0.0, 1.0);
          final eased = _curve.transform(local);
          dxFraction = 1.02 * eased;
        }

        return Expanded(
          child: Transform.translate(
            offset: Offset(dxFraction * screenWidth, 0),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors[i],
                border: const Border.symmetric(
                  horizontal: BorderSide(color: NbColors.ink, width: 3),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

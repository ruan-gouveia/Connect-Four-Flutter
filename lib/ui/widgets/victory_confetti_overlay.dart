import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';

/// Formas geométricas das peças de confete no estilo Neobrutalism.
enum ConfettiShape { square, strip, triangle, circle }

/// Origem de lançamento das partículas de confete na tela.
enum ConfettiOrigin { bottomLeft, bottomRight, topRain }

/// Dados imutáveis de uma partícula de confete Neobrutalism.
class ConfettiParticle {
  const ConfettiParticle({
    required this.origin,
    required this.shape,
    required this.color,
    required this.startDelay,
    required this.xFrac,
    required this.yFrac,
    required this.vxFrac,
    required this.vyFrac,
    required this.gravityFrac,
    required this.drag,
    required this.swayAmpFrac,
    required this.swayFreq,
    required this.swayPhase,
    required this.size,
    required this.initialAngle,
    required this.spinSpeed,
    required this.tumbleSpeed,
    required this.tumblePhase,
  });

  final ConfettiOrigin origin;
  final ConfettiShape shape;
  final Color color;
  final double startDelay;
  final double xFrac;
  final double yFrac;
  final double vxFrac;
  final double vyFrac;
  final double gravityFrac;
  final double drag;
  final double swayAmpFrac;
  final double swayFreq;
  final double swayPhase;
  final double size;
  final double initialAngle;
  final double spinSpeed;
  final double tumbleSpeed;
  final double tumblePhase;
}

/// Gera a lista de partículas de confete saindo dos dois cantos inferiores
/// e caindo do topo ao longo de ~5 segundos.
List<ConfettiParticle> generateVictoryConfettiParticles({int? seed}) {
  final random = math.Random(seed);
  const palette = <Color>[
    NbColors.humanRed,
    NbColors.cpuBlue,
    NbColors.board,
    NbColors.mint,
    NbColors.pink,
    NbColors.white,
  ];
  const shapes = ConfettiShape.values;
  final particles = <ConfettiParticle>[];

  double range(double min, double max) => min + random.nextDouble() * (max - min);

  // Canhão do canto inferior esquerdo (38 peças)
  for (var i = 0; i < 38; i++) {
    particles.add(
      ConfettiParticle(
        origin: ConfettiOrigin.bottomLeft,
        shape: shapes[i % shapes.length],
        color: palette[random.nextInt(palette.length)],
        startDelay: range(0.0, 0.50),
        xFrac: range(-0.02, 0.05),
        yFrac: range(0.96, 1.03),
        vxFrac: range(0.24, 0.92),
        vyFrac: range(-1.70, -0.95),
        gravityFrac: range(0.88, 1.32),
        drag: range(0.55, 1.05),
        swayAmpFrac: range(0.006, 0.020),
        swayFreq: range(2.8, 5.4),
        swayPhase: range(0, math.pi * 2),
        size: range(10, 16),
        initialAngle: range(0, math.pi * 2),
        spinSpeed: range(-6.5, 6.5),
        tumbleSpeed: range(3.5, 7.5),
        tumblePhase: range(0, math.pi * 2),
      ),
    );
  }

  // Canhão do canto inferior direito (38 peças)
  for (var i = 0; i < 38; i++) {
    particles.add(
      ConfettiParticle(
        origin: ConfettiOrigin.bottomRight,
        shape: shapes[i % shapes.length],
        color: palette[random.nextInt(palette.length)],
        startDelay: range(0.0, 0.50),
        xFrac: range(0.95, 1.02),
        yFrac: range(0.96, 1.03),
        vxFrac: range(-0.92, -0.24),
        vyFrac: range(-1.70, -0.95),
        gravityFrac: range(0.88, 1.32),
        drag: range(0.55, 1.05),
        swayAmpFrac: range(0.006, 0.020),
        swayFreq: range(2.8, 5.4),
        swayPhase: range(0, math.pi * 2),
        size: range(10, 16),
        initialAngle: range(0, math.pi * 2),
        spinSpeed: range(-6.5, 6.5),
        tumbleSpeed: range(3.5, 7.5),
        tumblePhase: range(0, math.pi * 2),
      ),
    );
  }

  // Chuva caindo do topo ao longo da comemoração (58 peças)
  for (var i = 0; i < 58; i++) {
    particles.add(
      ConfettiParticle(
        origin: ConfettiOrigin.topRain,
        shape: shapes[i % shapes.length],
        color: palette[random.nextInt(palette.length)],
        startDelay: range(0.0, 2.35),
        xFrac: range(0.02, 0.98),
        yFrac: range(-0.14, -0.02),
        vxFrac: range(-0.07, 0.07),
        vyFrac: range(0.24, 0.48),
        gravityFrac: range(0.08, 0.18),
        drag: 0.15,
        swayAmpFrac: range(0.015, 0.045),
        swayFreq: range(2.0, 4.5),
        swayPhase: range(0, math.pi * 2),
        size: range(10, 16),
        initialAngle: range(0, math.pi * 2),
        spinSpeed: range(-5.0, 5.0),
        tumbleSpeed: range(3.0, 6.8),
        tumblePhase: range(0, math.pi * 2),
      ),
    );
  }

  return particles;
}

/// Overlay não-interativo que anima confetes Neobrutalism (contorno preto + sombra dura)
/// dirigidos por uma [Animation<double>] de 0.0 a 1.0.
class VictoryConfettiOverlay extends StatelessWidget {
  const VictoryConfettiOverlay({
    super.key,
    required this.animation,
    required this.duration,
    required this.particles,
  });

  final Animation<double> animation;
  final Duration duration;
  final List<ConfettiParticle> particles;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            return CustomPaint(
              size: Size.infinite,
              painter: _VictoryConfettiPainter(
                progress: animation.value,
                totalSeconds: duration.inMilliseconds / 1000.0,
                particles: particles,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VictoryConfettiPainter extends CustomPainter {
  _VictoryConfettiPainter({
    required this.progress,
    required this.totalSeconds,
    required this.particles,
  });

  final double progress;
  final double totalSeconds;
  final List<ConfettiParticle> particles;

  static const Offset _shadowOffset = Offset(2.5, 2.5);
  static const double _strokeWidth = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0 || progress >= 1) return;

    final elapsedSeconds = progress * totalSeconds;
    // Fade-out suave nos últimos ~0,55s para não sumir abruptamente.
    final fadeAlpha = progress > 0.89
        ? ((1.0 - progress) / 0.11).clamp(0.0, 1.0)
        : 1.0;

    final shadowPaint = Paint()
      ..color = NbColors.ink.withValues(alpha: fadeAlpha)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = NbColors.ink.withValues(alpha: fadeAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (final p in particles) {
      final t = elapsedSeconds - p.startDelay;
      if (t <= 0) continue;

      final double x;
      final double y;
      if (p.origin == ConfettiOrigin.topRain) {
        final sway =
            math.sin(t * p.swayFreq + p.swayPhase) * p.swayAmpFrac * size.width;
        x = (p.xFrac + p.vxFrac * t) * size.width + sway;
        y = (p.yFrac + p.vyFrac * t + 0.5 * p.gravityFrac * t * t) * size.height;
      } else {
        // Integração analítica de arrasto exponencial no eixo horizontal + gravidade no eixo vertical.
        final dragFactor = (1.0 - math.exp(-p.drag * t)) / p.drag;
        final sway =
            math.sin(t * p.swayFreq + p.swayPhase) * p.swayAmpFrac * size.width;
        x = (p.xFrac + p.vxFrac * dragFactor) * size.width + sway;
        y = (p.yFrac + p.vyFrac * t + 0.5 * p.gravityFrac * t * t) * size.height;
      }

      if (x < -40 || x > size.width + 40 || y < -80 || y > size.height + 50) {
        continue;
      }

      final angle = p.initialAngle + p.spinSpeed * t;
      final tumble = 0.45 + 0.55 * math.cos(t * p.tumbleSpeed + p.tumblePhase).abs();
      fillPaint.color = p.color.withValues(alpha: fadeAlpha);

      // 1. Sombra dura deslocada em coordenadas da tela
      canvas.save();
      canvas.translate(x + _shadowOffset.dx, y + _shadowOffset.dy);
      canvas.rotate(angle);
      canvas.scale(1.0, tumble);
      _drawShape(canvas, p.shape, p.size, shadowPaint);
      canvas.restore();

      // 2. Peça colorida + contorno preto Neobrutalism
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.scale(1.0, tumble);
      _drawShape(canvas, p.shape, p.size, fillPaint);
      _drawShape(canvas, p.shape, p.size, strokePaint);
      canvas.restore();
    }
  }

  void _drawShape(Canvas canvas, ConfettiShape shape, double size, Paint paint) {
    switch (shape) {
      case ConfettiShape.square:
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: size,
          height: size,
        );
        canvas.drawRect(rect, paint);
      case ConfettiShape.strip:
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: size * 1.55,
          height: size * 0.48,
        );
        canvas.drawRect(rect, paint);
      case ConfettiShape.circle:
        canvas.drawCircle(Offset.zero, size * 0.46, paint);
      case ConfettiShape.triangle:
        final halfW = size * 0.58;
        final halfH = size * 0.52;
        final path = Path()
          ..moveTo(0, -halfH)
          ..lineTo(halfW, halfH)
          ..lineTo(-halfW, halfH)
          ..close();
        canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VictoryConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.particles != particles;
  }
}

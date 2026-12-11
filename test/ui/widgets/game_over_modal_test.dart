import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/game_over_modal.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';
import 'package:connect_four_flutter/ui/widgets/victory_confetti_overlay.dart';

void main() {
  group('GameOverModal', () {
    testWidgets('renders human victory with mint sticker, moves count, mini-scoreboard and buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameOverModal(
              winner: Player.human,
              moves: 14,
              humanWins: 1,
              draws: 0,
              cpuWins: 0,
              onPlayAgain: () {},
              onViewBoard: () {},
            ),
          ),
        ),
      );

      expect(find.text('Você venceu!'), findsOneWidget);
      expect(
        find.text('Quatro em linha em 14 jogadas. Mandou bem!'),
        findsOneWidget,
      );
      expect(find.text('Você'), findsOneWidget);
      expect(find.text('Empates'), findsOneWidget);
      expect(find.text('CPU'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('Jogar de novo'), findsOneWidget);
      expect(find.text('Ver tabuleiro'), findsOneWidget);

      final stickerContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Você venceu!'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((stickerContainer.decoration! as BoxDecoration).color, NbColors.mint);

      final buttons = tester.widgetList<NbButton>(find.byType(NbButton)).toList();
      expect(buttons.length, 2);
      expect(buttons[0].color, NbColors.mint);
      expect(buttons[1].color, NbColors.white);
    });

    testWidgets('renders CPU victory with pink sticker and motivational phrase', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameOverModal(
              winner: Player.cpu,
              moves: 18,
              humanWins: 1,
              draws: 0,
              cpuWins: 1,
              onPlayAgain: () {},
              onViewBoard: () {},
            ),
          ),
        ),
      );

      expect(find.text('A CPU venceu!'), findsOneWidget);
      expect(
        find.text('Quase! Tente outra estratégia na próxima.'),
        findsOneWidget,
      );

      final stickerContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('A CPU venceu!'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((stickerContainer.decoration! as BoxDecoration).color, NbColors.pink);
    });

    testWidgets('renders draw with yellow sticker and draw phrase', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameOverModal(
              winner: Player.none,
              moves: 42,
              humanWins: 2,
              draws: 1,
              cpuWins: 2,
              onPlayAgain: () {},
              onViewBoard: () {},
            ),
          ),
        ),
      );

      expect(find.text('Empate!'), findsOneWidget);
      expect(
        find.text('Tabuleiro cheio! Partida super equilibrada.'),
        findsOneWidget,
      );

      final stickerContainer = tester.widget<Container>(
        find
            .ancestor(
              of: find.text('Empate!'),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((stickerContainer.decoration! as BoxDecoration).color, NbColors.board);
    });

    testWidgets('closes on Escape key and on tapping outside barrier', (
      WidgetTester tester,
    ) async {
      GameOverModalAction? result = GameOverModalAction.playAgain;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showGameOverModal(
                      context: context,
                      winner: Player.human,
                      moves: 10,
                      humanWins: 1,
                      draws: 0,
                      cpuWins: 0,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      // Fecha com tecla Esc
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(GameOverModal), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(GameOverModal), findsNothing);
      expect(result, isNull);

      // Fecha tocando fora do card (no backdrop)
      result = GameOverModalAction.viewBoard;
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(GameOverModal), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(GameOverModal), findsNothing);
      expect(result, isNull);
    });

    testWidgets('returns playAgain and viewBoard actions from buttons', (
      WidgetTester tester,
    ) async {
      GameOverModalAction? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showGameOverModal(
                      context: context,
                      winner: Player.none,
                      moves: 42,
                      humanWins: 0,
                      draws: 1,
                      cpuWins: 0,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jogar de novo'));
      await tester.pumpAndSettle();
      expect(result, GameOverModalAction.playAgain);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ver tabuleiro'));
      await tester.pumpAndSettle();
      expect(result, GameOverModalAction.viewBoard);
    });
  });

  group('VictoryConfettiOverlay', () {
    test('generates all 4 shapes using app palette colors', () {
      final particles = generateVictoryConfettiParticles(seed: 42);
      final allowedColors = <Color>{
        NbColors.humanRed,
        NbColors.cpuBlue,
        NbColors.board,
        NbColors.mint,
        NbColors.pink,
        NbColors.white,
      };

      expect(particles.length, greaterThanOrEqualTo(100));
      expect(
        particles.map((p) => p.shape).toSet(),
        containsAll(ConfettiShape.values),
      );
      expect(
        particles.every((p) => allowedColors.contains(p.color)),
        isTrue,
      );
    });

    testWidgets('paints cleanly across full 5s animation lifecycle', (
      WidgetTester tester,
    ) async {
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(seconds: 5),
      );
      addTearDown(controller.dispose);
      final particles = generateVictoryConfettiParticles(seed: 7);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                const Center(child: Text('Board')),
                Positioned.fill(
                  child: VictoryConfettiOverlay(
                    animation: controller,
                    duration: const Duration(seconds: 5),
                    particles: particles,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      for (final value in [0.0, 0.15, 0.45, 0.75, 0.94, 1.0]) {
        controller.value = value;
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
    });
  });
}

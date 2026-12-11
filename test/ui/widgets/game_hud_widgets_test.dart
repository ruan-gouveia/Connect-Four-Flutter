import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/models/cpu_difficulty.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/action_buttons_row.dart';
import 'package:connect_four_flutter/ui/widgets/difficulty_selector.dart';
import 'package:connect_four_flutter/ui/widgets/header_title.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';
import 'package:connect_four_flutter/ui/widgets/scoreboard_row.dart';
import 'package:connect_four_flutter/ui/widgets/status_banner.dart';

void main() {
  group('HeaderTitle', () {
    testWidgets('renders tilted pink NbBox with Connect 4 title', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Center(child: HeaderTitle()))),
      );

      expect(find.text('Connect 4'), findsOneWidget);

      final nbBox = tester.widget<NbBox>(find.byType(NbBox));
      expect(nbBox.color, NbColors.pink);

      final transform = tester.widget<Transform>(
        find.descendant(
          of: find.byType(HeaderTitle),
          matching: find.byType(Transform),
        ),
      );
      expect(transform.transform, Matrix4.rotationZ(-0.03));
    });
  });

  group('ScoreboardRow', () {
    testWidgets('renders score cards and colored player chips', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ScoreboardRow(humanWins: 3, draws: 1, cpuWins: 2),
          ),
        ),
      );

      expect(find.text('Você'), findsOneWidget);
      expect(find.text('Empates'), findsOneWidget);
      expect(find.text('CPU'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      final chipDecorations = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(ScoreboardRow),
              matching: find.byType(Container),
            ),
          )
          .map((container) => container.decoration)
          .whereType<BoxDecoration>()
          .where((decoration) => decoration.shape == BoxShape.circle)
          .toList();

      expect(chipDecorations, hasLength(2));
      expect(
        chipDecorations.map((decoration) => decoration.color),
        containsAll([NbColors.humanRed, NbColors.cpuBlue]),
      );
    });
  });

  group('DifficultySelector', () {
    testWidgets('highlights selected difficulty and notifies on tap', (
      WidgetTester tester,
    ) async {
      CpuDifficulty? selectedDifficulty;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DifficultySelector(
              selected: CpuDifficulty.medium,
              onChanged: (difficulty) => selectedDifficulty = difficulty,
            ),
          ),
        ),
      );

      final buttons = tester.widgetList<NbButton>(find.byType(NbButton));
      expect(buttons, hasLength(3));

      final easyButton = buttons.firstWhere((b) => b.label == 'Fácil');
      final mediumButton = buttons.firstWhere((b) => b.label == 'Médio');
      final hardButton = buttons.firstWhere((b) => b.label == 'Difícil');

      expect(easyButton.color, NbColors.white);
      expect(mediumButton.color, NbColors.board);
      expect(hardButton.color, NbColors.white);

      await tester.tap(find.text('Difícil'));
      await tester.pumpAndSettle();

      expect(selectedDifficulty, CpuDifficulty.hard);
    });
  });

  group('StatusBanner', () {
    final cases = <({
      String description,
      bool isGameOver,
      bool isCpuThinking,
      Player winner,
      String expectedText,
      Color expectedColor,
    })>[
      (
        description: 'human turn',
        isGameOver: false,
        isCpuThinking: false,
        winner: Player.none,
        expectedText: 'Sua vez: toque numa coluna',
        expectedColor: NbColors.white,
      ),
      (
        description: 'CPU thinking',
        isGameOver: false,
        isCpuThinking: true,
        winner: Player.none,
        expectedText: 'CPU pensando...',
        expectedColor: NbColors.white,
      ),
      (
        description: 'human victory',
        isGameOver: true,
        isCpuThinking: false,
        winner: Player.human,
        expectedText: 'Você venceu!',
        expectedColor: NbColors.mint,
      ),
      (
        description: 'CPU victory',
        isGameOver: true,
        isCpuThinking: false,
        winner: Player.cpu,
        expectedText: 'A CPU venceu!',
        expectedColor: NbColors.pink,
      ),
      (
        description: 'draw',
        isGameOver: true,
        isCpuThinking: false,
        winner: Player.none,
        expectedText: 'Empate! Tabuleiro cheio.',
        expectedColor: NbColors.board,
      ),
    ];

    for (final testCase in cases) {
      testWidgets('displays correct text and color for ${testCase.description}', (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatusBanner(
                isGameOver: testCase.isGameOver,
                isCpuThinking: testCase.isCpuThinking,
                winner: testCase.winner,
              ),
            ),
          ),
        );

        expect(find.text(testCase.expectedText), findsOneWidget);
        final nbBox = tester.widget<NbBox>(find.byType(NbBox));
        expect(nbBox.color, testCase.expectedColor);
      });
    }
  });

  group('ActionButtonsRow', () {
    testWidgets('renders Nova partida and Zerar placar buttons and fires callbacks', (
      WidgetTester tester,
    ) async {
      var newGameCount = 0;
      var resetScoreCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ActionButtonsRow(
              onNewGame: () => newGameCount++,
              onResetScore: () => resetScoreCount++,
            ),
          ),
        ),
      );

      final buttons = tester.widgetList<NbButton>(find.byType(NbButton));
      expect(buttons, hasLength(2));

      final newGameButton = buttons.firstWhere((b) => b.label == 'Nova partida');
      final resetButton = buttons.firstWhere((b) => b.label == 'Zerar placar');

      expect(newGameButton.color, NbColors.mint);
      expect(resetButton.color, NbColors.white);

      await tester.tap(find.text('Nova partida'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zerar placar'));
      await tester.pumpAndSettle();

      expect(newGameCount, 1);
      expect(resetScoreCount, 1);
    });
  });
}

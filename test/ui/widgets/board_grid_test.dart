import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/constants/game_constants.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/logic/board_engine.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/ui/widgets/board_grid.dart';
import 'package:connect_four_flutter/ui/widgets/disc_cell.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

void main() {
  group('BoardGrid & DiscCell', () {
    testWidgets(
      'renders 7x6 board with AspectRatio 7/6, yellow NbBox, and 42 DiscCells',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: BoardGrid(
                  board: BoardEngine.createEmptyBoard(),
                  winCells: const {},
                  lastMoveIndex: -1,
                  movesCount: 0,
                  onColumnTap: (_) {},
                ),
              ),
            ),
          ),
        );

        final nbBox = tester.widget<NbBox>(find.byType(NbBox));
        expect(nbBox.color, NbColors.board);
        expect(nbBox.radius, 18);
        expect(nbBox.shadow, 8);

        final aspectRatio = tester.widget<AspectRatio>(
          find.descendant(
            of: find.byType(BoardGrid),
            matching: find.byType(AspectRatio),
          ),
        );
        expect(aspectRatio.aspectRatio, GameConstants.cols / GameConstants.rows);
        expect(find.byType(ClipRect), findsOneWidget);
        expect(find.byType(DiscCell), findsNWidgets(42));
      },
    );

    testWidgets(
      'triggers onColumnTap with tapped column index when interactive',
      (WidgetTester tester) async {
        final tappedColumns = <int>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 350,
                  child: BoardGrid(
                    board: BoardEngine.createEmptyBoard(),
                    winCells: const {},
                    lastMoveIndex: -1,
                    movesCount: 0,
                    onColumnTap: tappedColumns.add,
                  ),
                ),
              ),
            ),
          ),
        );

        // Toca no topo da coluna 0 e na base da coluna 6
        final topLeftCell = find.byType(DiscCell).first;
        final bottomRightCell = find.byType(DiscCell).last;

        await tester.tap(topLeftCell);
        await tester.tap(bottomRightCell);

        expect(tappedColumns, [0, 6]);
      },
    );

    testWidgets('ignores taps when interactive is false', (
      WidgetTester tester,
    ) async {
      final tappedColumns = <int>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 350,
                child: BoardGrid(
                  board: BoardEngine.createEmptyBoard(),
                  winCells: const {},
                  lastMoveIndex: -1,
                  movesCount: 0,
                  interactive: false,
                  onColumnTap: tappedColumns.add,
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DiscCell).at(10));
      expect(tappedColumns, isEmpty);
    });

    testWidgets(
      'animates only lastMoveIndex with bounceOut and highlights winning cells',
      (WidgetTester tester) async {
        final board = BoardEngine.createEmptyBoard();
        const winIndices = [35, 36, 37, 38];
        for (final idx in winIndices) {
          board[idx] = Player.cpu;
        }
        board[39] = Player.human;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 350,
                  child: BoardGrid(
                    board: board,
                    winCells: winIndices.toSet(),
                    lastMoveIndex: 38,
                    movesCount: 8,
                    onColumnTap: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        // Apenas a última ficha (índice 38, linha 5) usa TweenAnimationBuilder com Curves.bounceOut
        final animations = tester.widgetList<TweenAnimationBuilder<double>>(
          find.byType(TweenAnimationBuilder<double>),
        );
        expect(animations, hasLength(1));
        final dropAnim = animations.single;
        expect(dropAnim.curve, Curves.bounceOut);
        expect(
          dropAnim.duration,
          const Duration(
            milliseconds:
                GameConstants.baseDropDurationMs +
                5 * GameConstants.perRowDropDurationMs,
          ),
        );

        // As 4 fichas vencedoras recebem borda 5px e círculo interno branco com borda 3px
        final winningCells = tester
            .widgetList<DiscCell>(find.byType(DiscCell))
            .where((cell) => cell.isWinningCell)
            .toList();
        expect(winningCells, hasLength(4));

        for (final idx in winIndices) {
          final cellFinder = find.byWidgetPredicate(
            (w) =>
                w is DiscCell &&
                w.row == idx ~/ GameConstants.cols &&
                w.isWinningCell,
          );
          final containers = tester
              .widgetList<Container>(
                find.descendant(
                  of: cellFinder,
                  matching: find.byType(Container),
                ),
              )
              .toList();
          expect(containers.length, greaterThanOrEqualTo(2));
          final outerDec = containers.first.decoration! as BoxDecoration;
          final innerDec = containers.last.decoration! as BoxDecoration;
          expect(outerDec.color, NbColors.cpuBlue);
          expect(outerDec.border, Border.all(color: NbColors.ink, width: 5));
          expect(innerDec.color, NbColors.white);
          expect(innerDec.border, Border.all(color: NbColors.ink, width: 3));
        }

        await tester.pumpAndSettle();
      },
    );
  });
}

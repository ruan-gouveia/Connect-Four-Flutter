import 'dart:ui' show PointerDeviceKind;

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

    testWidgets(
      'highlights hovered column and shows ghost preview disc on mouse hover, clearing on exit or full column',
      (WidgetTester tester) async {
        final board = BoardEngine.createEmptyBoard();
        // Coloca 1 ficha na base da coluna 2 -> prévia deve aparecer na linha 4
        board[BoardEngine.indexOf(5, 2)] = Player.cpu;
        // Enche completamente a coluna 0 -> não deve mostrar destaque nem prévia
        for (var r = 0; r < GameConstants.rows; r++) {
          board[BoardEngine.indexOf(r, 0)] = r.isEven ? Player.human : Player.cpu;
        }

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 350,
                  child: BoardGrid(
                    board: board,
                    winCells: const {},
                    lastMoveIndex: -1,
                    movesCount: 7,
                    onColumnTap: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        // Passa mouse na coluna 2 -> prévia aparece exatamente na linha 4 da coluna 2
        final col2TopCenter = tester.getCenter(find.byType(DiscCell).at(2 * 6));
        await mouse.moveTo(col2TopCenter);
        await tester.pumpAndSettle();

        final col2PreviewCell = tester.widget<DiscCell>(
          find.byType(DiscCell).at(2 * 6 + 4),
        );
        expect(col2PreviewCell.isPreview, isTrue);

        final previewContainer = tester.widget<Container>(
          find.descendant(
            of: find.byType(DiscCell).at(2 * 6 + 4),
            matching: find.byType(Container),
          ),
        );
        expect(
          (previewContainer.decoration! as BoxDecoration).color,
          DiscCell.previewColor,
        );

        // Move mouse para coluna cheia (coluna 0) -> sem prévia
        final col0Center = tester.getCenter(find.byType(DiscCell).at(0));
        await mouse.moveTo(col0Center);
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<DiscCell>(find.byType(DiscCell))
              .where((c) => c.isPreview),
          isEmpty,
        );

        // Move para coluna 4 vazia -> prévia aparece na linha 5 da coluna 4
        final col4Center = tester.getCenter(find.byType(DiscCell).at(4 * 6));
        await mouse.moveTo(col4Center);
        await tester.pumpAndSettle();
        expect(
          tester.widget<DiscCell>(find.byType(DiscCell).at(4 * 6 + 5)).isPreview,
          isTrue,
        );

        // Sai do tabuleiro -> limpa prévia
        await mouse.moveTo(const Offset(2, 2));
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<DiscCell>(find.byType(DiscCell))
              .where((c) => c.isPreview),
          isEmpty,
        );
      },
    );

    testWidgets(
      'follows finger press-and-slide across columns on touch, drops on release and cancels if slid outside',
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

        // Pressiona dedo na coluna 1 -> prévia aparece na base da coluna 1
        final col1Pos = tester.getCenter(find.byType(DiscCell).at(1 * 6 + 2));
        final col5Pos = tester.getCenter(find.byType(DiscCell).at(5 * 6 + 2));

        final touch = await tester.startGesture(col1Pos);
        await tester.pump();
        expect(
          tester.widget<DiscCell>(find.byType(DiscCell).at(1 * 6 + 5)).isPreview,
          isTrue,
        );
        expect(tappedColumns, isEmpty);

        // Desliza o dedo para a coluna 5 -> prévia acompanha para a coluna 5
        await touch.moveTo(col5Pos);
        await tester.pump();
        expect(
          tester.widget<DiscCell>(find.byType(DiscCell).at(1 * 6 + 5)).isPreview,
          isFalse,
        );
        expect(
          tester.widget<DiscCell>(find.byType(DiscCell).at(5 * 6 + 5)).isPreview,
          isTrue,
        );

        // Solta na coluna 5 -> joga na coluna 5 e limpa a prévia
        await touch.up();
        await tester.pump();
        expect(tappedColumns, [5]);
        expect(
          tester
              .widgetList<DiscCell>(find.byType(DiscCell))
              .where((c) => c.isPreview),
          isEmpty,
        );

        // Pressiona na coluna 2, desliza para fora do tabuleiro e solta -> cancela jogada
        final col2Pos = tester.getCenter(find.byType(DiscCell).at(2 * 6 + 2));
        final cancelTouch = await tester.startGesture(col2Pos);
        await tester.pump();
        expect(
          tester.widget<DiscCell>(find.byType(DiscCell).at(2 * 6 + 5)).isPreview,
          isTrue,
        );

        await cancelTouch.moveTo(const Offset(5, 5));
        await tester.pump();
        expect(
          tester
              .widgetList<DiscCell>(find.byType(DiscCell))
              .where((c) => c.isPreview),
          isEmpty,
        );

        await cancelTouch.up();
        await tester.pump();
        expect(tappedColumns, [5]);
      },
    );
  });
}

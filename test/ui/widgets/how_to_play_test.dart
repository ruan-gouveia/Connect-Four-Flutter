import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_button.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_modal.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

void main() {
  group('HowToPlayButton', () {
    testWidgets('renders yellow Neobrutalism button with ? and sinks on tapDown', (
      WidgetTester tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: HowToPlayButton(
                depth: 4,
                onTap: () => taps++,
              ),
            ),
          ),
        ),
      );

      expect(find.text('?'), findsOneWidget);

      final animBefore = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final dec = animBefore.decoration! as BoxDecoration;
      expect(dec.color, NbColors.board);
      expect(dec.border, Border.all(color: NbColors.ink, width: 3));

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(HowToPlayButton)),
      );
      await tester.pump();

      final animPressed = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(animPressed.transform, Matrix4.translationValues(4, 4, 0));
      expect(taps, 0);

      await gesture.up();
      await tester.pumpAndSettle();

      final animReleased = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(animReleased.transform, Matrix4.translationValues(0, 0, 0));
      expect(taps, 1);
    });
  });

  group('HowToPlayModal', () {
    testWidgets(
      'renders tilted yellow sticker, 4 alternating red/blue bouncing discs, 4 mint numbered steps and Entendi! button',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: HowToPlayModal(onDismissButton: () {}),
            ),
          ),
        );

        expect(find.text('Como jogar?'), findsOneWidget);
        expect(find.text('Entendi!'), findsOneWidget);
        expect(find.text('1'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(
          find.textContaining('teclas 1 a 7'),
          findsOneWidget,
        );
        expect(
          find.textContaining('42 casas'),
          findsOneWidget,
        );

        // Verifica as 4 fichas alternando vermelho e azul
        final expectedColors = [
          NbColors.humanRed,
          NbColors.cpuBlue,
          NbColors.humanRed,
          NbColors.cpuBlue,
        ];
        for (var i = 0; i < 4; i++) {
          final disc = tester.widget<Container>(
            find.byKey(Key('how_to_play_disc_$i')),
          );
          expect((disc.decoration! as BoxDecoration).color, expectedColors[i]);
        }

        // Verifica que o botão Entendi! é verde-menta
        final button = tester.widget<NbButton>(find.byType(NbButton));
        expect(button.color, NbColors.mint);

        // Avança animação de pulo das fichas sem erros
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('closes with Entendi!, Escape key, and tapping outside', (
      WidgetTester tester,
    ) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    lastResult = await showHowToPlayModal(context: context);
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      // Fecha com "Entendi!"
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HowToPlayModal), findsOneWidget);

      await tester.tap(find.text('Entendi!'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(HowToPlayModal), findsNothing);
      expect(lastResult, isTrue);

      // Fecha com Esc
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(HowToPlayModal), findsNothing);
      expect(lastResult, isNull);

      // Fecha tocando fora
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(HowToPlayModal), findsNothing);
      expect(lastResult, isNull);
    });
  });
}

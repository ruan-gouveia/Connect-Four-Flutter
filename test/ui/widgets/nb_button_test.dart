import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_button.dart';

void main() {
  group('NbButton', () {
    testWidgets(
      'presses into its shadow on tap down and triggers onTap on tap up',
      (WidgetTester tester) async {
        var tapCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: NbButton(
                  label: 'Nova partida',
                  color: NbColors.mint,
                  depth: 5,
                  onTap: () => tapCount++,
                ),
              ),
            ),
          ),
        );

        final mouseRegion = tester.widget<MouseRegion>(
          find.descendant(
            of: find.byType(NbButton),
            matching: find.byType(MouseRegion),
          ),
        );
        expect(mouseRegion.cursor, SystemMouseCursors.click);

        final initialContainer = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        expect(initialContainer.duration, const Duration(milliseconds: 70));
        expect(initialContainer.transform, Matrix4.translationValues(0, 0, 0));
        expect((initialContainer.decoration! as BoxDecoration).boxShadow, const [
          BoxShadow(color: NbColors.ink, offset: Offset(5, 5), blurRadius: 0),
        ]);

        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(NbButton)),
        );
        await tester.pump();

        final pressedContainer = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        expect(pressedContainer.transform, Matrix4.translationValues(5, 5, 0));
        expect((pressedContainer.decoration! as BoxDecoration).boxShadow, const [
          BoxShadow(color: NbColors.ink, offset: Offset.zero, blurRadius: 0),
        ]);
        expect(tapCount, 0);

        await gesture.up();
        await tester.pumpAndSettle();

        final releasedContainer = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        expect(releasedContainer.transform, Matrix4.translationValues(0, 0, 0));
        expect(
          (releasedContainer.decoration! as BoxDecoration).boxShadow,
          const [
            BoxShadow(color: NbColors.ink, offset: Offset(5, 5), blurRadius: 0),
          ],
        );
        expect(tapCount, 1);
      },
    );

    testWidgets('restores visual state without calling onTap on tap cancel', (
      WidgetTester tester,
    ) async {
      var tapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: NbButton(
                label: 'Zerar placar',
                color: NbColors.white,
                onTap: () => tapCount++,
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(NbButton)),
      );
      await tester.pump();

      await gesture.cancel();
      await tester.pumpAndSettle();

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.transform, Matrix4.translationValues(0, 0, 0));
      expect((container.decoration! as BoxDecoration).boxShadow, const [
        BoxShadow(color: NbColors.ink, offset: Offset(5, 5), blurRadius: 0),
      ]);
      expect(tapCount, 0);
    });

    testWidgets('ignores taps and uses basic cursor when disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: NbButton(
                label: 'Desabilitado',
                color: NbColors.white,
                onTap: null,
              ),
            ),
          ),
        ),
      );

      final mouseRegion = tester.widget<MouseRegion>(
        find.descendant(
          of: find.byType(NbButton),
          matching: find.byType(MouseRegion),
        ),
      );
      expect(mouseRegion.cursor, SystemMouseCursors.basic);

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(NbButton)),
      );
      await tester.pump();

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(container.transform, Matrix4.translationValues(0, 0, 0));
      expect((container.decoration! as BoxDecoration).boxShadow, const [
        BoxShadow(color: NbColors.ink, offset: Offset(5, 5), blurRadius: 0),
      ]);

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}

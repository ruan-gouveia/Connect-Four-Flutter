import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/sound_toggle_button.dart';

void main() {
  group('SoundToggleButton', () {
    testWidgets('renders mint button with volume_up icon and ON badge when enabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SoundToggleButton(
                isSoundEnabled: true,
                onToggle: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      expect(find.byIcon(Icons.volume_off_rounded), findsNothing);
      expect(find.text('ON'), findsOneWidget);
      expect(find.text('OFF'), findsNothing);

      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(SoundToggleButton),
              matching: find.byType(Container),
            ),
          )
          .where((c) => c.decoration is BoxDecoration)
          .toList();

      expect(containers.length, 2);
      final bodyDec = containers[0].decoration! as BoxDecoration;
      final badgeDec = containers[1].decoration! as BoxDecoration;
      expect(bodyDec.color, NbColors.mint);
      expect(bodyDec.border, Border.all(color: NbColors.ink, width: 3));
      expect(badgeDec.color, NbColors.board);
      expect(badgeDec.border, Border.all(color: NbColors.ink, width: 2.5));
    });

    testWidgets('renders white button with volume_off icon and OFF badge when disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SoundToggleButton(
                isSoundEnabled: false,
                onToggle: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
      expect(find.text('OFF'), findsOneWidget);
      expect(find.text('ON'), findsNothing);

      final containers = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(SoundToggleButton),
              matching: find.byType(Container),
            ),
          )
          .where((c) => c.decoration is BoxDecoration)
          .toList();

      final bodyDec = containers[0].decoration! as BoxDecoration;
      final badgeDec = containers[1].decoration! as BoxDecoration;
      expect(bodyDec.color, NbColors.white);
      expect(badgeDec.color, NbColors.board);
    });

    testWidgets('animates press on tapDown and calls onToggle on tapUp', (
      WidgetTester tester,
    ) async {
      var toggles = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SoundToggleButton(
                isSoundEnabled: true,
                depth: 4,
                onToggle: () => toggles++,
              ),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SoundToggleButton)),
      );
      await tester.pump();

      final pressedAnim = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(pressedAnim.transform, Matrix4.translationValues(4, 4, 0));
      expect(toggles, 0);

      await gesture.up();
      await tester.pumpAndSettle();

      final releasedAnim = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect(releasedAnim.transform, Matrix4.translationValues(0, 0, 0));
      expect(toggles, 1);
    });
  });
}

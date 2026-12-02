import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/ui/widgets/nb_box.dart';

void main() {
  group('NbBox', () {
    testWidgets('applies default Neobrutalism border, shadow, and padding', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: NbBox(child: Text('Conteúdo'))),
        ),
      );

      expect(find.text('Conteúdo'), findsOneWidget);

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(NbBox),
          matching: find.byType(Container),
        ),
      );
      expect(container.padding, const EdgeInsets.all(12));

      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, NbColors.white);
      expect(decoration.borderRadius, BorderRadius.circular(14));
      expect(decoration.border, Border.all(color: NbColors.ink, width: 3));
      expect(decoration.boxShadow, const [
        BoxShadow(color: NbColors.ink, offset: Offset(6, 6), blurRadius: 0),
      ]);
    });

    testWidgets('allows customizing color, padding, shadow, radius, and border', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: NbBox(
              color: NbColors.board,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shadow: 8,
              radius: 20,
              borderWidth: 4,
              child: Text('Custom'),
            ),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(NbBox),
          matching: find.byType(Container),
        ),
      );
      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      );

      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, NbColors.board);
      expect(decoration.borderRadius, BorderRadius.circular(20));
      expect(decoration.border, Border.all(color: NbColors.ink, width: 4));
      expect(decoration.boxShadow, const [
        BoxShadow(color: NbColors.ink, offset: Offset(8, 8), blurRadius: 0),
      ]);
    });
  });
}

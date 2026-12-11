import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/core/theme/nb_theme.dart';
import 'package:connect_four_flutter/models/game_state.dart';
import 'package:connect_four_flutter/services/game_storage_service.dart';
import 'package:connect_four_flutter/services/sound_service.dart';
import 'package:connect_four_flutter/ui/pages/game_page.dart';
import 'package:connect_four_flutter/ui/pages/splash_gate_page.dart';

class _StubStorage extends GameStorageService {
  int loadCalls = 0;

  @override
  Future<GameSnapshot?> loadSnapshot() async {
    loadCalls++;
    return null;
  }

  @override
  Future<void> saveSnapshot(GameSnapshot snapshot) async {}

  @override
  Future<bool> loadSoundMuted() async => false;

  @override
  Future<void> saveSoundMuted(bool muted) async {}
}

class _TrackingSoundService extends NoOpSoundService {
  int warmUpCalls = 0;

  @override
  Future<void> warmUp() async {
    warmUpCalls++;
  }
}

void main() {
  group('AppSplashShell & SplashContent', () {
    testWidgets(
      'displays Connect 4, mint triangle with black outline, circular falling discs, warms up audio and transitions to GamePage',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final storage = _StubStorage();
        final sound = _TrackingSoundService();
        final controller = GameController(storage: storage, sound: sound);
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: AppSplashShell(
              controller: controller,
              minSplashDuration: const Duration(milliseconds: 900),
              wipeDuration: const Duration(milliseconds: 500),
            ),
          ),
        );

        // No instante inicial a splash está visível com título Connect 4 e triângulo menta desenhado
        expect(find.byType(SplashContent), findsOneWidget);
        expect(find.byType(GamePage), findsNothing);
        expect(find.text('Connect 4'), findsOneWidget);
        expect(find.byKey(const Key('splash_mint_triangle')), findsOneWidget);

        // Avança após o início pós-frame + pop-ups até a fase de preenchimento das fichas
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 500));
        expect(storage.loadCalls, 1);
        expect(sound.warmUpCalls, 1);
        expect(find.byType(ClipOval), findsNWidgets(7));

        final filledDiscs = tester
            .widgetList<Container>(
              find.descendant(
                of: find.byType(ClipOval),
                matching: find.byType(Container),
              ),
            )
            .where((c) {
              final dec = c.decoration;
              return dec is BoxDecoration &&
                  dec.shape == BoxShape.circle &&
                  (dec.color == NbColors.humanRed ||
                      dec.color == NbColors.cpuBlue);
            })
            .toList();
        expect(filledDiscs, isNotEmpty);

        // Conclui progresso + transição em 5 faixas e entrega a GamePage pronta
        await tester.pumpAndSettle();

        expect(find.byType(SplashContent), findsNothing);
        expect(find.byType(GamePage), findsOneWidget);
        expect(find.text('Connect 4'), findsOneWidget);
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(800, 360),
    ]) {
      testWidgets('renders SplashContent without overflow on ${size.width.toInt()}x${size.height.toInt()}', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final intro = AnimationController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 1000),
          value: 1.0,
        );
        final ambient = AnimationController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 5000),
          value: 0.35,
        );
        addTearDown(() {
          intro.dispose();
          ambient.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: SplashContent(
              introAnimation: intro,
              ambientAnimation: ambient,
              progress: 0.65,
              filledSlots: 4,
              statusMessage: 'Treinando a CPU…',
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text('Connect 4'), findsOneWidget);
        expect(find.text('65%'), findsOneWidget);
        expect(find.text('Treinando a CPU…'), findsOneWidget);
      });
    }
  });
}

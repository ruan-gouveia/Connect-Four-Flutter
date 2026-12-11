import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:connect_four_flutter/app.dart';
import 'package:connect_four_flutter/controllers/game_controller.dart';
import 'package:connect_four_flutter/core/theme/nb_colors.dart';
import 'package:connect_four_flutter/core/theme/nb_theme.dart';
import 'package:connect_four_flutter/logic/cpu_ai.dart';
import 'package:connect_four_flutter/models/cpu_difficulty.dart';
import 'package:connect_four_flutter/models/game_state.dart';
import 'package:connect_four_flutter/models/player.dart';
import 'package:connect_four_flutter/services/game_storage_service.dart';
import 'package:connect_four_flutter/services/sound_service.dart';
import 'package:connect_four_flutter/ui/pages/game_page.dart';
import 'package:connect_four_flutter/ui/widgets/action_buttons_row.dart';
import 'package:connect_four_flutter/ui/widgets/board_grid.dart';
import 'package:connect_four_flutter/ui/widgets/difficulty_selector.dart';
import 'package:connect_four_flutter/ui/widgets/disc_cell.dart';
import 'package:connect_four_flutter/ui/widgets/game_over_modal.dart';
import 'package:connect_four_flutter/ui/widgets/header_title.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_button.dart';
import 'package:connect_four_flutter/ui/widgets/how_to_play_modal.dart';
import 'package:connect_four_flutter/ui/widgets/scoreboard_row.dart';
import 'package:connect_four_flutter/ui/widgets/sound_toggle_button.dart';
import 'package:connect_four_flutter/ui/widgets/status_banner.dart';
import 'package:connect_four_flutter/ui/widgets/victory_confetti_overlay.dart';

class _ScriptedCpuAi extends CpuAi {
  _ScriptedCpuAi(this.moves);

  final List<int> moves;
  int _index = 0;

  @override
  Future<int> chooseMove(List<Player> board, CpuDifficulty difficulty) async {
    if (moves.isEmpty) return -1;
    final col = moves[_index < moves.length ? _index : moves.length - 1];
    _index++;
    return col;
  }
}

class _MemoryStorage extends GameStorageService {
  GameSnapshot? snapshot;
  bool soundMuted = false;

  @override
  Future<GameSnapshot?> loadSnapshot() async => snapshot;

  @override
  Future<void> saveSnapshot(GameSnapshot snapshot) async {
    this.snapshot = snapshot;
  }

  @override
  Future<bool> loadSoundMuted() async => soundMuted;

  @override
  Future<void> saveSoundMuted(bool muted) async {
    soundMuted = muted;
  }
}

class _CountingSoundService extends NoOpSoundService {
  int buttonClicks = 0;
  int toggleSounds = 0;

  @override
  Future<void> playButtonClick() async {
    if (!isMuted) {
      buttonClicks++;
    }
  }

  @override
  Future<void> playSoundToggle() async {
    if (!isMuted) {
      toggleSounds++;
    }
  }
}

Future<void> _setSurfaceSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

const _audioChannels = <String>[
  'xyz.luan/audioplayers.global',
  'xyz.luan/audioplayers.global/events',
  'xyz.luan/audioplayers',
  'xyz.luan/audioplayers/events/lig4_ui',
  'xyz.luan/audioplayers/events/lig4_disc',
  'xyz.luan/audioplayers/events/lig4_outcome',
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in _audioChannels) {
      messenger.setMockMethodCallHandler(
        MethodChannel(channel),
        (_) async => null,
      );
    }
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in _audioChannels) {
      messenger.setMockMethodCallHandler(MethodChannel(channel), null);
    }
  });

  group('ConnectFourApp & GamePage core flows', () {
    testWidgets(
      'renderiza ConnectFourApp com tema Neobrutalism, sem debug banner e tabuleiro inicial vazio',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));
        await tester.pumpWidget(const ConnectFourApp());
        await tester.pumpAndSettle();

        final materialApp = tester.widget<MaterialApp>(
          find.byType(MaterialApp),
        );
        expect(materialApp.title, 'Connect 4');
        expect(materialApp.debugShowCheckedModeBanner, isFalse);
        expect(materialApp.theme?.scaffoldBackgroundColor, NbColors.background);

        expect(find.text('Connect 4'), findsOneWidget);
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);
        expect(find.text('Fácil'), findsOneWidget);
        expect(find.text('Médio'), findsOneWidget);
        expect(find.text('Difícil'), findsOneWidget);
        expect(find.text('Nova partida'), findsOneWidget);
        expect(find.text('Zerar placar'), findsOneWidget);

        final cells = tester.widgetList<DiscCell>(find.byType(DiscCell));
        expect(cells.length, 42);
        expect(cells.every((cell) => cell.player == Player.none), isTrue);
      },
    );

    testWidgets(
      'executa lance humano em vermelho, exibe CPU pensando..., recebe resposta azul da CPU e reseta partida',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));
        await tester.pumpWidget(const ConnectFourApp());
        await tester.pumpAndSettle();

        // Seleciona dificuldade Fácil para resposta rápida da IA real
        await tester.tap(find.text('Fácil'));
        await tester.pumpAndSettle();

        // Toca na coluna 0 -> ficha humana vermelha cai na base (linha 5, índice 5 na coluna 0)
        await tester.tap(find.byType(DiscCell).at(0));
        await tester.pump();

        expect(find.text('CPU pensando...'), findsOneWidget);

        final humanBottomCellFinder = find.byType(DiscCell).at(5);
        final humanCell = tester.widget<DiscCell>(humanBottomCellFinder);
        expect(humanCell.player, Player.human);

        final humanDiscContainer = tester.widget<Container>(
          find.descendant(
            of: humanBottomCellFinder,
            matching: find.byType(Container),
          ),
        );
        expect(
          (humanDiscContainer.decoration as BoxDecoration).color,
          NbColors.humanRed,
        );

        // Avança o delay da CPU (450ms) e aguarda o Isolate da IA responder
        await tester.pump(const Duration(milliseconds: 800));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);
        final allCells = tester
            .widgetList<DiscCell>(find.byType(DiscCell))
            .toList();
        expect(
          allCells.where((cell) => cell.player == Player.human).length,
          1,
        );
        expect(allCells.where((cell) => cell.player == Player.cpu).length, 1);

        // Nova partida limpa o tabuleiro
        await tester.tap(find.text('Nova partida'));
        await tester.pumpAndSettle();

        final resetCells = tester.widgetList<DiscCell>(find.byType(DiscCell));
        expect(resetCells.every((cell) => cell.player == Player.none), isTrue);
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);

        // Zerar placar mantém tela funcional e tabuleiro limpo
        await tester.tap(find.text('Zerar placar'));
        await tester.pumpAndSettle();
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);
      },
    );
  });

  group('GamePage responsive layout & integration', () {
    testWidgets(
      'connects all HUD widgets and BoardGrid to GameController in real time',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));

        final controller = GameController(
          ai: _ScriptedCpuAi([6, 6, 6]),
          cpuMoveDelay: const Duration(milliseconds: 20),
          storage: _MemoryStorage(),
          sound: NoOpSoundService(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HeaderTitle), findsOneWidget);
        expect(find.byType(HowToPlayButton), findsOneWidget);
        expect(find.byType(SoundToggleButton), findsOneWidget);
        expect(find.text('ON'), findsOneWidget);
        expect(find.byType(ScoreboardRow), findsOneWidget);
        expect(find.byType(DifficultySelector), findsOneWidget);
        expect(find.byType(StatusBanner), findsOneWidget);
        expect(find.byType(BoardGrid), findsOneWidget);
        expect(find.byType(ActionButtonsRow), findsOneWidget);
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);

        // Alterna botão de som ON -> OFF -> ON
        await tester.tap(find.byType(SoundToggleButton));
        await tester.pumpAndSettle();
        expect(controller.isSoundMuted, isTrue);
        expect(find.text('OFF'), findsOneWidget);

        await tester.tap(find.byType(SoundToggleButton));
        await tester.pumpAndSettle();
        expect(controller.isSoundMuted, isFalse);
        expect(find.text('ON'), findsOneWidget);

        // Altera dificuldade
        await tester.tap(find.text('Difícil'));
        await tester.pumpAndSettle();
        expect(controller.difficulty, CpuDifficulty.hard);

        // Faz 4 jogadas nas colunas 0, 1, 2, 3 para vitória horizontal
        for (var col = 0; col < 3; col++) {
          final cellInColumn = find.byType(DiscCell).at(col * 6);
          await tester.tap(cellInColumn);
          await tester.pump();
          expect(find.text('CPU pensando...'), findsOneWidget);
          await tester.pump(const Duration(milliseconds: 40));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.byType(DiscCell).at(3 * 6));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(controller.isGameOver, isTrue);
        expect(controller.winner, Player.human);
        expect(controller.humanWins, 1);
        expect(find.text('Você venceu!'), findsOneWidget);
        // Antes de 1,5s: modal ainda fechado e confete de vitória ativo
        expect(find.byType(GameOverModal), findsNothing);
        expect(find.byType(VictoryConfettiOverlay), findsOneWidget);

        // Após completar o atraso de 1,5s: modal abre com o resumo da vitória
        await tester.pump(const Duration(milliseconds: 1100));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(GameOverModal), findsOneWidget);
        expect(
          find.text('Quatro em linha em 7 jogadas. Mandou bem!'),
          findsOneWidget,
        );

        // Tocar em "Ver tabuleiro" fecha o modal para visualizar a linha vencedora
        await tester.tap(find.text('Ver tabuleiro'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(find.byType(GameOverModal), findsNothing);

        // Nova partida preserva placar e limpa o confete
        await tester.tap(find.text('Nova partida'));
        await tester.pumpAndSettle();
        expect(controller.moves, 0);
        expect(controller.humanWins, 1);
        expect(find.byType(VictoryConfettiOverlay), findsNothing);
        expect(find.text('Sua vez: toque numa coluna'), findsOneWidget);

        // Zerar placar limpa vitórias
        await tester.tap(find.text('Zerar placar'));
        await tester.pumpAndSettle();
        expect(controller.humanWins, 0);
      },
    );

    testWidgets(
      'opens CPU victory modal after 1.5s without confetti and supports Jogar de novo',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));

        final controller = GameController(
          ai: _ScriptedCpuAi([6, 6, 6, 6]),
          cpuMoveDelay: const Duration(milliseconds: 20),
          storage: _MemoryStorage(),
          sound: NoOpSoundService(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        for (final col in [0, 1, 0, 2]) {
          await tester.tap(find.byType(DiscCell).at(col * 6));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 40));
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(controller.isGameOver, isTrue);
        expect(controller.winner, Player.cpu);
        expect(find.byType(VictoryConfettiOverlay), findsNothing);
        expect(find.byType(GameOverModal), findsNothing);

        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();

        expect(find.byType(GameOverModal), findsOneWidget);
        expect(
          find.text('Quase! Tente outra estratégia na próxima.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Jogar de novo'));
        await tester.pumpAndSettle();

        expect(find.byType(GameOverModal), findsNothing);
        expect(controller.isGameOver, isFalse);
        expect(controller.cpuWins, 1);
        expect(controller.moves, 0);
      },
    );

    testWidgets(
      'cancels pending game-over modal and confetti if Nova partida is tapped within 1.5s',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));

        final controller = GameController(
          ai: _ScriptedCpuAi([6, 6, 6]),
          cpuMoveDelay: const Duration(milliseconds: 20),
          storage: _MemoryStorage(),
          sound: NoOpSoundService(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        for (var col = 0; col < 3; col++) {
          await tester.tap(find.byType(DiscCell).at(col * 6));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 40));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byType(DiscCell).at(3 * 6));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(VictoryConfettiOverlay), findsOneWidget);
        expect(find.byType(GameOverModal), findsNothing);

        await tester.tap(find.text('Nova partida'));
        await tester.pump(const Duration(milliseconds: 2000));
        await tester.pumpAndSettle();

        expect(find.byType(GameOverModal), findsNothing);
        expect(find.byType(VictoryConfettiOverlay), findsNothing);
        expect(controller.isGameOver, isFalse);
      },
    );

    testWidgets(
      'supports keys 1-7 to play columns, blocks keys 1-7 while HowToPlayModal is open and respects sound mute',
      (WidgetTester tester) async {
        await _setSurfaceSize(tester, const Size(412, 915));

        final sound = _CountingSoundService();
        final controller = GameController(
          ai: _ScriptedCpuAi([6]),
          cpuMoveDelay: const Duration(milliseconds: 20),
          storage: _MemoryStorage(),
          sound: sound,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        // Abre o modal "Como jogar?" com som ligado -> toca o mesmo áudio do botão de som
        await tester.tap(find.byType(HowToPlayButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(HowToPlayModal), findsOneWidget);
        expect(sound.toggleSounds, 1);

        // Enquanto o modal está aberto, teclas 1 a 7 NÃO jogam
        await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
        await tester.pump();
        expect(controller.moves, 0);

        // Fecha com "Entendi!" -> toca clique
        await tester.tap(find.text('Entendi!'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(find.byType(HowToPlayModal), findsNothing);
        expect(sound.buttonClicks, 1);

        // Com o modal fechado, tecla 4 joga na coluna 3 (índice base 3)
        await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
        await tester.pump();
        expect(controller.moves, 1);
        expect(controller.board[5 * 7 + 3], Player.human);

        await tester.pump(const Duration(milliseconds: 40));
        await tester.pumpAndSettle();
        expect(controller.moves, 2);

        // Desliga o som -> clicar em "?" respeita o mudo (não incrementa toggleSounds)
        await tester.tap(find.byType(SoundToggleButton));
        await tester.pumpAndSettle();
        expect(controller.isSoundMuted, isTrue);

        final togglesBeforeMuteOpen = sound.toggleSounds;
        await tester.tap(find.byType(HowToPlayButton));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(HowToPlayModal), findsOneWidget);
        expect(sound.toggleSounds, togglesBeforeMuteOpen);

        // Fecha com Esc
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump();
        expect(find.byType(HowToPlayModal), findsNothing);
      },
    );

    testWidgets(
      'uses vertical portrait layout on tall screens and two-column landscape layout on short wide screens',
      (WidgetTester tester) async {
        final controller = GameController(
          storage: _MemoryStorage(),
          sound: NoOpSoundService(),
        );
        addTearDown(controller.dispose);

        // Retrato (celular)
        await _setSurfaceSize(tester, const Size(390, 844));
        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        final portraitHeader = tester.getCenter(find.byType(HeaderTitle));
        final portraitBoard = tester.getCenter(find.byType(BoardGrid));
        final portraitActions = tester.getCenter(find.byType(ActionButtonsRow));

        expect(portraitHeader.dy, lessThan(portraitBoard.dy));
        expect(portraitBoard.dy, lessThan(portraitActions.dy));
        expect((portraitHeader.dx - portraitBoard.dx).abs(), lessThan(5));

        // Paisagem larga/baixa (Desktop/Web ou celular girado)
        tester.view.physicalSize = const Size(1024, 600);
        await tester.pumpAndSettle();

        final landscapeHeader = tester.getCenter(find.byType(HeaderTitle));
        final landscapeBoard = tester.getCenter(find.byType(BoardGrid));
        final landscapeActions = tester.getCenter(
          find.byType(ActionButtonsRow),
        );

        expect(landscapeHeader.dx, lessThan(landscapeBoard.dx));
        expect(landscapeActions.dx, lessThan(landscapeBoard.dx));
        expect(tester.takeException(), isNull);
      },
    );

    final resolutions = <({String name, Size size})>[
      (name: 'small phone portrait (320x568)', size: const Size(320, 568)),
      (name: 'compact Android portrait (360x640)', size: const Size(360, 640)),
      (name: 'standard phone portrait (390x844)', size: const Size(390, 844)),
      (name: 'small phone landscape (667x375)', size: const Size(667, 375)),
      (name: 'modern phone landscape (844x390)', size: const Size(844, 390)),
      (name: 'tablet portrait (768x1024)', size: const Size(768, 1024)),
      (name: 'short desktop landscape (1024x600)', size: const Size(1024, 600)),
      (name: 'default desktop window (1280x720)', size: const Size(1280, 720)),
      (name: 'laptop browser viewport (1280x650)', size: const Size(1280, 650)),
      (name: 'tiny square window (400x350)', size: const Size(400, 350)),
      (name: 'ultra-short wide window (800x280)', size: const Size(800, 280)),
    ];

    for (final entry in resolutions) {
      testWidgets('renders with zero overflow on ${entry.name}', (
        WidgetTester tester,
      ) async {
        await _setSurfaceSize(tester, entry.size);
        final controller = GameController(
          storage: _MemoryStorage(),
          sound: NoOpSoundService(),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: NbTheme.light,
            home: GamePage(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(HeaderTitle), findsOneWidget);
        expect(find.byType(HowToPlayButton), findsOneWidget);
        expect(find.byType(SoundToggleButton), findsOneWidget);
        expect(find.byType(ScoreboardRow), findsOneWidget);
        expect(find.byType(DifficultySelector), findsOneWidget);
        expect(find.byType(StatusBanner), findsOneWidget);
        expect(find.byType(BoardGrid), findsOneWidget);
        expect(find.byType(ActionButtonsRow), findsOneWidget);
      });
    }
  });
}

# Connect 4 (Lig 4) — Flutter

Aplicativo multiplataforma do clássico jogo de tabuleiro **Connect 4 (Lig 4)** desenvolvido em **Flutter** para o **Projeto 3 da disciplina de Programação para Dispositivos Móveis**, com identidade visual **Neobrutalism**, tela splash animada com pré-carregamento, efeitos sonoros com botão de mudo, hover e prévia de queda de ficha (mouse e toque), modais de fim de partida com confete, Inteligência Artificial ajustável por dificuldade, persistência de estado em segundo plano e suporte completo para **Android, iOS, Web, Windows, macOS e Linux**.

---

## Visão Geral e Regras do Jogo

O **Connect 4** é disputado em uma grade vertical de **7 colunas por 6 linhas** (**42 espaços** no total, com até **21 fichas** por jogador):

- **Jogador Humano (Vermelho `#FF4B4B`):** sempre inicia a partida.
- **CPU (Azul `#3D7BFF`):** responde automaticamente em turnos alternados.
- **Gravidade:** ao escolher uma coluna, a ficha cai e ocupa sempre a **linha mais baixa ainda vazia** naquela coluna.
- **Hover e prévia de queda:** no Desktop/Web (mouse) e no celular (dedo pressionado + arraste entre colunas), a coluna ativa recebe destaque translúcido e a casa mais baixa disponível mostra uma prévia suave da ficha (`#FF9B8E`); arrastar o dedo para fora do tabuleiro antes de soltar cancela a jogada.
- **Vitória:** vence o primeiro jogador que alinhar **4 fichas da sua cor** na **horizontal**, **vertical** ou **diagonal** (principal ou secundária). As 4 fichas vencedoras recebem destaque visual imediato, acompanhadas de confete Neobrutalism na vitória humana e modal de resultado após `1,5s`.
- **Empate:** caso todos os **42 espaços** sejam preenchidos sem alinhamento de 4 fichas, a partida encerra empatada com modal dedicado após `1,5s`.
- **Placar acumulado:** o aplicativo contabiliza continuamente vitórias de **Você**, **Empates** e **CPU**, permitindo iniciar uma **Nova partida** (preservando o placar) ou **Zerar placar** a qualquer momento.

---

## Identidade Visual — Neobrutalism

A interface adota o estilo **Neobrutalism**, caracterizado por bordas pretas espessas (`3px` padrão e `5px` nas fichas vencedoras), sombras rígidas deslocadas sem desfoque (`blurRadius: 0`), alto contraste, animação física de pressão nos botões (`NbButton` e `SoundToggleButton`) e queda das fichas com física de quique (`Curves.bounceOut`).

### Capturas da Aplicação

| Tela Principal no Android (`Connect 4`) | Destaque das 4 Fichas Vencedoras |
| :---: | :---: |
| <img width="300" alt="Tela principal do Connect 4 no Android em estilo Neobrutalism" src="docs/screenshot_home.jpg" /> | <img width="360" alt="Destaque de vitória diagonal no tabuleiro 7x6" src="https://github.com/user-attachments/assets/e752a2a4-16d2-4459-80dd-160c20d90f49" /> |

**Animação de queda com quique (`Curves.bounceOut`):**

<img width="720" alt="Sequência da animação de queda da ficha no tabuleiro" src="https://github.com/user-attachments/assets/23223a61-acd5-4ec1-8859-e270e9de22f4" />

### Paleta de Cores (`NbColors`)

| Token | Hex | Uso na Interface |
| :--- | :---: | :--- |
| `NbColors.ink` | `#000000` | Contornos sólidos, textos e sombras rígidas |
| `NbColors.background` | `#D9C8FF` | Fundo principal (lavanda) e fundo nativo de abertura |
| `NbColors.board` | `#FFD93D` | Moldura do tabuleiro 7×6, dificuldade ativa, mini-placar, badge `ON/OFF` e empate |
| `NbColors.humanRed` | `#FF4B4B` | Fichas e marcador do jogador humano (`#FF9B8E` na prévia de queda) |
| `NbColors.cpuBlue` | `#3D7BFF` | Fichas e marcador da CPU |
| `NbColors.pink` | `#FF9BD2` | Badge inclinado `"Connect 4"`, banner e modal de vitória da CPU |
| `NbColors.mint` | `#7DF9B6` | Botão `"Nova partida"`, som `"ON"`, badge de `%` da splash e vitória humana |
| `NbColors.white` | `#FFFFFF` | Cards de placar, casas vazias, modal, som `"OFF"` e botão `"Zerar placar"` |

### Layout Responsivo

A tela principal (`GamePage`) utiliza `LayoutBuilder` para se adaptar automaticamente sem erros de `overflow`:
- **Retrato completo (`altura >= 600px`):** composição vertical centralizada com o tabuleiro ocupando a área expandida e o botão `SoundToggleButton` alinhado ao cabeçalho.
- **Retrato compacto (`altura < 600px`):** scroll fluido preservando a proporção `7:6` do tabuleiro.
- **Paisagem / Desktop / Web em janelas baixas:** divisão automática em **2 colunas** (painel de controles/placar à esquerda e tabuleiro à direita).

---

## Experiência, Animações e Áudio

### Tela Splash Animada com Pré-carregamento (`AppSplashShell`)
- **Entrada sincronizada pós-primeiro-frame:** garante que a animação comece somente após o primeiro frame ser renderizado, com o ícone caindo de fora do topo da tela com quique (`Curves.bounceOut`) e balanço suave contínuo.
- **Motion Graphics Pop-ups em sequência:** formas geométricas Neobrutalism dispersas (círculo rosa, triângulo verde-menta com contorno preto, quadrado branco e círculo azul), badge rosa **`Connect 4`**, mini-tabuleiro amarelo com **7 fichas circulares** caindo, mensagem de status e badge de porcentagem entram em sequência elástica (`Curves.elasticOut`).
- **Transição em cortina de 5 faixas:** cinco faixas horizontais coloridas varrem a tela com curva `Cubic(0.7, 0.0, 0.3, 1.0)` e atraso escalonado (`70ms`), revelando o jogo já carregado.
- **Pré-carregamento mascarado:** executa em paralelo `GameController.initialize()`, aquecimento das 69 janelas (`BoardEngine.windows`) e `SoundService.warmUp()`, eliminando travamentos no primeiro áudio reproduzido.

### Efeitos Sonoros e Botão ON/OFF (`SoundService` + `SoundToggleButton`)
- Baseado em `audioplayers` (`PlayerMode.lowLatency` fora da Web) com 3 players dedicados (`lig4_ui`, `lig4_disc`, `lig4_outcome`) e proteção silenciosa contra políticas de autoplay.
- **6 efeitos em `assets/sounds/`:** queda de ficha (`disc_drop.mp3`), clique de botões (`button_click.mp3`), alternância de som (`sound_toggle.wav`), vitória (`win.mp3`), derrota (`lose.wav`) e empate (`draw.wav`).
- **Botão Neobrutalism `SoundToggleButton`:** alterna entre menta com badge inclinado **`ON`** e branco com badge **`OFF`**, persistindo a preferência do usuário em `SharedPreferences` (`lig4_sound_muted_v1`).

### Modais de Fim de Partida e Confete (`GameOverModal` + `VictoryConfettiOverlay`)
- **Atraso de `1,5s`:** dá tempo ao jogador de visualizar a linha de 4 fichas vencedoras antes do modal surgir (cancelado automaticamente caso clique em `Nova partida` ou `Zerar placar` antes do prazo).
- **3 variações temáticas:** adesivo inclinado no topo em menta (**"Você venceu!"** com contagem de jogadas), rosa (**"A CPU venceu!"**) e amarelo (**"Empate!"**), acompanhados de frase curta, mini-placar (`Você`, `Empates`, `CPU`) e botões **`Jogar de novo`** e **`Ver tabuleiro`**. Também fecha com **`Esc`** ou tocando fora.
- **Confete Neobrutalism na vitória:** exclusivo para a vitória humana (~5s), lançado simultaneamente dos dois cantos inferiores e caindo do topo com **quadrados, tiras, triângulos e círculos** nas cores do app, todos com contorno preto e sombra dura.

### Ícones e Favicons Multiplataforma
- Nome unificado como **`Connect 4`** em Android, iOS, Web, Windows, macOS e Linux.
- Ícones personalizados gerados para todas as plataformas: **Android Adaptive Icon** (`mipmap-anydpi-v26` + mipmaps legados + fundo de abertura `#D9C8FF`), **iOS** (15 tamanhos opacos em `AppIcon.appiconset`), **macOS** (7 tamanhos), **Web** (`favicon.svg`, `favicon.ico`, PNGs `16/32/180/192/512` e ícones `maskable` no `manifest.json`), **Windows** (`app_icon.ico` multirresolução) e **Linux**.

---

## Arquitetura do Projeto

O código foi estruturado em camadas desacopladas para facilitar manutenção, testes automatizados e trabalho paralelo da equipe:

```text
assets/
├── icons/
│   └── app_icon.png                           # Ícone exibido na tela splash
└── sounds/
    ├── button_click.mp3                       # Clique dos botões de ação e dificuldade
    ├── disc_drop.mp3                          # Queda das fichas (humano e CPU)
    ├── draw.wav                               # Efeito sonoro de empate
    ├── lose.wav                               # Efeito sonoro de derrota
    ├── sound_toggle.wav                       # Feedback ao religar o som
    └── win.mp3                                # Efeito sonoro de vitória

lib/
├── main.dart                                  # Ponto de entrada da aplicação
├── app.dart                                   # MaterialApp raiz ("Connect 4") e AppSplashShell
├── core/
│   ├── constants/
│   │   └── game_constants.dart                # Dimensões (6x7 = 42), alinhamento (4) e tempos de animação
│   └── theme/
│       ├── nb_colors.dart                     # Paleta centralizada Neobrutalism
│       └── nb_theme.dart                      # ThemeData global (Material 3 + tipografia preta)
├── models/
│   ├── player.dart                            # Enum Player (none, human, cpu) com serialização numérica
│   ├── cpu_difficulty.dart                    # Enum CpuDifficulty (Fácil, Médio, Difícil)
│   └── game_state.dart                        # GameSnapshot serializável (JSON) com validação de integridade
├── logic/
│   ├── board_engine.dart                      # Regras puras: gravidade (dropRow), 69 janelas, vitória e empate
│   └── cpu_ai.dart                            # IA Minimax com poda Alfa-Beta (Isolate nativo + yield na Web)
├── services/
│   ├── game_storage_service.dart              # Persistência local (partida, placar e mudo) via shared_preferences
│   └── sound_service.dart                     # Contrato SoundService, AudioSoundService (warmUp) e NoOpSoundService
├── controllers/
│   └── game_controller.dart                   # ChangeNotifier + WidgetsBindingObserver (turnos, áudio, placar e ciclo de vida)
└── ui/
    ├── pages/
    │   ├── splash_gate_page.dart              # Tela splash animada (Motion Graphics + cortina de 5 faixas + pré-carregamento)
    │   └── game_page.dart                     # Tela principal responsiva, atraso de 1,5s do modal e confete de vitória
    └── widgets/
        ├── nb_box.dart                        # Container base Neobrutalism (borda 3px + sombra sem blur)
        ├── nb_button.dart                     # Botão com efeito tátil de compressão sobre a sombra
        ├── header_title.dart                  # Badge "Connect 4" inclinado em rosa
        ├── sound_toggle_button.dart           # Botão liga/desliga som com badge inclinado ON/OFF
        ├── scoreboard_row.dart                # Cards de placar (Você, Empates, CPU)
        ├── difficulty_selector.dart           # Seletor de dificuldade (Fácil, Médio, Difícil)
        ├── status_banner.dart                 # Banner dinâmico dos 5 estados da partida
        ├── board_grid.dart                    # Tabuleiro interativo 7x6 com hover, toque+arraste e prévia de queda
        ├── disc_cell.dart                     # Célula com prévia fantasma, animação bounceOut e anel de vitória
        ├── action_buttons_row.dart            # Botões "Nova partida" e "Zerar placar"
        ├── game_over_modal.dart               # Modal de resultado (vitória, derrota e empate) com mini-placar
        └── victory_confetti_overlay.dart      # Confete Neobrutalism em CustomPainter (~5s)
```

---

## Inteligência Artificial e Sistema de Dificuldade

A CPU (`lib/logic/cpu_ai.dart`) implementa **Minimax com poda Alfa-Beta** sobre as **69 janelas vencedoras** pré-computadas pelo `BoardEngine`:

- **Ordenação central (`[3, 2, 4, 1, 5, 0, 6]`):** avalia primeiro a coluna central e suas adjacentes, acelerando os cortes Alfa-Beta e favorecendo jogadas estratégicas.
- **Heurística posicional:** bonifica controle da coluna central (`±6`), sequências abertas de 3 fichas (`+50` para CPU / `-80` para bloquear ameaça humana) e duplas (`±5`).
- **Vitórias rápidas:** vitórias recebem `1.000.000 + depth` (e derrotas `-1.000.000 - depth`), induzindo a IA a encerrar a partida no menor número de turnos.
- **Execução fluida a 60fps:** nas plataformas nativas (Android, iOS, Windows, macOS e Linux), a busca roda em segundo plano via `compute()` (*Isolate*); na **Web** (`kIsWeb`), a busca cede periodicamente o *event loop* para manter as animações suaves.

| Dificuldade | Profundidade (`depth`) | Chance de Lance Aleatório | Perfil |
| :--- | :---: | :---: | :--- |
| **Fácil** | `2` | `45%` | Acessível para iniciantes, permite aberturas e erros ocasionais |
| **Médio** | `4` | `10%` | Desafio equilibrado com bloqueios táticos e variedade |
| **Difícil** | `6` | `0%` | Busca determinística profunda com bloqueio agressivo |

---

## Persistência e Continuidade em Segundo Plano

O aplicativo preserva integralmente a partida em andamento, o placar acumulado, a dificuldade escolhida e a preferência de mudo mesmo quando o usuário alterna entre outros aplicativos ou o sistema operacional encerra o processo em segundo plano:

- **`GameSnapshot` + `GameStorageService`:** serializa e salva automaticamente o tabuleiro, turno pendente, placar, dificuldade e preferência de som no armazenamento local (`shared_preferences`) após cada ação e em mudanças de ciclo de vida.
- **`WidgetsBindingObserver` no `GameController`:** ao entrar em `inactive`, `hidden` ou `paused`, cancela o timer da CPU de forma segura e grava o snapshot em fila (`_saveQueue`); ao voltar em `resumed`, retoma automaticamente a jogada pendente da CPU sem travar a interface.
- **Configuração nativa Android:** `AndroidManifest.xml` configurado com `launchMode="singleTop"` e `configChanges` completos para evitar recriação indesejada da `MainActivity` durante multitarefa ou tela dividida.

---

## Como Executar e Gerar Builds (6 Plataformas)

### Pré-requisitos

- **Flutter SDK** compatível com **Dart `^3.11.5`** (`flutter --version`).
- Ferramentas específicas da plataforma desejada (Android Studio / Xcode / Chrome / Visual Studio C++ / GTK Linux).
- **Nota para Windows Desktop:** como o projeto utiliza plugins nativos (`shared_preferences` e `audioplayers`), ative o **Modo de Desenvolvedor** do Windows (`start ms-settings:developers`) para habilitar suporte a *symlinks*.

### 1. Instalar dependências e validar qualidade

```bash
flutter pub get
flutter analyze
flutter test
```

### 2. Executar em modo desenvolvimento ou release

```bash
flutter devices                           # Lista os IDs disponíveis
flutter run -d <device_id>                # Executa em celular Android/iOS conectado
flutter run --release -d <device_id>      # Executa em modo release (abertura instantânea)
flutter run -d chrome
flutter run -d windows
flutter run -d macos
flutter run -d linux
```

### 3. Gerar builds de produção

```bash
flutter build apk --release
flutter build ios --release
flutter build web --release
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

---

## Testes Automatizados

A suíte conta com **96 testes automatizados** organizados em `test/` espelhando as camadas de `lib/`:

- `test/logic/board_engine_test.dart` — gravidade, coluna cheia, todas as 69 janelas vencedoras (humano e CPU) e empate em 42 lances.
- `test/logic/cpu_ai_test.dart` — níveis de dificuldade, vitória imediata, bloqueios horizontal/vertical/diagonal e liberação do event loop.
- `test/controllers/game_controller_test.dart` — ordem de turnos, cancelamento contra corrida (`_cpuTurnId`), placar, disparo de efeitos sonoros, mudo persistente, persistência em background e retomada em `resumed`.
- `test/models/game_state_test.dart` e `test/services/game_storage_service_test.dart` — serialização JSON, dados corrompidos, preferência de mudo e restauração via `SharedPreferences`.
- `test/ui/widgets/` — `NbBox`, `NbButton`, HUD (`HeaderTitle`, placar, dificuldade, status), `SoundToggleButton` (`ON`/`OFF`), `BoardGrid` & `DiscCell` (hover de mouse, toque + arraste, prévia de queda e cancelamento), `GameOverModal` (vitória, derrota, empate, `Esc` e toque fora) e `VictoryConfettiOverlay`.
- `test/ui/pages/splash_gate_page_test.dart` e `test/ui/pages/game_page_test.dart` — tela splash com pré-aquecimento de áudio, fluxo jogável completo (incluindo atraso de 1,5s do modal e cancelamento) e **zero overflow em 11 resoluções** (de `320×568` a `1280×720` e `800×280`).

---

## Equipe e Fluxo de Desenvolvimento

O desenvolvimento foi gerenciado por meio de issues detalhadas, branches dedicadas, Pull Requests revisados para a branch `dev` e acompanhamento no [Kanban Board do Projeto](https://github.com/users/ruan-gouveia/projects/4).

| Integrante | GitHub |
| :--- | :--- |
| **Ruan Gouveia** | [@ruan-gouveia](https://github.com/ruan-gouveia) |
| **Arthur Henrique** | [@4rthurhr](https://github.com/4rthurhr) |
| **Mateus Miranda** | [@Mateus23-silva](https://github.com/Mateus23-silva) |

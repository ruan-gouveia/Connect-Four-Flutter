<div align="center">

<img src="https://img.shields.io/badge/Flutter-3.41.9-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
<img src="https://img.shields.io/badge/Dart-SDK%20%5E3.11.5-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
<img src="https://img.shields.io/badge/audioplayers-6.7.1-FF4B4B?style=for-the-badge" alt="audioplayers">
<img src="https://img.shields.io/badge/shared__preferences-2.5.4-FFD93D?style=for-the-badge&logoColor=black" alt="shared_preferences">
<img src="https://img.shields.io/badge/Design-Neobrutalism-FF9BD2?style=for-the-badge&logoColor=black" alt="Neobrutalism">
<img src="https://img.shields.io/badge/Testes-100%20Passing-7DF9B6?style=for-the-badge&logoColor=black" alt="100 Testes">

</div>

<br>

<h1 align="center">Connect 4 (Lig 4)</h1>

<p align="center">
  Clássico jogo de tabuleiro <strong>Connect 4 (Lig 4)</strong> multiplataforma desenvolvido em <strong>Flutter</strong> com visual <strong>Neobrutalism</strong>, IA Minimax com poda Alfa-Beta, efeitos sonoros, splash animada, hover/prévia de queda e persistência em segundo plano.
  <br><br>
  <a href="https://ruan-gouveia.github.io/Connect-Four-Flutter/"><strong>Jogar Online (Web)</strong></a> ·
  <a href="https://github.com/ruan-gouveia/Connect-Four-Flutter/releases"><strong>Baixar Releases (Android / iOS / Web)</strong></a> ·
  <a href="https://github.com/users/ruan-gouveia/projects/4">Kanban Board</a> ·
  <a href="https://github.com/ruan-gouveia/Connect-Four-Flutter/issues">Reportar Bug</a>
</p>

---

## Sumário

- [Sobre o Projeto](#sobre-o-projeto)
- [Capturas e Identidade Visual](#capturas-e-identidade-visual)
- [Como Jogar](#como-jogar)
- [Experiência, Animações e Áudio](#experiência-animações-e-áudio)
- [Níveis de Dificuldade e IA](#níveis-de-dificuldade-e-ia)
- [Arquitetura e Estrutura de Pastas](#arquitetura-e-estrutura-de-pastas)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Persistência e Segundo Plano](#persistência-e-segundo-plano)
- [Releases e Deploy Automático](#releases-e-deploy-automático)
- [Como Executar e Gerar Builds](#como-executar-e-gerar-builds)
- [Testes Automatizados](#testes-automatizados)
- [Autores](#autores)

---

## Sobre o Projeto

Desenvolvido para o **Projeto 3 da disciplina de Programação para Dispositivos Móveis**, o **Connect 4** traz a partida completa de **Humano vs CPU** em uma grade vertical de **7 colunas por 6 linhas** (**42 espaços**, 21 fichas por jogador), compilável para **Android, iOS, Web, Windows, macOS e Linux**:

- **Jogador Humano (Vermelho `#FF4B4B`):** sempre inicia a partida.
- **CPU (Azul `#3D7BFF`):** responde automaticamente em turnos alternados com atraso natural e busca assíncrona.
- **Gravidade:** ao escolher uma coluna, a ficha cai com animação física (`Curves.bounceOut`) até a linha livre mais baixa.
- **Placar acumulado:** contabiliza continuamente vitórias de **Você**, **Empates** e **CPU**, permitindo iniciar **Nova partida** (preservando o placar) ou **Zerar placar**.

---

## Capturas e Identidade Visual

A interface adota o estilo **Neobrutalism**: bordas pretas grossas (`3px` padrão e `5px` nas fichas vencedoras), sombras rígidas sem desfoque (`blurRadius: 0`), alto contraste e feedback tátil de pressão nos botões (`NbButton`, `HowToPlayButton` e `SoundToggleButton`).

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
| `NbColors.board` | `#FFD93D` | Moldura do tabuleiro 7×6, botão `?`, dificuldade ativa, mini-placar, badge `ON/OFF` e empate |
| `NbColors.humanRed` | `#FF4B4B` | Fichas e marcador do jogador humano (`#FF9B8E` na prévia de queda) |
| `NbColors.cpuBlue` | `#3D7BFF` | Fichas e marcador da CPU |
| `NbColors.pink` | `#FF9BD2` | Badge inclinado `"Connect 4"`, banner e modal de vitória da CPU |
| `NbColors.mint` | `#7DF9B6` | Botão `"Nova partida"`, som `"ON"`, passos de ajuda, badge de `%` da splash e vitória humana |
| `NbColors.white` | `#FFFFFF` | Cards de placar, casas vazias, modais, som `"OFF"` e botão `"Zerar placar"` |

---

## Como Jogar

1. **Você joga de vermelho e começa.** A CPU responde com as fichas azuis.
2. **Toque numa coluna (ou use as teclas `1` a `7` no teclado)** e a ficha cai até a casa livre mais baixa.
   - No **Desktop/Web**, passar o mouse destaca a coluna e exibe a prévia da casa onde a ficha vai cair.
   - No **celular**, manter o dedo pressionado e deslizar pelas colunas move o destaque e a prévia em tempo real; deslizar para fora antes de soltar cancela a jogada.
3. **Alinhe 4 fichas da sua cor** na horizontal, vertical ou diagonal para vencer.
4. **Se as 42 casas forem preenchidas** sem ninguém alinhar 4, a partida termina em empate.

As regras também ficam acessíveis a qualquer momento pelo botão amarelo **`?`** no canto superior esquerdo, que abre o modal **"Como jogar?"** (com 4 fichas vermelhas/azuis pulando em fila, bloqueio automático das teclas `1`–`7` enquanto aberto e fechamento via **`Entendi!`**, **`Esc`** ou toque fora).

---

## Experiência, Animações e Áudio

- **Tela Splash Animada com Pré-carregamento (`AppSplashShell`):**
  - Inicia sincronizada após o primeiro frame renderizado: o ícone despenca de fora do topo com quique (`Curves.bounceOut`) e balanço suave, seguido em sequência por Motion Graphics Pop-ups (`Curves.elasticOut`) das 4 formas geométricas dispersas, badge **`Connect 4`**, mini-tabuleiro de 7 fichas circulares, mensagem de status e porcentagem.
  - Finaliza com a transição em **cortina de 5 faixas coloridas** (`Cubic(0.7, 0.0, 0.3, 1.0)`).
  - Mascara o carregamento real (`GameController.initialize()`, `BoardEngine.windows` e `SoundService.warmUp()`), eliminando qualquer travamento no primeiro som reproduzido.
- **Efeitos Sonoros e Botão `ON/OFF` (`SoundService` + `SoundToggleButton`):**
  - 6 efeitos em `assets/sounds/` (`disc_drop.mp3`, `button_click.mp3`, `sound_toggle.wav`, `win.mp3`, `lose.wav` e `draw.wav`) via `audioplayers` (`PlayerMode.lowLatency` em plataformas nativas).
  - Botão menta **`ON`** / branco **`OFF`** no canto superior direito com preferência de mudo persistida (`lig4_sound_muted_v1`). O botão **`?`** utiliza o mesmo som do botão de som respeitando o mudo.
- **Modais de Fim de Partida e Confete (`GameOverModal` + `VictoryConfettiOverlay`):**
  - Surgem com atraso de **`1,5s`** para permitir visualizar a linha vencedora no tabuleiro (cancelados se iniciar nova partida antes do prazo).
  - Adesivo inclinado no topo: menta (**"Você venceu!"** com total de jogadas), rosa (**"A CPU venceu!"**) e amarelo (**"Empate!"**), com mini-placar, botões **`Jogar de novo`** e **`Ver tabuleiro`**, e fechamento via **`Esc`** ou toque fora.
  - **Confete Neobrutalism (~5s)** exclusivo na vitória humana: lançado dos dois cantos inferiores e caindo do topo com quadrados, tiras, triângulos e círculos contornados em preto com sombra dura.
- **Layout Responsivo & Ícones Multiplataforma:**
  - Adaptação automática entre retrato completo, retrato com scroll e paisagem em 2 colunas sem `overflow`.
  - Nome **`Connect 4`** e ícones/favicons personalizados para Android (Adaptive Icon + fundo nativo `#D9C8FF`), iOS (15 tamanhos), macOS (7 tamanhos), Web (SVG/ICO/PNG + PWA), Windows (`.ico` multirresolução) e Linux.

---

## Níveis de Dificuldade e IA

A CPU (`lib/logic/cpu_ai.dart`) implementa **Minimax com poda Alfa-Beta** sobre as **69 janelas vencedoras** pré-computadas pelo `BoardEngine`:

- **Ordenação central (`[3, 2, 4, 1, 5, 0, 6]`):** prioriza o centro para acelerar cortes Alfa-Beta e favorecer controle posicional.
- **Heurística posicional:** bonifica coluna central (`±6`), trios abertos (`+50` CPU / `-80` bloqueio humano), duplas (`±5`) e vitórias rápidas (`±1.000.000 ± depth`).
- **60fps garantidos:** roda em segundo plano via `compute()` (*Isolate*) nas plataformas nativas e com *yield* periódico no *event loop* na Web (`kIsWeb`).

| Dificuldade | Profundidade (`depth`) | Chance de Lance Aleatório | Comportamento da CPU |
| :--- | :---: | :---: | :--- |
| **Fácil** | `2` | `45%` | Acessível para iniciantes, permite aberturas e erros ocasionais |
| **Médio** | `4` | `10%` | Desafio equilibrado com bloqueios táticos e variedade |
| **Difícil** | `6` | `0%` | Busca determinística profunda com bloqueio agressivo |

---

## Arquitetura e Estrutura de Pastas

O projeto separa regras puras, IA, persistência, áudio, controlador reativo e UI em camadas desacopladas:

```text
assets/
├── icons/app_icon.png                         # Ícone interno exibido na splash
└── sounds/                                    # 6 efeitos sonoros (ficha, clique, toggle, vitória, derrota, empate)

lib/
├── main.dart                                  # Ponto de entrada
├── app.dart                                   # MaterialApp ("Connect 4") + AppSplashShell
├── core/
│   ├── constants/game_constants.dart          # Dimensões 6x7, alinhamento 4 e tempos
│   └── theme/                                 # NbColors e NbTheme (Material 3)
├── models/                                    # Player, CpuDifficulty e GameSnapshot (JSON)
├── logic/
│   ├── board_engine.dart                      # Regras puras: gravidade, 69 janelas, vitória e empate
│   └── cpu_ai.dart                            # Minimax + poda Alfa-Beta (Isolate / Web yield)
├── services/
│   ├── game_storage_service.dart              # Persistência local (partida, placar e mudo)
│   └── sound_service.dart                     # SoundService, AudioSoundService (warmUp) e NoOpSoundService
├── controllers/
│   └── game_controller.dart                   # ChangeNotifier + WidgetsBindingObserver
└── ui/
    ├── pages/
    │   ├── splash_gate_page.dart              # Splash animada + cortina de 5 faixas + pré-carregamento
    │   └── game_page.dart                     # Tela principal responsiva, teclas 1–7, modais e confete
    └── widgets/                               # NbBox, NbButton, HeaderTitle, HowToPlayButton/Modal,
                                               # SoundToggleButton, ScoreboardRow, DifficultySelector,
                                               # StatusBanner, BoardGrid, DiscCell, ActionButtonsRow,
                                               # GameOverModal e VictoryConfettiOverlay
```

---

## Tecnologias Utilizadas

| Tecnologia | Versão | Papel no Projeto |
| :--- | :---: | :--- |
| **Flutter** | `3.41.9` | Framework UI multiplataforma (6 plataformas) |
| **Dart SDK** | `^3.11.5` | Linguagem principal, motor de regras e IA |
| **audioplayers** | `^6.1.0` (`6.7.1`) | Efeitos sonoros de baixa latência multiplataforma |
| **shared_preferences** | `^2.3.0` (`2.5.4`) | Persistência de partida, placar, dificuldade e mudo |
| **GitHub Actions & Pages** | CI/CD | Deploy Web automático e geração de Releases (Android, iOS e Web) |

---

## Persistência e Segundo Plano

- **`GameSnapshot` + `GameStorageService`:** grava tabuleiro, turno pendente, placar, dificuldade e estado mudo automaticamente no armazenamento local.
- **`WidgetsBindingObserver` no `GameController`:** ao alternar de aplicativo (`inactive`/`hidden`/`paused`), cancela o timer da CPU e enfileira o salvamento; ao retornar (`resumed`), retoma a jogada pendente da CPU sem perder o progresso.
- **Android nativo:** `launchMode="singleTop"` e `configChanges` completos no `AndroidManifest.xml`, além de fundo nativo `#D9C8FF` sem flash branco.

---

## Releases e Deploy Automático

O repositório conta com dois workflows em `.github/workflows/`:

- **Deploy Web Automático ([deploy-web.yml](.github/workflows/deploy-web.yml)):** a cada atualização na branch `main`, valida lint/testes, compila `flutter build web --release` e publica automaticamente no **GitHub Pages** em [`https://ruan-gouveia.github.io/Connect-Four-Flutter/`](https://ruan-gouveia.github.io/Connect-Four-Flutter/).
- **Releases Multiplataforma ([release.yml](.github/workflows/release.yml)):** ao publicar uma tag semântica (`v*.*.*`, ex.: `v1.0.0`), valida os 100 testes, compila em paralelo e anexa na [página de Releases](https://github.com/ruan-gouveia/Connect-Four-Flutter/releases):
  - **Android:** `connect-4-<tag>-android.apk` (instalação direta no celular).
  - **iOS:** `connect-4-<tag>-ios-unsigned.ipa` (compilado em runner macOS, pronto para Sideloadly / AltStore / Xcode ou re-assinatura).
  - **Web:** `connect-4-<tag>-web.zip` + link direto da versão hospedada no GitHub Pages.

---

## Como Executar e Gerar Builds

### Pré-requisitos

- **Flutter SDK** compatível com **Dart `^3.11.5`** (`flutter --version`).
- **Windows Desktop:** ative o **Modo de Desenvolvedor** (`start ms-settings:developers`) para habilitar *symlinks* exigidos pelos plugins nativos.

### Instalação e Validação

```bash
git clone https://github.com/ruan-gouveia/Connect-Four-Flutter.git
cd Connect-Four-Flutter

flutter pub get
flutter analyze
flutter test
```

### Executar nas Plataformas

```bash
flutter devices                           # Lista os dispositivos conectados
flutter run --release -d <device_id>      # Android / iOS (abertura instantânea)
flutter run -d chrome                     # Web
flutter run -d windows                    # Windows
flutter run -d macos                      # macOS
flutter run -d linux                      # Linux
```

### Gerar Builds de Produção

```bash
flutter build apk --release
flutter build ios --release --no-codesign
flutter build web --release
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

---

## Testes Automatizados

A suíte conta com **100 testes automatizados** em `test/`:

- `test/logic/` — motor 7×6 (gravidade, 69 janelas, vitória, empate) e IA Minimax Alfa-Beta (3 dificuldades, bloqueios e yield).
- `test/controllers/` — turnos assíncronos, cancelamento contra corrida, placar, efeitos sonoros, mudo e ciclo de vida em segundo plano.
- `test/models/` e `test/services/` — serialização JSON de `GameSnapshot`, recuperação de corrupção e persistência do mudo.
- `test/ui/widgets/` — `NbBox`, `NbButton`, HUD, `SoundToggleButton`, `HowToPlayButton`, `HowToPlayModal`, `BoardGrid` & `DiscCell` (hover, toque + arraste e prévia), `GameOverModal` e `VictoryConfettiOverlay`.
- `test/ui/pages/` — `AppSplashShell` (warm-up, fichas circulares, cortina) e `GamePage` (teclas `1`–`7`, bloqueio no modal, atraso de `1,5s` e **zero overflow em 11 resoluções** de `320×568` a `1280×720` e `800×280`).

---

## Autores

| Integrante | GitHub |
| :--- | :--- |
| **Ruan Gouveia** | [@ruan-gouveia](https://github.com/ruan-gouveia) |
| **Arthur Henrique** | [@4rthurhr](https://github.com/4rthurhr) |
| **Mateus Miranda** | [@Mateus23-silva](https://github.com/Mateus23-silva) |

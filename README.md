# Lig 4 (Connect Four) — Flutter

Aplicativo multiplataforma do clássico jogo de tabuleiro **Lig 4 (Connect Four)** desenvolvido em **Flutter** para o **Projeto 3 da disciplina de Programação para Dispositivos Móveis**, com identidade visual **Neobrutalism**, Inteligência Artificial ajustável por dificuldade, persistência de estado em segundo plano e suporte completo para **Android, iOS, Web, Windows, macOS e Linux**.

---

## Visão Geral e Regras do Jogo

O **Lig 4** é disputado em uma grade vertical de **7 colunas por 6 linhas** (**42 espaços** no total, com até **21 fichas** por jogador):

- **Jogador Humano (Vermelho `#FF4B4B`):** sempre inicia a partida.
- **CPU (Azul `#3D7BFF`):** responde automaticamente em turnos alternados.
- **Gravidade:** ao escolher uma coluna, a ficha cai e ocupa sempre a **linha mais baixa ainda vazia** naquela coluna.
- **Vitória:** vence o primeiro jogador que alinhar **4 fichas da sua cor** na **horizontal**, **vertical** ou **diagonal** (principal ou secundária). As 4 fichas vencedoras recebem destaque visual imediato.
- **Empate:** caso todos os **42 espaços** sejam preenchidos sem alinhamento de 4 fichas, a partida encerra empatada.
- **Placar acumulado:** o aplicativo contabiliza continuamente vitórias de **Você**, **Empates** e **CPU**, permitindo iniciar uma **Nova partida** (preservando o placar) ou **Zerar placar** a qualquer momento.

---

## Identidade Visual — Neobrutalism

A interface adota o estilo **Neobrutalism**, caracterizado por bordas pretas espessas (`3px` padrão e `5px` nas fichas vencedoras), sombras rígidas deslocadas sem desfoque (`blurRadius: 0`), alto contraste, animação física de pressão nos botões (`NbButton`) e queda das fichas com física de quique (`Curves.bounceOut`).

### Capturas da Aplicação

| Tela Inicial (Retrato) | Destaque das 4 Fichas Vencedoras |
| :---: | :---: |
| <img width="300" alt="Tela inicial do Lig 4 em estilo Neobrutalism" src="https://github.com/user-attachments/assets/2cfcd851-b5be-4194-a897-666be7306d81" /> | <img width="360" alt="Destaque de vitória diagonal no tabuleiro 7x6" src="https://github.com/user-attachments/assets/e752a2a4-16d2-4459-80dd-160c20d90f49" /> |

**Animação de queda com quique (`Curves.bounceOut`):**

<img width="720" alt="Sequência da animação de queda da ficha no tabuleiro" src="https://github.com/user-attachments/assets/23223a61-acd5-4ec1-8859-e270e9de22f4" />

### Paleta de Cores (`NbColors`)

| Token | Hex | Uso na Interface |
| :--- | :---: | :--- |
| `NbColors.ink` | `#000000` | Contornos sólidos, textos e sombras rígidas |
| `NbColors.background` | `#D9C8FF` | Fundo principal (lavanda) |
| `NbColors.board` | `#FFD93D` | Moldura do tabuleiro 7×6, dificuldade ativa e banner de empate |
| `NbColors.humanRed` | `#FF4B4B` | Fichas e marcador do jogador humano |
| `NbColors.cpuBlue` | `#3D7BFF` | Fichas e marcador da CPU |
| `NbColors.pink` | `#FF9BD2` | Badge inclinado `"Lig 4"` e banner de vitória da CPU |
| `NbColors.mint` | `#7DF9B6` | Botão `"Nova partida"` e banner de vitória humana |
| `NbColors.white` | `#FFFFFF` | Cards de placar, casas vazias, banner padrão e botão `"Zerar placar"` |

### Layout Responsivo

A tela principal (`GamePage`) utiliza `LayoutBuilder` para se adaptar automaticamente sem erros de `overflow`:
- **Retrato completo (`altura >= 600px`):** composição vertical centralizada com o tabuleiro ocupando a área expandida.
- **Retrato compacto (`altura < 600px`):** scroll fluido preservando a proporção `7:6` do tabuleiro.
- **Paisagem / Desktop / Web em janelas baixas:** divisão automática em **2 colunas** (painel de controles/placar à esquerda e tabuleiro à direita).

---

## Arquitetura do Projeto

O código foi estruturado em camadas desacopladas para facilitar manutenção, testes automatizados e trabalho paralelo da equipe:

```text
lib/
├── main.dart                                  # Ponto de entrada da aplicação
├── app.dart                                   # MaterialApp raiz e tema global Neobrutalism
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
│   └── game_storage_service.dart              # Persistência local via shared_preferences
├── controllers/
│   └── game_controller.dart                   # ChangeNotifier + WidgetsBindingObserver (turnos, placar e ciclo de vida)
└── ui/
    ├── pages/
    │   └── game_page.dart                     # Tela principal responsiva conectada ao GameController
    └── widgets/
        ├── nb_box.dart                        # Container base Neobrutalism (borda 3px + sombra sem blur)
        ├── nb_button.dart                     # Botão com efeito tátil de compressão sobre a sombra
        ├── header_title.dart                  # Badge "Lig 4" inclinado em rosa
        ├── scoreboard_row.dart                # Cards de placar (Você, Empates, CPU)
        ├── difficulty_selector.dart           # Seletor de dificuldade (Fácil, Médio, Difícil)
        ├── status_banner.dart                 # Banner dinâmico dos 5 estados da partida
        ├── board_grid.dart                    # Tabuleiro interativo 7x6 (AspectRatio 7/6 + ClipRect)
        ├── disc_cell.dart                     # Célula com animação bounceOut e anel de vitória
        └── action_buttons_row.dart            # Botões "Nova partida" e "Zerar placar"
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

O aplicativo preserva integralmente a partida em andamento, o placar acumulado e a dificuldade escolhida mesmo quando o usuário alterna entre outros aplicativos ou o sistema operacional encerra o processo em segundo plano:

- **`GameSnapshot` + `GameStorageService`:** serializa e salva automaticamente o tabuleiro, turno pendente, placar e dificuldade no armazenamento local (`shared_preferences`) após cada jogada e em mudanças de ciclo de vida.
- **`WidgetsBindingObserver` no `GameController`:** ao entrar em `inactive`, `hidden` ou `paused`, cancela o timer da CPU de forma segura e grava o snapshot em fila (`_saveQueue`); ao voltar em `resumed`, retoma automaticamente a jogada pendente da CPU sem travar a interface.
- **Configuração nativa Android:** `AndroidManifest.xml` configurado com `launchMode="singleTop"` e `configChanges` completos para evitar recriação indesejada da `MainActivity` durante multitarefa ou tela dividida.

---

## Como Executar e Gerar Builds (6 Plataformas)

### Pré-requisitos

- **Flutter SDK** compatível com **Dart `^3.11.5`** (`flutter --version`).
- Ferramentas específicas da plataforma desejada (Android Studio / Xcode / Chrome / Visual Studio C++ / GTK Linux).
- **Nota para Windows Desktop:** como o projeto utiliza o plugin `shared_preferences`, ative o **Modo de Desenvolvedor** do Windows (`start ms-settings:developers`) para habilitar suporte a *symlinks*.

### 1. Instalar dependências e validar qualidade

```bash
flutter pub get
flutter analyze
flutter test
```

### 2. Executar em modo desenvolvimento

```bash
flutter run -d android
flutter run -d ios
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

A suíte conta com **75 testes automatizados** organizados em `test/` espelhando as camadas de `lib/`:

- `test/logic/board_engine_test.dart` — gravidade, coluna cheia, todas as 69 janelas vencedoras (humano e CPU) e empate em 42 lances.
- `test/logic/cpu_ai_test.dart` — níveis de dificuldade, vitória imediata, bloqueios horizontal/vertical/diagonal e liberação do event loop.
- `test/controllers/game_controller_test.dart` — ordem de turnos, cancelamento contra corrida (`_cpuTurnId`), placar, persistência em background e retomada em `resumed`.
- `test/models/game_state_test.dart` e `test/services/game_storage_service_test.dart` — serialização JSON, dados corrompidos e restauração via `SharedPreferences`.
- `test/ui/widgets/` e `test/ui/pages/game_page_test.dart` — componentes Neobrutalism (`NbBox`, `NbButton`, HUD, `BoardGrid`, `DiscCell`), fluxo jogável completo e teste de **zero overflow em 11 resoluções** (de `320×568` a `1280×720` e `800×280`).

---

## Equipe e Fluxo de Desenvolvimento

O desenvolvimento foi gerenciado por meio de issues detalhadas, branches dedicadas, Pull Requests revisados para a branch `dev` e acompanhamento no [Kanban Board do Projeto](https://github.com/users/ruan-gouveia/projects/4).

| Integrante | GitHub |
| :--- | :--- |
| **Ruan Gouveia** | [@ruan-gouveia](https://github.com/ruan-gouveia) |
| **Arthur Henrique** | [@4rthurhr](https://github.com/4rthurhr) |
| **Mateus Miranda** | [@Mateus23-silva](https://github.com/Mateus23-silva) |

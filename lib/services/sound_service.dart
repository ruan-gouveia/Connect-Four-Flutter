import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Contrato de efeitos sonoros da aplicação, facilitando testes sem plugins nativos.
abstract class SoundService {
  bool get isMuted;

  void setMuted(bool muted);

  Future<void> warmUp();

  Future<void> playButtonClick();

  Future<void> playSoundToggle();

  Future<void> playDiscDrop();

  Future<void> playWin();

  Future<void> playLose();

  Future<void> playDraw();

  Future<void> stopAll();

  Future<void> dispose();
}

/// Implementação multiplataforma baseada em `audioplayers` (Android, iOS, Web, Desktop).
class AudioSoundService implements SoundService {
  AudioSoundService({bool initiallyMuted = false}) : _isMuted = initiallyMuted;

  static const String _buttonClickAsset = 'sounds/button_click.mp3';
  static const String _soundToggleAsset = 'sounds/sound_toggle.wav';
  static const String _discDropAsset = 'sounds/disc_drop.mp3';
  static const String _winAsset = 'sounds/win.mp3';
  static const String _loseAsset = 'sounds/lose.wav';
  static const String _drawAsset = 'sounds/draw.wav';

  bool _isMuted;
  bool _isDisposed = false;
  bool _isWarmedUp = false;

  AudioPlayer? _uiPlayer;
  AudioPlayer? _discPlayer;
  AudioPlayer? _outcomePlayer;

  @override
  bool get isMuted => _isMuted;

  @override
  void setMuted(bool muted) {
    _isMuted = muted;
    if (_isMuted) {
      unawaited(stopAll());
    }
  }

  AudioPlayer _ensurePlayer(
    String playerId,
    AudioPlayer? current,
    void Function(AudioPlayer) assign,
  ) {
    if (current != null) return current;
    final player = AudioPlayer(playerId: playerId);
    unawaited(_configurePlayer(player));
    assign(player);
    return player;
  }

  Future<void> _configurePlayer(AudioPlayer player) async {
    try {
      await player.setReleaseMode(ReleaseMode.stop);
      if (!kIsWeb) {
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
    } catch (_) {
      // Ignora falhas de backend de áudio para nunca impactar a jogabilidade.
    }
  }

  Future<void> _play(
    AudioPlayer player,
    String assetPath, {
    double volume = 1.0,
    bool ignoreMute = false,
  }) async {
    if (_isDisposed || (!ignoreMute && _isMuted)) return;
    try {
      await player.stop();
      await player.play(AssetSource(assetPath), volume: volume);
    } catch (_) {
      // Falhas de autoplay na Web ou ausência de saída de áudio são ignoradas silenciosamente.
    }
  }

  @override
  Future<void> warmUp() async {
    if (_isDisposed || _isWarmedUp) return;
    _isWarmedUp = true;
    try {
      final uiPlayer = _ensurePlayer('lig4_ui', _uiPlayer, (p) => _uiPlayer = p);
      final discPlayer = _ensurePlayer(
        'lig4_disc',
        _discPlayer,
        (p) => _discPlayer = p,
      );
      final outcomePlayer = _ensurePlayer(
        'lig4_outcome',
        _outcomePlayer,
        (p) => _outcomePlayer = p,
      );

      await Future.wait<void>([
        _configurePlayer(uiPlayer),
        _configurePlayer(discPlayer),
        _configurePlayer(outcomePlayer),
      ]);

      if (!kIsWeb) {
        await uiPlayer.audioCache.loadAll(const [
          _buttonClickAsset,
          _soundToggleAsset,
          _discDropAsset,
          _winAsset,
          _loseAsset,
          _drawAsset,
        ]);
      }

      await Future.wait<void>([
        uiPlayer.setSource(AssetSource(_buttonClickAsset)).catchError((_) {}),
        discPlayer.setSource(AssetSource(_discDropAsset)).catchError((_) {}),
      ]);
    } catch (_) {
      // Falhas de pré-carregamento de áudio nunca travam a inicialização do app.
    }
  }

  @override
  Future<void> playButtonClick() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_ui', _uiPlayer, (p) => _uiPlayer = p);
    return _play(player, _buttonClickAsset, volume: 0.75);
  }

  @override
  Future<void> playSoundToggle() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_ui', _uiPlayer, (p) => _uiPlayer = p);
    return _play(player, _soundToggleAsset, volume: 0.85);
  }

  @override
  Future<void> playDiscDrop() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_disc', _discPlayer, (p) => _discPlayer = p);
    return _play(player, _discDropAsset, volume: 0.90);
  }

  @override
  Future<void> playWin() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_outcome', _outcomePlayer, (p) => _outcomePlayer = p);
    return _play(player, _winAsset, volume: 0.85);
  }

  @override
  Future<void> playLose() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_outcome', _outcomePlayer, (p) => _outcomePlayer = p);
    return _play(player, _loseAsset, volume: 0.85);
  }

  @override
  Future<void> playDraw() {
    if (_isDisposed || _isMuted) return Future<void>.value();
    final player = _ensurePlayer('lig4_outcome', _outcomePlayer, (p) => _outcomePlayer = p);
    return _play(player, _drawAsset, volume: 0.85);
  }

  @override
  Future<void> stopAll() async {
    for (final player in [_uiPlayer, _discPlayer, _outcomePlayer]) {
      if (player == null) continue;
      try {
        await player.stop();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    _isDisposed = true;
    final players = [_uiPlayer, _discPlayer, _outcomePlayer];
    _uiPlayer = null;
    _discPlayer = null;
    _outcomePlayer = null;
    for (final player in players) {
      if (player == null) continue;
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}

/// Implementação silenciosa para testes unitários e de widget.
class NoOpSoundService implements SoundService {
  NoOpSoundService({bool initiallyMuted = false}) : _isMuted = initiallyMuted;

  bool _isMuted;

  @override
  bool get isMuted => _isMuted;

  @override
  void setMuted(bool muted) {
    _isMuted = muted;
  }

  @override
  Future<void> warmUp() async {}

  @override
  Future<void> playButtonClick() async {}

  @override
  Future<void> playSoundToggle() async {}

  @override
  Future<void> playDiscDrop() async {}

  @override
  Future<void> playWin() async {}

  @override
  Future<void> playLose() async {}

  @override
  Future<void> playDraw() async {}

  @override
  Future<void> stopAll() async {}

  @override
  Future<void> dispose() async {}
}

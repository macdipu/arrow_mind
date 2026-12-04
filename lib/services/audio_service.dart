import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

/// Sound cues; file names match tool/sfx_gen/sfx_gen.dart output.
enum Sfx {
  tap('tap.wav'),
  remove('remove.wav'),
  block('block.wav'),
  hint('hint.wav'),
  win('win.wav'),
  lose('lose.wav');

  Sfx(this.file);

  final String file;
}

/// Audio behind an interface (ADR-0004). Callers just play cues; the
/// service applies the player's Music and Sound settings itself.
abstract interface class AudioService {
  Future<void> init();

  /// Applies the Music and Sound switches; starts or stops music.
  Future<void> configure({required bool music, required bool sound});

  void play(Sfx sfx);
}

class FlameAudioService implements AudioService {
  static const _music = 'music_loop.wav';
  static const _musicVolume = 0.35;

  // Pools for cues that can fire many times a second (rapid taps).
  final Map<Sfx, AudioPool> _pools = {};
  bool _sound = true;
  bool _musicOn = false;
  bool _ready = false;

  @override
  Future<void> init() async {
    if (_ready) return;
    await FlameAudio.bgm.initialize();
    await FlameAudio.audioCache.loadAll([
      for (final s in Sfx.values) s.file,
      _music,
    ]);
    for (final s in const [Sfx.tap, Sfx.remove, Sfx.block]) {
      _pools[s] = await FlameAudio.createPool(s.file, maxPlayers: 4);
    }
    _ready = true;
  }

  @override
  Future<void> configure({required bool music, required bool sound}) async {
    _sound = sound;
    if (!_ready || music == _musicOn) return;
    _musicOn = music;
    if (music) {
      await FlameAudio.bgm.play(_music, volume: _musicVolume);
    } else {
      await FlameAudio.bgm.stop();
    }
  }

  @override
  void play(Sfx sfx) {
    if (!_sound || !_ready) return;
    final pool = _pools[sfx];
    unawaited(
      pool != null ? pool.start(volume: 0.8) : FlameAudio.play(sfx.file),
    );
  }
}

/// Records calls for tests.
class FakeAudioService implements AudioService {
  final List<Sfx> played = [];
  bool music = false;
  bool sound = true;

  @override
  Future<void> init() async {}

  @override
  Future<void> configure({required bool music, required bool sound}) async {
    this.music = music;
    this.sound = sound;
  }

  @override
  void play(Sfx sfx) {
    if (sound) played.add(sfx);
  }
}

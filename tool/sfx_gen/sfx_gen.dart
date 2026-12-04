// Synthesizes every sound in assets/audio/ (ADR-0004). Deterministic:
// same code, same bytes. Run via scripts/gen_assets.sh or:
//   bash scripts/dart.sh run tool/sfx_gen/sfx_gen.dart
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:game_engine/game_engine.dart';

const _sfxRate = 44100;
const _musicRate = 22050;

void main() {
  final out = Directory('assets/audio')..createSync(recursive: true);
  final sounds = <String, (Float64List, int)>{
    'tap.wav': (_tap(), _sfxRate),
    'remove.wav': (_remove(), _sfxRate),
    'block.wav': (_block(), _sfxRate),
    'hint.wav': (_hint(), _sfxRate),
    'win.wav': (_win(), _sfxRate),
    'lose.wav': (_lose(), _sfxRate),
    'music_loop.wav': (_music(), _musicRate),
  };
  for (final MapEntry(key: name, value: (samples, rate)) in sounds.entries) {
    final bytes = encodeWav(samples, rate);
    File('${out.path}/$name').writeAsBytesSync(bytes);
    print('$name ${(bytes.length / 1024).toStringAsFixed(1)} KiB');
  }
}

/// 16-bit mono PCM WAV. Peak-normalized to [peak] so every cue sits at a
/// predictable loudness.
Uint8List encodeWav(Float64List samples, int rate, {double peak = 0.85}) {
  var max = 1e-9;
  for (final s in samples) {
    max = math.max(max, s.abs());
  }
  final gain = peak / max;
  final data = ByteData(44 + samples.length * 2);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i] * gain).clamp(-1.0, 1.0);
    data.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
  }
  return data.buffer.asUint8List();
}

Float64List _buffer(double seconds, int rate) =>
    Float64List((seconds * rate).round());

/// Adds a tone with exponential decay and a short attack (no clicks).
void _tone(
  Float64List out,
  int rate, {
  required double start,
  required double length,
  required double Function(double t) freq,
  double amp = 1,
  double decay = 6,
  double attack = 0.004,
  double harmonic = 0,
}) {
  final from = (start * rate).round();
  final n = (length * rate).round();
  var phase = 0.0;
  for (var i = 0; i < n && from + i < out.length; i++) {
    final t = i / rate;
    phase += 2 * math.pi * freq(t) / rate;
    final env = math.min(1, t / attack) * math.exp(-decay * t) * (1 - i / n);
    out[from + i] +=
        amp * env * (math.sin(phase) + harmonic * math.sin(2 * phase));
  }
}

double _note(int midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();

Float64List _tap() {
  final b = _buffer(0.05, _sfxRate);
  _tone(b, _sfxRate, start: 0, length: 0.05, freq: (_) => 1250, decay: 60);
  return b;
}

/// Rising sweep: the arrow leaving the board.
Float64List _remove() {
  final b = _buffer(0.18, _sfxRate);
  _tone(
    b,
    _sfxRate,
    start: 0,
    length: 0.18,
    freq: (t) => 520 + 5200 * t,
    decay: 14,
    harmonic: 0.3,
  );
  return b;
}

/// Low thud with a little noise: hitting a blocker.
Float64List _block() {
  final b = _buffer(0.22, _sfxRate);
  _tone(
    b,
    _sfxRate,
    start: 0,
    length: 0.22,
    freq: (t) => 150 - 220 * t,
    decay: 16,
  );
  final rng = SeededRandom(7);
  for (var i = 0; i < 0.04 * _sfxRate; i++) {
    b[i] += 0.25 * (rng.nextDouble() * 2 - 1) * (1 - i / (0.04 * _sfxRate));
  }
  return b;
}

Float64List _hint() {
  final b = _buffer(0.35, _sfxRate);
  _tone(b, _sfxRate, start: 0, length: 0.25, freq: (_) => _note(81), decay: 10);
  _tone(
    b,
    _sfxRate,
    start: 0.09,
    length: 0.26,
    freq: (_) => _note(88),
    decay: 10,
  );
  return b;
}

/// Major arpeggio up to the octave.
Float64List _win() {
  final b = _buffer(1.1, _sfxRate);
  const notes = [72, 76, 79, 84];
  for (var i = 0; i < notes.length; i++) {
    _tone(
      b,
      _sfxRate,
      start: i * 0.11,
      length: i == notes.length - 1 ? 0.75 : 0.35,
      freq: (_) => _note(notes[i]),
      decay: i == notes.length - 1 ? 3 : 7,
      harmonic: 0.25,
    );
  }
  return b;
}

/// Slow falling minor line.
Float64List _lose() {
  final b = _buffer(1, _sfxRate);
  const notes = [67, 63, 60];
  for (var i = 0; i < notes.length; i++) {
    _tone(
      b,
      _sfxRate,
      start: i * 0.22,
      length: 0.45,
      freq: (_) => _note(notes[i]),
      decay: 4,
      harmonic: 0.15,
    );
  }
  return b;
}

/// 16 s loop: soft pad chords Am-F-C-G with a sparse pluck arpeggio. Every
/// note ends before the loop point so the seam is silent-free and click-free.
Float64List _music() {
  const beat = 0.5;
  const chords = [
    [57, 60, 64],
    [53, 57, 60],
    [48, 52, 55],
    [55, 59, 62],
  ];
  final b = _buffer(chords.length * 8 * beat, _musicRate);
  for (var c = 0; c < chords.length; c++) {
    final start = c * 8 * beat;
    for (final n in chords[c]) {
      _tone(
        b,
        _musicRate,
        start: start,
        length: 8 * beat,
        freq: (_) => _note(n),
        amp: 0.22,
        decay: 0.35,
        attack: 0.6,
      );
    }
    const pattern = [0, 1, 2, 1, 0, 2, 1, 2];
    for (var s = 0; s < 8; s++) {
      _tone(
        b,
        _musicRate,
        start: start + s * beat,
        length: beat * 0.95,
        freq: (_) => _note(chords[c][pattern[s]] + 12),
        amp: 0.18,
        decay: 7,
        harmonic: 0.2,
      );
    }
  }
  return b;
}

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/components.dart';

/// Confetti burst when the board is cleared (BRD 4.11). Particles live in
/// fixed buffers, one per colour, drawn with `drawRawPoints`, so frames
/// allocate nothing.
class CelebrationComponent extends PositionComponent {
  CelebrationComponent({required this.spread, int seed = 1})
    : _rng = math.Random(seed);

  /// Launch speed in pixels per second; scale with board size.
  final double spread;
  final math.Random _rng;

  static const _perColor = 14;
  static const _life = 1.1;
  static const _colors = [
    Color(0xFF2EC4B6),
    Color(0xFFFFC83D),
    Color(0xFFFF5A6E),
    Color(0xFF8E6CEF),
    Color(0xFF29B6F6),
  ];

  // Interleaved x, y per colour group.
  final List<Float32List> _points = [
    for (final _ in _colors) Float32List(_perColor * 2),
  ];
  final List<Float32List> _velocity = [
    for (final _ in _colors) Float32List(_perColor * 2),
  ];
  final List<Paint> _paints = [
    for (final c in _colors)
      Paint()
        ..color = c
        ..strokeCap = StrokeCap.round,
  ];
  double _age = 0;

  double get age => _age;

  double get _gravity => spread * 2.2;

  @override
  Future<void> onLoad() async {
    for (final v in _velocity) {
      for (var i = 0; i < v.length; i += 2) {
        final angle = -math.pi / 2 + (_rng.nextDouble() - 0.5) * math.pi * 1.4;
        final speed = spread * (0.5 + _rng.nextDouble());
        v[i] = math.cos(angle) * speed;
        v[i + 1] = math.sin(angle) * speed;
      }
    }
  }

  @override
  void update(double dt) {
    _age += dt;
    if (_age >= _life) {
      removeFromParent();
      return;
    }
    for (var g = 0; g < _colors.length; g++) {
      final p = _points[g];
      final v = _velocity[g];
      for (var i = 0; i < p.length; i += 2) {
        v[i + 1] += _gravity * dt;
        p[i] += v[i] * dt;
        p[i + 1] += v[i + 1] * dt;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final fade = (1 - _age / _life).clamp(0.0, 1.0);
    for (var g = 0; g < _colors.length; g++) {
      // Twinkle: each colour pulses at its own phase.
      final pulse = 0.7 + 0.3 * math.sin(_age * 18 + g);
      _paints[g]
        ..color = _colors[g].withValues(alpha: fade)
        ..strokeWidth = (4 + 6 * fade) * pulse;
      canvas.drawRawPoints(PointMode.points, _points[g], _paints[g]);
    }
  }
}

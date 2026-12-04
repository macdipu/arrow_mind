import 'package:flutter/services.dart';

/// Vibration feedback behind an interface (CLAUDE.md §3).
abstract interface class HapticsService {
  void tap();
  void mistake();
  void success();
}

class DeviceHapticsService implements HapticsService {
  const DeviceHapticsService();

  @override
  void tap() => HapticFeedback.selectionClick();

  @override
  void mistake() => HapticFeedback.heavyImpact();

  @override
  void success() => HapticFeedback.mediumImpact();
}

/// Records calls for tests.
class FakeHapticsService implements HapticsService {
  final List<String> calls = [];

  @override
  void tap() => calls.add('tap');

  @override
  void mistake() => calls.add('mistake');

  @override
  void success() => calls.add('success');
}

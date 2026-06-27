import 'package:flutter/services.dart';

/// Service for haptic feedback on mobile devices.
class HapticService {
  bool _enabled = true;

  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Light impact - stroke start, button press
  void lightImpact() {
    if (!_enabled) return;
    HapticFeedback.lightImpact();
  }

  /// Medium impact - shape cleared, combo increase
  void mediumImpact() {
    if (!_enabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact - S+ grade, pack unlock, level up
  void heavyImpact() {
    if (!_enabled) return;
    HapticFeedback.heavyImpact();
  }

  /// Selection tick - timer warning
  void selectionTick() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
  }
}

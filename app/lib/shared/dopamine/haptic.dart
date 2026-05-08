import 'package:flutter/services.dart';

/// Semantic haptic levels used by dopamine features.
///
/// Callers choose intent, not platform-specific APIs. This keeps button taps,
/// coin gains, milestones, and impact moments consistent across the app.
enum DopamineHaptic {
  micro,
  gain,
  milestone,
  impact,
}

class Haptic {
  Haptic._();

  static Future<void> trigger(DopamineHaptic level) {
    return switch (level) {
      DopamineHaptic.micro => HapticFeedback.selectionClick(),
      DopamineHaptic.gain => HapticFeedback.lightImpact(),
      DopamineHaptic.milestone => HapticFeedback.mediumImpact(),
      DopamineHaptic.impact => HapticFeedback.heavyImpact(),
    };
  }
}

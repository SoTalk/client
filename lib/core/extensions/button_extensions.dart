import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Extension to add haptic feedback to any VoidCallback
extension HapticCallback on VoidCallback {
  VoidCallback withHaptic({bool light = true}) {
    return () {
      if (light) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
      this();
    };
  }
}

/// Extension to add haptic feedback to nullable VoidCallback
extension HapticNullableCallback on VoidCallback? {
  VoidCallback? withHaptic({bool light = true}) {
    if (this == null) return null;
    return () {
      if (light) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
      this!();
    };
  }
}

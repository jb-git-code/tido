import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Pastel full-bleed backgrounds for task cards (no borders — color fills the card).
class TaskCardStyles {
  TaskCardStyles._();

  static LinearGradient gradientFor(String taskId) {
    final i = taskId.hashCode.abs() % 4;
    switch (i) {
      case 0:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFEDE9FE),
            Color(0xFFE0E7FF),
          ],
        );
      case 1:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8FCD0),
            Color(0xFFDFF5E4),
          ],
        );
      case 2:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFDCEEFC),
            Color(0xFFCFE4FA),
          ],
        );
      default:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lime.withValues(alpha: 0.55),
            const Color(0xFFFEF9C3),
          ],
        );
    }
  }
}

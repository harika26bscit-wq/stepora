import 'package:flutter/material.dart';

import '../models/application_record.dart';

/// Calm semantic colors used across summary cards, badges, and status overview.
@immutable
class SteporaStatusPalette extends ThemeExtension<SteporaStatusPalette> {
  const SteporaStatusPalette({
    required this.totalAccent,
    required this.totalSurface,
    required this.inProgressAccent,
    required this.inProgressSurface,
    required this.completedAccent,
    required this.completedSurface,
    required this.needsAttentionAccent,
    required this.needsAttentionSurface,
  });

  final Color totalAccent;
  final Color totalSurface;
  final Color inProgressAccent;
  final Color inProgressSurface;
  final Color completedAccent;
  final Color completedSurface;
  final Color needsAttentionAccent;
  final Color needsAttentionSurface;

  Color accentFor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.inProgress:
        return inProgressAccent;
      case ApplicationStatus.completed:
        return completedAccent;
      case ApplicationStatus.needsAttention:
        return needsAttentionAccent;
    }
  }

  Color surfaceFor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.inProgress:
        return inProgressSurface;
      case ApplicationStatus.completed:
        return completedSurface;
      case ApplicationStatus.needsAttention:
        return needsAttentionSurface;
    }
  }

  static const SteporaStatusPalette light = SteporaStatusPalette(
    totalAccent: Color(0xFF3A486B),
    totalSurface: Color(0xFFEEF1F7),
    inProgressAccent: Color(0xFF1D5673),
    inProgressSurface: Color(0xFFEAF3F7),
    completedAccent: Color(0xFF255E3F),
    completedSurface: Color(0xFFEAF4EE),
    needsAttentionAccent: Color(0xFF824B0C),
    needsAttentionSurface: Color(0xFFFBF3E8),
  );

  static const SteporaStatusPalette dark = SteporaStatusPalette(
    totalAccent: Color(0xFFC0CEF0),
    totalSurface: Color(0xFF222938),
    inProgressAccent: Color(0xFF9AD2EC),
    inProgressSurface: Color(0xFF1C2E38),
    completedAccent: Color(0xFF9FD8B7),
    completedSurface: Color(0xFF1C3025),
    needsAttentionAccent: Color(0xFFF2C68D),
    needsAttentionSurface: Color(0xFF352819),
  );

  @override
  SteporaStatusPalette copyWith({
    Color? totalAccent,
    Color? totalSurface,
    Color? inProgressAccent,
    Color? inProgressSurface,
    Color? completedAccent,
    Color? completedSurface,
    Color? needsAttentionAccent,
    Color? needsAttentionSurface,
  }) {
    return SteporaStatusPalette(
      totalAccent: totalAccent ?? this.totalAccent,
      totalSurface: totalSurface ?? this.totalSurface,
      inProgressAccent: inProgressAccent ?? this.inProgressAccent,
      inProgressSurface: inProgressSurface ?? this.inProgressSurface,
      completedAccent: completedAccent ?? this.completedAccent,
      completedSurface: completedSurface ?? this.completedSurface,
      needsAttentionAccent: needsAttentionAccent ?? this.needsAttentionAccent,
      needsAttentionSurface: needsAttentionSurface ?? this.needsAttentionSurface,
    );
  }

  @override
  SteporaStatusPalette lerp(ThemeExtension<SteporaStatusPalette>? other, double t) {
    if (other is! SteporaStatusPalette) return this;
    return SteporaStatusPalette(
      totalAccent: Color.lerp(totalAccent, other.totalAccent, t)!,
      totalSurface: Color.lerp(totalSurface, other.totalSurface, t)!,
      inProgressAccent: Color.lerp(inProgressAccent, other.inProgressAccent, t)!,
      inProgressSurface: Color.lerp(inProgressSurface, other.inProgressSurface, t)!,
      completedAccent: Color.lerp(completedAccent, other.completedAccent, t)!,
      completedSurface: Color.lerp(completedSurface, other.completedSurface, t)!,
      needsAttentionAccent: Color.lerp(needsAttentionAccent, other.needsAttentionAccent, t)!,
      needsAttentionSurface: Color.lerp(needsAttentionSurface, other.needsAttentionSurface, t)!,
    );
  }
}

class SteporaTheme {
  static const Color _seedColor = Color(0xFF4B5B82);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
      surface: const Color(0xFFF7F8FA),
    );
    return _baseTheme(scheme, SteporaStatusPalette.light, const Color(0xFFFFFFFF));
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
      surface: const Color(0xFF12151B),
    );
    return _baseTheme(scheme, SteporaStatusPalette.dark, const Color(0xFF1A1F28));
  }

  static ThemeData _baseTheme(
    ColorScheme scheme,
    SteporaStatusPalette palette,
    Color cardColor,
  ) {
    final textTheme = ThemeData(brightness: scheme.brightness, useMaterial3: true)
        .textTheme
        .apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      extensions: [palette],
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.65)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        elevation: 0,
        indicatorColor: palette.totalSurface,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? palette.totalAccent
                : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected
                ? palette.totalAccent
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }
}

extension SteporaThemeContext on BuildContext {
  SteporaStatusPalette get statusPalette {
    return Theme.of(this).extension<SteporaStatusPalette>() ?? SteporaStatusPalette.light;
  }
}

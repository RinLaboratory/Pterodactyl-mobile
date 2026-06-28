import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

abstract final class AppTheme {
  static const successKey = 'success';
  static const warningKey = 'warning';
  static const highLoadKey = 'highLoad';
  static const onlineKey = 'online';
  static const offlineKey = 'offline';

  static ShadThemeData light() {
    final base = ShadColorScheme.fromName('blue');
    return ShadThemeData(
      brightness: Brightness.light,
      radius: const BorderRadius.all(Radius.circular(8)),
      colorScheme: base.copyWith(
        background: const Color(0xFFF7F9FC),
        foreground: const Color(0xFF111827),
        card: const Color(0xFFFFFFFF),
        cardForeground: const Color(0xFF111827),
        popover: const Color(0xFFFFFFFF),
        popoverForeground: const Color(0xFF111827),
        primary: const Color(0xFF0F6CBD),
        primaryForeground: const Color(0xFFFFFFFF),
        secondary: const Color(0xFFE8F2FF),
        secondaryForeground: const Color(0xFF0B4C86),
        muted: const Color(0xFFEFF4FA),
        mutedForeground: const Color(0xFF64748B),
        accent: const Color(0xFFFFB020),
        accentForeground: const Color(0xFF231500),
        destructive: const Color(0xFFDC2626),
        destructiveForeground: const Color(0xFFFFFFFF),
        border: const Color(0xFFD8E0EA),
        input: const Color(0xFFFFFFFF),
        ring: const Color(0xFF2B8FEA),
        selection: const Color(0x332B8FEA),
        custom: _lightCustomColors,
      ),
    );
  }

  static ShadThemeData dark() {
    final base = ShadColorScheme.fromName('blue', brightness: Brightness.dark);
    return ShadThemeData(
      brightness: Brightness.dark,
      radius: const BorderRadius.all(Radius.circular(8)),
      colorScheme: base.copyWith(
        background: const Color(0xFF0A0F14),
        foreground: const Color(0xFFF5F7FA),
        card: const Color(0xFF111821),
        cardForeground: const Color(0xFFF5F7FA),
        popover: const Color(0xFF121A24),
        popoverForeground: const Color(0xFFF5F7FA),
        primary: const Color(0xFF86C5FF),
        primaryForeground: const Color(0xFF061524),
        secondary: const Color(0xFF172536),
        secondaryForeground: const Color(0xFFD7EBFF),
        muted: const Color(0xFF17202B),
        mutedForeground: const Color(0xFF9AA8B7),
        accent: const Color(0xFFFFC861),
        accentForeground: const Color(0xFF241600),
        destructive: const Color(0xFFFF6B6B),
        destructiveForeground: const Color(0xFF2B0505),
        border: const Color(0xFF263241),
        input: const Color(0xFF0E151E),
        ring: const Color(0xFF86C5FF),
        selection: const Color(0x3386C5FF),
        custom: _darkCustomColors,
      ),
    );
  }

  static const _lightCustomColors = <String, Color>{
    successKey: Color(0xFF10A37F),
    warningKey: Color(0xFFFFB020),
    highLoadKey: Color(0xFFEF4444),
    onlineKey: Color(0xFF10A37F),
    offlineKey: Color(0xFF8A5A64),
  };

  static const _darkCustomColors = <String, Color>{
    successKey: Color(0xFF3DDC97),
    warningKey: Color(0xFFFFC861),
    highLoadKey: Color(0xFFFF7A7A),
    onlineKey: Color(0xFF3DDC97),
    offlineKey: Color(0xFFC08A96),
  };
}

extension AppColorScheme on ShadColorScheme {
  Color get success => custom[AppTheme.successKey] ?? primary;
  Color get warning => custom[AppTheme.warningKey] ?? accent;
  Color get highLoad => custom[AppTheme.highLoadKey] ?? destructive;
  Color get online => custom[AppTheme.onlineKey] ?? success;
  Color get offline => custom[AppTheme.offlineKey] ?? mutedForeground;
}

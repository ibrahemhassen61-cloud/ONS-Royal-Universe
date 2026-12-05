import 'package:flutter/material.dart';

/// Shared ONS visual tokens adapted from the user's Royal App v2.
class RoyalTheme {
  static const bgDark = Color(0xFF0D0417);
  static const bgPurpleDeep = Color(0xFF1A082E);
  static const purpleGlow = Color(0xFF6A1B9A);
  static const goldLight = Color(0xFFFFE082);
  static const goldPrimary = Color(0xFFFFB300);
  static const goldDark = Color(0xFF8C5800);
  static const mainBgGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFF160628), Color(0xFF0B0314)]);
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [goldLight, goldPrimary, goldDark]);
  static BoxDecoration royalCardDecoration({
    bool isBanner = false, bool selected = false,
  }) => BoxDecoration(
    borderRadius: BorderRadius.circular(isBanner ? 20 : 16),
    gradient: LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: selected
        ? [const Color(0xFF5A189A), const Color(0xFF240046)]
        : isBanner
          ? [const Color(0xFF381163), const Color(0xFF1B0733)]
          : [const Color(0xFF280B47), const Color(0xFF140524)]),
    border: Border.all(
      color: selected ? goldLight : goldPrimary.withValues(alpha: 0.65),
      width: selected ? 2 : (isBanner ? 1.5 : 1.2)),
    boxShadow: [
      BoxShadow(color: purpleGlow.withValues(alpha: selected ? 0.4 : 0.2),
        blurRadius: selected ? 16 : 12),
      BoxShadow(color: goldPrimary.withValues(alpha: 0.1), blurRadius: 8),
    ]);
}

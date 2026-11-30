import 'package:flutter/material.dart';

class CommunityColors {
  static const Color primaryGold = Color(0xFFF1C84B);
  static const Color darkNavy = Color(0xFF0F172A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF1F5F9);
  static const Color secondaryText = Color(0xFF94A3B8);
  static const Color mutedText = Color(0xFF64748B);
  static const Color darkText = Color(0xFF1E293B);
  static const Color bodyText = Color(0xFF475569);
  static const Color success = Color(0xFF15803D);
  static const Color successBackground = Color(0xFFDCFCE7);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color warning = Color(0xFFEA580C);
  static const Color warningBackground = Color(0xFFFFEDD5);
  static const Color highlightBackground = Color(0xFFFEF9C3);
  static const Color accent = Color(0xFFCA8A04);

  static Color get gold10 => const Color(0xFFF1C84B).withValues(alpha: 0.10);
  static Color get gold20 => const Color(0xFFF1C84B).withValues(alpha: 0.20);
  static Color get gold30 => const Color(0xFFF1C84B).withValues(alpha: 0.30);
  static Color get shadow => Colors.black.withValues(alpha: 0.50);
}

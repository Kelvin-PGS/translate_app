import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Primary Brand Colors ---
  static const Color primary = Color(0xFF6C63FF);       // Indigo/Violet
  static const Color primaryLight = Color(0xFF9B94FF);
  static const Color primaryDark = Color(0xFF4A42D6);

  // --- Secondary / Accent ---
  static const Color accent = Color(0xFF00D4AA);        // Teal/Emerald
  static const Color accentLight = Color(0xFF4DFFE0);
  static const Color accentDark = Color(0xFF00A882);

  // --- Streak / Gamification ---
  static const Color streakFire = Color(0xFFFF6B35);    // Warm orange
  static const Color xpGold = Color(0xFFFFD700);        // Gold
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed = Color(0xFFFF5252);
  static const Color warningAmber = Color(0xFFFFAB40);

  // --- Background (Dark Mode) ---
  static const Color bgDark = Color(0xFF0D0F14);        // Near-black
  static const Color bgCard = Color(0xFF161A24);        // Card background
  static const Color bgCardLight = Color(0xFF1E2435);   // Lighter card
  static const Color bgInputFill = Color(0xFF12151F);   // Input field bg

  // --- Text ---
  static const Color textPrimary = Color(0xFFF1F2F6);
  static const Color textSecondary = Color(0xFF8892A4);
  static const Color textHint = Color(0xFF4A5568);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // --- Border / Divider ---
  static const Color border = Color(0xFF262D3D);
  static const Color borderFocused = Color(0xFF6C63FF);
  static const Color divider = Color(0xFF1E2435);

  // --- Gradient presets ---
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF9B94FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0D0F14), Color(0xFF161A24)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF00D4AA), Color(0xFF6C63FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient streakGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFFAB40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

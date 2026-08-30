import 'package:flutter/material.dart';

/// Centralised THEEKKART colour system.
///
/// Every colour used anywhere in the app must come from here. Do not hardcode
/// `Color(0x...)` in widgets. Derived from the THEEKKART logo:
/// orange `#FE6A14`, deep navy `#01081A`, white.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------------------
  // Brand
  // ---------------------------------------------------------------------------
  static const Color primary = Color(0xFFFE6A14); // THEEKKART Orange
  static const Color primaryDark = Color(0xFFE2540A); // pressed / gradient end
  static const Color primaryLight = Color(0xFFFF8B47);
  static const Color primaryTint = Color(0xFFFFF3EA); // soft orange background

  static const Color navy = Color(0xFF01081A); // deepest brand navy (splash bg)
  static const Color navy800 = Color(0xFF0B1730);
  static const Color navy700 = Color(0xFF132444);

  // ---------------------------------------------------------------------------
  // Text / ink
  // ---------------------------------------------------------------------------
  static const Color ink = Color(0xFF0F1B2D); // primary text (dark navy)
  static const Color inkSecondary = Color(0xFF3D4B60);
  static const Color inkMuted = Color(0xFF8A94A6);
  static const Color inkOnPrimary = Color(0xFFFFFFFF);
  static const Color inkDisabled = Color(0xFFB6BECC);

  // ---------------------------------------------------------------------------
  // Surfaces
  // ---------------------------------------------------------------------------
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF6F7F9); // light grey
  static const Color surfaceSunken = Color(0xFFF1F3F6);
  static const Color border = Color(0xFFEAECEF);
  static const Color divider = Color(0xFFF0F2F5);
  static const Color scrim = Color(0x66000000);

  // ---------------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------------
  static const Color success = Color(0xFF12B76A);
  static const Color successBg = Color(0xFFE7F8F0);
  static const Color warning = Color(0xFFF79009);
  static const Color warningBg = Color(0xFFFEF3E2);
  static const Color error = Color(0xFFF04438);
  static const Color errorBg = Color(0xFFFEECEB);
  static const Color info = Color(0xFF2E90FA);
  static const Color infoBg = Color(0xFFE8F2FE);

  // ---------------------------------------------------------------------------
  // Order status palette
  // ---------------------------------------------------------------------------
  static const Color statusReceived = Color(0xFF2E90FA);
  static const Color statusConfirmed = Color(0xFF6172F3);
  static const Color statusPreparing = Color(0xFFF79009);
  static const Color statusOutForDelivery = Color(0xFF7A5AF8);
  static const Color statusDelivered = Color(0xFF12B76A);
  static const Color statusCancelled = Color(0xFFF04438);

  // ---------------------------------------------------------------------------
  // Category accents (used behind category icons)
  // ---------------------------------------------------------------------------
  static const Color catGrocery = Color(0xFFEF6C3D);
  static const Color catFood = Color(0xFFE84C3D);
  static const Color catMedical = Color(0xFF12A594);
  static const Color catFruits = Color(0xFF3DAE5A);
  static const Color catDairy = Color(0xFF3B82F6);
  static const Color catBakery = Color(0xFFB4690E);
  static const Color catOther = Color(0xFF7A5AF8);

  // ---------------------------------------------------------------------------
  // Gradients
  // ---------------------------------------------------------------------------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8A3D), primary],
  );

  static const LinearGradient navyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0B1730), navy],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0C1A38), navy, Color(0xFF000410)],
  );

  static const LinearGradient shimmerGradient = LinearGradient(
    colors: [Color(0xFFEDEFF2), Color(0xFFF7F8FA), Color(0xFFEDEFF2)],
    stops: [0.1, 0.5, 0.9],
  );

  // ---------------------------------------------------------------------------
  // Shadows
  // ---------------------------------------------------------------------------
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0F101828),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0A101828),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.35),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];
}

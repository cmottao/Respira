import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF9501A8);
  static const Color primaryDark = Color(0xFF641393);
  static const Color primaryLight = Color(0xFFB84DC0);

  // Backgrounds & surfaces
  static const Color shellBackground = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFF7F7F8);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textMuted = Color(0xFF888888);

  // Neutral
  static const Color divider = Color(0xFFE1E3E2);

  // AQI scale (US EPA standard)
  static const Color aqiGood = Color(0xFF4CAF50);
  static const Color aqiModerate = Color(0xFF8BC34A);
  static const Color aqiUnhealthySensitive = Color(0xFFFFEB3B);
  static const Color aqiUnhealthy = Color(0xFFFF9800);
  static const Color aqiVeryUnhealthy = Color(0xFFF44336);
  static const Color aqiHazardous = Color(0xFF9C27B0);
  static const Color aqiExtreme = Color(0xFF880E4F);

  // Status badges — background / foreground pairs
  static const Color badgeGoodBg = Color(0xFFE8F5E9);
  static const Color badgeGoodFg = Color(0xFF2E7D32);
  static const Color badgeModerateBg = Color(0xFFFFF3E0);
  static const Color badgeModerateFg = Color(0xFFE65100);
  static const Color badgeBadBg = Color(0xFFFFEBEE);
  static const Color badgeBadFg = Color(0xFFC62828);

  // Map pins
  static const Color pinHospital = Color(0xFFE53935);
  static const Color pinClinic   = Color(0xFF5C6BC0);
  static const Color pinFarmacia = Color(0xFF00897B);

  // Map header (emerald green — distinct from brand purple)
  static const Color mapHeaderStart = Color(0xFF064E3B);
  static const Color mapHeaderMid   = Color(0xFF059669);
  static const Color mapHeaderEnd   = Color(0xFF10B981);

  // Weather metric accents
  static const Color wind     = Color(0xFF6366F1); // indigo — wind
  static const Color humidity = Color(0xFF0891B2); // cyan   — humidity
  static const Color sunGold  = Color(0xFFFBBF24); // warm golden — sunrise/sunset

  // Semantic palette — used beyond brand purple for status & data
  static const Color semanticGood   = Color(0xFF059669); // green — good
  static const Color semanticWarn   = Color(0xFFD97706); // amber — moderate
  static const Color semanticDanger = Color(0xFFDC2626); // red — dangerous
  static const Color semanticUv     = Color(0xFFF59E0B); // yellow — UV
  static const Color hazardousPurple = Color(0xFF9C27B0); // purple — hazardous

  // Subtle border for cards (matches mockup --border)
  static const Color cardBorder = Color(0x0E000000); // rgba(0,0,0,.055)

  // Hero stat tints — give each metric its own chromatic identity
  static const Color statTintWhite    = Color(0xE0FFFFFF); // rgba(255,255,255,.88)
  static const Color statTintAmber    = Color(0xF2FDE68A); // warm yellow
  static const Color statTintLavender = Color(0xEBDDD6FE); // lavender
  static const Color statTintOrange   = Color(0xEBFDBA74); // soft orange

  // AQI top gradient (mockup: #d4440a → #f57c00)
  static const Color aqiTopStart = Color(0xFFD4440A);
  static const Color aqiTopEnd   = Color(0xFFF57C00);

  // Muted text — slightly cooler grey-blue to match mockup --muted
  static const Color textMutedCool = Color(0xFF64748B);
}

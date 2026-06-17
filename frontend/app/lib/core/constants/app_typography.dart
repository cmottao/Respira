import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens mirroring the mockup's font roles:
///   • Nunito  — display / section headers / strong labels
///   • DM Sans — body / paragraph copy
///   • DM Mono — numeric data, stats, codes (gives that "instrument" feel)
abstract final class AppTypography {
  static TextStyle display({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    double letterSpacing = -0.3,
    double height = 1.15,
    Color? color,
  }) =>
      GoogleFonts.nunito(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
    double height = 1.4,
    Color? color,
  }) =>
      GoogleFonts.dmSans(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );

  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
    double height = 1,
    Color? color,
  }) =>
      GoogleFonts.dmMono(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: color,
      );
}

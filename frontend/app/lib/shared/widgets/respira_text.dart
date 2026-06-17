import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


/// Returns a [TextSpan] that renders "Respira" in the brand serif style:
/// the whole wordmark in Playfair Display bold italic, tinted with [color].
///
/// Use inside [Text.rich] or nested [TextSpan] children.
/// [size] should match the surrounding text size.
TextSpan respiraSpan({required double size, Color color = Colors.white}) {
  final spacing = -(size * 0.032).clamp(0.4, 2.0);
  return TextSpan(
    text: 'Respira',
    style: GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: FontWeight.w700,
      fontStyle: FontStyle.italic,
      color: color,
      letterSpacing: spacing,
    ),
  );
}

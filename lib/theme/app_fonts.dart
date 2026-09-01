import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  static TextStyle heading({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
    double? letterSpacing,
  }) {
    return GoogleFonts.bebasNeue(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle stat({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
  }) {
    return GoogleFonts.barlowCondensed(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight ?? FontWeight.w600,
    );
  }

  static TextStyle button({double? fontSize, Color? color}) {
    return GoogleFonts.barlowCondensed(
      fontSize: fontSize,
      color: color,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.0,
    );
  }

  static TextStyle normal({
    double? fontSize,
    Color? color,
    FontWeight? fontWeight,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
    );
  }
}

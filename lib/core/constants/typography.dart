import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTypography {
  static TextStyle urbanist({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.primaryDark,
  }) {
    return GoogleFonts.urbanist(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle inter({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.primaryDark,
  }) {
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle robotoFlex({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.primaryDark,
  }) {
    return GoogleFonts.robotoFlex(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle helveticaNeue({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.primaryDark,
  }) {
    return TextStyle(
      fontFamily: 'Helvetica Neue',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }
}

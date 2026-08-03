import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Poppins';

  static TextStyle get display => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 24.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get h1 => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 22.0,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get h2 => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 17.0,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get body => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get bodyMedium => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
        height: 1.4,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get bodyBold => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        height: 1.4,
      ).copyWith(color: AppColors.textPrimary);

  static TextStyle get caption => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ).copyWith(color: AppColors.textSecondary);

  static TextStyle get eyebrow => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 11.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.08 * 11.0, // 0.08em
        color: AppColors.accentRed,
      );

  static TextStyle get button => const TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        height: 1.0,
        color: Colors.white,
      );
}

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppGradients {
  AppGradients._();

  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      AppColors.brandGradientStart,
      AppColors.brandGradientEnd,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardScrim = LinearGradient(
    colors: AppColors.overlayScrim,
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

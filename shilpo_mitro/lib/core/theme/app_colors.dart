import 'package:flutter/material.dart';

class AppColors {
  static const Color saffronGold = Color(0xFFFF9933);
  static const Color indigoDeep = Color(0xFF1A237E);
  static const Color terracotta = Color(0xFFC75B39);
  static const Color creamWhite = Color(0xFFFFF8E7);
  static const Color forestGreen = Color(0xFF2E7D32);
  static const Color charcoal = Color(0xFF212121);
  static const Color warmBrown = Color(0xFF795548);
  static const Color goldenYellow = Color(0xFFFFD54F);
  static const Color skyBlue = Color(0xFF42A5F5);
  static const Color softPink = Color(0xFFEF9A9A);
  static const Color paleGreen = Color(0xFFA5D6A7);
  static const Color lightSaffron = Color(0xFFFFE0B2);
  static const Color lightIndigo = Color(0xFFC5CAE9);

  static const LinearGradient sellerGradient = LinearGradient(
    colors: [saffronGold, terracotta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient buyerGradient = LinearGradient(
    colors: [indigoDeep, Color(0xFF283593)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heritageGradient = LinearGradient(
    colors: [terracotta, warmBrown],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// Top-level color exports for direct access
const Color saffronGold = AppColors.saffronGold;
const Color indigoDeep = AppColors.indigoDeep;
const Color terracotta = AppColors.terracotta;
const Color creamWhite = AppColors.creamWhite;
const Color forestGreen = AppColors.forestGreen;
const Color charcoal = AppColors.charcoal;
const Color warmBrown = AppColors.warmBrown;
const Color goldenYellow = AppColors.goldenYellow;
const Color skyBlue = AppColors.skyBlue;
const Color softPink = AppColors.softPink;
const Color paleGreen = AppColors.paleGreen;
const Color lightSaffron = AppColors.lightSaffron;
const Color lightIndigo = AppColors.lightIndigo;

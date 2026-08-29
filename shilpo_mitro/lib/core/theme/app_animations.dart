import 'package:flutter/material.dart';

class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 800);
  static const Duration cinematic = Duration(milliseconds: 2000);

  static const Curve craftBounce = Curves.bounceOut;
  static const Curve smoothReveal = Curves.easeInOutCubic;
  static const Curve gentleFade = Curves.easeIn;
}

extension AnimationExtensions on Widget {
  Widget animateFade({Duration duration = AppAnimations.normal}) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: duration,
      child: this,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';

enum ShimmerShape { rectangle, circle }

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final ShimmerShape shape;
  final double borderRadius;

  const ShimmerLoading({
    Key? key,
    required this.width,
    required this.height,
    this.shape = ShimmerShape.rectangle,
    this.borderRadius = 8.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.creamWhite,
      highlightColor: Colors.white,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: shape == ShimmerShape.circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: shape == ShimmerShape.rectangle ? BorderRadius.circular(borderRadius) : null,
        ),
      ),
    );
  }
}

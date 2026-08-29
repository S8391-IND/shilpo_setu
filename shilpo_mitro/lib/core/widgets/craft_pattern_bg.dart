import 'package:flutter/material.dart';

enum PatternType { dots, chevrons, waves, diamond }

class CraftPatternBg extends StatelessWidget {
  final Widget child;
  final PatternType patternType;
  final Color patternColor;
  final double opacity;

  const CraftPatternBg({
    Key? key,
    required this.child,
    this.patternType = PatternType.diamond,
    this.patternColor = Colors.grey,
    this.opacity = 0.05,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PatternPainter(patternType, patternColor.withOpacity(opacity)),
      child: child,
    );
  }
}

class PatternPainter extends CustomPainter {
  final PatternType patternType;
  final Color color;

  PatternPainter(this.patternType, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const double spacing = 20.0;

    for (double i = 0; i < size.width; i += spacing) {
      for (double j = 0; j < size.height; j += spacing) {
        if (patternType == PatternType.diamond) {
          final path = Path()
            ..moveTo(i + spacing / 2, j)
            ..lineTo(i + spacing, j + spacing / 2)
            ..lineTo(i + spacing / 2, j + spacing)
            ..lineTo(i, j + spacing / 2)
            ..close();
          canvas.drawPath(path, paint);
        } else if (patternType == PatternType.dots) {
          canvas.drawCircle(Offset(i + spacing / 2, j + spacing / 2), 2.0, paint..style = PaintingStyle.fill);
        }
        // Additional pattern logic for chevrons, waves could be added here
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

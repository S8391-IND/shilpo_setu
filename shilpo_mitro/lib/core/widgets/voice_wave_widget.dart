import 'package:flutter/material.dart';
import 'dart:math';
import '../theme/app_colors.dart';

class VoiceWaveWidget extends StatefulWidget {
  final bool isRecording;
  final int numBars;
  final Color activeColor;
  final Color inactiveColor;

  const VoiceWaveWidget({
    Key? key,
    required this.isRecording,
    this.numBars = 5,
    this.activeColor = AppColors.saffronGold,
    this.inactiveColor = AppColors.warmBrown,
  }) : super(key: key);

  @override
  _VoiceWaveWidgetState createState() => _VoiceWaveWidgetState();
}

class _VoiceWaveWidgetState extends State<VoiceWaveWidget> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.numBars,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 300 + _random.nextInt(300)),
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.2, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    if (widget.isRecording) {
      _startAnimation();
    }
  }

  @override
  void didUpdateWidget(covariant VoiceWaveWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording && !oldWidget.isRecording) {
      _startAnimation();
    } else if (!widget.isRecording && oldWidget.isRecording) {
      _stopAnimation();
    }
  }

  void _startAnimation() {
    for (var controller in _controllers) {
      controller.repeat(reverse: true);
    }
  }

  void _stopAnimation() {
    for (var controller in _controllers) {
      controller.stop();
      controller.animateTo(0.2, duration: const Duration(milliseconds: 200));
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(widget.numBars, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.0),
              width: 4.0,
              height: 20.0 * _animations[index].value,
              decoration: BoxDecoration(
                color: widget.isRecording ? widget.activeColor : widget.inactiveColor,
                borderRadius: BorderRadius.circular(2.0),
              ),
            );
          },
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';

class AnimatedFadeSlideText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration delay;
  final Duration duration;
  final bool typewriter;
  final TextAlign? textAlign;

  const AnimatedFadeSlideText({
    super.key,
    required this.text,
    this.style,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 800),
    this.typewriter = false,
    this.textAlign,
  });

  @override
  State<AnimatedFadeSlideText> createState() => _AnimatedFadeSlideTextState();
}

class _AnimatedFadeSlideTextState extends State<AnimatedFadeSlideText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);
    _slideAnimation = Tween<Offset>(begin: const Offset(0.0, 0.5), end: Offset.zero).animate(curve);

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.typewriter) {
      return FadeTransition(
        opacity: _fadeAnimation,
        child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
      );
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Text(widget.text, style: widget.style, textAlign: widget.textAlign),
      ),
    );
  }
}

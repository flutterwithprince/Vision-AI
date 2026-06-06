import 'package:flutter/material.dart';

class AnimatedCounter extends StatefulWidget {
  final int endValue;
  final Duration duration;
  final TextStyle? textStyle;
  final String suffix;
  final Curve curve;

  const AnimatedCounter({
    Key? key,
    required this.endValue,
    this.duration = const Duration(milliseconds: 1500),
    this.textStyle,
    this.suffix = '',
    this.curve = Curves.easeOutCubic,
  }) : super(key: key);

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = IntTween(begin: 0, end: widget.endValue).animate(
      CurvedAnimation(parent: _controller, curve: widget.curve),
    );

    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endValue != widget.endValue) {
      _controller.dispose();
      _controller = AnimationController(
        duration: widget.duration,
        vsync: this,
      );
      _animation = IntTween(begin: 0, end: widget.endValue).animate(
        CurvedAnimation(parent: _controller, curve: widget.curve),
      );
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Text(
          '${_animation.value}${widget.suffix}',
          style: widget.textStyle ??
              Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: const Color(0xFF00FF88),
                    fontWeight: FontWeight.bold,
                  ),
        );
      },
    );
  }
}

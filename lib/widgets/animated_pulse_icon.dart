import 'package:flutter/material.dart';

/// Generic continuously pulsing icon.
///
/// Fades the [icon] to draw attention. Uses opacity-only animation to avoid
/// expensive scale relayouts, making it cheap enough for list/grid cells.
class AnimatedPulseIcon extends StatefulWidget {
  const AnimatedPulseIcon({
    super.key,
    required this.icon,
    this.size = 12,
    this.color,
    this.duration = const Duration(milliseconds: 1600),
  });

  final IconData icon;
  final double size;
  final Color? color;
  final Duration duration;

  @override
  State<AnimatedPulseIcon> createState() => _AnimatedPulseIconState();
}

class _AnimatedPulseIconState extends State<AnimatedPulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.55,
        ).chain(CurveTween(curve: Curves.easeOutQuad)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.55,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInQuad)),
        weight: 60,
      ),
    ]).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Icon(widget.icon, size: widget.size, color: widget.color),
    );
  }
}

/// Pre-configured pulsing LIVE dot icon.
class AnimatedLiveIcon extends StatelessWidget {
  const AnimatedLiveIcon({
    super.key,
    this.size = 12,
    this.color = const Color(0xFFF43F5E),
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedPulseIcon(
      icon: Icons.sensors_rounded,
      size: size,
      color: color,
    );
  }
}

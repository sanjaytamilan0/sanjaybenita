import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/wedding_theme_palette.dart';

class FadeSlideEntrance extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset offset;

  const FadeSlideEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 900),
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.15),
  });

  @override
  State<FadeSlideEntrance> createState() => _FadeSlideEntranceState();
}

class _FadeSlideEntranceState extends State<FadeSlideEntrance>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    final themeType = AppColors.currentThemeType;
    final Curve activeCurve;
    final Offset activeOffset;

    switch (themeType) {
      case WeddingThemeType.velvetLavender:
        activeCurve = Curves.easeOutBack;
        activeOffset = const Offset(0, 0.22);
        break;
      case WeddingThemeType.sapphirePeacock:
        activeCurve = Curves.easeOutQuart;
        activeOffset = const Offset(-0.12, 0.05);
        break;
      case WeddingThemeType.emeraldGarden:
        activeCurve = Curves.easeInOutCubic;
        activeOffset = const Offset(0.10, 0.08);
        break;
      case WeddingThemeType.blushRoseGold:
        activeCurve = Curves.easeOutSine;
        activeOffset = const Offset(0, 0.10);
        break;
      case WeddingThemeType.royalMaroonGold:
        activeCurve = Curves.easeOutCubic;
        activeOffset = widget.offset;
        break;
    }

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: activeOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: activeCurve,
    ));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}

class GentlePulse extends StatefulWidget {
  final Widget child;
  final double scaleDelta;

  const GentlePulse({
    super.key,
    required this.child,
    this.scaleDelta = 0.05,
  });

  @override
  State<GentlePulse> createState() => _GentlePulseState();
}

class _GentlePulseState extends State<GentlePulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.0 + widget.scaleDelta,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: widget.child,
    );
  }
}

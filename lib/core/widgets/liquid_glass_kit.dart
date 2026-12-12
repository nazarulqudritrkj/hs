import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';

/// Ambient bright Liquid Glass canvas with softly drifting luminous refraction
/// orbs and a subtle high-tech telemetry dot matrix (strictly Light Mode).
class LiquidGlassBackground extends StatefulWidget {
  const LiquidGlassBackground({
    super.key,
    required this.child,
    required this.animateAmbient,
  });

  final Widget child;
  final bool animateAmbient;

  @override
  State<LiquidGlassBackground> createState() => _LiquidGlassBackgroundState();
}

class _LiquidGlassBackgroundState extends State<LiquidGlassBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
    if (widget.animateAmbient) {
      _orbController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LiquidGlassBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animateAmbient && !_orbController.isAnimating) {
      _orbController.repeat();
    } else if (!widget.animateAmbient && _orbController.isAnimating) {
      _orbController.stop();
    }
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                LightIslandColors.canvasTop,
                LightIslandColors.canvas,
                LightIslandColors.canvasBottom,
              ],
            ),
          ),
        ),
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _orbController,
            builder: (context, _) {
              return CustomPaint(
                painter: _LiquidFieldPainter(progress: _orbController.value),
                isComplex: true,
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _LiquidFieldPainter extends CustomPainter {
  const _LiquidFieldPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Subtle high-tech dot-matrix grid for digitalization feel.
    final dotPaint = Paint()
      ..color = const Color(0x0F0F172A)
      ..style = PaintingStyle.fill;
    const step = 36.0;
    for (double x = 18; x < size.width; x += step) {
      for (double y = 18; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }

    // Drifting bright luminous refraction orbs.
    _drawOrb(
      canvas,
      center: Offset(
        size.width * (0.16 + 0.05 * math.sin(angle)),
        size.height * (0.18 + 0.04 * math.cos(angle)),
      ),
      radius: math.max(size.width, size.height) * 0.34,
      color: LightIslandColors.orbCyan,
    );
    _drawOrb(
      canvas,
      center: Offset(
        size.width * (0.84 + 0.04 * math.cos(angle)),
        size.height * (0.24 + 0.05 * math.sin(angle)),
      ),
      radius: math.max(size.width, size.height) * 0.30,
      color: LightIslandColors.orbCrimson,
    );
    _drawOrb(
      canvas,
      center: Offset(
        size.width * (0.52 + 0.06 * math.sin(angle + 1.4)),
        size.height * (0.82 + 0.04 * math.cos(angle + 1.4)),
      ),
      radius: math.max(size.width, size.height) * 0.32,
      color: LightIslandColors.orbAmber,
    );
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidFieldPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Frosted Liquid Glass surface with backdrop blur, specular highlight rim,
/// optional hover elevation/scale, and high-contrast border compliance.
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = LightIslandMetrics.islandRadius,
    this.blurSigma = 16.0,
    this.highContrast = false,
    this.interactiveHover = false,
    this.reducedMotion = false,
    this.tintColor,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final bool highContrast;
  final bool interactiveHover;
  final bool reducedMotion;
  final Color? tintColor;
  final String? semanticsLabel;

  @override
  State<LiquidGlassSurface> createState() => _LiquidGlassSurfaceState();
}

class _LiquidGlassSurfaceState extends State<LiquidGlassSurface> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.highContrast
        ? LightIslandColors.borderHighContrast
        : (_hovered
            ? LightIslandColors.techCyan.withValues(alpha: 0.45)
            : LightIslandColors.glassBorder);
    final borderWidth = widget.highContrast ? 1.6 : 1.15;
    final duration = widget.reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);

    final topFill = widget.tintColor != null
        ? Color.alphaBlend(
            widget.tintColor!.withValues(alpha: 0.08),
            LightIslandColors.glassFillTop,
          )
        : LightIslandColors.glassFillTop;
    final bottomFill = widget.tintColor != null
        ? Color.alphaBlend(
            widget.tintColor!.withValues(alpha: 0.05),
            LightIslandColors.glassFillBottom,
          )
        : LightIslandColors.glassFillBottom;

    Widget content = AnimatedScale(
      scale: (_hovered && widget.interactiveHover && !widget.reducedMotion)
          ? 1.012
          : 1.0,
      duration: duration,
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? const Color(0x1C0369A1)
                  : LightIslandColors.ambientShadow,
              blurRadius: _hovered ? 32 : 24,
              offset: Offset(0, _hovered ? 12 : 8),
              spreadRadius: -6,
            ),
            const BoxShadow(
              color: Color(0x99FFFFFF),
              blurRadius: 1,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: widget.blurSigma,
              sigmaY: widget.blurSigma,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [topFill, bottomFill],
                ),
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );

    if (widget.interactiveHover) {
      content = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: content,
      );
    }

    if (widget.semanticsLabel == null) return content;
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      child: content,
    );
  }
}

/// Smooth staggered entrance animation for cards and sections.
/// Automatically skips animation when [reducedMotion] is enabled.
class AnimatedGlassEntrance extends StatefulWidget {
  const AnimatedGlassEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.reducedMotion = false,
  });

  final Widget child;
  final Duration delay;
  final bool reducedMotion;

  @override
  State<AnimatedGlassEntrance> createState() => _AnimatedGlassEntranceState();
}

class _AnimatedGlassEntranceState extends State<AnimatedGlassEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 420),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.985, end: 1.0).animate(curved);

    if (widget.reducedMotion) {
      _controller.value = 1.0;
    } else if (widget.delay == Duration.zero) {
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
    if (widget.reducedMotion) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// High-tech live telemetry beacon pill with pulsing indicator dot.
class HighTechLivePulse extends StatefulWidget {
  const HighTechLivePulse({
    super.key,
    required this.label,
    this.animate = true,
    this.color = LightIslandColors.techCyan,
  });

  final String label;
  final bool animate;
  final Color color;

  @override
  State<HighTechLivePulse> createState() => _HighTechLivePulseState();
}

class _HighTechLivePulseState extends State<HighTechLivePulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.animate) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant HighTechLivePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!widget.animate && _pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: widget.color.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, _) {
              final glow = widget.animate ? 0.35 + 0.55 * _pulseCtrl.value : 0.7;
              return Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: glow),
                      blurRadius: 8,
                      spreadRadius: 1.5,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                color: widget.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

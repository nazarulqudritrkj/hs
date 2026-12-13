import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';

/// 60 FPS bright ambient backdrop using static cached surface layers and
/// GPU-transformed pre-painted orbs inside [RepaintBoundary] (strictly Light Mode).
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
      duration: const Duration(seconds: 20),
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
        // Cached static radiant light canvas + subtle telemetry grid
        const RepaintBoundary(child: _StaticLightBackdrop()),
        // Pre-painted radial orbs translated on the GPU without canvas repaint
        RepaintBoundary(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _orbController,
              builder: (context, _) {
                final angle = _orbController.value * 2 * math.pi;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: const Alignment(-0.78, -0.72),
                      child: Transform.translate(
                        offset: Offset(
                          18 * math.sin(angle),
                          14 * math.cos(angle),
                        ),
                        child: const _AmbientOrb(
                          size: 360,
                          color: LightIslandColors.orbCyan,
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0.82, -0.58),
                      child: Transform.translate(
                        offset: Offset(
                          14 * math.cos(angle),
                          18 * math.sin(angle),
                        ),
                        child: const _AmbientOrb(
                          size: 320,
                          color: LightIslandColors.orbCrimson,
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0.10, 0.85),
                      child: Transform.translate(
                        offset: Offset(
                          20 * math.sin(angle + 1.2),
                          12 * math.cos(angle + 1.2),
                        ),
                        child: const _AmbientOrb(
                          size: 340,
                          color: LightIslandColors.orbAmber,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _StaticLightBackdrop extends StatelessWidget {
  const _StaticLightBackdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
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
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  const _AmbientOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

/// High-performance Light Island surface.
///
/// By default [useBackdropBlur] is `false` so scrolled cards run at 60 FPS
/// without triggering expensive offscreen blur layers on every scroll frame.
/// Enable [useBackdropBlur] only on fixed/pinned bars (e.g. top floating bar).
class LiquidGlassSurface extends StatefulWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = LightIslandMetrics.islandRadius,
    this.blurSigma = 16.0,
    this.useBackdropBlur = false,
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
  final bool useBackdropBlur;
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
            : LightIslandColors.border);
    final borderWidth = widget.highContrast ? 1.5 : 1.0;

    final topFill = widget.tintColor != null
        ? Color.alphaBlend(
            widget.tintColor!.withValues(alpha: 0.08),
            const Color(0xFAFFFFFF),
          )
        : const Color(0xFAFFFFFF);
    final bottomFill = widget.tintColor != null
        ? Color.alphaBlend(
            widget.tintColor!.withValues(alpha: 0.04),
            const Color(0xF2F8FAFC),
          )
        : const Color(0xF5F8FAFC);

    final innerSurface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topFill, bottomFill],
        ),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: _hovered
                ? const Color(0x180369A1)
                : LightIslandColors.ambientShadow,
            blurRadius: _hovered ? 24 : 18,
            offset: Offset(0, _hovered ? 10 : 6),
            spreadRadius: -6,
          ),
        ],
      ),
      child: Padding(padding: widget.padding, child: widget.child),
    );

    Widget content = widget.useBackdropBlur
        ? ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: widget.blurSigma,
                sigmaY: widget.blurSigma,
              ),
              child: innerSurface,
            ),
          )
        : innerSurface;

    if (widget.interactiveHover) {
      final duration = widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 180);
      content = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: (_hovered && !widget.reducedMotion) ? 1.01 : 1.0,
          duration: duration,
          curve: Curves.easeOutCubic,
          child: content,
        ),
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

/// Smooth staggered entrance animation for hero & primary panels.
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
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 340),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(curved);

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
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Live telemetry beacon pill wrapped in [RepaintBoundary] for 60 FPS isolation.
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
    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: widget.color.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, _) {
                final glow =
                    widget.animate ? 0.35 + 0.55 * _pulseCtrl.value : 0.7;
                return Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: glow),
                        blurRadius: 6,
                        spreadRadius: 1.2,
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.25,
                  color: widget.color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 60 FPS scroll-linked card enter & exit transition wrapped in [RepaintBoundary].
///
/// Cards smoothly glide & fade in when entering from below the viewport and
/// gently fade & drift upward when leaving past the top bar, without calling
/// `setState()` or rebuilding the child widget during scroll frames.
class ScrollMotionItem extends StatefulWidget {
  const ScrollMotionItem({
    super.key,
    required this.child,
    required this.scrollController,
    this.reducedMotion = false,
    this.isTopAnchor = false,
  });

  final Widget child;
  final ScrollController scrollController;
  final bool reducedMotion;
  final bool isTopAnchor;

  @override
  State<ScrollMotionItem> createState() => _ScrollMotionItemState();
}

class _ScrollMotionItemState extends State<ScrollMotionItem> {
  final GlobalKey _boxKey = GlobalKey();
  final ValueNotifier<int> _layoutTick = ValueNotifier<int>(0);
  late Listenable _mergedListenable;
  bool _scheduledLayoutCheck = false;

  @override
  void initState() {
    super.initState();
    _mergedListenable = Listenable.merge([
      widget.scrollController,
      _layoutTick,
    ]);
    _schedulePostFrameMeasure();
  }

  @override
  void didUpdateWidget(covariant ScrollMotionItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      _mergedListenable = Listenable.merge([
        widget.scrollController,
        _layoutTick,
      ]);
    }
    _schedulePostFrameMeasure();
  }

  void _schedulePostFrameMeasure() {
    if (_scheduledLayoutCheck || widget.reducedMotion) return;
    _scheduledLayoutCheck = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledLayoutCheck = false;
      if (mounted) {
        _layoutTick.value++;
      }
    });
  }

  @override
  void dispose() {
    _layoutTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reducedMotion) {
      return KeyedSubtree(key: _boxKey, child: widget.child);
    }

    final viewportHeight = MediaQuery.sizeOf(context).height;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _mergedListenable,
        child: KeyedSubtree(key: _boxKey, child: widget.child),
        builder: (context, child) {
          final renderObject = _boxKey.currentContext?.findRenderObject();
          if (renderObject is! RenderBox ||
              !renderObject.attached ||
              !renderObject.hasSize) {
            return child!;
          }

          final topLeft = renderObject.localToGlobal(Offset.zero);
          final top = topLeft.dy;
          final height = renderObject.size.height;
          final bottom = top + height;

          // Smooth bottom entrance: starts softening as top approaches bottom edge.
          final double enterLinear;
          if (widget.isTopAnchor &&
              (!widget.scrollController.hasClients ||
                  widget.scrollController.offset < 12)) {
            enterLinear = 1.0;
          } else {
            final enterStart = viewportHeight * 1.02;
            final enterEnd = viewportHeight * 0.80;
            enterLinear =
                ((enterStart - top) / (enterStart - enterEnd)).clamp(0.0, 1.0);
          }

          // Smooth top exit: fades & drifts gently only once bottom crosses header.
          const exitStart = 76.0;
          const exitEnd = -24.0;
          final exitLinear =
              ((bottom - exitEnd) / (exitStart - exitEnd)).clamp(0.0, 1.0);

          final enterEase = Curves.easeOutCubic.transform(enterLinear);
          final exitEase = Curves.easeInOutCubic.transform(exitLinear);
          final visibility = math.min(enterEase, exitEase);

          final opacity = (0.14 + 0.86 * visibility).clamp(0.0, 1.0);
          final dy = (1.0 - enterEase) * 24.0 - (1.0 - exitEase) * 16.0;
          // Keep scale strictly 1.0 inside the active reading viewport so interactive
          // buttons never shrink sub-pixel below WCAG 48dp touch guidelines.
          final scale = enterEase >= 0.999 ? 1.0 : (0.974 + 0.026 * enterEase);

          return Opacity(
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, dy),
              child: scale == 1.0
                  ? child
                  : Transform.scale(
                      scale: scale,
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
            ),
          );
        },
      ),
    );
  }
}

/// Gentle luxury metallic-crimson shimmer sweep for large corporate headlines,
/// isolated inside [RepaintBoundary] and maintaining high WCAG text contrast.
class ShimmerHeadlineText extends StatefulWidget {
  const ShimmerHeadlineText({
    super.key,
    required this.text,
    required this.style,
    this.animate = true,
    this.textAlign,
    this.duration = const Duration(milliseconds: 4200),
  });

  final String text;
  final TextStyle style;
  final bool animate;
  final TextAlign? textAlign;
  final Duration duration;

  @override
  State<ShimmerHeadlineText> createState() => _ShimmerHeadlineTextState();
}

class _ShimmerHeadlineTextState extends State<ShimmerHeadlineText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    if (widget.animate) {
      _shimmerController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant ShimmerHeadlineText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_shimmerController.isAnimating) {
      _shimmerController.repeat();
    } else if (!widget.animate && _shimmerController.isAnimating) {
      _shimmerController.stop();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      widget.text,
      textAlign: widget.textAlign,
      style: widget.style,
    );

    if (!widget.animate) {
      return textWidget;
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _shimmerController,
        child: textWidget,
        builder: (context, child) {
          // Smooth pause at rest before sweeping across softly.
          final raw = _shimmerController.value;
          final sweep = Curves.easeInOutSine.transform(raw);
          final slide = -1.6 + 3.2 * sweep;

          return ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(slide - 0.85, -0.35),
                end: Alignment(slide + 0.85, 0.35),
                colors: const [
                  LightIslandColors.textPrimary,
                  Color(0xFF1E293B),
                  LightIslandColors.brandCrimson,
                  Color(0xFFE11D48),
                  LightIslandColors.brandCrimson,
                  Color(0xFF1E293B),
                  LightIslandColors.textPrimary,
                ],
                stops: const [0.0, 0.28, 0.43, 0.50, 0.57, 0.72, 1.0],
              ).createShader(bounds);
            },
            child: child,
          );
        },
      ),
    );
  }
}

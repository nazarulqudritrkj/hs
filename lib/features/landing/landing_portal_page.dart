import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/router/app_route_config.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/hs_brand_logo.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';

/// Public Landing Page for Branding Rokok HS — Provinsi Aceh, Kota Lhokseumawe.
///
/// Optimized for fast initial paint and 60 FPS sliver scrolling, featuring the
/// official "HS BERANI KITA BEDA" artwork, compact top navigation, balanced CTAs,
/// crisp segmented telemetry preview, Heritage History, Vision, 21+ Catalog, & FAQ.
class LandingPortalPage extends StatefulWidget {
  const LandingPortalPage({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<LandingPortalPage> createState() => _LandingPortalPageState();
}

class _LandingPortalPageState extends State<LandingPortalPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _historyKey = GlobalKey();
  final GlobalKey _visionKey = GlobalKey();
  final GlobalKey _productsKey = GlobalKey();
  final GlobalKey _faqKey = GlobalKey();
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  bool _mobileMenuOpen = false;
  int _previewTabIndex = 0;
  int _lastScrollSectionNonce = -1;

  @override
  void initState() {
    super.initState();
    _lastScrollSectionNonce = widget.controller.scrollSectionNonce;
    widget.controller.addListener(_handleControllerNavigation);
    _scrollController.addListener(_handleScroll);
    if (widget.controller.publicSection != HsPublicSection.hero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToTargetSection(widget.controller.publicSection);
        }
      });
    }
  }

  void _handleControllerNavigation() {
    final nonce = widget.controller.scrollSectionNonce;
    if (nonce != _lastScrollSectionNonce) {
      _lastScrollSectionNonce = nonce;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToTargetSection(widget.controller.publicSection);
        }
      });
    }
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final next = maxExtent <= 0
        ? 0.0
        : (_scrollController.offset / maxExtent).clamp(0.0, 1.0);
    if ((next - _scrollProgress.value).abs() > 0.015) {
      // Updating a ValueNotifier avoids full-page setState rebuilds on scroll!
      _scrollProgress.value = next;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerNavigation);
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  Future<void> _scrollToTargetSection(HsPublicSection section) async {
    if (_mobileMenuOpen && mounted) {
      setState(() => _mobileMenuOpen = false);
    }
    if (section == HsPublicSection.hero) {
      final reducedMotion = widget.controller.effectiveReducedMotion(context);
      final duration =
          reducedMotion ? Duration.zero : const Duration(milliseconds: 380);
      if (!_scrollController.hasClients) return;
      if (duration == Duration.zero) {
        _scrollController.jumpTo(0);
      } else {
        await _scrollController.animateTo(
          0,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    return switch (section) {
      HsPublicSection.hero => Future<void>.value(),
      HsPublicSection.history => _scrollToSection(
          _historyKey,
          fallbackFraction: 0.28,
        ),
      HsPublicSection.vision => _scrollToSection(
          _visionKey,
          fallbackFraction: 0.50,
        ),
      HsPublicSection.products => _scrollToSection(
          _productsKey,
          fallbackFraction: 0.72,
        ),
      HsPublicSection.faq => _scrollToSection(
          _faqKey,
          fallbackFraction: 0.92,
        ),
    };
  }

  void _navigateToSection(HsPublicSection section) {
    widget.controller.openLandingSection(section);
  }

  Future<void> _scrollToSection(
    GlobalKey key, {
    double fallbackFraction = 0.5,
  }) async {
    if (_mobileMenuOpen) {
      setState(() => _mobileMenuOpen = false);
    }
    final reducedMotion = widget.controller.effectiveReducedMotion(context);
    final duration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 420);

    if (key.currentContext == null && _scrollController.hasClients) {
      final target =
          _scrollController.position.maxScrollExtent * fallbackFraction;
      if (duration == Duration.zero) {
        _scrollController.jumpTo(target);
      } else {
        await _scrollController.animateTo(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      }
    }

    final ctx = key.currentContext;
    if (ctx == null || !ctx.mounted) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final strings = controller.strings;
    final bp = ResponsiveLayout.of(context);
    final pad = ResponsiveLayout.pagePadding(bp);
    final isId = strings.isId;
    final reducedMotion = controller.effectiveReducedMotion(context);
    final animateAmbient =
        controller.ambientAnimationsEnabled && !reducedMotion;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Scaffold(
        backgroundColor: LightIslandColors.canvas,
        body: LiquidGlassBackground(
          animateAmbient: animateAmbient,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  top: bp == DeviceBreakpoint.compact ? 76 : 84,
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          pad.left,
                          14,
                          pad.right,
                          40,
                        ),
                        sliver: SliverList.list(
                          children: [
                            CenteredConstrainedContainer(
                              child: AnimatedGlassEntrance(
                                reducedMotion: reducedMotion,
                                child: _buildHeroIsland(
                                  context,
                                  controller,
                                  bp,
                                  isId,
                                  animateAmbient,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            CenteredConstrainedContainer(
                              child: KeyedSubtree(
                                key: _historyKey,
                                child: _buildHistorySection(
                                  context,
                                  controller,
                                  isId,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            CenteredConstrainedContainer(
                              child: KeyedSubtree(
                                key: _visionKey,
                                child: _buildVisionMissionSection(
                                  context,
                                  controller,
                                  isId,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            CenteredConstrainedContainer(
                              child: KeyedSubtree(
                                key: _productsKey,
                                child: _buildProductsAndCoverageSection(
                                  context,
                                  controller,
                                  isId,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            CenteredConstrainedContainer(
                              child: KeyedSubtree(
                                key: _faqKey,
                                child: _buildFaqAndContactSection(
                                  context,
                                  controller,
                                  isId,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            CenteredConstrainedContainer(
                              child: _buildFooterIsland(
                                context,
                                controller,
                                isId,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: bp == DeviceBreakpoint.compact ? 8 : 12,
                  left: bp == DeviceBreakpoint.compact ? 12 : 24,
                  right: bp == DeviceBreakpoint.compact ? 12 : 24,
                  child: RepaintBoundary(
                    child: _buildFloatingLandingIsland(
                      context,
                      controller,
                      strings,
                      bp,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingLandingIsland(
    BuildContext context,
    AppUiController controller,
    AppStrings strings,
    DeviceBreakpoint bp,
  ) {
    final isCompact = bp == DeviceBreakpoint.compact;
    final showInlineNav =
        bp == DeviceBreakpoint.expanded || bp == DeviceBreakpoint.wide;
    final showMenuButton = !showInlineNav;
    final reducedMotion = controller.effectiveReducedMotion(context);
    final borderColor = controller.highContrastBorders
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.glassBorder;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: AnimatedContainer(
          duration:
              reducedMotion ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_mobileMenuOpen ? 24 : 999),
            boxShadow: const [
              BoxShadow(
                color: Color(0x180F172A),
                blurRadius: 24,
                offset: Offset(0, 8),
                spreadRadius: -6,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_mobileMenuOpen ? 24 : 999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(_mobileMenuOpen ? 24 : 999),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xEBFFFFFF), Color(0xD4FFFFFF)],
                  ),
                  border: Border.all(
                    color: borderColor,
                    width: controller.highContrastBorders ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 10 : 16,
                        vertical: _mobileMenuOpen ? 12 : 6,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Semantics(
                                    header: true,
                                    button: true,
                                    label: strings.isId
                                        ? 'Rokok HS Lhokseumawe • Beranda'
                                        : 'Rokok HS Lhokseumawe • Home',
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: () => _navigateToSection(
                                        HsPublicSection.hero,
                                      ),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 48,
                                          minWidth: 48,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 6,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              const HsBrandLogo(size: 36),
                                              const SizedBox(width: 10),
                                              Flexible(
                                                child: Text(
                                                  showInlineNav
                                                      ? 'Rokok HS • Lhokseumawe'
                                                      : 'Rokok HS',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 14,
                                                    color: LightIslandColors
                                                        .textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (showInlineNav) ...[
                                _TopSectionNavButton(
                                  label: strings.historyNav,
                                  isActive: controller.publicSection ==
                                      HsPublicSection.history,
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.history,
                                  ),
                                ),
                                _TopSectionNavButton(
                                  label: strings.visionNav,
                                  isActive: controller.publicSection ==
                                      HsPublicSection.vision,
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.vision,
                                  ),
                                ),
                                _TopSectionNavButton(
                                  label: strings.productsNav,
                                  isActive: controller.publicSection ==
                                      HsPublicSection.products,
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.products,
                                  ),
                                ),
                                _TopSectionNavButton(
                                  label: strings.faqNav,
                                  isActive: controller.publicSection ==
                                      HsPublicSection.faq,
                                  onPressed: () =>
                                      _navigateToSection(HsPublicSection.faq),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  child: Container(
                                    width: 1,
                                    height: 22,
                                    color: LightIslandColors.border,
                                  ),
                                ),
                              ],
                              Tooltip(
                                message: strings.isId
                                    ? 'Ganti Bahasa (ID/EN)'
                                    : 'Switch Language (ID/EN)',
                                child: OutlinedButton(
                                  onPressed: () {
                                    controller.setLanguage(
                                      strings.isId
                                          ? AppLanguage.en
                                          : AppLanguage.id,
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(48, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  child: Text(
                                    strings.isId ? 'ID' : 'EN',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (!isCompact)
                                ..._buildDesktopAuthActions(
                                  controller,
                                  strings,
                                ),
                              if (showMenuButton) ...[
                                if (!isCompact) const SizedBox(width: 4),
                                IconButton(
                                  tooltip: strings.isId
                                      ? 'Menu Navigasi'
                                      : 'Navigation Menu',
                                  onPressed: () => setState(
                                    () => _mobileMenuOpen = !_mobileMenuOpen,
                                  ),
                                  icon: Icon(
                                    _mobileMenuOpen
                                        ? Icons.close_rounded
                                        : Icons.menu_rounded,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (showMenuButton && _mobileMenuOpen) ...[
                            const SizedBox(height: 10),
                            const Divider(),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ActionChip(
                                  label: Text(strings.isId ? 'Beranda' : 'Home'),
                                  onPressed: () =>
                                      _navigateToSection(HsPublicSection.hero),
                                ),
                                ActionChip(
                                  label: Text(strings.historyNav),
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.history,
                                  ),
                                ),
                                ActionChip(
                                  label: Text(strings.visionNav),
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.vision,
                                  ),
                                ),
                                ActionChip(
                                  label: Text(strings.productsNav),
                                  onPressed: () => _navigateToSection(
                                    HsPublicSection.products,
                                  ),
                                ),
                                ActionChip(
                                  label: Text(strings.faqNav),
                                  onPressed: () =>
                                      _navigateToSection(HsPublicSection.faq),
                                ),
                              ],
                            ),
                            if (isCompact) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: _buildCompactAuthRow(
                                  controller,
                                  strings,
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                    if (!_mobileMenuOpen)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ValueListenableBuilder<double>(
                          valueListenable: _scrollProgress,
                          builder: (context, progress, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 2.5,
                                backgroundColor: Colors.transparent,
                                color: LightIslandColors.brandCrimson.withValues(
                                  alpha: 0.72,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCompactAuthRow(
    AppUiController controller,
    AppStrings strings,
  ) {
    if (controller.isAuthenticated) {
      return [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => controller.showPublicLanding(false),
            icon: const Icon(Icons.dashboard_rounded, size: 18),
            label: Text(strings.openWorkspace),
          ),
        ),
      ];
    }
    return [
      Expanded(
        child: OutlinedButton(
          onPressed: () => controller.openAuth(AuthViewMode.login),
          child: Text(strings.loginLabel),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: FilledButton(
          onPressed: () => controller.openAuth(AuthViewMode.register),
          child: Text(strings.registerLabel),
        ),
      ),
    ];
  }

  List<Widget> _buildDesktopAuthActions(
    AppUiController controller,
    AppStrings strings,
  ) {
    if (controller.isAuthenticated) {
      return [
        FilledButton.icon(
          onPressed: () => controller.showPublicLanding(false),
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          icon: const Icon(Icons.dashboard_rounded, size: 18),
          label: Text(strings.openWorkspace),
        ),
      ];
    }

    return [
      OutlinedButton(
        onPressed: () => controller.openAuth(AuthViewMode.login),
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(strings.loginLabel),
      ),
      const SizedBox(width: 8),
      FilledButton(
        onPressed: () => controller.openAuth(AuthViewMode.register),
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(strings.registerLabel),
      ),
    ];
  }

  Widget _buildHeroIsland(
    BuildContext context,
    AppUiController controller,
    DeviceBreakpoint bp,
    bool isId,
    bool animateAmbient,
  ) {
    final isWideOrDesktop =
        bp == DeviceBreakpoint.expanded || bp == DeviceBreakpoint.wide;
    final isCompact = bp == DeviceBreakpoint.compact;

    final heroCtas = isCompact
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        if (controller.isAuthenticated) {
                          controller.showPublicLanding(false);
                        } else {
                          controller.openAuth(AuthViewMode.login);
                        }
                      },
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: Text(
                        controller.isAuthenticated
                            ? controller.strings.openWorkspace
                            : (isId ? 'Masuk Portal' : 'Sign In'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => controller.openAuth(AuthViewMode.register),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                      label: Text(isId ? 'Daftar Mitra' : 'Register'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _navigateToSection(HsPublicSection.history),
                style: OutlinedButton.styleFrom(
                  backgroundColor: LightIslandColors.subIslandSurface,
                  foregroundColor: LightIslandColors.brandCrimson,
                  side: const BorderSide(color: LightIslandColors.border),
                ),
                icon: const Icon(Icons.history_edu_rounded, size: 18),
                label: Text(isId ? 'Sejarah Kami' : 'Our History'),
              ),
            ],
          )
        : Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: () {
                  if (controller.isAuthenticated) {
                    controller.showPublicLanding(false);
                  } else {
                    controller.openAuth(AuthViewMode.login);
                  }
                },
                icon: const Icon(Icons.login_rounded, size: 18),
                label: Text(
                  controller.isAuthenticated
                      ? controller.strings.openWorkspace
                      : (isId ? 'Masuk Portal' : 'Sign In'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => controller.openAuth(AuthViewMode.register),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: Text(isId ? 'Daftar Mitra' : 'Register Partner'),
              ),
              TextButton.icon(
                onPressed: () => _navigateToSection(HsPublicSection.history),
                style: TextButton.styleFrom(
                  backgroundColor: LightIslandColors.subIslandSurface,
                  foregroundColor: LightIslandColors.brandCrimson,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  side: const BorderSide(color: LightIslandColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.history_edu_rounded, size: 18),
                label: Text(isId ? 'Sejarah Kami' : 'Our History'),
              ),
            ],
          );

    final heroNarrative = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Single crisp eyebrow pill with graceful narrow-screen scaling
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: HighTechLivePulse(
            animate: animateAmbient,
            color: LightIslandColors.brandCrimson,
            label: isId
                ? 'DISTRIBUSI TERPADU • ACEH 21+'
                : 'INTEGRATED SUPPLY CHAIN • ACEH 21+',
          ),
        ),
        const SizedBox(height: 18),
        Text(
          isId
              ? 'Inovasi Distribusi, Logistik & Keuangan Terintegrasi Rokok HS Aceh'
              : 'Integrated Distribution, Logistics & Finance Innovation for Rokok HS Aceh',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: isWideOrDesktop ? 34 : (isCompact ? 24 : 29),
            height: 1.16,
            letterSpacing: isWideOrDesktop ? -0.85 : -0.55,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          isId
              ? 'Menghadirkan keandalan pasokan resmi, ketepatan armada lintas kecamatan, dan transparansi keuangan berstandar korporasi di Kota Lhokseumawe.'
              : 'Delivering official supply reliability, real-time fleet precision across Lhokseumawe districts, and corporate-grade financial transparency.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontSize: isCompact ? 15 : 16.5,
            height: 1.6,
            color: LightIslandColors.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _HeroAssuranceChip(
              icon: Icons.verified_user_rounded,
              label: isId ? 'Audit Pita Cukai FEFO' : 'FEFO Excise Audit',
            ),
            _HeroAssuranceChip(
              icon: Icons.account_balance_rounded,
              label: isId ? 'Standar Akuntansi PSAK' : 'PSAK Ledger Standard',
            ),
          ],
        ),
        const SizedBox(height: 22),
        heroCtas,
      ],
    );

    final rightShowcase = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HsHeroBrandArtwork(
          height: isCompact ? 156 : 172,
          isId: isId,
        ),
        const SizedBox(height: 14),
        _buildDigitalCommandPreview(context, controller, isId, animateAmbient),
      ],
    );

    return LightIslandCard(
      highContrast: controller.highContrastBorders,
      padding: EdgeInsets.all(isCompact ? 18 : 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isWideOrDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: heroNarrative),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: rightShowcase),
              ],
            )
          else ...[
            heroNarrative,
            const SizedBox(height: 20),
            rightShowcase,
          ],
          const SizedBox(height: 22),
          ResponsiveIslandGrid(
            maxColumns: 4,
            children: [
              _MetricSubTile(
                title: isId ? '4 Kecamatan Utama' : '4 Core Districts',
                value: 'Lhokseumawe',
                caption: 'Banda Sakti, Muara Dua, Muara Satu, Blang Mangat',
                icon: Icons.map_rounded,
              ),
              _MetricSubTile(
                title: isId ? 'Pelacakan Cukai' : 'Excise Tracking',
                value: 'FEFO & Batch',
                caption: isId
                    ? 'Bungkus ↔ Slop ↔ Bal ↔ Karton'
                    : 'Pack ↔ Slop ↔ Bale ↔ Carton',
                icon: Icons.qr_code_2_rounded,
              ),
              _MetricSubTile(
                title: isId ? 'Keuangan Syariah' : 'Sharia Banking',
                value: 'BSI & Bank Aceh',
                caption: isId
                    ? 'Rekonsiliasi & Pembukuan Terpadu'
                    : 'Integrated Reconciliation & Ledger',
                icon: Icons.account_balance_rounded,
              ),
              _MetricSubTile(
                title: isId ? 'Kinerja Pengiriman' : 'Delivery Performance',
                value: '97.4% OTIF',
                caption: isId
                    ? 'Bukti Serah Terima Digital & GPS'
                    : 'Digital POD & GPS Verification',
                icon: Icons.local_shipping_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalCommandPreview(
    BuildContext context,
    AppUiController controller,
    bool isId,
    bool animateAmbient,
  ) {
    final reducedMotion = controller.effectiveReducedMotion(context);
    final tabs = isId
        ? const ['Kecamatan', 'Armada', 'Auto-Jurnal']
        : const ['Districts', 'Fleet', 'Auto-Ledger'];

    return SubIslandTile(
      backgroundColor: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isId
                      ? 'Pratinjau Digital Live'
                      : 'Live Digital Command Preview',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: LightIslandColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              HighTechLivePulse(
                animate: animateAmbient,
                color: LightIslandColors.success,
                label: 'LIVE SYNC',
              ),
            ],
          ),
          const SizedBox(height: 12),
          // High-contrast equal-width segmented control (scroll-safe at large text scale)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: LightIslandColors.subIslandElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: LightIslandColors.border),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                final useEqualWidth =
                    constraints.maxWidth >= 280 && textScale <= 1.25;
                if (useEqualWidth) {
                  return Row(
                    children: [
                      for (int i = 0; i < tabs.length; i++) ...[
                        Expanded(
                          child: _PreviewSegmentButton(
                            label: tabs[i],
                            selected: _previewTabIndex == i,
                            onTap: () => setState(() => _previewTabIndex = i),
                          ),
                        ),
                        if (i < tabs.length - 1) const SizedBox(width: 4),
                      ],
                    ],
                  );
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0; i < tabs.length; i++) ...[
                        _PreviewSegmentButton(
                          label: tabs[i],
                          selected: _previewTabIndex == i,
                          onTap: () => setState(() => _previewTabIndex = i),
                        ),
                        if (i < tabs.length - 1) const SizedBox(width: 4),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: reducedMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: switch (_previewTabIndex) {
              0 => Column(
                key: const ValueKey('preview_districts'),
                children: [
                  for (final row in const [
                    ('Banda Sakti', 0.94, '94% Target'),
                    ('Muara Dua', 0.86, '86% Target'),
                    ('Muara Satu', 0.78, '78% Target'),
                    ('Blang Mangat', 0.72, '72% Target'),
                  ]) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          row.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: LightIslandColors.textPrimary,
                          ),
                        ),
                        Text(
                          row.$3,
                          style: LightIslandTheme.tabularNumeric(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: LightIslandColors.brandCrimson,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: row.$2,
                        minHeight: 7.5,
                        backgroundColor: LightIslandColors.subIslandElevated,
                        color: LightIslandColors.brandCrimson,
                      ),
                    ),
                    const SizedBox(height: 11),
                  ],
                ],
              ),
              1 => Column(
                key: const ValueKey('preview_fleet'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusPill(
                    label: isId
                        ? 'Armada BL-8821-HS • Aktif'
                        : 'Fleet BL-8821-HS • Active',
                    tone: StatusTone.info,
                    icon: Icons.local_shipping_rounded,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isId
                        ? 'Rute: Gudang Banda Sakti → Pasar Cunda → Muara Dua'
                        : 'Route: Banda Sakti Hub → Cunda Market → Muara Dua',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isId
                        ? 'Muatan: 24 Bal (Batch Cukai 2026-B1) • POD Digital & GPS siap.'
                        : 'Cargo: 24 Bales (Excise 2026-B1) • Digital POD & GPS ready.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              _ => Column(
                key: const ValueKey('preview_ledger'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusPill(
                    label: isId
                        ? 'Buku Besar Seimbang 100%'
                        : '100% Balanced Ledger',
                    tone: StatusTone.success,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Debet: Kas / Bank BSI   Rp 57.600.000',
                    style: LightIslandTheme.tabularNumeric(fontSize: 12.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kredit: Piutang Outlet  Rp 57.600.000',
                    style: LightIslandTheme.tabularNumeric(
                      fontSize: 12.5,
                      color: LightIslandColors.success,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isId
                        ? 'Terrekonsiliasi otomatis dengan Faktur DO-LSM-2602.'
                        : 'Auto-reconciled with Delivery Order DO-LSM-2602.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final milestones = isId
        ? const [
            (
              'Tahap I • Akar Warisan & Racikan Khas',
              'Pondasi Kualitas Tembakau Nusantara',
              'Berangkat dari dedikasi peracikan tembakau dan cengkeh pilihan berkarakter mantap, Rokok HS membangun identitas produk yang konsisten dari sisi aroma, kepadatan linting, dan standar mutu kemasan.',
              Icons.eco_rounded,
              StatusTone.info,
            ),
            (
              'Tahap II • Penetrasi Pasar Aceh & Lhokseumawe',
              'Ekspansi Jaringan Agen & Grosir Pesisir Timur',
              'Memperkuat kehadiran di Kota Lhokseumawe—sebagai simpul perdagangan strategis antara Aceh Utara, Bireuen, dan Aceh Timur—melalui kemitraan toko kelontong, agen resmi, dan armada sales kanvas.',
              Icons.store_mall_directory_rounded,
              StatusTone.success,
            ),
            (
              'Tahap III • Standarisasi Logistik & Pita Cukai',
              'Tata Kelola Gudang FEFO & Kepatuhan BKC HT',
              'Mengadopsi pencatatan batch pita cukai terstruktur, pemisahan stok gudang induk dengan stok mobil kanvas, serta bukti serah terima digital (POD) untuk menjamin keaslian dan ketepatan rute.',
              Icons.local_shipping_rounded,
              StatusTone.warning,
            ),
            (
              'Tahap IV • Transformasi Ekosistem Digital (2026)',
              'Satu Platform Distribusi, Keuangan & Logistik',
              'Menyatukan operasional lapangan Lhokseumawe dengan pembukuan akuntansi berimbang, rekonsiliasi Bank Syariah Indonesia & Bank Aceh Syariah, serta pemantauan armada real-time.',
              Icons.hub_rounded,
              StatusTone.info,
            ),
          ]
        : const [
            (
              'Phase I • Craft Heritage & Signature Blend',
              'Foundation of Selected Tobacco Quality',
              'Built on dedicated blending of selected tobacco and cloves, Rokok HS established a consistent identity in aroma, craftsmanship, and packaging quality.',
              Icons.eco_rounded,
              StatusTone.info,
            ),
            (
              'Phase II • Aceh & Lhokseumawe Expansion',
              'Strategic East-Coast Distribution Hub',
              'Strengthened presence across Lhokseumawe—bridging North Aceh, Bireuen, and East Aceh—through authorized wholesalers, retail outlets, and canvas sales fleets.',
              Icons.store_mall_directory_rounded,
              StatusTone.success,
            ),
            (
              'Phase III • Logistics & Excise Standardization',
              'FEFO Warehouse & Regulatory Compliance',
              'Adopted batch-level excise tracking, separation of main warehouse vs. van stock, and digital Proof of Delivery (POD) for route accountability.',
              Icons.local_shipping_rounded,
              StatusTone.warning,
            ),
            (
              'Phase IV • Digital Ecosystem Transformation (2026)',
              'Unified Distribution, Finance & Logistics',
              'Connected Lhokseumawe field operations directly with balanced accounting, BSI & Bank Aceh Syariah reconciliation, and real-time fleet visibility.',
              Icons.hub_rounded,
              StatusTone.info,
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId ? 'Sejarah & Rekam Jejak' : 'Brand Heritage & History',
                tone: StatusTone.info,
                icon: Icons.history_edu_rounded,
              ),
              const SizedBox(height: 10),
              Text(
                isId
                    ? 'Perjalanan & Evolusi Rokok HS di Provinsi Aceh'
                    : 'Journey & Evolution of Rokok HS in Aceh Province',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                isId
                    ? 'Dari tradisi racikan berkualitas hingga jaringan distribusi digital berbasis teknologi di Kota Lhokseumawe.'
                    : 'From heritage craftsmanship to a technology-driven integrated distribution network in Lhokseumawe.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ResponsiveIslandGrid(
          maxColumns: 2,
          children: [
            for (final m in milestones)
              LightIslandCard(
                highContrast: controller.highContrastBorders,
                interactiveHover: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusPill(label: m.$1, tone: m.$5, icon: m.$4),
                    const SizedBox(height: 12),
                    Text(m.$2, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(m.$3, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildVisionMissionSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    return ResponsiveIslandGrid(
      maxColumns: 3,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          interactiveHover: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusPill(
                label: 'Visi',
                tone: StatusTone.info,
                icon: Icons.visibility_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                isId
                    ? 'Distributor Terpercaya & Terintegrasi di Aceh'
                    : 'Trusted Integrated Distributor in Aceh',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                isId
                    ? 'Menjadi poros distribusi dan tata kelola keuangan produk Rokok HS yang paling andal, transparan, dan adaptif di Kota Lhokseumawe serta wilayah Aceh sekitarnya.'
                    : 'To become the most reliable, transparent, and adaptive distribution and financial governance hub for Rokok HS in Lhokseumawe and surrounding Aceh regions.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          interactiveHover: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId ? 'Misi Operasional' : 'Operational Mission',
                tone: StatusTone.success,
                icon: Icons.flag_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                isId
                    ? 'Ketepatan Rute, Stok & Pembukuan'
                    : 'Route, Inventory & Ledger Precision',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                isId
                    ? 'Menjamin ketersediaan produk resmi berpita cukai, memberdayakan agen/outlet lokal dengan syarat kemitraan yang sehat, dan menjaga akurasi arus kas real-time.'
                    : 'Guarantee excise-compliant availability, empower local outlets with healthy credit terms, and maintain real-time cash flow accuracy.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          interactiveHover: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId ? 'Nilai Tata Kelola' : 'Governance Values',
                tone: StatusTone.warning,
                icon: Icons.shield_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                isId
                    ? 'Kepatuhan, Aksesibilitas & Keamanan'
                    : 'Compliance, Accessibility & Security',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                isId
                    ? 'Mematuhi regulasi cukai Indonesia, mendukung sistem perbankan syariah Aceh, serta menghadirkan antarmuka inklusif bagi seluruh tim kantor hingga kurir lapangan.'
                    : 'Comply with Indonesian excise laws, support Aceh Sharia banking workflows, and deliver inclusive UX from head office to field couriers.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsAndCoverageSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final products = const [
      (
        'HS Filter Bold 16',
        'Full Flavor • 16 Batang/Bungkus',
        '10 Slop/Bal • 4 Bal/Karton',
        'Pita Cukai Resmi 2026',
      ),
      (
        'HS Kretek Klasik 12',
        'Sigaret Kretek Tangan • 12 Batang/Bungkus',
        '20 Slop/Bal • 4 Bal/Karton',
        'Pita Cukai Resmi 2026',
      ),
      (
        'HS Mild Light 16',
        'Low Tar Smooth Blend • 16 Batang/Bungkus',
        '10 Slop/Bal • 4 Bal/Karton',
        'Pita Cukai Resmi 2026',
      ),
    ];

    return LightIslandCard(
      highContrast: controller.highContrastBorders,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? 'Etalase Varian Resmi & Jaringan Lhokseumawe'
                        : 'Official Product Showcase & Lhokseumawe Network',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isId
                        ? 'Informasi produk khusus mitra & konsumen dewasa berusia 21+ tahun.'
                        : 'Product information restricted to business partners and adults aged 21+.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    controller.setAgeVerified(!controller.ageVerified),
                icon: Icon(
                  controller.ageVerified
                      ? Icons.verified_user_rounded
                      : Icons.lock_rounded,
                ),
                label: Text(
                  controller.ageVerified
                      ? (isId
                          ? 'Status Usia: 21+ Terverifikasi'
                          : 'Age Status: 21+ Verified')
                      : (isId ? 'Buka Verifikasi 21+' : 'Verify 21+ Age'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!controller.ageVerified)
            SubIslandTile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId
                        ? 'Konten Varian Produk Dikunci (Gerbang Usia 21+)'
                        : 'Product Catalog Locked (21+ Age Gate)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isId
                        ? 'Klik tombol konfirmasi di bawah untuk menyatakan Anda berusia 21 tahun ke atas dan berwenang melihat katalog resmi Rokok HS.'
                        : 'Confirm below that you are aged 21 or older to inspect the official Rokok HS catalog.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => controller.setAgeVerified(true),
                    child: Text(
                      isId ? 'Konfirmasi Usia 21+ Tahun' : 'Confirm Age 21+',
                    ),
                  ),
                ],
              ),
            )
          else
            ResponsiveIslandGrid(
              maxColumns: 3,
              children: [
                for (final p in products)
                  LightIslandCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: LightIslandMetrics.subIslandRadius,
                    highContrast: controller.highContrastBorders,
                    interactiveHover: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const HsBrandLogo(size: 34, borderRadius: 9),
                            const SizedBox(width: 10),
                            Expanded(
                              child: StatusPill(
                                label: p.$4,
                                tone: StatusTone.success,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(p.$1, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(p.$2, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          p.$3,
                          style: LightIslandTheme.tabularNumeric(
                            fontSize: 12.5,
                            color: LightIslandColors.brandCrimson,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          SubIslandTile(
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  isId
                      ? 'Koridor Distribusi Aktif:'
                      : 'Active Distribution Corridors:',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final zone in const [
                  'Kec. Banda Sakti',
                  'Kec. Muara Dua',
                  'Kec. Muara Satu',
                  'Kec. Blang Mangat',
                  'Aceh Utara • Bireuen • Aceh Timur',
                ])
                  Chip(label: Text(zone)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqAndContactSection(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final faqs = isId
        ? const [
            (
              'Bagaimana cara mendaftar sebagai Agen atau Toko Mitra di Lhokseumawe?',
              'Klik tombol Daftar di pojok atas atau Hero section, pilih peran Mitra Agen / Grosir / Ritel, isi data usaha serta kecamatan Anda di Kota Lhokseumawe. Tim verifikasi akan mengaktifkan batas kredit dan jadwal kunjungan sales kanvas.'
            ),
            (
              'Apakah sistem keuangan mendukung transaksi Bank Syariah di Aceh?',
              'Ya. Modul Keuangan mendukung pencatatan dan rekonsiliasi rekening operasional Bank Syariah Indonesia (BSI), Bank Aceh Syariah, QRIS, serta setoran tunai sales kanvas dengan jurnal akuntansi berimbang.'
            ),
            (
              'Bagaimana jika kurir atau sales berada di area sinyal lemah?',
              'Aplikasi memiliki mode ketahanan offline untuk menyimpan draf Sales Order maupun Proof of Delivery (POD) sementara di perangkat dan menyinkronkannya otomatis saat sinyal kembali stabil.'
            ),
            (
              'Bagaimana transparansi pelacakan pengiriman dan faktur bagi mitra?',
              'Setiap pengiriman dilengkapi Surat Jalan digital, bukti serah terima (POD) dengan koordinat waktu nyata, serta riwayat faktur dan saldo kredit yang dapat dipantau langsung.'
            ),
          ]
        : const [
            (
              'How do I register as an Authorized Agent or Outlet in Lhokseumawe?',
              'Click Register in the top navigation bar or Hero section, choose Partner role, and provide your store name and Lhokseumawe district. Our team will activate credit limits and canvas visit schedules.'
            ),
            (
              'Does the finance module support Sharia banking in Aceh?',
              'Yes. The Finance module supports Bank Syariah Indonesia (BSI), Bank Aceh Syariah, QRIS, and canvas cash deposit reconciliation with double-entry ledger balancing.'
            ),
            (
              'What happens in low-connectivity rural areas?',
              'The system queues Sales Orders and Proof of Delivery locally and automatically synchronizes using idempotency keys once connectivity resumes.'
            ),
            (
              'How is delivery and invoice transparency ensured for partners?',
              'Every shipment includes a digital Delivery Order, real-time Proof of Delivery (POD), and transparent invoice/credit balance tracking.'
            ),
          ];

    return ResponsiveIslandGrid(
      maxColumns: 2,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isId
                    ? 'Pertanyaan Umum (FAQ)'
                    : 'Frequently Asked Questions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              for (final item in faqs)
                Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 12),
                    title: Text(
                      item.$1,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.$2,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          interactiveHover: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusPill(
                label: isId
                    ? 'Kantor & Gudang Distribusi'
                    : 'Distribution Office & Warehouse',
                tone: StatusTone.info,
                icon: Icons.business_rounded,
              ),
              const SizedBox(height: 12),
              Text(
                'Cabang Resmi Rokok HS Kota Lhokseumawe',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              const _ContactRow(
                icon: Icons.location_city_rounded,
                text:
                    'Jl. Merdeka Timur, Kec. Banda Sakti, Kota Lhokseumawe, Provinsi Aceh 24351',
              ),
              const SizedBox(height: 8),
              _ContactRow(
                icon: Icons.schedule_rounded,
                text: isId
                    ? 'Operasional: Senin–Sabtu, 08:00 – 17:00 WIB (Asia/Jakarta)'
                    : 'Hours: Mon–Sat, 08:00 – 17:00 WIB (Asia/Jakarta)',
              ),
              const SizedBox(height: 8),
              const _ContactRow(
                icon: Icons.email_rounded,
                text: 'distribusi@rokokhs-lhokseumawe.id',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => controller.openAuth(AuthViewMode.register),
                    icon: const Icon(Icons.handshake_rounded),
                    label: Text(
                      isId
                          ? 'Ajukan Kemitraan Sekarang'
                          : 'Apply for Partnership',
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.openAuth(AuthViewMode.login),
                    icon: const Icon(Icons.login_rounded),
                    label: Text(
                      isId ? 'Masuk Portal Staf' : 'Staff Portal Login',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooterIsland(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    return LightIslandCard(
      highContrast: controller.highContrastBorders,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '© 2026 Rokok HS Provinsi Aceh • Kota Lhokseumawe. ${isId ? 'Seluruh hak dilindungi.' : 'All rights reserved.'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: LightIslandColors.textSecondary,
            ),
          ),
          Text(
            isId
                ? 'Distribusi • Logistik • Keuangan Terpadu'
                : 'Integrated Distribution • Logistics • Finance',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: LightIslandColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSegmentButton extends StatelessWidget {
  const _PreviewSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          hoverColor: LightIslandColors.brandCrimson.withValues(alpha: 0.05),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(
              minHeight: LightIslandMetrics.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? LightIslandColors.brandCrimson.withValues(alpha: 0.35)
                    : Colors.transparent,
              ),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0x140F172A),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: LightIslandColors.brandCrimson,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: selected
                          ? LightIslandColors.brandCrimson
                          : LightIslandColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroAssuranceChip extends StatelessWidget {
  const _HeroAssuranceChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: LightIslandColors.brandCrimson),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: LightIslandColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _MetricSubTile extends StatelessWidget {
  const _MetricSubTile({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SubIslandTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: LightIslandColors.brandCrimson),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: LightIslandColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 12,
              color: LightIslandColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: LightIslandColors.brandCrimson),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _TopSectionNavButton extends StatelessWidget {
  const _TopSectionNavButton({
    required this.label,
    required this.isActive,
    required this.onPressed,
  });

  final String label;
  final bool isActive;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isActive
            ? LightIslandColors.brandCrimson
            : LightIslandColors.textSecondary,
        backgroundColor: isActive
            ? LightIslandColors.brandCrimsonSoft
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
    );
  }
}

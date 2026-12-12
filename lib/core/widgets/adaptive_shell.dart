import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../responsive/responsive_layout.dart';
import '../state/app_ui_controller.dart';
import 'dynamic_island_bar.dart';
import 'light_island_card.dart';
import 'liquid_glass_kit.dart';

class _ToggleCommandIntent extends Intent {
  const _ToggleCommandIntent();
}

class _CloseOverlayIntent extends Intent {
  const _CloseOverlayIntent();
}

/// Adaptive Light Island application shell supporting all 4 device breakpoints
/// with floating Dynamic Island bar and accessible keyboard shortcuts.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    super.key,
    required this.controller,
    required this.body,
  });

  final AppUiController controller;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final bp = ResponsiveLayout.of(context);
    final strings = controller.strings;

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            const _ToggleCommandIntent(),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            const _ToggleCommandIntent(),
        const SingleActivator(LogicalKeyboardKey.escape):
            const _CloseOverlayIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _ToggleCommandIntent: CallbackAction<_ToggleCommandIntent>(
            onInvoke: (_) {
              controller.toggleCommandDrawer();
              return null;
            },
          ),
          _CloseOverlayIntent: CallbackAction<_CloseOverlayIntent>(
            onInvoke: (_) {
              controller.closeCommandDrawer();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(),
            child: Scaffold(
              backgroundColor: LightIslandColors.canvas,
              body: LiquidGlassBackground(
                animateAmbient: controller.ambientAnimationsEnabled &&
                    !controller.effectiveReducedMotion(context),
                child: SafeArea(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (bp == DeviceBreakpoint.medium)
                        _buildTabletRail(context, strings),
                      if (bp == DeviceBreakpoint.expanded ||
                          bp == DeviceBreakpoint.wide)
                        _buildDesktopSidebar(context, strings),
                      Expanded(
                        child: Stack(
                          children: [
                            // Scrollable content area positioned cleanly below
                            // the compact Dynamic Island so scrolled controls
                            // are never obscured underneath it.
                            Positioned.fill(
                              top: bp == DeviceBreakpoint.compact ? 76 : 82,
                              child: SingleChildScrollView(
                                padding: ResponsiveLayout.pagePadding(bp).copyWith(
                                  top: 10,
                                  bottom: bp == DeviceBreakpoint.compact ? 24 : 32,
                                ),
                                child: CenteredConstrainedContainer(child: body),
                              ),
                            ),
                            // Floating Dynamic Island capsule
                            Positioned(
                              top: bp == DeviceBreakpoint.compact ? 10 : 14,
                              left: bp == DeviceBreakpoint.compact ? 12 : 24,
                              right: bp == DeviceBreakpoint.compact ? 12 : 24,
                              child: DynamicIslandBar(controller: controller),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: bp == DeviceBreakpoint.compact
                  ? _buildMobileBottomIsland(context, strings)
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopSidebar(BuildContext context, AppStrings strings) {
    final borderColor = controller.highContrastBorders
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.border;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 0, 16),
      child: SizedBox(
        width: 264,
        child: LightIslandCard(
          padding: const EdgeInsets.all(16),
          highContrast: controller.highContrastBorders,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Branding Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: LightIslandColors.brandCrimson,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'HS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rokok HS Aceh',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: LightIslandColors.textPrimary,
                          ),
                        ),
                        Text(
                          strings.brandRegionSubtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: LightIslandColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: borderColor),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: [
                    for (final module in AppModule.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _SidebarNavItem(
                          icon: strings.moduleIcon(module),
                          label: strings.moduleTitle(module),
                          selected: controller.activeModule == module,
                          onTap: () => controller.selectModule(module),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SubIslandTile(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.currentUser != null) ...[
                      Text(
                        controller.currentUser!.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: LightIslandColors.textPrimary,
                        ),
                      ),
                      Text(
                        controller.currentUser!.roleTitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: LightIslandColors.brandCrimson,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    StatusPill(
                      label: strings.isId
                          ? 'Cabang Kota Lhokseumawe'
                          : 'Lhokseumawe Branch',
                      tone: StatusTone.info,
                      icon: Icons.location_city_rounded,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => controller.showPublicLanding(true),
                      icon: const Icon(Icons.public_rounded, size: 16),
                      label: Text(strings.backToLanding),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: controller.logout,
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: Text(strings.logoutLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabletRail(BuildContext context, AppStrings strings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 0, 14),
      child: LightIslandCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        highContrast: controller.highContrastBorders,
        child: NavigationRail(
          backgroundColor: Colors.transparent,
          selectedIndex: controller.activeModule.index,
          onDestinationSelected: (idx) =>
              controller.selectModule(AppModule.values[idx]),
          labelType: NavigationRailLabelType.all,
          indicatorColor: LightIslandColors.brandCrimsonSoft,
          selectedIconTheme: const IconThemeData(
            color: LightIslandColors.brandCrimson,
          ),
          selectedLabelTextStyle: const TextStyle(
            color: LightIslandColors.brandCrimson,
            fontWeight: FontWeight.w700,
            fontSize: 11.5,
          ),
          unselectedLabelTextStyle: const TextStyle(
            color: LightIslandColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 11.5,
          ),
          destinations: [
            for (final module in AppModule.values)
              NavigationRailDestination(
                icon: Icon(strings.moduleIcon(module)),
                label: Text(strings.moduleShort(module)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileBottomIsland(BuildContext context, AppStrings strings) {
    final borderColor = controller.highContrastBorders
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.border;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        decoration: BoxDecoration(
          color: LightIslandColors.islandSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: borderColor,
            width: controller.highContrastBorders ? 1.5 : 1.0,
          ),
          boxShadow: const [
            BoxShadow(
              color: LightIslandColors.ambientShadow,
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: NavigationBar(
              height: 70,
              backgroundColor: LightIslandColors.glassFillTop,
              indicatorColor: LightIslandColors.brandCrimsonSoft,
              selectedIndex: controller.activeModule.index,
              onDestinationSelected: (idx) =>
                  controller.selectModule(AppModule.values[idx]),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final module in AppModule.values)
                  NavigationDestination(
                    icon: Icon(
                      strings.moduleIcon(module),
                      color: LightIslandColors.textSecondary,
                    ),
                    selectedIcon: Icon(
                      strings.moduleIcon(module),
                      color: LightIslandColors.brandCrimson,
                    ),
                    label: strings.moduleShort(module),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: LightIslandMetrics.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? LightIslandColors.brandCrimsonSoft
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? LightIslandColors.brandCrimson
                    : LightIslandColors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected
                        ? LightIslandColors.brandCrimson
                        : LightIslandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

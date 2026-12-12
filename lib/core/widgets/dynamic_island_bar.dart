import 'dart:ui';
import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../responsive/responsive_layout.dart';
import '../state/app_ui_controller.dart';
import 'light_island_card.dart';

/// Top floating Dynamic Island bar implementing 4 morphing states:
/// 1. Compact / Idle
/// 2. Live Logistics / Finance Activity
/// 3. Expanded Command & Quick Switcher Drawer
/// 4. Non-blocking Feedback Toast
///
/// Strictly Light Island themed, WCAG 2.2 liveRegion-enabled, and respects
/// reduced-motion settings.
class DynamicIslandBar extends StatefulWidget {
  const DynamicIslandBar({
    super.key,
    required this.controller,
  });

  final AppUiController controller;

  @override
  State<DynamicIslandBar> createState() => _DynamicIslandBarState();
}

class _DynamicIslandBarState extends State<DynamicIslandBar> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final strings = controller.strings;
    final bp = ResponsiveLayout.of(context);
    final reducedMotion = controller.effectiveReducedMotion(context);
    final duration = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 280);
    final mode = controller.islandMode;
    final isExpanded = mode == DynamicIslandMode.expandedCommand;

    final maxWidth = switch (bp) {
      DeviceBreakpoint.compact => double.infinity,
      DeviceBreakpoint.medium => isExpanded ? 660.0 : 580.0,
      DeviceBreakpoint.expanded => isExpanded ? 760.0 : 680.0,
      DeviceBreakpoint.wide => isExpanded ? 820.0 : 720.0,
    };

    final borderColor = controller.highContrastBorders
        ? LightIslandColors.borderHighContrast
        : LightIslandColors.dynamicIslandBorder;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Semantics(
          container: true,
          liveRegion: true,
          label: _buildLiveAnnouncement(controller, strings),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isExpanded ? 28 : 999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F0F172A),
                  blurRadius: 32,
                  offset: Offset(0, 12),
                  spreadRadius: -6,
                ),
                BoxShadow(
                  color: Color(0xAAFFFFFF),
                  blurRadius: 1,
                  offset: Offset(0, -1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(isExpanded ? 28 : 999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(isExpanded ? 28 : 999),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xEBFFFFFF),
                        Color(0xCCF8FAFC),
                      ],
                    ),
                    border: Border.all(
                      color: mode == DynamicIslandMode.feedbackToast &&
                              controller.feedbackIsWarning
                          ? LightIslandColors.warning
                          : borderColor,
                      width: controller.highContrastBorders ? 1.5 : 1.15,
                    ),
                  ),
                  child: AnimatedSize(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: bp == DeviceBreakpoint.compact ? 12 : 16,
                        vertical: isExpanded ? 16 : 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTopCapsuleRow(context, controller, strings, bp),
                          if (isExpanded) ...[
                            const SizedBox(height: 14),
                            const Divider(),
                            const SizedBox(height: 12),
                            _buildCommandDrawer(context, controller, strings),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _buildLiveAnnouncement(
    AppUiController controller,
    AppStrings strings,
  ) {
    return switch (controller.islandMode) {
      DynamicIslandMode.feedbackToast => controller.feedbackText,
      DynamicIslandMode.liveActivity =>
        'Rokok HS Lhokseumawe: ${controller.liveActivityText}',
      DynamicIslandMode.expandedCommand => strings.searchPlaceholder,
      DynamicIslandMode.compactIdle => strings.appTitle,
    };
  }

  Widget _buildTopCapsuleRow(
    BuildContext context,
    AppUiController controller,
    AppStrings strings,
    DeviceBreakpoint bp,
  ) {
    final mode = controller.islandMode;
    final isCompactScreen = bp == DeviceBreakpoint.compact;

    return Row(
      children: [
        // Brand Crest Pill
        Semantics(
          button: true,
          label: 'Rokok HS Lhokseumawe Navigasi Cepat',
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: controller.toggleCommandDrawer,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: LightIslandMetrics.minTouchTarget,
                minHeight: LightIslandMetrics.minTouchTarget,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: LightIslandColors.brandCrimson,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'HS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  if (!isCompactScreen) ...[
                    const SizedBox(width: 10),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rokok HS',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: LightIslandColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Lhokseumawe',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                            color: LightIslandColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Center Dynamic Context Area
        Expanded(
          child: _buildCenterStateWidget(controller, strings, mode),
        ),
        const SizedBox(width: 8),
        // Action / Command Trigger (>= 48dp touch target + WCAG semantic label)
        if (isCompactScreen)
          IconButton.filledTonal(
            tooltip: strings.quickCommandHint,
            onPressed: controller.toggleCommandDrawer,
            style: IconButton.styleFrom(
              backgroundColor: LightIslandColors.subIslandSurface,
              foregroundColor: LightIslandColors.brandCrimson,
              minimumSize: const Size(48, 48),
            ),
            icon: Icon(
              mode == DynamicIslandMode.expandedCommand
                  ? Icons.close_rounded
                  : Icons.bolt_rounded,
              size: 20,
            ),
          )
        else
          Tooltip(
            message: strings.quickCommandHint,
            child: FilledButton.tonalIcon(
              onPressed: controller.toggleCommandDrawer,
              style: FilledButton.styleFrom(
                backgroundColor: LightIslandColors.subIslandSurface,
                foregroundColor: LightIslandColors.textPrimary,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              icon: Icon(
                mode == DynamicIslandMode.expandedCommand
                    ? Icons.close_rounded
                    : Icons.bolt_rounded,
                size: 18,
                color: LightIslandColors.brandCrimson,
              ),
              label: Text(
                mode == DynamicIslandMode.expandedCommand
                    ? (strings.isId ? 'Tutup' : 'Close')
                    : 'Ctrl+K',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCenterStateWidget(
    AppUiController controller,
    AppStrings strings,
    DynamicIslandMode mode,
  ) {
    return switch (mode) {
      DynamicIslandMode.feedbackToast => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: controller.feedbackIsWarning
              ? LightIslandColors.warningSoft
              : LightIslandColors.successSoft,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Icon(
              controller.feedbackIsWarning
                  ? Icons.cloud_off_rounded
                  : Icons.check_circle_rounded,
              size: 16,
              color: controller.feedbackIsWarning
                  ? LightIslandColors.warning
                  : LightIslandColors.success,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                controller.feedbackText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: controller.feedbackIsWarning
                      ? LightIslandColors.warning
                      : LightIslandColors.success,
                ),
              ),
            ),
          ],
        ),
      ),
      DynamicIslandMode.liveActivity => InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: controller.toggleCommandDrawer,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: LightIslandMetrics.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: controller.offlineSimulation
                ? LightIslandColors.warningSoft
                : LightIslandColors.subIslandSurface,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Icon(
                controller.offlineSimulation
                    ? Icons.cloud_queue_rounded
                    : Icons.local_shipping_rounded,
                size: 16,
                color: controller.offlineSimulation
                    ? LightIslandColors.warning
                    : LightIslandColors.info,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.liveActivityText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: LightIslandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      DynamicIslandMode.expandedCommand => Text(
        strings.isId
            ? 'Navigasi & Aksi Cepat'
            : 'Quick Navigation & Actions',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: LightIslandColors.textPrimary,
        ),
      ),
      DynamicIslandMode.compactIdle => Row(
        children: [
          StatusPill(
            label: controller.offlineSimulation
                ? strings.offlineQueueStatus
                : strings.onlineStatus,
            tone: controller.offlineSimulation
                ? StatusTone.warning
                : StatusTone.success,
          ),
        ],
      ),
    };
  }

  Widget _buildCommandDrawer(
    BuildContext context,
    AppUiController controller,
    AppStrings strings,
  ) {
    final filteredModules = AppModule.values.where((m) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return strings.moduleTitle(m).toLowerCase().contains(q) ||
          strings.moduleShort(m).toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: strings.searchPlaceholder,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    tooltip: strings.isId ? 'Bersihkan pencarian' : 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.clear_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final module in filteredModules)
              ActionChip(
                avatar: Icon(
                  strings.moduleIcon(module),
                  size: 18,
                  color: controller.activeModule == module
                      ? LightIslandColors.brandCrimson
                      : LightIslandColors.textSecondary,
                ),
                backgroundColor: controller.activeModule == module
                    ? LightIslandColors.brandCrimsonSoft
                    : LightIslandColors.subIslandSurface,
                label: Text(strings.moduleTitle(module)),
                onPressed: () => controller.selectModule(module),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SubIslandTile(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                strings.isId
                    ? 'Kontrol Koneksi & Tampilan:'
                    : 'Connection & View Controls:',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: LightIslandColors.textSecondary,
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.setIslandCompactIdle();
                    },
                    icon: const Icon(Icons.minimize_rounded, size: 16),
                    label: Text(strings.isId ? 'Ringkas' : 'Compact'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.setOfflineSimulation(
                        !controller.offlineSimulation,
                      );
                    },
                    icon: Icon(
                      controller.offlineSimulation
                          ? Icons.cloud_done_rounded
                          : Icons.cloud_off_rounded,
                      size: 16,
                    ),
                    label: Text(
                      controller.offlineSimulation
                          ? (strings.isId ? 'Sinkronkan Data' : 'Restore Sync')
                          : (strings.isId ? 'Mode Offline' : 'Offline Mode'),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => controller.showPublicLanding(true),
                    icon: const Icon(Icons.public_rounded, size: 16),
                    label: Text(strings.backToLanding),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.logout,
                    icon: const Icon(Icons.logout_rounded, size: 16),
                    label: Text(strings.logoutLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

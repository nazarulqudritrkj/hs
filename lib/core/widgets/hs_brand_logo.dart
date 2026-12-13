import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';

/// Asset paths for the official Rokok HS branding graphics.
const String kHsBrandImageAsset = 'lib/images/hs berani beda.jpg';
const String kHsLogoIconAsset = 'lib/images/hs_logo_icon.png';

/// Compact icon logo displaying the cropped 3D HS emblem ([kHsLogoIconAsset])
/// with bounded memory decoding (`cacheWidth`/`cacheHeight`).
class HsBrandLogo extends StatelessWidget {
  const HsBrandLogo({
    super.key,
    this.size = 36,
    this.borderRadius = 10,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final decodePx = (size * 2.5).round().clamp(64, 192);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: LightIslandColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          kHsLogoIconAsset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: decodePx,
          cacheHeight: decodePx,
          filterQuality: FilterQuality.medium,
          semanticLabel: 'Logo Rokok HS',
          errorBuilder: (context, _, _) => DecoratedBox(
            decoration: const BoxDecoration(
              color: LightIslandColors.brandCrimson,
            ),
            child: Center(
              child: Text(
                'HS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: size * 0.34,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Enterprise hero showcase card displaying the full uncropped
/// "HS BERANI KITA BEDA" artwork alongside balanced brand identity details.
class HsHeroBrandArtwork extends StatelessWidget {
  const HsHeroBrandArtwork({
    super.key,
    this.height = 172,
    this.isId = true,
  });

  final double height;
  final bool isId;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Rokok HS Berani Kita Beda — Kota Lhokseumawe, Aceh',
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LightIslandColors.border),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xFFFAFBFD),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactCard = constraints.maxWidth < 300;
            final emblemSize = compactCard
                ? 112.0
                : (height * 0.68).clamp(104.0, 126.0);

            final emblemWell = Container(
              width: emblemSize,
              height: emblemSize,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LightIslandColors.border),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Image.asset(
                kHsBrandImageAsset,
                fit: BoxFit.contain,
                cacheWidth: 420,
                cacheHeight: 420,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, _, _) => const Center(
                  child: Text(
                    'HS\nBERANI KITA BEDA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      color: LightIslandColors.brandCrimson,
                    ),
                  ),
                ),
              ),
            );

            final identityColumn = Column(
              crossAxisAlignment: compactCard
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LightIslandColors.brandCrimsonSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'ACEH • LHOKSEUMAWE 21+',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: LightIslandColors.brandCrimson,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rokok HS • Berani Kita Beda',
                  textAlign: compactCard ? TextAlign.center : TextAlign.start,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: LightIslandColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isId
                      ? 'Portal Resmi Distribusi, Gudang FEFO & Keuangan Terpadu.'
                      : 'Official Distribution, FEFO Warehouse & Finance Portal.',
                  textAlign: compactCard ? TextAlign.center : TextAlign.start,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: LightIslandColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment:
                      compactCard ? WrapAlignment.center : WrapAlignment.start,
                  children: [
                    _BrandStatPill(
                      label: isId ? '4 Kecamatan' : '4 Districts',
                    ),
                    const _BrandStatPill(label: '97.4% OTIF'),
                  ],
                ),
              ],
            );

            if (compactCard) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  emblemWell,
                  const SizedBox(height: 14),
                  identityColumn,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                emblemWell,
                const SizedBox(width: 16),
                Expanded(child: identityColumn),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrandStatPill extends StatelessWidget {
  const _BrandStatPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: LightIslandColors.subIslandSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LightIslandColors.border),
      ),
      child: Text(
        label,
        style: LightIslandTheme.tabularNumeric(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: LightIslandColors.textPrimary,
        ),
      ),
    );
  }
}

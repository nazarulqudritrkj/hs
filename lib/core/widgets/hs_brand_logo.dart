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
            decoration: const BoxDecoration(color: LightIslandColors.brandCrimson),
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

/// Hero showcase card displaying the full "HS BERANI KITA BEDA" artwork
/// with bounded memory decoding (`cacheWidth`/`cacheHeight`).
class HsHeroBrandArtwork extends StatelessWidget {
  const HsHeroBrandArtwork({
    super.key,
    this.height = 172,
  });

  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Rokok HS Berani Kita Beda — Kota Lhokseumawe, Aceh',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LightIslandColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Image.asset(
              kHsBrandImageAsset,
              fit: BoxFit.contain,
              cacheWidth: 560,
              cacheHeight: 560,
              filterQuality: FilterQuality.medium,
              errorBuilder: (context, _, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'HS • BERANI KITA BEDA',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: LightIslandColors.brandCrimson,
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
}

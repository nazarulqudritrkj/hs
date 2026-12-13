import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';

/// Asset path for the official Rokok HS "Berani Kita Beda" artwork.
const String kHsBrandImageAsset = 'lib/images/hs berani beda.jpg';

/// Compact icon logo using the HS emblem from [kHsBrandImageAsset] with
/// `cacheWidth`/`cacheHeight` decoding optimization and crisp crimson fallback.
class HsBrandLogo extends StatelessWidget {
  const HsBrandLogo({
    super.key,
    this.size = 36,
    this.borderRadius = 999,
  });

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final decodePx = (size * 2.5).round().clamp(64, 160);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: LightIslandColors.brandCrimson,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: LightIslandColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Transform.scale(
          scale: 1.55,
          alignment: const Alignment(0.0, -0.22),
          child: Image.asset(
            kHsBrandImageAsset,
            width: size,
            height: size,
            fit: BoxFit.cover,
            alignment: const Alignment(0.0, -0.22),
            cacheWidth: decodePx,
            cacheHeight: decodePx,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Logo Rokok HS',
            errorBuilder: (context, _, _) => Center(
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

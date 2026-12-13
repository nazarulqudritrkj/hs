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

/// Editorial brand spotlight showcase displaying the full uncropped
/// "HS BERANI KITA BEDA" artwork alongside the official brand philosophy.
class HsHeroBrandArtwork extends StatelessWidget {
  const HsHeroBrandArtwork({
    super.key,
    this.height = 190,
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
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: LightIslandColors.border),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Color(0xFFFAFBFD),
            ],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C0F172A),
              blurRadius: 24,
              offset: Offset(0, 10),
              spreadRadius: -8,
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Uncropped, generously padded crest stage
            Container(
              height: height,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: LightIslandColors.border),
              ),
              child: Center(
                child: Image.asset(
                  kHsBrandImageAsset,
                  fit: BoxFit.contain,
                  cacheWidth: 520,
                  cacheHeight: 520,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, _, _) => const Text(
                    'HS • BERANI KITA BEDA',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: LightIslandColors.brandCrimson,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LightIslandColors.brandCrimsonSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'BERANI KITA BEDA',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: LightIslandColors.brandCrimson,
                    ),
                  ),
                ),
                const Text(
                  'Aceh • 21+',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: LightIslandColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isId
                  ? 'Karakter Autentik dalam Setiap Sajian'
                  : 'Authentic Character in Every Blend',
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: LightIslandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Bukan sekadar slogan—melainkan komitmen Rokok HS untuk tampil autentik dalam racikan, konsisten menjaga mutu di setiap kemasan, serta membangun kemitraan usaha yang berintegritas di Kota Lhokseumawe.'
                  : 'More than a tagline—Rokok HS stands for authentic tobacco-clove character, consistent packaging quality, and principled business partnerships across Lhokseumawe.',
              style: const TextStyle(
                fontSize: 13,
                height: 1.55,
                color: LightIslandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

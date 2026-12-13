import 'package:flutter/material.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/light_island_card.dart';

/// Public Branding Portal for Rokok HS Aceh - Kota Lhokseumawe,
/// demonstrating 18+/21+ Age-Gate compliance and an accessible partner form.
class BrandingPortalView extends StatefulWidget {
  const BrandingPortalView({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<BrandingPortalView> createState() => _BrandingPortalViewState();
}

class _BrandingPortalViewState extends State<BrandingPortalView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _selectedDistrict = 'Banda Sakti';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isId = controller.language.name == 'id';
    final bp = ResponsiveLayout.of(context);
    final pad = ResponsiveLayout.pagePadding(bp);

    Widget wrapSliver(Widget content) {
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad.left, 10, pad.right, pad.bottom),
            sliver: SliverToBoxAdapter(
              child: CenteredConstrainedContainer(child: content),
            ),
          ),
        ],
      );
    }

    if (!controller.ageVerified) {
      return wrapSliver(
        LightIslandCard(
        highContrast: controller.highContrastBorders,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusPill(
              label: isId
                  ? 'Verifikasi Usia Regulasi Produk Tembakau (21+)'
                  : 'Tobacco Product Age Verification (21+)',
              tone: StatusTone.warning,
              icon: Icons.verified_user_rounded,
            ),
            const SizedBox(height: 14),
            Text(
              isId
                  ? 'Portal Resmi Branding Rokok HS — Kota Lhokseumawe'
                  : 'Official Rokok HS Branding Portal — Lhokseumawe City',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              isId
                  ? 'Halaman informasi produk & kemitraan distribusi ini khusus untuk mitra bisnis dan konsumen berusia 21 tahun ke atas sesuai regulasi yang berlaku.'
                  : 'This product & distribution partnership portal is intended solely for business partners and adults aged 21 and above.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => controller.setAgeVerified(true),
              icon: const Icon(Icons.check_rounded),
              label: Text(
                isId
                    ? 'Saya Berusia 21+ Tahun — Lanjutkan'
                    : 'I am 21+ Years Old — Continue',
              ),
            ),
          ],
        ),
      ),
      );
    }

    return wrapSliver(
      Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LightIslandCard(
          highContrast: controller.highContrastBorders,
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusPill(
                    label: isId
                        ? 'Distributor Resmi Provinsi Aceh • Lhokseumawe'
                        : 'Official Aceh Distributor • Lhokseumawe',
                    tone: StatusTone.info,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Rokok HS — Heritage & Quality',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isId
                        ? 'Etalase resmi varian HS dan pendaftaran mitra agen/grosir/outlet wilayah Kota Lhokseumawe.'
                        : 'Official HS product showcase and authorized partner registration for Lhokseumawe.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: () => controller.setAgeVerified(false),
                icon: const Icon(Icons.lock_clock_rounded),
                label: Text(isId ? 'Uji Age-Gate 21+' : 'Preview Age-Gate'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ResponsiveIslandGrid(
          maxColumns: 2,
          children: [
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? 'Katalog Varian Resmi HS' : 'Official HS Variants',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  for (final sku in const [
                    ('HS Filter Bold 16', '10 Slop / Bal • Pita Cukai 2026'),
                    ('HS Kretek Klasik 12', '20 Slop / Bal • Pita Cukai 2026'),
                    ('HS Mild Light 16', '10 Slop / Bal • Pita Cukai 2026'),
                  ]) ...[
                    SubIslandTile(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: LightIslandColors.brandCrimsonSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.verified_rounded,
                              color: LightIslandColors.brandCrimson,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sku.$1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  sku.$2,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            LightIslandCard(
              highContrast: controller.highContrastBorders,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isId
                          ? 'Pendaftaran Mitra Outlet Lhokseumawe'
                          : 'Lhokseumawe Partner Registration',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: isId ? 'Nama Toko / Agen' : 'Store / Agent Name',
                        hintText: 'Contoh: UD Karya Pase',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? (isId ? 'Nama toko wajib diisi' : 'Store name required')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: isId ? 'Nomor WhatsApp Aktif' : 'Active WhatsApp',
                        hintText: '0812xxxxxxxx',
                      ),
                      validator: (v) => (v == null || v.trim().length < 9)
                          ? (isId
                              ? 'Masukkan nomor telepon valid'
                              : 'Enter valid phone number')
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedDistrict,
                      decoration: InputDecoration(
                        labelText: isId
                            ? 'Kecamatan di Kota Lhokseumawe'
                            : 'District in Lhokseumawe',
                      ),
                      items: const [
                        'Banda Sakti',
                        'Muara Dua',
                        'Muara Satu',
                        'Blang Mangat',
                      ]
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedDistrict = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          final storeName = _nameCtrl.text.trim();
                          final phone = _phoneCtrl.text.trim();
                          _nameCtrl.clear();
                          _phoneCtrl.clear();
                          await controller.submitPartnerInquiry(
                            storeName: storeName,
                            phone: phone,
                            district: _selectedDistrict,
                          );
                        }
                      },
                      icon: const Icon(Icons.send_rounded),
                      label: Text(
                        isId ? 'Ajukan Kemitraan' : 'Submit Partnership',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
      ),
    );
  }
}

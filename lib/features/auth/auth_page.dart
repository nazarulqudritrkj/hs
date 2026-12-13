import 'package:flutter/material.dart';
import '../../app/l10n/app_strings.dart';
import '../../app/theme/light_island_theme.dart';
import '../../core/responsive/responsive_layout.dart';
import '../../core/state/app_ui_controller.dart';
import '../../core/widgets/hs_brand_logo.dart';
import '../../core/widgets/light_island_card.dart';
import '../../core/widgets/liquid_glass_kit.dart';

/// Responsive & WCAG 2.2 AA+ Login and Registration page in Light Island style.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.controller});

  final AppUiController controller;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  // Login controllers
  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  String _loginRole = 'Manajer Keuangan';
  bool _obscureLoginPassword = true;
  bool _rememberSession = true;

  // Register controllers
  final _regNameCtrl = TextEditingController();
  final _regBusinessCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();
  String _regRole = 'Agen Resmi';
  String _regDistrict = 'Banda Sakti';
  bool _obscureRegPassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms21Plus = false;
  bool _showTermsError = false;

  static const List<(String, String, String)> _quickRoles = [
    ('Owner / Direktur', 'owner@rokokhs-aceh.id', 'Teuku Faisal'),
    ('Manajer Keuangan', 'keuangan@rokokhs-aceh.id', 'Cut Nyak Dhien'),
    ('Admin Gudang', 'gudang@rokokhs-aceh.id', 'Bang Rasyid'),
    ('Sales Kanvas', 'sales.lsm@rokokhs-aceh.id', 'Rahmat Saputra'),
    ('Driver Logistik', 'driver.hs@rokokhs-aceh.id', 'M. Iqbal'),
    ('Mitra Agen', 'agen.pase@toko.id', 'H. Sulaiman'),
  ];

  @override
  void dispose() {
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _regNameCtrl.dispose();
    _regBusinessCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final strings = controller.strings;
    final isId = strings.isId;
    final bp = ResponsiveLayout.of(context);
    final isRegister = controller.authViewMode == AuthViewMode.register;
    final isWideOrDesktop =
        bp == DeviceBreakpoint.expanded || bp == DeviceBreakpoint.wide;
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
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: ResponsiveLayout.pagePadding(bp),
                  sliver: SliverToBoxAdapter(
                    child: CenteredConstrainedContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTopNavigationIsland(
                            context,
                            controller,
                            strings,
                          ),
                          const SizedBox(height: 20),
                          if (isWideOrDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: AnimatedGlassEntrance(
                                    reducedMotion: reducedMotion,
                                    child: _buildBrandAssuranceIsland(
                                      context,
                                      controller,
                                      isId,
                                      animateAmbient,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 6,
                                  child: AnimatedGlassEntrance(
                                    delay: const Duration(milliseconds: 60),
                                    reducedMotion: reducedMotion,
                                    child: _buildAuthFormIsland(
                                      context,
                                      controller,
                                      strings,
                                      isRegister,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            AnimatedGlassEntrance(
                              reducedMotion: reducedMotion,
                              child: _buildAuthFormIsland(
                                context,
                                controller,
                                strings,
                                isRegister,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _buildBrandAssuranceIsland(
                              context,
                              controller,
                              isId,
                              animateAmbient,
                            ),
                          ],
                        ],
                      ),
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

  Widget _buildTopNavigationIsland(
    BuildContext context,
    AppUiController controller,
    AppStrings strings,
  ) {
    return LightIslandCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 999,
      highContrast: controller.highContrastBorders,
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: controller.closeAuth,
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(strings.backToLanding),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const HsBrandLogo(size: 34),
              const SizedBox(width: 8),
              const Text(
                'Portal Korporasi HS',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: LightIslandColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () {
                  controller.setLanguage(
                    strings.isId ? AppLanguage.en : AppLanguage.id,
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(strings.isId ? 'ID' : 'EN'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBrandAssuranceIsland(
    BuildContext context,
    AppUiController controller,
    bool isId,
    bool animateAmbient,
  ) {
    return LightIslandCard(
      highContrast: controller.highContrastBorders,
      interactiveHover: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const HsBrandLogo(size: 34, borderRadius: 10),
              HighTechLivePulse(
                animate: animateAmbient,
                label: 'ZERO-TRUST RBAC',
              ),
              StatusPill(
                label: isId
                    ? 'Akses Terlindungi Audit Trail'
                    : 'Protected Audit Trail',
                tone: StatusTone.info,
                icon: Icons.verified_user_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            isId
                ? 'Terhubung Langsung ke Operasional Rokok HS Kota Lhokseumawe'
                : 'Direct Access to Rokok HS Lhokseumawe Operations',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            isId
                ? 'Satu akun terpadu untuk memantau distribusi 4 kecamatan, stok gudang pita cukai, pengiriman armada, serta pembukuan kas/bank BSI & Bank Aceh Syariah.'
                : 'One unified account to monitor 4 Lhokseumawe districts, excise warehouse batches, fleet PODs, and BSI / Bank Aceh Syariah ledgers.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          SubIslandTile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isId
                      ? 'Keunggulan Operasional Terpadu:'
                      : 'Unified Operational Pillars:',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  isId
                      ? '• Kontrol akses berbasis peran (Owner, Keuangan, Gudang, Sales, Driver)\n• Rekonsiliasi otomatis Bank Syariah Indonesia (BSI) & Bank Aceh Syariah\n• Jejak audit transaksi dan pelacakan batch cukai real-time'
                      : '• Role-based access control (Owner, Finance, Warehouse, Sales, Driver)\n• Automated BSI & Bank Aceh Syariah reconciliation\n• Real-time transaction audit trail and excise batch tracking',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthFormIsland(
    BuildContext context,
    AppUiController controller,
    AppStrings strings,
    bool isRegister,
  ) {
    final isId = strings.isId;

    return LightIslandCard(
      highContrast: controller.highContrastBorders,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mode Toggle Tabs (Masuk vs Daftar)
          SubIslandTile(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                Expanded(
                  child: _AuthTabButton(
                    label: strings.loginLabel,
                    icon: Icons.login_rounded,
                    selected: !isRegister,
                    onTap: () => controller.openAuth(AuthViewMode.login),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _AuthTabButton(
                    label: strings.registerLabel,
                    icon: Icons.person_add_alt_1_rounded,
                    selected: isRegister,
                    onTap: () => controller.openAuth(AuthViewMode.register),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (!isRegister)
            _buildLoginForm(context, controller, isId)
          else
            _buildRegisterForm(context, controller, isId),
        ],
      ),
    );
  }

  Widget _buildLoginForm(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isId ? 'Masuk ke Sistem Terintegrasi' : 'Sign In to Integrated System',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            isId
                ? 'Masukkan kredensial Anda atau pilih akses peran di bawah.'
                : 'Enter your credentials or select a role access preset below.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in _quickRoles)
                ActionChip(
                  avatar: const Icon(Icons.badge_rounded, size: 16),
                  backgroundColor: _loginRole == preset.$1
                      ? LightIslandColors.brandCrimsonSoft
                      : LightIslandColors.subIslandSurface,
                  label: Text(preset.$1),
                  onPressed: () {
                    setState(() {
                      _loginRole = preset.$1;
                      _loginEmailCtrl.text = preset.$2;
                      _loginPasswordCtrl.text = 'HS@Lhokseumawe2026!';
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _loginEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: isId ? 'Email / Username / No. HP' : 'Email / Username / Phone',
              hintText: 'contoh@rokokhs-aceh.id',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (v) {
              if (v == null || v.trim().length < 4) {
                return isId
                    ? 'Masukkan email, username, atau nomor HP yang valid'
                    : 'Enter a valid email, username, or phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginPasswordCtrl,
            obscureText: _obscureLoginPassword,
            decoration: InputDecoration(
              labelText: isId ? 'Kata Sandi' : 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscureLoginPassword
                    ? (isId ? 'Tampilkan kata sandi' : 'Show password')
                    : (isId ? 'Sembunyikan kata sandi' : 'Hide password'),
                onPressed: () => setState(
                  () => _obscureLoginPassword = !_obscureLoginPassword,
                ),
                icon: Icon(
                  _obscureLoginPassword
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                ),
              ),
            ),
            validator: (v) {
              if (v == null || v.length < 6) {
                return isId
                    ? 'Kata sandi minimal 6 karakter'
                    : 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () =>
                    setState(() => _rememberSession = !_rememberSession),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _rememberSession,
                        onChanged: (v) =>
                            setState(() => _rememberSession = v ?? true),
                      ),
                      Text(isId ? 'Ingat sesi ini' : 'Keep session active'),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _showForgotPasswordDialog(context, isId),
                child: Text(isId ? 'Lupa Kata Sandi?' : 'Forgot Password?'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (controller.authError != null) ...[
            SubIslandTile(
              backgroundColor: LightIslandColors.dangerSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    controller.authError!,
                    style: const TextStyle(
                      color: LightIslandColors.danger,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (controller.authError!.toLowerCase().contains('invalid')) ...[
                    const SizedBox(height: 6),
                    Text(
                      isId
                          ? 'Tips: Pastikan script SQL terbaru (bagian 8 seed auth.users) sudah dijalankan di Supabase SQL Editor, atau gunakan Mode Preview Lokal.'
                          : 'Tip: Run the latest all-in-one SQL script (Section 8) in Supabase SQL Editor, or use Local Preview Mode.',
                      style: const TextStyle(
                        color: LightIslandColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      final matched = _quickRoles.where((r) => r.$1 == _loginRole);
                      final displayName =
                          matched.isNotEmpty ? matched.first.$3 : null;
                      controller.login(
                        emailOrPhone: _loginEmailCtrl.text,
                        roleTitle: _loginRole,
                        displayName: displayName,
                      );
                    },
                    icon: const Icon(Icons.offline_bolt_rounded, size: 18),
                    label: Text(
                      isId
                          ? 'Lanjutkan dengan Mode Preview Lokal'
                          : 'Continue with Local Preview Mode',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton.icon(
            onPressed: controller.isAuthBusy
                ? null
                : () async {
                    if (_loginFormKey.currentState?.validate() ?? false) {
                      await controller.loginWithSupabase(
                        email: _loginEmailCtrl.text,
                        password: _loginPasswordCtrl.text,
                      );
                    }
                  },
            icon: controller.isAuthBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.login_rounded),
            label: Text(
              controller.isAuthBusy
                  ? (isId ? 'Menghubungkan Supabase...' : 'Connecting Supabase...')
                  : (isId ? 'Masuk ke Workspace HS' : 'Sign In to HS Workspace'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(
    BuildContext context,
    AppUiController controller,
    bool isId,
  ) {
    final password = _regPasswordCtrl.text;
    final (strengthLabel, strengthTone, strengthValue) = _evaluatePassword(
      password,
      isId,
    );

    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isId
                ? 'Registrasi Akun & Kemitraan Baru'
                : 'New Account & Partner Registration',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            isId
                ? 'Daftarkan akun agen, toko grosir, atau staf operasional wilayah Kota Lhokseumawe.'
                : 'Register an agent, wholesale outlet, or staff account in Lhokseumawe.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _regRole,
            decoration: InputDecoration(
              labelText: isId ? 'Jenis Akun / Peran' : 'Account Type / Role',
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
            items: const [
              'Agen Resmi',
              'Grosir / Toko Ritel',
              'Sales Kanvas',
              'Admin Gudang / Keuangan',
            ]
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _regRole = v);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regNameCtrl,
            decoration: InputDecoration(
              labelText: isId ? 'Nama Lengkap Penanggung Jawab' : 'Full Name',
              hintText: 'Contoh: Teuku Muhammad',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            validator: (v) => (v == null || v.trim().length < 3)
                ? (isId ? 'Nama lengkap wajib diisi' : 'Full name is required')
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regBusinessCtrl,
            decoration: InputDecoration(
              labelText: isId ? 'Nama Toko / Usaha / Unit' : 'Store / Business Name',
              hintText: 'Contoh: UD Berkah Samudera',
              prefixIcon: const Icon(Icons.storefront_outlined),
            ),
            validator: (v) => (v == null || v.trim().length < 3)
                ? (isId
                    ? 'Nama usaha atau unit wajib diisi'
                    : 'Business or unit name is required')
                : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _regDistrict,
            decoration: InputDecoration(
              labelText: isId
                  ? 'Kecamatan di Kota Lhokseumawe'
                  : 'District in Lhokseumawe',
              prefixIcon: const Icon(Icons.location_on_outlined),
            ),
            items: const [
              'Banda Sakti',
              'Muara Dua',
              'Muara Satu',
              'Blang Mangat',
              'Aceh Utara / Penyangga',
            ]
                .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _regDistrict = v);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: isId ? 'Alamat Email Aktif' : 'Active Email Address',
              hintText: 'mitra@toko-lhokseumawe.id',
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (v) {
              if (v == null || !v.contains('@') || !v.contains('.')) {
                return isId
                    ? 'Masukkan alamat email yang valid'
                    : 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPhoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: isId ? 'Nomor WhatsApp / HP' : 'WhatsApp / Phone Number',
              hintText: '0812xxxxxxxx',
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
            validator: (v) => (v == null || v.trim().length < 9)
                ? (isId
                    ? 'Masukkan nomor HP/WhatsApp minimal 9 digit'
                    : 'Enter a valid phone number')
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPasswordCtrl,
            obscureText: _obscureRegPassword,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: isId ? 'Buat Kata Sandi' : 'Create Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscureRegPassword
                    ? (isId ? 'Tampilkan kata sandi' : 'Show password')
                    : (isId ? 'Sembunyikan kata sandi' : 'Hide password'),
                onPressed: () =>
                    setState(() => _obscureRegPassword = !_obscureRegPassword),
                icon: Icon(
                  _obscureRegPassword
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                ),
              ),
            ),
            validator: (v) => (v == null || v.length < 8)
                ? (isId
                    ? 'Kata sandi minimal 8 karakter'
                    : 'Password must be at least 8 characters')
                : null,
          ),
          if (password.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: strengthValue,
                      minHeight: 8,
                      backgroundColor: LightIslandColors.subIslandSurface,
                      color: switch (strengthTone) {
                        StatusTone.success => LightIslandColors.success,
                        StatusTone.warning => LightIslandColors.warning,
                        _ => LightIslandColors.danger,
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                StatusPill(label: strengthLabel, tone: strengthTone),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirmCtrl,
            obscureText: _obscureConfirmPassword,
            decoration: InputDecoration(
              labelText: isId ? 'Konfirmasi Kata Sandi' : 'Confirm Password',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                tooltip: _obscureConfirmPassword
                    ? (isId ? 'Tampilkan konfirmasi' : 'Show confirmation')
                    : (isId ? 'Sembunyikan konfirmasi' : 'Hide confirmation'),
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                ),
              ),
            ),
            validator: (v) => (v != _regPasswordCtrl.text)
                ? (isId
                    ? 'Konfirmasi kata sandi tidak cocok'
                    : 'Passwords do not match')
                : null,
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              _acceptedTerms21Plus = !_acceptedTerms21Plus;
              if (_acceptedTerms21Plus) _showTermsError = false;
            }),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _acceptedTerms21Plus,
                    onChanged: (v) => setState(() {
                      _acceptedTerms21Plus = v ?? false;
                      if (_acceptedTerms21Plus) _showTermsError = false;
                    }),
                  ),
                  Expanded(
                    child: Text(
                      isId
                          ? 'Saya berusia 21+ tahun dan menyetujui tata kelola distribusi serta kebijakan privasi Rokok HS Aceh.'
                          : 'I am 21+ years old and agree to Rokok HS Aceh distribution governance & privacy policy.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: LightIslandColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showTermsError) ...[
            const SizedBox(height: 6),
            Text(
              isId
                  ? 'Harap centang persetujuan usia 21+ & ketentuan kemitraan.'
                  : 'Please confirm the 21+ age & partnership agreement.',
              style: const TextStyle(
                color: LightIslandColors.danger,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (controller.authError != null) ...[
            const SizedBox(height: 12),
            SubIslandTile(
              backgroundColor: LightIslandColors.dangerSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    controller.authError!,
                    style: const TextStyle(
                      color: LightIslandColors.danger,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (controller.authError!.toLowerCase().contains('invalid')) ...[
                    const SizedBox(height: 6),
                    Text(
                      isId
                          ? 'Tips: Pastikan script SQL terbaru (bagian 8 seed auth.users) sudah dijalankan di Supabase SQL Editor, atau gunakan Mode Preview Lokal.'
                          : 'Tip: Run the latest all-in-one SQL script (Section 8) in Supabase SQL Editor, or use Local Preview Mode.',
                      style: const TextStyle(
                        color: LightIslandColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      controller.register(
                        fullName: _regNameCtrl.text,
                        businessName: _regBusinessCtrl.text,
                        district: _regDistrict,
                        email: _regEmailCtrl.text,
                        roleTitle: _regRole,
                      );
                    },
                    icon: const Icon(Icons.offline_bolt_rounded, size: 18),
                    label: Text(
                      isId
                          ? 'Simpan & Lanjutkan di Mode Preview Lokal'
                          : 'Save & Continue in Local Preview',
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: controller.isAuthBusy
                ? null
                : () async {
                    final validForm =
                        _registerFormKey.currentState?.validate() ?? false;
                    if (!_acceptedTerms21Plus) {
                      setState(() => _showTermsError = true);
                      return;
                    }
                    if (validForm) {
                      await controller.registerWithSupabase(
                        fullName: _regNameCtrl.text,
                        businessName: _regBusinessCtrl.text,
                        district: _regDistrict,
                        email: _regEmailCtrl.text,
                        password: _regPasswordCtrl.text,
                        roleTitle: _regRole,
                        phone: _regPhoneCtrl.text,
                      );
                    }
                  },
            icon: controller.isAuthBusy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.how_to_reg_rounded),
            label: Text(
              controller.isAuthBusy
                  ? (isId ? 'Mendaftarkan ke Supabase...' : 'Registering...')
                  : (isId ? 'Selesaikan Registrasi' : 'Complete Registration'),
            ),
          ),
        ],
      ),
    );
  }

  (String, StatusTone, double) _evaluatePassword(String pwd, bool isId) {
    if (pwd.length >= 10 &&
        RegExp(r'[A-Z]').hasMatch(pwd) &&
        RegExp(r'[0-9]').hasMatch(pwd)) {
      return (isId ? 'Kuat' : 'Strong', StatusTone.success, 1.0);
    }
    if (pwd.length >= 8) {
      return (isId ? 'Sedang' : 'Medium', StatusTone.warning, 0.65);
    }
    return (isId ? 'Lemah' : 'Weak', StatusTone.danger, 0.3);
  }

  void _showForgotPasswordDialog(BuildContext context, bool isId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LightIslandColors.islandSurface,
        title: Text(
          isId ? 'Pemulihan Kata Sandi' : 'Password Recovery',
        ),
        content: Text(
          isId
              ? 'Untuk keamanan distribusi dan audit keuangan, permintaan reset kata sandi dikirim ke Administrator Cabang Lhokseumawe atau melalui tautan verifikasi email terdaftar.'
              : 'For distribution and financial audit security, password reset requests are routed to the Lhokseumawe Branch Administrator or verified email.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isId ? 'Mengerti' : 'Understood'),
          ),
        ],
      ),
    );
  }
}

class _AuthTabButton extends StatelessWidget {
  const _AuthTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: LightIslandMetrics.minTouchTarget,
          ),
          decoration: BoxDecoration(
            color: selected
                ? LightIslandColors.islandSurface
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: LightIslandColors.border)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? LightIslandColors.brandCrimson
                    : LightIslandColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? LightIslandColors.brandCrimson
                      : LightIslandColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sistemkeuanganhs/app/l10n/app_strings.dart';
import 'package:sistemkeuanganhs/app/router/app_route_config.dart';
import 'package:sistemkeuanganhs/app/router/not_found_view.dart';
import 'package:sistemkeuanganhs/app/theme/light_island_theme.dart';
import 'package:sistemkeuanganhs/core/services/supabase_service.dart';
import 'package:sistemkeuanganhs/core/state/app_ui_controller.dart';
import 'package:sistemkeuanganhs/core/widgets/hs_brand_logo.dart';
import 'package:sistemkeuanganhs/core/widgets/liquid_glass_kit.dart';
import 'package:sistemkeuanganhs/features/auth/auth_page.dart';
import 'package:sistemkeuanganhs/features/landing/landing_portal_page.dart';
import 'package:sistemkeuanganhs/main.dart';

SupabaseService _buildMockSupabaseService({bool failAuth = false}) {
  final mockClient = MockClient((request) async {
    final path = request.url.path;
    if (path.endsWith('/auth/v1/token')) {
      if (failAuth) {
        return http.Response(
          jsonEncode({'error_description': 'Invalid login credentials'}),
          400,
        );
      }
      return http.Response(
        jsonEncode({
          'access_token': 'mock-jwt-token',
          'user': {
            'id': 'user-uuid-001',
            'email': 'gudang@rokokhs-aceh.id',
            'user_metadata': {
              'full_name': 'Bang Rasyid',
              'role_title': 'Admin Gudang',
              'district': 'Muara Satu',
              'business_name': 'Gudang Induk Lhokseumawe',
            },
          },
        }),
        200,
      );
    }
    if (path.endsWith('/auth/v1/signup')) {
      return http.Response(
        jsonEncode({
          'access_token': 'mock-signup-jwt',
          'user': {
            'id': 'user-uuid-002',
            'email': 'meutia@pase.id',
          },
        }),
        200,
      );
    }
    if (path.endsWith('/rest/v1/profiles')) {
      return http.Response(
        jsonEncode([
          {
            'id': 'user-uuid-001',
            'full_name': 'Bang Rasyid',
            'role_title': 'Admin Gudang',
            'district': 'Muara Satu',
            'business_name': 'Gudang Induk Lhokseumawe',
          },
        ]),
        200,
      );
    }
    if (path.endsWith('/rest/v1/products')) {
      return http.Response('[]', 200);
    }
    if (path.endsWith('/rest/v1/warehouses')) {
      return http.Response('[]', 200);
    }
    if (path.endsWith('/rest/v1/inventory_batches')) {
      return http.Response('[]', 200);
    }
    if (path.endsWith('/rest/v1/fleet_expenses')) {
      return http.Response('[]', 200);
    }
    if (path.endsWith('/rest/v1/outlets') ||
        path.endsWith('/rest/v1/sales_orders') ||
        path.endsWith('/rest/v1/sales_returns') ||
        path.endsWith('/rest/v1/ledger_accounts') ||
        path.endsWith('/rest/v1/journal_entries')) {
      return http.Response('[]', 200);
    }
    if (path.endsWith('/rest/v1/delivery_orders')) {
      if (request.method == 'POST') {
        return http.Response(request.body, 201);
      }
      if (request.method == 'PATCH') {
        return http.Response(
          jsonEncode([
            {
              'code': 'DO-LSM-2602',
              'outlet_name': 'Toko Grosir Makmur',
              'district': 'Muara Dua',
              'qty_packs': 2400,
              'amount_idr': 57600000,
              'status_code': 'delivered_posted',
              'status_label': 'Terkirim & Terjurnal',
              'pod_receiver_name': 'Pak Hendra',
              'pod_gps_coords': '5.1801, 97.1507',
              'pod_verified_at': '2026-12-12T12:00:00Z',
            },
          ]),
          200,
        );
      }
      return http.Response(
        jsonEncode([
          {
            'code': 'DO-SUPA-9901',
            'outlet_name': 'UD Pase Raya Live',
            'district': 'Banda Sakti',
            'qty_packs': 2000,
            'amount_idr': 48000000,
            'status_code': 'delivered_posted',
            'status_label': 'Terkirim & Terjurnal',
          },
        ]),
        200,
      );
    }
    return http.Response('{}', 404);
  });

  return SupabaseService(client: mockClient);
}

void main() {
  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size, {
    AppUiController? controller,
    bool settle = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(SistemKeuanganHsApp(controller: controller));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 600));
    }
  }

  testWidgets('Enforces Strict Light Island theme (no dark mode)', (
    tester,
  ) async {
    final controller = AppUiController(ambientAnimationsEnabled: false);
    addTearDown(controller.dispose);

    await pumpAtSize(tester, const Size(1280, 800), controller: controller);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.light);
    expect(materialApp.darkTheme, isNull);
    expect(materialApp.theme?.brightness, Brightness.light);
    expect(
      materialApp.theme?.scaffoldBackgroundColor,
      LightIslandColors.canvas,
    );
  });

  testWidgets(
    'Liquid Glass ambient animations and corporate Berani Kita Beda showcase render smoothly',
    (tester) async {
      final controller = AppUiController(ambientAnimationsEnabled: true);
      addTearDown(controller.dispose);

      await pumpAtSize(
        tester,
        const Size(1280, 800),
        controller: controller,
        settle: false,
      );

      expect(find.byType(LiquidGlassBackground), findsOneWidget);
      expect(find.byType(ScrollMotionItem), findsWidgets);
      expect(find.byType(ShimmerHeadlineText), findsWidgets);
      expect(find.byType(HsHeroBrandArtwork), findsOneWidget);
      expect(find.text('BERANI KITA BEDA'), findsOneWidget);
      expect(find.text('Karakter & Mutu Terjaga'), findsOneWidget);

      // Verify smooth scroll-linked card enter/exit motion without layout errors
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -480));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 260));
      await tester.pump(const Duration(milliseconds: 250));

      // Technical telemetry & internal ERP jargon stay out of public landing
      expect(find.text('Pratinjau Digital Live'), findsNothing);
      expect(find.text('FEFO & Batch'), findsNothing);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Landing Page shows History, Vision, Products, FAQ across all screen sizes',
    (tester) async {
      final controller = AppUiController(ambientAnimationsEnabled: false);
      addTearDown(controller.dispose);

      for (final size in const [
        Size(390, 844),
        Size(768, 1024),
        Size(1280, 800),
        Size(1600, 900),
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          SistemKeuanganHsApp(
            key: ValueKey('landing_${size.width}'),
            controller: controller,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LandingPortalPage), findsOneWidget);
        expect(find.byType(HsBrandLogo), findsOneWidget);
        expect(find.byType(HsHeroBrandArtwork), findsOneWidget);

        // Scroll lazily built slivers into view to verify History & FAQ
        await tester.scrollUntilVisible(
          find.text('Perjalanan & Evolusi Rokok HS di Provinsi Aceh'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('Perjalanan & Evolusi Rokok HS di Provinsi Aceh'),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.text('Pertanyaan Umum (FAQ)'),
          400,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Pertanyaan Umum (FAQ)'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      final SemanticsHandle handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'Supabase Login, Delivery Orders sync, Logout, and Registration work end-to-end',
    (tester) async {
      final controller = AppUiController(
        ambientAnimationsEnabled: false,
        supabaseService: _buildMockSupabaseService(),
      );
      addTearDown(controller.dispose);

      await pumpAtSize(tester, const Size(1280, 800), controller: controller);

      // Open Login from Landing Page
      await tester.tap(find.text('Masuk').first);
      await tester.pumpAndSettle();
      expect(find.byType(AuthPage), findsOneWidget);

      // Select Admin Gudang dummy preset and sign in via SupabaseService
      await tester.tap(find.text('Admin Gudang'));
      await tester.pumpAndSettle();

      final loginSubmit = find.text('Masuk ke Workspace HS');
      await tester.ensureVisible(loginSubmit);
      await tester.pumpAndSettle();
      await tester.tap(loginSubmit);
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser?.isSupabaseLive, isTrue);
      expect(controller.currentUser?.fullName, 'Bang Rasyid');
      expect(controller.supabaseDataSynced, isTrue);

      await tester.scrollUntilVisible(
        find.text('DO-SUPA-9901'),
        350,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(find.text('DO-SUPA-9901'), findsOneWidget);
      expect(find.text('UD Pase Raya Live'), findsOneWidget);

      // Drain Dynamic Island feedback toast timer
      await tester.pump(const Duration(seconds: 4));

      // Logout back to Landing Page
      final logoutBtn = find.text('Keluar');
      await tester.ensureVisible(logoutBtn);
      await tester.pumpAndSettle();
      await tester.tap(logoutBtn);
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isFalse);
      expect(find.byType(LandingPortalPage), findsOneWidget);

      // Open Registration from Landing Page
      await tester.tap(find.text('Daftar').first);
      await tester.pumpAndSettle();
      expect(find.text('Registrasi Akun & Kemitraan Baru'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lengkap Penanggung Jawab'),
        'Cut Meutia',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Toko / Usaha / Unit'),
        'UD Samudera Pase',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Alamat Email Aktif'),
        'meutia@pase.id',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nomor WhatsApp / HP'),
        '081265001122',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Buat Kata Sandi'),
        'AcehMaju2026',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi Kata Sandi'),
        'AcehMaju2026',
      );

      final termsCheckbox = find.byType(Checkbox);
      await tester.ensureVisible(termsCheckbox);
      await tester.pumpAndSettle();
      await tester.tap(termsCheckbox);
      await tester.pumpAndSettle();

      final submitReg = find.text('Selesaikan Registrasi');
      await tester.ensureVisible(submitReg);
      await tester.pumpAndSettle();
      await tester.tap(submitReg);
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser?.fullName, 'Cut Meutia');
      expect(controller.currentUser?.businessName, 'UD Samudera Pase');

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'Shows clear error and local preview fallback when Supabase auth fails',
    (tester) async {
      final controller = AppUiController(
        ambientAnimationsEnabled: false,
        supabaseService: _buildMockSupabaseService(failAuth: true),
      );
      addTearDown(controller.dispose);

      await pumpAtSize(tester, const Size(1280, 800), controller: controller);

      await tester.tap(find.text('Masuk').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Owner / Direktur'));
      await tester.pumpAndSettle();

      final loginSubmit = find.text('Masuk ke Workspace HS');
      await tester.ensureVisible(loginSubmit);
      await tester.pumpAndSettle();
      await tester.tap(loginSubmit);
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isFalse);
      expect(find.text('Invalid login credentials'), findsOneWidget);

      // Use fallback preview button
      final fallbackBtn = find.text('Lanjutkan dengan Mode Preview Lokal');
      await tester.ensureVisible(fallbackBtn);
      await tester.pumpAndSettle();
      await tester.tap(fallbackBtn);
      await tester.pumpAndSettle();

      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser?.isSupabaseLive, isFalse);

      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'Authenticated ERP responsive across Mobile, Tablet, Desktop, and Wide',
    (tester) async {
      final controller = AppUiController(
        initialAuthenticated: true,
        ambientAnimationsEnabled: false,
      );
      addTearDown(controller.dispose);

      await pumpAtSize(tester, const Size(390, 844), controller: controller);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(Table), findsNothing);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const Size(768, 1024), controller: controller);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const Size(1280, 800), controller: controller);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.scrollUntilVisible(
        find.byType(Table),
        350,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(find.byType(Table), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const Size(1600, 900), controller: controller);
      await tester.scrollUntilVisible(
        find.byType(Table),
        350,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(find.byType(Table), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Dynamic Island expands with Ctrl+K and shows feedback toast', (
    tester,
  ) async {
    final controller = AppUiController(
      initialAuthenticated: true,
      ambientAnimationsEnabled: false,
    );
    addTearDown(controller.dispose);

    await pumpAtSize(tester, const Size(1280, 800), controller: controller);
    expect(controller.islandMode, DynamicIslandMode.liveActivity);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(controller.islandMode, DynamicIslandMode.expandedCommand);
    expect(find.text('Navigasi & Aksi Cepat'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(controller.islandMode, DynamicIslandMode.liveActivity);

    final testButton = find.text('Terbitkan Surat Jalan');
    await tester.ensureVisible(testButton);
    await tester.pumpAndSettle();
    await tester.tap(testButton);
    await tester.pump();
    expect(controller.islandMode, DynamicIslandMode.feedbackToast);
    expect(
      find.text('Surat Jalan baru diterbitkan dan diteruskan ke armada'),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 4));
    expect(controller.islandMode, DynamicIslandMode.liveActivity);
  });

  testWidgets(
    'Supports high text scaling (150%), unit conversion, i18n, and WCAG guidelines',
    (tester) async {
      final controller = AppUiController(
        initialAuthenticated: true,
        ambientAnimationsEnabled: false,
      );
      addTearDown(controller.dispose);

      controller.selectModule(AppModule.settings);
      controller.setTextScaleFactor(1.5);
      await pumpAtSize(tester, const Size(390, 844), controller: controller);
      expect(tester.takeException(), isNull);

      await pumpAtSize(tester, const Size(1280, 800), controller: controller);
      controller.setLanguage(AppLanguage.en);
      await tester.pumpAndSettle();
      expect(
        find.text('System & Operational Preferences'),
        findsOneWidget,
      );

      controller.selectModule(AppModule.dashboard);
      controller.setPreferredUnit(PackagingUnit.bal);
      await tester.pumpAndSettle();
      expect(controller.preferredUnit, PackagingUnit.bal);

      await tester.pump(const Duration(seconds: 4));

      final SemanticsHandle handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'Fase 4 Logistics WMS supports excise batch receipt, FEFO transfer, DO issue, POD verification, and fleet expenses',
    (tester) async {
      final controller = AppUiController(
        initialAuthenticated: true,
        ambientAnimationsEnabled: false,
      );
      addTearDown(controller.dispose);

      controller.selectModule(AppModule.logistics);
      await pumpAtSize(tester, const Size(1280, 800), controller: controller);

      expect(
        find.text('Manajemen Gudang, Pita Cukai & Armada'),
        findsOneWidget,
      );
      expect(find.text('Prioritas Keluar FEFO'), findsOneWidget);

      // 1. Receive new Excise Batch
      final initialBatchCount = controller.batches.length;
      await controller.receiveExciseBatch(
        warehouseCode: 'WH-LSM-MAIN',
        productSku: 'HS-ML-16',
        batchCode: 'BKC-2026-B9-99',
        exciseStampYear: 2026,
        qtyPacks: 2000,
      );
      await tester.pumpAndSettle();
      expect(controller.batches.length, initialBatchCount + 1);
      expect(find.text('BKC-2026-B9-99 (HS-ML-16)'), findsOneWidget);

      // 2. FEFO Transfer from Main Warehouse to Fleet Van
      final ok = await controller.transferBatchToVan(
        productSku: 'HS-FB-16',
        qtyPacks: 800,
      );
      expect(ok, isTrue);
      await tester.pumpAndSettle();

      // 3. Switch to Delivery Orders & POD tab and verify POD via UI dialog
      final podTab = find.text('Surat Jalan & Verifikasi POD');
      await tester.ensureVisible(podTab);
      await tester.pumpAndSettle();
      await tester.tap(podTab);
      await tester.pumpAndSettle();

      final verifyBtn = find.text('Verifikasi POD').first;
      await tester.ensureVisible(verifyBtn);
      await tester.pumpAndSettle();
      await tester.tap(verifyBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Penerima di Outlet'),
        'Pak Hendra',
      );
      await tester.tap(find.text('Konfirmasi POD'));
      await tester.pumpAndSettle();

      expect(find.textContaining('POD: Pak Hendra'), findsOneWidget);

      // 4. Switch to Fleet Expenses tab and verify mobile responsiveness
      final fleetTab = find.text('Biaya Armada');
      await tester.ensureVisible(fleetTab);
      await tester.pumpAndSettle();
      await tester.tap(fleetTab);
      await tester.pumpAndSettle();
      expect(find.text('Total Biaya Operasional Armada'), findsOneWidget);

      await controller.recordFleetExpense(
        fleetPlate: 'BL-8821-HS',
        category: 'BBM',
        district: 'Muara Dua',
        amountIdr: 250000,
        notes: 'Pengisian solar siang',
      );
      await tester.pumpAndSettle();
      expect(find.text('Rp 250.000'), findsOneWidget);

      // Verify responsive mobile layout of LogisticsView
      await pumpAtSize(tester, const Size(390, 844), controller: controller);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));

      final SemanticsHandle handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'Fase 5 Distribution & Finance support Credit Limit Guard, Returns, AR Settlement & Balanced Auto-Journals',
    (tester) async {
      final controller = AppUiController(
        initialAuthenticated: true,
        ambientAnimationsEnabled: false,
      );
      addTearDown(controller.dispose);

      // 1. Open DistributionView and verify Outlets & Credit Limit Guard
      controller.selectModule(AppModule.distribution);
      await pumpAtSize(tester, const Size(1280, 800), controller: controller);
      expect(
        find.text('Distribusi, Sales Kanvas & Kontrol Kredit'),
        findsOneWidget,
      );
      expect(find.text('UD Sejahtera Mandiri'), findsOneWidget);

      // Credit limit hold test: Kios Simpang Blang has 12.6M / 15M limit
      final blocked = await controller.createSalesOrder(
        outletCode: 'OUT-BM-04',
        productSku: 'HS-FB-16',
        qtyPacks: 200, // 4.8M -> exceeds 15M limit
        paymentMethod: 'Kredit Tempo',
      );
      expect(blocked, isFalse);

      // Approved Sales Order with promo bonus (+10 packs per 1000)
      final approved = await controller.createSalesOrder(
        outletCode: 'OUT-BS-01',
        productSku: 'HS-FB-16',
        qtyPacks: 1000,
        paymentMethod: 'Transfer BSI',
      );
      expect(approved, isTrue);
      expect(controller.salesOrders.first.bonusPacks, 10);

      // Record Sales Return & verify Credit Note Auto-Journal
      final prevJournalCount = controller.journalEntries.length;
      await controller.recordSalesReturn(
        outletCode: 'OUT-MD-02',
        productSku: 'HS-FB-16',
        qtyPacks: 20,
        reason: 'Rusak pita cukai',
      );
      expect(controller.salesReturns.length, 1);
      expect(controller.journalEntries.length, prevJournalCount + 1);
      expect(controller.journalEntries.first.isBalanced, isTrue);

      // 2. Open FinanceView and test AR Settlement & P&L / Balance Sheet tabs
      controller.selectModule(AppModule.finance);
      await pumpAtSize(tester, const Size(1280, 800), controller: controller);
      expect(
        find.text('Keuangan, Rekonsiliasi Syariah & Auto-Jurnal'),
        findsOneWidget,
      );

      await controller.recordArSettlement(
        outletCode: 'OUT-MS-03',
        targetAccountCode: '1102',
        amountIdr: 5000000,
      );
      await tester.pumpAndSettle();
      expect(controller.journalEntries.first.isBalanced, isTrue);

      // Switch to P&L & Balance Sheet tab
      final plTab = find.text('Laba Rugi & Neraca (PSAK)');
      await tester.ensureVisible(plTab);
      await tester.pumpAndSettle();
      await tester.tap(plTab);
      await tester.pumpAndSettle();
      expect(find.text('Laba Operasional Bersih'), findsOneWidget);

      // Verify CSV export contains BSI & Bank Aceh Syariah
      final csv = controller.exportFinancialSummaryCsv();
      expect(csv, contains('Bank Syariah Indonesia (BSI)'));
      expect(csv, contains('Bank Aceh Syariah'));

      // Verify responsive mobile layout
      await pumpAtSize(tester, const Size(390, 844), controller: controller);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 4));

      final SemanticsHandle handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    },
  );

  testWidgets(
    'URL Router supports clean paths, Auth Guard redirects, and 404 fallback',
    (tester) async {
      // 1. Route parsing checks (with and without /hs/ base prefix)
      expect(
        HsRoutePath.parse(Uri.parse('/')).toUri().path,
        '/beranda',
      );
      expect(
        HsRoutePath.parse(Uri.parse('/hs/beranda')).toUri().path,
        '/beranda',
      );
      expect(
        HsRoutePath.parse(Uri.parse('/hs/sejarah')).landingSection,
        HsPublicSection.history,
      );
      expect(
        HsRoutePath.parse(Uri.parse('/keuangan')).module,
        AppModule.finance,
      );
      expect(
        HsRoutePath.parse(Uri.parse('/masuk?redirect=/logistik')).redirectPath,
        '/logistik',
      );
      // Reject open-redirect attempts
      expect(
        HsRoutePath.parse(Uri.parse('/masuk?redirect=//evil.com')).redirectPath,
        isNull,
      );

      // 2. Unauthenticated deep-link to protected route redirects to /masuk?redirect=/keuangan
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = AppUiController(ambientAnimationsEnabled: false);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        SistemKeuanganHsApp(
          controller: controller,
          initialRoutePath: const HsRoutePath.erp(AppModule.finance),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AuthPage), findsOneWidget);
      expect(controller.currentRoutePath.toUri().toString(),
          '/masuk?redirect=%2Fkeuangan');

      // Completing login navigates straight to redirected /keuangan module
      controller.login(
        emailOrPhone: 'keuangan@rokokhs-aceh.id',
        roleTitle: 'Manajer Keuangan',
      );
      await tester.pumpAndSettle();
      expect(controller.activeModule, AppModule.finance);
      expect(controller.currentRoutePath.toUri().path, '/keuangan');

      // 3. Switching ERP module or clicking public section updates canonical URL
      controller.selectModule(AppModule.logistics);
      await tester.pumpAndSettle();
      expect(controller.currentRoutePath.toUri().path, '/logistik');

      controller.openLandingSection(HsPublicSection.hero);
      await tester.pumpAndSettle();
      expect(find.byType(LandingPortalPage), findsOneWidget);
      expect(controller.currentRoutePath.toUri().path, '/beranda');

      // Clicking "Sejarah" on landing bar transitions URL to /sejarah
      await tester.tap(find.text('Sejarah').first);
      await tester.pumpAndSettle();
      expect(controller.currentRoutePath.toUri().path, '/sejarah');

      // 4. Unknown route renders NotFoundRouteView cleanly and recovers to /beranda
      controller.applyRoutePath(const HsRoutePath.notFound('/jalur-tidak-ada'));
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundRouteView), findsOneWidget);

      await tester.tap(find.text('Kembali ke Beranda'));
      await tester.pumpAndSettle();
      expect(find.byType(LandingPortalPage), findsOneWidget);
      expect(controller.currentRoutePath.toUri().path, '/beranda');
    },
  );
}

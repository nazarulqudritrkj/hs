# Rencana Implementasi Sistem Terintegrasi Distribusi, Keuangan & Logistik — Branding Rokok HS (Kota Lhokseumawe, Provinsi Aceh)

> **Konteks Repositori Saat Ini:** Workspace `d:\Flutter1\sistemkeuanganhs` telah diinisialisasi sebagai proyek Flutter (`sistemkeuanganhs`, versi `1.0.0+1`, Dart SDK `^3.11.4`) dengan target `web/` aktif. Dokumentasi ini menjadi cetak biru (*blueprint*) teknis, desain, dan manajemen proyek berstandar SDLC dan internasional sebelum fase pengembangan kode dimulai.

---

## 1. Ringkasan Eksekutif & Tujuan Bisnis

Sistem ini dirancang sebagai platform web terintegrasi (*Unified Enterprise Web Platform*) untuk mendukung operasional hulu-hilir **Branding Rokok HS** di **Kota Lhokseumawe** (Kecamatan Banda Sakti, Muara Dua, Muara Satu, Blang Mangat) serta jalur distribusi penyangga di Provinsi Aceh (Aceh Utara, Bireuen, Aceh Timur, hingga jalur Lintas Sumatera).

### Sasaran Utama Sistem
1. **Integrasi Real-Time Distribusi, Logistik, & Keuangan:** Setiap pergerakan barang (gudang → armada → outlet) otomatis membentuk jejak logistik dan pencatatan jurnal akuntansi (*double-entry*), meminimalkan selisih stok maupun kebocoran kas.
2. **Identitas Visual Modern & Ramah Mata (*Dynamic Island & Light Island*):** Menggunakan antarmuka terang murni (*Strict Light Mode*, tanpa tema gelap) yang bersih untuk penggunaan ruangan kantor ber-AC maupun di bawah terik matahari oleh tim lapangan.
3. **Fleksibilitas, Aksesibilitas, & Responsivitas Tinggi:** Dapat diakses mulus melalui desktop manajemen, tablet admin gudang, hingga ponsel sales/kurir, dengan standar aksesibilitas internasional **WCAG 2.2 Level AA**.
4. **Kepatuhan SDLC & Standar Internasional:** Dibangun mengikuti proses siklus hidup perangkat lunak **ISO/IEC/IEEE 12207**, kualitas **ISO/IEC 25010**, keamanan **OWASP ASVS**, dan pelaporan keuangan **PSAK / IFRS**.

---

## 2. Kepatuhan Standar SDLC & Standar Internasional

| Domain | Standar Acuan | Implementasi Konkret pada Sistem Rokok HS |
| :--- | :--- | :--- |
| **Siklus Hidup Perangkat Lunak** | **ISO/IEC/IEEE 12207** & **Agile Scrum** | 7 fase terstruktur (Inisiasi, Desain, Konstruksi, QA, Keamanan, Rilis, Pemeliharaan) dengan sprint 2 mingguan dan *Definition of Done* (DoD) terukur. |
| **Spesifikasi Kebutuhan** | **ISO/IEC/IEEE 29148** | Dokumentasi SRS (*Software Requirements Specification*), User Stories, dan matriks keterlacakan (*Traceability Matrix*) per modul. |
| **Kualitas Perangkat Lunak** | **ISO/IEC 25010** | Pengukuran metrik: Functional Suitability, Performance Efficiency (LCP < 2.5s), Reliability (Uptime ≥ 99.5%), Security, Maintainability, dan Portability. |
| **Aksesibilitas Web** | **W3C WCAG 2.2 Level AA** | Kontras warna ≥ 4.5:1, navigasi keyboard 100%, *screen reader semantics*, *focus visible*, dan dukungan *reduced motion*. |
| **Keamanan Aplikasi** | **OWASP ASVS Level 2** & **OWASP Top 10** | RBAC granular, enkripsi TLS 1.3, validasi input ketat, proteksi CSRF/XSS, dan *immutable audit log*. |
| **Pengujian Perangkat Lunak** | **ISO/IEC/IEEE 29119** | Piramida pengujian (Unit, Widget/UI, Integration, E2E, Security, & Accessibility Audit) terotomasi pada CI/CD. |
| **Kontrak API & Data** | **OpenAPI 3.1**, **ISO 8601**, **ISO 4217** | Spesifikasi API terdokumentasi otomatis, standar waktu `Asia/Jakarta` (WIB), dan format mata uang `IDR`. |
| **Akuntansi & Regulasi Lokal** | **PSAK / IFRS** & **Ketentuan Cukai BKC HT** | Jurnal berimbang otomatis, pelacakan pita cukai/batch, serta dukungan rekonsiliasi bank syariah/nasional di Aceh (BSI, Bank Aceh Syariah, QRIS). |

---

## 3. Spesifikasi Desain UI/UX: Dynamic Island & Light Island (Strict Light Mode)

Sistem **wajib** menerapkan tema terang (*Light Mode Only*) tanpa opsi *dark mode* agar konsisten sebagai sistem bisnis profesional dan tetap terbaca jelas di luar ruangan (lapangan distribusi Lhokseumawe).

### 3.1 Prinsip Arsitektur Visual *Light Island*
Permukaan aplikasi dibagi menjadi tiga lapisan kedalaman terang untuk menciptakan hierarki visual yang tenang namun tegas:

| Lapisan UI | Kode Warna (Token) | Fungsi & Karakteristik |
| :--- | :--- | :--- |
| **Canvas Dasar (*Background*)** | `#F6F8FB` (*Cool Alabaster*) | Latar belakang utama layar; lembut di mata, tidak menyilaukan seperti putih murni penuh layar. |
| **Light Island (*Card / Panel*)** | `#FFFFFF` (*Pure White*) | Kontainer modul (*island*) dengan sudut membulat `20px–28px`, border halus `1px solid #E2E8F0`, dan bayangan lembut `0 8px 24px -6px rgba(15, 23, 42, 0.06)`. |
| **Sub-Island (*Nested Surface*)** | `#F1F5F9` (*Soft Slate Tint*) | Area ringkasan KPI, *badge* status, atau kolom input di dalam *island* utama. |
| **Teks Utama & Sekunder** | `#0F172A` & `#475569` | Rasio kontras > 12:1 dan > 7:1 di atas `#FFFFFF` (melampaui syarat WCAG AAA). |
| **Aksen Brand Rokok HS** | `#B91C1C` (*HS Crimson*) & `#B45309` (*Heritage Amber*) | Digunakan secara terukur pada tombol aksi utama (*CTA*), indikator aktif, dan identitas logo Rokok HS dengan kontras teks ≥ 4.5:1. |
| **Warna Semantik Status** | Hijau `#15803D`, Kuning `#A16207`, Merah `#B91C1C`, Biru `#0369A1` | Selalu dipasangkan dengan ikon dan label teks (bukan warna saja) demi aksesibilitas penyandang buta warna. |

### 3.2 Arsitektur *Dynamic Island* (Pusat Navigasi & Aktivitas Kontekstual)
*Dynamic Island* berupa komponen kapsul mengambang (*floating pill*) di bagian atas-tengah layar (*top-center* pada desktop/tablet; adaptif penuh lebar aman pada mobile) yang merespons konteks pekerjaan pengguna secara dinamis tanpa menutup halaman kerja.

```mermaid
stateDiagram-v2
    [*] --> CompactIdle: Aplikasi Siap
    CompactIdle --> QuickCommand: Klik / Shortcut Ctrl+K
    CompactIdle --> LiveLogisticsAlert: Event Armada / Stok Masuk
    CompactIdle --> ActionFeedback: Simpan Faktur / Setoran
    QuickCommand --> CompactIdle: Tutup / Pilih Modul
    LiveLogisticsAlert --> ExpandedDrawer: Klik Detail Pengiriman
    ExpandedDrawer --> CompactIdle: Selesai Tinjau
    ActionFeedback --> CompactIdle: Auto-Collapse 3 Detik
```

**Empat Mode Operasional *Dynamic Island*:**
1. **Compact / Idle State:** Menampilkan identitas mini Rokok HS Lhokseumawe, indikator koneksi (*Online* / *Offline Queue*), periode akuntansi aktif, serta bilah akses cepat (`Ctrl+K` / `Cmd+K`).
2. **Live Activity State:** Melebar halus (*morphing*) menampilkan status berjalan, misalnya *"2 Armada sedang mengirim ke Muara Dua • 68% rute selesai"* atau *"3 Setoran Sales menunggu verifikasi kasir"*.
3. **Expanded Action State:** Membuka panel pulau ringkas di tempat (*inline expansion*) untuk persetujuan cepat (*quick approve* DO/piutang), pindah gudang, atau melihat detail notifikasi tanpa berpindah halaman.
4. **Feedback / Toast State:** Konfirmasi transaksi berhasil, peringatan stok kritis di bawah *safety stock*, atau status sinkronisasi ulang data lapangan saat sinyal kembali stabil.

> **Catatan Aksesibilitas Gerak:** Jika browser/OS mengaktifkan `prefers-reduced-motion` (`MediaQuery.disableAnimations` di Flutter), animasi *morphing* Dynamic Island otomatis berubah menjadi transisi pudar (*cross-fade*) singkat tanpa efek pantulan (*spring*).

---

## 4. Arsitektur Fleksibilitas, Aksesibilitas, & Responsivitas

### 4.1 Aksesibilitas Tinggi (WCAG 2.2 Level AA+)
- **Navigasi Keyboard Menyeluruh:** Setiap tombol, tab *island*, modal, tabel faktur, dan kontrol Dynamic Island dapat diakses dengan `Tab`, `Shift+Tab`, `Enter`, `Space`, dan `Esc`. Indikator fokus (`2px solid #0369A1` dengan *offset* `2px`) wajib selalu terlihat saat navigasi keyboard.
- **Dukungan *Screen Reader*:** Pada Flutter Web, mengaktifkan `SemanticsBinding.instance.ensureSemantics()` pada inisialisasi aplikasi, memberi label semantik jelas pada grafik KPI, status warna, serta menandai perubahan Dynamic Island sebagai *live region* (`liveRegion: true`).
- **Tipografi & Target Sentuh:** Ukuran font dasar minimal `14px–16px` (*body*), mendukung perbesaran teks browser hingga `200%` tanpa *overflow* atau teks terpotong. Area klik/sentuh minimum `48×48 dp` pada seluruh tombol dan elemen interaktif.
- **Anti-Ketergantungan Warna:** Status "Lunas / Jatuh Tempo / Retur" selalu menyertakan ikon berbeda + teks eksplisit.

### 4.2 Responsivitas Lintas Perangkat
| Breakpoint | Rentang Lebar | Target Pengguna Utama | Adaptasi Layout *Light Island* |
| :--- | :--- | :--- | :--- |
| **Compact (Mobile)** | `< 600 px` | Sales Kanvas & Driver Armada | 1 kolom *island*, Dynamic Island merapat aman di atas, tabel berubah menjadi *stacked summary cards*, navigasi bawah (*bottom pill bar*). |
| **Medium (Tablet)** | `600 px – 1024 px` | Kepala Gudang & Checker | Grid 2 kolom *island*, *navigation rail* ramping di kiri, form input barang dioptimalkan untuk sentuhan & pemindai barcode Bluetooth. |
| **Expanded (Desktop)** | `1024 px – 1440 px` | Staf Keuangan, Admin Distribusi | Grid 3–4 kolom *island*, tabel data penuh dengan filter inline, panel pratinjau faktur/DO di sisi kanan (*split view*). |
| **Large (Wide)** | `> 1440 px` | Pimpinan Cabang / Owner | *Max-width container* (`1440px` terpusat) agar baris teks & tabel tetap nyaman dibaca tanpa peregangan berlebih. |

### 4.3 Fleksibilitas Sistem (*Configurable & Resilient*)
- **Config-Driven Business Rules:** Pengaturan tingkat harga (Pabrik, Agen, Grosir, Ritel), skema bonus per bal/slop, batas piutang (*credit limit*) per outlet, serta tarif operasional per zona kecamatan dikelola dinamis lewat modul Pengaturan Admin tanpa ubah kode.
- **Multi-Unit Conversion Engine:** Otomatis mengonversi stok dan harga lintas satuan rokok HS: `Bungkus` ↔ `Slop (10 bks)` ↔ `Bal (20 slop)` ↔ `Karton/Dus`.
- **Mode *Offline-First* Terbatas (Resilient Sync):** Menggunakan penyimpanan lokal (*IndexedDB / Drift Web*) untuk menyimpan draf order sales dan bukti pengiriman driver saat melewati wilayah blank-spot di pinggiran Lhokseumawe / Aceh Utara, lalu sinkron otomatis dengan resolusi konflik *idempotency key*.
- **Fleksibilitas Output & Cetak:** Ekspor PDF standar A4 (Faktur Pajak, Laporan Neraca, Surat Jalan), Excel/CSV (Rekapitulasi Penjualan & Stok), serta cetak struk *thermal* 58mm/80mm untuk transaksi kanvas langsung.
- **Lokalisasi (*i18n*):** Arsitektur ARB (`intl`) disiapkan dalam Bahasa Indonesia (utama) dan Bahasa Inggris (siap untuk audit eksternal/standar internasional).

---

## 5. Arsitektur Teknis & Integrasi Modul

### 5.1 Pemanfaatan Stack Workspace & Rekomendasi Infrastruktur
Berdasarkan repositori `d:\Flutter1\sistemkeuanganhs` yang sudah berbasis **Flutter (`^3.11.4`)**:
- **Frontend Aplikasi Web (`lib/` & `web/`):** Flutter Web (target `wasm` / `canvaskit` untuk performa *Dynamic Island* 60–120fps) dengan pola **Feature-First Clean Architecture**, state management **Riverpod** (atau **BLoC**), dan **GoRouter** untuk URL *deep-linking* (mis. `/keuangan/faktur/INV-2026-001`).
- **Public Branding & SEO Landing Page:** Halaman profil publik & portal kemitraan Rokok HS Lhokseumawe dapat disajikan sebagai sub-rute ringan atau halaman statis teroptimasi SEO di layer edge/web yang terhubung mulus ke portal aplikasi ERP.
- **Backend API & Business Engine:** RESTful API terstandar **OpenAPI 3.1** (rekomendasi: **NestJS / TypeScript** atau **Go**, atau **Dart Frog** bila ingin satu bahasa penuh) dengan transaksi **ACID** penuh untuk menjaga konsistensi stok dan buku besar keuangan.
- **Database & Real-Time:**
  - **PostgreSQL:** Penyimpanan utama relasional (Master Produk, Stok Batch Cukai, Sales Order, Surat Jalan, Jurnal Akuntansi *append-only*).
  - **Redis:** *Caching* dashboard eksekutif, antrean pembuatan PDF/Excel, serta *pub/sub* pembaruan *real-time* untuk **Dynamic Island**.
  - **Object Storage (S3-Compatible):** Penyimpanan foto *Proof of Delivery* (POD), tanda tangan digital penerima, dan pindaian dokumen pita cukai.

```mermaid
flowchart LR
    subgraph Client["Frontend Web (Flutter Web - Light Island & Dynamic Island)"]
        UI["UI Modules (Distribusi, Logistik, Keuangan, Brand Hub)"]
        LocalDB["Offline Queue (IndexedDB / Idempotency)"]
        A11y["WCAG 2.2 Semantics & Responsive Engine"]
    end

    subgraph Gateway["API Gateway & Auth (TLS 1.3)"]
        Auth["RBAC + JWT / Session + Rate Limiter"]
        WS["WebSocket / SSE (Live Dynamic Island Feed)"]
    end

    subgraph Core["Backend Services (OpenAPI 3.1)"]
        DistSvc["Distribusi & Sales Service"]
        LogSvc["Logistik & WMS Service"]
        FinSvc["Keuangan & Double-Entry Ledger"]
        AuditSvc["Immutable Audit & Export Worker"]
    end

    subgraph Data["Data & Storage Layer"]
        PG[("PostgreSQL (ACID + Row-Level Security)")]
        Redis[("Redis Cache & Job Queue")]
        S3[("Object Storage (POD, Struk, Dokumen Cukai)")]
    end

    UI --> Auth
    UI --> LocalDB
    LocalDB --> Auth
    WS --> UI
    Auth --> DistSvc
    Auth --> LogSvc
    Auth --> FinSvc
    DistSvc --> FinSvc
    LogSvc --> FinSvc
    LogSvc --> DistSvc
    DistSvc --> PG
    LogSvc --> PG
    FinSvc --> PG
    AuditSvc --> PG
    AuditSvc --> S3
    Core --> Redis
    Redis --> WS
```

### 5.2 Rincian Lima Modul Utama Terintegrasi

#### A. Modul 1: Distribusi & Penjualan (Sales & Channel Management)
- **Manajemen Mitra & Wilayah Lhokseumawe:** Klasifikasi Agen Resmi, Grosir, Semi-Grosir, dan Toko Ritel berdasarkan pemetaan kecamatan (Banda Sakti, Muara Dua, Muara Satu, Blang Mangat) & rute penyangga.
- **Manajemen Sales Kanvas:** Jadwal kunjungan (*call plan*), pencatatan *Sales Order* (SO), *check-in* lokasi outlet, riwayat pembelian varian Rokok HS, serta kontrol otomatis *credit limit* dan faktur tertunggak sebelum SO disetujui.
- **Kebijakan Harga, Diskon & Retur:** Harga berjenjang per tipe mitra, promo beli X slop gratis Y bungkus, serta pengelolaan retur barang rusak/cacat pita yang langsung memengaruhi stok karantina & nota kredit.

#### B. Modul 2: Logistik, Gudang & Armada (WMS & Fleet Operations)
- **Inventori Multi-Gudang & Pelacakan Cukai:** Pemisahan Gudang Induk Lhokseumawe, Gudang Karantina/Retur, dan Stok Berjalan di Mobil Kanvas (*Van Stock*). Setiap pemasukan pabrik mencatat Nomor Batch, Tanggal Produksi, Golongan/Tahun Pita Cukai, dan metode keluar **FEFO/FIFO**.
- **Surat Jalan & Ekspedisi:** Pembuatan *Delivery Order* (DO) otomatis dari SO terverifikasi, *picking list* gudang, pemuatan ke armada, serta estimasi kapasitas muatan kendaraan.
- **Proof of Delivery (POD) & Biaya Armada:** Konfirmasi serah terima barang melalui foto kondisi dus, tanda tangan digital pemilik toko, dan stempel waktu/lokasi; terhubung dengan pencatatan biaya BBM, servis armada, dan uang jalan driver.

#### C. Modul 3: Keuangan & Akuntansi Terintegrasi (Finance & Double-Entry Ledger)
- **Otomatisasi Jurnal (Zero Manual Re-entry):**
  - *Penerimaan Pabrik:* `Debet Persediaan` / `Kredit Utang Dagang`.
  - *Pengiriman Selesai (DO/Faktur):* `Debet Piutang Usaha` & `HPP` / `Kredit Penjualan` & `Persediaan`.
  - *Setoran Sales / Transfer Mitra:* `Debet Kas / Bank (BSI / Bank Aceh)` / `Kredit Piutang Usaha`.
- **Manajemen Piutang & Rekonsiliasi:** Daftar umur piutang (*Aging AR*: 0–7, 8–14, 15–30, >30 hari), pengingat otomatis di *Dynamic Island* untuk penagihan jatuh tempo, serta rekonsiliasi setoran tunai sales vs mutasi bank.
- **Pelaporan Standar PSAK/IFRS:** Laporan Laba Rugi (per varian produk & per wilayah kecamatan), Neraca (*Balance Sheet*), Arus Kas (*Cash Flow*), dan Buku Besar teraudit.

#### D. Modul 4: Portal Branding Rokok HS Lhokseumawe & Analitik Eksekutif
- **Brand Showcase & Kemitraan:** Etalase resmi produk Rokok HS (dilengkapi gerbang verifikasi usia **18+/21+** dan informasi kepatuhan produk sesuai regulasi), profil distribusi resmi wilayah Lhokseumawe & Aceh, serta formulir pendaftaran calon mitra/outlet.
- **Executive Command Center:** Visualisasi KPI *real-time* di dalam tata letak *Light Island*: omzet harian/bulanan, rasio pengiriman tepat waktu (*OTIF*), perputaran stok (*inventory turnover*), dan kontribusi penjualan per kecamatan.

#### E. Modul 5: Keamanan, Tata Kelola Akses (RBAC), & Audit Trail
- **Matriks Peran (*Role-Based Access Control*):**
  1. `Owner / Direktur`: Akses penuh analitik, persetujuan pengecualian kredit, laporan keuangan.
  2. `Manajer Keuangan`: Rekonsiliasi bank, jurnal penyesuaian, verifikasi setoran, aging piutang.
  3. `Admin & Kepala Gudang`: Stok masuk/keluar, *stock opname*, penerbitan DO, karantina retur.
  4. `Supervisor & Sales Kanvas`: Kunjungan outlet, pembuatan SO, pencatatan penagihan lapangan.
  5. `Driver / Logistik`: Daftar rute antar, unggah POD digital, input biaya perjalanan.
  6. `Auditor (Read-Only)`: Inspeksi laporan keuangan, jejak transaksi, dan *audit log*.
- **Immutable Audit Trail:** Setiap perubahan harga, pembatalan faktur, koreksi *stock opname*, dan login tercatat permanen (User ID, IP, Timestamp WIB, nilai sebelum & sesudah).

### 5.3 Alur Integrasi End-to-End (Sequence Flow)

```mermaid
sequenceDiagram
    actor Sales as Sales Kanvas (Mobile)
    participant API as Backend API
    participant Gudang as Admin Gudang (Tablet)
    participant Driver as Driver Logistik (Mobile)
    participant Fin as Sistem Keuangan (Ledger)
    participant Island as Dynamic Island UI

    Sales->>API: Buat Sales Order (SO) + Cek Credit Limit
    API-->>Island: Notifikasi "SO Baru Menunggu Picking"
    Gudang->>API: Terbitkan Surat Jalan (DO) & Scan Batch Cukai
    API->>Fin: Catat Mutasi Stok Keluar (Gudang -> Mobil)
    Driver->>API: Selesaikan Pengiriman + Upload POD (Foto & TTD)
    API->>Fin: Auto-Jurnal Piutang, Penjualan & HPP
    API-->>Island: Live Update "Pengiriman Lhokseumawe Selesai"
    Sales->>API: Input Setoran Tunai / Transfer BSI Outlet
    API->>Fin: Auto-Jurnal Kas/Bank vs Pelunasan Piutang
```

---

## 6. Struktur Proyek Flutter (`d:\Flutter1\sistemkeuanganhs`)

Agar kode mudah dipelihara jangka panjang sesuai standar modularitas **ISO/IEC 25010**, struktur direktori `lib/` di proyek ini dirancang dengan pendekatan *Feature-First*:

```text
lib/
├── main.dart                         # Inisialisasi Semantics, ThemeMode.light, ProviderScope
├── app/
│   ├── router/                       # GoRouter + Role Guards + Deep Links
│   ├── theme/
│   │   ├── light_island_theme.dart   # Token warna Light Island (strict light mode)
│   │   ├── dynamic_island_style.dart # Animasi, radius, shadow & reduced-motion rules
│   │   └── typography_a11y.dart      # Skala teks adaptif & kontras WCAG 2.2 AA
│   └── l10n/                         # File lokalisasi (id.arb, en.arb)
├── core/
│   ├── network/                      # HTTP client, interceptor auth, retry & idempotency
│   ├── offline/                      # Penyimpanan lokal & antrean sinkronisasi
│   ├── widgets/
│   │   ├── dynamic_island_bar.dart   # Komponen global Dynamic Island (4 state)
│   │   ├── light_island_card.dart    # Kontainer pulau standar & responsif
│   │   └── accessible_data_table.dart# Tabel responsif (Desktop table <-> Mobile cards)
│   └── utils/                        # Formatter IDR (ISO 4217), WIB (ISO 8601), konversi satuan
├── features/
│   ├── auth/                         # Login, MFA/Session, RBAC permissions
│   ├── branding_portal/              # Landing page Rokok HS Lhokseumawe, age-gate, daftar mitra
│   ├── dashboard/                    # Executive Command Center & KPI per kecamatan
│   ├── distribution/                 # Outlet, Rute Sales Kanvas, SO, Promo & Retur
│   ├── logistics/                    # Stok Multi-Gudang, Batch Cukai, DO, Armada & POD
│   ├── finance/                      # Jurnal Otomatis, AR/AP, Rekonsiliasi Bank, Laporan PSAK
│   └── settings/                     # Config-driven rules, manajemen user & audit log
└── test/                             # Unit, widget, accessibility & integration tests
```

---

## 7. Peta Jalan Implementasi SDLC (Bertahap & Terukur)

Total estimasi siklus awal menuju rilis produksi (*Production V1.0*): **16 Minggu (8 Sprint × 2 Minggu)**, diikuti pemeliharaan berkelanjutan.

### Fase 1: Inisiasi & Analisis Kebutuhan (Minggu 1–2 | Sprint 1)
- **Aktivitas:** Wawancara pemangku kepentingan Rokok HS Lhokseumawe (pemilik, tim gudang, admin keuangan, sales kanvas); pemetaan SOP manual saat ini; pendataan master produk (SKU, isi slop/bal), daftar outlet awal per kecamatan, dan Bagan Akun (*Chart of Accounts* / CoA).
- **Keluaran (*Deliverables*):** Dokumen SRS (ISO/IEC/IEEE 29148), daftar CoA akuntansi, matriks RBAC final, dan *backlog* terprioritas.

### Fase 2: Arsitektur Sistem & Design System (Minggu 3–4 | Sprint 2)
- **Aktivitas:** Perancangan skema database PostgreSQL (ERD lengkap + tabel *double-entry ledger*), kontrak OpenAPI 3.1, pembuatan Figma/prototipe *Light Island & Dynamic Island* untuk 4 *breakpoint*, serta audit kontras warna WCAG 2.2 AA.
- **Keluaran (*Deliverables*):** Design System Tokens di `lib/app/theme/`, prototipe interaktif *Dynamic Island*, spesifikasi OpenAPI, dan arsitektur skema basis data.

### Fase 3: Fondasi Core, Auth, & Branding Portal (Minggu 5–6 | Sprint 3)
- **Aktivitas:** Implementasi kerangka aplikasi Flutter Web (`ThemeMode.light` terkunci), komponen inti `DynamicIslandBar` & `LightIslandCard`, sistem autentikasi + RBAC, *Audit Log* dasar, serta modul *Branding Portal Rokok HS Lhokseumawe* (termasuk *age-gate* & formulir kemitraan).
- **Keluaran (*Deliverables*):** Kerangka web responsif dengan skor aksesibilitas awal ≥ 95 dan alur login multi-peran berjalan di *staging*.

### Fase 4: Modul Logistik & Manajemen Gudang (Minggu 7–9 | Sprint 4–5)
- **Aktivitas:** Implementasi master SKU & konversi satuan (Bungkus/Slop/Bal/Dus), pencatatan stok masuk beserta batch pita cukai, transfer stok gudang ke mobil kanvas, penerbitan Surat Jalan (DO), fitur *Proof of Delivery* (POD) mobile, dan biaya armada.
- **Keluaran (*Deliverables*):** Siklus keluar-masuk barang dan surat jalan digital terhubung langsung dengan pembaruan *live* di *Dynamic Island*.

### Fase 5: Modul Distribusi & Integrasi Keuangan (Minggu 10–12 | Sprint 5–6)
- **Aktivitas:** Implementasi *Sales Order*, kontrol *credit limit*, retur barang, mesin **Auto-Jurnal** (menghubungkan event SO/DO/Retur langsung ke Buku Besar), manajemen Piutang (*Aging AR*), rekonsiliasi setoran tunai/transfer (BSI & Bank Aceh), serta laporan Laba Rugi, Neraca, dan Arus Kas; dukungan antrean *offline* sales/driver & cetak nota *thermal*/PDF.
- **Keluaran (*Deliverables*):** Sistem terintegrasi penuh hulu-hilir dari order lapangan hingga laporan neraca keuangan *real-time*.

### Fase 6: Pengujian Standar Internasional & Keamanan (Minggu 13–14 | Sprint 7)
- **Aktivitas (ISO/IEC/IEEE 29119 & OWASP):**
  - *Unit & Integration Testing:* Verifikasi rumus konversi stok dan keseimbangan mutlak jurnal (`Total Debet == Total Kredit`).
  - *UI & Accessibility Audit:* Uji navigasi keyboard 100%, uji *screen reader* (NVDA/VoiceOver), audit Lighthouse Accessibility (target ≥ 95), dan uji responsivitas 4 *breakpoint*.
  - *Performance & Load Testing:* Simulasi input bersamaan seluruh tim sales & gudang Lhokseumawe.
  - *Security Testing:* Pengujian penetrasi ringan berbasis OWASP Top 10 (uji bypass RBAC, injeksi input, proteksi sesi).
- **Keluaran (*Deliverables*):** Laporan QA, laporan *Zero Critical/High Security Bug*, dan sertifikat kelayakan *Go-Live* internal.

### Fase 7: Migrasi Data, UAT Lapangan & Peluncuran (Minggu 15–16 | Sprint 8)
- **Aktivitas:** *Cutover* & migrasi saldo awal (*stock opname* fisik gudang Lhokseumawe, saldo awal piutang outlet, dan neraca awal); *User Acceptance Testing* (UAT) langsung bersama sales, driver, kepala gudang, dan staf keuangan; pelatihan pengguna (*hands-on training*); rilis produksi (*Go-Live*).
- **Keluaran (*Deliverables*):** Sistem produksi aktif, buku panduan operasional (*SOP Manual*), dan berita acara serah terima UAT.

### Fase 8: Operasional, Monitoring & Peningkatan Berkelanjutan (Pasca-Rilis)
- **Aktivitas:** Pemantauan *uptime* & latensi API, pemantauan error *real-time* (Sentry/OpenTelemetry), backup otomatis terenkripsi harian (retensi multi-lokasi), serta evaluasi fitur lanjutan (misalnya integrasi GPS *tracker* OBD armada atau analitik prediksi permintaan per kecamatan).

---

## 8. Strategi Penjaminan Mutu & Kriteria Penerimaan (*Acceptance Gates*)

Sebelum sistem dinyatakan siap produksi, setiap rilis wajib lolos *Quality Gate* berikut:

1. **Integritas Finansial & Stok (100% Akurat):** Tidak ada transaksi tersimpan jika jurnal debet-kredit tidak seimbang atau stok gudang menjadi negatif tanpa izin khusus.
2. **Standar Visual Light Island:** Seluruh halaman mematuhi tema terang terkunci, rasio kontras teks ≥ 4.5:1, dan *Dynamic Island* tidak pernah menghalangi tombol utama atau tabel input.
3. **Skor Lighthouse & Web Vitals:**
   - *Accessibility:* **≥ 95**
   - *Best Practices:* **≥ 95**
   - *Performance:* **≥ 85** (dengan *caching* aset statis & *lazy loading* modul)
4. **Uji Ketahanan Lapangan (*Resilience*):** Simulasi pemutusan jaringan saat sales membuat SO dan driver mengunggah POD berhasil tersimpan di antrean lokal dan tersinkronisasi tanpa duplikasi saat koneksi pulih.

---

## 9. Risiko Utama & Rencana Mitigasi

| Risiko | Dampak | Strategi Mitigasi |
| :--- | :--- | :--- |
| **Koneksi internet tidak stabil di rute distribusi pinggiran Aceh** | Transaksi sales/POD tertunda atau ganda | Mekanisme antrean lokal (*offline queue*) dengan *UUID idempotency key* di sisi klien & server. |
| **Selisih antara stok fisik gudang dan catatan sistem** | Laporan HPP dan ketersediaan barang meleset | Wajib *scan/pilih batch* saat *picking*, fitur *cycle count* mingguan, serta otorisasi berjenjang untuk koreksi stok. |
| **Resistensi pengguna lapangan beralih dari kertas ke web** | Data terlambat masuk | Desain *Light Island* yang sangat ringkas di mobile, *touch target* besar, input minimal ketikan, dan sesi pelatihan praktik langsung di Lhokseumawe. |
| **Kebocoran akses atau manipulasi faktur/harga** | Kerugian finansial distribusi | RBAC ketat, *session timeout*, pembatasan edit faktur pasca-terbit (wajib mekanisme Nota Kredit/Retur), dan *immutable audit trail*. |
| **Keterbatasan SEO pada aplikasi SPA/Flutter Web** | Halaman branding sulit terindeks mesin pencari | Memisahkan halaman profil publik/branding Rokok HS sebagai halaman HTML/SSR teroptimasi SEO di rute utama, sementara sistem ERP berjalan pada aplikasi Flutter Web terautentikasi. |

---

## 10. Langkah Awal yang Disarankan di Repositori Ini

1. **Verifikasi Identitas & Aset Brand Rokok HS:** Siapkan logo resmi resolusi tinggi, daftar varian produk (SKU & isi satuan), daftar kecamatan/zona distribusi Lhokseumawe, serta struktur *Chart of Accounts* (CoA).
2. **Setup Fondasi Tema & Navigasi (`lib/app/theme/`):** Mengonfigurasi `ThemeData` *Strict Light Mode*, token warna *Light Island*, komponen `DynamicIslandBar`, dan `GoRouter` di dalam proyek `d:\Flutter1\sistemkeuanganhs`.
3. **Penetapan Backend & Database:** Menentukan penyedia hosting server (region Indonesia/Singapura untuk latensi terendah ke Aceh) dan inisialisasi skema PostgreSQL + OpenAPI 3.1.

---

## 11. Integrasi Database Supabase, Akun Dummy Uji Coba & Kelanjutan Fase SDLC

### 11.1 Status Kemajuan Implementasi Saat Ini (Versi Final Terintegrasi)

| Tahap / Fase | Status | Ringkasan Hasil yang Telah Diselesaikan |
| :--- | :--- | :--- |
| **Fase 1 & Fase 2** (Desain & Arsitektur UI/UX) | **Selesai** | Sistem tema terang terkunci, arsitektur responsif 4 *breakpoint* (Mobile, Tablet, Desktop, Wide), navigasi keyboard, dukungan pembaca layar, serta penskalaan teks hingga 150%–200%. |
| **Fase 3** (Portal Publik, Auth & Integrasi Supabase) | **Selesai** | *Landing Page* korporasi berkelas Unilever (narasi *Rokok HS — Berani Kita Beda*, Sejarah, Visi/Misi, Katalog 21+, FAQ, pilar korporasi), halaman Login & Registrasi terhubung ke Supabase Auth (`/auth/v1/`) dan PostgREST (`/rest/v1/`), serta *seed* 6 akun dummy. |
| **Fase 4** (Modul Logistik, Gudang WMS & Armada) | **Selesai** | Manajemen gudang multi-lokasi (`WH-LSM-MAIN`, `VAN-BL8821`, `WH-LSM-RET`), penerimaan & mutasi batch pita cukai **FEFO** (`inventory_batches`), Surat Jalan (`delivery_orders`), verifikasi **POD** digital + GPS, serta biaya operasional armada (`fleet_expenses`). |
| **Fase 5** (Distribusi & Auto-Jurnal Keuangan) | **Selesai** | Jaringan outlet Lhokseumawe + kontrol batas kredit otomatis (`sales_orders`), promo bonus slop, retur barang (`sales_returns`), mesin **Auto-Jurnal** berimbang (`journal_entries`/`journal_lines`), *Aging AR*, pelunasan BSI/Bank Aceh Syariah, laporan Laba Rugi & Neraca PSAK, serta ekspor CSV. |
| **Database Terpadu (All-in-One)** | **Selesai** | Seluruh skema SQL, RLS, *storage bucket* POD, dan data dummy percobaan disatukan ke dalam **1 file final**: `supabase/migrations/001_rokok_hs_final_all_in_one.sql`. |
| **Fase 6 – Fase 8** (QA, UAT Lapangan & Go-Live) | **Tahap Selanjutnya** | Audit penetrasi OWASP lanjutan, *User Acceptance Testing* (UAT) bersama tim lapangan Lhokseumawe, migrasi saldo awal (*cutover*), dan pemeliharaan produksi. |

### 11.2 Selesai Tahap Ini Akan Melanjutkan ke Fase Mana?

Dengan selesainya **Versi Final Terintegrasi (Fase 1–5 + Database All-in-One + GitHub Pages CI/CD)**, tahap berikutnya langsung berfokus pada **Fase 6 & Fase 7 (Uji Kelayakan Lapangan / UAT di Kota Lhokseumawe, Cutover Saldo Awal Stok & Piutang, serta Peluncuran Produksi Penuh)**:
1. **Validasi UAT Lapangan:** Pengujian langsung oleh Owner, Manajer Keuangan, Admin Gudang, Sales Kanvas, dan Driver menggunakan 6 akun dummy uji coba dan data nyata cabang Lhokseumawe.
2. **Cutover & Migrasi Saldo Awal:** Memasukkan hasil *stock opname* fisik gudang, saldo awal piutang mitra per kecamatan, dan saldo awal kas/rekening BSI & Bank Aceh Syariah.
3. **Go-Live & Monitoring (Fase 8):** Mengaktifkan rotasi kunci rahasia produksi dan pemantauan operasional harian cabang.

### 11.3 Konfigurasi Endpoint & Kebijakan Keamanan Kunci Supabase

- **Project URL:** `https://vliiessqhibopoxhweff.supabase.co`
- **REST API Base URL:** `https://vliiessqhibopoxhweff.supabase.co/rest/v1/`
- **Publishable Key (Client-Safe):** Dikonfigurasi di `lib/core/config/supabase_config.dart` untuk Flutter Web dan tunduk pada kebijakan **Row-Level Security (RLS)** PostgreSQL.
- **Secret Key (`SUPABASE_SECRET_KEY`):** **Dilarang keras** dimasukkan ke kode sumber frontend (`lib/`) atau di-commit ke Git. Hanya digunakan melalui *environment variable* saat menjalankan skrip administrasi sisi server (`scripts/provision_dummy_users.ps1`) atau *Edge Functions*. Disarankan melakukan rotasi Secret Key di dashboard Supabase apabila kunci pernah dibagikan melalui log/percakapan.

### 11.4 Cara Menjalankan Skema Database All-in-One & Seed Akun Dummy

1. **Jalankan 1 File SQL Terpadu di Supabase SQL Editor:**
   Salin seluruh isi `supabase/migrations/001_rokok_hs_final_all_in_one.sql` ke **Supabase Dashboard → SQL Editor → New Query**, lalu klik **Run**. File tunggal ini otomatis menyiapkan seluruh tabel (Distribusi, Logistik, Keuangan), RLS, trigger profil, *bucket* `pod-photos`, seluruh data dummy operasional Kota Lhokseumawe, **serta Bagian 8 yang langsung membuat/memperbarui 6 akun dummy terkonfirmasi (`auth.users`, `auth.identities`, dan `public.profiles`)** sehingga akun dummy dapat langsung dipakai login tanpa perlu langkah terpisah.
2. **(Opsional via CLI) Skrip Provisioning Akun Dummy PowerShell:**
   Apabila Anda ingin mem-provision atau mereset 6 akun dummy melalui Supabase Admin Auth API dari terminal lokal:
   ```powershell
   $env:SUPABASE_URL = "https://vliiessqhibopoxhweff.supabase.co"
   $env:SUPABASE_SECRET_KEY = "<SECRET_KEY_ANDA>"
   .\scripts\provision_dummy_users.ps1
   ```

### 11.5 Daftar Akun Dummy Uji Coba (Multi-Peran RBAC)

Seluruh akun dummy di bawah memiliki kata sandi standar uji coba: **`HS@Lhokseumawe2026!`**

| Peran (`role_title`) | Email Login | Nama Pengguna | Wilayah / Unit Kerja |
| :--- | :--- | :--- | :--- |
| **Owner / Direktur** | `owner@rokokhs-aceh.id` | Teuku Faisal | Banda Sakti • Kantor Cabang Utama |
| **Manajer Keuangan** | `keuangan@rokokhs-aceh.id` | Cut Nyak Dhien | Banda Sakti • Divisi Keuangan & Akuntansi |
| **Admin Gudang** | `gudang@rokokhs-aceh.id` | Bang Rasyid | Muara Satu • Gudang Induk Lhokseumawe |
| **Sales Kanvas** | `sales.lsm@rokokhs-aceh.id` | Rahmat Saputra | Muara Dua • Tim Sales Kanvas |
| **Driver Logistik** | `driver.hs@rokokhs-aceh.id` | M. Iqbal | Blang Mangat • Armada BL-8821-HS |
| **Mitra Agen** | `agen.pase@toko.id` | H. Sulaiman | Banda Sakti • UD Sejahtera Mandiri |

---

## 12. Rencana Upgrade Arsitektur URL Routing Profesional & Deep-Linking (`/hs/*`)

### 12.1 Analisis Kondisi Saat Ini & Mengapa URL Router Lebih Profesional

Saat ini `SistemKeuanganHsApp` di `lib/main.dart` masih menggunakan `MaterialApp(home: ...)` yang dikendalikan sepenuhnya oleh state memori di `AppUiController` (`AuthViewMode`, `viewingPublicLanding`, `isAuthenticated`, dan `AppModule`). Akibatnya, saat pengguna berpindah antara Landing Page, Login, Registrasi, maupun modul ERP (Distribusi, Logistik, Keuangan), alamat browser tetap statis di:

`https://nazarulqudritrkj.github.io/hs/`

Mengubah navigasi menjadi **Clean Path-Based URL Routing** (`usePathUrlStrategy()` / `flutter_web_plugins` + `MaterialApp.router` dengan `GoRouter` atau `RouterDelegate` native ringan) membuat aplikasi jauh lebih profesional setara portal korporasi dan ERP modern (*enterprise SaaS*):

1. **URL Bersih Tanpa `#` (Hashless Path URLs):** Mengakses `/hs/beranda`, `/hs/masuk`, `/hs/distribusi`, atau `/hs/keuangan` alih-alih `/hs/#/beranda` atau URL root yang tidak berubah.
2. **Deep-Linking & Tautan Dapat Dibagikan:** Manajemen, sales, atau calon mitra dapat membuka atau mem-bookmark tautan spesifik langsung (misalnya `/hs/daftar` untuk formulir kemitraan atau `/hs/logistik` untuk monitor armada).
3. **Dukungan Tombol Back / Forward Browser:** Menekan tombol *Back* atau *Forward* pada Chrome/Edge/Safari mobile berpindah antar halaman/modul secara alami, bukan langsung keluar dari situs.
4. **Sinkronisasi Judul Tab Browser Dinamis:** Judul `<title>` tab browser otomatis menyesuaikan rute aktif (contoh: `Beranda • Rokok HS Lhokseumawe`, `Masuk Portal • Rokok HS`, `Keuangan & PSAK • Rokok HS`).
5. **Auth & RBAC Route Guard Otomatis:** Akses langsung ke rute terproteksi (mis. `/hs/keuangan`) saat belum login otomatis diarahkan ke `/hs/masuk?redirect=/hs/keuangan`, lalu dikembalikan ke modul tujuan setelah login berhasil.
6. **Kompatibilitas Penuh Lazy Loading (`deferred as`):** Rute `/hs/masuk`, `/hs/daftar`, dan shell ERP `/hs/ringkasan`..`/hs/pengaturan` tetap mempertahankan pemuatan bertahap (`loadLibrary()`) sehingga *initial load* `/hs/beranda` tetap ringan.

---

### 12.2 Peta Rute Resmi (URL Taxonomy Standar Korporasi)

Domain & base path GitHub Pages: `https://nazarulqudritrkj.github.io/hs/` *(dengan `<base href="/hs/">` di `web/index.html`)*.

#### A. Rute Publik (*Landing & Brand Showcase*)
| URL Path | Tujuan Halaman / Bagian | Judul Tab Dinamis (`<title>`) | Keterangan Perilaku |
| :--- | :--- | :--- | :--- |
| `/hs/` → redirect ke `/hs/beranda` | Root Entry | `Beranda • Rokok HS Lhokseumawe` | Pengalihan otomatis agar path root tampil bersih & konsisten (`replace`). |
| `/hs/beranda` | Halaman Utama Korporasi | `Beranda • Rokok HS Lhokseumawe` | Hero section, pratinjau telemetri live, dan ringkasan sistem terpadu. |
| `/hs/sejarah` | Bagian Sejarah Perusahaan | `Sejarah Kami • Rokok HS Lhokseumawe` | Membuka halaman publik lalu *smooth-scroll* otomatis ke bagian **Sejarah**. |
| `/hs/visi-misi` | Bagian Visi & Misi | `Visi & Misi • Rokok HS Lhokseumawe` | Membuka halaman publik lalu *smooth-scroll* otomatis ke bagian **Visi & Misi**. |
| `/hs/produk` | Katalog Produk HS (21+) | `Produk Resmi • Rokok HS Lhokseumawe` | Membuka halaman publik lalu *smooth-scroll* ke katalog SKM/SKT. |
| `/hs/faq` | Tanya Jawab & Kepatuhan | `FAQ • Rokok HS Lhokseumawe` | Membuka halaman publik lalu *smooth-scroll* ke bagian **FAQ**. |

#### B. Rute Autentikasi & Kemitraan
| URL Path | Tujuan Halaman | Judul Tab Dinamis (`<title>`) | Keterangan Perilaku |
| :--- | :--- | :--- | :--- |
| `/hs/masuk` *(opsional `?redirect=...`)* | Portal Login Multi-Peran | `Masuk Portal • Rokok HS Lhokseumawe` | Memuat `auth_feature` secara deferred; jika sudah login otomatis redirect ke `/hs/ringkasan`. |
| `/hs/daftar` | Formulir Registrasi Mitra/Staf | `Daftar Mitra • Rokok HS Lhokseumawe` | Membuka tab Registrasi di `AuthPage` lengkap dengan pilihan wilayah Lhokseumawe. |

#### C. Rute Workspace ERP Terautentikasi (Wajib Login + RBAC)
| URL Path | `AppModule` Terkait | Judul Tab Dinamis (`<title>`) | Keterangan Perilaku |
| :--- | :--- | :--- | :--- |
| `/hs/ringkasan` | `AppModule.dashboard` | `Ringkasan • Rokok HS ERP` | Dashboard eksekutif KPI Lhokseumawe & status live Dynamic Island. |
| `/hs/distribusi` | `AppModule.distribution` | `Distribusi • Rokok HS ERP` | Manajemen outlet, Sales Order, Credit Limit Guard, & retur barang. |
| `/hs/logistik` | `AppModule.logistics` | `Logistik & WMS • Rokok HS ERP` | Gudang multi-lokasi, batch pita cukai FEFO, Surat Jalan (DO), POD & biaya armada. |
| `/hs/keuangan` | `AppModule.finance` | `Keuangan & PSAK • Rokok HS ERP` | Buku besar double-entry Auto-Jurnal, Aging AR, rekonsiliasi BSI/Bank Aceh & ekspor CSV. |
| `/hs/portal` | `AppModule.branding` | `Portal Brand • Rokok HS ERP` | Katalog internal 21+ & verifikasi pengajuan mitra baru. |
| `/hs/pengaturan` | `AppModule.settings` | `Pengaturan & Aksesibilitas • Rokok HS ERP` | Kontrol skala teks (hingga 200%), kontras tinggi, bahasa ID/EN, & preferensi gerak. |
| `/hs/*` (rute tidak dikenal) | Halaman 404 Terpandu | `Halaman Tidak Ditemukan • Rokok HS` | Menampilkan halaman *Light Island 404* rapi dengan tombol kembali ke `/hs/beranda` atau `/hs/ringkasan`. |

---

### 12.3 Arsitektur Teknis Implementasi di Flutter Web & GitHub Pages

1. **Strategi URL Tanpa `#` (`PathUrlStrategy`):**
   - Panggil `usePathUrlStrategy()` (dari `package:flutter_web_plugins/url_strategy.dart` melalui conditional import agar tetap kompilasi bersih di Android/Desktop/Test) sebelum `runApp(...)`.
   - Keuntungan: tidak menambah dependensi pihak ketiga yang berat bila memilih `RouterDelegate` + `RouteInformationParser` bawaan Flutter, atau menggunakan `go_router` jika membutuhkan nested shell routes yang deklaratif.
2. **Pilihan Implementasi Router (`lib/app/router/`):**
   - **Opsi Direkomendasikan (Zero-Bloat / Bundle Optimal): `HsRouterDelegate` + `HsRouteParser` Native Flutter + `RoutePath` Typed Enum/Class:**
     - Menghindari tambahan ukuran bundle JS/WASM dari paket eksternal sambil tetap mendukung `MaterialApp.router`, sinkronisasi dua arah dengan `AppUiController`, `DeferredRouteSplash`, query parameter `?redirect=...`, serta widget `Title(...)` per rute.
   - **Opsi Alternatif (`go_router`):**
     - Cocok apabila ke depan akan menambah banyak sub-rute detail berbasis parameter ID (mis. `/hs/logistik/do/:code` atau `/hs/distribusi/outlet/:id`).
3. **Perlindungan Hard-Refresh (`F5`) pada GitHub Pages:**
   - GitHub Pages adalah hosting statis yang mengembalikan `404.html` saat pengguna me-refresh langsung sub-path seperti `/hs/beranda` atau `/hs/keuangan`.
   - Workflow `.github/workflows/deploy_web.yml` saat ini sudah menjalankan:
     ```bash
     flutter build web --release --base-href /hs/
     cp build/web/index.html build/web/404.html
     ```
   - **Penyempurnaan Tambahan agar 100% Bebas Kendala di Semua Browser:**
     - Pastikan seluruh referensi aset di `web/index.html` (`favicon.png`, `icons/Icon-192.png`, `manifest.json`, `flutter_bootstrap.js`) bersifat relatif terhadap `<base href="/hs/">` (saat ini sudah relatif ✅) sehingga tetap termuat benar meskipun browser sedang membuka sub-path `/hs/beranda` atau `/hs/logistik`.
     - Tambahkan pemulihan sesi Supabase (`restoreSession`) sebelum router mengevaluasi *Auth Guard* agar saat pengguna menekan `F5` di `/hs/keuangan`, sesi login tidak langsung terlempar ke `/hs/masuk` sebelum pengecekan sesi selesai.
4. **Integrasi Scroll Anchor untuk Seksi Landing Page:**
   - Rute `/hs/sejarah`, `/hs/visi-misi`, `/hs/produk`, dan `/hs/faq` tetap me-render `LandingPortalPage` tanpa duplikasi halaman, lalu memicu `Scrollable.ensureVisible(...)` ke `GlobalKey` seksi terkait dan memperbarui URL browser saat tab navigasi atas diklik.
   - Saat pengguna menekan tombol *Masuk* / *Daftar* di top bar, URL langsung berubah ke `/hs/masuk` atau `/hs/daftar`; saat berpindah modul di `AdaptiveShell` atau `DynamicIslandBar`, URL langsung berubah ke `/hs/ringkasan`, `/hs/distribusi`, `/hs/logistik`, `/hs/keuangan`, `/hs/portal`, atau `/hs/pengaturan`.

---

### 12.4 Rekomendasi Profesional Tambahan (Opsional Jangka Menengah)

Untuk tingkat korporasi (*Unilever-grade Web Architecture*), selain path routing `/hs/*`, ada 3 peningkatan lanjutan yang sangat disarankan setelah router aktif:
1. **Custom Domain Korporasi (Menggantikan Prefix `/hs/`):** Jika suatu saat menggunakan domain resmi seperti `erp.rokokhs-aceh.id` atau `portal.rokokhs.id` (CNAME ke GitHub Pages / Cloudflare), seluruh path otomatis menjadi lebih bersih lagi: `/beranda`, `/masuk`, `/distribusi`, `/logistik`, `/keuangan` (cukup mengubah `--base-href /`).
2. **Sub-Rute Detail Transaksi (Shareable Operational Links):** Mendukung path detail seperti `/hs/logistik/do/DO-LSM-2602` atau `/hs/keuangan/jurnal/JRN-2026-0001` untuk memudahkan verifikasi antar-divisi melalui link WhatsApp/email internal.
3. **OpenGraph & Meta Tag SEO per Halaman Publik:** Menyediakan metadata `og:title`, `og:description`, dan `og:image` (logo resmi HS) agar saat tautan `/hs/beranda` atau `/hs/daftar` dibagikan di WhatsApp/Telegram, pratinjau kartu tautan tampil profesional.

---

### 12.5 Rencana Kerja Implementasi Router (`Fase 5B — URL Routing & Deep-Linking`)

| Langkah | Target File | Deskripsi Pekerjaan | Kriteria Uji (*Acceptance*) |
| :--- | :--- | :--- | :--- |
| **1** | `lib/app/router/app_route_config.dart` | Definisi typed route (`/beranda`, `/sejarah`, `/visi-misi`, `/produk`, `/faq`, `/masuk`, `/daftar`, `/ringkasan`, `/distribusi`, `/logistik`, `/keuangan`, `/portal`, `/pengaturan`, `/404`) + helper `pageTitle` & `requiresAuth`. | Semua path valid terpetakan 1:1 dengan state controller. |
| **2** | `lib/app/router/url_strategy_*.dart` | Conditional import untuk mengaktifkan `usePathUrlStrategy()` hanya pada target Web (`dart:js_interop` / `flutter_web_plugins`) tanpa mematahkan test VM atau build Android. | `flutter test` dan `flutter build web` lolos tanpa error platform. |
| **3** | `lib/app/router/hs_router_delegate.dart` & `lib/main.dart` | Migrasikan `MaterialApp(home: ...)` ke `MaterialApp.router(...)` + `Title` dinamis + sinkronisasi scroll-anchor & Auth Guard (`?redirect=`). | Klik nav bar langsung mengubah URL `/hs/...`; tombol Back/Forward browser berfungsi normal. |
| **4** | `lib/features/landing/landing_portal_page.dart` & `lib/core/widgets/adaptive_shell.dart` | Pastikan setiap klik menu atas, CTA, tab ERP, dan `DynamicIslandBar` memanggil navigasi rute resmi. | Tidak ada transisi halaman yang meninggalkan URL tertinggal di `/hs/`. |
| **5** | `test/widget_test.dart` & `build/web` | Tambah *widget test* parsing & navigasi rute (public routes, auth guard redirect, module sync, 404 fallback) + uji `F5` refresh di sub-path GitHub Pages. | `flutter analyze` 0 isu, seluruh unit/widget test lulus, dan `https://nazarulqudritrkj.github.io/hs/beranda` terbuka mulus setelah deploy. |

---

## 13. Penyempurnaan Beranda Korporasi (*Unilever-Grade Corporate Brand Portal*)

### 13.1 Pembersihan Elemen Teknis dari Halaman Publik

Sesuai prinsip desain korporasi modern (setara situs perusahaan global seperti Unilever), halaman beranda publik (`/hs/beranda`) difokuskan murni pada **kekuatan identitas brand, kepercayaan korporasi, sejarah, visi/misi, etalase produk 21+, dan akses kemitraan**, tanpa mengekspos konsep atau metrik internal operasional ERP:

- **Dihapus dari Beranda Publik:**
  1. Widget **"Pratinjau Digital Live"** (tab `Kecamatan`, `Armada`, `Auto-Jurnal`, indikator `LIVE SYNC`, dan grafik persentase target).
  2. Deretan kartu metrik teknis hero (**`Pelacakan Cukai / FEFO & Batch`**, **`Bungkus ↔ Slop ↔ Bal ↔ Karton`**, **`Keuangan Syariah`**, **`97.4% OTIF`**) serta label jargon teknis (`Audit Pita Cukai FEFO`, `Standar Akuntansi PSAK`) di bagian pembuka publik.
- **Dipertahankan Tetap Lengkap di Workspace Terautentikasi (`/hs/ringkasan`, `/hs/distribusi`, `/hs/logistik`, `/hs/keuangan`):**
  Seluruh modul operasional—WMS gudang multi-lokasi, konversi satuan, pelacakan batch cukai FEFO, Surat Jalan/POD GPS, dan pembukuan Auto-Jurnal BSI/Bank Aceh—berjalan penuh di dalam sistem ERP setelah pengguna login.

### 13.2 Narasi Resmi "Rokok HS — Berani Kita Beda" & Pilar Korporasi

Beranda publik kini menampilkan kartu sorotan editorial **`HsHeroBrandArtwork`** tanpa pemotongan sisi (*uncropped crest showcase*) dan 3 pilar nilai korporasi yang bersih:

1. **Filosofi "Berani Kita Beda":**
   *Bukan sekadar slogan—melainkan komitmen Rokok HS untuk tampil autentik dalam racikan tembakau dan cengkeh pilihan, konsisten menjaga mutu di setiap kemasan, serta membangun kemitraan usaha yang transparan dan berintegritas di Kota Lhokseumawe.*
2. **Tiga Pilar Utama Perusahaan di Beranda:**
   - **Karakter & Mutu Terjaga:** Racikan pilihan yang menjaga konsistensi cita rasa, aroma khas, dan standar kemasan terbaik.
   - **Jaringan Resmi Lhokseumawe:** Mendukung agen dan toko mitra resmi di Banda Sakti, Muara Dua, Muara Satu, hingga Blang Mangat.
   - **Tata Kelola Perusahaan Modern:** Didukung ekosistem perusahaan terintegrasi untuk menjamin transparansi layanan, kejelasan pasokan, dan keandalan kemitraan.




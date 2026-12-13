# Sistem Terintegrasi Distribusi, Keuangan & Logistik — Rokok HS (Kota Lhokseumawe, Aceh)

Platform web terintegrasi untuk operasional **Branding Rokok HS Provinsi Aceh, Kota Lhokseumawe** (*Distribusi, Logistik WMS & Keuangan PSAK/IFRS*).

## Tautan Repositori & Hosting
- **Repository GitHub:** `https://github.com/nazarulqudritrkj/hs.git`
- **GitHub Pages Hosting (setelah workflow aktif):** `https://nazarulqudritrkj.github.io/hs/`
- **Dokumentasi Implementation Plan:** [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md)

## Menjalankan Secara Lokal
```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Setup Database Supabase & Akun Dummy (All-in-One)
1. Jalankan **1 file SQL terpadu** [supabase/migrations/001_rokok_hs_final_all_in_one.sql](supabase/migrations/001_rokok_hs_final_all_in_one.sql) di **Supabase SQL Editor** (sudah mencakup seluruh tabel Distribusi, Logistik WMS/FEFO, Keuangan PSAK, RLS, Storage POD, dan data dummy Kota Lhokseumawe).
2. Jalankan skrip pembuatan 6 akun dummy dengan Secret Key melalui environment variable:
   ```powershell
   $env:SUPABASE_URL = "https://vliiessqhibopoxhweff.supabase.co"
   $env:SUPABASE_SECRET_KEY = "<SECRET_KEY_ANDA>"
   .\scripts\provision_dummy_users.ps1
   ```
3. Aktifkan **Settings → Pages → Source: GitHub Actions** di repositori GitHub untuk publikasi otomatis.

<#
.SYNOPSIS
  Membuat 6 akun dummy percobaan pada Supabase Auth untuk sistem Rokok HS Lhokseumawe.
.DESCRIPTION
  Skrip ini membaca SUPABASE_URL dan SUPABASE_SECRET_KEY dari environment variable
  agar Secret Key tidak pernah tersimpan di dalam repositori atau kode frontend.
.EXAMPLE
  $env:SUPABASE_URL = "https://vliiessqhibopoxhweff.supabase.co"
  $env:SUPABASE_SECRET_KEY = "sb_secret_..."
  .\scripts\provision_dummy_users.ps1
#>

param(
  [string]$SupabaseUrl = $env:SUPABASE_URL,
  [string]$SecretKey = $env:SUPABASE_SECRET_KEY
)

if ([string]::IsNullOrWhiteSpace($SupabaseUrl)) {
  $SupabaseUrl = "https://vliiessqhibopoxhweff.supabase.co"
}

if ([string]::IsNullOrWhiteSpace($SecretKey)) {
  Write-Error "SUPABASE_SECRET_KEY belum diset. Jalankan: `$env:SUPABASE_SECRET_KEY = '<secret-key-anda>' lalu ulangi."
  exit 1
}

$AdminEndpoint = "$($SupabaseUrl.TrimEnd('/'))/auth/v1/admin/users"
$Headers = @{
  "apikey"        = $SecretKey
  "Authorization" = "Bearer $SecretKey"
  "Content-Type"  = "application/json"
}

$DummyUsers = @(
  @{
    email         = "owner@rokokhs-aceh.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "Teuku Faisal"
      business_name = "Kantor Cabang Utama Rokok HS"
      role_code     = "owner"
      role_title    = "Owner / Direktur"
      district      = "Banda Sakti"
      phone         = "081265000001"
    }
  },
  @{
    email         = "keuangan@rokokhs-aceh.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "Cut Nyak Dhien"
      business_name = "Divisi Keuangan & Akuntansi HS"
      role_code     = "manajer_keuangan"
      role_title    = "Manajer Keuangan"
      district      = "Banda Sakti"
      phone         = "081265000002"
    }
  },
  @{
    email         = "gudang@rokokhs-aceh.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "Bang Rasyid"
      business_name = "Gudang Induk Lhokseumawe"
      role_code     = "admin_gudang"
      role_title    = "Admin Gudang"
      district      = "Muara Satu"
      phone         = "081265000003"
    }
  },
  @{
    email         = "sales.lsm@rokokhs-aceh.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "Rahmat Saputra"
      business_name = "Tim Sales Kanvas Lhokseumawe"
      role_code     = "sales_kanvas"
      role_title    = "Sales Kanvas"
      district      = "Muara Dua"
      phone         = "081265000004"
    }
  },
  @{
    email         = "driver.hs@rokokhs-aceh.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "M. Iqbal"
      business_name = "Armada Logistik BL-8821-HS"
      role_code     = "driver_logistik"
      role_title    = "Driver Logistik"
      district      = "Blang Mangat"
      phone         = "081265000005"
    }
  },
  @{
    email         = "agen.pase@toko.id"
    password      = "HS@Lhokseumawe2026!"
    email_confirm = $true
    user_metadata = @{
      full_name     = "H. Sulaiman"
      business_name = "UD Sejahtera Mandiri"
      role_code     = "mitra_agen"
      role_title    = "Mitra Agen"
      district      = "Banda Sakti"
      phone         = "081265000006"
    }
  }
)

Write-Host "Memulai pembuatan akun dummy Supabase pada $SupabaseUrl ..." -ForegroundColor Cyan

foreach ($User in $DummyUsers) {
  $Body = $User | ConvertTo-Json -Depth 5
  try {
    $Response = Invoke-RestMethod -Method Post -Uri $AdminEndpoint -Headers $Headers -Body $Body
    Write-Host "[OK] Akun dibuat: $($User.email) ($($User.user_metadata.role_title)) - ID: $($Response.id)" -ForegroundColor Green
  }
  catch {
    $StatusCode = $_.Exception.Response.StatusCode.value__
    if ($StatusCode -eq 422 -or $StatusCode -eq 409) {
      Write-Host "[SKIP] Akun sudah ada: $($User.email)" -ForegroundColor Yellow
    }
    else {
      Write-Warning "[GAGAL] $($User.email): $($_.Exception.Message)"
    }
  }
}

Write-Host "Selesai. Silakan login di aplikasi menggunakan password: HS@Lhokseumawe2026!" -ForegroundColor Cyan

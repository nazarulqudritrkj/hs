-- ============================================================================
-- ROKOK HS PROVINSI ACEH — KOTA LHOKSEUMAWE
-- FINAL ALL-IN-ONE DATABASE SCHEMA, RLS POLICIES, TRIGGERS & DUMMY SEED DATA
-- Target: Supabase PostgreSQL 15+ (Distribusi, Logistik WMS/FEFO, & Keuangan)
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. MASTER WILAYAH & PROFIL PENGGUNA (RBAC)
-- ----------------------------------------------------------------------------
create table if not exists public.districts (
  code text primary key,
  name text not null,
  city text not null default 'Kota Lhokseumawe',
  province text not null default 'Aceh',
  is_core_zone boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  business_name text not null default 'Cabang Rokok HS Lhokseumawe',
  role_code text not null default 'mitra_agen'
    check (role_code in ('owner', 'manajer_keuangan', 'admin_gudang', 'sales_kanvas', 'driver_logistik', 'mitra_agen', 'auditor')),
  role_title text not null default 'Mitra Agen',
  district text not null default 'Banda Sakti',
  phone text,
  is_age_verified boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id, email, full_name, business_name, role_code, role_title, district, phone
  )
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'full_name', split_part(coalesce(new.email, 'User'), '@', 1)),
    coalesce(new.raw_user_meta_data->>'business_name', 'Cabang Rokok HS Lhokseumawe'),
    coalesce(new.raw_user_meta_data->>'role_code', 'mitra_agen'),
    coalesce(new.raw_user_meta_data->>'role_title', 'Mitra Agen'),
    coalesce(new.raw_user_meta_data->>'district', 'Banda Sakti'),
    new.raw_user_meta_data->>'phone'
  )
  on conflict (id) do update set
    full_name = excluded.full_name,
    business_name = excluded.business_name,
    role_code = excluded.role_code,
    role_title = excluded.role_title,
    district = excluded.district,
    phone = excluded.phone,
    updated_at = now();
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ----------------------------------------------------------------------------
-- 2. MASTER PRODUK ROKOK HS & KONVERSI SATUAN
-- ----------------------------------------------------------------------------
create table if not exists public.products (
  sku text primary key,
  name text not null,
  category text not null,
  sticks_per_pack integer not null default 16,
  packs_per_slop integer not null default 10,
  slops_per_bal integer not null default 20,
  bals_per_karton integer not null default 4,
  excise_year integer not null default 2026,
  wholesale_price_per_pack_idr numeric(14,2) not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 3. LOGISTIK, GUDANG MULTI-LOKASI, BATCH PITA CUKAI (FEFO) & ARMADA
-- ----------------------------------------------------------------------------
create table if not exists public.warehouses (
  code text primary key,
  name text not null,
  warehouse_type text not null check (warehouse_type in ('main', 'van_stock', 'quarantine')),
  district text not null,
  total_packs integer not null default 0 check (total_packs >= 0),
  status_label text not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.inventory_batches (
  id uuid primary key default gen_random_uuid(),
  warehouse_code text not null references public.warehouses(code),
  product_sku text not null references public.products(sku),
  batch_code text not null,
  excise_stamp_year integer not null default 2026,
  qty_packs integer not null check (qty_packs >= 0),
  received_at date not null default current_date,
  created_at timestamptz not null default now(),
  unique (warehouse_code, product_sku, batch_code)
);

create table if not exists public.fleet_expenses (
  id uuid primary key default gen_random_uuid(),
  fleet_plate text not null,
  category text not null check (category in ('BBM', 'Uang Jalan', 'Servis Armada', 'Retribusi')),
  district text not null,
  amount_idr numeric(14,2) not null check (amount_idr > 0),
  notes text,
  recorded_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 4. DISTRIBUSI, OUTLET, SALES ORDER, SURAT JALAN (DO), POD & RETUR
-- ----------------------------------------------------------------------------
create table if not exists public.outlets (
  code text primary key,
  name text not null,
  tier text not null check (tier in ('Agen Resmi', 'Grosir', 'Semi-Grosir', 'Toko Ritel')),
  district text not null,
  phone text,
  credit_limit_idr numeric(14,2) not null default 25000000,
  receivable_balance_idr numeric(14,2) not null default 0,
  aging_bucket text not null default '0-7 Hari',
  created_at timestamptz not null default now()
);

create table if not exists public.sales_orders (
  code text primary key,
  outlet_code text references public.outlets(code),
  outlet_name text not null,
  district text not null,
  product_sku text references public.products(sku),
  qty_packs integer not null check (qty_packs > 0),
  bonus_packs integer not null default 0 check (bonus_packs >= 0),
  total_amount_idr numeric(14,2) not null check (total_amount_idr >= 0),
  payment_method text not null default 'Kredit Tempo' check (payment_method in ('Tunai', 'Transfer BSI', 'Bank Aceh Syariah', 'Kredit Tempo')),
  approval_status text not null default 'approved' check (approval_status in ('approved', 'credit_hold', 'fulfilled')),
  created_at timestamptz not null default now()
);

create table if not exists public.delivery_orders (
  code text primary key,
  outlet_code text references public.outlets(code),
  outlet_name text not null,
  district text not null,
  product_sku text references public.products(sku),
  qty_packs integer not null check (qty_packs > 0),
  amount_idr numeric(14,2) not null check (amount_idr >= 0),
  fleet_plate text not null default 'BL-8821-HS',
  batch_code text,
  status_code text not null check (status_code in ('delivered_posted', 'in_transit', 'awaiting_settlement', 'credit_review')),
  status_label text not null,
  pod_receiver_name text,
  pod_gps_coords text,
  pod_notes text,
  pod_photo_url text,
  pod_verified_at timestamptz,
  created_at timestamptz not null default now()
);

-- Ensure columns exist if upgrading from an earlier 001 installation
alter table public.outlets
  add column if not exists aging_bucket text not null default '0-7 Hari';

alter table public.delivery_orders
  add column if not exists batch_code text,
  add column if not exists pod_receiver_name text,
  add column if not exists pod_gps_coords text,
  add column if not exists pod_notes text,
  add column if not exists pod_photo_url text;

create table if not exists public.sales_returns (
  id uuid primary key default gen_random_uuid(),
  return_code text not null unique,
  outlet_code text references public.outlets(code),
  outlet_name text not null,
  district text not null,
  product_sku text references public.products(sku),
  qty_packs integer not null check (qty_packs > 0),
  credit_note_idr numeric(14,2) not null check (credit_note_idr >= 0),
  reason text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.partner_applications (
  id uuid primary key default gen_random_uuid(),
  store_name text not null,
  pic_name text,
  phone text not null,
  district text not null,
  status text not null default 'pending_review',
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 5. KEUANGAN, DOUBLE-ENTRY LEDGER (PSAK/IFRS) & AUDIT LOG
-- ----------------------------------------------------------------------------
create table if not exists public.ledger_accounts (
  account_code text primary key,
  account_name text not null,
  account_type text not null check (account_type in ('asset', 'liability', 'equity', 'revenue', 'expense')),
  institution_hint text,
  current_balance_idr numeric(16,2) not null default 0
);

create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  reference_no text not null unique,
  entry_date date not null default current_date,
  description text not null,
  source_module text not null check (source_module in ('distribution', 'logistics', 'finance')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.journal_lines (
  id uuid primary key default gen_random_uuid(),
  journal_id uuid not null references public.journal_entries(id) on delete cascade,
  account_code text not null references public.ledger_accounts(account_code),
  debit_idr numeric(16,2) not null default 0 check (debit_idr >= 0),
  credit_idr numeric(16,2) not null default 0 check (credit_idr >= 0)
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_email text,
  action_name text not null,
  module_name text not null,
  details text,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 6. ROW-LEVEL SECURITY (RLS) & STORAGE BUCKET POD
-- ----------------------------------------------------------------------------
alter table public.districts enable row level security;
alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.warehouses enable row level security;
alter table public.inventory_batches enable row level security;
alter table public.fleet_expenses enable row level security;
alter table public.outlets enable row level security;
alter table public.sales_orders enable row level security;
alter table public.delivery_orders enable row level security;
alter table public.sales_returns enable row level security;
alter table public.partner_applications enable row level security;
alter table public.ledger_accounts enable row level security;
alter table public.journal_entries enable row level security;
alter table public.journal_lines enable row level security;
alter table public.audit_logs enable row level security;

-- Public read/submit for Landing Page & Partner Applications
drop policy if exists "Public can read districts" on public.districts;
create policy "Public can read districts" on public.districts for select to anon, authenticated using (true);

drop policy if exists "Public can read active products" on public.products;
create policy "Public can read active products" on public.products for select to anon, authenticated using (is_active = true);

drop policy if exists "Anyone can submit partner application" on public.partner_applications;
create policy "Anyone can submit partner application" on public.partner_applications for insert to anon, authenticated with check (true);

-- Authenticated User Profiles
drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles for select to authenticated using (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles for update to authenticated using (auth.uid() = id);

-- Authenticated WMS & Logistics
drop policy if exists "Authenticated read warehouses" on public.warehouses;
create policy "Authenticated read warehouses" on public.warehouses for select to authenticated using (true);
drop policy if exists "Authenticated update warehouses" on public.warehouses;
create policy "Authenticated update warehouses" on public.warehouses for update to authenticated using (true);

drop policy if exists "Authenticated read batches" on public.inventory_batches;
create policy "Authenticated read batches" on public.inventory_batches for select to authenticated using (true);
drop policy if exists "Authenticated insert batches" on public.inventory_batches;
create policy "Authenticated insert batches" on public.inventory_batches for insert to authenticated with check (true);
drop policy if exists "Authenticated update batches" on public.inventory_batches;
create policy "Authenticated update batches" on public.inventory_batches for update to authenticated using (true);

drop policy if exists "Authenticated read fleet expenses" on public.fleet_expenses;
create policy "Authenticated read fleet expenses" on public.fleet_expenses for select to authenticated using (true);
drop policy if exists "Authenticated insert fleet expenses" on public.fleet_expenses;
create policy "Authenticated insert fleet expenses" on public.fleet_expenses for insert to authenticated with check (true);

-- Authenticated Distribution, Outlets, SO, DO & Returns
drop policy if exists "Authenticated read outlets" on public.outlets;
create policy "Authenticated read outlets" on public.outlets for select to authenticated using (true);
drop policy if exists "Authenticated update outlets" on public.outlets;
create policy "Authenticated update outlets" on public.outlets for update to authenticated using (true);

drop policy if exists "Authenticated read sales orders" on public.sales_orders;
create policy "Authenticated read sales orders" on public.sales_orders for select to authenticated using (true);
drop policy if exists "Authenticated insert sales orders" on public.sales_orders;
create policy "Authenticated insert sales orders" on public.sales_orders for insert to authenticated with check (true);

drop policy if exists "Authenticated read delivery orders" on public.delivery_orders;
create policy "Authenticated read delivery orders" on public.delivery_orders for select to authenticated using (true);
drop policy if exists "Authenticated insert delivery orders" on public.delivery_orders;
create policy "Authenticated insert delivery orders" on public.delivery_orders for insert to authenticated with check (true);
drop policy if exists "Authenticated update delivery orders" on public.delivery_orders;
create policy "Authenticated update delivery orders" on public.delivery_orders for update to authenticated using (true);

drop policy if exists "Authenticated read sales returns" on public.sales_returns;
create policy "Authenticated read sales returns" on public.sales_returns for select to authenticated using (true);
drop policy if exists "Authenticated insert sales returns" on public.sales_returns;
create policy "Authenticated insert sales returns" on public.sales_returns for insert to authenticated with check (true);

-- Authenticated Finance & Audit
drop policy if exists "Authenticated read ledger accounts" on public.ledger_accounts;
create policy "Authenticated read ledger accounts" on public.ledger_accounts for select to authenticated using (true);
drop policy if exists "Authenticated update ledger accounts" on public.ledger_accounts;
create policy "Authenticated update ledger accounts" on public.ledger_accounts for update to authenticated using (true);

drop policy if exists "Authenticated read journal entries" on public.journal_entries;
create policy "Authenticated read journal entries" on public.journal_entries for select to authenticated using (true);
drop policy if exists "Authenticated insert journal entries" on public.journal_entries;
create policy "Authenticated insert journal entries" on public.journal_entries for insert to authenticated with check (true);

drop policy if exists "Authenticated read journal lines" on public.journal_lines;
create policy "Authenticated read journal lines" on public.journal_lines for select to authenticated using (true);
drop policy if exists "Authenticated insert journal lines" on public.journal_lines;
create policy "Authenticated insert journal lines" on public.journal_lines for insert to authenticated with check (true);

drop policy if exists "Authenticated read audit logs" on public.audit_logs;
create policy "Authenticated read audit logs" on public.audit_logs for select to authenticated using (true);
drop policy if exists "Authenticated insert audit logs" on public.audit_logs;
create policy "Authenticated insert audit logs" on public.audit_logs for insert to authenticated with check (true);

-- Storage bucket for Proof of Delivery photos
insert into storage.buckets (id, name, public)
values ('pod-photos', 'pod-photos', false)
on conflict (id) do nothing;

drop policy if exists "Authenticated upload POD photos" on storage.objects;
create policy "Authenticated upload POD photos"
  on storage.objects for insert to authenticated with check (bucket_id = 'pod-photos');

drop policy if exists "Authenticated read POD photos" on storage.objects;
create policy "Authenticated read POD photos"
  on storage.objects for select to authenticated using (bucket_id = 'pod-photos');

-- ----------------------------------------------------------------------------
-- 7. DATA DUMMY LENGKAP PERCOBAAN ROKOK HS KOTA LHOKSEUMAWE
-- ----------------------------------------------------------------------------
insert into public.districts (code, name, is_core_zone) values
  ('LSM-BS', 'Banda Sakti', true),
  ('LSM-MD', 'Muara Dua', true),
  ('LSM-MS', 'Muara Satu', true),
  ('LSM-BM', 'Blang Mangat', true),
  ('ACU-01', 'Aceh Utara', false)
on conflict (code) do nothing;

insert into public.products (sku, name, category, sticks_per_pack, packs_per_slop, slops_per_bal, bals_per_karton, wholesale_price_per_pack_idr) values
  ('HS-FB-16', 'HS Filter Bold 16', 'SKM Full Flavor', 16, 10, 10, 4, 24000),
  ('HS-KK-12', 'HS Kretek Klasik 12', 'SKT Klasik', 12, 10, 20, 4, 18500),
  ('HS-ML-16', 'HS Mild Light 16', 'SKM Low Tar', 16, 10, 10, 4, 25500)
on conflict (sku) do nothing;

insert into public.warehouses (code, name, warehouse_type, district, total_packs, status_label) values
  ('WH-LSM-MAIN', 'Gudang Induk Lhokseumawe', 'main', 'Banda Sakti', 38400, 'Batch Cukai 2026-B1 • FEFO Aktif'),
  ('VAN-BL8821', 'Stok Berjalan Armada BL-8821-HS', 'van_stock', 'Muara Dua', 4800, 'Dalam pengiriman ke Muara Dua'),
  ('WH-LSM-RET', 'Gudang Karantina / Retur', 'quarantine', 'Banda Sakti', 320, 'Menunggu verifikasi nota kredit')
on conflict (code) do nothing;

insert into public.inventory_batches (warehouse_code, product_sku, batch_code, excise_stamp_year, qty_packs, received_at) values
  ('WH-LSM-MAIN', 'HS-FB-16', 'BKC-2026-B1-01', 2026, 22400, '2026-12-01'),
  ('WH-LSM-MAIN', 'HS-KK-12', 'BKC-2026-B1-02', 2026, 16000, '2026-12-04'),
  ('VAN-BL8821', 'HS-FB-16', 'BKC-2026-B1-01', 2026, 4800, '2026-12-05')
on conflict (warehouse_code, product_sku, batch_code) do nothing;

insert into public.outlets (code, name, tier, district, phone, credit_limit_idr, receivable_balance_idr, aging_bucket) values
  ('OUT-BS-01', 'UD Sejahtera Mandiri', 'Agen Resmi', 'Banda Sakti', '081265110001', 75000000, 0, '0-7 Hari'),
  ('OUT-MD-02', 'Toko Grosir Makmur', 'Grosir', 'Muara Dua', '081265110002', 80000000, 57600000, '8-14 Hari'),
  ('OUT-MS-03', 'Agen Pase Jaya', 'Agen Resmi', 'Muara Satu', '081265110003', 60000000, 19200000, '0-7 Hari'),
  ('OUT-BM-04', 'Kios Simpang Blang', 'Toko Ritel', 'Blang Mangat', '081265110004', 15000000, 12600000, '15-30 Hari')
on conflict (code) do nothing;

insert into public.sales_orders (code, outlet_code, outlet_name, district, product_sku, qty_packs, bonus_packs, total_amount_idr, payment_method, approval_status) values
  ('SO-LSM-2601', 'OUT-BS-01', 'UD Sejahtera Mandiri', 'Banda Sakti', 'HS-FB-16', 1600, 20, 38400000, 'Transfer BSI', 'fulfilled'),
  ('SO-LSM-2602', 'OUT-MD-02', 'Toko Grosir Makmur', 'Muara Dua', 'HS-FB-16', 2400, 30, 57600000, 'Kredit Tempo', 'approved'),
  ('SO-LSM-2603', 'OUT-MS-03', 'Agen Pase Jaya', 'Muara Satu', 'HS-FB-16', 800, 10, 19200000, 'Transfer BSI', 'approved')
on conflict (code) do nothing;

insert into public.delivery_orders (code, outlet_code, outlet_name, district, product_sku, qty_packs, amount_idr, fleet_plate, batch_code, status_code, status_label) values
  ('DO-LSM-2601', 'OUT-BS-01', 'UD Sejahtera Mandiri', 'Banda Sakti', 'HS-FB-16', 1600, 38400000, 'BL-8821-HS', 'BKC-2026-B1-01', 'delivered_posted', 'Terkirim & Terjurnal'),
  ('DO-LSM-2602', 'OUT-MD-02', 'Toko Grosir Makmur', 'Muara Dua', 'HS-FB-16', 2400, 57600000, 'BL-8821-HS', 'BKC-2026-B1-01', 'in_transit', 'Dalam Armada (68%)'),
  ('DO-LSM-2603', 'OUT-MS-03', 'Agen Pase Jaya', 'Muara Satu', 'HS-FB-16', 800, 19200000, 'BL-8822-HS', 'BKC-2026-B1-01', 'awaiting_settlement', 'Menunggu Setoran BSI'),
  ('DO-LSM-2604', 'OUT-BM-04', 'Kios Simpang Blang', 'Blang Mangat', 'HS-FB-16', 400, 9600000, 'BL-8822-HS', 'BKC-2026-B1-02', 'credit_review', 'Perlu Review Kredit')
on conflict (code) do nothing;

insert into public.fleet_expenses (fleet_plate, category, district, amount_idr, notes)
select v.fleet_plate, v.category, v.district, v.amount_idr, v.notes
from (
  values
    ('BL-8821-HS', 'BBM', 'Muara Dua', 350000::numeric, 'Pengisian Solar rute Banda Sakti - Cunda - Muara Dua'),
    ('BL-8821-HS', 'Uang Jalan', 'Muara Dua', 150000::numeric, 'Uang jalan harian driver & helper armada'),
    ('BL-8822-HS', 'Servis Armada', 'Banda Sakti', 480000::numeric, 'Ganti oli dan pengecekan rem berkala')
) as v(fleet_plate, category, district, amount_idr, notes)
where not exists (select 1 from public.fleet_expenses);

insert into public.ledger_accounts (account_code, account_name, account_type, institution_hint, current_balance_idr) values
  ('1101', 'Kas Operasional Lhokseumawe', 'asset', 'Kas Tunai', 28500000),
  ('1102', 'Bank Syariah Indonesia (BSI)', 'asset', 'BSI Cabang Lhokseumawe', 182450000),
  ('1103', 'Bank Aceh Syariah', 'asset', 'Bank Aceh Syariah', 66300000),
  ('1201', 'Piutang Usaha Mitra', 'asset', 'Piutang Dagang', 89400000),
  ('1301', 'Persediaan Rokok HS (Cukai)', 'asset', 'Gudang Lhokseumawe', 921600000),
  ('2101', 'Utang Dagang Pabrik', 'liability', 'Pabrik Pusat', 410000000),
  ('4101', 'Pendapatan Distribusi HS', 'revenue', 'Penjualan Bruto', 524800000),
  ('5101', 'Harga Pokok Penjualan (HPP)', 'expense', 'COGS Cukai & Produk', 410400000)
on conflict (account_code) do nothing;

insert into public.journal_entries (reference_no, description, source_module) values
  ('JRN-2026-0001', 'Penjualan & Serah Terima DO-LSM-2601 UD Sejahtera Mandiri (Pelunasan BSI)', 'finance'),
  ('JRN-2026-0002', 'Pengiriman Kredit DO-LSM-2602 Toko Grosir Makmur (Muara Dua)', 'distribution')
on conflict (reference_no) do nothing;

insert into public.journal_lines (journal_id, account_code, debit_idr, credit_idr)
select j.id, v.account_code, v.debit_idr, v.credit_idr
from public.journal_entries j
cross join (
  values
    ('1102', 38400000::numeric, 0::numeric),
    ('4101', 0::numeric, 38400000::numeric)
) as v(account_code, debit_idr, credit_idr)
where j.reference_no = 'JRN-2026-0001'
  and not exists (select 1 from public.journal_lines jl where jl.journal_id = j.id);

insert into public.journal_lines (journal_id, account_code, debit_idr, credit_idr)
select j.id, v.account_code, v.debit_idr, v.credit_idr
from public.journal_entries j
cross join (
  values
    ('1201', 57600000::numeric, 0::numeric),
    ('4101', 0::numeric, 57600000::numeric)
) as v(account_code, debit_idr, credit_idr)
where j.reference_no = 'JRN-2026-0002'
  and not exists (select 1 from public.journal_lines jl where jl.journal_id = j.id);

-- ----------------------------------------------------------------------------
-- 8. SEED 6 AKUN DUMMY PERCOBAAN LANGSUNG KE SUPABASE AUTH & PROFILES
-- Password standar seluruh akun dummy: HS@Lhokseumawe2026!
-- ----------------------------------------------------------------------------
do $$
declare
  v_user record;
  v_uid uuid;
  v_pw_hash text;
begin
  perform set_config('search_path', 'public, extensions, auth', true);
  v_pw_hash := crypt('HS@Lhokseumawe2026!', gen_salt('bf'));

  for v_user in
    select * from (values
      ('owner@rokokhs-aceh.id',     'Teuku Faisal',   'Kantor Cabang Utama Rokok HS',  'owner',            'Owner / Direktur', 'Banda Sakti',  '081265000001'),
      ('keuangan@rokokhs-aceh.id',  'Cut Nyak Dhien', 'Divisi Keuangan & Akuntansi HS', 'manajer_keuangan', 'Manajer Keuangan', 'Banda Sakti',  '081265000002'),
      ('gudang@rokokhs-aceh.id',    'Bang Rasyid',    'Gudang Induk Lhokseumawe',       'admin_gudang',     'Admin Gudang',     'Muara Satu',   '081265000003'),
      ('sales.lsm@rokokhs-aceh.id', 'Rahmat Saputra', 'Tim Sales Kanvas Lhokseumawe',   'sales_kanvas',     'Sales Kanvas',     'Muara Dua',    '081265000004'),
      ('driver.hs@rokokhs-aceh.id', 'M. Iqbal',       'Armada Logistik BL-8821-HS',     'driver_logistik',  'Driver Logistik',  'Blang Mangat', '081265000005'),
      ('agen.pase@toko.id',         'H. Sulaiman',    'UD Sejahtera Mandiri',           'mitra_agen',       'Mitra Agen',       'Banda Sakti',  '081265000006')
    ) as t(email, full_name, business_name, role_code, role_title, district, phone)
  loop
    select id into v_uid from auth.users where email = v_user.email limit 1;

    if v_uid is null then
      v_uid := gen_random_uuid();
      insert into auth.users (
        instance_id,
        id,
        aud,
        role,
        email,
        encrypted_password,
        email_confirmed_at,
        confirmation_token,
        recovery_token,
        email_change_token_new,
        email_change,
        raw_app_meta_data,
        raw_user_meta_data,
        is_super_admin,
        created_at,
        updated_at
      ) values (
        '00000000-0000-0000-0000-000000000000',
        v_uid,
        'authenticated',
        'authenticated',
        v_user.email,
        v_pw_hash,
        now(),
        '',
        '',
        '',
        '',
        '{"provider":"email","providers":["email"]}'::jsonb,
        jsonb_build_object(
          'full_name', v_user.full_name,
          'business_name', v_user.business_name,
          'role_code', v_user.role_code,
          'role_title', v_user.role_title,
          'district', v_user.district,
          'phone', v_user.phone
        ),
        false,
        now(),
        now()
      );
    else
      update auth.users
      set encrypted_password = v_pw_hash,
          email_confirmed_at = coalesce(email_confirmed_at, now()),
          confirmation_token = coalesce(confirmation_token, ''),
          recovery_token = coalesce(recovery_token, ''),
          email_change_token_new = coalesce(email_change_token_new, ''),
          email_change = coalesce(email_change, ''),
          updated_at = now()
      where id = v_uid;
    end if;

    insert into auth.identities (
      id,
      user_id,
      provider_id,
      identity_data,
      provider,
      last_sign_in_at,
      created_at,
      updated_at
    )
    select
      gen_random_uuid(),
      v_uid,
      v_uid::text,
      jsonb_build_object(
        'sub', v_uid::text,
        'email', v_user.email,
        'email_verified', true,
        'phone_verified', false
      ),
      'email',
      now(),
      now(),
      now()
    where not exists (
      select 1 from auth.identities i
      where i.user_id = v_uid and i.provider = 'email'
    );

    insert into public.profiles (
      id, email, full_name, business_name, role_code, role_title, district, phone
    ) values (
      v_uid, v_user.email, v_user.full_name, v_user.business_name,
      v_user.role_code, v_user.role_title, v_user.district, v_user.phone
    )
    on conflict (id) do update set
      full_name = excluded.full_name,
      business_name = excluded.business_name,
      role_code = excluded.role_code,
      role_title = excluded.role_title,
      district = excluded.district,
      phone = excluded.phone,
      updated_at = now();
  end loop;
end $$;

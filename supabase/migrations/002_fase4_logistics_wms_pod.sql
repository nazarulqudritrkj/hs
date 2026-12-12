-- ============================================================================
-- Rokok HS Provinsi Aceh (Kota Lhokseumawe)
-- Fase 4 Migration: Logistics WMS, FEFO Excise Batches, DO/POD & Fleet Costs
-- ============================================================================

-- 1. Extend delivery_orders for FEFO batch & digital Proof of Delivery (POD)
alter table public.delivery_orders
  add column if not exists batch_code text,
  add column if not exists pod_receiver_name text,
  add column if not exists pod_gps_coords text,
  add column if not exists pod_notes text,
  add column if not exists pod_photo_url text;

-- 2. Fleet operational expenses table
create table if not exists public.fleet_expenses (
  id uuid primary key default gen_random_uuid(),
  fleet_plate text not null,
  category text not null check (category in ('BBM', 'Uang Jalan', 'Servis Armada', 'Retribusi')),
  district text not null,
  amount_idr numeric(14,2) not null check (amount_idr > 0),
  notes text,
  recorded_at timestamptz not null default now()
);

alter table public.fleet_expenses enable row level security;

-- 3. RLS policies for Fase 4 authenticated WMS operations
drop policy if exists "Authenticated update warehouses" on public.warehouses;
create policy "Authenticated update warehouses"
  on public.warehouses for update to authenticated using (true);

drop policy if exists "Authenticated insert batches" on public.inventory_batches;
create policy "Authenticated insert batches"
  on public.inventory_batches for insert to authenticated with check (true);

drop policy if exists "Authenticated update batches" on public.inventory_batches;
create policy "Authenticated update batches"
  on public.inventory_batches for update to authenticated using (true);

drop policy if exists "Authenticated update delivery orders" on public.delivery_orders;
create policy "Authenticated update delivery orders"
  on public.delivery_orders for update to authenticated using (true);

drop policy if exists "Authenticated read fleet expenses" on public.fleet_expenses;
create policy "Authenticated read fleet expenses"
  on public.fleet_expenses for select to authenticated using (true);

drop policy if exists "Authenticated insert fleet expenses" on public.fleet_expenses;
create policy "Authenticated insert fleet expenses"
  on public.fleet_expenses for insert to authenticated with check (true);

-- 4. Optional Supabase Storage bucket for Proof of Delivery (POD) photos
insert into storage.buckets (id, name, public)
values ('pod-photos', 'pod-photos', false)
on conflict (id) do nothing;

drop policy if exists "Authenticated upload POD photos" on storage.objects;
create policy "Authenticated upload POD photos"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'pod-photos');

drop policy if exists "Authenticated read POD photos" on storage.objects;
create policy "Authenticated read POD photos"
  on storage.objects for select to authenticated
  using (bucket_id = 'pod-photos');

-- 5. Seed initial batch_code & fleet expenses for Lhokseumawe
update public.delivery_orders
set batch_code = 'BKC-2026-B1-01'
where batch_code is null;

insert into public.fleet_expenses (fleet_plate, category, district, amount_idr, notes)
select v.fleet_plate, v.category, v.district, v.amount_idr, v.notes
from (
  values
    ('BL-8821-HS', 'BBM', 'Muara Dua', 350000::numeric, 'Pengisian Solar rute Banda Sakti - Cunda - Muara Dua'),
    ('BL-8821-HS', 'Uang Jalan', 'Muara Dua', 150000::numeric, 'Uang jalan harian driver & helper armada'),
    ('BL-8822-HS', 'Servis Armada', 'Banda Sakti', 480000::numeric, 'Ganti oli dan pengecekan rem berkala')
) as v(fleet_plate, category, district, amount_idr, notes)
where not exists (select 1 from public.fleet_expenses);

-- Gadget Grid schema. Run this in Supabase SQL Editor after confirming the project is the intended one.
-- This adds Gadget Grid tables only; it does not delete Church Debt Account data.
-- For an existing Gadget Grid table, the ALTER below adds the new product ID field safely.
create table if not exists public.gadget_grid_products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null default '',
  price numeric(10,2) not null check (price >= 0),
  sku text,
  product_code text unique,
  category text not null default 'Other',
  image_url text,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.gadget_grid_supplier_private (
  product_id uuid primary key references public.gadget_grid_products(id) on delete cascade,
  supplier_name text,
  supplier_url text,
  supplier_cost numeric(10,2),
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  updated_at timestamptz not null default now()
);
alter table public.gadget_grid_products enable row level security;
alter table public.gadget_grid_supplier_private enable row level security;
grant select on public.gadget_grid_products to anon, authenticated;
grant insert, update, delete on public.gadget_grid_products to authenticated;
grant select, insert, update, delete on public.gadget_grid_supplier_private to authenticated;
drop policy if exists "Public read published Gadget Grid products" on public.gadget_grid_products;
create policy "Public read published Gadget Grid products"
on public.gadget_grid_products for select to anon, authenticated
using (published = true or (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admin insert Gadget Grid products" on public.gadget_grid_products;
create policy "Admin insert Gadget Grid products" on public.gadget_grid_products for insert to authenticated
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admin update Gadget Grid products" on public.gadget_grid_products;
create policy "Admin update Gadget Grid products" on public.gadget_grid_products for update to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admin delete Gadget Grid products" on public.gadget_grid_products;
create policy "Admin delete Gadget Grid products" on public.gadget_grid_products for delete to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
drop policy if exists "Admin manage private supplier data" on public.gadget_grid_supplier_private;
create policy "Admin manage private supplier data" on public.gadget_grid_supplier_private
for all to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

alter table public.gadget_grid_products add column if not exists product_code text;
create unique index if not exists gadget_grid_products_product_code_key on public.gadget_grid_products(product_code) where product_code is not null;

-- Nuestra compra · esquema Supabase
-- 1) Sustituye estos dos correos por los correos reales de Cat y Jacky.
create table if not exists public.allowed_users (
  email text primary key
);
insert into public.allowed_users(email) values
  ('TU_CORREO@example.com'), ('CORREO_JACKY@example.com')
on conflict do nothing;

create or replace function public.is_allowed_user()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.allowed_users where lower(email)=lower(auth.jwt()->>'email')) $$;

create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 name_es text not null,
 name_fr text not null,
 category text not null,
 created_by uuid references auth.users(id) default auth.uid(),
 created_at timestamptz not null default now(),
 unique(category,name_es)
);
create table if not exists public.shopping_items (
 id uuid primary key default gen_random_uuid(),
 product_id uuid references public.products(id) on delete set null,
 name_es text not null,
 name_fr text not null,
 category text not null,
 quantity integer not null default 1 check(quantity>0),
 note text not null default '',
 is_bought boolean not null default false,
 created_by uuid references auth.users(id) default auth.uid(),
 created_at timestamptz not null default now(),
 bought_at timestamptz
);
alter table public.allowed_users enable row level security;
alter table public.products enable row level security;
alter table public.shopping_items enable row level security;
create policy "allowed users can read own allowlist" on public.allowed_users for select using (lower(email)=lower(auth.jwt()->>'email'));
create policy "approved users read products" on public.products for select using (public.is_allowed_user());
create policy "approved users add products" on public.products for insert with check (public.is_allowed_user());
create policy "approved users edit products" on public.products for update using (public.is_allowed_user()) with check (public.is_allowed_user());
create policy "approved users delete products" on public.products for delete using (public.is_allowed_user());
create policy "approved users read shopping" on public.shopping_items for select using (public.is_allowed_user());
create policy "approved users add shopping" on public.shopping_items for insert with check (public.is_allowed_user());
create policy "approved users edit shopping" on public.shopping_items for update using (public.is_allowed_user()) with check (public.is_allowed_user());
create policy "approved users delete shopping" on public.shopping_items for delete using (public.is_allowed_user());
-- Habilitar Realtime para ambas tablas:
alter publication supabase_realtime add table public.products;
alter publication supabase_realtime add table public.shopping_items;

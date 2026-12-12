-- Nuestra compra V2: permisos, categorías iniciales y sincronización de recetas.
-- Ejecutar en Supabase > SQL Editor. No borra recetas, productos ni compras.

-- Categorías iniciales ES/FR (solo se insertan si no existen).
insert into public.recipe_categories (name_es, name_fr)
select 'Comidas', 'Plats' where not exists (
  select 1 from public.recipe_categories where lower(name_es) = lower('Comidas')
);
insert into public.recipe_categories (name_es, name_fr)
select 'Postres', 'Desserts' where not exists (
  select 1 from public.recipe_categories where lower(name_es) = lower('Postres')
);

-- Activar RLS.
alter table public.recipe_categories enable row level security;
alter table public.recipes enable row level security;
alter table public.recipe_ingredients enable row level security;

-- Políticas limitadas a las cuentas autorizadas que ya usa la aplicación.
drop policy if exists "approved users read recipe categories" on public.recipe_categories;
drop policy if exists "approved users add recipe categories" on public.recipe_categories;
drop policy if exists "approved users edit recipe categories" on public.recipe_categories;
drop policy if exists "approved users delete recipe categories" on public.recipe_categories;
create policy "approved users read recipe categories" on public.recipe_categories for select using (public.is_allowed_user());
create policy "approved users add recipe categories" on public.recipe_categories for insert with check (public.is_allowed_user());
create policy "approved users edit recipe categories" on public.recipe_categories for update using (public.is_allowed_user()) with check (public.is_allowed_user());
create policy "approved users delete recipe categories" on public.recipe_categories for delete using (public.is_allowed_user());

drop policy if exists "approved users read recipes" on public.recipes;
drop policy if exists "approved users add recipes" on public.recipes;
drop policy if exists "approved users edit recipes" on public.recipes;
drop policy if exists "approved users delete recipes" on public.recipes;
create policy "approved users read recipes" on public.recipes for select using (public.is_allowed_user());
create policy "approved users add recipes" on public.recipes for insert with check (public.is_allowed_user());
create policy "approved users edit recipes" on public.recipes for update using (public.is_allowed_user()) with check (public.is_allowed_user());
create policy "approved users delete recipes" on public.recipes for delete using (public.is_allowed_user());

drop policy if exists "approved users read recipe ingredients" on public.recipe_ingredients;
drop policy if exists "approved users add recipe ingredients" on public.recipe_ingredients;
drop policy if exists "approved users edit recipe ingredients" on public.recipe_ingredients;
drop policy if exists "approved users delete recipe ingredients" on public.recipe_ingredients;
create policy "approved users read recipe ingredients" on public.recipe_ingredients for select using (public.is_allowed_user());
create policy "approved users add recipe ingredients" on public.recipe_ingredients for insert with check (public.is_allowed_user());
create policy "approved users edit recipe ingredients" on public.recipe_ingredients for update using (public.is_allowed_user()) with check (public.is_allowed_user());
create policy "approved users delete recipe ingredients" on public.recipe_ingredients for delete using (public.is_allowed_user());

-- Añadir tablas a Realtime solo si todavía no están publicadas.
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='recipe_categories') then
    alter publication supabase_realtime add table public.recipe_categories;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='recipes') then
    alter publication supabase_realtime add table public.recipes;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='recipe_ingredients') then
    alter publication supabase_realtime add table public.recipe_ingredients;
  end if;
end $$;

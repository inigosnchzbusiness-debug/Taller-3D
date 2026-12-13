-- Taller 3D · base de datos en Supabase
-- Pegar entero en Supabase → SQL Editor → New query → Run

create table if not exists public.docs (
  path       text primary key,          -- p. ej. pedidos/p123, maquinas/h2s, config/ajustes
  col        text not null,             -- colección: pedidos, maquinas, modelos, placas, config
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create index if not exists docs_col_idx on public.docs (col);

-- Solo usuarios con sesión iniciada pueden leer y escribir
alter table public.docs enable row level security;
drop policy if exists "solo usuarios del taller" on public.docs;
create policy "solo usuarios del taller" on public.docs
  for all to authenticated using (true) with check (true);
revoke all on public.docs from anon;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.docs to authenticated;

-- Mezcla profunda de JSON (para actualizar solo algunos campos)
create or replace function public.jsonb_deep_merge(a jsonb, b jsonb)
returns jsonb language plpgsql immutable as $$
declare k text; r jsonb;
begin
  if jsonb_typeof(a) <> 'object' or jsonb_typeof(b) <> 'object' or a is null then return b; end if;
  r := a;
  for k in select jsonb_object_keys(b) loop
    if r ? k and jsonb_typeof(r->k) = 'object' and jsonb_typeof(b->k) = 'object' then
      r := jsonb_set(r, array[k], public.jsonb_deep_merge(r->k, b->k));
    else
      r := r || jsonb_build_object(k, b->k);
    end if;
  end loop;
  return r;
end $$;

create or replace function public.docs_update(p text, patch jsonb)
returns void language plpgsql security invoker as $$
begin
  update public.docs set data = public.jsonb_deep_merge(data, patch), updated_at = now() where path = p;
  if not found then raise exception 'no existe %', p; end if;
end $$;
revoke execute on function public.docs_update(text, jsonb) from anon;
grant execute on function public.docs_update(text, jsonb) to authenticated;
grant execute on function public.jsonb_deep_merge(jsonb, jsonb) to authenticated;

-- Cambios en tiempo real para que los dos veáis lo mismo
alter table public.docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

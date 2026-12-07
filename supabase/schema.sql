-- PetCare – esquema de la base de datos en Supabase
-- Ejecutar una vez en: Supabase → SQL Editor → New query → Run

create table if not exists public.mascotas (
  id               uuid primary key default gen_random_uuid(),
  user_id          uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nombre           text not null,
  especie          text not null,
  raza             text,
  fecha_nacimiento date,
  peso             numeric(5, 2),
  created_at       timestamptz not null default now()
);

create table if not exists public.vacunas (
  id              uuid primary key default gen_random_uuid(),
  mascota_id      uuid not null references public.mascotas (id) on delete cascade,
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nombre          text not null,
  tipo            text not null default 'vacuna' check (tipo in ('vacuna', 'desparasitacion')),
  fecha_aplicada  date not null,
  proxima_dosis   date,
  created_at      timestamptz not null default now()
);

create index if not exists vacunas_mascota_idx on public.vacunas (mascota_id);

-- Seguridad: cada usuario solo puede ver y modificar sus propios datos
alter table public.mascotas enable row level security;
alter table public.vacunas  enable row level security;

drop policy if exists "mascotas del usuario" on public.mascotas;
create policy "mascotas del usuario" on public.mascotas
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "vacunas del usuario" on public.vacunas;
create policy "vacunas del usuario" on public.vacunas
  for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- PetCare – esquema de la base de datos en Supabase
-- Ejecutar completo en: Supabase → SQL Editor → New query → Run
-- Se puede ejecutar varias veces: no borra datos existentes.

-- ============================================================
-- 1. Perfiles de usuario con rol (dueño o veterinario)
-- ============================================================
create table if not exists public.perfiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  nombre      text not null default '',
  rol         text not null default 'dueno' check (rol in ('dueno', 'veterinario')),
  clinica     text,
  telefono    text,
  direccion   text,
  latitud     double precision,
  longitud    double precision,
  created_at  timestamptz not null default now()
);

-- Crea el perfil automáticamente al registrarse (rol y nombre vienen del formulario)
create or replace function public.crear_perfil()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfiles (id, nombre, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'nombre', ''),
    case when new.raw_user_meta_data ->> 'rol' = 'veterinario' then 'veterinario' else 'dueno' end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists al_registrarse on auth.users;
create trigger al_registrarse
  after insert on auth.users
  for each row execute function public.crear_perfil();

-- Los usuarios que ya existían quedan como dueños
insert into public.perfiles (id, nombre, rol)
select id, coalesce(raw_user_meta_data ->> 'nombre', ''),
       case when raw_user_meta_data ->> 'rol' = 'veterinario' then 'veterinario' else 'dueno' end
from auth.users
on conflict (id) do nothing;

-- El rol no se puede cambiar desde la app
create or replace function public.bloquear_cambio_rol()
returns trigger language plpgsql as $$
begin
  if new.rol <> old.rol then
    raise exception 'El rol no se puede cambiar';
  end if;
  return new;
end;
$$;

drop trigger if exists rol_fijo on public.perfiles;
create trigger rol_fijo
  before update on public.perfiles
  for each row execute function public.bloquear_cambio_rol();

-- ============================================================
-- 2. Mascotas (pacientes que registra el veterinario) y vacunas
-- ============================================================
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
alter table public.mascotas add column if not exists foto_url text;
-- Veterinario que registró al paciente y está a cargo de él
alter table public.mascotas add column if not exists veterinario_id uuid
  references public.perfiles (id) on delete set null;
-- El dueño también apunta a su perfil (para mostrar su nombre en la app)
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'mascotas_dueno_fkey') then
    alter table public.mascotas add constraint mascotas_dueno_fkey
      foreign key (user_id) references public.perfiles (id) on delete cascade;
  end if;
end $$;

-- user_id = quien registró la vacuna (el dueño o el veterinario que la aplicó)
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

-- ============================================================
-- 3. Citas (las agenda el veterinario para sus pacientes)
-- ============================================================
create table if not exists public.citas (
  id              uuid primary key default gen_random_uuid(),
  mascota_id      uuid not null references public.mascotas (id) on delete cascade,
  dueno_id        uuid not null default auth.uid() references public.perfiles (id) on delete cascade,
  veterinario_id  uuid not null references public.perfiles (id) on delete cascade,
  fecha           timestamptz not null,
  motivo          text not null,
  estado          text not null default 'pendiente'
                  check (estado in ('pendiente', 'confirmada', 'completada', 'cancelada')),
  notas           text,
  created_at      timestamptz not null default now()
);
create index if not exists citas_veterinario_idx on public.citas (veterinario_id, fecha);
create index if not exists citas_dueno_idx on public.citas (dueno_id, fecha);

-- ============================================================
-- 4. Funciones de apoyo para las políticas (evitan recursión en RLS)
-- ============================================================
create or replace function public.es_dueno_mascota(m uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from mascotas where id = m and user_id = auth.uid());
$$;

-- El veterinario atiende a la mascota si la registró o si tiene una cita con ella.
create or replace function public.vet_atiende_mascota(m uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from mascotas where id = m and veterinario_id = auth.uid())
      or exists (
        select 1 from citas
        where mascota_id = m and veterinario_id = auth.uid() and estado <> 'cancelada'
      );
$$;

create or replace function public.es_veterinario(u uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from perfiles where id = u and rol = 'veterinario');
$$;

-- El veterinario busca al dueño por su correo para asignarle un paciente.
-- Solo devuelve id y nombre, y solo si quien pregunta es veterinario.
create or replace function public.buscar_dueno(correo text)
returns table (id uuid, nombre text)
language sql stable security definer set search_path = public as $$
  select p.id, p.nombre
  from auth.users u join perfiles p on p.id = u.id
  where lower(u.email) = lower(trim(correo))
    and p.rol = 'dueno'
    and public.es_veterinario(auth.uid());
$$;
revoke all on function public.buscar_dueno(text) from public, anon;
grant execute on function public.buscar_dueno(text) to authenticated;

-- Pacientes que ya tenían citas quedan a cargo de ese veterinario.
update public.mascotas m
set veterinario_id = c.veterinario_id
from (
  select distinct on (mascota_id) mascota_id, veterinario_id
  from public.citas order by mascota_id, created_at desc
) c
where m.id = c.mascota_id and m.veterinario_id is null;

-- Citas: el dueño se toma de la mascota, y el dueño solo puede cancelar.
create or replace function public.preparar_cita()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    select user_id into new.dueno_id from mascotas where id = new.mascota_id;
    return new;
  end if;
  if auth.uid() = old.dueno_id and auth.uid() is distinct from old.veterinario_id then
    if new.estado <> 'cancelada'
       or new.fecha <> old.fecha
       or new.motivo <> old.motivo
       or new.mascota_id <> old.mascota_id
       or new.veterinario_id <> old.veterinario_id
       or new.notas is distinct from old.notas then
      raise exception 'El dueño solo puede cancelar la cita';
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists antes_de_guardar_cita on public.citas;
create trigger antes_de_guardar_cita
  before insert or update on public.citas
  for each row execute function public.preparar_cita();

-- ============================================================
-- 5. Seguridad (Row Level Security)
-- ============================================================
alter table public.perfiles enable row level security;
alter table public.mascotas enable row level security;
alter table public.vacunas  enable row level security;
alter table public.citas    enable row level security;

-- Perfiles: cualquier usuario con sesión puede verlos (nombres y clínicas);
-- cada uno solo crea y edita el suyo.
drop policy if exists "perfiles visibles" on public.perfiles;
create policy "perfiles visibles" on public.perfiles
  for select to authenticated using (true);
drop policy if exists "crear mi perfil" on public.perfiles;
create policy "crear mi perfil" on public.perfiles
  for insert to authenticated with check (id = auth.uid());
drop policy if exists "editar mi perfil" on public.perfiles;
create policy "editar mi perfil" on public.perfiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- Mascotas: el veterinario registra al paciente y lo asigna a un dueño.
-- El dueño solo las consulta; el veterinario a cargo las edita y elimina.
drop policy if exists "mascotas del usuario" on public.mascotas;
drop policy if exists "ver mascotas" on public.mascotas;
create policy "ver mascotas" on public.mascotas
  for select to authenticated using (user_id = auth.uid() or public.vet_atiende_mascota(id));
drop policy if exists "crear mascotas" on public.mascotas;
create policy "crear mascotas" on public.mascotas
  for insert to authenticated
  with check (veterinario_id = auth.uid()
    and public.es_veterinario(auth.uid())
    and not public.es_veterinario(user_id));
drop policy if exists "editar mascotas" on public.mascotas;
create policy "editar mascotas" on public.mascotas
  for update to authenticated
  using (veterinario_id = auth.uid()) with check (veterinario_id = auth.uid());
drop policy if exists "borrar mascotas" on public.mascotas;
create policy "borrar mascotas" on public.mascotas
  for delete to authenticated using (veterinario_id = auth.uid());

-- Vacunas: las ven el dueño y el veterinario; solo el veterinario las registra.
drop policy if exists "vacunas del usuario" on public.vacunas;
drop policy if exists "ver vacunas" on public.vacunas;
create policy "ver vacunas" on public.vacunas
  for select to authenticated
  using (public.es_dueno_mascota(mascota_id) or public.vet_atiende_mascota(mascota_id));
drop policy if exists "registrar vacunas" on public.vacunas;
create policy "registrar vacunas" on public.vacunas
  for insert to authenticated
  with check (user_id = auth.uid() and public.vet_atiende_mascota(mascota_id));
drop policy if exists "borrar vacunas" on public.vacunas;
create policy "borrar vacunas" on public.vacunas
  for delete to authenticated using (user_id = auth.uid());

-- Citas: el veterinario las agenda para sus pacientes; el dueño las ve
-- y puede cancelarlas (el trigger impide que cambie otra cosa).
drop policy if exists "ver citas" on public.citas;
create policy "ver citas" on public.citas
  for select to authenticated using (dueno_id = auth.uid() or veterinario_id = auth.uid());
drop policy if exists "agendar citas" on public.citas;
create policy "agendar citas" on public.citas
  for insert to authenticated
  with check (veterinario_id = auth.uid()
    and public.es_veterinario(auth.uid())
    and public.vet_atiende_mascota(mascota_id));
drop policy if exists "actualizar citas" on public.citas;
create policy "actualizar citas" on public.citas
  for update to authenticated
  using (dueno_id = auth.uid() or veterinario_id = auth.uid())
  with check (dueno_id = auth.uid() or veterinario_id = auth.uid());
drop policy if exists "borrar citas" on public.citas;
create policy "borrar citas" on public.citas
  for delete to authenticated using (veterinario_id = auth.uid());

-- ═══════════════════════════════════════════════════════════════════════════
--  INSTALAR LA BASE DEL CLUB · Dashboard de Alto Rendimiento
--  © 2026 Lic. Matías Pobersnik
--
--  Se corre UNA vez, en un proyecto de Supabase nuevo y vacío:
--  SQL Editor → New query → pegar todo este archivo → Run.
--
--  Crea las tablas, las reglas de quién ve y carga qué, y las funciones del
--  panel de administración. No trae datos de ningún club: las divisiones,
--  los jugadores y el fixture se cargan desde el asistente del dashboard.
--
--  La cuenta que ya exista (la de coordinación) queda como coordinación. Si
--  todavía no la creaste, la primera cuenta que se cree después también.
--
--  Supabase va a avisar "destructive operation": es por los "drop policy"
--  y "delete" que traen los pasos para poder correrse dos veces. En un
--  proyecto nuevo no hay nada que borrar. Confirmá con "Run this query".
-- ═══════════════════════════════════════════════════════════════════════════

-- ══ 1. TABLAS ══════════════════════════════════════════════════════════
-- Tablas de datos: mismo molde que las de Tigre (columnas, claves, índices).

-- Sin valor por defecto de división: cada fila dice a qué división pertenece.

create or replace function public.update_modified_column()
returns trigger
language plpgsql
as $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$;

create table if not exists public.app_settings (
  key text not null,
  value jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint app_settings_pkey PRIMARY KEY (key, categoria)
);

create index if not exists idx_app_settings_categoria ON public.app_settings USING btree (categoria);

drop trigger if exists update_app_settings_modtime on public.app_settings;
CREATE TRIGGER update_app_settings_modtime BEFORE UPDATE ON public.app_settings FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.drills_exercises (
  id integer not null,
  n text not null,
  cat text,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint drills_exercises_pkey PRIMARY KEY (id, categoria)
);

create index if not exists idx_drills_exercises_cat ON public.drills_exercises USING btree (cat);

create index if not exists idx_drills_exercises_categoria ON public.drills_exercises USING btree (categoria);

drop trigger if exists update_drills_exercises_modtime on public.drills_exercises;
CREATE TRIGGER update_drills_exercises_modtime BEFORE UPDATE ON public.drills_exercises FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.eval_aliases (
  alias_key text not null,
  exercise_name text not null,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint eval_aliases_pkey PRIMARY KEY (alias_key, categoria)
);

create index if not exists idx_eval_aliases_categoria ON public.eval_aliases USING btree (categoria);

drop trigger if exists update_eval_aliases_modtime on public.eval_aliases;
CREATE TRIGGER update_eval_aliases_modtime BEFORE UPDATE ON public.eval_aliases FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.gym_cats (
  name text not null,
  color text,
  parent text,
  data jsonb default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint gym_cats_pkey PRIMARY KEY (name, categoria)
);

create index if not exists idx_gym_cats_categoria ON public.gym_cats USING btree (categoria);

drop trigger if exists update_gym_cats_modtime on public.gym_cats;
CREATE TRIGGER update_gym_cats_modtime BEFORE UPDATE ON public.gym_cats FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.gym_evals (
  player_key text not null,
  evals jsonb not null default '[]'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint gym_evals_pkey PRIMARY KEY (player_key, categoria)
);

create index if not exists idx_gym_evals_categoria ON public.gym_evals USING btree (categoria);

drop trigger if exists update_gym_evals_modtime on public.gym_evals;
CREATE TRIGGER update_gym_evals_modtime BEFORE UPDATE ON public.gym_evals FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.gym_exercises (
  id text not null,
  name text not null,
  cat text,
  muscle text,
  inttype text,
  notes text,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint gym_exercises_pkey PRIMARY KEY (id, categoria)
);

create index if not exists idx_gym_exercises_cat ON public.gym_exercises USING btree (cat);

create index if not exists idx_gym_exercises_categoria ON public.gym_exercises USING btree (categoria);

drop trigger if exists update_gym_exercises_modtime on public.gym_exercises;
CREATE TRIGGER update_gym_exercises_modtime BEFORE UPDATE ON public.gym_exercises FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.gym_sessions (
  id text not null,
  date date,
  week text,
  md text,
  notes text,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint gym_sessions_pkey PRIMARY KEY (id, categoria)
);

create index if not exists idx_gym_sessions_categoria ON public.gym_sessions USING btree (categoria);

create index if not exists idx_gym_sessions_date ON public.gym_sessions USING btree (date);

create index if not exists idx_gym_sessions_week ON public.gym_sessions USING btree (week);

drop trigger if exists update_gym_sessions_modtime on public.gym_sessions;
CREATE TRIGGER update_gym_sessions_modtime BEFORE UPDATE ON public.gym_sessions FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.matches (
  id text not null,
  rival text,
  fecha date,
  result text,
  comp text,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint matches_pkey PRIMARY KEY (id, categoria)
);

create index if not exists idx_matches_categoria ON public.matches USING btree (categoria);

create index if not exists idx_matches_fecha ON public.matches USING btree (fecha);

drop trigger if exists update_matches_modtime on public.matches;
CREATE TRIGGER update_matches_modtime BEFORE UPDATE ON public.matches FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.microciclo (
  id bigserial not null,
  week text not null,
  day text,
  fecha date,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint microciclo_pkey PRIMARY KEY (id),
  constraint microciclo_week_day_categoria_key UNIQUE (week, day, categoria)
);

create index if not exists idx_microciclo_categoria ON public.microciclo USING btree (categoria);

create index if not exists idx_microciclo_week ON public.microciclo USING btree (week);

drop trigger if exists update_microciclo_modtime on public.microciclo;
CREATE TRIGGER update_microciclo_modtime BEFORE UPDATE ON public.microciclo FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.mobility_data (
  player_key text not null,
  records jsonb not null default '[]'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint mobility_data_pkey PRIMARY KEY (player_key, categoria)
);

create index if not exists idx_mobility_categoria ON public.mobility_data USING btree (categoria);

drop trigger if exists update_mobility_modtime on public.mobility_data;
CREATE TRIGGER update_mobility_modtime BEFORE UPDATE ON public.mobility_data FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.nutrition_data (
  player_key text not null,
  records jsonb not null default '[]'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint nutrition_data_pkey PRIMARY KEY (player_key, categoria)
);

create index if not exists idx_nutrition_categoria ON public.nutrition_data USING btree (categoria);

drop trigger if exists update_nutrition_modtime on public.nutrition_data;
CREATE TRIGGER update_nutrition_modtime BEFORE UPDATE ON public.nutrition_data FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.plan_weeks (
  id bigserial not null,
  name text not null,
  created text,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint plan_weeks_name_created_categoria_key UNIQUE (name, created, categoria),
  constraint plan_weeks_pkey PRIMARY KEY (id)
);

create index if not exists idx_plan_weeks_categoria ON public.plan_weeks USING btree (categoria);

drop trigger if exists update_plan_weeks_modtime on public.plan_weeks;
CREATE TRIGGER update_plan_weeks_modtime BEFORE UPDATE ON public.plan_weeks FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.player_profiles (
  id text not null,
  name text not null,
  data jsonb not null default '{}'::jsonb,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint player_profiles_pkey PRIMARY KEY (id, categoria)
);

create index if not exists idx_profiles_categoria ON public.player_profiles USING btree (categoria);

drop trigger if exists update_player_profiles_modtime on public.player_profiles;
CREATE TRIGGER update_player_profiles_modtime BEFORE UPDATE ON public.player_profiles FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.pse_data (
  id bigserial not null,
  name text not null,
  date date not null,
  pse numeric not null,
  fields jsonb default '{}'::jsonb,
  week text,
  day text,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint pse_data_name_date_week_day_categoria_key UNIQUE (name, date, week, day, categoria),
  constraint pse_data_pkey PRIMARY KEY (id)
);

create index if not exists idx_pse_categoria ON public.pse_data USING btree (categoria);

create index if not exists idx_pse_date ON public.pse_data USING btree (date);

create index if not exists idx_pse_name ON public.pse_data USING btree (name);

drop trigger if exists update_pse_modtime on public.pse_data;
CREATE TRIGGER update_pse_modtime BEFORE UPDATE ON public.pse_data FOR EACH ROW EXECUTE FUNCTION update_modified_column();

create table if not exists public.wellness_data (
  id bigserial not null,
  name text not null,
  date date not null,
  readiness numeric,
  fields jsonb not null default '{}'::jsonb,
  dolor text,
  dolor_zona text,
  week text,
  day text,
  categoria text not null,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  constraint wellness_data_name_date_categoria_key UNIQUE (name, date, categoria),
  constraint wellness_data_pkey PRIMARY KEY (id)
);

create index if not exists idx_wellness_categoria ON public.wellness_data USING btree (categoria);

create index if not exists idx_wellness_date ON public.wellness_data USING btree (date);

create index if not exists idx_wellness_name ON public.wellness_data USING btree (name);

drop trigger if exists update_wellness_modtime on public.wellness_data;
CREATE TRIGGER update_wellness_modtime BEFORE UPDATE ON public.wellness_data FOR EACH ROW EXECUTE FUNCTION update_modified_column();


-- ══ PASO1 CERRAR LA PUERTA ════════════════════════════════════════════════
do $$
declare
  t text;
  tablas text[] := array[
    'app_settings', 'player_profiles', 'wellness_data', 'pse_data',
    'microciclo', 'plan_weeks', 'matches', 'gym_sessions', 'gym_evals',
    'gym_cats', 'gym_exercises', 'drills_exercises', 'nutrition_data',
    'mobility_data', 'eval_aliases'
  ];
begin
  foreach t in array tablas loop
    if exists (select 1 from pg_tables
               where schemaname = 'public' and tablename = t) then

      execute format('alter table public.%I enable row level security', t);

      -- Se vuelve a crear siempre, así correr el script dos veces es inofensivo.
      execute format('drop policy if exists "tigre_sesion_iniciada" on public.%I', t);
      execute format(
        'create policy "tigre_sesion_iniciada" on public.%I '
        'for all to authenticated using (true) with check (true)', t);

      raise notice 'Protegida: %', t;
    else
      raise notice 'No existe, se omite: %', t;
    end if;
  end loop;
end $$;


-- ── 2. El resultado: cómo quedó cada tabla ────────────────────────────────
--  Esta es la tabla que tenés que mandarme.
--
--  protegida      → listo, esa tabla ya no responde sin sesión
--  SIN PROTECCION → quedó abierta (avisame)
--  quien_entra    → qué roles pueden pasar. Tiene que decir sólo
--                   "authenticated". Si en alguna aparece "anon" o "public",
--                   esa tabla sigue abierta aunque diga protegida.

select
  t.tablename as tabla,
  case when c.relrowsecurity then 'protegida' else 'SIN PROTECCION' end as estado,
  coalesce(
    string_agg(distinct array_to_string(p.roles, ', '), ' / '),
    '(ninguna regla)'
  ) as quien_entra,
  case
    when not c.relrowsecurity then 'REVISAR'
    when bool_or(p.roles::text[] && array['anon', 'public']) then 'REVISAR'
    else 'ok'
  end as revisar
from pg_tables t
join pg_class c
  on c.relname = t.tablename
join pg_namespace n
  on n.oid = c.relnamespace and n.nspname = 'public'
left join pg_policies p
  on p.schemaname = 'public' and p.tablename = t.tablename
where t.schemaname = 'public'
group by t.tablename, c.relrowsecurity
order by
  case when c.relrowsecurity then 1 else 0 end,
  t.tablename;


-- ═══════════════════════════════════════════════════════════════════════════
--  DESHACER — sólo si algo se rompió.
--  Borrá los dos guiones del principio de cada línea de abajo y apretá Run.
--  Deja todo exactamente como estaba antes de correr este archivo.
-- ═══════════════════════════════════════════════════════════════════════════
--
-- do $$
-- declare
--   t text;
-- begin
--   foreach t in array array[
--     'app_settings', 'player_profiles', 'wellness_data', 'pse_data',
--     'microciclo', 'plan_weeks', 'matches', 'gym_sessions', 'gym_evals',
--     'gym_cats', 'gym_exercises', 'drills_exercises', 'nutrition_data',
--     'mobility_data', 'eval_aliases'
--   ] loop
--     if exists (select 1 from pg_tables where schemaname='public' and tablename=t) then
--       execute format('drop policy if exists "tigre_sesion_iniciada" on public.%I', t);
--       execute format('alter table public.%I disable row level security', t);
--     end if;
--   end loop;
-- end $$;

-- ══ PASO2 USUARIOS Y PASAJES ══════════════════════════════════════════════
create table if not exists public.categorias (
  nombre      text primary key,
  orden       integer not null default 0,
  activa      boolean not null default true
);
alter table public.categorias enable row level security;

create table if not exists public.usuarios (
  auth_uid    uuid primary key,
  nombre      text,
  email       text,
  rol         text not null default 'cuerpo_tecnico',
  activo      boolean not null default true,
  creado_en   timestamptz not null default now()
);
alter table public.usuarios enable row level security;

create table if not exists public.usuario_alcance (
  auth_uid    uuid not null references public.usuarios(auth_uid) on delete cascade,
  categoria   text not null references public.categorias(nombre) on delete cascade,
  primary key (auth_uid, categoria)
);
alter table public.usuario_alcance enable row level security;

create table if not exists public.roles_permisos (
  rol         text not null,
  area        text not null,
  permiso     text not null check (permiso in ('nada', 'ver', 'cargar')),
  primary key (rol, area)
);
alter table public.roles_permisos enable row level security;

-- El jugador pertenece al club. La categoría es un período con principio y fin,
-- así el historial lo sigue cuando sube de división.
create table if not exists public.pasajes (
  id          bigserial primary key,
  player_key  text not null,
  categoria   text not null references public.categorias(nombre),
  desde       date not null,
  hasta       date,
  nota        text,
  creado_en   timestamptz not null default now(),
  creado_por  uuid
);
alter table public.pasajes enable row level security;

create index if not exists pasajes_por_jugador   on public.pasajes (player_key, desde);
create index if not exists pasajes_por_categoria on public.pasajes (categoria, desde);

-- Un jugador no puede estar en dos categorías a la vez sin cerrar la anterior.
create unique index if not exists pasajes_uno_abierto_por_jugador
  on public.pasajes (player_key) where hasta is null;


-- ── 2. Dos ayudas que va a usar el dashboard ──────────────────────────────
--  Con 'security definer' pueden leer la tabla de usuarios sin quedar
--  atrapadas en sus propias reglas de acceso.

create or replace function public.mi_rol()
returns text
language sql
stable
security definer
set search_path = public
as $fn$
  select rol from public.usuarios where auth_uid = auth.uid() and activo
$fn$;

create or replace function public.mis_categorias()
returns setof text
language sql
stable
security definer
set search_path = public
as $fn$
  select ua.categoria
  from public.usuario_alcance ua
  join public.usuarios us on us.auth_uid = ua.auth_uid and us.activo
  where ua.auth_uid = auth.uid()
$fn$;

grant execute on function public.mi_rol() to authenticated;
grant execute on function public.mis_categorias() to authenticated;


-- (las divisiones las crea el asistente del club)

-- Si tus datos ya traen categorías con otra escritura, se agregan también,
-- para que ninguna fila existente quede sin su categoría en la lista.
insert into public.categorias (nombre, orden)
select distinct categoria, 99
from (
  select categoria from public.player_profiles
  union select categoria from public.wellness_data
  union select categoria from public.microciclo
  union select categoria from public.app_settings
) t
where categoria is not null and categoria <> ''
on conflict (nombre) do nothing;


-- ── 4. Qué puede hacer cada rol ───────────────────────────────────────────
--  'cargar' = ver y escribir · 'ver' = sólo mirar · lo que no está, no se ve.

insert into public.roles_permisos (rol, area, permiso) values
  ('coordinacion','hoy','cargar'),        ('coordinacion','carga_gps','cargar'),
  ('coordinacion','gimnasio','cargar'),   ('coordinacion','evaluaciones','cargar'),
  ('coordinacion','lesiones','cargar'),   ('coordinacion','antropometria','cargar'),
  ('coordinacion','captacion','cargar'),  ('coordinacion','planificacion','cargar'),
  ('coordinacion','perfiles','cargar'),   ('coordinacion','videoteca','cargar'),
  ('coordinacion','usuarios','cargar'),

  ('cuerpo_tecnico','hoy','cargar'),      ('cuerpo_tecnico','carga_gps','cargar'),
  ('cuerpo_tecnico','gimnasio','cargar'), ('cuerpo_tecnico','evaluaciones','cargar'),
  ('cuerpo_tecnico','lesiones','ver'),    ('cuerpo_tecnico','antropometria','ver'),
  ('cuerpo_tecnico','planificacion','cargar'),
  ('cuerpo_tecnico','perfiles','cargar'), ('cuerpo_tecnico','videoteca','cargar'),

  ('medico','lesiones','cargar'),         ('medico','perfiles','ver'),
  ('medico','hoy','ver'),

  ('nutricion','antropometria','cargar'), ('nutricion','perfiles','ver'),

  ('captacion','captacion','cargar'),

  ('jugador','perfiles','ver'),

  ('lectura','hoy','ver'),                ('lectura','carga_gps','ver'),
  ('lectura','gimnasio','ver'),           ('lectura','evaluaciones','ver'),
  ('lectura','planificacion','ver'),      ('lectura','perfiles','ver')
on conflict (rol, area) do update set permiso = excluded.permiso;


-- ── 5. Darte de alta ──────────────────────────────────────────────────────
--  Toda cuenta que ya exista pasa a ser coordinación y ve las ocho categorías.
--  Hoy esa cuenta sos vos. Los demás usuarios los damos de alta después.

insert into public.usuarios (auth_uid, nombre, email, rol)
select u.id,
       coalesce(u.raw_user_meta_data ->> 'name', split_part(u.email, '@', 1)),
       u.email,
       'coordinacion'
from auth.users u
on conflict (auth_uid) do nothing;

insert into public.usuario_alcance (auth_uid, categoria)
select us.auth_uid, c.nombre
from public.usuarios us
cross join public.categorias c
where us.rol = 'coordinacion'
on conflict do nothing;


-- ── 6. Quién entra a cada tabla nueva ─────────────────────────────────────
--  Cada regla se crea sólo si no estaba, así el archivo se puede correr de
--  nuevo sin borrar ni pisar nada.

do $$
declare
  d  text[];
  rs text[][] := array[
    -- tabla             regla                  qué permite
    array['categorias',      'lee_cualquiera',     'for select to authenticated using (true)'],
    array['categorias',      'edita_coordinacion', 'for all to authenticated using (public.mi_rol() = ''coordinacion'') with check (public.mi_rol() = ''coordinacion'')'],
    array['roles_permisos',  'lee_cualquiera',     'for select to authenticated using (true)'],
    array['roles_permisos',  'edita_coordinacion', 'for all to authenticated using (public.mi_rol() = ''coordinacion'') with check (public.mi_rol() = ''coordinacion'')'],
    array['usuarios',        've_lo_suyo',         'for select to authenticated using (auth_uid = auth.uid() or public.mi_rol() = ''coordinacion'')'],
    array['usuarios',        'edita_coordinacion', 'for all to authenticated using (public.mi_rol() = ''coordinacion'') with check (public.mi_rol() = ''coordinacion'')'],
    array['usuario_alcance', 've_lo_suyo',         'for select to authenticated using (auth_uid = auth.uid() or public.mi_rol() = ''coordinacion'')'],
    array['usuario_alcance', 'edita_coordinacion', 'for all to authenticated using (public.mi_rol() = ''coordinacion'') with check (public.mi_rol() = ''coordinacion'')'],
    array['pasajes',         'dentro_del_alcance', 'for all to authenticated using (categoria in (select public.mis_categorias())) with check (categoria in (select public.mis_categorias()))']
  ];
begin
  foreach d slice 1 in array rs loop
    if not exists (
      select 1 from pg_policies
      where schemaname = 'public' and tablename = d[1] and policyname = d[2]
    ) then
      execute format('create policy %I on public.%I %s', d[2], d[1], d[3]);
      raise notice 'Regla creada: % → %', d[1], d[2];
    else
      raise notice 'Ya estaba: % → %', d[1], d[2];
    end if;
  end loop;
end $$;

grant select, insert, update, delete
  on public.categorias, public.usuarios, public.usuario_alcance,
     public.roles_permisos, public.pasajes
  to authenticated;
grant usage, select on sequence public.pasajes_id_seq to authenticated;


-- ── 7. El resultado ───────────────────────────────────────────────────────
--  Mandame esta tabla.

select 'categorias' as tabla, count(*)::text as filas,
       string_agg(nombre, ' · ' order by orden, nombre) as detalle
from public.categorias
union all
select 'usuarios', count(*)::text,
       string_agg(coalesce(email, '(sin mail)') || ' → ' || rol, ' · ')
from public.usuarios
union all
select 'usuario_alcance', count(*)::text,
       count(distinct auth_uid)::text || ' usuario(s) con alcance'
from public.usuario_alcance
union all
select 'roles_permisos', count(*)::text,
       string_agg(distinct rol, ' · ')
from public.roles_permisos
union all
select 'pasajes', count(*)::text, 'vacía por ahora, se llena en el paso 3'
from public.pasajes
union all
select 'proteccion', count(*)::text,
       string_agg(tablename || ': ' || case when rowsecurity then 'si' else 'NO' end, ' · ')
from pg_tables
where schemaname = 'public'
  and tablename in ('categorias','usuarios','usuario_alcance','roles_permisos','pasajes');

-- ══ PASO3 FUNCIONES DE ADMIN ══════════════════════════════════════════════
create or replace function public.admin_guardia()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if coalesce(public.mi_rol(), '') <> 'coordinacion' then
    raise exception 'Esta acción es sólo para coordinación.';
  end if;
end $$;


-- ── 1. Cuentas que entraron al dashboard pero todavía no tienen rol ────────
--  Son las que aparecen en el panel bajo "cuentas sin asignar". El navegador
--  no puede leer la lista de cuentas de Supabase; esta función sí.
create or replace function public.admin_cuentas_sin_asignar()
returns table(uid uuid, email text, creada timestamptz)
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  return query
    select u.id, u.email::text, u.created_at
    from auth.users u
    where not exists (select 1 from public.usuarios x where x.auth_uid = u.id)
    order by u.created_at;
end $$;


-- ── 2. Qué tiene cargado cada división ────────────────────────────────────
--  Recorre todas las tablas que tienen columna 'categoria' y cuenta filas.
--  Sirve para dos cosas: ver de un vistazo cómo viene el año de cada cuerpo
--  técnico, y darse cuenta si una división tiene datos que no debería.
create or replace function public.admin_division_datos()
returns table(division text, tabla text, filas bigint)
language plpgsql
security definer
set search_path = public
as $$
declare t record;
begin
  perform public.admin_guardia();
  for t in
    select c.table_name
    from information_schema.columns c
    join information_schema.tables x
      on x.table_schema = c.table_schema and x.table_name = c.table_name
     and x.table_type = 'BASE TABLE'
    where c.table_schema = 'public'
      and c.column_name = 'categoria'
      and c.table_name not in ('usuario_alcance', 'pasajes')
    order by 1
  loop
    return query execute format(
      'select categoria::text, %L::text, count(*)::bigint from public.%I group by categoria',
      t.table_name, t.table_name);
  end loop;
end $$;


-- ── 3. Agregar una división ───────────────────────────────────────────────
create or replace function public.admin_crear_division(p_nombre text, p_orden integer default null)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare v_nombre text := trim(coalesce(p_nombre, ''));
        v_orden  integer;
begin
  perform public.admin_guardia();
  if v_nombre = '' then
    raise exception 'La división necesita un nombre.';
  end if;
  if length(v_nombre) > 60 then
    raise exception 'El nombre es demasiado largo (máximo 60 caracteres).';
  end if;
  if exists (select 1 from public.categorias where lower(nombre) = lower(v_nombre)) then
    raise exception 'Ya existe una división llamada "%".', v_nombre;
  end if;
  v_orden := coalesce(p_orden, (select coalesce(max(orden), 0) + 1 from public.categorias));
  insert into public.categorias (nombre, orden, activa) values (v_nombre, v_orden, true);
  return v_nombre;
end $$;


-- ── 4. Renombrar una división, con todos sus datos ────────────────────────
--  El nombre de la división es lo que marca cada fila de cada tabla, así que
--  renombrar sin arrastrar los datos los dejaría huérfanos: la división nueva
--  aparecería vacía y la vieja seguiría ocupando lugar. Esto los mueve a todos
--  en una sola transacción: o se mueve todo, o no se mueve nada.
create or replace function public.admin_renombrar_division(p_viejo text, p_nuevo text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare t record;
        v_nuevo text := trim(coalesce(p_nuevo, ''));
        v_mov   bigint := 0;
        v_n     bigint;
begin
  perform public.admin_guardia();
  if v_nuevo = '' then
    raise exception 'Falta el nombre nuevo.';
  end if;
  if not exists (select 1 from public.categorias where nombre = p_viejo) then
    raise exception 'No existe una división llamada "%".', p_viejo;
  end if;
  if exists (select 1 from public.categorias where lower(nombre) = lower(v_nuevo)) then
    raise exception 'Ya existe una división llamada "%". Elegí otro nombre.', v_nuevo;
  end if;

  -- La nueva nace con el mismo lugar en la lista que tenía la vieja.
  insert into public.categorias (nombre, orden, activa)
  select v_nuevo, orden, activa from public.categorias where nombre = p_viejo;

  -- Primero los que apuntan a categorias por clave foránea.
  update public.usuario_alcance set categoria = v_nuevo where categoria = p_viejo;
  update public.pasajes          set categoria = v_nuevo where categoria = p_viejo;

  -- Y después todas las tablas de datos, una por una.
  for t in
    select c.table_name
    from information_schema.columns c
    join information_schema.tables x
      on x.table_schema = c.table_schema and x.table_name = c.table_name
     and x.table_type = 'BASE TABLE'
    where c.table_schema = 'public'
      and c.column_name = 'categoria'
      and c.table_name not in ('usuario_alcance', 'pasajes')
  loop
    execute format('update public.%I set categoria = %L where categoria = %L',
                   t.table_name, v_nuevo, p_viejo);
    get diagnostics v_n = row_count;
    v_mov := v_mov + v_n;
  end loop;

  delete from public.categorias where nombre = p_viejo;
  return 'Listo: "' || p_viejo || '" ahora es "' || v_nuevo || '". Se movieron '
         || v_mov || ' filas de datos.';
end $$;


-- ── 5. Borrar una división ────────────────────────────────────────────────
--  Sólo si está vacía. Si tiene datos, avisa cuántos y no borra nada: para
--  eso está la función de limpiar, que pide escribir el nombre.
create or replace function public.admin_borrar_division(p_nombre text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare v_filas bigint;
        v_cuentas integer;
begin
  perform public.admin_guardia();
  if not exists (select 1 from public.categorias where nombre = p_nombre) then
    raise exception 'No existe una división llamada "%".', p_nombre;
  end if;

  select coalesce(sum(filas), 0) into v_filas
  from public.admin_division_datos() where division = p_nombre;
  if v_filas > 0 then
    raise exception 'La división "%" tiene % fila(s) de datos cargadas. Vaciala primero si estás seguro.',
      p_nombre, v_filas;
  end if;

  select count(*) into v_cuentas from public.usuario_alcance where categoria = p_nombre;
  if v_cuentas > 0 then
    raise exception 'Hay % cuenta(s) con acceso a "%". Quitales esa división primero.',
      v_cuentas, p_nombre;
  end if;

  delete from public.categorias where nombre = p_nombre;
  return 'División "' || p_nombre || '" borrada.';
end $$;


-- ── 6. Vaciar una división ────────────────────────────────────────────────
--  Borra TODOS los datos de esa división en todas las tablas, y deja la
--  división en la lista. Es lo que sirve para deshacer una prueba: si al abrir
--  una división vacía el dashboard subió datos que no eran de ella, esto la
--  devuelve a cero.
--  Pide escribir el nombre dos veces a propósito.
create or replace function public.admin_limpiar_division(p_nombre text, p_confirmar text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare t record;
        v_borradas bigint := 0;
        v_n bigint;
begin
  perform public.admin_guardia();
  if p_confirmar is distinct from p_nombre then
    raise exception 'Para vaciar una división hay que repetir su nombre exacto.';
  end if;
  if not exists (select 1 from public.categorias where nombre = p_nombre) then
    raise exception 'No existe una división llamada "%".', p_nombre;
  end if;

  for t in
    select c.table_name
    from information_schema.columns c
    join information_schema.tables x
      on x.table_schema = c.table_schema and x.table_name = c.table_name
     and x.table_type = 'BASE TABLE'
    where c.table_schema = 'public'
      and c.column_name = 'categoria'
      and c.table_name not in ('usuario_alcance', 'pasajes')
  loop
    execute format('delete from public.%I where categoria = %L', t.table_name, p_nombre);
    get diagnostics v_n = row_count;
    v_borradas := v_borradas + v_n;
  end loop;

  return 'Se vaciaron ' || v_borradas || ' fila(s) de "' || p_nombre || '".';
end $$;


-- ── Permisos ──────────────────────────────────────────────────────────────
--  Cualquiera que haya iniciado sesión puede LLAMARLAS; adentro, la guardia
--  deja pasar sólo a coordinación. Así el mensaje de "esto no es para vos"
--  llega claro en vez de un error de permisos sin explicación.
grant execute on function public.admin_guardia()                        to authenticated;
grant execute on function public.admin_cuentas_sin_asignar()            to authenticated;
grant execute on function public.admin_division_datos()                 to authenticated;
grant execute on function public.admin_crear_division(text, integer)    to authenticated;
grant execute on function public.admin_renombrar_division(text, text)   to authenticated;
grant execute on function public.admin_borrar_division(text)            to authenticated;
grant execute on function public.admin_limpiar_division(text, text)     to authenticated;


-- ── Qué quedó ─────────────────────────────────────────────────────────────
select p.proname as funcion,
       case when p.prosecdef then 'sí' else 'NO' end as corre_como_dueño
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('admin_guardia','admin_cuentas_sin_asignar','admin_division_datos',
                    'admin_crear_division','admin_renombrar_division',
                    'admin_borrar_division','admin_limpiar_division')
order by 1;

-- ══ PASO4 CADA DIVISION LO SUYO ═══════════════════════════════════════════
do $$
declare
  t      text;
  v_pk   text;
  v_cols text;
  v_null bigint;
  v_fk   text;
  cinco  text[] := array['drills_exercises','gym_exercises','gym_sessions','matches','player_profiles'];
  quince text[] := array['app_settings','player_profiles','wellness_data','pse_data',
                         'microciclo','plan_weeks','matches','gym_sessions','gym_evals',
                         'gym_cats','gym_exercises','drills_exercises','nutrition_data',
                         'mobility_data','eval_aliases'];
begin
  -- ── 1. La clave: id → id + categoria ───────────────────────────────────
  foreach t in array cinco loop
    -- Una fila sin división no puede entrar en la clave nueva.
    execute format('select count(*) from public.%I where categoria is null', t) into v_null;
    if v_null > 0 then
      raise exception 'La tabla % tiene % fila(s) sin división. No se cambió nada. Mandale esto a Claude.', t, v_null;
    end if;

    -- Clave primaria actual
    select con.conname,
           (select string_agg(a.attname, ',' order by k.ord)
              from unnest(con.conkey) with ordinality k(num, ord)
              join pg_attribute a on a.attrelid = con.conrelid and a.attnum = k.num)
      into v_pk, v_cols
    from pg_constraint con
    where con.conrelid = format('public.%I', t)::regclass and con.contype = 'p';

    if v_cols = 'id,categoria' then
      raise notice '%: ya tenía la clave id + categoria.', t;
      continue;
    end if;

    -- ¿Alguna otra tabla depende de esta clave? Entonces no se toca.
    select string_agg(conrelid::regclass::text, ', ') into v_fk
    from pg_constraint
    where contype = 'f' and confrelid = format('public.%I', t)::regclass;
    if v_fk is not null then
      raise exception 'La tabla % es referenciada por: %. No se cambió nada. Mandale esto a Claude.', t, v_fk;
    end if;

    if v_pk is not null then
      execute format('alter table public.%I drop constraint %I', t, v_pk);
    end if;
    execute format('alter table public.%I add primary key (id, categoria)', t);
    raise notice '%: clave cambiada de (%) a (id, categoria).', t, coalesce(v_cols, 'ninguna');
  end loop;

  -- ── 2. Permisos: cada cuenta, sus divisiones ───────────────────────────
  --  Los permisos de Supabase se SUMAN: si queda cualquier otro permiso
  --  abierto en la tabla (el del paso 1, o alguno de antes), sigue dejando
  --  ver todo y el nuevo no sirve de nada. Por eso se sacan todos los demás.
  --  Antes de sacarlos se anotan en _permisos_reemplazados, para que
  --  paso4_deshacer.sql pueda devolverlos tal cual estaban.
  create table if not exists public._permisos_reemplazados (
    tabla text, nombre text, comando text, roles text, permisivo text,
    usando text, chequeo text, guardado timestamptz default now()
  );
  alter table public._permisos_reemplazados enable row level security;

  foreach t in array quince loop
    execute format('alter table public.%I enable row level security', t);

    insert into public._permisos_reemplazados (tabla, nombre, comando, roles, permisivo, usando, chequeo)
    select p.tablename, p.policyname, p.cmd, array_to_string(p.roles, ','), p.permissive, p.qual, p.with_check
    from pg_policies p
    where p.schemaname = 'public' and p.tablename = t and p.policyname <> 'tigre_por_division'
      and not exists (select 1 from public._permisos_reemplazados r
                      where r.tabla = p.tablename and r.nombre = p.policyname);

    for v_pk in
      select policyname from pg_policies
      where schemaname = 'public' and tablename = t and policyname <> 'tigre_por_division'
    loop
      execute format('drop policy %I on public.%I', v_pk, t);
    end loop;

    if not exists (select 1 from pg_policies
                   where schemaname = 'public' and tablename = t and policyname = 'tigre_por_division') then
      execute format(
        'create policy tigre_por_division on public.%I for all to authenticated '
        || 'using (categoria in (select public.mis_categorias())) '
        || 'with check (categoria in (select public.mis_categorias()))', t);
    end if;
  end loop;
end $$;


-- ── 3. Una división nueva la ve coordinación desde el primer momento ──────
--  Con la base controlando permisos, una división recién creada sería
--  invisible hasta que te la asignaras a mano. Ahora se asigna sola a todas
--  las cuentas de coordinación.
create or replace function public.admin_crear_division(p_nombre text, p_orden integer default null)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare v_nombre text := trim(coalesce(p_nombre, ''));
        v_orden  integer;
begin
  perform public.admin_guardia();
  if v_nombre = '' then
    raise exception 'La división necesita un nombre.';
  end if;
  if length(v_nombre) > 60 then
    raise exception 'El nombre es demasiado largo (máximo 60 caracteres).';
  end if;
  if exists (select 1 from public.categorias where lower(nombre) = lower(v_nombre)) then
    raise exception 'Ya existe una división llamada "%".', v_nombre;
  end if;
  v_orden := coalesce(p_orden, (select coalesce(max(orden), 0) + 1 from public.categorias));
  insert into public.categorias (nombre, orden, activa) values (v_nombre, v_orden, true);

  insert into public.usuario_alcance (auth_uid, categoria)
  select u.auth_uid, v_nombre from public.usuarios u
  where u.rol = 'coordinacion'
  on conflict do nothing;

  return v_nombre;
end $$;
grant execute on function public.admin_crear_division(text, integer) to authenticated;


-- ── Cómo quedó ────────────────────────────────────────────────────────────
--  Mandame esta tabla. Las quince tienen que decir "por división".
select c.relname as tabla,
       (select string_agg(a.attname, ' + ' order by k.ord)
          from pg_constraint con,
               unnest(con.conkey) with ordinality k(num, ord)
               join pg_attribute a on a.attnum = k.num
         where con.conrelid = c.oid and con.contype = 'p' and a.attrelid = c.oid) as clave,
       case
         when exists (select 1 from pg_policies p where p.schemaname = 'public'
                      and p.tablename = c.relname and p.policyname = 'tigre_por_division')
          and not exists (select 1 from pg_policies p where p.schemaname = 'public'
                      and p.tablename = c.relname and p.policyname <> 'tigre_por_division')
           then 'por división'
         else 'REVISAR'
       end as permisos
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname in ('app_settings','player_profiles','wellness_data','pse_data',
                    'microciclo','plan_weeks','matches','gym_sessions','gym_evals',
                    'gym_cats','gym_exercises','drills_exercises','nutrition_data',
                    'mobility_data','eval_aliases')
order by 1;

-- ══ PASO5 CADA ROL SU AREA ════════════════════════════════════════════════
insert into public.roles_permisos (rol, area, permiso) values
  ('cuerpo_tecnico','lesiones','cargar'),
  ('cuerpo_tecnico','antropometria','cargar'),
  ('medico','lesiones','cargar'),
  ('nutricion','antropometria','cargar'),
  ('captacion','captacion','cargar')
on conflict (rol, area) do update set permiso = excluded.permiso;

delete from public.roles_permisos
where (rol = 'medico'    and area <> 'lesiones')
   or (rol = 'nutricion' and area <> 'antropometria')
   or (rol = 'captacion' and area <> 'captacion');


-- ── 2. Las dos reglas que usan los permisos ───────────────────────────────

-- ¿La cuenta que está usando la base puede 'ver' o 'cargar' en esta área?
create or replace function public.puede(p_area text, p_nivel text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.usuarios u
    join public.roles_permisos rp on rp.rol = u.rol
    where u.auth_uid = auth.uid()
      and u.activo
      and rp.area = p_area
      and (rp.permiso = 'cargar' or (p_nivel = 'ver' and rp.permiso = 'ver'))
  );
$$;

-- A qué área pertenece cada clave de configuración. Es la MISMA regla que
-- usa el dashboard (rolAreaDeClave): si una cambia, cambia la otra.
create or replace function public.area_de_clave(k text)
returns text
language sql
immutable
as $$
  select case
    when k like 'CAPT\_%' then 'captacion'
    when k like 'HOY\_%' or k in ('WELLNESS_LAYOUT','PSE_LAYOUT') then 'hoy'
    when k like 'NUT\_%' then 'antropometria'
    when k like 'MOB\_%' then 'perfiles'
    when k like 'GYM\_%' or k like 'VBT\_%' then 'gimnasio'
    when k like 'TST\_%' or k like 'RESI\_%' or k like 'EVAL\_%' then 'evaluaciones'
    when k = 'VIDEOTECA' then 'videoteca'
    when k like 'FIX\_%' or k like 'CARGA\_%' or k in ('REF','EXTRA_METRICS') then 'carga_gps'
    else 'planificacion'
  end;
$$;

grant execute on function public.puede(text, text)    to authenticated;
grant execute on function public.area_de_clave(text)  to authenticated;


-- ── 3. Los permisos de cada tabla ─────────────────────────────────────────
do $$
declare
  t text; a text; pol record;
  -- tabla → área (las que se manejan con la regla común)
  mapa text[][] := array[
    ['nutrition_data','antropometria'], ['mobility_data','perfiles'],
    ['eval_aliases','perfiles'],        ['wellness_data','hoy'],
    ['pse_data','hoy'],                 ['microciclo','planificacion'],
    ['plan_weeks','planificacion'],     ['drills_exercises','planificacion'],
    ['matches','carga_gps'],            ['gym_sessions','gimnasio'],
    ['gym_exercises','gimnasio'],       ['gym_cats','gimnasio'],
    ['gym_evals','evaluaciones']];
  quince text[] := array['app_settings','player_profiles','wellness_data','pse_data',
                         'microciclo','plan_weeks','matches','gym_sessions','gym_evals',
                         'gym_cats','gym_exercises','drills_exercises','nutrition_data',
                         'mobility_data','eval_aliases'];
  i int;
begin
  -- Lo que había se anota antes de sacarlo (lo usa paso5_deshacer.sql)
  create table if not exists public._permisos_reemplazados (
    tabla text, nombre text, comando text, roles text, permisivo text,
    usando text, chequeo text, guardado timestamptz default now()
  );
  alter table public._permisos_reemplazados enable row level security;

  foreach t in array quince loop
    execute format('alter table public.%I enable row level security', t);
    insert into public._permisos_reemplazados (tabla, nombre, comando, roles, permisivo, usando, chequeo)
    select p.tablename, p.policyname, p.cmd, array_to_string(p.roles, ','), p.permissive, p.qual, p.with_check
    from pg_policies p
    where p.schemaname = 'public' and p.tablename = t and p.policyname not like 'tigre\_rol\_%'
      and not exists (select 1 from public._permisos_reemplazados r
                      where r.tabla = p.tablename and r.nombre = p.policyname);
    -- Se sacan TODOS: los permisos se suman, y cualquiera que quede abierto
    -- dejaría pasar lo que estos cierran. Los propios se vuelven a crear.
    for pol in select policyname from pg_policies where schemaname = 'public' and tablename = t loop
      execute format('drop policy %I on public.%I', pol.policyname, t);
    end loop;
  end loop;

  -- Tablas comunes: ver con 'ver', escribir con 'cargar', siempre dentro de
  -- las divisiones de la cuenta.
  for i in 1 .. array_length(mapa, 1) loop
    t := mapa[i][1]; a := mapa[i][2];
    execute format('create policy tigre_rol_ver on public.%I for select to authenticated '
      || 'using (categoria in (select public.mis_categorias()) and public.puede(%L, ''ver''))', t, a);
    execute format('create policy tigre_rol_alta on public.%I for insert to authenticated '
      || 'with check (categoria in (select public.mis_categorias()) and public.puede(%L, ''cargar''))', t, a);
    execute format('create policy tigre_rol_cambio on public.%I for update to authenticated '
      || 'using (categoria in (select public.mis_categorias()) and public.puede(%L, ''cargar'')) '
      || 'with check (categoria in (select public.mis_categorias()) and public.puede(%L, ''cargar''))', t, a, a);
    execute format('create policy tigre_rol_baja on public.%I for delete to authenticated '
      || 'using (categoria in (select public.mis_categorias()) and public.puede(%L, ''cargar''))', t, a);
  end loop;

  -- Perfiles: los leen quienes manejan perfiles, lesiones o antropometría
  -- (necesitan los nombres). Los escriben perfiles y lesiones; borrar, sólo
  -- perfiles. Qué parte puede cambiar el médico lo decide el disparador de abajo.
  create policy tigre_rol_ver on public.player_profiles for select to authenticated
    using (categoria in (select public.mis_categorias())
           and (public.puede('perfiles','ver') or public.puede('lesiones','ver')
                or public.puede('antropometria','ver')));
  create policy tigre_rol_alta on public.player_profiles for insert to authenticated
    with check (categoria in (select public.mis_categorias())
                and (public.puede('perfiles','cargar') or public.puede('lesiones','cargar')));
  create policy tigre_rol_cambio on public.player_profiles for update to authenticated
    using (categoria in (select public.mis_categorias())
           and (public.puede('perfiles','cargar') or public.puede('lesiones','cargar')))
    with check (categoria in (select public.mis_categorias())
                and (public.puede('perfiles','cargar') or public.puede('lesiones','cargar')));
  create policy tigre_rol_baja on public.player_profiles for delete to authenticated
    using (categoria in (select public.mis_categorias()) and public.puede('perfiles','cargar'));

  -- Configuración: cada clave según su área. CLUB_SETTINGS (nombre, colores,
  -- escudo) la leen todos. Captación vive en la categoria 'Club' y la maneja
  -- quien tenga Captación, sin importar las divisiones.
  create policy tigre_rol_ver on public.app_settings for select to authenticated
    using ((categoria in (select public.mis_categorias())
            and (key = 'CLUB_SETTINGS' or public.puede(public.area_de_clave(key), 'ver')))
        or (categoria = 'Club' and key like 'CAPT\_%' and public.puede('captacion', 'ver')));
  create policy tigre_rol_alta on public.app_settings for insert to authenticated
    with check ((categoria in (select public.mis_categorias())
                 and public.puede(public.area_de_clave(key), 'cargar'))
             or (categoria = 'Club' and key like 'CAPT\_%' and public.puede('captacion', 'cargar')));
  create policy tigre_rol_cambio on public.app_settings for update to authenticated
    using ((categoria in (select public.mis_categorias())
            and public.puede(public.area_de_clave(key), 'cargar'))
        or (categoria = 'Club' and key like 'CAPT\_%' and public.puede('captacion', 'cargar')))
    with check ((categoria in (select public.mis_categorias())
                 and public.puede(public.area_de_clave(key), 'cargar'))
             or (categoria = 'Club' and key like 'CAPT\_%' and public.puede('captacion', 'cargar')));
  create policy tigre_rol_baja on public.app_settings for delete to authenticated
    using ((categoria in (select public.mis_categorias())
            and public.puede(public.area_de_clave(key), 'cargar'))
        or (categoria = 'Club' and key like 'CAPT\_%' and public.puede('captacion', 'cargar')));
end $$;


-- ── 4. El médico sólo cambia lesiones y estado ────────────────────────────
--  El dashboard guarda el perfil entero. Si quien guarda puede cargar
--  lesiones pero NO perfiles, de lo que manda se toman sólo 'injuries',
--  'estado' y el sello '_upd'; todo lo demás queda como estaba en la base.
--  No rechaza: así una copia vieja del perfil en la computadora del médico
--  tampoco puede pisar lo que el cuerpo técnico cambió mientras tanto.
create or replace function public.perfil_solo_lesiones()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare v_parte jsonb;
begin
  if public.puede('perfiles', 'cargar') then return new; end if;
  if not public.puede('lesiones', 'cargar') then return new; end if;  -- los permisos ya lo frenan

  select coalesce(jsonb_object_agg(e.key, e.value), '{}'::jsonb) into v_parte
  from jsonb_each(coalesce(new.data, '{}'::jsonb)) e
  where e.key in ('injuries', 'estado', '_upd');

  if tg_op = 'UPDATE' then
    new.name := old.name;
    new.data := coalesce(old.data, '{}'::jsonb) || v_parte;
  else
    new.data := v_parte;
  end if;
  return new;
end $$;

drop trigger if exists perfil_solo_lesiones on public.player_profiles;
create trigger perfil_solo_lesiones
  before insert or update on public.player_profiles
  for each row execute function public.perfil_solo_lesiones();


-- ── 5. Captación pasa a ser del club ──────────────────────────────────────
--  Lo de la 5ta se muda a 'Club' (si ya hay algo en 'Club', no se toca).
--  Después se borran las copias que quedaron en las divisiones.
update public.app_settings a
set categoria = 'Club'
where a.key like 'CAPT\_%'
  and a.categoria = '5ta División'
  and not exists (select 1 from public.app_settings c where c.key = a.key and c.categoria = 'Club');

delete from public.app_settings
where key like 'CAPT\_%' and categoria <> 'Club';


-- ── Cómo quedó ────────────────────────────────────────────────────────────
--  Mandame esta tabla.
select '1 permisos' as que, rol as detalle,
       string_agg(area || ' (' || permiso || ')', ', ' order by area) as valor
from public.roles_permisos
where rol in ('cuerpo_tecnico','medico','nutricion','captacion')
group by rol
union all
select '2 tablas', 'con los 4 permisos nuevos',
       count(distinct tablename)::text || ' de 15'
from pg_policies
where schemaname = 'public' and policyname like 'tigre\_rol\_%'
union all
select '2 tablas', 'con algún permiso viejo todavía',
       count(distinct tablename)::text
from pg_policies
where schemaname = 'public' and policyname not like 'tigre\_rol\_%'
  and tablename in ('app_settings','player_profiles','wellness_data','pse_data',
                    'microciclo','plan_weeks','matches','gym_sessions','gym_evals',
                    'gym_cats','gym_exercises','drills_exercises','nutrition_data',
                    'mobility_data','eval_aliases')
union all
select '3 captación', categoria, string_agg(key, ', ' order by key)
from public.app_settings
where key like 'CAPT\_%'
group by categoria
order by 1, 2;

-- ══ PASO6 VISTA CLUB ══════════════════════════════════════════════════════
insert into public.roles_permisos (rol, area, permiso) values
  ('coordinacion_pf','hoy','ver'),            ('coordinacion_pf','carga_gps','ver'),
  ('coordinacion_pf','gimnasio','ver'),       ('coordinacion_pf','evaluaciones','ver'),
  ('coordinacion_pf','planificacion','ver'),  ('coordinacion_pf','perfiles','ver'),
  ('coordinacion_pf','lesiones','ver'),       ('coordinacion_pf','antropometria','ver'),
  ('coordinacion_pf','videoteca','ver'),
  ('coordinacion_medica','lesiones','ver'),   ('coordinacion_medica','antropometria','ver'),
  ('coordinacion_medica','perfiles','ver'),   ('coordinacion_medica','hoy','ver'),
  ('coordinacion_nutricion','antropometria','ver'), ('coordinacion_nutricion','perfiles','ver'),
  ('coordinacion_nutricion','lesiones','ver'),      ('coordinacion_nutricion','hoy','ver')
on conflict (rol, area) do update set permiso = excluded.permiso;


-- ── 2. Ayudas ─────────────────────────────────────────────────────────────
-- Un número de un JSON, o 0 si no hay o no es un número.
create or replace function public.sello(j jsonb, k text)
returns bigint
language sql
immutable
as $$
  select case when (j ->> k) ~ '^[0-9]+(\.[0-9]+)?$' then floor((j ->> k)::numeric)::bigint else 0 end;
$$;

-- Hora actual en milisegundos, como Date.now() del dashboard.
create or replace function public.ahora_ms()
returns bigint
language sql
stable
as $$ select floor(extract(epoch from clock_timestamp()) * 1000)::bigint; $$;


-- ── 3. El disparador de perfiles, ahora con las dos protecciones ──────────
create or replace function public.perfil_solo_lesiones()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare v_parte jsonb;
begin
  if tg_op = 'UPDATE' then
    new.data := coalesce(new.data, '{}'::jsonb);
    -- a) Lesiones: si lo que llega es más viejo que lo que hay, quedan las de la nube.
    if public.sello(old.data, '_injUpd') > public.sello(new.data, '_injUpd') then
      new.data := (new.data - 'injuries' - '_injUpd')
                  || jsonb_strip_nulls(jsonb_build_object(
                       'injuries', old.data -> 'injuries',
                       '_injUpd',  old.data -> '_injUpd'));
    end if;
    -- b) Estado: lo mismo, por separado.
    if public.sello(old.data, '_estUpd') > public.sello(new.data, '_estUpd') then
      new.data := (new.data - 'estado' - '_estUpd')
                  || jsonb_strip_nulls(jsonb_build_object(
                       'estado',  old.data -> 'estado',
                       '_estUpd', old.data -> '_estUpd'));
    end if;
  end if;

  -- c) Quien carga lesiones pero NO perfiles (el médico): de lo que manda se
  --    toman sólo las lesiones, el estado y sus sellos.
  if public.puede('perfiles', 'cargar') then return new; end if;
  if not public.puede('lesiones', 'cargar') then return new; end if;

  select coalesce(jsonb_object_agg(e.key, e.value), '{}'::jsonb) into v_parte
  from jsonb_each(coalesce(new.data, '{}'::jsonb)) e
  where e.key in ('injuries', 'estado', '_upd', '_injUpd', '_estUpd');

  if tg_op = 'UPDATE' then
    new.name := old.name;
    new.data := coalesce(old.data, '{}'::jsonb) || v_parte;
  else
    new.data := v_parte;
  end if;
  return new;
end $$;

drop trigger if exists perfil_solo_lesiones on public.player_profiles;
create trigger perfil_solo_lesiones
  before insert or update on public.player_profiles
  for each row execute function public.perfil_solo_lesiones();


-- ── 4. Registrar, cambiar o borrar UNA lesión ─────────────────────────────
--  Lo usa la vista del club. Trabaja sobre la lesión pedida y deja todas las
--  demás como están en la nube en ese momento.
create or replace function public.lesion_guardar(p_perfil text, p_categoria text, p_lesion jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_data jsonb; v_inj jsonb; v_lim jsonb; v_id bigint; v_abierta boolean; v_estado text; v_ms bigint;
begin
  if not public.puede('lesiones', 'cargar') then
    raise exception 'Tu cuenta no puede cargar lesiones.';
  end if;
  if p_categoria is null or p_categoria not in (select public.mis_categorias()) then
    raise exception 'No tenés acceso a la división "%".', p_categoria;
  end if;
  v_id := public.sello(p_lesion, 'id');
  if v_id = 0 then raise exception 'La lesión no tiene número.'; end if;
  if coalesce(p_lesion ->> 'dateStart', '') !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'Falta la fecha de inicio (AAAA-MM-DD).';
  end if;
  if coalesce(p_lesion ->> 'dateEnd', '') <> '' and (p_lesion ->> 'dateEnd') !~ '^\d{4}-\d{2}-\d{2}$' then
    raise exception 'La fecha de alta tiene que ser AAAA-MM-DD.';
  end if;

  -- Sólo los campos de una lesión, y nada más
  v_lim := jsonb_build_object(
    'id', v_id,
    'dateStart', p_lesion ->> 'dateStart',
    'dateEnd', nullif(p_lesion ->> 'dateEnd', ''),
    'type', coalesce(p_lesion ->> 'type', ''),
    'zone', coalesce(p_lesion ->> 'zone', ''),
    'severity', coalesce(p_lesion ->> 'severity', ''),
    'notes', left(coalesce(p_lesion ->> 'notes', ''), 2000));

  select data into v_data from public.player_profiles
  where id = p_perfil and categoria = p_categoria
  for update;
  if not found then raise exception 'No se encontró ese jugador en "%".', p_categoria; end if;
  v_data := coalesce(v_data, '{}'::jsonb);

  select coalesce(jsonb_agg(x order by x ->> 'dateStart'), '[]'::jsonb) into v_inj
  from (
    select x from jsonb_array_elements(coalesce(v_data -> 'injuries', '[]'::jsonb)) x
    where public.sello(x, 'id') <> v_id
    union all select v_lim
  ) t(x);

  v_abierta := exists (select 1 from jsonb_array_elements(v_inj) x
                       where coalesce(x ->> 'dateStart', '') <> '' and coalesce(x ->> 'dateEnd', '') = '');
  v_estado := v_data ->> 'estado';
  v_ms := public.ahora_ms();

  v_data := v_data || jsonb_build_object('injuries', v_inj, '_injUpd', v_ms, '_upd', v_ms);
  if v_abierta and coalesce(v_estado, '') <> 'lesion' then
    v_data := v_data || jsonb_build_object('estado', 'lesion', '_estUpd', v_ms);
  elsif not v_abierta and v_estado = 'lesion' then
    v_data := v_data || jsonb_build_object('estado', 'disponible', '_estUpd', v_ms);
  end if;

  update public.player_profiles
  set data = v_data, updated_at = now()
  where id = p_perfil and categoria = p_categoria;

  return jsonb_build_object('injuries', v_data -> 'injuries', 'estado', v_data -> 'estado',
                            '_injUpd', v_data -> '_injUpd', '_estUpd', v_data -> '_estUpd', '_upd', v_ms);
end $$;

create or replace function public.lesion_borrar(p_perfil text, p_categoria text, p_lesion_id bigint)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare v_data jsonb; v_inj jsonb; v_abierta boolean; v_ms bigint;
begin
  if not public.puede('lesiones', 'cargar') then
    raise exception 'Tu cuenta no puede cargar lesiones.';
  end if;
  if p_categoria is null or p_categoria not in (select public.mis_categorias()) then
    raise exception 'No tenés acceso a la división "%".', p_categoria;
  end if;
  select data into v_data from public.player_profiles
  where id = p_perfil and categoria = p_categoria
  for update;
  if not found then raise exception 'No se encontró ese jugador en "%".', p_categoria; end if;
  v_data := coalesce(v_data, '{}'::jsonb);

  select coalesce(jsonb_agg(x order by x ->> 'dateStart'), '[]'::jsonb) into v_inj
  from jsonb_array_elements(coalesce(v_data -> 'injuries', '[]'::jsonb)) x
  where public.sello(x, 'id') <> p_lesion_id;

  v_abierta := exists (select 1 from jsonb_array_elements(v_inj) x
                       where coalesce(x ->> 'dateStart', '') <> '' and coalesce(x ->> 'dateEnd', '') = '');
  v_ms := public.ahora_ms();
  v_data := v_data || jsonb_build_object('injuries', v_inj, '_injUpd', v_ms, '_upd', v_ms);
  if not v_abierta and v_data ->> 'estado' = 'lesion' then
    v_data := v_data || jsonb_build_object('estado', 'disponible', '_estUpd', v_ms);
  end if;

  update public.player_profiles
  set data = v_data, updated_at = now()
  where id = p_perfil and categoria = p_categoria;

  return jsonb_build_object('injuries', v_data -> 'injuries', 'estado', v_data -> 'estado',
                            '_injUpd', v_data -> '_injUpd', '_estUpd', v_data -> '_estUpd', '_upd', v_ms);
end $$;

grant execute on function public.sello(jsonb, text)                    to authenticated;
grant execute on function public.ahora_ms()                            to authenticated;
grant execute on function public.lesion_guardar(text, text, jsonb)     to authenticated;
grant execute on function public.lesion_borrar(text, text, bigint)     to authenticated;


-- ── Cómo quedó ────────────────────────────────────────────────────────────
--  Mandame esta tabla.
select '1 roles' as que, rol as detalle,
       string_agg(area || ' (' || permiso || ')', ', ' order by area) as valor
from public.roles_permisos
where rol like 'coordinacion\_%'
group by rol
union all
select '2 funciones', p.proname, case when p.prosecdef then 'lista' else 'REVISAR' end
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and p.proname in ('lesion_guardar', 'lesion_borrar', 'perfil_solo_lesiones')
union all
select '3 disparador', tgname, case when tgenabled = 'O' then 'activo' else 'REVISAR' end
from pg_trigger
where tgrelid = 'public.player_profiles'::regclass and tgname = 'perfil_solo_lesiones'
order by 1, 2;

-- ══ PASO7 JUGADORES ═══════════════════════════════════════════════════════
create extension if not exists pgcrypto with schema extensions;


-- ── 1. A qué jugador corresponde cada cuenta ─────────────────────────────
alter table public.usuarios add column if not exists jugador_id  text;
alter table public.usuarios add column if not exists jugador_cat text;

-- Un jugador, una cuenta
create unique index if not exists usuarios_un_jugador
  on public.usuarios (jugador_cat, jugador_id)
  where rol = 'jugador' and jugador_id is not null;


-- ── 2. El jugador no entra a ninguna tabla ────────────────────────────────
--  Antes tenía "perfiles: ver", que con una división asignada le habría
--  dejado leer los perfiles de todos sus compañeros. Se lo saco y le dejo
--  un área que no abre nada (para que el rol siga apareciendo en el panel).
delete from public.roles_permisos where rol = 'jugador';
insert into public.roles_permisos (rol, area, permiso) values ('jugador', 'portal', 'ver')
on conflict (rol, area) do update set permiso = excluded.permiso;

-- Y nunca tiene divisiones asignadas (las divisiones abren tablas)
delete from public.usuario_alcance ua
using public.usuarios u
where u.auth_uid = ua.auth_uid and u.rol = 'jugador';

create or replace function public.jugador_sin_divisiones()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (select 1 from public.usuarios where auth_uid = new.auth_uid and rol = 'jugador') then
    raise exception 'Las cuentas de jugador no llevan divisiones: ven sólo lo suyo.';
  end if;
  return new;
end $$;
drop trigger if exists jugador_sin_divisiones on public.usuario_alcance;
create trigger jugador_sin_divisiones
  before insert or update on public.usuario_alcance
  for each row execute function public.jugador_sin_divisiones();


-- ── 3. Ayudas ─────────────────────────────────────────────────────────────
-- Nombre para comparar: minúsculas, sin acentos ni espacios de más
create or replace function public.nombre_norm(t text)
returns text
language sql
immutable
as $$
  select regexp_replace(lower(trim(translate(coalesce(t, ''),
    'ÁÉÍÓÚÜÑÀÈÌÒÙáéíóúüñàèìòù', 'AEIOUUNAEIOUaeiouunaeiou'))), '\s+', ' ', 'g');
$$;

-- Un número de un JSON (acepta "12,5"); null si no es número
create or replace function public.num(j jsonb)
returns numeric
language sql
immutable
as $$
  select case
    when j is null then null
    when jsonb_typeof(j) = 'number' then (j #>> '{}')::numeric
    when jsonb_typeof(j) = 'string' and replace(j #>> '{}', ',', '.') ~ '^\s*-?[0-9]+(\.[0-9]+)?\s*$'
      then trim(replace(j #>> '{}', ',', '.'))::numeric
    else null end;
$$;

-- La cuenta que llama, si es un jugador: su perfil, división y nombre
create or replace function public.mi_jugador()
returns table (perfil text, categoria text, nombre text)
language sql
stable
security definer
set search_path = public
as $$
  select u.jugador_id, u.jugador_cat, coalesce(p.name, u.nombre)
  from public.usuarios u
  left join public.player_profiles p on p.id = u.jugador_id and p.categoria = u.jugador_cat
  where u.auth_uid = auth.uid() and u.activo and u.rol = 'jugador' and u.jugador_id is not null
  limit 1
$$;


-- ── 4. Lo que ve el jugador ───────────────────────────────────────────────
create or replace function public.jugador_mis_datos(p_dias integer default 180)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  yo record; n text; desde date; res jsonb;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then
    raise exception 'Esta cuenta no está vinculada a ningún jugador. Avisale a tu preparador físico.';
  end if;
  n := public.nombre_norm(yo.nombre);
  desde := current_date - least(greatest(coalesce(p_dias, 180), 14), 800);

  res := jsonb_build_object(
    'yo', jsonb_build_object(
      'perfil', yo.perfil, 'categoria', yo.categoria, 'nombre', yo.nombre,
      'pos', (select p.data ->> 'pos' from public.player_profiles p
              where p.id = yo.perfil and p.categoria = yo.categoria)),
    'layout_wellness', (select value from public.app_settings where key = 'WELLNESS_LAYOUT' and categoria = yo.categoria),
    'layout_pse',      (select value from public.app_settings where key = 'PSE_LAYOUT'      and categoria = yo.categoria),

    -- Su wellness y su PSE
    'wellness', coalesce((
      select jsonb_agg(jsonb_build_object('date', w.date, 'readiness', w.readiness, 'fields', w.fields,
                                          'dolor', w.dolor, 'zona', w.dolor_zona) order by w.date)
      from public.wellness_data w
      where w.categoria = yo.categoria and w.date >= desde and public.nombre_norm(w.name) = n), '[]'::jsonb),
    'pse', coalesce((
      select jsonb_agg(jsonb_build_object('date', s.date, 'pse', s.pse, 'min', public.num(s.fields -> '_min'))
                       order by s.date)
      from public.pse_data s
      where s.categoria = yo.categoria and s.date >= desde and public.nombre_norm(s.name) = n), '[]'::jsonb),

    -- Sus tests (de todas las divisiones por las que pasó)
    'tests', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'testId', x ->> 'testId', 'date', x ->> 'date',
                                          'val', x -> 'val', 'valI', x -> 'valI', 'valD', x -> 'valD'))
      from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
      where a.key = 'TST_DATA' and public.nombre_norm(x ->> 'name') = n), '[]'::jsonb),
    'resi', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'date', t ->> 'date', 'type', t ->> 'type',
                                          'name', t ->> 'name', 'value', p -> 'value'))
      from public.app_settings a,
           jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) t,
           jsonb_array_elements(case when jsonb_typeof(t -> 'players') = 'array' then t -> 'players' else '[]'::jsonb end) p
      where a.key = 'RESI_TESTS' and public.nombre_norm(p ->> 'name') = n), '[]'::jsonb),
    'catalogo', (select value from public.app_settings where key = 'TST_CATALOG' and categoria = yo.categoria),

    -- Su plantel en cada test: el último valor de cada compañero, SIN nombres
    'tests_plantel', coalesce((
      select jsonb_object_agg(tid, vals) from (
        select tid, jsonb_agg(v) as vals from (
          select distinct on (x ->> 'testId', public.nombre_norm(x ->> 'name'))
                 x ->> 'testId' as tid,
                 coalesce(public.num(x -> 'val'),
                          (public.num(x -> 'valI') + public.num(x -> 'valD')) / 2,
                          public.num(x -> 'valI'), public.num(x -> 'valD')) as v
          from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
          where a.key = 'TST_DATA' and a.categoria = yo.categoria and x ->> 'testId' is not null
          order by x ->> 'testId', public.nombre_norm(x ->> 'name'), x ->> 'date' desc
        ) u where v is not null group by tid
      ) g), '{}'::jsonb),

    -- Sus partidos, con el promedio del equipo (por 90 minutos, ≥45′)
    'partidos', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fecha', m.fecha, 'rival', m.rival, 'result', m.data ->> 'result', 'comp', m.data ->> 'comp',
               'yo', (select p from jsonb_array_elements(m.data -> 'players') p
                      where public.nombre_norm(p ->> 'name') = n limit 1),
               'equipo', (select jsonb_build_object(
                     'n', count(*),
                     'mts90', avg(public.num(p -> 'mts') * 90 / public.num(p -> 'min')),
                     'hsr90', avg(public.num(p -> 'hsr') * 90 / public.num(p -> 'min')),
                     'spr90', avg(public.num(p -> 'spr') * 90 / public.num(p -> 'min')),
                     'ad90',  avg((coalesce(public.num(p -> 'acc'), 0) + coalesce(public.num(p -> 'dcc'), 0)) * 90 / public.num(p -> 'min')),
                     'vmax',  avg(public.num(p -> 'vmax')))
                  from jsonb_array_elements(m.data -> 'players') p
                  where public.num(p -> 'min') >= 45))
             order by m.fecha)
      from public.matches m
      where m.categoria = yo.categoria and jsonb_typeof(m.data -> 'players') = 'array'
        and m.fecha::text >= desde::text
        and exists (select 1 from jsonb_array_elements(m.data -> 'players') p where public.nombre_norm(p ->> 'name') = n)
      ), '[]'::jsonb),

    -- Su antropometría
    'antropometria', coalesce((
      select records from public.nutrition_data where player_key = yo.perfil and categoria = yo.categoria), '[]'::jsonb)
  );
  return res;
end $$;


-- ── 5. Lo que escribe el jugador: su wellness y su PSE ────────────────────
--  Queda igual que si lo hubiera cargado en el kiosco: mismo nombre, misma
--  división, mismos campos. Si responde dos veces el mismo día, queda la
--  última. Se aceptan respuestas de hasta 7 días atrás (para las que se
--  hicieron sin señal y se mandaron después).
create or replace function public.jugador_wellness(p_fecha date, p_campos jsonb, p_dolor boolean,
                                                    p_zona text default null, p_tiempo text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  yo record; f jsonb := '{}'::jsonb; k text; v jsonb; total numeric := 0; ms bigint := public.ahora_ms();
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  if p_fecha is null or p_fecha < current_date - 7 or p_fecha > current_date + 1 then
    raise exception 'La fecha % está fuera de rango (hasta 7 días atrás).', p_fecha;
  end if;
  for k, v in select * from jsonb_each(coalesce(p_campos, '{}'::jsonb)) loop
    if k !~ '^[A-Za-z0-9][A-Za-z0-9_]{0,39}$' then continue; end if;
    if public.num(v) is null or public.num(v) < 0 or public.num(v) > 10 then
      raise exception 'Valor inválido en "%".', k;
    end if;
    f := f || jsonb_build_object(k, public.num(v));
    total := total + public.num(v);
  end loop;
  if f = '{}'::jsonb then raise exception 'No llegó ninguna respuesta.'; end if;
  if coalesce(p_dolor, false) and nullif(trim(p_tiempo), '') is not null then
    f := f || jsonb_build_object('_dolorTiempo', left(trim(p_tiempo), 40));
  end if;
  f := f || jsonb_build_object('_upd', ms, '_origen', 'jugador');

  insert into public.wellness_data (name, date, readiness, fields, dolor, dolor_zona, categoria, updated_at)
  values (yo.nombre, p_fecha, total, f,
          case when coalesce(p_dolor, false) then 'Si' else 'No' end,
          case when coalesce(p_dolor, false) then left(nullif(trim(p_zona), ''), 60) end,
          yo.categoria, now())
  on conflict (name, date, categoria) do update
    set readiness = excluded.readiness, fields = excluded.fields, dolor = excluded.dolor,
        dolor_zona = excluded.dolor_zona, updated_at = now();
  return jsonb_build_object('ok', true, 'fecha', p_fecha, 'readiness', total);
end $$;

create or replace function public.jugador_pse(p_fecha date, p_pse integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  yo record; mf text; ms bigint := public.ahora_ms();
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  if p_fecha is null or p_fecha < current_date - 7 or p_fecha > current_date + 1 then
    raise exception 'La fecha % está fuera de rango (hasta 7 días atrás).', p_fecha;
  end if;
  if p_pse is null or p_pse < 0 or p_pse > 10 then raise exception 'La PSE va de 0 a 10.'; end if;
  -- El campo principal de la PSE de esa división (por defecto, "cardio")
  select coalesce(nullif(value ->> 'mainField', ''), value -> 'fields' -> 0 ->> 'key') into mf
  from public.app_settings where key = 'PSE_LAYOUT' and categoria = yo.categoria;
  mf := coalesce(mf, 'cardio');

  insert into public.pse_data (name, date, pse, fields, week, day, categoria, updated_at)
  values (yo.nombre, p_fecha, p_pse, jsonb_build_object(mf, p_pse, '_upd', ms, '_origen', 'jugador'),
          '', '', yo.categoria, now())
  on conflict (name, date, week, day, categoria) do update
    -- conserva lo que ya tenía la fila (por ejemplo, los minutos que cargó el PF)
    set pse = excluded.pse, fields = coalesce(public.pse_data.fields, '{}'::jsonb) || excluded.fields,
        updated_at = now();
  return jsonb_build_object('ok', true, 'fecha', p_fecha, 'pse', p_pse);
end $$;


-- ── 6. Para el panel: crear, listar, cambiar clave y borrar cuentas ───────
create or replace function public.admin_jugadores(p_categoria text)
returns table (perfil text, nombre text, uid uuid, email text, activo boolean, ultimo_ingreso timestamptz)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  return query
    select p.id, p.name, u.auth_uid, u.email, u.activo, au.last_sign_in_at
    from public.player_profiles p
    left join public.usuarios u on u.rol = 'jugador' and u.jugador_id = p.id and u.jugador_cat = p.categoria
    left join auth.users au on au.id = u.auth_uid
    where p.categoria = p_categoria
    order by p.name;
end $$;

create or replace function public.admin_crear_jugador(p_categoria text, p_perfil text, p_email text, p_clave text)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := gen_random_uuid(); em text := lower(trim(coalesce(p_email, ''))); nom text;
  cols text := ''; vals text := ''; c text;
begin
  perform public.admin_guardia();
  if em !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'El mail "%" no es válido.', p_email; end if;
  if length(coalesce(p_clave, '')) < 6 then raise exception 'La contraseña tiene que tener al menos 6 caracteres.'; end if;
  select name into nom from public.player_profiles where id = p_perfil and categoria = p_categoria;
  if not found then raise exception 'No se encontró ese jugador en "%".', p_categoria; end if;
  if exists (select 1 from public.usuarios where rol = 'jugador' and jugador_id = p_perfil and jugador_cat = p_categoria) then
    raise exception '% ya tiene cuenta.', nom;
  end if;
  if exists (select 1 from auth.users where lower(email) = em) then
    raise exception 'El mail % ya tiene una cuenta.', em;
  end if;

  -- Las columnas de texto que Supabase no deja vacías (varían según la versión)
  for c in
    select column_name from information_schema.columns
    where table_schema = 'auth' and table_name = 'users'
      and column_name in ('confirmation_token', 'recovery_token', 'email_change_token_new', 'email_change',
                          'email_change_token_current', 'phone_change', 'phone_change_token', 'reauthentication_token')
  loop
    cols := cols || ', ' || quote_ident(c);
    vals := vals || ', ''''';
  end loop;

  execute format(
    'insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                             raw_app_meta_data, raw_user_meta_data, created_at, updated_at%s)
     values ($1, $2, ''authenticated'', ''authenticated'', $3, extensions.crypt($4, extensions.gen_salt(''bf'', 10)), now(),
             $5, $6, now(), now()%s)', cols, vals)
  using '00000000-0000-0000-0000-000000000000'::uuid, v_uid, em, p_clave,
        '{"provider":"email","providers":["email"]}'::jsonb, jsonb_build_object('name', nom);

  if exists (select 1 from information_schema.columns
             where table_schema = 'auth' and table_name = 'identities' and column_name = 'provider_id') then
    execute 'insert into auth.identities (id, provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
             values (gen_random_uuid(), $1::text, $1, $2, ''email'', now(), now(), now())'
    using v_uid, jsonb_build_object('sub', v_uid::text, 'email', em, 'email_verified', true);
  else
    execute 'insert into auth.identities (id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
             values ($1::text, $1, $2, ''email'', now(), now(), now())'
    using v_uid, jsonb_build_object('sub', v_uid::text, 'email', em);
  end if;

  insert into public.usuarios (auth_uid, nombre, email, rol, activo, jugador_id, jugador_cat)
  values (v_uid, nom, em, 'jugador', true, p_perfil, p_categoria);
  return v_uid;
end $$;

-- Para vincular una cuenta creada a mano en Supabase (Authentication → Add user)
create or replace function public.admin_vincular_jugador(p_uid uuid, p_categoria text, p_perfil text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare nom text; em text;
begin
  perform public.admin_guardia();
  select name into nom from public.player_profiles where id = p_perfil and categoria = p_categoria;
  if not found then raise exception 'No se encontró ese jugador en "%".', p_categoria; end if;
  select email into em from auth.users where id = p_uid;
  if not found then raise exception 'No existe esa cuenta.'; end if;
  if exists (select 1 from public.usuarios where auth_uid = p_uid and rol <> 'jugador') then
    raise exception 'Esa cuenta ya tiene otro rol: no se puede volver jugador.';
  end if;
  delete from public.usuario_alcance where auth_uid = p_uid;
  insert into public.usuarios (auth_uid, nombre, email, rol, activo, jugador_id, jugador_cat)
  values (p_uid, nom, em, 'jugador', true, p_perfil, p_categoria)
  on conflict (auth_uid) do update
    set rol = 'jugador', activo = true, jugador_id = p_perfil, jugador_cat = p_categoria, nombre = nom;
end $$;

create or replace function public.admin_clave_jugador(p_uid uuid, p_clave text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  if length(coalesce(p_clave, '')) < 6 then raise exception 'La contraseña tiene que tener al menos 6 caracteres.'; end if;
  if not exists (select 1 from public.usuarios where auth_uid = p_uid and rol = 'jugador') then
    raise exception 'Sólo se puede cambiar desde acá la contraseña de un jugador.';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_clave, extensions.gen_salt('bf', 10)), updated_at = now()
  where id = p_uid;
end $$;

-- Borra la cuenta (no sus datos: el wellness, la PSE y el perfil quedan)
create or replace function public.admin_borrar_jugador(p_uid uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  if not exists (select 1 from public.usuarios where auth_uid = p_uid and rol = 'jugador') then
    raise exception 'Sólo se pueden borrar desde acá cuentas de jugador.';
  end if;
  delete from public.usuarios where auth_uid = p_uid;
  delete from auth.users where id = p_uid;
end $$;


-- ── 7. Quién puede llamar a cada función ─────────────────────────────────
revoke all on function public.jugador_mis_datos(integer)                          from public, anon;
revoke all on function public.jugador_wellness(date, jsonb, boolean, text, text)  from public, anon;
revoke all on function public.jugador_pse(date, integer)                          from public, anon;
revoke all on function public.mi_jugador()                                         from public, anon;
revoke all on function public.admin_jugadores(text)                               from public, anon;
revoke all on function public.admin_crear_jugador(text, text, text, text)         from public, anon;
revoke all on function public.admin_vincular_jugador(uuid, text, text)            from public, anon;
revoke all on function public.admin_clave_jugador(uuid, text)                     from public, anon;
revoke all on function public.admin_borrar_jugador(uuid)                          from public, anon;
grant execute on function public.jugador_mis_datos(integer)                         to authenticated;
grant execute on function public.jugador_wellness(date, jsonb, boolean, text, text) to authenticated;
grant execute on function public.jugador_pse(date, integer)                         to authenticated;
grant execute on function public.mi_jugador()                                        to authenticated;
grant execute on function public.admin_jugadores(text)                              to authenticated;
grant execute on function public.admin_crear_jugador(text, text, text, text)        to authenticated;
grant execute on function public.admin_vincular_jugador(uuid, text, text)           to authenticated;
grant execute on function public.admin_clave_jugador(uuid, text)                    to authenticated;
grant execute on function public.admin_borrar_jugador(uuid)                         to authenticated;


-- ── 8. Cómo quedó ─────────────────────────────────────────────────────────
select 'Funciones de jugador' as que,
       (select count(*) from pg_proc where proname in ('jugador_mis_datos','jugador_wellness','jugador_pse','mi_jugador'))::text || ' de 4' as estado
union all
select 'Funciones del panel',
       (select count(*) from pg_proc where proname in ('admin_jugadores','admin_crear_jugador','admin_vincular_jugador',
                                                       'admin_clave_jugador','admin_borrar_jugador'))::text || ' de 5'
union all
select 'Permisos del rol jugador',
       coalesce((select string_agg(area || ': ' || permiso, ', ') from public.roles_permisos where rol = 'jugador'), 'ninguno')
union all
select 'Cuentas de jugador ya vinculadas',
       (select count(*) from public.usuarios where rol = 'jugador' and jugador_id is not null)::text
union all
select 'Cifrado de contraseñas (pgcrypto)',
       case when exists (select 1 from pg_extension where extname = 'pgcrypto') then 'listo' else 'FALTA' end;

-- ══ PASO7B CORRECCIONES ═══════════════════════════════════════════════════
create or replace function public.hoy_ar()
returns date
language sql
stable
as $$ select (now() at time zone 'America/Argentina/Buenos_Aires')::date $$;

-- 7. La cuenta sólo vale si su perfil existe y tiene nombre
create or replace function public.mi_jugador()
returns table (perfil text, categoria text, nombre text)
language sql
stable
security definer
set search_path = public
as $$
  select u.jugador_id, u.jugador_cat, p.name
  from public.usuarios u
  join public.player_profiles p on p.id = u.jugador_id and p.categoria = u.jugador_cat
  where u.auth_uid = auth.uid() and u.activo and u.rol = 'jugador'
    and public.nombre_norm(p.name) <> ''
  limit 1
$$;

-- Las divisiones de un jugador: la actual y las de sus pasajes
create or replace function public.jugador_divisiones(p_perfil text, p_cat text)
returns setof text
language sql
stable
security definer
set search_path = public
as $$
  select p_cat
  union
  select categoria from public.pasajes where player_key = p_perfil
$$;
revoke all on function public.jugador_divisiones(text, text) from public, anon, authenticated;


-- ── 1, 2. Lo que ve el jugador ────────────────────────────────────────────
create or replace function public.jugador_mis_datos(p_dias integer default 180)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  yo record; n text; desde date; divs text[]; res jsonb;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then
    raise exception 'Esta cuenta no está vinculada a ningún jugador. Avisale a tu preparador físico.';
  end if;
  n := public.nombre_norm(yo.nombre);
  desde := public.hoy_ar() - least(greatest(coalesce(p_dias, 180), 14), 800);
  divs := array(select public.jugador_divisiones(yo.perfil, yo.categoria));

  res := jsonb_build_object(
    'yo', jsonb_build_object(
      'perfil', yo.perfil, 'categoria', yo.categoria, 'nombre', yo.nombre,
      'pos', (select p.data ->> 'pos' from public.player_profiles p
              where p.id = yo.perfil and p.categoria = yo.categoria)),
    'layout_wellness', (select value from public.app_settings where key = 'WELLNESS_LAYOUT' and categoria = yo.categoria),
    'layout_pse',      (select value from public.app_settings where key = 'PSE_LAYOUT'      and categoria = yo.categoria),

    'wellness', coalesce((
      select jsonb_agg(jsonb_build_object('date', w.date, 'readiness', w.readiness, 'fields', w.fields,
                                          'dolor', w.dolor, 'zona', w.dolor_zona) order by w.date)
      from public.wellness_data w
      where w.categoria = yo.categoria and w.date >= desde and public.nombre_norm(w.name) = n), '[]'::jsonb),
    'pse', coalesce((
      select jsonb_agg(jsonb_build_object('date', s.date, 'pse', s.pse, 'min', public.num(s.fields -> '_min'))
                       order by s.date)
      from public.pse_data s
      where s.categoria = yo.categoria and s.date >= desde and public.nombre_norm(s.name) = n), '[]'::jsonb),

    -- Sus tests: SÓLO de su división y de las divisiones por las que pasó
    'tests', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'testId', x ->> 'testId', 'date', x ->> 'date',
                                          'val', x -> 'val', 'valI', x -> 'valI', 'valD', x -> 'valD'))
      from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
      where a.key = 'TST_DATA' and a.categoria = any(divs) and public.nombre_norm(x ->> 'name') = n), '[]'::jsonb),
    'resi', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'date', t ->> 'date', 'type', t ->> 'type',
                                          'name', t ->> 'name', 'value', p -> 'value'))
      from public.app_settings a,
           jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) t,
           jsonb_array_elements(case when jsonb_typeof(t -> 'players') = 'array' then t -> 'players' else '[]'::jsonb end) p
      where a.key = 'RESI_TESTS' and a.categoria = any(divs) and public.nombre_norm(p ->> 'name') = n), '[]'::jsonb),
    'catalogo', (select value from public.app_settings where key = 'TST_CATALOG' and categoria = yo.categoria),

    -- Su plantel: el último valor de cada compañero, ordenado por VALOR (sin nombres ni orden que los delate)
    'tests_plantel', coalesce((
      select jsonb_object_agg(tid, vals) from (
        select tid, jsonb_agg(v order by v) as vals from (
          select distinct on (x ->> 'testId', public.nombre_norm(x ->> 'name'))
                 x ->> 'testId' as tid,
                 coalesce(public.num(x -> 'val'),
                          (public.num(x -> 'valI') + public.num(x -> 'valD')) / 2,
                          public.num(x -> 'valI'), public.num(x -> 'valD')) as v
          from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
          where a.key = 'TST_DATA' and a.categoria = yo.categoria and x ->> 'testId' is not null
            and coalesce(x ->> 'date', '') <> '' and public.nombre_norm(x ->> 'name') <> ''
          order by x ->> 'testId', public.nombre_norm(x ->> 'name'), x ->> 'date' desc nulls last
        ) u where v is not null group by tid
      ) g), '{}'::jsonb),

    'partidos', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fecha', m.fecha, 'rival', m.rival, 'result', m.data ->> 'result', 'comp', m.data ->> 'comp',
               'yo', (select p from jsonb_array_elements(m.data -> 'players') p
                      where public.nombre_norm(p ->> 'name') = n limit 1),
               'equipo', (select jsonb_build_object(
                     'n', count(*),
                     'mts90', avg(public.num(p -> 'mts') * 90 / public.num(p -> 'min')),
                     'hsr90', avg(public.num(p -> 'hsr') * 90 / public.num(p -> 'min')),
                     'spr90', avg(public.num(p -> 'spr') * 90 / public.num(p -> 'min')),
                     'ad90',  avg((coalesce(public.num(p -> 'acc'), 0) + coalesce(public.num(p -> 'dcc'), 0)) * 90 / public.num(p -> 'min')),
                     'vmax',  avg(public.num(p -> 'vmax')))
                  from jsonb_array_elements(m.data -> 'players') p
                  where public.num(p -> 'min') >= 45))
             order by m.fecha)
      from public.matches m
      where m.categoria = yo.categoria and jsonb_typeof(m.data -> 'players') = 'array'
        and m.fecha::text >= desde::text
        and exists (select 1 from jsonb_array_elements(m.data -> 'players') p where public.nombre_norm(p ->> 'name') = n)
      ), '[]'::jsonb),

    'antropometria', coalesce((
      select records from public.nutrition_data where player_key = yo.perfil and categoria = yo.categoria), '[]'::jsonb)
  );
  return res;
end $$;


-- ── 3, 5, 6. Wellness ─────────────────────────────────────────────────────
create or replace function public.jugador_wellness(p_fecha date, p_campos jsonb, p_dolor boolean,
                                                    p_zona text default null, p_tiempo text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  yo record; lay jsonb; campo jsonb; k text; mx integer; v numeric;
  f jsonb := '{}'::jsonb; total numeric := 0; ms bigint := public.ahora_ms(); fila_id bigint;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  if p_fecha is null or p_fecha < public.hoy_ar() - 7 or p_fecha > public.hoy_ar() then
    raise exception 'La fecha % está fuera de rango (hasta 7 días atrás).', p_fecha;
  end if;
  if jsonb_typeof(coalesce(p_campos, '{}'::jsonb)) <> 'object' then raise exception 'Respuestas inválidas.'; end if;

  -- Sólo las preguntas del cuestionario de su división (o el de fábrica)
  select value -> 'fields' into lay from public.app_settings where key = 'WELLNESS_LAYOUT' and categoria = yo.categoria;
  if lay is null or jsonb_typeof(lay) <> 'array' or jsonb_array_length(lay) = 0 then
    lay := '[{"key":"sueno","max":5},{"key":"energia","max":5},{"key":"fisico","max":5},{"key":"emocional","max":5}]'::jsonb;
  end if;
  for campo in select * from jsonb_array_elements(lay) limit 30 loop
    k := campo ->> 'key';
    if k is null or not (p_campos ? k) then continue; end if;
    mx := coalesce(nullif(public.num(campo -> 'max'), 0), 5)::integer;
    v := public.num(p_campos -> k);
    if v is null or v <> trunc(v) or v < 1 or v > mx then
      raise exception 'Valor inválido en "%" (tiene que ser de 1 a %).', k, mx;
    end if;
    f := f || jsonb_build_object(k, v::integer);
    total := total + v;
  end loop;
  if f = '{}'::jsonb then raise exception 'No llegó ninguna respuesta del cuestionario.'; end if;
  if coalesce(p_dolor, false) and nullif(trim(p_tiempo), '') is not null then
    f := f || jsonb_build_object('_dolorTiempo', left(trim(p_tiempo), 40));
  end if;
  f := f || jsonb_build_object('_upd', ms, '_origen', 'jugador');

  -- ¿Ya hay una fila de ese día con su nombre escrito de otra forma? Se corrige esa.
  select id into fila_id from public.wellness_data
  where categoria = yo.categoria and date = p_fecha and public.nombre_norm(name) = public.nombre_norm(yo.nombre)
  order by (name = yo.nombre) desc, updated_at desc nulls last limit 1;

  if fila_id is not null then
    update public.wellness_data
    set readiness = total, fields = f,
        dolor = case when coalesce(p_dolor, false) then 'Si' else 'No' end,
        dolor_zona = case when coalesce(p_dolor, false) then left(nullif(trim(p_zona), ''), 60) end,
        updated_at = now()
    where id = fila_id;
  else
    insert into public.wellness_data (name, date, readiness, fields, dolor, dolor_zona, categoria, updated_at)
    values (yo.nombre, p_fecha, total, f,
            case when coalesce(p_dolor, false) then 'Si' else 'No' end,
            case when coalesce(p_dolor, false) then left(nullif(trim(p_zona), ''), 60) end,
            yo.categoria, now())
    on conflict (name, date, categoria) do update
      set readiness = excluded.readiness, fields = excluded.fields, dolor = excluded.dolor,
          dolor_zona = excluded.dolor_zona, updated_at = now();
  end if;
  return jsonb_build_object('ok', true, 'fecha', p_fecha, 'readiness', total);
end $$;


-- ── 4, 5, 6. PSE ──────────────────────────────────────────────────────────
create or replace function public.jugador_pse(p_fecha date, p_pse integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  yo record; mf text; ms bigint := public.ahora_ms(); fila_id bigint;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  if p_fecha is null or p_fecha < public.hoy_ar() - 7 or p_fecha > public.hoy_ar() then
    raise exception 'La fecha % está fuera de rango (hasta 7 días atrás).', p_fecha;
  end if;
  if p_pse is null or p_pse < 1 or p_pse > 10 then raise exception 'La PSE va de 1 a 10.'; end if;
  select coalesce(nullif(value ->> 'mainField', ''), value -> 'fields' -> 0 ->> 'key') into mf
  from public.app_settings where key = 'PSE_LAYOUT' and categoria = yo.categoria;
  mf := coalesce(mf, 'cardio');

  -- Si ya hay una PSE de ese día (la que cargó el PF por CSV, con semana y
  -- día, o una anterior suya), se corrige ESA y conserva sus minutos.
  select id into fila_id from public.pse_data
  where categoria = yo.categoria and date = p_fecha and public.nombre_norm(name) = public.nombre_norm(yo.nombre)
  order by (fields ->> '_origen' = 'jugador') desc nulls last, (week = '' and day = '') desc nulls last,
           updated_at desc nulls last
  limit 1;

  if fila_id is not null then
    update public.pse_data
    set pse = p_pse,
        fields = coalesce(fields, '{}'::jsonb) || jsonb_build_object(mf, p_pse, '_upd', ms, '_origen', 'jugador'),
        updated_at = now()
    where id = fila_id;
  else
    insert into public.pse_data (name, date, pse, fields, week, day, categoria, updated_at)
    values (yo.nombre, p_fecha, p_pse, jsonb_build_object(mf, p_pse, '_upd', ms, '_origen', 'jugador'),
            '', '', yo.categoria, now())
    on conflict (name, date, week, day, categoria) do update
      set pse = excluded.pse, fields = coalesce(public.pse_data.fields, '{}'::jsonb) || excluded.fields,
          updated_at = now();
  end if;
  return jsonb_build_object('ok', true, 'fecha', p_fecha, 'pse', p_pse);
end $$;


-- ── 8. Cambiar el rol a jugador le saca las divisiones ────────────────────
create or replace function public.jugador_saca_divisiones()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.rol = 'jugador' then
    delete from public.usuario_alcance where auth_uid = new.auth_uid;
  end if;
  return new;
end $$;
drop trigger if exists jugador_saca_divisiones on public.usuarios;
create trigger jugador_saca_divisiones
  after insert or update of rol on public.usuarios
  for each row execute function public.jugador_saca_divisiones();


revoke all on function public.mi_jugador() from public, anon;
grant execute on function public.mi_jugador() to authenticated;
revoke all on function public.jugador_mis_datos(integer) from public, anon;
revoke all on function public.jugador_wellness(date, jsonb, boolean, text, text) from public, anon;
revoke all on function public.jugador_pse(date, integer) from public, anon;
grant execute on function public.jugador_mis_datos(integer) to authenticated;
grant execute on function public.jugador_wellness(date, jsonb, boolean, text, text) to authenticated;
grant execute on function public.jugador_pse(date, integer) to authenticated;


-- ── Cómo quedó ────────────────────────────────────────────────────────────
select 'Correcciones del paso 7' as que,
       case when exists (select 1 from pg_proc where proname = 'jugador_divisiones')
             and exists (select 1 from pg_proc where proname = 'hoy_ar')
             and exists (select 1 from pg_trigger where tgname = 'jugador_saca_divisiones')
            then 'aplicadas' else 'FALTA ALGO' end as estado
union all
select 'Hoy en Argentina', public.hoy_ar()::text
union all
select 'Cuentas de jugador', (select count(*) from public.usuarios where rol = 'jugador')::text;

-- ══ PASO8 RECORDATORIOS ═══════════════════════════════════════════════════
create extension if not exists pg_net;
create extension if not exists pg_cron;


-- ── 1. Tablas (ninguna se puede leer desde la app: sólo por funciones) ────
create table if not exists public.push_ajustes (
  id            integer primary key default 1 check (id = 1),
  url           text,              -- dirección de la función «recordatorios»
  clave_anon    text,              -- la clave pública del proyecto (la misma del dashboard)
  secreto       uuid not null default gen_random_uuid(),   -- contraseña interna base ↔ función
  vapid_sub     text,              -- contacto que piden Apple/Google (un mail)
  vapid_publica text,              -- claves de las notificaciones: las crea la función
  vapid_privada text,
  claves_en     timestamptz,
  ultimo_tick   timestamptz
);
alter table public.push_ajustes enable row level security;

create table if not exists public.push_suscripciones (
  endpoint   text primary key,
  auth_uid   uuid not null,
  p256dh     text not null,
  auth       text not null,
  ua         text,
  creado     timestamptz not null default now(),
  visto      timestamptz not null default now(),
  fallas     integer not null default 0
);
alter table public.push_suscripciones enable row level security;
create index if not exists push_suscripciones_uid on public.push_suscripciones (auth_uid);

create table if not exists public.push_horarios (
  categoria   text primary key,      -- '*' = el horario de todo el club (si una división no tiene uno propio)
  activo      boolean not null default true,
  wellness    time default '07:00',
  wellness_2  time default '07:50',
  pse         time default '11:30',
  pse_2       time default '11:59',
  dias        integer[] not null default '{1,2,3,4,5}',     -- 1 = lunes … 7 = domingo
  actualizado timestamptz not null default now()
);
alter table public.push_horarios enable row level security;
-- 2º aviso de la PSE (si el paso 8 ya se había corrido antes)
alter table public.push_horarios add column if not exists pse_2 time;
alter table public.push_horarios alter column wellness_2 set default '07:50';
alter table public.push_horarios alter column pse set default '11:30';
alter table public.push_horarios alter column pse_2 set default '11:59';
alter table public.push_horarios alter column dias set default '{1,2,3,4,5}';
insert into public.push_horarios (categoria) values ('*') on conflict (categoria) do nothing;
-- Horario del club pedido: 7:00 y 7:50 wellness · 11:30 y 11:59 PSE, de lunes a viernes
-- (sólo si sigue alguno de los horarios de fábrica anteriores; si ya lo cambiaste desde el panel, no se toca)
update public.push_horarios set wellness = '07:00', wellness_2 = '07:50', pse = '11:30', pse_2 = '11:59',
       dias = '{1,2,3,4,5}', actualizado = now()
 where categoria = '*' and dias = '{1,2,3,4,5,6}'
   and ((wellness = '07:00' and wellness_2 = '09:00' and pse = '13:00' and pse_2 is null)
     or (wellness = '07:00' and wellness_2 = '07:50' and pse = '11:30' and pse_2 = '11:59'));

create table if not exists public.push_envios (
  id         bigserial primary key,
  fecha      date not null,
  tipo       text not null,          -- wellness | wellness_2 | pse | pse_2 | prueba | iniciar
  categoria  text,
  uid        uuid,                   -- sólo en las pruebas
  pedido     timestamptz not null default now(),
  terminado  timestamptz,
  enviados   integer,
  fallidos   integer,
  vencidos   integer,
  detalle    text,
  intentos   integer not null default 1
);
alter table public.push_envios add column if not exists intentos integer not null default 1;
alter table public.push_envios enable row level security;
-- Las tablas no se leen ni escriben desde la app (sólo por las funciones de abajo)
revoke all on table public.push_ajustes, public.push_suscripciones, public.push_horarios, public.push_envios from anon, authenticated;
revoke all on sequence public.push_envios_id_seq from anon, authenticated;

-- Un aviso programado por día, tipo y división (las pruebas pueden repetirse)
drop index if exists public.push_envios_uno_por_dia;
create unique index push_envios_uno_por_dia
  on public.push_envios (fecha, tipo, categoria) where tipo in ('wellness', 'wellness_2', 'pse', 'pse_2');
create index if not exists push_envios_fecha on public.push_envios (pedido desc);

-- Datos del proyecto (la dirección y la clave pública son las mismas que usa el dashboard)
insert into public.push_ajustes (id, url, clave_anon, vapid_sub)
values (1, 'https://npdgxmjdzuiquelmqpzd.supabase.co/functions/v1/recordatorios',
        'sb_publishable_HCjRb3aW1insntTtltMVTQ_Lc02N9sV',
        'mailto:' || coalesce((select email from public.usuarios where rol = 'coordinacion' and email like '%@%' order by creado_en limit 1),
                              'dashboard@ejemplo.com'))
on conflict (id) do update set url = excluded.url, clave_anon = excluded.clave_anon;


-- ── 2. Pedirle a la función que mande (uso interno) ───────────────────────
create or replace function public.push_llamar(p_envio bigint)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare a record;
begin
  select * into a from public.push_ajustes where id = 1;
  if a.url is null then return; end if;
  perform net.http_post(
    url := a.url,
    body := jsonb_build_object('secreto', a.secreto, 'envio', p_envio),
    headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', 'Bearer ' || a.clave_anon,
                                  'apikey', a.clave_anon),
    timeout_milliseconds := 30000);
end $$;


-- ── 3. Cada 5 minutos: ¿toca mandar algo? ─────────────────────────────────
create or replace function public.push_tick()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  ahora timestamp := now() at time zone 'America/Argentina/Buenos_Aires';
  hoy date := (now() at time zone 'America/Argentina/Buenos_Aires')::date;
  dow integer := extract(isodow from (now() at time zone 'America/Argentina/Buenos_Aires'))::integer;
  c record; h record; t text; hora time; eid bigint; pedidos integer := 0; r record;
begin
  update public.push_ajustes set ultimo_tick = now() where id = 1;
  if not exists (select 1 from public.push_ajustes where id = 1 and vapid_publica is not null) then return 0; end if;
  -- Avisos de hoy que la función no terminó (no respondió, se cortó): se reintentan, hasta 3 veces
  for r in select id from public.push_envios
           where fecha = hoy and terminado is null and tipo in ('wellness', 'wellness_2', 'pse', 'pse_2')
             and pedido < now() - interval '10 minutes' and intentos < 3 loop
    update public.push_envios set intentos = intentos + 1, pedido = now() where id = r.id;
    perform public.push_llamar(r.id); pedidos := pedidos + 1;
  end loop;
  for c in select nombre from public.categorias where activa loop
    select * into h from public.push_horarios where categoria = c.nombre;
    if not found then select * into h from public.push_horarios where categoria = '*'; end if;
    if not found or not h.activo or not (dow = any(h.dias)) then continue; end if;
    foreach t in array array['wellness', 'wellness_2', 'pse', 'pse_2'] loop
      hora := case t when 'wellness' then h.wellness when 'wellness_2' then h.wellness_2
                     when 'pse' then h.pse else h.pse_2 end;
      if hora is null then continue; end if;
      -- Si ya llegó la hora del 2º aviso, el primero no se manda (no llegan dos juntos)
      if t = 'wellness' and h.wellness_2 is not null and ahora >= hoy + h.wellness_2 then continue; end if;
      if t = 'pse' and h.pse_2 is not null and ahora >= hoy + h.pse_2 then continue; end if;
      -- Ventana de 55 minutos desde la hora elegida (por si un aviso se demora).
      -- Con fecha y hora completas: así un aviso a las 23:30 no se pierde al pasar la medianoche.
      if ahora >= hoy + hora and ahora < hoy + hora + interval '55 minutes' then
        eid := null;
        insert into public.push_envios (fecha, tipo, categoria) values (hoy, t, c.nombre)
        on conflict do nothing returning id into eid;
        if eid is null then continue; end if;             -- ya se mandó hoy
        if exists (select 1 from public.push_destinatarios_de(eid)) then
          perform public.push_llamar(eid); pedidos := pedidos + 1;
        else
          update public.push_envios set terminado = now(), enviados = 0, fallidos = 0, vencidos = 0,
                 detalle = 'nadie pendiente con recordatorios activos' where id = eid;
        end if;
      end if;
    end loop;
  end loop;
  return pedidos;
end $$;


-- ── 4. A quién le toca cada aviso (sólo a quien todavía no respondió) ─────
create or replace function public.push_destinatarios_de(p_envio bigint)
returns table (endpoint text, p256dh text, auth text, nombre text, titulo text, cuerpo text, tipo text)
language plpgsql
stable
security definer
set search_path = public
as $$
declare e record;
begin
  select * into e from public.push_envios where id = p_envio;
  if not found then return; end if;
  if e.tipo = 'prueba' then
    return query
      select s.endpoint, s.p256dh, s.auth, coalesce(p.name, u.nombre),
             '🔔 Recordatorios activados'::text,
             'Así te van a llegar los avisos de wellness y PSE.'::text, e.tipo
      from public.push_suscripciones s
      join public.usuarios u on u.auth_uid = s.auth_uid
      left join public.player_profiles p on p.id = u.jugador_id and p.categoria = u.jugador_cat
      where s.auth_uid = e.uid;
    return;
  end if;
  return query
    select s.endpoint, s.p256dh, s.auth, p.name,
           case e.tipo when 'pse' then '🔥 ¿Cómo fue la sesión de hoy?'
                       when 'pse_2' then '⏰ Te falta la PSE de hoy'
                       when 'wellness_2' then '⏰ Te falta el wellness de hoy'
                       else '☀️ Buen día, ' || split_part(p.name, ' ', 1) end,
           case e.tipo when 'pse' then 'Cargá tu PSE: tarda 10 segundos.'
                       when 'pse_2' then 'Cargala ahora, mientras te acordás cómo fue la sesión.'
                       when 'wellness_2' then 'Tu preparador físico lo necesita antes del entrenamiento.'
                       else '¿Cómo llegás hoy? Respondé el wellness (30 segundos).' end,
           -- pse_2 viaja como «pse» (abre la PSE y reemplaza al primer aviso en el celular)
           case e.tipo when 'pse_2' then 'pse' else e.tipo end
    from public.push_suscripciones s
    join public.usuarios u on u.auth_uid = s.auth_uid and u.rol = 'jugador' and u.activo
    join public.player_profiles p on p.id = u.jugador_id and p.categoria = u.jugador_cat
    where u.jugador_cat = e.categoria
      and public.nombre_norm(p.name) <> ''
      and case when e.tipo in ('pse', 'pse_2') then
            not exists (select 1 from public.pse_data x where x.categoria = u.jugador_cat and x.date = e.fecha
                        and public.nombre_norm(x.name) = public.nombre_norm(p.name))
          else
            not exists (select 1 from public.wellness_data x where x.categoria = u.jugador_cat and x.date = e.fecha
                        and public.nombre_norm(x.name) = public.nombre_norm(p.name))
          end;
end $$;


-- ── 5. Lo que usa la función «recordatorios» (con la contraseña interna) ──
create or replace function public.push_servicio(p_secreto uuid)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare a record;
begin
  select * into a from public.push_ajustes where id = 1 and secreto = p_secreto;
  if not found then raise exception 'No autorizado.'; end if;
  return jsonb_build_object('publica', a.vapid_publica, 'privada', a.vapid_privada, 'sub', a.vapid_sub);
end $$;

create or replace function public.push_guardar_claves(p_secreto uuid, p_publica text, p_privada text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare a record;
begin
  select * into a from public.push_ajustes where id = 1 and secreto = p_secreto for update;
  if not found then raise exception 'No autorizado.'; end if;
  -- Las claves se crean UNA vez (cambiarlas dejaría sin avisos a todos los celulares)
  if a.vapid_publica is null then
    update public.push_ajustes set vapid_publica = p_publica, vapid_privada = p_privada, claves_en = now() where id = 1;
    return jsonb_build_object('publica', p_publica, 'privada', p_privada, 'sub', a.vapid_sub);
  end if;
  return jsonb_build_object('publica', a.vapid_publica, 'privada', a.vapid_privada, 'sub', a.vapid_sub);
end $$;

create or replace function public.push_destinatarios(p_secreto uuid, p_envio bigint)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from public.push_ajustes where id = 1 and secreto = p_secreto) then raise exception 'No autorizado.'; end if;
  return coalesce((select jsonb_agg(to_jsonb(d)) from public.push_destinatarios_de(p_envio) d), '[]'::jsonb);
end $$;

drop function if exists public.push_resultado(uuid, bigint, integer, integer, text[], text);
create or replace function public.push_resultado(p_secreto uuid, p_envio bigint, p_enviados integer, p_fallidos integer,
                                                  p_vencidos text[], p_detalle text default null,
                                                  p_ok text[] default null, p_fallas text[] default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from public.push_ajustes where id = 1 and secreto = p_secreto) then raise exception 'No autorizado.'; end if;
  -- Celulares que ya no existen (app borrada, permiso quitado): se borran
  delete from public.push_suscripciones where endpoint = any(coalesce(p_vencidos, '{}'));
  -- Los que fallan 5 veces seguidas también se borran (el celular los vuelve a anotar si sigue activo)
  update public.push_suscripciones set fallas = 0 where endpoint = any(coalesce(p_ok, '{}')) and fallas <> 0;
  update public.push_suscripciones set fallas = fallas + 1 where endpoint = any(coalesce(p_fallas, '{}'));
  delete from public.push_suscripciones where fallas >= 5;
  update public.push_envios set terminado = now(), enviados = p_enviados, fallidos = p_fallidos,
         vencidos = coalesce(array_length(p_vencidos, 1), 0), detalle = left(p_detalle, 500)
  where id = p_envio;
end $$;


-- ── 6. Desde la app del jugador ───────────────────────────────────────────
create or replace function public.push_clave_publica()
returns text
language sql
stable
security definer
set search_path = public
as $$ select vapid_publica from public.push_ajustes where id = 1 $$;

create or replace function public.jugador_push_guardar(p_endpoint text, p_p256dh text, p_auth text, p_ua text default null)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare yo record;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  -- Sólo direcciones de los servicios de notificaciones de Google, Apple, Mozilla y Microsoft
  if p_endpoint is null or length(p_endpoint) > 800
     or p_endpoint !~ '^https://(fcm\.googleapis\.com|([a-z0-9-]+\.)*push\.apple\.com|([a-z0-9-]+\.)*push\.services\.mozilla\.com|([a-z0-9-]+\.)*notify\.windows\.com)/'
     or coalesce(p_p256dh, '') !~ '^[A-Za-z0-9_-]{80,100}$' or coalesce(p_auth, '') !~ '^[A-Za-z0-9_-]{16,30}$' then
    raise exception 'Suscripción inválida.';
  end if;
  insert into public.push_suscripciones (endpoint, auth_uid, p256dh, auth, ua)
  values (p_endpoint, auth.uid(), p_p256dh, p_auth, left(p_ua, 200))
  on conflict (endpoint) do update
    set auth_uid = excluded.auth_uid, p256dh = excluded.p256dh, auth = excluded.auth, ua = excluded.ua,
        visto = now(), fallas = 0;
  -- Como mucho 4 celulares por jugador (los más viejos se borran)
  delete from public.push_suscripciones s
  where s.auth_uid = auth.uid() and s.endpoint not in (
    select endpoint from public.push_suscripciones where auth_uid = auth.uid() order by visto desc limit 4);
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.jugador_push_borrar(p_endpoint text)
returns void
language sql
security definer
set search_path = public
as $$ delete from public.push_suscripciones where endpoint = p_endpoint and auth_uid = auth.uid() $$;

create or replace function public.jugador_push_probar()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare yo record; eid bigint;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then raise exception 'Esta cuenta no está vinculada a ningún jugador.'; end if;
  if not exists (select 1 from public.push_suscripciones where auth_uid = auth.uid()) then
    raise exception 'Primero activá los recordatorios en este celular.';
  end if;
  if (select count(*) from public.push_envios where tipo = 'prueba' and uid = auth.uid() and pedido > now() - interval '1 day') >= 5 then
    raise exception 'Ya probaste varias veces hoy. Probá de nuevo mañana.';
  end if;
  insert into public.push_envios (fecha, tipo, categoria, uid) values (public.hoy_ar(), 'prueba', yo.categoria, auth.uid())
  returning id into eid;
  perform public.push_llamar(eid);
  return jsonb_build_object('ok', true);
end $$;


-- ── 7. Desde el panel de administración ───────────────────────────────────
-- «Qué tiene cargado cada división» (paso 3) no cuenta las tablas de
-- recordatorios: no son datos de la división y no deben impedir borrarla.
create or replace function public.admin_division_datos()
returns table(division text, tabla text, filas bigint)
language plpgsql
security definer
set search_path = public
as $$
declare t record;
begin
  perform public.admin_guardia();
  for t in
    select c.table_name
    from information_schema.columns c
    join information_schema.tables x
      on x.table_schema = c.table_schema and x.table_name = c.table_name
     and x.table_type = 'BASE TABLE'
    where c.table_schema = 'public'
      and c.column_name = 'categoria'
      and c.table_name not in ('usuario_alcance', 'pasajes', 'push_envios', 'push_horarios')
    order by 1
  loop
    return query execute format(
      'select categoria::text, %L::text, count(*)::bigint from public.%I group by categoria',
      t.table_name, t.table_name);
  end loop;
end $$;

create or replace function public.admin_push_leer()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare a record;
begin
  perform public.admin_guardia();
  select * into a from public.push_ajustes where id = 1;
  return jsonb_build_object(
    'listo', a.vapid_publica is not null,
    'claves_en', a.claves_en,
    'ultimo_tick', a.ultimo_tick,
    'cron', (select count(*) from cron.job where jobname = 'club-recordatorios') > 0,
    'horarios', coalesce((select jsonb_agg(to_jsonb(h) order by h.categoria) from public.push_horarios h), '[]'::jsonb),
    'suscriptos', coalesce((
      select jsonb_object_agg(cat, n) from (
        select u.jugador_cat as cat, count(distinct s.auth_uid) as n
        from public.push_suscripciones s join public.usuarios u on u.auth_uid = s.auth_uid
        where u.rol = 'jugador' group by u.jugador_cat) x), '{}'::jsonb),
    'cuentas', coalesce((
      select jsonb_object_agg(jugador_cat, n) from (
        select jugador_cat, count(*) as n from public.usuarios where rol = 'jugador' and activo group by jugador_cat) x), '{}'::jsonb),
    'envios', coalesce((
      select jsonb_agg(to_jsonb(e) order by e.pedido desc) from (
        select id, fecha, tipo, categoria, pedido, terminado, enviados, fallidos, vencidos, detalle
        from public.push_envios order by pedido desc limit 25) e), '[]'::jsonb));
end $$;

drop function if exists public.admin_push_guardar(text, boolean, time, time, time, integer[]);
create or replace function public.admin_push_guardar(p_categoria text, p_activo boolean, p_wellness time,
                                                      p_wellness_2 time, p_pse time, p_dias integer[],
                                                      p_pse_2 time default null)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  if p_categoria is null or (p_categoria <> '*' and not exists (select 1 from public.categorias where nombre = p_categoria)) then
    raise exception 'No existe la división "%".', p_categoria;
  end if;
  if p_dias is null or exists (select 1 from unnest(p_dias) d where d < 1 or d > 7) then raise exception 'Días inválidos.'; end if;
  if p_wellness is not null and p_wellness_2 is not null and p_wellness_2 < p_wellness + interval '15 minutes' then
    raise exception 'El 2º aviso del wellness tiene que ser al menos 15 minutos después del primero.';
  end if;
  if p_pse is not null and p_pse_2 is not null and p_pse_2 < p_pse + interval '15 minutes' then
    raise exception 'El 2º aviso de la PSE tiene que ser al menos 15 minutos después del primero.';
  end if;
  if p_wellness_2 is not null and p_wellness_2 > time '23:00' or p_wellness is not null and p_wellness > time '23:00'
     or p_pse is not null and p_pse > time '23:00' then
    raise exception 'Los avisos tienen que ser antes de las 23:00 (el 2º de la PSE puede ser hasta las 23:59).';
  end if;
  insert into public.push_horarios (categoria, activo, wellness, wellness_2, pse, pse_2, dias, actualizado)
  values (p_categoria, coalesce(p_activo, true), p_wellness, p_wellness_2, p_pse, p_pse_2, p_dias, now())
  on conflict (categoria) do update
    set activo = excluded.activo, wellness = excluded.wellness, wellness_2 = excluded.wellness_2,
        pse = excluded.pse, pse_2 = excluded.pse_2, dias = excluded.dias, actualizado = now();
end $$;

-- Una división vuelve a usar el horario del club
create or replace function public.admin_push_usar_general(p_categoria text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  if p_categoria = '*' then raise exception 'El horario del club no se puede borrar.'; end if;
  delete from public.push_horarios where categoria = p_categoria;
end $$;

-- Prepara el servicio: la función crea las claves la primera vez
create or replace function public.admin_push_iniciar()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare eid bigint;
begin
  perform public.admin_guardia();
  insert into public.push_envios (fecha, tipo) values (public.hoy_ar(), 'iniciar') returning id into eid;
  perform public.push_llamar(eid);
  return jsonb_build_object('ok', true, 'envio', eid);
end $$;


-- ── 8. Permisos ───────────────────────────────────────────────────────────
revoke all on function public.push_llamar(bigint)                                   from public, anon, authenticated;
revoke all on function public.push_tick()                                           from public, anon, authenticated;
revoke all on function public.push_destinatarios_de(bigint)                         from public, anon, authenticated;
revoke all on function public.push_servicio(uuid)                                   from public, anon, authenticated;
revoke all on function public.push_guardar_claves(uuid, text, text)                 from public, anon, authenticated;
revoke all on function public.push_destinatarios(uuid, bigint)                      from public, anon, authenticated;
revoke all on function public.push_resultado(uuid, bigint, integer, integer, text[], text, text[], text[]) from public, anon, authenticated;
grant execute on function public.push_servicio(uuid)                                to service_role;
grant execute on function public.push_guardar_claves(uuid, text, text)              to service_role;
grant execute on function public.push_destinatarios(uuid, bigint)                   to service_role;
grant execute on function public.push_resultado(uuid, bigint, integer, integer, text[], text, text[], text[]) to service_role;

revoke all on function public.push_clave_publica()                                  from public, anon;
revoke all on function public.jugador_push_guardar(text, text, text, text)          from public, anon;
revoke all on function public.jugador_push_borrar(text)                             from public, anon;
revoke all on function public.jugador_push_probar()                                 from public, anon;
revoke all on function public.admin_push_leer()                                     from public, anon;
revoke all on function public.admin_push_guardar(text, boolean, time, time, time, integer[], time) from public, anon;
revoke all on function public.admin_push_usar_general(text)                         from public, anon;
revoke all on function public.admin_push_iniciar()                                  from public, anon;
grant execute on function public.push_clave_publica()                               to authenticated;
grant execute on function public.jugador_push_guardar(text, text, text, text)       to authenticated;
grant execute on function public.jugador_push_borrar(text)                          to authenticated;
grant execute on function public.jugador_push_probar()                              to authenticated;
grant execute on function public.admin_push_leer()                                  to authenticated;
grant execute on function public.admin_push_guardar(text, boolean, time, time, time, integer[], time) to authenticated;
grant execute on function public.admin_push_usar_general(text)                      to authenticated;
grant execute on function public.admin_push_iniciar()                               to authenticated;


-- ── 9. Programar la revisión cada 5 minutos ───────────────────────────────
do $$
begin
  perform cron.unschedule(jobid) from cron.job where jobname = 'club-recordatorios';
  perform cron.schedule('club-recordatorios', '*/5 * * * *', 'select public.push_tick()');
end $$;


-- ── 10. Cómo quedó ────────────────────────────────────────────────────────
select 'Tablas de recordatorios' as que,
       (select count(*) from information_schema.tables where table_schema = 'public'
          and table_name in ('push_ajustes','push_suscripciones','push_horarios','push_envios'))::text || ' de 4' as estado
union all
select 'Funciones', (select count(*) from pg_proc where proname in ('push_tick','push_llamar','push_destinatarios_de',
          'push_servicio','push_guardar_claves','push_destinatarios','push_resultado','push_clave_publica',
          'jugador_push_guardar','jugador_push_borrar','jugador_push_probar','admin_push_leer','admin_push_guardar',
          'admin_push_usar_general','admin_push_iniciar'))::text || ' de 15'
union all
select 'Revisión cada 5 minutos', case when exists (select 1 from cron.job where jobname = 'club-recordatorios') then 'programada' else 'FALTA' end
union all
select 'Horario del club', (select 'wellness ' || coalesce(to_char(wellness, 'HH24:MI'), '—') || ' y ' || coalesce(to_char(wellness_2, 'HH24:MI'), '—')
                                   || ' · PSE ' || coalesce(to_char(pse, 'HH24:MI'), '—') || ' y ' || coalesce(to_char(pse_2, 'HH24:MI'), '—')
                                   || ' · ' || case when dias = '{1,2,3,4,5}' then 'lunes a viernes'
                                                    when dias = '{1,2,3,4,5,6}' then 'lunes a sábado' else 'días elegidos' end
                                   from public.push_horarios where categoria = '*')
union all
select 'Claves de notificación', case when exists (select 1 from public.push_ajustes where vapid_publica is not null)
                                      then 'listas' else 'se crean en el paso 2 (la función)' end;

-- ══ PASO9 TEMPORADA ═══════════════════════════════════════════════════════
create table if not exists public.temporada_movimientos (
  id            bigserial primary key,
  temporada     text not null,
  fecha         date not null,            -- desde cuándo juega en la división nueva
  perfil        text not null,            -- id del perfil (no cambia al pasar)
  nombre        text not null,
  desde         text not null,
  a             text not null,            -- 'Ex jugadores' si dejó el club
  dejo          boolean not null default false,
  cuenta        uuid,                     -- su cuenta de la app, si tenía
  cuenta_activa boolean,                  -- cómo estaba la cuenta antes (para deshacer)
  estado        text not null default 'aplicado' check (estado in ('aplicado', 'deshecho')),
  creado_por    uuid,
  creado_en     timestamptz not null default now(),
  deshecho_en   timestamptz
);
alter table public.temporada_movimientos enable row level security;
revoke all on table public.temporada_movimientos from anon, authenticated;
revoke all on sequence public.temporada_movimientos_id_seq from anon, authenticated;
alter table public.temporada_movimientos add column if not exists perfil_a text;   -- id en la división nueva si cambió
create index if not exists temporada_mov_perfil on public.temporada_movimientos (perfil, a, fecha);
create index if not exists temporada_mov_desde  on public.temporada_movimientos (desde);

-- División para los que dejan el club: no aparece en el dashboard (nadie la
-- tiene asignada) pero sus perfiles quedan guardados.
-- (orden 0: no empuja al final a las divisiones que se creen después)
insert into public.categorias (nombre, orden, activa)
select 'Ex jugadores', 0, false
where not exists (select 1 from public.categorias where nombre = 'Ex jugadores');
update public.categorias set orden = 0 where nombre = 'Ex jugadores' and orden = 999;

-- Sello de tiempo en milisegundos (el mismo que usa el dashboard en data._upd)
create or replace function public.temporada_ms()
returns bigint language sql stable as $$ select (extract(epoch from clock_timestamp()) * 1000)::bigint $$;


-- ── 2. Destino sugerido: la división con el número siguiente ─────────────
--  «9na División» → la división que empieza con 8 («8va División»). Las que no
--  empiezan con número (Reserva, Primera) y la que no tiene una más grande
--  (4ta) se quedan donde están: eso se elige jugador por jugador.
create or replace function public.temporada_sugerido(p_div text)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select c.nombre from public.categorias c
  where substring(p_div from '^\s*(\d+)') is not null
    and c.activa
    and substring(c.nombre from '^\s*(\d+)') = (substring(p_div from '^\s*(\d+)')::int - 1)::text
  order by c.orden nulls last, c.nombre
  limit 1
$$;
revoke all on function public.temporada_sugerido(text) from public, anon, authenticated;


-- ── 3. El plan: divisiones, jugadores y temporadas ya aplicadas ──────────
create or replace function public.temporada_plan()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  perform public.admin_guardia();
  return jsonb_build_object(
    'divisiones', coalesce((
      select jsonb_agg(jsonb_build_object(
               'nombre', c.nombre, 'orden', c.orden,
               'sugerido', public.temporada_sugerido(c.nombre),
               'jugadores', coalesce((
                 select jsonb_agg(jsonb_build_object(
                          'id', p.id, 'nombre', p.name, 'estado', coalesce(p.data ->> 'estado', 'disponible'),
                          'cuenta', exists (select 1 from public.usuarios u where u.rol = 'jugador'
                                            and u.jugador_id = p.id and u.jugador_cat = p.categoria))
                        order by p.name)
                 from public.player_profiles p
                 where p.categoria = c.nombre and coalesce(trim(p.name), '') <> ''), '[]'::jsonb))
             order by c.orden nulls last, c.nombre)
      from public.categorias c
      where c.activa), '[]'::jsonb),
    'temporadas', coalesce((
      select jsonb_agg(t order by t ->> 'creado_en' desc)
      from (
        select jsonb_build_object('temporada', m.temporada, 'fecha', min(m.fecha), 'jugadores', count(*),
                                  'dejaron', count(*) filter (where m.dejo),
                                  'estado', min(m.estado), 'creado_en', min(m.creado_en)) t
        from public.temporada_movimientos m
        group by m.temporada, m.estado
      ) x), '[]'::jsonb)
  );
end $$;


-- ── 4. Aplicar ────────────────────────────────────────────────────────────
--  p_movs: [{"perfil": "...", "desde": "8va División", "a": "7ma División"},
--           {"perfil": "...", "desde": "4ta División", "dejo": true}, …]
--  Todo o nada: si algo no se puede (un nombre repetido en la división de
--  destino, un perfil que ya no está), no se cambia nada y se explica por qué.
create or replace function public.temporada_aplicar(p_temporada text, p_fecha date, p_movs jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  t text := trim(coalesce(p_temporada, ''));
  m jsonb; v_perfil text; v_desde text; v_a text; v_dejo boolean; v_nombre text;
  pend jsonb := '[]'::jsonb; resto jsonb; hechos integer := 0; avance boolean; errores text[] := '{}';
  cu record; n_cuentas integer := 0; n_dejaron integer := 0; v_id_a text; k integer; v_ultima date;
begin
  perform public.admin_guardia();
  -- De a uno por vez (si se toca «Aplicar» dos veces, el segundo espera y falla limpio)
  perform pg_advisory_xact_lock(hashtext('tigre_temporada'));
  if t = '' or length(t) > 40 then raise exception 'Poné un nombre para la temporada (por ejemplo «2027»).'; end if;
  if p_fecha is null then raise exception 'Falta la fecha de inicio de la temporada.'; end if;
  if exists (select 1 from public.temporada_movimientos where temporada = t and estado = 'aplicado') then
    raise exception 'La temporada «%» ya se aplicó. Si querés rehacerla, primero deshacela.', t;
  end if;
  if jsonb_typeof(p_movs) <> 'array' then raise exception 'Plan inválido.'; end if;
  select max(fecha) into v_ultima from public.temporada_movimientos where estado = 'aplicado';
  if v_ultima is not null and p_fecha < v_ultima then
    raise exception 'La fecha (%) no puede ser anterior al último cambio de temporada (%).', p_fecha, v_ultima;
  end if;

  -- Validar todo antes de tocar nada
  for m in select * from jsonb_array_elements(p_movs) loop
    v_perfil := m ->> 'perfil'; v_desde := m ->> 'desde';
    v_dejo := coalesce((m ->> 'dejo')::boolean, false);
    v_a := case when v_dejo then 'Ex jugadores' else m ->> 'a' end;
    if v_perfil is null or v_desde is null or v_a is null then
      errores := errores || 'Un pase del plan está incompleto.'; continue;
    end if;
    if v_a = v_desde then continue; end if;
    select name into v_nombre from public.player_profiles where id = v_perfil and categoria = v_desde;
    if v_nombre is null then
      errores := errores || format('No se encontró al jugador «%s» en %s (¿lo cambiaron o borraron mientras tanto?).', v_perfil, v_desde);
      continue;
    end if;
    if not exists (select 1 from public.categorias where nombre = v_a and (activa or v_a = 'Ex jugadores')) then
      errores := errores || format('La división «%s» no existe o está desactivada.', v_a); continue;
    end if;
    if (select count(*) from jsonb_array_elements(pend) x where x ->> 'perfil' = v_perfil and x ->> 'desde' = v_desde) > 0 then
      errores := errores || format('%s aparece dos veces en el plan.', v_nombre); continue;
    end if;
    -- Una cuenta vieja que quedó vinculada a ese mismo id en la división de destino
    if not v_dejo and exists (select 1 from public.usuarios where rol = 'jugador' and jugador_cat = v_a and jugador_id = v_perfil)
       and not exists (select 1 from public.player_profiles where id = v_perfil and categoria = v_a) then
      errores := errores || format('En %s hay una cuenta de la app vinculada a «%s» sin perfil: borrala o vinculala a otro jugador (Administración → Jugadores) antes del cambio.', v_a, v_nombre);
      continue;
    end if;
    pend := pend || jsonb_build_object('perfil', v_perfil, 'desde', v_desde, 'a', v_a, 'dejo', v_dejo, 'nombre', v_nombre);
  end loop;
  if array_length(errores, 1) > 0 then raise exception '%', array_to_string(errores, ' · '); end if;

  -- Pasar de a uno, primero los que tienen el lugar libre. Si «Juan Pérez»
  -- pasa de 8va a 7ma y otro «Juan Pérez» de 7ma a 6ta, primero se mueve el
  -- de 7ma. Lo que nunca se libera es un nombre repetido de verdad.
  loop
    avance := false; resto := '[]'::jsonb;
    for m in select * from jsonb_array_elements(pend) loop
      v_id_a := m ->> 'perfil';
      if exists (select 1 from public.player_profiles where id = v_id_a and categoria = m ->> 'a') then
        if not (m ->> 'dejo')::boolean then resto := resto || m; continue; end if;
        -- En «Ex jugadores» se juntan los de todos los años: si el id ya está, se le agrega la temporada
        k := 1; v_id_a := (m ->> 'perfil') || '~' || t;
        while exists (select 1 from public.player_profiles where id = v_id_a and categoria = 'Ex jugadores') loop
          k := k + 1; v_id_a := (m ->> 'perfil') || '~' || t || '~' || k;
        end loop;
      end if;
      -- su cuenta de la app (si tiene)
      select auth_uid, activo into cu from public.usuarios
       where rol = 'jugador' and jugador_id = m ->> 'perfil' and jugador_cat = m ->> 'desde' limit 1;
      -- el sello nuevo hace que la copia de la nube gane sobre cualquier copia vieja de un celular o una compu
      update public.player_profiles
         set categoria = m ->> 'a', id = v_id_a, updated_at = now(),
             data = jsonb_set(case when jsonb_typeof(data) = 'object' then data else '{}'::jsonb end, '{_upd}', to_jsonb(public.temporada_ms()))
       where id = m ->> 'perfil' and categoria = m ->> 'desde';
      if not found then
        raise exception 'No se cambió nada: % ya no estaba en % (¿lo movió otra persona al mismo tiempo?).', m ->> 'nombre', m ->> 'desde';
      end if;
      if cu.auth_uid is not null then
        update public.usuarios
           set jugador_cat = m ->> 'a', jugador_id = v_id_a,
               activo = case when (m ->> 'dejo')::boolean then false else activo end
         where auth_uid = cu.auth_uid;
        n_cuentas := n_cuentas + 1;
      end if;
      -- Si en la división nueva había un perfil borrado con ese id, se olvida el borrado
      -- (si no, el dashboard de esa división borraría al jugador que llega)
      update public.app_settings set value = value - v_id_a, updated_at = now()
       where key = 'PROF_DELETED' and categoria = m ->> 'a' and jsonb_typeof(value) = 'object' and value ? v_id_a;
      insert into public.temporada_movimientos (temporada, fecha, perfil, nombre, desde, a, dejo, cuenta, cuenta_activa, creado_por, perfil_a)
      values (t, p_fecha, m ->> 'perfil', m ->> 'nombre', m ->> 'desde', m ->> 'a', (m ->> 'dejo')::boolean,
              cu.auth_uid, cu.activo, auth.uid(), case when v_id_a <> m ->> 'perfil' then v_id_a end);
      if (m ->> 'dejo')::boolean then n_dejaron := n_dejaron + 1; end if;
      hechos := hechos + 1; avance := true;
    end loop;
    pend := resto;
    exit when jsonb_array_length(pend) = 0 or not avance;
  end loop;
  if jsonb_array_length(pend) > 0 then
    raise exception 'No se cambió nada: en la división de destino ya hay otro jugador con el mismo nombre: %. Cambiale el nombre a uno de los dos (por ejemplo, agregando la inicial del segundo apellido) y volvé a intentar.',
      (select string_agg(format('%s (%s → %s)', x ->> 'nombre', x ->> 'desde', x ->> 'a'), ', ') from jsonb_array_elements(pend) x);
  end if;
  return jsonb_build_object('ok', true, 'temporada', t, 'pasaron', hechos - n_dejaron, 'dejaron', n_dejaron, 'cuentas', n_cuentas);
end $$;


-- ── 5. Deshacer (todo junto) ──────────────────────────────────────────────
create or replace function public.temporada_deshacer(p_temporada text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare r record; problemas text[] := '{}'; n integer := 0;
begin
  perform public.admin_guardia();
  perform pg_advisory_xact_lock(hashtext('tigre_temporada'));
  if not exists (select 1 from public.temporada_movimientos where temporada = p_temporada and estado = 'aplicado') then
    raise exception 'No hay nada aplicado de la temporada «%».', p_temporada;
  end if;
  -- Primero se revisa que se pueda volver todo
  for r in select * from public.temporada_movimientos where temporada = p_temporada and estado = 'aplicado' loop
    if not exists (select 1 from public.player_profiles where id = coalesce(r.perfil_a, r.perfil) and categoria = r.a) then
      problemas := problemas || format('%s ya no está en %s', r.nombre, r.a);
    end if;
  end loop;
  if array_length(problemas, 1) > 0 then
    raise exception 'No se deshizo nada: %.', array_to_string(problemas, ' · ');
  end if;
  -- Al revés del orden en que se hizo (así los «lugares» se liberan en orden)
  for r in select * from public.temporada_movimientos where temporada = p_temporada and estado = 'aplicado' order by id desc loop
    if exists (select 1 from public.player_profiles where id = r.perfil and categoria = r.desde) then
      raise exception 'No se deshizo nada: en % ya hay otro jugador «%».', r.desde, r.nombre;
    end if;
    update public.player_profiles
       set categoria = r.desde, id = r.perfil, updated_at = now(),
           data = jsonb_set(case when jsonb_typeof(data) = 'object' then data else '{}'::jsonb end, '{_upd}', to_jsonb(public.temporada_ms()))
     where id = coalesce(r.perfil_a, r.perfil) and categoria = r.a;
    if not found then raise exception 'No se deshizo nada: % ya no está en %.', r.nombre, r.a; end if;
    if r.cuenta is not null then
      update public.usuarios set jugador_cat = r.desde, jugador_id = r.perfil, activo = coalesce(r.cuenta_activa, activo)
       where auth_uid = r.cuenta and rol = 'jugador' and jugador_id = coalesce(r.perfil_a, r.perfil);
    end if;
    update public.app_settings set value = value - r.perfil, updated_at = now()
     where key = 'PROF_DELETED' and categoria = r.desde and jsonb_typeof(value) = 'object' and value ? r.perfil;
    update public.temporada_movimientos set estado = 'deshecho', deshecho_en = now() where id = r.id;
    n := n + 1;
  end loop;
  return jsonb_build_object('ok', true, 'temporada', p_temporada, 'volvieron', n);
end $$;


-- ── 6. Los que se fueron de mis divisiones ───────────────────────────────
--  El dashboard lo usa para que la división vieja no siga mostrando en Hoy a
--  los jugadores que pasaron (sus datos viejos siguen ahí, con su nombre).
--  También los que llegaron: el dashboard olvida un «perfil borrado» viejo con
--  el mismo id, para no borrar al que llega.
create or replace function public.temporada_salidas()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'salidas', coalesce((
      select jsonb_agg(distinct jsonb_build_object('categoria', m.desde, 'perfil', m.perfil, 'nombre', m.nombre, 'a', m.a))
      from public.temporada_movimientos m
      where m.estado = 'aplicado'
        and m.desde in (select public.mis_categorias())
        and not exists (select 1 from public.player_profiles p where p.id = m.perfil and p.categoria = m.desde)), '[]'::jsonb),
    'llegadas', coalesce((
      select jsonb_agg(jsonb_build_object('categoria', m.a, 'perfil', coalesce(m.perfil_a, m.perfil), 'desde', m.creado_en))
      from public.temporada_movimientos m
      where m.estado = 'aplicado' and not m.dejo
        and m.a in (select public.mis_categorias())
        and exists (select 1 from public.player_profiles p where p.id = coalesce(m.perfil_a, m.perfil) and p.categoria = m.a)), '[]'::jsonb))
$$;

-- ── 6b. Red de seguridad en la base ──────────────────────────────────────
--  Un celular o una compu que todavía tiene la división vieja guardada (no
--  recargó, estaba sin conexión) podría volver a subir al jugador que se fue
--  o pisar al que llegó con el mismo nombre. La base lo ignora: en la división
--  de donde se fue no se vuelve a dar de alta ese id, y al que llegó con el
--  mismo id sólo se le aceptan cambios hechos DESPUÉS del pase. Las funciones
--  del panel (que corren como dueño de la base) no pasan por acá.
-- Las consultas del disparador (con permiso para leer el registro de pases).
-- Sólo responden sobre divisiones de quien escribe (un jugador no averigua nada).
create or replace function public.temporada_copia_vieja(p_id text, p_cat text, p_upd bigint, p_nuevo boolean)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select p_cat in (select public.mis_categorias())
     and exists (select 1 from public.temporada_movimientos m
                 where m.estado = 'aplicado' and m.perfil = p_id and m.desde = p_cat
                   and exists (select 1 from public.player_profiles p where p.id = coalesce(m.perfil_a, m.perfil) and p.categoria = m.a)
                   -- un alta nueva con el id del que se fue: siempre es una copia vieja;
                   -- un cambio a un perfil que existe (el que llegó con el mismo id): si es anterior al pase
                   and (p_nuevo or coalesce(p_upd, 0) < (extract(epoch from m.creado_en) * 1000)::bigint))
$$;
drop function if exists public.temporada_copia_vieja(text, text, bigint);
drop function if exists public.temporada_borrado_reciente(text, text);
revoke all on function public.temporada_copia_vieja(text, text, bigint, boolean) from public, anon;
grant execute on function public.temporada_copia_vieja(text, text, bigint, boolean) to authenticated;

-- El disparador corre con el usuario que escribe: así sabe si viene del
-- dashboard (authenticated) o de una función del panel (dueño de la base).
create or replace function public.temporada_proteger_perfil()
returns trigger
language plpgsql
set search_path = public
as $$
declare existe boolean;
begin
  if current_user not in ('authenticated', 'anon') then return new; end if;
  -- ¿Es un alta o el cambio de un perfil que ya está? (en «upsert» el disparador
  -- de alta corre antes de saber si hay conflicto)
  existe := tg_op = 'UPDATE' or exists (select 1 from public.player_profiles p where p.id = new.id and p.categoria = new.categoria);
  if public.temporada_copia_vieja(new.id, new.categoria,
       case when jsonb_typeof(new.data -> '_upd') = 'number' then (new.data ->> '_upd')::numeric::bigint else 0 end,
       not existe) then
    return null;            -- copia vieja: se ignora sin error (así el dashboard no reintenta)
  end if;
  return new;
end $$;
drop trigger if exists temporada_proteger_perfil on public.player_profiles;
create trigger temporada_proteger_perfil
  before insert or update on public.player_profiles
  for each row execute function public.temporada_proteger_perfil();


-- ── 7. El recorrido de un jugador (para su app) ──────────────────────────
--  Desde su división actual hacia atrás: en qué división estuvo y entre qué
--  fechas. Ej.: 7ma desde el 05/01/2027 · 8va hasta el 04/01/2027.
create or replace function public.jugador_periodos(p_perfil text, p_cat text)
returns table (categoria text, desde date, hasta date)
language sql
stable
security definer
set search_path = public
as $$
  -- Cada paso hacia atrás es el pase que lo trajo a esa división (por orden de
  -- registro). La división vieja incluye el día del pase: lo cargado esa
  -- mañana en el vestuario viejo también es suyo.
  with recursive cadena(cat, hasta, idmov, nivel) as (
    select p_cat, null::date, null::bigint, 0
    union all
    select m.desde, m.fecha, m.id, c.nivel + 1
    from cadena c
    join lateral (
      select mm.id, mm.desde, mm.fecha from public.temporada_movimientos mm
      where mm.perfil = p_perfil and mm.a = c.cat and mm.estado = 'aplicado' and not mm.dejo
        and (c.idmov is null or mm.id < c.idmov)
      order by mm.id desc limit 1
    ) m on true
    where c.nivel < 12
  )
  select c.cat,
         (select mm.fecha from public.temporada_movimientos mm
           where mm.perfil = p_perfil and mm.a = c.cat and mm.estado = 'aplicado' and not mm.dejo
             and (c.idmov is null or mm.id < c.idmov)
           order by mm.id desc limit 1),
         c.hasta
  from cadena c
$$;
revoke all on function public.jugador_periodos(text, text) from public, anon, authenticated;

-- ¿Un dato de esa división y esa fecha es de su época ahí? (si la división no
-- está en su recorrido —pasajes viejos— o la fecha no es AAAA-MM-DD, sí)
create or replace function public.jugador_en_periodo(p_perfil text, p_cat text, p_div text, p_fecha text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select case
    when coalesce(p_fecha, '') !~ '^\d{4}-\d{2}-\d{2}' then true
    when not exists (select 1 from public.jugador_periodos(p_perfil, p_cat) pe where pe.categoria = p_div) then true
    else exists (select 1 from public.jugador_periodos(p_perfil, p_cat) pe
                 where pe.categoria = p_div
                   and (pe.desde is null or left(p_fecha, 10) >= pe.desde::text)
                   and (pe.hasta is null or left(p_fecha, 10) <= pe.hasta::text))
  end
$$;
revoke all on function public.jugador_en_periodo(text, text, text, text) from public, anon, authenticated;

-- Las divisiones de un jugador: la actual, las de sus pasajes y su recorrido
create or replace function public.jugador_divisiones(p_perfil text, p_cat text)
returns setof text
language sql
stable
security definer
set search_path = public
as $$
  select p_cat
  union
  select categoria from public.pasajes where player_key = p_perfil
  union
  select categoria from public.jugador_periodos(p_perfil, p_cat)
$$;
revoke all on function public.jugador_divisiones(text, text) from public, anon, authenticated;


-- ── 8. Lo que ve el jugador: también lo de sus divisiones anteriores ─────
--  Igual que antes (paso 7b), pero el wellness, la PSE, los partidos y la
--  antropometría se buscan en cada división por la que pasó, SÓLO en las
--  fechas en que estuvo ahí.
create or replace function public.jugador_mis_datos(p_dias integer default 180)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  yo record; n text; v_desde date; divs text[]; res jsonb; movido boolean;
begin
  select * into yo from public.mi_jugador();
  if yo.perfil is null then
    raise exception 'Esta cuenta no está vinculada a ningún jugador. Avisale a tu preparador físico.';
  end if;
  n := public.nombre_norm(yo.nombre);
  v_desde := public.hoy_ar() - least(greatest(coalesce(p_dias, 180), 14), 800);
  divs := array(select public.jugador_divisiones(yo.perfil, yo.categoria));
  -- ¿Pasó de división alguna vez? (si no, todo sale exactamente como antes del paso 9)
  movido := (select count(*) from public.jugador_periodos(yo.perfil, yo.categoria)) > 1;


  res := jsonb_build_object(
    'yo', jsonb_build_object(
      'perfil', yo.perfil, 'categoria', yo.categoria, 'nombre', yo.nombre,
      'pos', (select p.data ->> 'pos' from public.player_profiles p
              where p.id = yo.perfil and p.categoria = yo.categoria)),
    'layout_wellness', (select value from public.app_settings where key = 'WELLNESS_LAYOUT' and categoria = yo.categoria),
    'layout_pse',      (select value from public.app_settings where key = 'PSE_LAYOUT'      and categoria = yo.categoria),

    'wellness', coalesce((
      select jsonb_agg(jsonb_build_object('date', w.date, 'readiness', w.readiness, 'fields', w.fields,
                                          'dolor', w.dolor, 'zona', w.dolor_zona) order by w.date)
      from public.wellness_data w
      join public.jugador_periodos(yo.perfil, yo.categoria) pe on pe.categoria = w.categoria
                  and (pe.desde is null or w.date >= pe.desde) and (pe.hasta is null or w.date <= pe.hasta)
      where w.date >= v_desde and public.nombre_norm(w.name) = n), '[]'::jsonb),
    'pse', coalesce((
      select jsonb_agg(jsonb_build_object('date', s.date, 'pse', s.pse, 'min', public.num(s.fields -> '_min'))
                       order by s.date)
      from public.pse_data s
      join public.jugador_periodos(yo.perfil, yo.categoria) pe on pe.categoria = s.categoria
                  and (pe.desde is null or s.date >= pe.desde) and (pe.hasta is null or s.date <= pe.hasta)
      where s.date >= v_desde and public.nombre_norm(s.name) = n), '[]'::jsonb),

    -- Sus tests: SÓLO de su división y de las divisiones por las que pasó
    'tests', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'testId', x ->> 'testId', 'date', x ->> 'date',
                                          'val', x -> 'val', 'valI', x -> 'valI', 'valD', x -> 'valD'))
      from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
      where a.key = 'TST_DATA' and a.categoria = any(divs) and public.nombre_norm(x ->> 'name') = n
        and (a.categoria = yo.categoria and not movido or public.jugador_en_periodo(yo.perfil, yo.categoria, a.categoria, x ->> 'date'))), '[]'::jsonb),
    'resi', coalesce((
      select jsonb_agg(jsonb_build_object('div', a.categoria, 'date', t ->> 'date', 'type', t ->> 'type',
                                          'name', t ->> 'name', 'value', p -> 'value'))
      from public.app_settings a,
           jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) t,
           jsonb_array_elements(case when jsonb_typeof(t -> 'players') = 'array' then t -> 'players' else '[]'::jsonb end) p
      where a.key = 'RESI_TESTS' and a.categoria = any(divs) and public.nombre_norm(p ->> 'name') = n
        and (a.categoria = yo.categoria and not movido or public.jugador_en_periodo(yo.perfil, yo.categoria, a.categoria, t ->> 'date'))), '[]'::jsonb),
    'catalogo', (select value from public.app_settings where key = 'TST_CATALOG' and categoria = yo.categoria),

    -- Su plantel: el último valor de cada compañero, ordenado por VALOR (sin nombres ni orden que los delate)
    'tests_plantel', coalesce((
      select jsonb_object_agg(tid, vals) from (
        select tid, jsonb_agg(v order by v) as vals from (
          select distinct on (x ->> 'testId', public.nombre_norm(x ->> 'name'))
                 x ->> 'testId' as tid,
                 coalesce(public.num(x -> 'val'),
                          (public.num(x -> 'valI') + public.num(x -> 'valD')) / 2,
                          public.num(x -> 'valI'), public.num(x -> 'valD')) as v
          from public.app_settings a, jsonb_array_elements(case when jsonb_typeof(a.value) = 'array' then a.value else '[]'::jsonb end) x
          where a.key = 'TST_DATA' and a.categoria = yo.categoria and x ->> 'testId' is not null
            and coalesce(x ->> 'date', '') <> '' and public.nombre_norm(x ->> 'name') <> ''
          order by x ->> 'testId', public.nombre_norm(x ->> 'name'), x ->> 'date' desc nulls last
        ) u where v is not null group by tid
      ) g), '{}'::jsonb),

    'partidos', coalesce((
      select jsonb_agg(jsonb_build_object(
               'fecha', m.fecha, 'rival', m.rival, 'result', m.data ->> 'result', 'comp', m.data ->> 'comp',
               'yo', (select p from jsonb_array_elements(m.data -> 'players') p
                      where public.nombre_norm(p ->> 'name') = n limit 1),
               'equipo', (select jsonb_build_object(
                     'n', count(*),
                     'mts90', avg(public.num(p -> 'mts') * 90 / public.num(p -> 'min')),
                     'hsr90', avg(public.num(p -> 'hsr') * 90 / public.num(p -> 'min')),
                     'spr90', avg(public.num(p -> 'spr') * 90 / public.num(p -> 'min')),
                     'ad90',  avg((coalesce(public.num(p -> 'acc'), 0) + coalesce(public.num(p -> 'dcc'), 0)) * 90 / public.num(p -> 'min')),
                     'vmax',  avg(public.num(p -> 'vmax')))
                  from jsonb_array_elements(m.data -> 'players') p
                  where public.num(p -> 'min') >= 45))
             order by m.fecha)
      from public.matches m
      join public.jugador_periodos(yo.perfil, yo.categoria) pe on pe.categoria = m.categoria
                  and (pe.desde is null or m.fecha::text >= pe.desde::text) and (pe.hasta is null or m.fecha::text <= pe.hasta::text)
      where jsonb_typeof(m.data -> 'players') = 'array'
        and m.fecha::text >= v_desde::text
        and exists (select 1 from jsonb_array_elements(m.data -> 'players') p where public.nombre_norm(p ->> 'name') = n)
      ), '[]'::jsonb),

    'antropometria', case when not movido then coalesce((
      select records from public.nutrition_data where player_key = yo.perfil and categoria = yo.categoria), '[]'::jsonb)
    else coalesce((
      select jsonb_agg(r order by r ->> 'date')
      from public.nutrition_data nd
      join public.jugador_periodos(yo.perfil, yo.categoria) pe on pe.categoria = nd.categoria,
           jsonb_array_elements(case when jsonb_typeof(nd.records) = 'array' then nd.records else '[]'::jsonb end) r
      where nd.player_key = yo.perfil
        and public.jugador_en_periodo(yo.perfil, yo.categoria, nd.categoria, r ->> 'date')), '[]'::jsonb) end
  );
  return res;
end $$;


-- ── 8b. Renombrar una división también cambia el registro de pases y las
--  cuentas de los jugadores (igual que en el paso 3, con dos líneas más)
create or replace function public.admin_renombrar_division(p_viejo text, p_nuevo text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare t record;
        v_nuevo text := trim(coalesce(p_nuevo, ''));
        v_mov   bigint := 0;
        v_n     bigint;
begin
  perform public.admin_guardia();
  if v_nuevo = '' then
    raise exception 'Falta el nombre nuevo.';
  end if;
  if not exists (select 1 from public.categorias where nombre = p_viejo) then
    raise exception 'No existe una división llamada "%".', p_viejo;
  end if;
  if exists (select 1 from public.categorias where lower(nombre) = lower(v_nuevo)) then
    raise exception 'Ya existe una división llamada "%". Elegí otro nombre.', v_nuevo;
  end if;

  -- La nueva nace con el mismo lugar en la lista que tenía la vieja.
  insert into public.categorias (nombre, orden, activa)
  select v_nuevo, orden, activa from public.categorias where nombre = p_viejo;

  -- Primero los que apuntan a categorias por clave foránea.
  update public.usuario_alcance set categoria = v_nuevo where categoria = p_viejo;
  update public.pasajes          set categoria = v_nuevo where categoria = p_viejo;
  -- (paso 9) el registro de pases y las cuentas de la app de los jugadores
  update public.temporada_movimientos set desde = v_nuevo where desde = p_viejo;
  update public.temporada_movimientos set a = v_nuevo where a = p_viejo;
  update public.usuarios set jugador_cat = v_nuevo where rol = 'jugador' and jugador_cat = p_viejo;

  -- Y después todas las tablas de datos, una por una.
  for t in
    select c.table_name
    from information_schema.columns c
    join information_schema.tables x
      on x.table_schema = c.table_schema and x.table_name = c.table_name
     and x.table_type = 'BASE TABLE'
    where c.table_schema = 'public'
      and c.column_name = 'categoria'
      and c.table_name not in ('usuario_alcance', 'pasajes')
  loop
    execute format('update public.%I set categoria = %L where categoria = %L',
                   t.table_name, v_nuevo, p_viejo);
    get diagnostics v_n = row_count;
    v_mov := v_mov + v_n;
  end loop;

  delete from public.categorias where nombre = p_viejo;
  return 'Listo: "' || p_viejo || '" ahora es "' || v_nuevo || '". Se movieron '
         || v_mov || ' filas de datos.';
end $$;



-- ── 9. Permisos ───────────────────────────────────────────────────────────
revoke all on function public.temporada_plan()                          from public, anon;
revoke all on function public.temporada_aplicar(text, date, jsonb)      from public, anon;
revoke all on function public.temporada_deshacer(text)                  from public, anon;
revoke all on function public.temporada_salidas()                       from public, anon;
revoke all on function public.jugador_mis_datos(integer)                from public, anon;
grant execute on function public.temporada_plan()                       to authenticated;
grant execute on function public.temporada_aplicar(text, date, jsonb)   to authenticated;
grant execute on function public.temporada_deshacer(text)               to authenticated;
grant execute on function public.temporada_salidas()                    to authenticated;
grant execute on function public.jugador_mis_datos(integer)             to authenticated;


-- ── Cómo quedó ────────────────────────────────────────────────────────────
select 'Cambio de temporada' as que,
       case when to_regclass('public.temporada_movimientos') is not null
             and (select count(*) from pg_proc where proname in ('temporada_plan', 'temporada_aplicar', 'temporada_deshacer',
                                                                 'temporada_salidas', 'jugador_periodos')) = 5
            then 'listo' else 'FALTA ALGO' end as estado
union all
select 'Divisiones con pase sugerido',
       coalesce((select string_agg(nombre || ' → ' || public.temporada_sugerido(nombre), ' · ' order by orden)
                 from public.categorias where activa and public.temporada_sugerido(nombre) is not null), 'ninguna')
union all
select 'Temporadas aplicadas',
       (select count(distinct temporada)::text from public.temporada_movimientos where estado = 'aplicado');

-- ══ PROPIO DEL CLUB NUEVO ════════════════════════════════════════════════

-- 1. La identidad del club (nombre, escudo, colores y minutos de partido de
--    cada división) vive en una sola fila: app_settings · CLUB_IDENTIDAD ·
--    'Club'. La leen todas las cuentas; la cambia coordinación.
drop policy if exists club_identidad_ver on public.app_settings;
drop policy if exists club_identidad_alta on public.app_settings;
drop policy if exists club_identidad_cambio on public.app_settings;
create policy club_identidad_ver on public.app_settings for select to authenticated
  using (categoria = 'Club' and key = 'CLUB_IDENTIDAD');
create policy club_identidad_alta on public.app_settings for insert to authenticated
  with check (categoria = 'Club' and key = 'CLUB_IDENTIDAD' and public.mi_rol() = 'coordinacion');
create policy club_identidad_cambio on public.app_settings for update to authenticated
  using (categoria = 'Club' and key = 'CLUB_IDENTIDAD' and public.mi_rol() = 'coordinacion')
  with check (categoria = 'Club' and key = 'CLUB_IDENTIDAD' and public.mi_rol() = 'coordinacion');

-- 2. Nombre, colores y escudo para la pantalla de entrada y la app de los
--    jugadores (antes de iniciar sesión). No incluye nada más.
create or replace function public.club_identidad_publica()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object('name', value->>'name', 'c1', value->>'c1', 'c2', value->>'c2',
                            'c3', value->>'c3', 'escudo', value->>'escudo')
  from public.app_settings
  where key = 'CLUB_IDENTIDAD' and categoria = 'Club';
$$;
revoke all on function public.club_identidad_publica() from public;
grant execute on function public.club_identidad_publica() to anon, authenticated;

-- 3. La primera cuenta del club es coordinación. Si la cuenta se crea
--    DESPUÉS de correr este archivo, igual queda como coordinación (sólo
--    mientras el club no tenga ninguna; después no hace nada).
create or replace function public.club_primera_cuenta()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (select 1 from public.usuarios) then
    insert into public.usuarios (auth_uid, nombre, email, rol)
    values (new.id, coalesce(new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1)), new.email, 'coordinacion')
    on conflict (auth_uid) do nothing;
  end if;
  return new;
end $$;
drop trigger if exists club_primera_cuenta on auth.users;
create trigger club_primera_cuenta after insert on auth.users
  for each row execute function public.club_primera_cuenta();
revoke all on function public.club_primera_cuenta() from public, anon, authenticated;

-- ══ LISTO ═══════════════════════════════════════════════════════════════
select 'Base del club instalada' as resultado,
       (select count(*) from public.roles_permisos) as permisos_por_rol,
       (select count(*) from public.usuarios where rol = 'coordinacion') as cuentas_de_coordinacion;

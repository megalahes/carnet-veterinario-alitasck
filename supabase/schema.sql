-- Carnet digital AlitasCk: esquema para Supabase (Postgres)
-- Mascotas, consultas, vacunas, pesos, citas, refugios y donaciones.

create table if not exists duenos (
  telefono   text primary key,
  nombre     text not null,
  creado     timestamptz default now()
);

create table if not exists mascotas (
  id         uuid primary key default gen_random_uuid(),
  telefono   text not null references duenos(telefono),
  nombre     text not null,
  especie    text not null check (especie in ('perro','gato','ave','otro')),
  raza       text,
  sexo       text,
  nacimiento date,
  notas      text,
  creado     timestamptz default now()
);

create table if not exists consultas (
  id           uuid primary key default gen_random_uuid(),
  mascota_id   uuid not null references mascotas(id) on delete cascade,
  fecha        date not null default current_date,
  medico       text,
  motivo       text not null,
  diagnostico  text,
  tratamiento  text,
  peso_kg      numeric(7,3),
  creado       timestamptz default now()
);

create table if not exists vacunas (
  id          uuid primary key default gen_random_uuid(),
  mascota_id  uuid not null references mascotas(id) on delete cascade,
  vacuna      text not null,
  aplicada    date not null,
  proxima     date,
  unique (mascota_id, vacuna, aplicada)
);

create table if not exists pesos (
  id          uuid primary key default gen_random_uuid(),
  mascota_id  uuid not null references mascotas(id) on delete cascade,
  fecha       date not null default current_date,
  peso_kg     numeric(7,3) not null
);

create table if not exists citas (
  id          uuid primary key default gen_random_uuid(),
  mascota_id  uuid not null references mascotas(id) on delete cascade,
  fecha       date not null,
  hora        time,
  motivo      text,
  estado      text default 'pendiente' check (estado in ('pendiente','confirmada','atendida','cancelada'))
);

create table if not exists refugios (
  id          uuid primary key default gen_random_uuid(),
  nombre      text not null,
  tipo        text not null check (tipo in ('perros','gatos','aliados')),
  ciudad      text,
  descripcion text,
  necesita    text[] default '{}',
  meta_mes    numeric(10,2) default 0,
  animales    int default 0,
  verificado  boolean default false,   -- solo los verificados se muestran al público
  creado      timestamptz default now()
);

create table if not exists donaciones (
  id          uuid primary key default gen_random_uuid(),
  refugio_id  uuid not null references refugios(id),
  nombre      text not null,
  telefono    text not null,
  tipo        text not null check (tipo in ('dinero','insumos')),
  monto       numeric(10,2) default 0,
  detalle     text,
  estado      text default 'por confirmar' check (estado in ('por confirmar','confirmada','recibida','cancelada')),
  creado      timestamptz default now()
);

-- Lo recaudado del mes cuenta solo lo confirmado con comprobante.
create or replace view refugios_publicos as
select r.*,
       coalesce((select sum(d.monto) from donaciones d
                 where d.refugio_id = r.id and d.estado = 'confirmada'
                   and d.creado >= date_trunc('month', now())), 0) as recaudado_mes
from refugios r
where r.verificado;

-- Próximo de cada mascota: lo que lee el portal y lo que Alison recuerda a las 9:00.
create or replace view proximos as
select m.id as mascota_id, m.nombre, m.telefono,
       (select min(c.fecha) from citas c where c.mascota_id = m.id and c.estado in ('pendiente','confirmada') and c.fecha >= current_date) as proxima_cita,
       (select min(v.proxima) from vacunas v where v.mascota_id = m.id and v.proxima is not null) as proxima_vacuna
from mascotas m;

-- Seguridad: el público no lee tablas clínicas directo.
alter table duenos     enable row level security;
alter table mascotas   enable row level security;
alter table consultas  enable row level security;
alter table vacunas    enable row level security;
alter table pesos      enable row level security;
alter table citas      enable row level security;
alter table refugios   enable row level security;
alter table donaciones enable row level security;

-- Cualquiera puede ver refugios verificados y registrar una donación (queda "por confirmar").
create policy "ver refugios verificados" on refugios for select using (verificado);
create policy "registrar donacion" on donaciones for insert with check (estado = 'por confirmar');

-- El dueño entra con teléfono + código que manda Alison (Supabase Auth por teléfono);
-- solo ve las mascotas de su número.
create policy "dueno ve sus mascotas" on mascotas for select
  using (telefono = (auth.jwt() ->> 'phone'));
create policy "dueno ve sus consultas" on consultas for select
  using (mascota_id in (select id from mascotas where telefono = (auth.jwt() ->> 'phone')));
create policy "dueno ve sus vacunas" on vacunas for select
  using (mascota_id in (select id from mascotas where telefono = (auth.jwt() ->> 'phone')));
create policy "dueno ve sus pesos" on pesos for select
  using (mascota_id in (select id from mascotas where telefono = (auth.jwt() ->> 'phone')));
create policy "dueno ve sus citas" on citas for select
  using (mascota_id in (select id from mascotas where telefono = (auth.jwt() ->> 'phone')));
-- El médico y Alison (n8n) escriben con la service role key, que salta RLS.

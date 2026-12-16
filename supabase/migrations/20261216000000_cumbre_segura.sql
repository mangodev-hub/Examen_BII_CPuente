-- Cumbre Segura · esquema para Supabase
-- Sin Supabase Auth: la app usa usuarios "quemados" (ver lib/core/constants/demo_data.dart)
-- y entra con la clave pública (anon). Por eso las políticas abren lectura/escritura
-- al rol anon SOLO en estas tablas y SOLO en las operaciones que la app necesita.

-- ---------------------------------------------------------------------------
-- Posiciones del andinista (una cada 15 s)
-- ---------------------------------------------------------------------------
create table if not exists public.positions (
  id          bigint generated always as identity primary key,
  climber_id  text             not null,
  latitude    double precision not null check (latitude between -90 and 90),
  longitude   double precision not null check (longitude between -180 and 180),
  altitude    double precision,
  accuracy    double precision,
  recorded_at timestamptz      not null default now()
);

create index if not exists positions_climber_recorded_idx
  on public.positions (climber_id, recorded_at desc);

-- ---------------------------------------------------------------------------
-- Eventos de caída (se guardan cuando la cuenta regresiva llega a cero)
-- ---------------------------------------------------------------------------
create table if not exists public.fall_events (
  id          uuid             primary key default gen_random_uuid(),
  climber_id  text             not null,
  detected_at timestamptz      not null,
  status      text             not null default 'alert_sent'
                               check (status in ('alert_sent', 'acknowledged')),
  source      text             not null check (source in ('real', 'simulated')),
  latitude    double precision,
  longitude   double precision,
  altitude    double precision,
  created_at  timestamptz      not null default now()
);

create index if not exists fall_events_climber_detected_idx
  on public.fall_events (climber_id, detected_at desc);

-- ---------------------------------------------------------------------------
-- Chat andinista <-> rescatista (+ mensajes del sistema)
-- ---------------------------------------------------------------------------
create table if not exists public.messages (
  id              uuid        primary key default gen_random_uuid(),
  conversation_id text        not null,
  sender_id       text        not null,
  sender_role     text        not null check (sender_role in ('climber', 'rescuer', 'system')),
  body            text        not null check (char_length(body) between 1 and 1000),
  created_at      timestamptz not null default now()
);

create index if not exists messages_conversation_created_idx
  on public.messages (conversation_id, created_at);

-- ---------------------------------------------------------------------------
-- Row Level Security (demo sin login)
-- ---------------------------------------------------------------------------
alter table public.positions   enable row level security;
alter table public.fall_events enable row level security;
alter table public.messages    enable row level security;

drop policy if exists "demo: leer posiciones"     on public.positions;
drop policy if exists "demo: guardar posiciones"  on public.positions;
create policy "demo: leer posiciones"    on public.positions for select to anon using (true);
create policy "demo: guardar posiciones" on public.positions for insert to anon with check (true);

drop policy if exists "demo: leer caídas"        on public.fall_events;
drop policy if exists "demo: guardar caídas"     on public.fall_events;
drop policy if exists "demo: marcar caída vista" on public.fall_events;
create policy "demo: leer caídas"        on public.fall_events for select to anon using (true);
create policy "demo: guardar caídas"     on public.fall_events for insert to anon with check (true);
create policy "demo: marcar caída vista" on public.fall_events for update to anon
  using (true) with check (status in ('alert_sent', 'acknowledged'));

drop policy if exists "demo: leer mensajes"    on public.messages;
drop policy if exists "demo: enviar mensajes"  on public.messages;
create policy "demo: leer mensajes"   on public.messages for select to anon using (true);
create policy "demo: enviar mensajes" on public.messages for insert to anon with check (true);

-- ---------------------------------------------------------------------------
-- Realtime: la app escucha cambios de estas tablas sin recargar
-- ---------------------------------------------------------------------------
do $$
declare
  t text;
begin
  foreach t in array array['positions', 'fall_events', 'messages'] loop
    if not exists (
      select 1 from pg_publication_tables
      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = t
    ) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

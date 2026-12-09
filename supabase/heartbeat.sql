-- NephroWoche – Nachtrag 09.12.2026: Herzschlag-Tabelle für den Keep-alive.
-- Einmal im SQL Editor des Supabase-Projekts ausführen (steht auch in setup.sql). Kann gefahrlos mehrfach laufen.
create table if not exists nw_heartbeat (
  id int primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now(),
  pings bigint not null default 0
);
alter table nw_heartbeat enable row level security;
revoke all on nw_heartbeat from anon, authenticated;
grant all on nw_heartbeat to service_role;

create or replace function nw_ping() returns timestamptz
language sql security definer set search_path = public as $$
  insert into nw_heartbeat(id, pinged_at, pings) values (1, now(), 1)
  on conflict (id) do update set pinged_at = now(), pings = nw_heartbeat.pings + 1
  returning pinged_at;
$$;
revoke all on function nw_ping() from public, anon, authenticated;
grant execute on function nw_ping() to service_role;

notify pgrst, 'reload schema';
select nw_ping();

-- =====================================================================
-- Add country/state/city FKs to public.devices, plus an integrity trigger
-- so the three columns can never disagree about geography.
--
-- Applied via Supabase migrations:
--   devices_add_location_fks
--
-- Existing 11 rows are backfilled to (Myanmar, Yangon, Ahlone) — the
-- only enabled country in the lookup tables right now. Once backfilled,
-- the columns are flipped to NOT NULL.
--
-- ON DELETE RESTRICT: deleting a country/state/city used by any device
-- is rejected (admin must reassign first). Far less surprising than
-- silent CASCADE.
-- =====================================================================

alter table public.devices
  add column country_id bigint references public.countries(id) on delete restrict,
  add column state_id   bigint references public.states(id)    on delete restrict,
  add column city_id    bigint references public.cities(id)    on delete restrict;

update public.devices
   set country_id = 151,
       state_id   = 1,
       city_id    = 1
 where country_id is null;

alter table public.devices
  alter column country_id set not null,
  alter column state_id   set not null,
  alter column city_id    set not null;

create index devices_country_id_idx on public.devices (country_id);
create index devices_state_id_idx   on public.devices (state_id);
create index devices_city_id_idx    on public.devices (city_id);

-- ---------------------------------------------------------------------
-- Integrity trigger: state must belong to the device's country, and
-- city must belong to the device's state. Without this, the three FKs
-- could each be valid but disagree (e.g. Myanmar / Yangon / Mandalay
-- city). We enforce it at the DB so app code can stay simple.
-- ---------------------------------------------------------------------

create or replace function public.tg_devices_check_location_consistency()
returns trigger language plpgsql as $$
declare
  v_state_country bigint;
  v_city_state    bigint;
begin
  select country_id into v_state_country
    from public.states where id = new.state_id;
  if v_state_country is null then
    raise exception 'state % does not exist', new.state_id;
  end if;
  if v_state_country <> new.country_id then
    raise exception 'state % belongs to country %, not %',
      new.state_id, v_state_country, new.country_id;
  end if;

  select state_id into v_city_state
    from public.cities where id = new.city_id;
  if v_city_state is null then
    raise exception 'city % does not exist', new.city_id;
  end if;
  if v_city_state <> new.state_id then
    raise exception 'city % belongs to state %, not %',
      new.city_id, v_city_state, new.state_id;
  end if;

  return new;
end $$;

create trigger devices_check_location_consistency
  before insert or update of country_id, state_id, city_id
  on public.devices
  for each row execute function public.tg_devices_check_location_consistency();

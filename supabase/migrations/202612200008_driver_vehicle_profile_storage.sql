-- Consolidated driver, vehicle, license, profile security, and private storage
-- schema. Safe to apply after the earlier project migrations.

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default '',
  email text not null default '',
  phone text not null default '',
  gender text not null default 'Prefer not to say',
  bio text not null default '',
  photo_url text,
  verified boolean not null default false,
  rating_average double precision not null default 0,
  rating_count integer not null default 0,
  completed_rides integer not null default 0,
  role text not null default 'passenger'
    check (role in ('passenger', 'driver', 'both')),
  driver_status text not null default 'none'
    check (driver_status in ('none', 'pending', 'verified', 'rejected')),
  rejection_reason text
);

alter table public.profiles
  add column if not exists name text not null default '',
  add column if not exists email text not null default '',
  add column if not exists phone text not null default '',
  add column if not exists gender text not null default 'Prefer not to say',
  add column if not exists bio text not null default '',
  add column if not exists photo_url text,
  add column if not exists verified boolean not null default false,
  add column if not exists rating_average double precision not null default 0,
  add column if not exists rating_count integer not null default 0,
  add column if not exists completed_rides integer not null default 0,
  add column if not exists role text not null default 'passenger',
  add column if not exists driver_status text not null default 'none',
  add column if not exists rejection_reason text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.profiles'::regclass
      and conname = 'profiles_role_valid'
  ) then
    alter table public.profiles
      add constraint profiles_role_valid
      check (role in ('passenger', 'driver', 'both'));
  end if;
  if not exists (
    select 1 from pg_constraint
    where conrelid = 'public.profiles'::regclass
      and conname = 'profiles_driver_status_valid'
  ) then
    alter table public.profiles
      add constraint profiles_driver_status_valid
      check (driver_status in ('none', 'pending', 'verified', 'rejected'));
  end if;
end;
$$;

-- Remove older permissive policies before changing columns referenced by them.
do $$
declare p record;
begin
  for p in
    select schemaname, tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in ('profiles', 'vehicles', 'driver_licenses')
  loop
    execute format('drop policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
  end loop;
end;
$$;

alter table public.profiles
  drop column if exists cnic_number,
  drop column if exists cnic_front,
  drop column if exists cnic_back,
  drop column if exists cnic_front_photo,
  drop column if exists cnic_back_photo,
  drop column if exists cnic_front_path,
  drop column if exists cnic_back_path,
  drop column if exists cnic_front_url,
  drop column if exists cnic_back_url;

create table if not exists public.vehicles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  make_model text not null,
  color text not null,
  plate_number text not null,
  seats integer not null default 4 check (seats > 0),
  photo_path text
);

alter table public.vehicles
  add column if not exists user_id uuid references auth.users (id) on delete cascade,
  add column if not exists make_model text not null default '',
  add column if not exists color text not null default '',
  add column if not exists plate_number text not null default '',
  add column if not exists seats integer not null default 4,
  add column if not exists photo_path text;

create unique index if not exists vehicles_user_id_unique
  on public.vehicles (user_id);

do $$
begin
  if not exists (select 1 from public.vehicles where user_id is null) then
    alter table public.vehicles alter column user_id set not null;
  end if;
end;
$$;

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'vehicles'
      and column_name = 'photo_url'
  ) then
    execute 'update public.vehicles set photo_path = photo_url where photo_path is null';
    execute 'alter table public.vehicles drop column photo_url';
  end if;
end;
$$;

create table if not exists public.driver_licenses (
  user_id uuid primary key references auth.users (id) on delete cascade,
  license_number text not null,
  license_expiry date not null,
  ocr_match boolean not null default false,
  name_match boolean not null default false,
  license_photo_path text not null,
  license_back_photo_path text,
  updated_at timestamptz not null default now()
);

alter table public.driver_licenses
  add column if not exists license_number text not null default '',
  add column if not exists license_expiry date,
  add column if not exists ocr_match boolean not null default false,
  add column if not exists name_match boolean not null default false,
  add column if not exists license_photo_path text,
  add column if not exists license_back_photo_path text,
  add column if not exists updated_at timestamptz not null default now();

do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_licenses'
      and column_name = 'front_path'
  ) then
    execute 'update public.driver_licenses set license_photo_path = front_path where license_photo_path is null';
    execute 'alter table public.driver_licenses drop column front_path';
  end if;
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'driver_licenses'
      and column_name = 'back_path'
  ) then
    execute 'update public.driver_licenses set license_back_photo_path = back_path where license_back_photo_path is null';
    execute 'alter table public.driver_licenses drop column back_path';
  end if;
end;
$$;

alter table public.driver_licenses
  alter column license_number drop default,
  alter column license_number set not null,
  alter column license_expiry set not null,
  alter column license_photo_path set not null;

-- New accounts receive their selected role, but driver approval always starts
-- pending and is never trusted from editable auth user metadata.
create or replace function public.handle_new_auth_user_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  selected_role text := coalesce(new.raw_user_meta_data ->> 'role', 'passenger');
begin
  if selected_role not in ('passenger', 'driver', 'both') then
    selected_role := 'passenger';
  end if;
  insert into public.profiles (id, name, email, phone, gender, role, driver_status)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', 'Hummrah User'),
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'phone', ''),
    coalesce(new.raw_user_meta_data ->> 'gender', 'Prefer not to say'),
    selected_role,
    case when selected_role = 'passenger' then 'none' else 'pending' end
  )
  on conflict (id) do update set
    name = excluded.name,
    email = excluded.email,
    phone = excluded.phone,
    gender = excluded.gender;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
  after insert on auth.users
  for each row execute function public.handle_new_auth_user_profile();

-- Only a trusted database/admin caller may change role, driver status, or the
-- rejection reason. Auth signup and the license trigger run as the DB owner.
create or replace function public.protect_profile_driver_review_fields()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('postgres', 'supabase_admin', 'service_role')
     or coalesce(auth.role(), '') = 'service_role' then
    return new;
  end if;

  if tg_op = 'INSERT' then
    new.role := 'passenger';
    new.driver_status := 'none';
    new.rejection_reason := null;
    return new;
  end if;

  if old.role is distinct from new.role
     or old.driver_status is distinct from new.driver_status
     or old.rejection_reason is distinct from new.rejection_reason then
    raise exception 'Driver review fields can only be changed by an administrator';
  end if;
  return new;
end;
$$;

drop trigger if exists protect_profile_driver_review_fields on public.profiles;
create trigger protect_profile_driver_review_fields
  before insert or update on public.profiles
  for each row execute function public.protect_profile_driver_review_fields();

create or replace function public.set_driver_pending_after_license_submission()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.profiles
  set role = case when role = 'driver' then 'driver' else 'both' end,
      driver_status = 'pending',
      rejection_reason = null
  where id = new.user_id;
  return new;
end;
$$;

drop trigger if exists driver_license_sets_pending_status on public.driver_licenses;
create trigger driver_license_sets_pending_status
  after insert or update on public.driver_licenses
  for each row execute function public.set_driver_pending_after_license_submission();

update public.profiles p
set role = case when p.role = 'driver' then 'driver' else 'both' end,
    driver_status = 'pending'
from public.driver_licenses l
where l.user_id = p.id
  and p.driver_status = 'none';

create or replace function public.is_approved_driver(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = p_user_id
      and p.role in ('driver', 'both')
      and p.driver_status = 'verified'
  );
$$;

revoke all on function public.is_approved_driver(uuid) from public;
grant execute on function public.is_approved_driver(uuid) to authenticated;

-- RLS applies to the user's own rows. Review fields are also protected by
-- column privileges and the trigger above.
do $$
declare p record;
begin
  for p in
    select schemaname, tablename, policyname
    from pg_policies
    where schemaname = 'public'
      and tablename in ('profiles', 'vehicles', 'driver_licenses')
  loop
    execute format('drop policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
  end loop;
end;
$$;

alter table public.profiles enable row level security;
alter table public.vehicles enable row level security;
alter table public.driver_licenses enable row level security;

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant insert (id, name, email, phone, gender, bio, photo_url)
  on public.profiles to authenticated;
grant update (name, email, phone, gender, bio, photo_url)
  on public.profiles to authenticated;

create policy "Users can select their own profile"
  on public.profiles for select to authenticated
  using (auth.uid() = id);
create policy "Users can insert their own profile"
  on public.profiles for insert to authenticated
  with check (auth.uid() = id);
create policy "Users can update editable fields on their own profile"
  on public.profiles for update to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

revoke all on public.vehicles from anon, authenticated;
grant select, insert, update, delete on public.vehicles to authenticated;
create policy "Users can select their own vehicle"
  on public.vehicles for select to authenticated
  using (auth.uid() = user_id);
create policy "Users can insert their own vehicle"
  on public.vehicles for insert to authenticated
  with check (auth.uid() = user_id);
create policy "Users can update their own vehicle"
  on public.vehicles for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
create policy "Users can delete their own vehicle"
  on public.vehicles for delete to authenticated
  using (auth.uid() = user_id);

revoke all on public.driver_licenses from anon, authenticated;
grant select, insert, update on public.driver_licenses to authenticated;
create policy "Users can select their own driver license"
  on public.driver_licenses for select to authenticated
  using (auth.uid() = user_id);
create policy "Users can insert their own driver license"
  on public.driver_licenses for insert to authenticated
  with check (auth.uid() = user_id);
create policy "Users can update their own driver license"
  on public.driver_licenses for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Private photo buckets; every object must be under its owner's UUID folder.
insert into storage.buckets (id, name, public, file_size_limit)
values
  ('licenses', 'licenses', false, 10485760),
  ('vehicle-photos', 'vehicle-photos', false, 10485760)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit;

-- Supabase manages RLS on storage.objects; do not ALTER the managed table here.

drop policy if exists "Users can view their own license files" on storage.objects;
drop policy if exists "Users can upload their own license files" on storage.objects;
drop policy if exists "Users can update their own license files" on storage.objects;
drop policy if exists "Users can select their own vehicle photos" on storage.objects;
drop policy if exists "Users can upload their own vehicle photos" on storage.objects;
drop policy if exists "Users can update their own vehicle photos" on storage.objects;
drop policy if exists "Users can delete their own vehicle photos" on storage.objects;
drop policy if exists "Users can select their own private photos" on storage.objects;
drop policy if exists "Users can insert their own private photos" on storage.objects;
drop policy if exists "Users can update their own private photos" on storage.objects;
drop policy if exists "Users can delete their own private photos" on storage.objects;
drop policy if exists "Restrict private photo reads to owner folder" on storage.objects;
drop policy if exists "Restrict private photo inserts to owner folder" on storage.objects;
drop policy if exists "Restrict private photo updates to owner folder" on storage.objects;
drop policy if exists "Restrict private photo deletes to owner folder" on storage.objects;

create policy "Users can select their own private photos"
  on storage.objects for select to authenticated
  using (
    bucket_id in ('licenses', 'vehicle-photos')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Users can insert their own private photos"
  on storage.objects for insert to authenticated
  with check (
    bucket_id in ('licenses', 'vehicle-photos')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Users can update their own private photos"
  on storage.objects for update to authenticated
  using (
    bucket_id in ('licenses', 'vehicle-photos')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id in ('licenses', 'vehicle-photos')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Users can delete their own private photos"
  on storage.objects for delete to authenticated
  using (
    bucket_id in ('licenses', 'vehicle-photos')
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Restrictive policies prevent an older broad storage policy from granting
-- access to another user's objects in either private bucket.
create policy "Restrict private photo reads to owner folder"
  on storage.objects as restrictive for select to authenticated
  using (
    bucket_id not in ('licenses', 'vehicle-photos')
    or (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Restrict private photo inserts to owner folder"
  on storage.objects as restrictive for insert to authenticated
  with check (
    bucket_id not in ('licenses', 'vehicle-photos')
    or (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Restrict private photo updates to owner folder"
  on storage.objects as restrictive for update to authenticated
  using (
    bucket_id not in ('licenses', 'vehicle-photos')
    or (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id not in ('licenses', 'vehicle-photos')
    or (storage.foldername(name))[1] = (select auth.uid())::text
  );
create policy "Restrict private photo deletes to owner folder"
  on storage.objects as restrictive for delete to authenticated
  using (
    bucket_id not in ('licenses', 'vehicle-photos')
    or (storage.foldername(name))[1] = (select auth.uid())::text
  );

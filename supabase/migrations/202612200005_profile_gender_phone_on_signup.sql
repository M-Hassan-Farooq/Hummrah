alter table public.profiles
  add column if not exists phone text not null default '',
  add column if not exists gender text not null default 'Prefer not to say';

create or replace function public.handle_new_auth_user_profile()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (
    id,
    name,
    email,
    phone,
    gender,
    verified,
    role,
    driver_status
  ) values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', 'Hummrah User'),
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data ->> 'phone', ''),
    coalesce(new.raw_user_meta_data ->> 'gender', 'Prefer not to say'),
    false,
    coalesce(new.raw_user_meta_data ->> 'role', 'passenger'),
    coalesce(new.raw_user_meta_data ->> 'driver_status', 'none')
  )
  on conflict (id) do update set
    phone = excluded.phone,
    gender = excluded.gender;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
  after insert on auth.users
  for each row execute function public.handle_new_auth_user_profile();

-- Backfill users created before this trigger was installed.
insert into public.profiles (
  id,
  name,
  email,
  phone,
  gender,
  verified,
  role,
  driver_status
)
select
  u.id,
  coalesce(u.raw_user_meta_data ->> 'name', 'Hummrah User'),
  coalesce(u.email, ''),
  coalesce(u.raw_user_meta_data ->> 'phone', ''),
  coalesce(u.raw_user_meta_data ->> 'gender', 'Prefer not to say'),
  false,
  coalesce(u.raw_user_meta_data ->> 'role', 'passenger'),
  coalesce(u.raw_user_meta_data ->> 'driver_status', 'none')
from auth.users u
on conflict (id) do update set
  phone = case when public.profiles.phone = '' then excluded.phone else public.profiles.phone end,
  gender = case when public.profiles.gender = 'Prefer not to say' then excluded.gender else public.profiles.gender end;

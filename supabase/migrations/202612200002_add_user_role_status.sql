alter table public.profiles
  add column if not exists role text not null default 'passenger',
  add column if not exists driver_status text not null default 'none';

update public.profiles
set driver_status = 'pending'
where role = 'driver' and driver_status = 'none';

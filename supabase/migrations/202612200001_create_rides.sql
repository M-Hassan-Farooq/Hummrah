create table if not exists public.rides (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references auth.users (id) on delete cascade,
  from_location text not null,
  to_location text not null,
  departure_time timestamptz not null,
  total_seats integer not null check (total_seats > 0),
  seats_left integer not null check (seats_left >= 0 and seats_left <= total_seats),
  price_per_seat integer not null check (price_per_seat >= 0),
  notes text not null default '',
  status text not null default 'upcoming'
    check (status in ('upcoming', 'active', 'completed', 'cancelled')),
  women_only boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.rides enable row level security;

grant select, insert, update, delete on public.rides to authenticated;

create policy "Authenticated users can view rides"
  on public.rides for select to authenticated
  using (true);

create policy "Drivers can create their own rides"
  on public.rides for insert to authenticated
  with check (auth.uid() = driver_id);

create policy "Drivers can update their own rides"
  on public.rides for update to authenticated
  using (auth.uid() = driver_id)
  with check (auth.uid() = driver_id);

create policy "Drivers can delete their own rides"
  on public.rides for delete to authenticated
  using (auth.uid() = driver_id);

create index if not exists rides_departure_time_idx
  on public.rides (departure_time);

create index if not exists rides_driver_id_idx
  on public.rides (driver_id);

alter table public.rides
  add column if not exists route_polyline text;

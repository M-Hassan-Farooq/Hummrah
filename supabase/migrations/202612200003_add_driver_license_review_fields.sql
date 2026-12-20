create table if not exists public.driver_licenses (
  user_id uuid primary key references auth.users (id) on delete cascade,
  license_number text not null,
  license_expiry date not null,
  front_path text not null,
  back_path text,
  ocr_match boolean not null default false,
  name_match boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.driver_licenses enable row level security;

grant select, insert, update on public.driver_licenses to authenticated;

create policy "Users can view their own driver license"
  on public.driver_licenses for select to authenticated
  using (auth.uid() = user_id);

create policy "Users can submit their own driver license"
  on public.driver_licenses for insert to authenticated
  with check (auth.uid() = user_id);

create policy "Users can update their own driver license"
  on public.driver_licenses for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

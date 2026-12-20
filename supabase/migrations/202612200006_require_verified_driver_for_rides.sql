create or replace function public.is_approved_driver(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = p_user_id
      and p.role = 'driver'
      and p.driver_status = 'verified'
  );
$$;

revoke all on function public.is_approved_driver(uuid) from public;
grant execute on function public.is_approved_driver(uuid) to authenticated;

drop policy if exists "Drivers can create their own rides" on public.rides;
create policy "Verified drivers can create their own rides"
  on public.rides for insert to authenticated
  with check (
    auth.uid() = driver_id
    and public.is_approved_driver(auth.uid())
  );

drop policy if exists "Drivers can update their own rides" on public.rides;
create policy "Verified drivers can update their own rides"
  on public.rides for update to authenticated
  using (
    auth.uid() = driver_id
    and public.is_approved_driver(auth.uid())
  )
  with check (
    auth.uid() = driver_id
    and public.is_approved_driver(auth.uid())
  );

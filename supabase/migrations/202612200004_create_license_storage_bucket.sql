-- Private storage for driver license photos.
insert into storage.buckets (id, name, public, file_size_limit)
values ('licenses', 'licenses', false, 10485760)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit;

create policy "Users can view their own license files"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'licenses'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Users can upload their own license files"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'licenses'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "Users can update their own license files"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'licenses'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'licenses'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

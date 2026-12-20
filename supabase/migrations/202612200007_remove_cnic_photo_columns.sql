alter table public.profiles
  drop column if exists cnic_front_url,
  drop column if exists cnic_back_url;

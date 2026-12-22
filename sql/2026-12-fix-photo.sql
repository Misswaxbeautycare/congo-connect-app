alter table public.products add column if not exists photo_url text;
notify pgrst, 'reload schema';

-- Messagerie dans l'application pour troc, dons et immobilier
alter table public.community_listings add column if not exists owner_id uuid default auth.uid();

alter table public.conversations alter column shop_id drop not null;
alter table public.conversations add column if not exists listing_id uuid;
alter table public.conversations add column if not exists property_id uuid;
alter table public.conversations add column if not exists owner_id uuid;
alter table public.conversations add column if not exists title text;

drop policy if exists conv_annonces_select on public.conversations;
create policy conv_annonces_select on public.conversations for select
  using (auth.uid() = client_id or auth.uid() = owner_id);
drop policy if exists conv_annonces_insert on public.conversations;
create policy conv_annonces_insert on public.conversations for insert
  with check (auth.uid() = client_id and owner_id is not null);
drop policy if exists conv_annonces_update on public.conversations;
create policy conv_annonces_update on public.conversations for update
  using (auth.uid() = client_id or auth.uid() = owner_id);

drop policy if exists msg_annonces_select on public.messages;
create policy msg_annonces_select on public.messages for select
  using (exists (select 1 from public.conversations c
    where c.id = messages.conversation_id and (c.client_id = auth.uid() or c.owner_id = auth.uid())));
drop policy if exists msg_annonces_insert on public.messages;
create policy msg_annonces_insert on public.messages for insert
  with check (sender_id = auth.uid() and exists (select 1 from public.conversations c
    where c.id = messages.conversation_id and (c.client_id = auth.uid() or c.owner_id = auth.uid())));

notify pgrst, 'reload schema';

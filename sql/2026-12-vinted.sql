-- 1) Options produit
alter table products add column if not exists category text;
alter table products add column if not exists color text;
alter table products add column if not exists material text;
alter table products add column if not exists size text;
alter table products add column if not exists condition text;
alter table products add column if not exists brand text;
alter table products add column if not exists shipping_fee numeric default 0;

-- 2) Offres de prix
create table if not exists offers (
  id uuid primary key default gen_random_uuid(),
  product_id uuid references products(id) on delete cascade,
  shop_id uuid references shops(id) on delete cascade,
  conversation_id uuid references conversations(id) on delete cascade,
  buyer_id uuid not null,
  amount numeric not null check (amount > 0),
  status text not null default 'pending',
  created_at timestamptz default now()
);
alter table offers enable row level security;
drop policy if exists "offers_select" on offers;
create policy "offers_select" on offers for select using (
  buyer_id = auth.uid() or is_admin()
  or exists (select 1 from shops s where s.id = shop_id and s.owner_id = auth.uid()));
drop policy if exists "offers_insert" on offers;
create policy "offers_insert" on offers for insert with check (buyer_id = auth.uid());
drop policy if exists "offers_update" on offers;
create policy "offers_update" on offers for update using (
  is_admin() or exists (select 1 from shops s where s.id = shop_id and s.owner_id = auth.uid()));

-- 3) Nombre de favoris d'un produit (visible seulement par le vendeur / admin)
create or replace function product_favorite_count(pid uuid) returns int
language sql security definer set search_path = public as $$
  select case when is_admin() or exists (
      select 1 from products p join shops s on s.id = p.shop_id
      where p.id = pid and s.owner_id = auth.uid())
    then (select count(*)::int from favorites where item_type = 'product' and item_id::text = pid::text)
    else 0 end;
$$;

-- 4) Filtre serveur : refuse les messages avec numéro / email / lien / réseaux
create or replace function block_offplatform_contact() returns trigger
language plpgsql as $$
declare t text := lower(coalesce(new.content, '')); m text[];
begin
  for m in select regexp_matches(t, '(\+?\d[\d\s.\-()]{6,}\d)', 'g') loop
    if length(regexp_replace(m[1], '[^0-9]', '', 'g')) >= 8 then
      raise exception 'hors_plateforme';
    end if;
  end loop;
  if t ~ '[a-z0-9._%+-]+\s?(@|\(at\)|\[at\])\s?[a-z0-9.-]+\.[a-z]{2,}'
     or t ~ '(https?://|www\.|wa\.me|t\.me)'
     or t ~ '(whats\s?app|watsap|wassap|telegram|snapchat|instagram|facebook|messenger|tiktok|viber|wechat)'
     or t ~ '(^|\s)@\w{3,}' then
    raise exception 'hors_plateforme';
  end if;
  return new;
end $$;
drop trigger if exists trg_block_offplatform on messages;
create trigger trg_block_offplatform before insert on messages
  for each row execute function block_offplatform_contact();

-- 5) Stock : le produit passe en "Vendu" UNIQUEMENT quand la commande est PAYÉE
alter table products add column if not exists quantity int not null default 1;

-- Nettoyage des anciens déclencheurs (version précédente)
drop trigger if exists trg_reserve_stock on orders;
drop trigger if exists trg_restore_stock on orders;

-- (a) Commander un produit déjà vendu est refusé
create or replace function check_product_available() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from products where id = new.product_id and quantity > 0) then
    raise exception 'produit_vendu';
  end if;
  return new;
end $$;
create trigger trg_reserve_stock before insert on orders
  for each row execute function check_product_available();

-- (b) Commande payée : -1 en stock ; si plus de stock, les autres commandes
--     non payées de ce produit sont annulées automatiquement
create or replace function on_order_paid() returns trigger
language plpgsql security definer set search_path = public as $$
declare q int;
begin
  if new.status = 'paid' and old.status is distinct from 'paid' then
    update products set quantity = greatest(quantity - 1, 0) where id = new.product_id returning quantity into q;
    if q = 0 then
      update orders set status = 'cancelled'
        where product_id = new.product_id and status = 'pending_payment' and id <> new.id;
    end if;
  end if;
  -- Commande payée puis annulée (remboursement) : le produit redevient disponible
  if new.status = 'cancelled' and old.status in ('paid', 'shipped') then
    update products set quantity = quantity + 1 where id = new.product_id;
  end if;
  return new;
end $$;
create trigger trg_restore_stock after update of status on orders
  for each row execute function on_order_paid();

-- 6) Paiement CinetPay : références de paiement sur les commandes
alter table orders add column if not exists payment_ref text;
alter table orders add column if not exists payment_amount numeric;
alter table orders add column if not exists payment_currency text;
alter table orders add column if not exists paid_at timestamptz;
create index if not exists orders_payment_ref_idx on orders(payment_ref);

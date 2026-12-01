-- مخطط قاعدة بيانات سوق ماتاريا
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text,
  role text not null default 'customer' check (role in ('customer','seller','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references public.profiles(id) on delete cascade,
  store_name text not null,
  description text,
  city text,
  address text,
  phone text,
  logo_url text,
  status text not null default 'paused' check (status in ('active','paused','pending')),
  created_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  name text not null,
  description text,
  price numeric(12,2) not null default 0 check (price >= 0),
  stock integer not null default 0 check (stock >= 0),
  image_url text,
  status text not null default 'active' check (status in ('active','paused')),
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete restrict,
  customer_id uuid references public.profiles(id) on delete set null,
  total numeric(12,2) not null default 0 check (total >= 0),
  status text not null default 'pending' check (status in ('pending','accepted','processing','shipped','completed','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(12,2) not null check (unit_price >= 0)
);

create table if not exists public.ad_campaigns (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores(id) on delete cascade,
  owner_id uuid not null references public.profiles(id) on delete cascade,
  plan text not null check (plan in ('basic','featured','premium')),
  days integer not null check (days between 1 and 30),
  notes text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles(id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    case when new.raw_user_meta_data->>'role' = 'seller' then 'seller' else 'customer' end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.ad_campaigns enable row level security;

-- صلاحيات القراءة والتعديل الأساسية. تُستكمل مراجعة الصلاحيات قبل فتح الموقع للعامة.
create policy "profile read own" on public.profiles
for select to authenticated using (id = auth.uid());

create policy "profile update own nonadmin" on public.profiles
for update to authenticated
using (id = auth.uid())
with check (id = auth.uid() and role in ('customer','seller'));

create policy "stores public active or owner" on public.stores
for select to anon, authenticated
using (status = 'active' or owner_id = auth.uid());

create policy "seller insert own store" on public.stores
for insert to authenticated with check (owner_id = auth.uid());

create policy "seller update own store" on public.stores
for update to authenticated
using (owner_id = auth.uid()) with check (owner_id = auth.uid());

create policy "products public active or store owner" on public.products
for select to anon, authenticated
using (
  status = 'active' or exists (
    select 1 from public.stores s
    where s.id = store_id and s.owner_id = auth.uid()
  )
);

create policy "seller inserts own products" on public.products
for insert to authenticated with check (
  exists (select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid())
);

create policy "seller updates own products" on public.products
for update to authenticated
using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()))
with check (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()));

create policy "seller deletes own products" on public.products
for delete to authenticated
using (exists (select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()));

create policy "customer reads own orders or store seller" on public.orders
for select to authenticated
using (
  customer_id = auth.uid() or exists (
    select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()
  )
);

create policy "customer inserts own order" on public.orders
for insert to authenticated with check (customer_id = auth.uid());

create policy "order items read through order" on public.order_items
for select to authenticated using (
  exists (
    select 1 from public.orders o
    where o.id = order_id and (
      o.customer_id = auth.uid() or exists (
        select 1 from public.stores s where s.id = o.store_id and s.owner_id = auth.uid()
      )
    )
  )
);

create policy "seller reads own ad requests" on public.ad_campaigns
for select to authenticated using (owner_id = auth.uid());

create policy "seller creates own ad requests" on public.ad_campaigns
for insert to authenticated with check (
  owner_id = auth.uid() and exists (
    select 1 from public.stores s where s.id = store_id and s.owner_id = auth.uid()
  )
);

create index if not exists products_store_status_idx on public.products(store_id, status);
create index if not exists stores_status_created_idx on public.stores(status, created_at desc);
create index if not exists orders_store_created_idx on public.orders(store_id, created_at desc);

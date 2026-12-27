
create extension if not exists pgcrypto;

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  category text,
  description text,
  phone text,
  city text,
  address text,
  created_at timestamptz default now()
);

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  business_id uuid references public.businesses(id) on delete cascade not null,
  customer_id uuid references auth.users(id) on delete cascade not null,
  message text,
  status text default 'pending',
  created_at timestamptz default now()
);

alter table public.businesses enable row level security;
alter table public.bookings enable row level security;

create policy "Users can view businesses"
on public.businesses for select
to authenticated
using (true);

create policy "Owners can add businesses"
on public.businesses for insert
to authenticated
with check (auth.uid() = owner_id);

create policy "Owners can update businesses"
on public.businesses for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

create policy "Customers can create bookings"
on public.bookings for insert
to authenticated
with check (auth.uid() = customer_id);

create policy "Customers and owners can view bookings"
on public.bookings for select
to authenticated
using (
  auth.uid() = customer_id
  or exists (
    select 1 from public.businesses
    where businesses.id = bookings.business_id
    and businesses.owner_id = auth.uid()
  )
);

create index businesses_city_idx on public.businesses(city);
create index bookings_customer_idx on public.bookings(customer_id);

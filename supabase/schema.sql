-- Clothier Jay shop: run once in Supabase → SQL Editor.

create table if not exists public.products (
  id text primary key default gen_random_uuid()::text,
  name text not null,
  cat text not null default 'Other',
  size text not null default '',
  price integer not null check (price >= 0),
  tag text not null default '',
  img text not null default '',
  sold boolean not null default false,
  hidden boolean not null default false,
  sort integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.settings (
  id integer primary key default 1 check (id = 1),
  lagos integer not null default 3000,
  other integer not null default 6000,
  wa text not null default '2348140874627'
);

-- Phone numbers allowed into the admin (international format, digits only).
create table if not exists public.admins (
  phone text primary key
);
insert into public.admins (phone) values ('2348054230381') on conflict do nothing;

-- Admin accounts sign in as <phone>@admin.clothierjay.shop (no real email needed).
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admins a
    where a.phone || '@admin.clothierjay.shop' = coalesce(auth.jwt() ->> 'email', '')
  );
$$;

-- Only phone numbers in public.admins may create an account; those are confirmed at once.
create or replace function public.gate_signup() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from public.admins a where a.phone || '@admin.clothierjay.shop' = new.email) then
    raise exception 'Sign-ups are closed';
  end if;
  new.email_confirmed_at := coalesce(new.email_confirmed_at, now());
  return new;
end;
$$;
drop trigger if exists gate_signup on auth.users;
create trigger gate_signup before insert on auth.users
  for each row execute function public.gate_signup();

alter table public.products enable row level security;
alter table public.settings enable row level security;
alter table public.admins enable row level security;

drop policy if exists "public read products" on public.products;
create policy "public read products" on public.products for select using (true);
drop policy if exists "admin write products" on public.products;
create policy "admin write products" on public.products for all
  using (public.is_admin()) with check (public.is_admin());

drop policy if exists "public read settings" on public.settings;
create policy "public read settings" on public.settings for select using (true);
drop policy if exists "admin write settings" on public.settings;
create policy "admin write settings" on public.settings for all
  using (public.is_admin()) with check (public.is_admin());

-- Photo storage: public to view, admin-only to change.
insert into storage.buckets (id, name, public) values ('product-photos', 'product-photos', true)
  on conflict (id) do nothing;
drop policy if exists "admin upload photos" on storage.objects;
create policy "admin upload photos" on storage.objects for insert
  with check (bucket_id = 'product-photos' and public.is_admin());
drop policy if exists "admin change photos" on storage.objects;
create policy "admin change photos" on storage.objects for update
  using (bucket_id = 'product-photos' and public.is_admin());
drop policy if exists "admin delete photos" on storage.objects;
create policy "admin delete photos" on storage.objects for delete
  using (bucket_id = 'product-photos' and public.is_admin());

-- Data API access (RLS above still decides who can do what).
grant usage on schema public to anon, authenticated;
grant select on public.products, public.settings to anon, authenticated;
grant insert, update, delete on public.products, public.settings to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

insert into public.settings (id) values (1) on conflict do nothing;

insert into public.products (id,name,cat,size,price,tag,img,sold,hidden,sort) values
('DQHm6CQiu-Q','Tommy Hilfiger Colour-Block Flag Polo','Polos','XL',98000,'Hot','img/DQHm6CQiu-Q.jpg',false,false,0),
('DQZZSv9CrhC','Ralph Lauren Colour-Block Oxford Shirt','Shirts','M',140000,'New','img/DQZZSv9CrhC.jpg',false,false,1),
('DQEOW53DNOZ','Champion Logo Tee','Tees','M',49500,'New','img/DQEOW53DNOZ.jpg',false,false,2),
('DQIEkPGCv9u','Paul Smith Striped Polo','Polos','L',165000,'','img/DQIEkPGCv9u.jpg',false,false,3),
('DSE0wKmCs9I','Smith Colour-Block Polo','Polos','M',38500,'New','img/DSE0wKmCs9I.jpg',false,false,4),
('DSEyvi0Cve7','Denim & Flower Panel Polo','Polos','L',38500,'New','img/DSEyvi0Cve7.jpg',false,false,5),
('DQH68jBilw3','Tommy Hilfiger Pique Polo','Polos','XS',98000,'','img/DQH68jBilw3.jpg',false,false,6),
('DNlTc6JK1ey','Tommy Hilfiger “H” Pique Polo','Polos','XL',89000,'','img/DNlTc6JK1ey.jpg',false,false,7),
('DNlG2GFK6PL','Bexleys Stripe Pocket Polo','Polos','L',29500,'','img/DNlG2GFK6PL.jpg',false,false,8),
('DLG3jfXK-l5','TMan Rugby Stripe Polo','Polos','M',22000,'','img/DLG3jfXK-l5.jpg',false,false,9),
('DC9VH4cqsG6','Tommy Hilfiger Sash Polo','Polos','XL',50000,'','img/DC9VH4cqsG6.jpg',false,false,10),
('CspkJ5VIC7H','Tommy Jeans Tie-Dye Polo','Polos','L',94000,'','img/CspkJ5VIC7H.jpg',false,false,11),
('CodMTWotImm','Colour-Block Rugby Polo','Polos','XL',58000,'','img/CodMTWotImm.jpg',false,false,12),
('CmHYtvZtW-c','Hilfiger Colour-Block Polo','Polos','S',43000,'','img/CmHYtvZtW-c.jpg',false,false,13),
('Cl6Qu2pjAco','Tommy Hilfiger Rugby Polo','Polos','S',35000,'','img/Cl6Qu2pjAco.jpg',false,false,14),
('CgTYRc2jhYB','Tommy Hilfiger Rugby Stripe Polo','Polos','XL',85000,'','img/CgTYRc2jhYB.jpg',false,false,15),
('DQtuMAmCufE','Polo Ralph Lauren Button-Down Shirt','Shirts','M',140000,'','img/DQtuMAmCufE.jpg',false,false,16),
('DN3mPE6VATo','Ralph Lauren Plaid Oxford Shirt','Shirts','L',125000,'','img/DN3mPE6VATo.jpg',false,false,17),
('Ck6h3yADTCQ','Tommy Hilfiger Colour-Block Shirt','Shirts','M',57000,'','img/Ck6h3yADTCQ.jpg',false,false,18),
('CpZmtSujLSN','Tommy Hilfiger Abstract Print Shirt','Shirts','M / XXXL',48000,'','img/CpZmtSujLSN.jpg',false,false,19),
('DN4QCS2CkZE','Anonymous Paisley Print Shirt','Shirts','L',55000,'','img/DN4QCS2CkZE.jpg',false,false,20),
('DN5jn1PChaX','Worker Plaid Short-Sleeve Shirt','Shirts','XL',30000,'','img/DN5jn1PChaX.jpg',false,false,21),
('Cz_oiPqtVUo','Autograph Stripe Shirt','Shirts','UK 17',17000,'','img/Cz_oiPqtVUo.jpg',false,false,22),
('Ct-43XUNK7-','Stone Bay Check Short-Sleeve Shirt','Shirts','XL',15000,'','img/Ct-43XUNK7-.jpg',false,false,23),
('DP5QJvGisXe','Colour-Block Flag Tee','Tees','M',80000,'','img/DP5QJvGisXe.jpg',false,false,24),
('DOOGpzqCgS4','Tommy Hilfiger Graphic Tee','Tees','L',75000,'','img/DOOGpzqCgS4.jpg',false,false,25),
('C1KECTOtEb6','Tommy Hilfiger Colour-Block Tee','Tees','M',43000,'','img/C1KECTOtEb6.jpg',false,false,26),
('C0luzg5N6y-','Polo Ralph Lauren White Tee','Tees','XXL',93000,'','img/C0luzg5N6y-.jpg',false,false,27),
('CiXFuCKjbQj','Polo Ralph Lauren 1967 Tee','Tees','M / XL',75000,'','img/CiXFuCKjbQj.jpg',false,false,28),
('CjsrQLJDcDR','Calvin Klein Logo Tee','Tees','XL',32000,'','img/CjsrQLJDcDR.jpg',false,false,29),
('CqQeBr_t5MU','Reason Graffiti Long-Sleeve Tee','Tees','S',24000,'','img/CqQeBr_t5MU.jpg',false,false,30),
('C0jYA3atp16','Akademiks Graffiti Print Tee','Tees','XL',15000,'','img/C0jYA3atp16.jpg',false,false,31),
('DNRQW86KRw3','Tommy Hilfiger Jeans','Bottoms','36 × 30',130000,'','img/DNRQW86KRw3.jpg',false,false,32),
('DN5lB5PijFW','Wrangler Cargo Shorts','Bottoms','38" waist',20000,'Sale','img/DN5lB5PijFW.jpg',false,false,33)
on conflict (id) do nothing;

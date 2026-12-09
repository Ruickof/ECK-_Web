-- EcKi Fotoğraf: Supabase kurulum betiği
-- Supabase panelinde SQL Editor > New query'ye yapıştırıp bir kez "Run" deyin.
-- Tekrar çalıştırmak güvenlidir: var olanları bozmaz.
--
-- Tablolar: profiles (üyeler), bookings (randevular), reviews (yorumlar), photos (arşiv)
-- Güvenlik: Satır düzeyinde güvenlik (RLS) açık. Ziyaretçiler tablolara doğrudan yazamaz;
-- randevu ve yorum yalnızca aşağıdaki kontrollü fonksiyonlarla eklenir.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- tablolar
create table if not exists public.profiles (
  id         uuid primary key references auth.users on delete cascade,
  full_name  text,
  phone      text,
  role       text not null default 'customer' check (role in ('customer','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.bookings (
  id          bigint generated always as identity primary key,
  code        text not null unique,
  user_id     uuid references auth.users on delete set null,
  name        text not null,
  phone       text not null,
  email       text not null,
  type        text not null check (type in ('dugun','nisan','kina','ozel','etkinlik')),
  il          text not null,
  ilce        text not null,
  day         date not null,
  start_h     int  not null,
  end_h       int  not null,
  place       text not null,
  note        text not null default '',
  status      text not null default 'Bekliyor' check (status in ('Bekliyor','Onaylandı','Tamamlandı','İptal')),
  review_code text unique,
  created_at  timestamptz not null default now(),
  check (start_h >= 8 and end_h <= 24 and end_h > start_h)
);
create index if not exists bookings_day_idx  on public.bookings(day);
create index if not exists bookings_user_idx on public.bookings(user_id);

create table if not exists public.reviews (
  id         bigint generated always as identity primary key,
  booking_id bigint not null unique references public.bookings on delete cascade,
  name       text not null,
  stars      int  not null check (stars between 1 and 5),
  body       text not null check (char_length(body) between 10 and 2000),
  type       text not null,
  approved   boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.photos (
  id         bigint generated always as identity primary key,
  cat        text not null check (cat in ('dugun','nisan','kina','ozel','etkinlik')),
  title      text not null,
  url        text not null,
  path       text not null,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------- yardımcılar
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

create or replace function public.today_tr() returns date
language sql stable as $$ select (now() at time zone 'Europe/Istanbul')::date $$;

create or replace function public.rand_code(prefix text) returns text
language plpgsql security definer set search_path = public as $$
declare
  alphabet text := 'ABCDEFGHJKLMNPRSTUVYZ23456789';
  c text;
begin
  loop
    c := prefix || '-';
    for i in 1..4 loop
      c := c || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1);
    end loop;
    exit when c <> 'ECK-DEMO'
      and not exists (select 1 from public.bookings where code = c or review_code = c);
  end loop;
  return c;
end $$;

-- Yeni üye olunca profil satırı oluşur (ad ve telefon kayıt formundan gelir).
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name, phone)
  values (new.id, new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'phone')
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Çekim "Tamamlandı" yapılınca müşteriye özel yorum kodu (ECK-XXXX) oluşur.
create or replace function public.booking_status_change() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'Tamamlandı' and new.review_code is null then
    new.review_code := public.rand_code('ECK');
  end if;
  return new;
end $$;
drop trigger if exists booking_status_change on public.bookings;
create trigger booking_status_change before update on public.bookings
  for each row execute function public.booking_status_change();

-- ---------------------------------------------------------------- güvenlik kuralları
alter table public.profiles enable row level security;
alter table public.bookings enable row level security;
alter table public.reviews  enable row level security;
alter table public.photos   enable row level security;

drop policy if exists "profil: kendisi veya yonetici okur" on public.profiles;
create policy "profil: kendisi veya yonetici okur" on public.profiles
  for select using (id = auth.uid() or public.is_admin());
drop policy if exists "profil: yonetici gunceller" on public.profiles;
create policy "profil: yonetici gunceller" on public.profiles
  for update using (public.is_admin());

drop policy if exists "randevu: sahibi veya yonetici okur" on public.bookings;
create policy "randevu: sahibi veya yonetici okur" on public.bookings
  for select using (user_id = auth.uid() or public.is_admin());
drop policy if exists "randevu: yonetici gunceller" on public.bookings;
create policy "randevu: yonetici gunceller" on public.bookings
  for update using (public.is_admin()) with check (public.is_admin());
drop policy if exists "randevu: yonetici siler" on public.bookings;
create policy "randevu: yonetici siler" on public.bookings
  for delete using (public.is_admin());

drop policy if exists "yorum: onaylilar herkese acik" on public.reviews;
create policy "yorum: onaylilar herkese acik" on public.reviews
  for select using (approved or public.is_admin());
drop policy if exists "yorum: yonetici gunceller" on public.reviews;
create policy "yorum: yonetici gunceller" on public.reviews
  for update using (public.is_admin()) with check (public.is_admin());
drop policy if exists "yorum: yonetici siler" on public.reviews;
create policy "yorum: yonetici siler" on public.reviews
  for delete using (public.is_admin());

drop policy if exists "foto: herkes gorur" on public.photos;
create policy "foto: herkes gorur" on public.photos for select using (true);
drop policy if exists "foto: yonetici ekler" on public.photos;
create policy "foto: yonetici ekler" on public.photos for insert with check (public.is_admin());
drop policy if exists "foto: yonetici siler" on public.photos;
create policy "foto: yonetici siler" on public.photos for delete using (public.is_admin());

grant select on public.photos to anon, authenticated;
grant select on public.reviews to anon, authenticated;
grant select on public.bookings, public.profiles to authenticated;
grant update, delete on public.bookings, public.reviews to authenticated;
grant update on public.profiles to authenticated;
grant insert, delete on public.photos to authenticated;

-- ---------------------------------------------------------------- herkesin çağırabildiği fonksiyonlar

-- Bir gündeki dolu saatler (kişisel bilgi vermeden).
create or replace function public.taken_hours(d date)
returns table (start_h int, end_h int)
language sql stable security definer set search_path = public as $$
  select b.start_h, b.end_h from public.bookings b where b.day = d and b.status <> 'İptal';
$$;

-- Randevu oluşturur ve randevu kodunu (RND-XXXX) döndürür.
create or replace function public.create_booking(p jsonb) returns text
language plpgsql security definer set search_path = public as $$
declare
  d date := (p->>'day')::date;
  s int  := (p->>'start_h')::int;
  e int  := (p->>'end_h')::int;
  c text;
begin
  if coalesce(trim(p->>'name'),'') = '' or coalesce(trim(p->>'email'),'') = ''
     or length(regexp_replace(coalesce(p->>'phone',''), '\D', '', 'g')) < 10
     or coalesce(trim(p->>'il'),'') = '' or coalesce(trim(p->>'ilce'),'') = ''
     or coalesce(trim(p->>'place'),'') = '' then
    raise exception 'missing_fields';
  end if;
  if d < public.today_tr() or d > (public.today_tr() + interval '2 years')::date then
    raise exception 'bad_date';
  end if;
  if s is null or e is null or s < 8 or e > 24 or e <= s then
    raise exception 'bad_hours';
  end if;
  if exists (select 1 from public.bookings b
             where b.day = d and b.status <> 'İptal' and b.start_h < e and b.end_h > s) then
    raise exception 'slot_taken';
  end if;
  c := public.rand_code('RND');
  insert into public.bookings (code, user_id, name, phone, email, type, il, ilce, day, start_h, end_h, place, note)
  values (c, auth.uid(), trim(p->>'name'), trim(p->>'phone'), trim(p->>'email'), p->>'type',
          p->>'il', p->>'ilce', d, s, e, trim(p->>'place'), coalesce(trim(p->>'note'),''));
  return c;
end $$;

-- Yorum kodunu kontrol eder: ok / notfound / used / booking (randevu kodu girilmiş).
create or replace function public.check_review_code(c text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare b public.bookings;
begin
  c := upper(trim(c));
  if exists (select 1 from public.bookings where code = 'RND-' || substr(c, 5)) and c not like 'RND-%'
     and not exists (select 1 from public.bookings where review_code = c) then
    return jsonb_build_object('state','booking');
  end if;
  select * into b from public.bookings where review_code = c;
  if not found then return jsonb_build_object('state','notfound'); end if;
  if exists (select 1 from public.reviews where booking_id = b.id) then
    return jsonb_build_object('state','used');
  end if;
  return jsonb_build_object('state','ok','type',b.type,'name',b.name);
end $$;

-- Yorum kaydeder (yönetici onaylayana kadar yayınlanmaz).
create or replace function public.submit_review(c text, n text, s int, body text) returns void
language plpgsql security definer set search_path = public as $$
declare b public.bookings;
begin
  select * into b from public.bookings where review_code = upper(trim(c));
  if not found then raise exception 'notfound'; end if;
  if exists (select 1 from public.reviews where booking_id = b.id) then raise exception 'used'; end if;
  if coalesce(trim(n),'') = '' or s not between 1 and 5 or char_length(trim(body)) < 10 then
    raise exception 'missing_fields';
  end if;
  insert into public.reviews (booking_id, name, stars, body, type) values (b.id, trim(n), s, trim(body), b.type);
end $$;

revoke all on function public.create_booking(jsonb), public.check_review_code(text),
  public.submit_review(text,text,int,text), public.taken_hours(date), public.rand_code(text) from public;
grant execute on function public.create_booking(jsonb), public.check_review_code(text),
  public.submit_review(text,text,int,text), public.taken_hours(date), public.is_admin() to anon, authenticated;

-- ---------------------------------------------------------------- arşiv fotoğrafları (Storage)
insert into storage.buckets (id, name, public) values ('arsiv', 'arsiv', true)
  on conflict (id) do nothing;
drop policy if exists "arsiv: yonetici yukler" on storage.objects;
create policy "arsiv: yonetici yukler" on storage.objects
  for insert to authenticated with check (bucket_id = 'arsiv' and public.is_admin());
drop policy if exists "arsiv: yonetici siler" on storage.objects;
create policy "arsiv: yonetici siler" on storage.objects
  for delete to authenticated using (bucket_id = 'arsiv' and public.is_admin());

-- ---------------------------------------------------------------- kendinizi yönetici yapmak
-- Sitede kendi e-postanızla üye olduktan sonra şu satırı e-postanızı yazarak çalıştırın:
-- update public.profiles set role = 'admin'
--   where id = (select id from auth.users where email = 'sizin@e-postaniz.com');

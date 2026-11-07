-- Fotogalerie pod článkem: až 10 fotek s popiskem, po klepnutí přes celou obrazovku.
-- Soubory leží v úložišti 'covers' (veřejné, nahrávají jen autoři) ve složce galerie/.
-- Spustit v Supabase SQL Editoru jednou (po 001–013).

create table if not exists public.post_images (
  id          bigint generated always as identity primary key,
  post_id     bigint not null references public.posts(id) on delete cascade,
  path        text not null unique,
  thumb_path  text,
  caption     text not null default '' check (char_length(caption) <= 200),
  width       int,
  height      int,
  size_bytes  int,
  position    int not null default 0,
  created_at  timestamptz not null default now()
);
create index if not exists post_images_post_idx on public.post_images (post_id, position);
alter table public.post_images enable row level security;

drop policy if exists pimg_read on public.post_images;
create policy pimg_read on public.post_images for select
  using (exists (select 1 from public.posts p where p.id = post_id and (public.post_is_live(p.status, p.published_at) or public.is_author())));
drop policy if exists pimg_write on public.post_images;
create policy pimg_write on public.post_images for all
  using (public.is_author()) with check (public.is_author());

-- nejvýš 10 fotek u jednoho příspěvku
create or replace function public.post_images_limit() returns trigger
language plpgsql as $$
begin
  if (select count(*) from public.post_images where post_id = new.post_id) >= 10 then
    raise exception 'Do galerie jde dát nejvýš 10 fotek.';
  end if;
  return new;
end $$;
drop trigger if exists post_images_limit on public.post_images;
create trigger post_images_limit before insert on public.post_images
  for each row execute function public.post_images_limit();

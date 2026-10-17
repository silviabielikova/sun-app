create table public.favourite_pois (
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  poi_id text not null,
  created_at timestamptz not null default now(),
  primary key (user_id, poi_id)
);

alter table public.favourite_pois enable row level security;

create policy "users manage own favourites"
  on public.favourite_pois
  for all
  to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

grant select, insert, update, delete on public.favourite_pois to authenticated;

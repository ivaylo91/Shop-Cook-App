-- One weekly menu per account, so it follows the user to another phone and
-- survives a reinstall. The app keeps its own copy in SharedPreferences and
-- reconciles against this row; updated_at is the version it compares, set
-- by trigger rather than trusted from the client's clock.
--
-- menu holds the app's WeeklyMenu.toJson() as is (start, choices, meals,
-- checked). The app validates it on read, so the server stays a plain store.
-- Deleting the account removes the row through the cascade.
create table public.weekly_menus (
  user_id uuid primary key default auth.uid()
    references auth.users (id) on delete cascade,
  menu jsonb not null,
  updated_at timestamptz not null default now()
);

create trigger weekly_menus_touch_updated_at
  before update on public.weekly_menus
  for each row execute function public.touch_updated_at();

alter table public.weekly_menus enable row level security;

create policy "own weekly menu" on public.weekly_menus
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

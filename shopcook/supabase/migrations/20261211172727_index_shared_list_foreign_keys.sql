-- Cover the foreign keys the performance advisor flagged, so deleting a
-- user does not scan these tables.
create index if not exists shared_lists_owner_idx
  on public.shared_lists (owner_id);
create index if not exists shared_list_invites_created_by_idx
  on public.shared_list_invites (created_by);

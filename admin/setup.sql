begin;
create table public.hub2_members (
  user_id uuid primary key
);
create table public.hub2_workspace (
  user_id uuid primary key references public.hub2_members(user_id) on delete restrict,
  payload jsonb not null default '{}'::jsonb,
  revision bigint not null default 1 check (revision between 1 and 9007199254740991),
  constraint hub2_workspace_payload_shape check (jsonb_typeof(payload) = 'object' and octet_length(payload::text) <= 2000000)
);
alter table public.hub2_members enable row level security;
alter table public.hub2_workspace enable row level security;
revoke all on public.hub2_members, public.hub2_workspace from anon, authenticated, public;
grant select on public.hub2_members to authenticated;
grant select,insert,update on public.hub2_workspace to authenticated;
create policy hub2_read_self_membership on public.hub2_members
  for select to authenticated using (user_id = (select auth.uid()));
create policy hub2_read_workspace on public.hub2_workspace
  for select to authenticated using (user_id in (select user_id from public.hub2_members));
create policy hub2_insert_workspace on public.hub2_workspace
  for insert to authenticated with check (user_id in (select user_id from public.hub2_members));
create policy hub2_update_workspace on public.hub2_workspace
  for update to authenticated using (user_id in (select user_id from public.hub2_members))
  with check (user_id in (select user_id from public.hub2_members));
commit;

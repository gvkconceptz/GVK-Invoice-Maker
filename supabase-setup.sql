-- GVK Invoices: run this once in Supabase > SQL Editor
create table if not exists kv (
  user_id uuid not null default auth.uid() references auth.users on delete cascade,
  k text not null,
  v text not null,
  t bigint not null default 0,
  primary key (user_id, k)
);
alter table kv enable row level security;
create policy "own rows" on kv for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
insert into storage.buckets (id, name, public) values ('receipts', 'receipts', true) on conflict (id) do nothing;
create policy "upload receipts" on storage.objects for insert to authenticated with check (bucket_id = 'receipts');

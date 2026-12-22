-- 平面分析工作室 · Supabase 云同步建表脚本
-- 在 Supabase Dashboard → SQL Editor 新建查询，全部粘贴执行一次。

create table if not exists public.fp_products (
  id text primary key,
  name text not null default '',
  data jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.fp_projects (
  id text primary key,
  data jsonb not null,
  is_shared boolean not null default false,
  updated_at timestamptz not null default now()
);

alter table public.fp_products enable row level security;
alter table public.fp_projects enable row level security;

-- 登录用户共用一套云端产品和项目存档
drop policy if exists fp_products_team on public.fp_products;
drop policy if exists fp_projects_team on public.fp_projects;
drop policy if exists fp_projects_shared_read on public.fp_projects;

create policy fp_products_team on public.fp_products
  for all to authenticated using (true) with check (true);

create policy fp_projects_team on public.fp_projects
  for all to authenticated using (true) with check (true);

-- 未登录的访客只能读取 is_shared = true 的共享项目
create policy fp_projects_shared_read on public.fp_projects
  for select to anon, authenticated using (is_shared = true);

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.fp_products to authenticated;
grant select, insert, update, delete on public.fp_projects to authenticated;
grant select on public.fp_projects to anon;

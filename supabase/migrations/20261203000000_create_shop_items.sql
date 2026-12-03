-- 쇼핑 리스트 아이템 테이블
-- 지금은 로그인 없이 누구나 쓰는 공용 목록: RLS는 켜되 anon/authenticated 모두 허용
create table public.shop_items (
  id uuid primary key default gen_random_uuid(),
  text text not null check (char_length(btrim(text)) between 1 and 200),
  done boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table public.shop_items is '쇼핑 리스트 아이템 (로그인 없이 공용으로 사용)';

create index shop_items_created_at_idx on public.shop_items (created_at);

-- 공개 키(anon)와 로그인 사용자(authenticated)가 읽고 쓸 수 있게 권한 부여
-- (기본 권한으로 붙는 truncate/references/trigger는 빼고 꼭 필요한 네 가지만)
revoke all on table public.shop_items from anon, authenticated;
grant select, insert, update, delete on table public.shop_items to anon, authenticated;

-- RLS 켜기 + 모두 허용 정책
alter table public.shop_items enable row level security;

create policy "shop_items 누구나 조회" on public.shop_items
  for select to anon, authenticated using (true);

create policy "shop_items 누구나 추가" on public.shop_items
  for insert to anon, authenticated with check (true);

create policy "shop_items 누구나 수정" on public.shop_items
  for update to anon, authenticated using (true) with check (true);

create policy "shop_items 누구나 삭제" on public.shop_items
  for delete to anon, authenticated using (true);

-- 실시간 동기화: Realtime 게시(publication)에 테이블 추가
alter publication supabase_realtime add table public.shop_items;

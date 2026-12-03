-- 쇼핑 리스트 아이템에 주인(user_id)을 달고, 로그인한 사용자가 자기 항목만 다루게 한다
-- 트리거 없이 열 기본값 auth.uid()로 DB가 주인을 채운다
-- anon/authenticated 테이블 권한(grant)은 그대로 두고, 접근은 RLS 정책으로만 막는다

-- 1. 주인 열 추가 (auth.users의 사용자가 지워지면 그 사람의 항목도 함께 지운다)
alter table public.shop_items
  add column user_id uuid references auth.users (id) on delete cascade;

-- 2. 주인이 없는 기존 항목 지우기
delete from public.shop_items where user_id is null;

-- 3. 새 항목은 DB가 로그인한 사용자로 채우고, 주인 없는 항목은 못 들어오게 한다
alter table public.shop_items
  alter column user_id set default auth.uid(),
  alter column user_id set not null;

comment on table public.shop_items is '쇼핑 리스트 아이템 (로그인한 사용자별 목록)';
comment on column public.shop_items.user_id is '항목 주인. 기본값 auth.uid()로 DB가 채운다';

-- 정책에서 user_id로 거르므로 인덱스
create index shop_items_user_id_idx on public.shop_items (user_id);

-- 4. 모두 허용 정책 지우기
drop policy "shop_items 누구나 조회" on public.shop_items;
drop policy "shop_items 누구나 추가" on public.shop_items;
drop policy "shop_items 누구나 수정" on public.shop_items;
drop policy "shop_items 누구나 삭제" on public.shop_items;

-- 5. 로그인한 사용자가 자기 항목만 보고, 넣고, 고치고, 지우는 정책
--    (select auth.uid())로 감싸 한 쿼리에서 한 번만 계산되게 한다
create policy "shop_items 내 항목 조회" on public.shop_items
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "shop_items 내 항목 추가" on public.shop_items
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "shop_items 내 항목 수정" on public.shop_items
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "shop_items 내 항목 삭제" on public.shop_items
  for delete to authenticated
  using ((select auth.uid()) = user_id);

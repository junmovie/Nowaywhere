-- 누적 순위(atlas_scores) 보호 1단계: 토큰 테이블과 저장 함수 추가.
-- 기존 권한은 그대로라서 운영 중인 게임에 영향이 없습니다.
-- 순서: 이 파일 실행 → 새 index.html 배포 → supabase_atlas_step2.sql 실행
begin;

create table if not exists public.atlas_player_secrets (
  player_id text primary key references public.atlas_scores(player_id) on delete cascade,
  secret_hash bytea not null,
  created_at timestamptz not null default now()
);
alter table public.atlas_player_secrets enable row level security;
revoke all on public.atlas_player_secrets from public, anon, authenticated;

create or replace function public.submit_atlas_score(
  p_player_id text,
  p_secret text,
  p_player_name text,
  p_total_score integer,
  p_countries_count integer,
  p_first_try_rate numeric
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text := btrim(p_player_name);
  v_hash bytea;
  v_saved_hash bytea;
  v_old_score integer;
  v_is_new boolean;
begin
  if p_player_id is null or char_length(p_player_id) not between 6 and 100
     or p_secret is null or char_length(p_secret) not between 32 and 200
     or v_name is null or char_length(v_name) not between 1 and 40
     or p_countries_count is null or p_countries_count not between 0 and 233
     or p_total_score is null or p_total_score not between 0 and p_countries_count * 200
     or p_first_try_rate is null or p_first_try_rate not between 0 and 100 then
    raise exception 'invalid atlas score' using errcode = '22023';
  end if;
  v_hash := sha256(convert_to(p_secret, 'UTF8'));

  insert into public.atlas_scores (player_id, player_name, total_score, countries_count, first_try_rate)
  values (p_player_id, v_name, p_total_score, p_countries_count, p_first_try_rate)
  on conflict (player_id) do nothing;
  v_is_new := found;

  -- 같은 player_id 의 동시 요청은 여기서 한 줄로 처리됩니다.
  select total_score into v_old_score
    from public.atlas_scores where player_id = p_player_id for update;
  select secret_hash into v_saved_hash
    from public.atlas_player_secrets where player_id = p_player_id;

  if v_saved_hash is null then
    -- 기존 행의 첫 등록: 저장된 점수보다 낮으면 덮어쓰지도, 토큰을 등록하지도 않습니다.
    -- 점수가 기존 값 이상이 되는 다음 요청에서 다시 등록할 수 있습니다.
    if not v_is_new and p_total_score < v_old_score then
      return 'kept';
    end if;
    insert into public.atlas_player_secrets (player_id, secret_hash)
    values (p_player_id, v_hash);
  elsif v_saved_hash <> v_hash then
    return 'denied';
  end if;

  update public.atlas_scores
     set player_name = v_name,
         total_score = p_total_score,
         countries_count = p_countries_count,
         first_try_rate = p_first_try_rate,
         updated_at = now()
   where player_id = p_player_id;
  return 'ok';
end;
$$;

revoke all on function public.submit_atlas_score(text, text, text, integer, integer, numeric) from public;
grant execute on function public.submit_atlas_score(text, text, text, integer, integer, numeric) to anon, authenticated;

notify pgrst, 'reload schema';
commit;

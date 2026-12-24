-- ============================================================================
-- NoWayWhere? (nowaywhere.com) — Supabase Free-Tier SQL Schema ($0/month)
-- Supabase 대시보드 -> SQL Editor -> New Query 에 전체 복사해 붙여넣고 [Run] 만 누르세요!
-- ============================================================================

-- 1. 문제별 유저 선택 국가 실시간 집계 테이블 (나중에 r/MapPorn 바이럴 지도 제작용!)
create table if not exists public.clue_country_votes (
  clue_id text not null,
  country_cid text not null,
  vote_count bigint not null default 0,
  correct_count bigint not null default 0,
  updated_at timestamptz not null default now(),
  primary key (clue_id, country_cid)
);

-- 2. 오늘의 공식 데일리 5문제 실시간 랭킹 테이블
create table if not exists public.daily_scores (
  id bigint generated always as identity primary key,
  daily_date date not null default (now() at time zone 'utc')::date,
  set_label text not null,
  nickname text not null default 'Explorer',
  total_km integer not null check (total_km >= 0 and total_km <= 200000),
  bullseyes smallint not null default 0 check (bullseyes >= 0 and bullseyes <= 5),
  persona text not null default 'tourist',
  created_at timestamptz not null default now()
);

create index if not exists idx_daily_scores_date_km
  on public.daily_scores (daily_date, total_km asc);

-- 3. 유저 '반전 상식 제보하기 (Submit a Fact)' 보관 테이블
create table if not exists public.fact_submissions (
  id bigint generated always as identity primary key,
  pillar text not null default 'food_brand',
  true_country text not null,
  trap_country text default '',
  twist_fact text not null,
  submitter_handle text default '',
  ui_lang text default 'en',
  reviewed boolean not null default false,
  created_at timestamptz not null default now()
);

-- 4. 원자적(Atomic) 국가 투표 카운트 증가 함수 (RPC)
create or replace function public.record_clue_vote(
  p_clue_id text,
  p_country_cid text,
  p_is_correct boolean default false
)
returns void
language plpgsql
security definer
as $$
begin
  insert into public.clue_country_votes (clue_id, country_cid, vote_count, correct_count, updated_at)
  values (p_clue_id, p_country_cid, 1, case when p_is_correct then 1 else 0 end, now())
  on conflict (clue_id, country_cid)
  do update set
    vote_count = public.clue_country_votes.vote_count + 1,
    correct_count = public.clue_country_votes.correct_count + (case when p_is_correct then 1 else 0 end),
    updated_at = now();
end;
$$;

-- 5. 보안 정책 (Row Level Security: 누구나 게임에서 읽기/투표/제보 가능, 삭제·변조 불가)
alter table public.clue_country_votes enable row level security;
alter table public.daily_scores enable row level security;
alter table public.fact_submissions enable row level security;

drop policy if exists "Allow public read votes" on public.clue_country_votes;
create policy "Allow public read votes"
  on public.clue_country_votes for select
  to anon using (true);

drop policy if exists "Allow public read daily scores" on public.daily_scores;
create policy "Allow public read daily scores"
  on public.daily_scores for select
  to anon using (true);

drop policy if exists "Allow public insert daily scores" on public.daily_scores;
create policy "Allow public insert daily scores"
  on public.daily_scores for insert
  to anon with check (char_length(nickname) <= 40 and total_km >= 0);

drop policy if exists "Allow public insert fact submissions" on public.fact_submissions;
create policy "Allow public insert fact submissions"
  on public.fact_submissions for insert
  to anon with check (char_length(true_country) <= 80 and char_length(twist_fact) <= 400);

grant execute on function public.record_clue_vote(text, text, boolean) to anon;


-- 6. 실시간 누적 참여자 · 금일 참여자 · 평균 오차 · 내 상위 % 조회 RPC (v9)
create or replace function public.get_daily_crowd_stats(
  p_date date,
  p_my_km integer default 0
)
returns json
language plpgsql
security definer
as $$
declare
  v_total bigint;
  v_today bigint;
  v_avg numeric;
  v_better bigint;
  v_pct numeric;
begin
  select count(*) into v_total from public.daily_scores;
  select count(*), coalesce(avg(total_km), 12500)
    into v_today, v_avg
    from public.daily_scores
    where daily_date = p_date;

  if v_today <= 0 then
    v_pct := 15;
  else
    if p_my_km <= 0 then
      v_pct := 1;
    else
      select count(*) into v_better
        from public.daily_scores
        where daily_date = p_date and total_km < p_my_km;
      if v_better = 0 then
        v_pct := 1;
      else
        v_pct := greatest(1, least(99, round((v_better::numeric / v_today::numeric) * 100)));
      end if;
    end if;
  end if;

  return json_build_object(
    'total_players', v_total,
    'today_players', v_today,
    'avg_km', round(v_avg),
    'top_pct', v_pct
  );
end;
$$;

grant execute on function public.get_daily_crowd_stats(date, integer) to anon;

grant select, insert on public.daily_scores to anon;
grant select, insert, update on public.clue_country_votes to anon;
grant insert on public.fact_submissions to anon;

-- 7. v17 글로벌 누적 랭킹 (atlas_scores)
CREATE TABLE IF NOT EXISTS public.atlas_scores (
  player_id text PRIMARY KEY,
  player_name text NOT NULL DEFAULT 'Explorer',
  total_score integer NOT NULL DEFAULT 0,
  countries_count integer NOT NULL DEFAULT 0,
  first_try_rate numeric(5,1) NOT NULL DEFAULT 0,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_atlas_scores_rank
  ON public.atlas_scores (total_score DESC, first_try_rate DESC, updated_at ASC);

ALTER TABLE public.atlas_scores ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "atlas_scores_select" ON public.atlas_scores;
CREATE POLICY "atlas_scores_select"
  ON public.atlas_scores FOR SELECT TO anon, authenticated USING (true);

-- 8. 누적 랭킹 보호 (supabase_atlas_step1.sql + step2.sql 과 같은 최종 상태)
-- 이미 운영 중인 DB에는 이 파일 대신 step1 → 코드 배포 → step2 순서로 실행하세요.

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

drop policy if exists "atlas_scores_insert" on public.atlas_scores;
drop policy if exists "atlas_scores_update" on public.atlas_scores;

revoke all on public.atlas_scores from public, anon, authenticated;
grant select (total_score, first_try_rate) on public.atlas_scores to anon, authenticated;

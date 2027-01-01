-- NoWayWhere 1:1 도전 결과 저장 (Supabase > SQL Editor > 붙여넣고 Run)
create table if not exists public.duel_results (
  id bigint generated always as identity primary key,
  challenge_id text not null check (char_length(challenge_id) between 8 and 40),
  total_km integer not null check (total_km >= 0 and total_km <= 200000),
  created_at timestamptz not null default now()
);
create index if not exists idx_duel_results_challenge on public.duel_results (challenge_id);
alter table public.duel_results enable row level security;
drop policy if exists "duel_results_select" on public.duel_results;
create policy "duel_results_select" on public.duel_results for select to anon using (true);
drop policy if exists "duel_results_insert" on public.duel_results;
create policy "duel_results_insert" on public.duel_results for insert to anon with check (true);
grant select, insert on public.duel_results to anon;

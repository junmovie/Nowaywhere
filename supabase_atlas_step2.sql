-- 누적 순위(atlas_scores) 보호 2단계: 직접 쓰기 차단, player_id 조회 차단.
-- 반드시 1단계 실행 + 새 index.html 배포를 마친 뒤에 실행하세요.
begin;

drop policy if exists "atlas_scores_insert" on public.atlas_scores;
drop policy if exists "atlas_scores_update" on public.atlas_scores;

revoke all on public.atlas_scores from public, anon, authenticated;
grant select (total_score, first_try_rate) on public.atlas_scores to anon, authenticated;

notify pgrst, 'reload schema';
commit;

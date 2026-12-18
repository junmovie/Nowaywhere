# NoWayWhere? (`nowaywhere`) 10분 무료 출시 가이드 (이지 이지 버전)

압축을 푼 이 폴더 안에는 **서버비 0원**으로 바로 전 세계에 출시할 수 있는 모든 파일이 완성되어 들어 있습니다.

## 폴더 구성 파일 5개
1. `index.html` : 검증된 35문제(7일치 데일리 세트) + 233개국 지도 + 5개 국어(영어 기본) + 9:16 스토리 카드 + 유저 문제 제보창이 모두 들어간 완성 본판
2. `og-card.png` : 메인 주소를 공유할 때 뜨는 1200x630 고화질 미리보기 이미지 (120KB 미만 초경량)
3. `api/og.js` & `api/duel.js` : 친구에게 1대1 대결 링크(`/duel?c=...`)를 보냈을 때 *"내 1,240km 기록 깰 수 있어?"* 미리보기 카드를 자동으로 그려주는 기능
4. `supabase_schema.sql` : 유저 오답 통계·실시간 순위·문제 제보를 무료로 모아주는 데이터베이스 설계표
5. `vercel.json` & `package.json` : Vercel 자동 세팅 파일

## 1단계: 무료 인터넷 주소(`nowaywhere.vercel.app`) 먼저 띄우기 (3분)
1. GitHub에서 새 저장소(Repository) 이름을 `nowaywhere`로 만들고, 이 폴더 안의 파일들을 그대로 업로드합니다.
2. Vercel(`https://vercel.com`)에서 **Add New -> Project**를 누르고 방금 만든 `nowaywhere` 저장소를 선택한 뒤 **Deploy**만 누르면 끝납니다!
3. 프로젝트 이름을 `nowaywhere`로 맞추면 돈 한 푼 안 드는 **`https://nowaywhere.vercel.app`** 주소가 즉시 열립니다.
   - 나중에 Cloudflare Registrar(`https://dash.cloudflare.com`) 등에서 연 $10.44(약 1.5만 원)에 **`nowaywhere.com`**을 구매해 Vercel의 **Settings -> Domains**에 연결하면, 게임 속 스토리 카드 주소도 코드 수정 없이 자동으로 `nowaywhere.com`으로 바뀝니다.

## 2단계: 무료 방문자 행동 분석기(Microsoft Clarity) 연결하기 (2분, 선택이지만 강력 추천)
1. `https://clarity.microsoft.com` 접속 -> 무료 로그인 -> **New Project** (`NoWayWhere`, 주소 입력) 생성
2. 발급된 짧은 영문·숫자 **Project ID** (예: `abcd1234ef`) 복사
3. `index.html` 파일을 메모장이나 코드 편집기로 열고 맨 위 28번째 줄 근처 `clarityProjectId: ""` 따옴표 안에 붙여넣고 저장하면 끝!
   - 이제 몇 명이 1라운드를 찍었는지(`round_1_locked`), 5라운드 끝까지 갔는지(`game_completed_5`), 스토리 카드와 1대1 링크를 몇 번 눌렀는지(`story_card_saved`, `challenge_link_copied`) 자동으로 다 찍힙니다.

## 3단계: 실시간 순위 & 유저 문제 제보함(Supabase 무료 DB) 켜기 (5분, 선택)
*참고: 이 단계를 안 해도 게임은 100% 정상 작동하며, 연결하는 순간 실시간 유저 순위표와 문제 제보 수집함이 자동으로 켜집니다!*
1. `https://supabase.com` 무료 가입 -> **New Project** (`nowaywhere`) 생성
2. 왼쪽 메뉴 **SQL Editor -> New Query** 클릭 -> 이 폴더의 **`supabase_schema.sql`** 내용을 통째로 복사·붙여넣기 -> **Run** 클릭 (`Success` 확인)
3. 왼쪽 메뉴 **Project Settings -> Data API (또는 API)** 에서 아래 두 값을 복사해 `index.html` 상단 `NOWAYWHERE_CONFIG`에 붙여넣기:
   - `Project URL` -> `supabaseUrl: "여기에 붙여넣기"`
   - `anon public` 키 -> `supabaseAnonKey: "여기에 붙여넣기"`

## 4단계: 전용 SNS(`@nowaywhere`) 오픈 & 매일 아침 10분 체크인 루틴
- **전용 계정 아이디 통일**: SkyArchive와 완전히 분리해 X(트위터), 틱톡, 스레드/인스타 아이디를 **`@nowaywhere`** 로 통일해 개설합니다.
- **프로필 소개글(Bio) 복붙용**:
  `5 rounds. 1 world map. Everything you think comes from Country A actually comes from Country B.`
- **매일 아침 루틴**: Clarity나 SNS 조회수 캡처 화면(혹은 숫자 몇 줄)만 채팅창에 던져주시면, 이미 저장된 **NoWayWhere 전담 마케팅 담당자 스킬**이 자동으로 켜져서 그날 병목 진단 + 로드맵 수정 + 복붙용 영어 숏폼/스레드 원고를 30분 분량으로 뽑아드립니다!

# HANDOFF — talkverse-ar (아랍어유니버스)

> **재개 지점**(12-29, world 계정으로 옮기며 멈춤 — `~/logs/rc/RELAY_move_20261229_105806.md`)
> - 하던 일 없음. 도는 에이전트·백그라운드 명령 없음. 마지막 일 = 두 앱 기능 옮기기 둘째 묶음(ar 5ddf10f 서버 rev 40, fa 0c018e1 서버 rev 39, 둘 다 푸시함)과 uk 의 스토어 상품 답(`~/talkverse/READY/asc_products/ar.md`·`fa.md`). 커밋 안 한 것은 이 메모와 늘 남겨 두는 파일뿐.
> - 사용자 답 기다림: 아랍어 L0 과정을 페르시아어처럼(묶음마다 새 단어·문법·카드·말하기) 바꿀지. 답이 있기 전에는 시작하지 않음.
> - **페르시아어 세션을 이 세션에 합침**(12-27, 인계 끝 fa 76a58d6): 이 세션이 `~/talkverse/fa`(브랜치 `master`)도 맡음. 앱 둘은 그대로 따로. **사용자 12-27 결정: 코드는 두 벌 그대로, 나은 기능만 서로 옮김.** 비교 = 이 폴더와 fa 의 `MERGE_ANSWERS.md`. fa 의 `data/tts/plan/r1_travel_a3·a5.json` 은 다른 세션 것(되돌리지 말 것).
>   - 옮김(ar ← fa): 뒤로 가면 소리·마이크 멈춤, 내려받기를 멈추면 받던 연결도 끊음, 아이폰에서는 조용한 복원을 안 부름, `ios_release.sh` 아카이브 빌드 번호·IPA 찾기. 두 앱 모두 업로드 성공은 `** EXPORT SUCCEEDED **` 로만 판단.
>   - 옮김(ar ← fa, 둘째 묶음): 회화 앞 「새 단어」(163편 720개, `app/tools/build_episode_words.py` → `assets/data/vocab/episode_words.json`, 서버 rev 40 — **회화나 절벽 단어 표를 고치면 다시 돌릴 것**), 「누적 단어 포함」 단추(기본 켜짐), 말하기 기록 키를 (단계/편/줄)로. 자료를 다시 넣다 실패해도 앞서 넣은 자료가 있으면 그대로 엶.
>   - 옮김(fa ← ar): fa `HANDOFF.md` 「12-27 밤에 한 일」. fa 서버 rev 39.
>   - 모두 다음 빌드부터(ar 112, fa 68). 기기에서는 아직 안 봄. 볼 것: 「새 단어」 화면, 폰 말풍선의 낱말 누르기, 달성률, 기록이 남는지.
>   - 남은 후보: 아랍어 L0 과정을 fa 처럼(묶음마다 새 단어·문법 한 장·카드·말하기, 상황별 보기) — 낱말·문법 자료를 새로 만들어야 함.
>   - 「학습 기록 초기화」가 문장 말하기 기록(`speak_best_`)도 지움(사용자 12-27). iOS CocoaPods 파일 커밋함(사용자 12-27).
> - **12-29 유료 문장 구멍 막음**(uk 전달, 다음 빌드부터 — 깔린 빌드 111 에는 아직 구멍이 있음): 문장 카드·문장 말하기·청크 검색이 턴 DB 를 잠금 확인 없이 읽던 것(판정 `Access.canTurn`), 회화 첫 화면 카드에 잠긴 편의 첫 대사·그림이 보이던 것(`Access.cardDialogue`), 이용권이 끝난 뒤 저장된 유료 단계의 연습·시험·복습. 검색의 문법 예문도 스텝 잠금대로(지금은 1스텝뿐이라 새지 않았음). 세 화면의 듣기는 녹음 먼저(`speakSaved`). **턴 DB 나 `DialogueService.all` 의 문장을 보이는 화면을 새로 만들면 이 판정을 거칠 것** — 시험 `app/test/turn_lock_test.dart`.
> - 재개하면: `~/talkverse/CHANGES.md` 와 uk 메시지부터 보고, 새 일이 없으면 대기.
> - 사용자가 말할 때만: 다음 빌드(안드로이드 112 이상, 아이폰과 함께. cf3ca57 부터는 빌드 111 에 없음) · 「PC 다시」 뒤 28줄 녹음(`~/talkverse/READY/rerecord/ar.tsv`)과 PC 백업.

_2026-12-10 맨 위 「지금 상태」 새로 씀. 2026-11-08 전체 다시 씀, 2026-11-09 가격·통합 앱·스토어 문서 반영(세션 종료). 앱 운영 사실은 아래 「운영 사실」 절(옛 `app/CLAUDE.md` 는 2026-12-03 사용자 지시로 지움), 회화 규칙은 `app/docs/DIALOGUE_RULES_ar.md`, 인물은 `CHARACTERS.md`._


- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**(사용자 12-02 확정, uk 12-03 전달). 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. **아랍어에 걸리는 점: 아랍어권 나라(이집트·사우디 등)는 출시국에 없다** — 가르치는 언어와 파는 나라는 별개. 스토어 설명문·등록 문서에 판매 나라를 적을 때는 이 목록대로(지금 `app/docs/STORE_PRODUCTS.md`·`app/docs/store/` 에는 판매 나라 목록이 없음 — 「이집트 구어」는 가르치는 말 설명이라 그대로).


## 지금 상태 — 2026-12-14 토크버스 필수 회화 5편 + 태그를 읽는 빌드(uk TV_ESSENTIAL_ROLLOUT_20261214)

- **켤 때 첫 화면**(12-25, 다음 빌드부터 — 빌드 111·TestFlight 2612251753 에는 없음): 시작 화면(StartingScreen)을 먼저 그리고 기본 자료·서버 원고(3초까지, 넘으면 뒤에서 받고 번역 묶음·회화 목록을 다시 읽음)·그림 목록(6초까지)을 함께 처리. 통합 앱도 같은 길(embed.dart `_startupWork`), 뒤늦게 온 원고·번역은 열려 있는 회화 목록·커리큘럼·달성률이 `DialogueService.updates` 를 듣고 다시 그림. 시험 `test/startup_gate_test.dart`. 기기에서는 안 봄.
- **그림 내려받기**(12-25 밤, 다음 빌드부터): 「나중에」·「멈추기」를 고르면 같은 그림 판은 켤 때 다시 묻지 않음(`art_later_v1`, 판이 바뀌면 한 번 더 물음). 이어 받기 = 프로필 → 설정 → 「그림 내려받기」(남은 장수·크기). 멈춘 직후 다시 눌러도 새로 받음. 크기는 서버 파일을 재서 맞춤(단어 17KB, 장면 폰 39KB·태블릿 119KB → 전체 약 25MB). 새 문구 7개 × 21개 언어, 서버 rev 32. 빌드 111 이 쓰는 「그림 준비 중」은 `data/i18n/extra.json` 에 남겨 둠. 시험 `test/sync_consent_test.dart`. 기기에서는 안 봄.
- **낱말 그림**(12-26, 다음 빌드부터): 순위 번호로 그림을 찾던 코드를 없앰(uk 12-26 00:05). ar 은 화면이 순위를 넘기지 않아 실제로 잘못 붙은 그림은 0(코드가 쓰였다면 298). 표기만 다른 12개(ٱ → ا 7개, `_spelling` 5개)는 이제 그림이 나옴. 단어표의 사람 이름 27개는 이미 「제외」로 흐리게 보이고 가르치지 않음 — 표시 빠진 것 없음. 시험 `test/word_art_test.dart`.
- **학습 기록 보존**(12-26, 다음 빌드부터, 사용자 결정 「모두 고치기」): `version.json` 의 `turns` 를 올려 회화 턴을 다시 넣어도 배움·즐겨찾기·복습(`user_progress`)과 문장 말하기 최고 단계(Prefs `speak_best_<turnId>`)를 (단계·편·턴 번호)로 새 턴에 되붙임. DB 쪽은 한 트랜잭션. 없어진 턴의 기록만 버림. 번호는 올리지 않음(turns 1 그대로). 낱말 외움·절벽 단어는 낱말 글자로 적혀 있어 문제 없음. 시험 `test/seed_progress_test.dart`. 남은 것(고치지 않음): 프로필 「학습 기록 초기화」가 `speak_best_` 는 지우지 않음.
- **단어표 고침**(12-26, 사용자 결정 「모두 고치기·모두 빼기」, 서버 원고 rev 33 — 깔린 앱도 받음): 읽기 12·뜻 2(غنى, قومي)·철자 1(هوى → هوا, 그림은 `_spelling`, 들은 기록은 `Achieve._renamed`) 고침. 뺌 8 = 거친 말 5(غور اخرس مغفل جربوع نسوان, `blocked_words.dart` 에도) + جوي(جوه 와 겹침) + 이집트 말 아님 2(ايش عساس). 제외 사유 이름 5개를 21개 언어로 번역(`extra.json` — 전에는 한국어로 보임). uk 목록의 영어 뜻 문제(빈 것·fate·grandfather)는 그림 서버 목록의 `en` 칸이고 앱 번역에는 맞게 들어 있음. 남긴 것: غبي·عبيط·أهبل(바보 같은)·إذن(두 뜻 표시). 고침은 `data/freq/cliff_gloss_ar.json`·`cliff_excl_ar.json` 에도 적어 다시 만들어도 같음. **순위표 원본 `~/corpus_work/ar_eg` 가 M6 에 없음**(12-26 M4 접속 안 돼 거기 있는지 모름) — `build_cliff_app_ar.py` 를 돌리려면 찾아야 함. 시험 `test/cliff_words_test.dart`.
- **글자가 같은 뜻 가르기**(12-26, uk HOMOGRAPH, 서버 rev 34): 번역은 한국어 뜻 글자로 찾으므로, 다른 말과 섞여 틀리게 나오던 뜻 13개를 갈라 21개 언어로 옮김 — 절벽 단어 5(هو جرى تليفون كم موظف, 깔린 앱도 받음), 주제 낱말 9개 낱말(يقول تقول يحدث قام حصل رؤية تلك ظهر ترى, 앱에 든 `travel_words.json` 이라 다음 빌드부터). 옛 열쇠는 남김. 주제 낱말에서 아랍어가 아닌 카드 14장(of the a http 숫자 0~9)을 뺌. 번역 없던 낱말 87개는 아래 일에서 모두 옮김. 절벽 단어·주제 낱말은 빠진 것 0. 시험 `test/gloss_homograph_test.dart`.
- **낱말 뜻 모든 화면 언어 확인**(12-26, uk MEANING_ALL_LANGS, 서버 rev 35): ① 낱말 칩·「회화」 구간·자판 연습이 옛 표에서 가져오는 뜻을 번역 갈래 `chips` 로 새로 뽑아(`extract_content.py chips()`) 21개 언어로 채움(빠진 것 0). ② 절벽·주제 낱말 2,081줄을 21개 언어에서 모두 읽고 틀린 번역 791개를 고침. ③ 회화 칩 1,815문장을 문장마다 봐서 기본형이 틀린 칩을 고침(바로 이음 173 · 표에 없어 회색 106 · 뺌 39) — 다시 만들 때 쓰는 기록 `app/tools/lemma_fix.json`(`add_lemmas.py` 가 읽음), 시험 `lemma_chips_data_test`. **문장을 고치면 그 줄의 `lemmas` 도 고칠 것.** ④ 두 뜻으로 쓰는 절벽 낱말 18개의 뜻을 넓힘(حر 더위·자유로운 등). ⑤ 옛 표(CSV) 뜻 6개(هو عذر شيك جون الشمسية أوضح)는 앱에 든 자료라 다음 빌드부터.
- **이름 든 문장이 영어로 나오던 것**(12-26, uk NAME_TEMPLATE): 영어 말고 20개 언어에서 이름 자리가 든 회화 문장 261개가 영어로 나왔다. 코드는 화면 문구 → 고른 언어 → 영어 차례로 고침(다음 빌드), 깔린 앱은 `pack_ui.py` 가 이름 틀을 화면 문구 묶음에 함께 실어 고침(rev 35). 회화의 이름 문장을 새로 옮기면 `pack_content` 뿐 아니라 `pack_ui` → `script_publish` 도 할 것. 시험 `name_template_test`.
- **단어 2개·엉뚱한 뜻 오류 확인**(12-26, uk WORDCHECK2, 서버 rev 36): 철자 إنكليزي → إنجليزي(기록은 `Achieve._renamed`, 그림 이름은 `ArtService._spelling` 으로 이음). صدق 은 앱 뜻이 맞음(그림 목록의 영어만 truth). 낱말 뜻에 화면 문구 번역이 나오던 자판 연습 낱말·동사 화면은 `UiLang.trWord` 로, 낱말 찾기는 지금 단어표의 철자 그대로를 먼저(إله 신 / آلة 기계) — 코드는 다음 빌드부터. **낱말 뜻을 그릴 때는 늘 `trWord`.** 시험 `word_gloss_display_test`(21개 언어).
- **WORDCHECK2 마·바·사·아·자·차**(12-26): 서버 rev 37 — 회화 표현 목록에 문장에 없는 낱말 8개를 고치고, 엉뚱한 줄에 붙은 메모 2개(l1_33·r5_life_b1)를 제 줄로 옮김. 칩 뜻 891개는 21개 언어 모두 번역 있음. 다음 빌드부터: 칩 짧은 뜻을 괄호 안에서 자르지 않음(`UiLang.shortWord`), 청크 검색이 화면 언어의 뜻에서도 찾음, 따옴표·숫자로 시작하는 메모·제목과 `trf` 틀에 끼운 제목·뜻도 옮겨짐. 시험 `test/chunk_search_meaning_test.dart`. 기기에서는 안 봄.
- **단어표 읽기 고침**(12-26, uk WORDFIX3, 서버 원고 rev 38): 글말 소리 8개(نجم أثبت دولة مولى مارس بارك راقب جاوب)를 입말로, 뜻마다 소리가 다른 14개는 「아삼/이슴」처럼 뜻 차례로 다 적음. `test/word_reading_test.dart`.
- **단어표 이상 낱말 L3·L4**(12-26, uk WORDFIX4, 서버 원고 rev 39): 지적 8개 가운데 3개 고침 — تنهد 이트나히드, أكمل 아크말, ثبت 뜻 「확실해지다, 굳어지다」(21개 언어). شنط ورك برأ إلى 는 앱 뜻이 이미 맞음(지적은 옛 영어 칸). إيا 는 영어는 맞고, 「접미사」로 적힌 6개 언어만 고침. 뺀 낱말·철자 바꾼 것 없음.
- **회화 그림 넘기기**(12-26, uk CUT_SPLIT, 다음 빌드부터): 두 줄에 한 컷 → 줄 수를 컷 수로 고르게 나눔(`ArtService.cutNo`, 줄 차례로 셈). `test/scene_cut_test.dart`.
- **다음 아이폰 올리기 전**: `tools/ios_release.sh` 가 `** EXPORT SUCCEEDED **` 로만 성공을 판정하게(el 89e4a859). pubspec 의 옛 `flutter_launcher_icons` 설정은 지울 것 — 그 도구를 돌리지 말 것(uk 12-25 20:30).
- **필수 1편 전화번호**(12-25, 서버 원고 rev 31): 사용자 결정 「끝자리를 말하지 않게」 — 9번 줄만 고침(11자리 가운데 10자리까지 부르고 휴대폰 화면을 보여 줌), 21개 언어 번역까지. 빌드 111 에는 옛 줄이 묶여 있고 서버 원고로 바뀜. 제미나이 검수는 하지 않음.
- **빌드 111**(커밋 cab48f2, 12-25) — Zealot https://apps.talkverse.uk/yCwOQ/1535, 서명 그대로. 안드로이드. **아이폰 TestFlight 2612251753** 같은 앱 코드로 올림(`tools/ios_release.sh --no-pc`, TestFlight 에 나타났는지는 확인 안 함). PC 백업은 둘 다 PC 재개 뒤 — 산출물은 지웠으니 안드로이드는 Zealot 에서 받아 백업. 담긴 것: 필수 회화 10편·문화 고침(rev 30)·조연 이름·첫 실행 기기 언어 265eeb9·안드로이드 구독 바꾸기 9c8f3e2·미얀마 화면 정리 8b8edb3. 기기 실행 확인·스토어 실구매 확인은 안 함. 남은 것: 6~10편 그림·음성(요청 안 함), 다시 녹음 28줄(PC 재개 뒤 uk 가 차례 알림).

- **12-25 문화 점검·고침(사용자 고르는 창)**: 목록 `~/talkverse/READY/culture/ar.md`(상 28·중 202·하 170). 그림 상 11장 = uk 가 ar 목록에서 숨김. 비속어 카드는 이미 화면에서 빠져 있었고 번역 원고에서도 뺌(extract_content blocked). 문장 상 3·중 = 회화 23편 26줄·자료 7·언어감각 9 고침 → 번역(Opus 5.6)·서버 rev 30. **다시 녹음할 줄 27개 = `data/review/culture_audio_redo_20261225.txt`**(PC 녹음은 사용자 「PC 다시」 뒤). 안 고친 것: tv_01 9 전화번호(음성·필수 숫자 수업), l3_36 4(배울 표현 الله يرحمه). 그림 「중」 171·문장 「하」는 목록만.

- **12-25 번역·필수 6~10편 서버 올림(사용자 12-25 「번역 opus5.6으로 진행」·6~10편 올림 승인)**: 남은 뜻풀이(필수 1~5편 Fable 판 등, 언어마다 127~143건) + 6~10편 151건을 21개 언어로 Opus 5.6(`CLAUDE_CONFIG_DIR=~/.claude-debug claude -p --model claude-opus-5-6`, 언어 하나씩, modelUsage 확인)으로 옮겨 합침 → 남은 번역 0. 번역 묶음 올림, 서버 원고 **rev 28**(tv_06~10 새로, 앱 사본 `assets/data/dialogues/R1|R2/…/tv_06~10.json`). 서버에서 다시 읽어 확인함. 빌드 없음 — 지금 앱 판이 서버 태그로 필수 줄에 10편을 보인다. 그림·음성 없음(6~10편).

- **12-21 밤 필수 회화 6~10편 초안**(uk RELAY_tv_from_ko_20261221, 사용자 지시): `app/data/newdlg/TV/tv_06~10.json`(draft true, Fable 하위 에이전트 작성, 제미나이 1회 `gemini_review_20261221.txt` — 두 줄 반영). ⑥ 이름과 가족(쿤야·세 마디 이름) ⑦ 호칭 ⑧ 남성·여성 ⑨ 시제(과거·بـ·هـ) ⑩ 부정(ما…ش·مش). **정본만 커밋 — 앱 사본·서버 올림·태그 반영·번역·음성·그림 요청은 사용자가 말할 때**. 1~5편을 한국어 편과 견준 메모 `compare_ko_20261221.md`(고치지 않음). 아티팩트 「아랍어 필수 회화」 https://claude.ai/artifact/H7EbA2GnwWz5adngxjZfrk (생성기는 스크래치라 다시 만들 때는 tv_*.json 을 읽어 채팅형으로). 10편 모두 Fable 작성.
- 12-21: 음성 검사기 숫자 읽기(099f077, 필수 5편 미달 6→4), 회화 95편 그림 계획 `~/talkverse/grammar-anim/anim/conv_new/plans_1221/ar.json`. **하위 에이전트는 전부 Fable**(사용자 12-21).

- **12-14 오후 덧붙임 — Fable 재작성·rev 27**(커밋 391bcef, uk NOTICES 12-14 11:00): 5편 대사를 Fable 하위 에이전트가 다시 씀(편·컷 구성 그대로), 제미나이 검수는 Opus 하위 에이전트(`gemini_review_fable_20261214.txt`) → 서버 원고 **rev 27**(앱 다시 빌드할 필요 없음 — 필수 줄은 서버 태그로 뜸). 제목: ① 칠이에요, 구 아니고요 ② 5분만 기다려 ③ 목요일은 아직 멀었죠? ④ 손님이니까 특별히 ⑤ 전망은 백만 파운드짜리. 그림 요청서 첫 줄 「Fable 작성 원고」. 아래 1편·3~5편 제목과 번역 6개 언어 뜻풀이는 첫 원고 기준이라 바뀐 줄은 낡음(번역은 사용자 지시 때).
- **빌드는 사용자가 말할 때 한 번에**(uk NOTICES 12-14 12:20): 새 빌드·빌드 잠금 기다림 하지 않음. **필수 줄 확인 컷은 다음 일괄 빌드 때** `flutter test integration_test/essential_test.dart -d FAA5F574-…`.

- **빌드 110**(커밋 caeb9c3) — Zealot https://apps.talkverse.uk/yCwOQ/1456, PC 백업 그대로. **서버 원고 rev 26**.
- 5편 `app/data/newdlg/TV/tv_01~05.json`(정본, 검수 기록 포함) → 앱 사본 `assets/data/dialogues/R1/<주제>/tv_0N.json`(R1 = 무료 단계). ① 숫자 · 충전하려다 번호를 줬다 ② 시간 · 5분만 기다려 ③ 요일 · 무슨 요일이 좋아요? ④ 돈 · 이거 얼마예요? ⑤ 큰 숫자 · 월세가 만 파운드. 남자 학습자판 + 바뀌는 줄 `ar_f`·`rd_f`.
- 검수: 제미나이 1회(자동 모드, vi 의 9226 크롬 탭 빌려 씀 — 끄지 않음) `gemini_review_20261214.txt`, 고친 곳 반영(1편 13줄 ألو 는 전화 장면이라 그대로). `lemmas` 는 비어 있음(M6 에 CAMeL 분석기 없음 — `tools/add_lemmas.py` venv 필요).
- 앱: `Dialogue.series`·`essential`, `DialogueService.essentials`, 회화 홈 맨 위 `_EssentialRow`(「토크버스 필수 회화」 + 카드마다 「★ 필수」). 편 id 를 코드에 박지 않음 — 서버 원고에서 series 를 빼면 내려감(`test/essential_series_test.dart`). 뱃지 두 문구는 vi b8ba227d 번역.
- **번역 남음**(사용자 12-14 「말하기 전에는 번역하지 말 것」): 5편 뜻풀이는 ja·zh-Hant·hi·th·kk·fil 만 됨(중단 전 끝난 묶음), 나머지 15개 언어는 남음. en·de·es·fr·it·nl·pt 초벌은 검사 안 된 채 스크래치에만(쓰지 않음).
- 그림 요청서 `~/talkverse/READY/ar_tv_scene_request_20261214.md`(5편 36컷). 음성은 GPU 차례 때.
- 확인 컷: **아직 못 찍음** — 빌드 잠금(`READY/.build_lock`, 07:46~)이 다른 세션에 잡혀 풀리지 않음. 잠금이 풀리면 `flutter test integration_test/essential_test.dart -d FAA5F574-…`(TV-iPhone)로 `READY/shots/ar/essential/` 에 찍는다.

## 지난 상태 — 2026-12-13 외부 앱 리뷰 수정·L0 지도 끝(uk RELAY_from_uk_20261213)

- **빌드 109**(커밋 6bcf37f) — Zealot https://apps.talkverse.uk/yCwOQ/1395, PC 백업 `D:\OneDrive\app project\talkverse-ar\`. 서명 SHA-1 9cc4bc93…476b 그대로. iOS 는 올리지 않음(릴레이 지시). **서버 원고 rev 25**.
- 고친 것(리뷰 `~/talkverse/READY/app_review_26_20261213.md` 3·5장 ar mid/high): 결제(구매 오류 잡기·복원 30초 제한·안드로이드 구독 변경 값·영수증은 400 일 때만 버림·종합 이용권 칸은 다시 읽어 합침·만료 가까우면 조용히 스토어 재확인) · 결제 창(닫기 X·가격 있는 상품만·해지 안내 기기별·「구매 · {0}」 번역·카이로 말 한 줄) · 환불 문구(스토어 정책) · 이용 기록(공용 `usage_log.dart`, 로그아웃·탈퇴 때 clear) · 로그인·탈퇴 15초 제한, 탈퇴 창 「구독은 스토어에서 해지」 · 이메일 로그인 = 「심사·테스트용」 표시 · 안드로이드(설치 권한·자체 업데이트 삭제, 마이크 권한·음성 인식 queries, AGP 9.1.1·Gradle 9.3.1·Kotlin 2.4, 키 없으면 출시 빌드 실패) · 마이크 먼저 설명 + 거절 뒤 설정 열기·다시 시도 · 말하기 판정 아랍 글자 맞춤(`arFold`) · Noto Naskh Arabic 글꼴 · 아랍 글로 시작하는 Text 는 자동 오른쪽→왼쪽(`tr_text.dart` startsRtl) · 기기에 아랍어 목소리 없으면 안내 · 시작 오류 화면·대기 4~6초 · 그림 받기 먼저 묻기·멈춤 · 뒤로 갈 때 소리·영상·마이크 멈춤 · 듀오 좌우 여백(`avoidDisplayFeatures`) · 새 회화 175편을 턴 DB 에 넣어 문장 카드·말하기·청크 검색이 씀(`EpisodeCatalog._syncDialogues`, 턴 id = 편id#번호 해시) · 홈 첫 줄 「이집트 아랍어(카이로 말)」 · 진행 중 말하기·문법 시험 나가기 확인 · iOS `PrivacyInfo.xcprivacy` · 스토어 문서 지금 앱 기준으로.
- **L0 지도**: `lib/widgets/l0_map.dart`, 그림 `assets/images/map/l0_town.jpg`(서버 art/map/ar), 장소 `assets/data/map_places.json`(ko 배치 그대로, 편의점 → 구멍가게·카페 → 찻집). ar L0 는 하루 20문장 10일이라 **날 = 묶음, 날마다 장소 하나**(`L0Data.dayPlace`) — 12문장 상황 묶음으로 다시 나누지는 않음.
- 확인 컷 `~/talkverse/READY/shots/ar/review_fix/`(지도·결제 창, TV-iPhone, `integration_test/review_fix_test.dart` 를 `flutter test -d`).
- **남김(사용자·uk)**: 스토어·앱 이름에 「이집트」 넣기(스토어 콘솔) · CI 출시 서명이 디버그 열쇠(새 열쇠 만들기 금지 규칙 — 사용자 결정) · 구독 만료 서버 확인(서버 구조). **해당 없음**: 연속 학습 칩(ar 은 연속 날 계산이 맞음).
- 커밋하지 않은 것(일부러): `app/linux|macos|windows|web`·`ios/Flutter`·스킴·Podfile 등 줄바꿈 잡음, `CLAUDE_UPDATES.md`, `analysis_options.yaml`.

## 지난 상태 — 2026-12-10 세션 닫음(uk: 사용자 지시 — 화면 리뷰가 끝나 심사에 낼 수 있는 세션은 닫음)

다시 열면: `~/logs/rc/start_ar_lab.sh` → `~/talkverse/CHANGES.md`·`NOTICES.md`·`VI_STANDARD.md` → 이 절.

- **최종 빌드 107**(커밋 92e3e5c) — Zealot https://apps.talkverse.uk/yCwOQ/1308 (앱 이름 「아랍어유니버스」, 서명 SHA-1 9cc4bc93…476b). `~/talkverse/BUILD_DONE.tsv` 에 적음. 빌드 번호는 CI(Release APK)가 매김 — 다음 빌드는 108 부터.
- **서버 원고 rev 24**(`app/assets/data/script_rev.json`). 화면 문구 묶음 21개 언어(`app/data/i18n/tr/*.json` → `tools/i18n/pack_ui.py` → `tools/script_publish.py --publish`), 뜻풀이 묶음은 `tools/i18n/pack_content.py --upload`.
- **화면 리뷰(READY) 통과** — uk 리뷰 1~3차 `~/talkverse/READY/shots/ar/REVIEW.md`, 컷과 설명 `READY/shots/ar/README.md`(4차가 맨 위, 이전 컷 `_r1`~`_r3`). 마지막 확인 컷 = 로그인 동의 문구·약관 링크(ko·en). 공통 수정 확인표 `READY/_common_fixes.md` ar 줄도 갱신함.
- 12-08~10 에 고친 것(커밋 3e3321d~c5e68a5): 영어 화면에 남은 한글(홈 단계 제목·턴 수·이용권 결제 안내·문법 카드), 줄거리 「학습자는 ○○」 줄 뺌(이름 자리는 한국어 화면 「나」, 그 밖은 Alex·Stella), 화면 문구에 섞인 아랍어·R0 표시 뺌, 검색 칩 오른쪽부터, 홈·말하기 L1 표기 뺌, 「스텝」→「단계」(언어감각 급 이름은 S1~S10 그대로 — uk 06:00 정정), 이용권 혜택에서 내용 없는 문법 줄 뺌 + 무료 범위 한 줄, 1 day, 프로필 이름 안내, 로그인 동의 문구·약관 링크, 사알투무니하 안내 글, 「말」(word/horse) 뜻 갈라 실음, 뜻풀이 묶음이 늦게 와도 홈이 다시 그림.
- 화면 캡처 도구: `cd app && python3 tools/pane_shots.py <시뮬레이터 UDID> ~/talkverse/READY/shots/ar integration_test/ready_shots_test.dart`(8~9분). 시뮬레이터 줄은 `~/talkverse/READY/shots/wait_turn.sh ar`(백그라운드) → 찍기 → 시뮬레이터 끄기·꺼진 것 확인 → `wait_turn.sh ar done`, 30분 넘게 잡지 않음.

- 12-10 영어 화면 네 곳 확인(uk, `~/talkverse/READY/EN_SCREEN_CHECK.md`, 컷 `READY/shots/ar/en_check/`, 찍기 `integration_test/en_check_test.dart`): 언어감각 뜻 줄이 강조 표시 조각마다 따로 번역을 찾아 비거나 한국어로 남던 것 → 문장째 번역한 뒤 조각냄. 영상 아래 「The video is in Korean」(한국어 화면 제외). 글자표 한글 소리 → IPA, 글자 시트·사알투무니하 글자 이름의 한글 → 로마자, 「비슷한 소리(한글)」 빼고 「Sound comparison」. 영어 「1 episodes/days」 → 단수(`enSingular`, trf 안). 92e3e5c, rev 24, 빌드 107. **사용자 결정 남음**: 언어감각 영상은 자막·말이 한국어로 박혀 있음(지금은 안내 한 줄만).
- 12-10 재개(uk 공지 10:55): 커리큘럼 단계 설명(curriculum_ar.json desc)이 다른 화면 언어에서 한국어로 나오던 것 — 문구 뽑기(`tools/i18n/extract_ui.py`)가 커리큘럼 파일의 제목·설명도 읽게 하고 21개 언어 번역을 넣음(44ace11, rev 22). 「N단계」 제목은 틀 {0}단계(Stage N)로 옮겨짐. 화면 자료 파일 전체를 영어 묶음과 대조 — 빠진 것은 독음·내부 칸·욕설 표시뿐(번역 대상 아님).

남은 작은 것
- 화면 문구 「성적인 말」「욕설」 2개는 번역이 없다(어느 화면인지 다시 볼 것).
- 찍는 테스트의 09b(절벽 단어 「일」= work 컷)는 낱말을 못 찾아 건너뜀 — uk 가 없어도 된다고 함. 고치려면 `ready_shots_test.dart` 의 찾는 방식부터.
- iOS(TestFlight) 빌드는 11-23 이후 올리지 않음 — 메모리 규칙은 안드로이드·iOS 함께 올리기. 다시 열면 uk 에 iOS 차례를 물을 것.
- 미정 질문: l2_20 의 누르를 남자로 바꿀지(지금은 여자 그대로).
- 새 회화(섀도잉 110편)·젬마 차례 등 아래 12-03 절의 남은 일은 그대로.

## 운영 사실(옛 app/CLAUDE.md 에서 지금도 맞는 것만 옮김, 2026-12-03)

- **서명 키를 새로 만들지 않는다.** 폰에 깔린 앱과 같은 키로만 덮어 설치된다(키가 바뀌면 앱을 지우고 다시 깔아야 해서 학습 기록이 사라짐). 쓰는 키 = `app/android/key.properties` + `app/android/app/signing-key.jks`(둘 다 커밋 금지, .gitignore), SHA-1 `9C:C4:BC:93:26:38:BE:43:A3:98:2D:F2:0B:71:C4:75:02:88:47:6B`. **맥미니의 `~/.android/debug.keystore` 는 다른 키**이니 그것으로 덮어쓰지 않는다. 키 원본은 Doppler `keys/prd` 의 `SIGNKEY_*`(경로표 `SIGNKEY_INDEX`), CI 는 저장소 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64` 를 복원해 서명한다. CI 의 `Restore signing key` 단계와 `build.gradle.kts` 의 release 서명 설정을 되돌리지 않는다.
- 설치가 `INSTALL_FAILED_UPDATE_INCOMPATIBLE` 로 실패하면 앱을 지우지 말고 서명부터 확인: `apksigner verify --print-certs <apk> | grep SHA-1`.
- **빌드·올리기**: `cd app && flutter build apk --release --build-number=<N>` → `bash tools/zealot_push.sh "변경 한 줄"`(서명이 다르면 올리지 않음). N 은 CI 실행 번호와 직전 Zealot 빌드보다 커야 덮어 설치된다(12-03 현재 59 까지 씀). **Zealot 앱 이름 = 「아랍어유니버스」**(바꾸면 다른 앱이 새로 생김). `main` 푸시는 GitHub Actions(`.github/workflows/release.yml`)가 빌드하고, `**.md`·`ios/**`·`docs/**`·`tools/**` 만 바뀐 푸시는 건너뛴다.
- **iOS**: 12-03 사용자 지시로 다시 안드로이드와 함께 올린다(TestFlight). 번들 ID `com.talkverse.ar`, 올릴 때마다 빌드 번호를 올린다. `ios/Runner/Info.plist` 의 마이크·음성 인식 권한 문구를 지우지 않는다(말하기 연습이 죽음). `flutter_launcher_icons` 를 돌린 뒤에는 `ios/Runner.xcodeproj/project.pbxproj` 를 되돌린다.
- **폰에 케이블로 깔 때**는 기본 프로필만: `adb install --user 0 -r <apk>`(안 그러면 듀얼 메신저 프로필에도 깔려 아이콘이 둘).
- **공개 저장소**다. 자료 제공처·말뭉치·책·드라마 이름과 저작물 원문을 코드·자료·문서·파일 이름·커밋에 남기지 않는다. 단어·빈도 통계만 쓰고 문장은 직접 만든다.
- **화면 문구**는 `tr('한국어')`/`trf('{0}개',[n])` 로 감싸고 `app/lib/core/l10n_dict.dart` 의 영어·일본어·중국어 사전에 한 줄씩 넣는다(`tr()` 은 const 가 아님). 회화·단어·문법 내용은 번역 대상이 아니다.
- **갤럭시·아이폰 공용**: 플랫폼 판단은 `app/lib/core/platform.dart` 의 `isIOS`/`isAndroid` 만(`dart:io` 직접 호출 금지). 화면 아래 고정 버튼·목록 바닥 여백에 `bottomInset(context)` 를 더한다. 글자 확대 상한 1.2배. iOS 에서 `TtsService`·`AudioService` 가 재생 카테고리를 잡는 코드를 지우지 않는다(무음 스위치에서도 소리).
- **자료 칸 이름**: 대상어 문장 칸은 템플릿 그대로 `es` 다(「대상어」로 읽는다). 표기 = 아랍어 원문(모음 부호 없음)·한글 독음 `rd`·한국어 뜻 `ko`, 로마자 없음, 오른쪽에서 왼쪽. 기본 변이 = 이집트 구어. 2인칭·동사 꼴이 상대 성별로 바뀌므로 여자판은 `ar_f`·`rd_f`.

## 2026-12-03 회화 프롬프트를 섀도잉 꼴로 처음부터 새로 씀(전자책 세션 전달 — 사용자 지시: 섀도잉 학습서 한 권의 구성을 기준으로 대화 프롬프트를 새로, 기존 것은 지우고)
- 지움: `tools/prompts/write_grok_ar.md`·`rewrite_grok_ar.md`(git 기록에 있음). 새로: **`tools/prompts/shadow_rules_ar.md`**(방 규칙 한 번) + **`tools/prompts/episodes_ar.tsv`**(새 회화 110편 상황 — L1 40 채팅 8줄 · L2 30 연애 위주 8~12줄 · L3 40 장면 12~16줄) + **`tools/prompts/ep/<id>.md`**(편마다 보내는 주문 몇 줄, `build_prompts_ar.py` 가 만듦).
- 책에서 가져온 것은 구성뿐(본문은 옮기지 않음, 소장본): 한 편 = 한 상황(제목이 상황 한 줄) · 한 줄 한 호흡(따라 말하기) · 통째로 쓰는 표현 `key:`(L1 3·L2 4·L3 5개, 쓰임 풀이) · 받아쓰기 문장 `dict:` 둘 · 묶음 여섯(인사·만남/연애/친구/취미·관심/학교·직장/쇼핑·맛집). 술집 장면은 찻집·주스 가게로. 학습자 이름 `{name}`·나라 말하지 않음·여자판 `f |`·감정 열은 그대로.
- 넣을 낱말: `~/corpus_work/ar_eg/.venv/bin/python tools/prompts/build_prompts_ar.py <작업폴더(dlg_lem.json)>` — 그 레벨 학습 낱말 중 L0 문장·남긴 옛 회화에 아직 안 나온 것(L1 158 · L2 168 · L3 375)을 편마다 고르게 나눔. **학습 범위·구간이 바뀌면 다시 돌린다**(지금은 끝 순위 48·67·331·524·919 기준).
- **아직**: Grok 정지라 한 편도 안 씀. 편 id 는 `l1_01`~`l3_40`(옛 `r*_` 와 다름). `tools/grok_write_run.sh` 는 새 주문을 보내게 고쳤지만 **`tools/grok_write_to_json.py` 는 옛 답 형식(note 칸, r*_ 편 목록)** 그대로 — 첫 답을 받으면 새 형식(`key:`·`dict:`·`skip:`, 대사 5칸)에 맞춰 고친다.

## 2026-12-02 L0 「자주 쓰는 문장」 앱에 넣음(uk 전달, 사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」)
- 원고 `data/review/l0/L0_ar_draft.txt`(아랍어 | 한글 독음 | 뜻, 200문장·20 × 10일, 남자가 말하는 판) + `L0_ar_f.txt`(여자가 말할 때 달라지는 16문장). Claude 글, 스스로 한 번 훑어 고침 — **원어민·Gemini·Grok 검수는 안 받음**.
- 만들기: `~/corpus_work/ar_eg/.venv/bin/python tools/freq/l0_coverage_ar.py` → 앱 자산 `app/assets/data/sentences/ar_l0_sentences.json` + `data/review/l0/L0_ar_draft.json`(레마 포함). L0 낱말 82개 중 82개가 문장에 나옴(100%).
- 화면 `app/lib/screens/l0_course_screen.dart`(메뉴 「정규과정 → L0 자주 쓰는 문장」): 날 목록 → 하루치(2일째부터 맨 위 누적 복습 플래시카드, 달성률·칭찬만) → 「오늘 마침」. 무료. 여자 학습자는 여자판. 열람 기록 `l0/day<날>`, 화면 목록 96개(무료 51·유료 45) 다시 냄.
- **녹음 올림(12-03 07:40~08:31)**: `python3 tools/tts/l0_ep.py` 로 편 l0_day1~10 + 계획 → `TTS_TRIES=2 ~/.venvs/tts_zh/bin/python tools/tts/run_all.py ~/tts_work/ar 5`(참고 음성은 기존 am·af neutral, `--refs` 안 씀). 400조각(남·여 각 200, 여자판 17문장) 중 받아쓰기 미달 21조각은 가장 나은 판. 서버 음성 목록에 10편 × 40줄 올라감. 폰에서 들어 보는 확인은 아직.
- **음성**: 녹음이 있으면 녹음, 없으면 기기 TTS(`speakL0` — 음성 목록 `https://auth.talkverse.uk/art/ar/audio/manifest?episode=l0_day<날>` 의 줄을 문장 글자 text 로 찾음, uk 12-02). 녹음은 uk 가 12-02 밤 음성 묶음에 넣음(200문장 + 여자판 16) — 올라온 뒤 실제로 녹음이 틀리는지는 아직 확인 못 함.
- `data/tts/audio_ar.json` 31줄(21편) 변경 = uk 가 11-29 에 돌린 끝 재생성 결과(서버 매니페스트와 31줄 모두 일치, `~/tts_work/ar/wav/qa.json` 11-29 13:55). 파일 시각이 12-02 인 것은 내 `git pull --autostash` 가 다시 써서 그럼. 12-02 커밋함.
- **그림**: 그리지 않음 — 사용자가 이 창에서 직접 말할 때까지.
- 새 빌드는 안 함(통합 앱은 uk). 기기 화면에서 눌러 보지는 않음(위젯 시험·분석만 통과).
- 참고: صوت·موسيقى 는 「제외 — 음향 자막」 후보(uk 공지). 문장에는 자연스러운 것만 둠(صوتك عالي · بحب الموسيقى دي).

## 2026-12-02 저녁 학습자 이름 알렉스·스텔라(uk 전달, 사용자 「전 언어 적용」)
- L0 「أنا اسمي كريم」 → 「أنا اسمي أليكس」(여자판 「ستيلا」, 여자판 17문장). 앱 기본 이름(프로필이 비었을 때 `{name}`) = أليكس/ستيلا(뜻 칸은 알렉스/스텔라). 이름 입력 예시 「Alex, Stella」. 음성 채움 `data/tts/voices.json` 여자 = ستيلا(옛 إيما). 새 회화 프롬프트에 「나라·출신 말하지 않음」. 옛 회화 대사(L1.json 「رجعت كوريا」 등)는 그대로(사용자 말이 있을 때).


## 2026-12-03 오후 앱 작업 세 갈래 — main 에 합침(c14b054, 분석 깨끗·테스트 102개 통과, **빌드는 아직**)
- **절벽 단어 새 표**: `tools/freq/build_cliff_app_ar.py` → `app/assets/data/cliff/words_ar.json`·`levels_ar.json`(L0 60·L1 218·L2 142·L3 272·L4 852, 제외 103개 = 이름 28·표준아랍어 꼴 27·조각 27·욕설 11·성적인 말 8·음향 자막 2). 뜻 빈 낱말은 `data/freq/cliff_gloss_ar.json`(102개, 그중 unsure 44 — 검수 안 받음), 제외는 `data/freq/cliff_excl_ar.json`. 화면은 `ScriptSync.load('cliff/words_ar.json')`, `core/cliff.dart` 끝값 60·278·420·692·1,544. 절벽 단어 화면은 배움 상태를 저장하지 않아 옮길 기록이 없었다. 옛 `freq/lang_ar_cliff.csv` 는 남김(단어 찾기 대체 자료·키보드 연습 낱말이 씀). `conv_words_ar.json`(회화 단어 101개)은 옛 「2,000위 밖」 기준 그대로.
- **달성률 탭·배지**: `lib/services/achievements.dart`·`lib/screens/achievement_screen.dart`, 「진행」 탭 → 「달성률」(전체 %·갈래 9개 막대·배지 20개·연속 일수), 배우기 맨 위 요약 띠. 기존 기록(L0·언어감각·회화 완주·글자 모양·문장·외운 단어)에서 계산, 문법 스텝·절벽 단어만 새 기록(`ar_ach_*`)이라 0 에서 시작. 절벽 단어 수는 새 표의 가르치는 낱말로 센다.
- **영상 칸·부록·홈 차례**: 언어감각 회차 위 서버 영상 칸(`…/art/video/ar/sense_L<n>.mp4`, 없으면 칸 없음 — 아랍어 영상은 아직 없음, `video_player` 추가), 급 이름을 원고 차례로, 정규과정 = 언어감각 → L0 문장 → 절벽 단어, 맨 아래 「부록」(키보드 연습 하나).
- **남은 것**: ① 빌드(안드로이드 Zealot 빌드 번호 60 이상 + iOS TestFlight) — M6 디스크 여유 9.7GB 라 미룸(기준 30GB). `video_player` 가 두 플랫폼에서 빌드되는지는 그때 확인 ② 서버 원고 올리기(`app/tools/script_publish.py --publish` — 절벽 단어 표·L0 문장이 새 대상, 올린 뒤 `script_rev.json` 커밋) ③ 기기에서 화면 확인(제외 낱말 표시, 달성률, 키보드 연습) ④ 영어·일본어·중국어 문구 검수 ⑤ 회화 앞 「새 단어」·「누적 단어 포함」(새 표가 들어왔으니 이제 가능) ⑥ 언어감각 원고의 「한국 사람이에요」 예문 바꾸기(음성도 다시).
- 무료 범위(uk 12-03 전 언어 공지, PAYWALL_SPEC §2): L0 전부·L1 절반·L2~L4 다섯 편씩 — 아랍어는 새 회화가 앱에 들어온 뒤 적용.
- 젬마: 아랍어는 16번째 차례. uk 의 「젬마 시작」을 받으면 `rm data/review/write/shadow_20261203/STOP` 뒤 `nohup python3 tools/shadow_para.py --watch &`(l1_07 부터), 다 받으면 uk 에 「젬마 끝」. 검토 기준은 uk NOTICES 12-03(젬마 문장이 본문, 버려지는 변형은 고쳐 살림, 줄마다 출처) — 확정본 `final/<id>.json`. 구간 낱말에 제외 표시가 생겼으니 커버률 도구(`shadow_coverage_ar.py`)의 분모에서 제외 낱말을 빼도록 고칠 것.
- Fable 사용 한도(12-08 09시 풀림)에 걸려 작업 에이전트는 Opus 로 돌렸다.

## 2026-12-03 학습 범위 끝을 1,544위로 고침(사용자가 이 창의 선택 질문에서 「1,544위」를 고름 — 아래 12-02 의 2,340 을 대신함)
- 모집단 = 정리한 표의 상위 1,544, 끊는 법은 그대로(베트남어 방식, L4 = L3 다음부터 끝까지). **끝 순위 43·60·278·420·692·1,544**. 1,545위부터 학습범위 밖(지우지 않음). 값 `data/freq/cliff_levels_ar.json`, 도구 `tools/freq/cliff_progress_ar.py`(POP).
- **L0A·L0B 는 L0 하나로 합침**(uk 전달, 사용자 12-03 「전체 세션 L0A L0B -> L0로 통합」): 단계는 L0(1~60위)·L1·L2·L3·L4. `cliff_levels_ar.json` 의 `ends` 첫 값 43 은 옛 경계로 남겨 두었을 뿐 표·화면에 쓰지 않는다(도구들이 `ends[1]` 부터 읽음). 아래 옛 기록의 L0A·L0B 는 그때 이름이다.
- 옛 회화 65편 분류: L1 7 · L2 6 · L3 1 · L4 51편. 학습 낱말: L0 60 · L1 216(제외 2) · L2 142 · L3 272 · L4 852.
- 새 회화까지 넣은 커버률(밑글 110편, 확정 6편): L1 89.4% · L2 88.7% · L3 75.0%(`tools/freq/shadow_coverage_ar.py` → `data/review/write/shadow_20261203/coverage.json`). 목표 95%에 모자란 낱말은 구간 낱말에 「제외」 표시(욕설·표준어 꼴·조각)를 한 뒤 보충 편으로 채운다.
- 편별 주문 `tools/prompts/ep/*.md` 의 「넣을 낱말」은 새 구간으로 다시 냈다. **밑글 110편은 옛 구간(48·67·331·524·919)의 주문으로 쓴 것**이라 주문과 밑글의 낱말이 편마다 다를 수 있다 — 검토 때는 「밑글에 실제로 들어 있는 구간 낱말」을 지키는 것을 기준으로 한다.
- 사용자 결정(같은 질문, 12-03): 단계 이름 L0~L4·새 구간 표는 **범위 확정 뒤 한꺼번에** 앱에 넣는다(이제 할 일) · 무료 범위(L0 전부·L1 절반·L2~L4 다섯 편씩)는 **새 회화가 앱에 들어온 뒤** · L0 과정은 **지금 틀(하루 20문장 × 10일) 유지** · 넣을 메뉴 = **달성률 탭·배지, 언어감각 영상 칸, 부록**(OPI·OPIc 는 넣지 않음) · **iOS 도 함께 빌드** · 책 이름이 남은 커밋은 기록에서 지움(강제 푸시함, 12-03 커밋 번호가 모두 바뀜).

## 2026-12-02 절벽구간 확정 — 학습 범위 1~2,340위(사용자 「2,340에서 끊자 그 이후는 학습범위 제외로 둬」)
- 모집단 = 정리한 표(9,625 레마)의 상위 2,340, 끊는 법 = 베트남어 방식(L0A·L0B 55·60%, L1 나머지 55%, L2·L3 나머지 30·60%), **L4 = L3 다음부터 2,340위까지**(vi 의 「+1,200개」 대신 사용자가 정한 끝). 끝 순위 **48·67·331·524·919·2,340**. 2,341위부터 「학습범위 밖」(지우지 않음).
- 이 구간으로 옛 회화 65편 분류(vi 기준): L1 11 · L2 4 · L3 1 · L4 49편. 낱말 목표: L0 65/62 · L1 105/251 · L2 23/183 · L3 20/375. 값 `data/freq/cliff_levels_ar.json`.
- **앱은 아직 안 바꿈**: 절벽 단어 화면·단원·기록 키(`lang_ar_cliff.csv` 68·101·216·512, 이름 섞인 옛 표)는 uk 가 전 언어 적용 공지를 할 때 새 표로 다시 만든다. 다음 일 = 새 회화(L1 40·L2 30·L3 40, Grok 풀리면) → 리뷰 페이지.

## 2026-12-02 저녁 진행률 페이지 새 주소 + 「새 회화 리뷰 진행」 구역(uk 전달, 사용자 「리뷰진행률도 올려 링크도」)
- 세션 계정이 바뀌어(jhaha) 옛 주소(5saA5saN…, lab)는 못 고침 → **새 주소 https://claude.ai/artifact/Bi5UGh9fyhDoZynxwJuakX** (slug 56b7a2d2-09a6-4c14-83db-d4e5432a59b0). 다시 올릴 때 이 slug 로.
- 새 구역: L1·L2·L3 쓴 편/목표(0/40·0/30·0/40), 리뷰 마친 편, 앱에 넣은 편 + L0 줄(리뷰 없이 게시). **리뷰 페이지 없음 — 초안 0편**(Grok 쓰기 대기). 새 회화가 생기면 리뷰 페이지(편마다 판정·메모, db 저장)를 만들고 `cliff_progress_ar.py` 맨 위 REVIEW·DRAFT·REVIEWED·INAPP 를 채운다.

## 2026-12-02 「아랍어 절벽구간과 진행률」 — 베트남어 페이지와 같은 형식(uk 전달, 사용자 「베트남어와 똑같은 형식으로」)
- 같은 주소 https://claude.ai/artifact/5saA5saNNvk8KVMh5Wu3hB (제목도 바뀜). 차례: ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·구간별 특징·끊는 법·**고를 안 표** ④ 그래프 3개(가로 3,000낱말) ⑤ 낱말 목록(제외·학습범위 밖). 회화별 커버율은 없음.
- **구간은 사용자 확정 전.** ①②는 임시 안 = 상위 3,000 · 베트남어 방식: 끝 순위 50·71·362·588·1,059·2,259. 이 안으로 옛 회화 65편 임시 분류 = L1 13 · L2 1 · L3 5 · L4 46편(베트남어 기준: 낱말 90% 이상 알고 레벨 밖 낱말 4종류 이하, L2 3·L3 4종류 이상). 값·분류 `data/freq/cliff_levels_ar.json`.
- 낱말 목표(임시 안): L0 69/66(문장으로 다 만남) · L1 105/276 · L2 21/215 · L3 33/447. 제외는 صوت·موسيقى(음향 자막) 둘뿐 — 12세 기준 제외는 아직 안 고름. 학습 범위 안 뜻풀이 없는 낱말이 많음(L4 구간 대부분).
- 만들기: `python3 tools/freq/cliff_progress_ar.py <작업폴더>`(맨 위 POP·HOW 만 바꾸면 다른 안). 작업폴더에 `dlg_lem.json`(dialogue_lemmas_ar.py)·`drop.json`(lemma_table_ar.py) 필요. 스타일 `tools/freq/cliff_progress.css`(베트남어 사본에서 옮김). 옛 `cliff_levels_page_ar.py` 는 지움.

## 2026-12-01 절벽구간 분석 아티팩트(uk 전달, 사용자 「다른 세션도 아티팩트 만들어 놓으라고」) — 분석만, 앱 구간·키는 안 바꿈
- 아티팩트 https://claude.ai/artifact/5saA5saNNvk8KVMh5Wu3hB (lab 계정, 비공개). **끝 순위 57·82·455·1,544·2,008·2,764**(L0A·L0B·L1·L2·L3·L4), 전체 누적 54.9/59.9/81.9/92.8/94.6/96.4%. 값 `data/freq/cliff_levels_ar.json`.
- 첫 판(67·100·622·2,340·3,204·4,765)은 틀림: 옛 표 `lemma_eg.tsv`(18,278)에 사람 이름·사전에 없는 형태가 낱말로 들어 있었다(uk 지적, 사용자 「레마기준이 아니네」). 새 표 `~/corpus_work/ar_eg/lemma_eg_clean.tsv`(9,625 레마) = 사전에 없는 형태 3.26%(7,931종)·이름 1.91%(1,031종)·약어·숫자 0.1% 를 빼고, 표기 변형(أيوة/أيوه, ٱ/ا, علشان 등)을 묶음. 규칙 `tools/freq/rules.py`.
- 회화 65편 600줄(같은 규칙, 이름·웃음소리 78개 뺌): 아는 낱말 누적 48.8/55.4/85.4/94.8/96.1/97.7%, 통째로 읽히는 줄 4.2/8.0/48.8/78.2/83.2/90.3%, 회화에 나온 구간 낱말 96/84/48/12/5/3%.
- **12-02 모집단·끊는 법 비교를 아티팩트에 넣음(uk 전달 — 사용자가 골라야 함, 아직 미정)**. 끝 순위(L0A·L0B·L1·L2·L3·L4) — A = 나머지의 60·70·80%, B = vi 방식(나머지의 30·60% + 1,200개):
  전체 9,625: A 57·82·455·1,544·2,008·2,764 / B 57·82·455·798·1,544·2,744 · 상위 5,000: A 54·78·415·1,325·1,679·2,207 / B 54·78·415·707·1,325·2,525 · 상위 3,000: A 50·71·362·1,059·1,316·1,659 / B 50·71·362·588·1,059·2,259 · 상위 2,000: A 46·64·310·830·1,011·1,247 / B 46·64·310·482·830·2,000. 기울기 그래프도 넣음.
- 레벨의 뜻(NOTICES 12-02): L0 많이 쓰는 문장 · L1 짧은 채팅 8줄 · L2 연애 위주 긴 채팅 · L3 장면 회화 · L4 다섯 주제. **구간이 정해지면** 옛 회화 65편 분류 → 진행률 아티팩트(본보기 `~/talkverse/vi/tools/review/progress_vi.py`). 새 회화 Grok 쓰기·앱 화면 바꾸기는 대기.
- **12-02 아티팩트는 언어마다 한 개**(uk 전달, 사용자 「아티팩트 한개로 진행」): 진행률 아티팩트를 따로 만들지 않는다. 같은 주소(위)를 「아랍어 절벽구간과 진행률」로 쓰고, 구간이 사용자 확정되면 페이지 앞쪽에 ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표를 더한다(차례: ①·② → ③ 절벽구간 표·끊는 법 → ④ 그래프 → ⑤ 낱말 목록). **회화별(편마다) 커버율은 넣지 않는다**(사용자 12-02 「삭제」). 확정 전인 지금은 「고를 안」 표(모집단·끊는 법 비교)가 들어 있음.
- **앱의 절벽 단어표(`lang_ar_cliff.csv`, 68·101·216·512)는 옛 표 기준 그대로** — 이름이 섞인 순위다. 전 언어 적용 공지가 오면 새 표로 다시 만들어야 함(단어 그림·기록 키 영향, 사용자 확인 필요).
- 다시 만들기: (분석 캐시 ana.json 은 `probe2` 단계 — 없으면 freq_eg.tsv 를 낱말별로 다시 분석) `python3 tools/freq/lemma_table_ar.py <작업폴더> <out.tsv>` → `~/corpus_work/ar_eg/.venv/bin/python tools/freq/dialogue_lemmas_ar.py <작업폴더>/dlg_lem.json` → `python3 tools/freq/cliff_levels_page_ar.py <작업폴더>` → 같은 주소로 다시 게시.

## 2026-12-01 절벽구간 이름 L0A·L0B·L1·L2·L3 + VI_STANDARD §2·§3·§4(uk 전달, 사용자 12-01)
- §1: 화면 글자만(`lib/core/cliff.dart` `kCliffNames`·`cliffLabel`), 내부 키 R1~R5 그대로. 회화 단계 화면은 R/L 번호 없이 이름(글자·소리 등)이라 바꾼 것 없음(결제 화면의 「(R2~R5)」만 뺌). 회화 편 옮기기·L4 까지 줄이기는 사용자 확정 뒤.
- §2: 언어감각 급 이름 S1~S10(`SenseCourse.label`). §3: 무료 S5(앱 기본값·`curriculum_ar.json` rev 4, 서버 rev 3 도 5급). 결제 화면 「언어감각 S6부터」.
- §4: 열람 기록(`lib/usage_log.dart`=공용 v2, `lib/services/usage.dart`, 내 정보 열람률, 결제 화면 한 줄). 화면 목록 `app/tool/usage_catalog.json` 86개(무료 41·유료 45) — `python3 app/tools/usage_catalog_ar.py` 로 다시 냄, 서버 올리기는 uk.
- §5 해당: 음성 미달은 가장 나은 판(닫힘). §6: 맞춤 회화 메뉴 꺼져 있어 해당 없음(`kCustomScriptLive`).
- 새 빌드 안 함(통합 앱은 uk). 메뉴 지도(NOTICES 11-30)는 아직 uk 에 안 보냄.

## 2026-11-29 임시 파일 정리(uk 전달, NOTICES 11-29)
- 지운 것: `app/ios/Pods`(204KB)·`.wrangler/`·`app/.wrangler/`·`__pycache__` — 합 약 0.2MB(build·.dart_tool·android/.gradle 는 이미 없음). `~/tts_work/ar` 는 그대로(11-29 uk 가 끝 재생성 실행, 미달은 가장 나은 판 사용 = 사용자 결정 → 위 「참고 29·불합격 36 다시 만들기」는 닫힘).
- (12-01 끝냄) `~/talkverse/VI_STANDARD.md` 항목(L 표기·언어감각 S1~S10·무료 S5·열람 기록·결제 문구)과 NOTICES 11-29 「단계 이름 L」 을 이 앱 화면에 맞추기.

## 2026-11-28 세션 닫음(uk: 사용자 지시 — 베트남어·일본어만 남김) — 다시 열면 `~/talkverse/CHANGES.md` 먼저
- **하던 일**: 회화 음성. 65편 1204줄 서버에 있음(앱이 녹음 재생). 11-24 밤 3회째 재생성본 채점으로 불합격 61→36(cb5f2e9).
- **다음 할 일(3090 차례를 uk 가 줄 때만, idle 확인 `tools/tts/pc_idle.py` — 시간 제한 없음)**: 잡음 미달 참고 음성 29 + 불합격 조각 36 다시 만들기 —
  `TTS_TRIES=6 ~/.venvs/tts_zh/bin/python tools/tts/run_all.py ~/tts_work/ar 3 --refs --redo`(97e029a, **아직 실제로 돌려 보지 않음**). tries 를 0 으로 돌리지 말 것.
  끝나도 불합격이면 그 줄을 서버 목록에서 빼면 앱이 TTS 로 읽음(사용자/uk 결정).
- **돌고 있는 백그라운드 작업**: 없음(음성·그림·빌드·Grok·크롬·루프 모두 꺼짐 확인).
- **멈춤 지시(uk 전달, 사용자가 풀 때까지)**: Grok 전부 중지(11-26) · Gemini 는 베트남어만(11-25) · 단어 작업은 베트남어만(11-25) · 65편 밖 회화 그림 중지(11-25). 「데이팅앱」 글자는 ar 에 없음(11-25 확인).
- **커밋 안 한 변경**: `app/CLAUDE_UPDATES.md`·`app/analysis_options.yaml`·android/ios/linux/macos 등 — 줄바꿈(CRLF)·플러터 생성 잡음, 커밋 금지 규칙 대상. Podfile·swiftpm 도 그대로.
- **지울 후보**: `~/tts_work/ar`(156MB, 재생성 끝난 뒤 — 지금은 재생성에 필요), `.wrangler/`·`app/.wrangler/`(wrangler 임시).
- **사용자에게 물을 것**: (예전부터) 시작 때 구매 복원 조회 여부 · 잠긴 편 대사를 문장 카드에 보일지 · 끝까지 불합격인 음성 줄 처리(TTS 로 돌릴지).

## 2026-11-23 이용권 실제 기능(PAYWALL_SPEC, 사용자 「1 2 모두 진행」) — 11ed3d9
- 무료 = 커리큘럼 1단계 · 회화 R0/R1(무료 단계 편) · 문법 1~2스텝 · 언어감각 1급. 나머지는 **자물쇠 표시 → 결제 화면**(숨기지 않음). 판정 `Access`(`lib/data/entitlement.dart`), 값은 커리큘럼 JSON rev 2 의 단계 `free`·최상위 `freeSteps`·`freeSenseLevels`(묶음 `assets/curriculum_ar.json` rev 2, 서버 rev 2 받기 확인).
- 결제 화면: 스토어 가격만(원화·할인 코드 삭제), 혜택 줄 = 유료 범위, 상품 못 받으면 「다시 시도」·닫기(12초 상한), 약관·개인정보 링크·복원. 저장 `ar_entitlement_v1`(옛 `iap_owned2` 읽음) + 종합은 `all_entitlement_v1`.
- **시작 때 복원 조회는 넣지 않음**: iOS 에서 앱을 켤 때마다 Apple ID 암호 창이 뜰 수 있어서(심사자 첫 화면). 스토어가 미완료 거래를 스트림으로 보내 주는 것 + 「이전 구매 복원」 단추로 처리. 필요하면 uk 와 정할 것.
- 문장 카드·말하기 연습 등은 모든 편 문장을 쓰므로 유료 편 문장이 거기선 보임(잠금 범위 밖 — 사양에 없음).
- 시험 `app/test/paywall_access_test.dart`. analyze 0·시험 57.

## 2026-11-23 심사 점검 수정(uk 「심사막을 부분 다 수정」) — 26a685f
- (이용권 입구 숨김 A 는 PAYWALL_SPEC 로 취소·되돌림) · 로그인 「이메일로 로그인」(괄호 뺌)·서버에 없는 제공자 버튼 숨김 · 결제 안내 iOS=App Store / Android=Google Play 따로, 해지 안내 이름 Talkverse · r4_love_b1 9번 ko 「错过한 거야」 → 「놓친 거야」(앱 에셋 + data/review 원본).
- F(작업 기록 칸 AI 이름): ar 회화·문법 JSON 에 없음(검사함).
- 서버 원고 rev 3 올림(사용자 「DB업로드 언제나 허용승인」 뒤, c7821ca) — r4_love_b1 고침 + 문법 2파일. **이후 DB·서버 원고 올리기는 묻지 않고 진행.**

## 2026-11-23 커리큘럼 §12(사용자 「커리큘럼 내용도 모두 DB에서 · 5단계」, uk 전달) — 1e2e7fc
- 단계 1~5 = `app/assets/curriculum_ar.json`(uk 의 `~/talkverse/curriculum/ar.json` 복사, rev 1, 65편 id 전부 앱 편과 맞음) → 시작 때 `https://talkverse.uk/api/curriculum/ar` rev 가 더 높으면 기기에 받아 바로 바꿈(Worker 배포 전엔 404 → 묶음 그대로). 편 0개 단계 숨김, 앱에 없는 id 건너뜀, JSON 실패면 회화 레벨 기본 대응(R0+R1→1 … R5→5). 저장 칸 level = 단계 '1'~'5'(옛 R 값은 읽을 때 바꿈). 코스·시험·복습은 그대로. **pick·pass·daily·title·desc 도 JSON 에서**(§12 덧붙임, 없으면 3·5·10 / 80 / 1·2·3 — 통과 점수는 시험 판정과 화면 문구 둘 다). ar 은 prep(JLPT/HSK) 없음.
- 코드 `CurriculumPlan`·`CurStage`(`curriculum_service.dart`), 시험 `app/test/curriculum_plan_test.dart`. analyze 0·시험 52 통과.

## 2026-11-23 저녁 회화 음성 준비(uk: 「pt 다음이 ar, pt 의 「GPU 끝」= 「ar 지금 시작」」)
- 도구 `tools/tts/`(포르투갈어앱 판을 옮김): `make_plan.py`(편 감정 열 → `data/tts/plan/`, 배역은 화자 이름·성별로 자동 — `data/tts/voices.json` cast_rules) · `check_plan.py`(65편 문제 0) · `make_jobs.py`(language Arabic, PC `out/ar/`·`out/ref_ar/`) · `qa.py`(whisper ar, 아랍 글자만 견줌·أإآ→ا ى→ي ة→ه, **0.85**, 내용 해시 대신 대사·mtime 으로 옛 점수 버림 — pt 판 그대로) · `pack.py`(R2 `audio/ar/`, D1 `audio_lines` lang 'ar', `data/tts/audio_ar.json`) · `run_all.py` · `check_refs.py` · `pc_idle.py`(job.log·moss_jobs.json 몇 초 전 + 작업 상태) · `start_ar.sh`.
- 규모: 65편 · 602턴(남/여 같은 턴 269) · 조각 958 · 참고 음성 120(목소리 11 × 감정). 이름 `{name}` = 남 أليكس / 여 إيما, 숫자 ١٢·١٤ 는 소리만 اتناشر·أربعتاشر(voices.json say).
- 시작: pt 의 「GPU 끝」(또는 uk 「ar 지금 시작」)을 받으면 `screen -dmS ar-tts zsh tools/tts/start_ar.sh` — PC 작업 파일 5분 넘게 그대로 + 작업 스케줄러 Ready 일 때 스스로 시작(참고 음성 → 3편 묶음). 로그 `~/tts_work/ar/run.log`, 끼어들기 `touch ~/tts_work/ar/PAUSE`, 다시 실행하면 이어감. 끝나면 「GPU 끝」을 uk·it 에.
- **낮에도 돌림(uk 11-23 19:1x 사용자 원문 「지금돌려 가능하면」)**: 시간과 상관없이 신호 + PC 5분 그대로면 시작(`--night` 안 씀, ar 은 01:00 고정 실행기 없음). 문법 세션 「비워 주세요」 때만 `touch ~/tts_work/ar/PAUSE`(묶음 경계 멈춤). 순서 pt → ar → it → en → tr → fr → ru → fa → id → de.
- **11-24 03:24 완료**: 65편·1204줄·46분 R2·D1 올림(서버 매니페스트 1204). 조각 958 중 61 은 3회 뒤 0.85 미달 → 가장 나은 판(`~/tts_work/ar/wav/qa.json` ok=false). 참고 음성 재생성(VoxCPM)은 23:25 모델 올린 뒤 멈춤 → 작업 멈추고 건너뜀(uk 지시). qa 길이 검사는 끝 무음을 뺌(30efabb). 「GPU 끝」 uk·it-52 에 보냄.
- **11-24 정정**: `run_all.py` 가 3회째 재생성본(t3)을 검사·반영하지 않고 pack 했다(uk 가 찾음). 위 「61 은 3회 뒤 미달·가장 나은 판」은 2회까지의 점수다. 반영 안 된 t3 = **61조각(42편)**, M6 `wav/retake/<편>/*.t3.wav` 에 그대로 있음(지우지 말 것). 코드는 고침. **다시 채점은 uk 가 차례를 줄 때**: 42편 qa.py(--jobs 없이) → 바뀐 편만 pack `--upload` → 남은 불합격만 재생성 대상. **tries 를 0 으로 돌리지 말 것**(PC moss_batch.py 32행·vox_batch.py 10행이 있는 파일을 건너뜀 → 옛 파일이 다시 옴). 재생성은 `TTS_TRIES=6 <venv>/bin/python tools/tts/run_all.py ~/tts_work/ar 3 --refs --redo`(3090 차례·idle 확인 뒤): 미달 참고 음성은 PC 에서 지우고 다시, 조각은 t4~t6 새 seed. 채점만 할 때(--jobs 없음)는 tries 를 쓰지 않음. 아직 실제로 돌려 보지 않음.
- **11-24 밤 3회째 61조각 채점 끝**: 나아진 조각 29(25 합격·4 는 나아졌지만 미달) → 25편 다시 올림, 나빠진 것 0. **불합격 36 = 끝 재생성 묶음 새 수**(+참고 음성 29). 대사 한글 지문 0.
- 남은 것(3090 차례가 다시 올 때): 잡음 미달 참고 음성 29 다시 만들기 · 불합격 36 조각 다시 듣기/재생성(불합격은 서버 목록에서 빼면 앱이 TTS) · `~/tts_work/ar`(203MB, wav·참고 음성 — 지울 후보: 재생성 끝난 뒤).
- 위험: MOSS·VoxCPM 의 이집트 아랍어 품질은 미확인 — 첫 묶음 qa 나쁨 비율을 보고 너무 높으면 멈추고 uk 에.

## 3090 「비었다」 판정(uk 11-23 07시)
- nvidia-smi 사용량만 보고 판단하지 말 것(묶음마다 모델을 올렸다 내리는 실행기는 몇 초씩 576MiB 로 비어 보임). **① 앞 세션 「GPU 끝」 또는 uk 「ar 지금 시작」 + ② PC `D:\tts_test\job\job.log`·`moss_jobs.json` 수정 시각이 5분 넘게 멈춤 — 둘 다일 때만.** 실행기의 「8GB 아래면 시작」 조건은 uk 시작 신호 뒤에만.

## 음성 만들 때 주의(uk 11-23, 한국어앱 버그)
- 받아쓰기 검사 캐시는 파일 이름이 아니라 **파일 내용 해시**로 기억할 것 — 이름으로 기억하면 다시 만든 불합격 조각에 옛 합격 점수가 남아 그대로 올라감(ko 603조각 중 268). 참고 `~/talkverse/ko` c6433c4 · `tools/tts/retake.py`(나쁜 조각만 최대 3회 다시). 불합격은 서버 목록에서 빼면 앱이 TTS 로 읽음.

## M6 iOS 빌드 규칙(uk 11-23, 디스크 꽉 참 뒤)
- **11-23 오후부터 단독 iOS(TestFlight) 빌드 멈춤** — 출시는 통합 앱 하나(uk 가 1.0.0+15 로 묶어 올림). 단독 앱은 Android CI·Zealot 만.
- 시작 전 `df -h /System/Volumes/Data` 10GB 넘는지 + `pgrep -x xcodebuild`(**`pgrep -f` 금지** — 기다리는 셸 자신에 걸림; flutter 쪽은 `ps -axo comm=,args= | awk '$1 ~ /dart$/ && /build ipa/'`) 로 다른 빌드 없는지 확인(한 번에 한 세션). 올리기 끝나면 그 자리에서 `app/build` 삭제. 여유 10GB 아래면 uk 에 한 줄.

## 2026-11-23 문법 스텝 서버 받기(사용자 「스텝 15까지·내용 없으면 안 나타나게·DB 업데이트로 늘거나 줄게」, uk·문법 세션 전달) — 4e73bd9
- 문법 강의 = `grammar/lessonN.json` 파일들(N 제한 없음), 언어감각 = `grammar/sense_course.json` 의 levels. **개수·제목·순서는 데이터 그대로**, 코드에 안 박음.
- 목록 = 앱 안 파일 + 서버에서 받은 새 파일 − 서버 목록에서 뺀 파일. 각 파일은 서버 판이 있으면 그것(`ScriptSync.tryLoad`). 내용(패턴·문장) 없는 스텝·회차는 숨김(「준비 중」 칸 없음). 서버 못 받으면 묶음 목록.
- 올리기 도구 `app/tools/script_publish.py` 대상에 문법 파일 추가. **아직 안 올림**(운영 쓰기 — 사용자 승인 뒤 `python3 tools/script_publish.py --publish` → 서버 rev 3, `script_rev.json` 커밋). 올리기 전에는 기준표에 문법 파일이 없어 옛 빌드에서 「서버 목록에서 빼서 숨기기」가 안 먹음(새 스텝 추가·내용 덮기는 됨).
- 지금 내용 있는 스텝: 문법 강의 1 · 언어감각 10. 시험 `app/test/grammar_steps_test.dart`(서버 없음 = 묶음 · 서버에만 있는 스텝 나타남·덮어쓰기 · 서버 목록에서 빠지면 숨김 · 빈 스텝 숨김). analyze 0·시험 49 통과.

## 2026-11-22 23시 언어감각 익히기 10급(사용자 「언어감각 10급은 클로드로만 진행」, uk 전달) — 052e30b
- 배우기 맨 위 「정규과정 → 언어감각 익히기」. 급마다 외울 대화 10줄(`memorize`, 문장마다 who·ar·rd·ko) + 참고 1회(`ref`). 전체 100줄 + 참고 40문장, **Claude 글**(Grok 안 거침).
- 급: L1 소유 붙이기 -i·-ak·-ik · L2 b- 현재형 · L3 과거 끝소리 · L4 남자에게·여자에게 · L5 ma…sh·mish · L6 ha-·عايز · L7 목적어 붙이기 · L8 명령형·ممكن · L9 عشان·عمري ما·لسه · L10 فاكر إن·لو·يمكن.
- 원고 = `tools/sense_course_ar.py`(고칠 때 여기서 → `--write`). 검사: 10줄·양쪽 번호 같음·**아랍어는 낱말 통째로 색칠**(낱말 중간을 끊으면 글자 잇기가 깨짐)·독음 있음. 12+ 점검: 일상 장면만(술·폭력·성적 내용 없음).
- 화면 `app/lib/screens/sense_course_screen.dart`(헝가리어앱 판을 옮김, 아랍어 줄 RTL). **영상 칸·video_player 는 넣지 않음**(영상 없음 + 심사 전날 플러그인 추가 위험) — 영상이 생기면 hu 판의 `LessonVideo` 와 플러그인을 들이면 됨. 마친 회차 Prefs `sense_course_done`.
- 시험 `app/test/sense_course_test.dart`(원고 형식·색·390/300 폭). analyze 0·시험 45 통과. 서버 원고(rev)에는 아직 안 올림(앱 에셋에 들어 있음).

## 2026-11-22 65편 통과 처리(사용자 「사용자 리뷰 - 그냥 진행」, uk 전달) — 서버 rev 2·장면 컷 10장 올림
- 65편 JSON 에 `approved`(2026-11-22) → `sync_dialogues.py` 로 앱 에셋 65편 → add_lemmas(내용어 1670, 단어장 68%, 없는 레마 174 → `data/review/write/missing_lemmas.csv`) → build_cliff_words(회화 단어 갱신).
- 턴 잠금 경고 2건(다시 쓴 편에서 옛 줄이 다른 번호에 나옴): r0_friends_a1 「أهلا! اسمك إيه؟」 2→1, 「أهلا」 1→9 · r1_love_a1 「متشكر. كده صح؟」 5→4, 「غلط. من الأول.」 4→10. 대사·순서는 그대로, 번호만(앱 새 편 화면은 배열 순서로 보임; num 정렬 화면 episode_screen 은 옛 L1 DB). 경고 0.
- r2_love_c1 턴 11 قولي(남성 학습자에게 여성 명령형): 세션 판단으로 Grok 원문 그대로 둠(대사 고치기는 권한 정책이 막음 + 「Grok 이 쓴 그대로」 규칙). 고치려면 ar 을 قول, rd 를 「울」로(ar_f 는 قولي).
- **서버 올림(11-22 사용자 「둘 다 올려」)**: script_publish → 서버 rev 2(65편, index.json 확인), 장면 컷 `scene_upload_ar.py` → R2·D1 10행.
- 그다음: 장면 컷 10장(uk Grok 순서) · 음성(01~07시).
- **장면 컷 10장 받음(11-22 16시, ru 「Grok 끝」 뒤)**: `tools/grok_scene_ar.py`(ru 도구 복사, 4편씩 한 방, 시트 chars_ar_v2 + 톤 ref/clay_389_tomodachi.png 첨부, 빠른, 3분 상한) → 원본 `~/talkverse/ar-art/scene/ar/<편>/cut1.jpg`(공개 repo 밖). 고른 10편(세션 판단, 레벨마다·장소 안 겹치게): r0_friends_a1·r0_life_a1·r0_travel_a2·r1_love_a2·r1_life_a3·r1_survival_a3·r2_love_c1·r3_friends_b1·r4_travel_b1·r5_friends_b1. 10장 눈으로 확인(글자 없음, 시트대로). 방 https://grok.com/c/eb2f6ae9-f315-414d-b308-596758e93e96. 크롬 9248·터널 닫음, uk·hi 에 「Grok 끝」. **올리기 = `/usr/bin/python3 tools/scene_upload_ar.py`(R2 scene/ar + D1 art_scenes lang=ar, 운영 쓰기 → 사용자 승인 뒤).** 앱은 컷이 하나면 모든 턴에 cut1(ArtService.sceneCut).
- **11-22 19시 사용자(uk 전달)**: 「pc 작업은 잠시멈춤」 → 풀렸다는 전달 전에는 PC 작업(음성·Grok 포함) 시작 안 함. 「전체 심사」 → 통합 앱 심사 빌드(11-23)에 ar 포함, 작업 폴더를 늘 빌드되는 상태로(11-22 analyze 0건). uk 에 알린 점: 회화 음성은 기기 TTS, 문장 카드·말하기는 옛 L1.
- **11-22 18:33 「PC재가동」(uk 전달)**: PC 멈춤 풀림. ar 음성은 그대로 11-26 새벽 pt 65편(01:00~) 「GPU 끝」 뒤. 시작 직전 3090 빈 메모리 확인(부팅 때 :8002 vLLM 이 22.9GB 를 쥘 수 있음 — 남의 프로세스는 끄지 않고, 모자라면 uk 에 한 줄). vox_jobs.json·moss_jobs.json 은 공용 — 앞 세션 「GPU 끝」 뒤에만 덮어씀.
- **3090 우선순위(사용자 11-22 18:41 「3090 짐프리 - 문법 - 사운드 순이야」, uk 전달)**: Gym-free → 문법 영상 → 음성. 겹치면 음성 줄이 밀림. 시작 직전 3090 사용 중 8GB 넘으면 시작하지 않음. :8002 vLLM 은 내려짐(재부팅하면 다시 뜸).
- **11-22 19:5x(uk 전달)**: 상태가 바뀌면 `~/bin/tv-progress ar <stop|wait|user|run|done> "<멈춘 것>" "<이유>" "<필요한 것>" ["<보고>"]` 로 체크리스트 페이지(talkverse.uk/talkverse/review/release/) 갱신(지금 wait 올림). 3090 순서 「한자 → 짐프리 → 문법 → 음성」, 음성은 낮에도 넘김(문법 창에서 사용자 확정이라고 전달됨 — 전역 CLAUDE.md 「TTS 01~07시」와 다름) → uk 「지금 시작」 받으면 시작, 앞 순서가 달라면 묶음 경계에서 멈추고 비움. 회화 소리는 녹음 우선·없으면 TTS(9805e25, `lib/services/dialogue_audio.dart`).
- **순서 확정(uk 11-22)**: ① 장면 컷 — 그림 줄 ru → ar → hi → kk → my → pt. **러시아어앱의 「Grok 끝」= 「ar 시작」**(uk 기다리지 않음, 빠른, 크롬 하나·켜기 전 부하/스왑). 끝나면 크롬 끄고 터널 닫고 「Grok 끝」을 uk·힌디어앱에 같이. 한도 경고 → 멈추고 uk 에. ② 음성 약 700조각(2~2.5시간) — **11-26 새벽, 포르투갈어(00:01~, 4시간 30분) 「GPU 끝」 받고 3090 빈 것 확인 뒤 시작**, 06:30 이후 새 묶음 금지·06:55 까지 비움, 못 끝내면 11-27 이어서, 끝나면 「GPU 끝」을 uk 에. 참고 음성(2060)은 미리 만들어도 됨.

## 2026-11-19 새벽 Grok 회화 65편 받음(리뷰 대기)
- uk 「ar 시작」(11-19 02:3x) → PC 9248 빠른 모드, 방 4개(R0 12 · R1 18 · R2 14 · R3~R5 21), TIMEOUT·한도 0. 사용자 결정 「Grok으로 다시 써」로 나간 7편도 새로 씀(초안 끝 「다시 쓰기 7편」). uk 에 「Grok 끝」 알림.
- 원문 `data/review/grok/write/<id>.md` → `data/review/write/grok_20261118/<id>.json`(65편 602턴). 변환기가 고치는 것: 독음 프랑코 3(ع)→모음, 목록 밖 감정 → 가까운 것(confused→flustered 등), 채팅 화자 이름(نور@)→기호, segs 를 이으면 ar 와 똑같게. 검사(화자·라틴·금지낱말·숫자·rd_f·segs·감정) 0건.
- 남은 경고: 감정 수 ≠ 문장 수인 줄은 첫 감정만(review.warn). 다시 쓴 편 턴 수: r1_life_a1 10(전 8)·r1_love_a1 9(8)·r4_love_b1 15(14)·r5_friends_b1 15(14) — 늘어난 번호는 새 번호라 잠금 규칙 안. r2_love_c1 턴 11 에서 남성 학습자에게 قولي(여성 명령형) — 리뷰 때 사용자 판단.
- 리뷰 Artifact(이번 판) https://claude.ai/artifact/6YctG1ZYGj1YGT4DrAXYuX (db `reviews`). 통과하면 편 JSON 에 approved → `cd app && python3 tools/sync_dialogues.py ../data/review/write/grok_20261118/*.json` → add_lemmas·build_cliff_words → `python3 tools/script_publish.py --publish` → script_rev.json 커밋 → uk 에 rev·커밋 알림.

## 지금 상태 (2026-11-09)

| 항목 | 상태 |
|---|---|
| 리포 | `talkverselab/talkverse-ar`(공개) `main`, 마지막 커밋 `aa95f7f` |
| Android | CI 빌드 **19**(`aa95f7f`, 서명 확인, 회화 7편 연결) → Zealot 「아랍어유니버스」 https://apps.talkverse.uk/yCwOQ/435 , PC `D:\OneDrive\app project\talkverse-ar\talkverse-ar-latest.apk` |
| iOS | TestFlight **2611092320**(`aa95f7f`, Android 19 와 같은 변경). IPA 백업 PC `D:\OneDrive\app project\arabic_universe\ios\` |
| 서명 | `android/app/signing-key.jks` SHA-1 `9C:C4:…:47:6B`(PC `D:\keys\talkverse-ar\`, Doppler `SIGNKEY_*`). 새로 만들지 말 것 |
| 로그인·결제 | Talkverse ID(client `ar`, 통합 앱 안에서는 `talkverse`) · 상품 `lang_ar_1m·3m·1y·life`·`all_1y`·`all_life`(가격 `~/talkverse/PRICING.md`, 정가 취소선·30%), 옛 `lang_ar`·`com.talkverse.arabicUniverse.lifetime` 은 복원 때 `lang_ar_life`. **잠근 콘텐츠 없음**(무료/유료 구간은 사용자 결정). 스토어 등록은 사용자 — `app/docs/STORE_PRODUCTS.md` |
| 통합 앱 | 패키지 `arabic_universe`(`lib/embed.dart` embedInit/embedApp, `core/embed_env.dart` 에셋 `packages/arabic_universe/`, `core/prefs.dart` 저장 이름 `ar_` 접두 — 단독 앱은 첫 실행 때 옛 키·DB(`arabic_universe.sqlite` → `ar_arabic_universe`)를 한 번 옮김), 콜백 `talkverse.ar://auth`. 통합 앱 쪽 연결은 uk 몫(2026-11-09 알림 보냄) |

## 2026-11-18 iOS 심사 준비(통합 앱) — 일본어앱 수준 맞추기
- 지시(일본어앱 전달 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md`): 회화 원고 서버 받기 + 회화 30%(급마다) + 단어 그림은 공용 DB + 장면 컷 10장이면 심사 준비 끝.
- **원고 서버 받기 완료**(`cfc5bf6`): `lib/services/script_sync.dart`(켤 때마다 `embedInit` 에서 15초까지), 회화 읽기 = `ScriptSync.load`, 기준표 `assets/data/script_rev.json`. 서버 R2 `script/ar/` rev 1(index + 7편, `https://auth.talkverse.uk/art/script/ar/index.json`). 원고를 고치면 `cd app && python3 tools/script_publish.py --publish` 후 `script_rev.json` 커밋. 편 id·턴 번호 잠금 `app/data/review/turn_lock_ar.json`(`tools/turn_lock.py`).
- 장면 설명의 A/{name} → 이름(`Dialogue.sceneShown`, 일본어앱 111).
- CI: 새 Flutter stable 이 Gradle 9.3 을 요구 → `release.yml` Flutter 3.47.7 고정(`ccdb8c0`). Android 빌드 **23** https://apps.talkverse.uk/yCwOQ/504 (빌드 20 은 옛 코드였음 — 무시).
- **회화 58편 = 대사는 전부 Grok**(사용자 「무조건 그록으로 쓴걸로 해야해 클로드가 쓴건 지문이 남아」, uk 원칙 「Claude 는 초안까지」). 사용자 선택: 65편(R0 12·R1 18·R2 14·R3 10·R4 6·R5 5) · Grok 빠른 · 장면 컷 10장은 이 세션이 Grok 으로.
  - 초안+규칙 `tools/prompts/write_grok_ar.md`(편 58줄 = 상황·인물·반전·낱말), 돌리기 `zsh tools/grok_write_run.sh <id>...`(→ `data/review/grok/write/<id>.md`), 변환 `python3 tools/grok_write_to_json.py`(→ `data/review/write/grok_20261118/`, 대사 손대지 않음). 그 뒤 리뷰 페이지 → 사용자 통과 → `sync_dialogues.py` → `script_publish.py --publish`(새 빌드 불필요).
  - **Grok 은 uk 순서 11번 — uk 가 「ar 시작」을 보낼 때까지 멈춤.** PC 크롬 9248 은 켜 둠(로그인 쿠키 동기화·빠른 모드 확인 완료).
  - 이미 나간 7편은 대부분 Claude 문장 — uk 에 신고, 다시 쓸지는 사용자 결정 대기.
- 남은 일(일본어앱 §2): 언어감각 과정(영상 → 외울 대화+참고) · 외국어 단어 3단계·퀴즈(아랍어엔 외래어 표기 체계가 없어 단어 복습 퀴즈로만) — 회화 다음.

## 2026-11-10 세션 종료(허브 정리 지시 — M6 디스크 꽉 참)
- 마지막 커밋 `9c45e02`(Grok 3분 상한). 진행 중 작업·루프·예약 작업 없음, PC 크롬 9248 Grok 탭 닫음(크롬도 같이 꺼짐 — 다시 쓸 때 PC 예약 작업 `Grok-Chrome-ar-9248`).
- DB 업로드 확인(uk 전달 사용자 지시): ar 은 새로 올릴 것 0 — `art_words` ar 2,554 는 이미 있음, 음성·장면 컷은 아직 안 만듦, 회화 JSON 은 앱 에셋+저장소가 정본(uk 확인).
- 정리: `app/build`·`.dart_tool`·`android/.gradle`·`ios/Pods`·`.wrangler`·`__pycache__`·`run_device.log` 삭제(약 3.9GB). **다음 빌드 전 `flutter pub get`(iOS 는 `pod install` 자동)** — 첫 빌드가 오래 걸림.
- 음성 시간 제한 없음(12-02 사용자 지시로 「새벽 01~07시만」 원칙 폐지, 전역 CLAUDE.md 에도 반영됨). 남는 규칙: 3090 순서 짐프리 → 문법 영상 → 음성.
- 다음: 아래 「다음 할 일」 그대로(음성 → 장면 컷 → `seed_loader.dart` 새 편 이전).

## 2026-11-07~08 한 일
- **일본어앱 단어·메뉴 개편 이식**(`d1cfde2`): 절벽 단어 = 이집트 구어 레마 상위 2,000(`assets/data/freq/lang_ar_cliff.csv`, 검토로 225개 숨김 — 조각·인명·비속어·판정 불가, 순위 번호는 그대로) · 20어 단원 타일 · 「회화 단어 포함」(`conv_words_ar.json`) · 앱 소개(`about_screen.dart`, 값은 `lib/core/cliff.dart` 한 곳) · 메뉴 = 기초 → 문법 → 회화 → 단어 → 참고 · 탭 「배우기·회화·진행·프로필」 · 프로필 정리(앱 업데이트 타일 삭제, 학습 기록 초기화) · 문장 낱말 탭 = 단어창, 길게 = 글자 시트 · 독음 전역 토글(기본 미표시, 켤 때 「힘들어도 독음을 보지 않고 익혀보세요」).
  - 만들기: `python3 tools/build_cliff_words.py ~/corpus_work/ar_eg/out/ar.csv ~/corpus_work/ar_eg/lemma_eg.tsv ~/corpus_work/ar_eg/review`(검토 JSON 은 리포 밖).
- **기초 「글자와 발음」**(`b8e3567`, `f8fa668`): 28자+ة·ى 격자(RTL)·묶음 칩(쉬운 소리·닮았지만 다른 소리·목 소리·강조음·모음 부호·**접사 글자 10 = 사알투무니하**)·한글 소리 토글·소리 시트(1초 뒤 재생·IPA 카이로/표준어·소리 나는 곳·조음 그림·한국어 비교·글자 모양·예시). 데이터 `lib/services/arabic_phonetics.dart`. 조음 그림은 **임시**(출시 전 자체 그림으로 교체, 출처 표기 넣지 않음 — 사용자 지시). 옛 앱 사알투무니하 원본 = `~/talkverse/_legacy/ar/lib/core/screens/ar_alphabet_screen.dart`, 리포 이력 `2a3dcd4`.
- **회화 Claude 초안**(사용자: 샘플 통과, Fable 로 작성): `data/review/write/samples_20261107/` — 레벨 0~5 한 편씩 7편 78턴(`sample.md` 에 세 줄 + 감정 + 여성판). chaos 3/7. 앱 에셋에는 아직 안 넣음. 성별판 칸 = `ar_f`·`rd_f`·`ko_f`·`segs_f`.
- **회화 규칙 확정**(`app/docs/DIALOGUE_RULES_ar.md`): 굴절어 공통안 + 아랍어 대안 3개(사용자 동의) — 존댓말 활용 없음 → 가게 장면 R1 허용·حضرتك 만 그래머2 / 회화 어휘 상한 = 상위 512위, 밖 단어 턴당 R1 1·R2 2·R3 3 / 본문 타슈킬 없음. 시샤 소재 금지.

## 다음 할 일(순서)
- **회화 7편 통과(2026-11-09 사용자 「좀더 일상대화처럼 하고 그냥 진행」)** — 5편 일부를 실제 일상 흐름으로 고치고(`sample.md` 맨 위 표) 앱 에셋 연결: `app/assets/data/dialogues/R0~R5/<주제>/<id>.json`(`python3 tools/sync_dialogues.py ../data/review/write/samples_20261107/r*.json` — `approved` 편만, 그 뒤 `~/corpus_work/ar_eg/.venv/bin/python tools/add_lemmas.py`, `python3 tools/build_cliff_words.py …` 로 회화 단어 갱신). 로더 `dialogue_service.dart` 가 편 파일을 읽고(없을 때만 옛 L1), 학습자 성별이 여성이면 `ar_f`·`rd_f`·`ko_f`. 문장 카드·말하기 DB 시딩(`seed_loader.dart`)은 아직 옛 L1. 리뷰 Artifact https://claude.ai/artifact/5ttchBXSuh4vKs9V5dMQFZ (db `reviews`). **다음: 음성(`~/talkverse/ja/docs/DIALOGUE_AUDIO.md`, 감정 열로 계획 생성) → 장면 컷 → 레벨별 추가 편(사용자 지시 뒤).** PC Grok = 크롬 9248(`Grok-Chrome-ar-9248`, 터널 `ssh -fN -L 9248:127.0.0.1:9248 pc`), 회차 `zsh tools/grok_rewrite_run.sh <편id>...`, 원고 `python3 tools/grok_src.py <json>...`.
0. **빌드 15 확인**: 저장 이름 `ar_` 이전 첫 판 — 폰·아이패드에서 덮어 설치 뒤 학습 기록·이름·성과가 남는지 확인.
1. 미얀마어앱 사알투무니하 좌우 반전판 — 사용자 지시로 2026-11-08 빌드 12 뒤 미얀마어 세션(`my-f6`)에 요청 보냄(만드는 것은 그 세션 몫).
2. **아이패드 스크린샷 확인**: `python3 app/tools/pane_shots.py F3FF452D-C5CF-4782-83DB-3DCF252451D9 <폴더>` — 11-08 실행이 앱 빌드 뒤 멈춰 중단함(원인 미확인, 재부팅 직후). 흐름 `integration_test/dialogue_pane_test.dart` 에 절벽 단어·앱 소개·글자와 발음 단계 추가돼 있음. 호스트 테스트(`test/menu_words_test.dart`, 폰·아이패드 칸·전체 크기)는 넘침 없이 통과.
3. **회화**: Grok 재작성(11-09 13:30 재개, 편마다 새 방, 한자 세션 경유 가능) → 리뷰 → 사용자 통과 → 앱 에셋(`assets/data/dialogues/R<레벨>/<주제>/`, 로더가 `es` 칸을 읽으니 `ar`↔`es` 정리) → 음성(`~/talkverse/ja/docs/DIALOGUE_AUDIO.md`, 감정 열로 계획 자동 생성 스크립트를 이 앱용으로, uk 에 "시험 준비됨" → "지금 시작" 뒤 PC) → `data/review/REVIEW_ar.html` → uk "REVIEW_ar 갱신". 레벨별 한 편 뒤 추가 작성은 사용자 지시 뒤(B15).
4. (사용자) TestFlight 설치 확인, App ID Sign in with Apple, 인앱 상품 등록(`app/docs/STORE_PRODUCTS.md` 표), 무료/유료 구간. 출시는 Talkverse 통합 앱 하나.
5. 표현 풀 CSV(إزيك·ماشي·خلاص·طب·على حسابي·متشكر…)와 「Conv」 단어장 보강(شاي·زحمة 등) — 회화 밖 콘텐츠라 동결 해제 뒤.

## 주의
- **Grok(2026-11-09 허브 공지 `~/logs/rc/RELAY_grok_20261109.md`)**: 한자 세션 대행 중단 — 이 세션이 직접. 자기 크롬을 켜고 M4 의 `/usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <자기 포트>`(M6 에서는 `ssh macmini4` 경유)로 쿠키 동기화, 요청 도구는 M6 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 를 복사. uk 의 방(포트 9231)은 건드리지 말 것. **모델은 「전문가」**(사용자 지시 2026-11-09) — 켤 때마다 `/usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py <포트>`(보기만 `--check`, M4)로 확인·전환.
- **Grok 답은 3분까지만(사용자 지시 2026-11-10 「그록 3분만, 넘어가면 대화방 중지 — 토큰 낭비」)**: `tools/grok_text.py` 대기 상한 180초, 넘으면 중지 단추(없으면 Escape) 누르고 종료 코드 4 — `grok_rewrite_run.sh` 는 그 답을 버린다.
- **Grok 프롬프트 최소화(사용자 지시 2026-11-09)**: 규칙은 문서에 한 번(첨부), 방 첫 메시지에 「앞으로 파일 이름 한 줄만 보낸다」 약속, 이후 채팅은 한 줄만. 그림이 처음과 달라지면 최초 통과 그림 기준(이미 만든 것은 그대로). 회화는 줄마다 음성용 `emotion`(감정이 바뀌면 `segs`).
- 공개 저장소 — 말뭉치·작품·자막 이름 금지. 출처 이름은 `~/corpus_work/ar_eg/SOURCE.md` 에만.
- M6 빌드 수: `ps -axo args= | grep -c '^[^ ]*dartvm .*flutter_tools.* build '`(`pgrep -f flutter_tools.snapshot` 은 대기 명령까지 세어 서로 기다리게 됨). 시뮬레이터는 `ar-shots iPad Air 11` 만, 끝나면 shutdown.
- 빌드 뒤 `ios/Podfile*`·`swiftpm/`·pbxproj·xcconfig·xcscheme 변경과 CRLF 표시는 잡음 — 커밋하지 말 것. `git add` 는 경로 지정.
- 아이콘은 talkverse.uk 세션 담당. 서명 키 새로 만들지 말 것.

## 2026-11-22 밤 — 토크버스 커리큘럼 메뉴(uk 전달, 기준 `~/talkverse/CURRICULUM_SPEC.md`)
- 사용자 원문(uk 창): 「모든 세션에 토크버스 커리큘럼 메뉴를 만들어줘…80% 이상이 넘으면 코스가 넘어가고 매일 분량을 주고.」
- `app/lib/services/curriculum.dart`(저장·채점·간격 반복 1/3/7일·문제 생성·추천) + `app/lib/screens/curriculum_screen.dart`(레벨 고르기·코스 3/5/10편·연습·확인 문제·코스 시험·복습) + 홈 카드 `CurriculumHomeCard`(메뉴 위, R 레벨 편 없으면 숨김).
- 저장 키 = `Prefs` 접두로 `ar_curriculum_v1`(uk 정정 「<언어>_curriculum_v1」 충족). 형식 §7 + 덧붙임 `today{day,new,review}`. dailyGoal = 새 편 수 1·2·3.
- 문제 꼴: 뜻 4지선다 · 빈칸 낱말 4지선다(lemmas). 7일 간격에서 맞히면 대기열에서 졸업. 시험 실패 → 틀린 편만 practiced 에서 빠짐.
- 시험: `test/curriculum_test.dart`(80% 경계·간격 날짜·형식 왕복), `test/curriculum_screen_test.dart`. `dialogue_load_test` 는 Grok 원고·턴 재배치에 맞춰 고침(옛 원고 기준 단언).
- 남음: 일본어앱 기준 커밋이 나오면 화면·문구 맞춤. §9 AI 다이얼로그 작성은 일본어앱 공유 → uk 재전달 뒤(만들어도 숨김).
- **11-22 밤 일본어 기준(ja ceb91c3)으로 맞춤**(uk 전달, SPEC §10): 내 첫 판 `curriculum.dart` 를 지우고 ja `curriculum_service.dart`·`curriculum_screen.dart`·`test/curriculum_test.dart` 를 옮김(칸 ja→tl, 레벨 `kCurLevels` R0~R5, 아랍어 줄 RTL·독음 표시, 홈 카드는 R 편 없으면 숨김). 문구 50줄 en/ja/zh 를 l10n_dict 에 추가. 시험 문제 수 = 편당 max(3, min(10, 30÷편수)).
- **AI 회화 작성(맞춤 회화) 화면 숨김 상태로**(SPEC §11): ja `custom_script_screen.dart`·`custom_script_service.dart` 를 옮김 — 서버 `https://talkverse.uk/api/script/ar`, 레벨 R0~R5, 추천 상황은 이집트 장면으로 바꿈, `kCustomScriptLive = false`(메뉴 `회화` 칸에 조건부). `Dialogue.fromJson` 을 dialogue_service 에 뽑아 공용. 맞춤 회화 문구 번역(en/ja/zh)은 아직 — 켤 때 ja 사전에서 옮길 것. 켜는 것은 사용자 결정(작성기는 uk 공용).
- **11-22 밤 칩 줄 Wrap**(uk 전달, 몽골어앱 발견): 코스 고르기 3·5·10 칩 + 「추천으로 채우기」 Row→Wrap(300px 폭 136px 넘침). `test/curriculum_width_test.dart`(폰 390·좁은 칸 300) — 옛 코드에서 실패 확인. 사용자 「넣어야지」(uk 전달) — 커리큘럼은 심사 빌드에 보이게, 맞춤 회화는 숨김 그대로.

## 2026-12-03 저녁 화면 언어(설명 언어) 고르기 — vi d0b2495 를 옮김

- **무엇**: 앱을 처음 열 때 화면 언어를 고르고(아랍어 앱은 로그인 없이 홈이 열려서 「처음 열 때」) 프로필 · 설정에서 바꾼다. 22개 = 한국어 + 번역 21개(vi 의 20개 + vi).
- **코드**: `app/lib/core/ui_lang.dart`(목록·저장·묶음 읽기, 고르면 `UiLang.epoch` 가 올라 앱 뿌리가 다시 그림) · `core/tr_text.dart`(material Text 를 가리는 Text) · `screens/ui_lang_select_screen.dart` · `core/l10n.dart` 의 `tr()`·`trf()` 는 이제 UiLang 을 부른다. 옛 사전 `l10n_dict.dart`(en·ja·zh)는 지우고 번역 원고의 씨앗으로 옮김. 옛 설정 `app_lang` 의 en·ja·zh 는 en·ja·zh-Hant 로 이어진다.
- **번역**: 원본 `app/data/i18n/ui_src.json`(문장 920·틀 23, `tools/i18n/extract_ui.py`) → 원고 `app/data/i18n/tr/<코드>.json` → 묶음 `app/assets/data/i18n/<코드>.json`(`tools/i18n/pack_ui.py`) → 서버 원고(`tools/script_publish.py --publish`, rev 4 올림). 지침 `app/data/i18n/TRANSLATE_BRIEF.md`. 21개 언어 모두 채움 — vi 앱과 같은 문구 234개는 vi 번역을 가져왔고 나머지는 Claude 하위 에이전트 번역(자동 검사만 통과, 원어민 검수 전).
- `trf('{0}회', …)` 처럼 코드에 `{0}` 을 쓴 틀은 문장(s)에 자리표째 들어간다(pack_ui 가 자리표를 견준다). 일요일 줄임말은 주제 이름 「일」과 글자가 같아 `data/i18n/extra.json` 의 「일(요일)」로 따로 찾는다.
- **뜻풀이(②)**: `tools/i18n/extract_content.py` → `data/i18n/content_src/`(L0 문장 199 · 문법 272 · 절벽 단어 1,427 · 주제 낱말 851 · 회화 1,076 = 3,825). 번역 원고는 `data/i18n/content_tr/<코드>/<갈래>.json`, `tools/i18n/pack_content.py --upload` 가 서버 `script/ar/i18n_content/<코드>.json` 으로. 영어부터. 지침 `TRANSLATE_CONTENT_BRIEF.md`.
- **남은 것**: 뜻풀이 영어(진행 중) → 나머지 언어 · 빌드(디스크 30GB 미만이라 미룸 — 이 기능은 새 빌드가 있어야 보인다) · 기기 확인(긴 번역 문구가 넘치는지, 오른쪽→왼쪽 글과 섞인 줄) · 한글 독음은 번역 언어에서도 그대로 한글이다(로마자 독음으로 바꿀지 정해야 함).
- 번역 에이전트는 동시에 2개까지·haiku 우선(uk 12-03, 계정 한도가 전 세션 공용).

- **12-03 19시 덧붙임**: ① 번역 언어에서는 한글 독음을 숨기고, 뜻풀이가 없는 언어는 영어 뜻풀이로 보여 준다(vi 5286523 과 같게, 89eae87) — 「독음을 로마자로 바꿀지」는 숨김으로 정리됨. ② **안드로이드 빌드 85 를 Zealot 에 올림**(https://apps.talkverse.uk/yCwOQ/929) — 로컬 빌드가 아니라 `main` 푸시 때 CI 가 만든 서명 APK(`gh release download latest`)를 받아 서명 SHA-1 을 확인하고 `~/bin/zealot-upload` 로 올렸다. 디스크가 모자랄 때는 이 길을 쓴다(다음 로컬 빌드 번호는 CI 실행 번호보다 커야 함). ③ iOS 는 아직 — CI 의 TestFlight 작업은 꺼져 있고(리포 변수 `IOS_TESTFLIGHT_ENABLED`) 로컬은 디스크 16GB 라 미룸. ④ 사용자 지시(vi 전달 12-03 저녁): 화면 문구는 Fable 로 번역, 뜻풀이는 Sonnet 으로 나중에. 지금 화면 문구는 Sonnet·Haiku 번역(uk 의 「싼 모델」 지시 때 한 것), 뜻풀이 영어는 Haiku 번역이 이미 올라가 있다 — Fable 하위 에이전트 한도가 12-08 09시에 풀리면 화면 문구를 Fable 로 다시 보고, 뜻풀이 나머지 언어는 Sonnet 으로.

## 2026-12-03 밤 — 새 회화 밑글 확정·글쓴이 표시·메뉴 Fable 재번역

- **젬마 바꿔쓰기 그만둠(사용자, uk 전달)**: 새 회화는 밑글이 본문. 110편 모두 `data/review/write/shadow_20261203/final/<id>.json`(줄마다 `src` seed/seed_edit/gemma/gemma_edit, 고친 줄에 `why`). 1,280줄 중 51줄 고침, 앞서 젬마를 거친 6편(l1_01~06)은 그대로. 커버률 L0 100 · L1 88.9 · L2 87.3 · L3 72.8%(`coverage.json`, 재는 법 `~/corpus_work/ar_eg/.venv/bin/python tools/freq/shadow_coverage_ar.py <임시 폴더>`). 앱·서버·음성에는 아직 안 넣음(사용자 리뷰 전).
- **리뷰 전에 손볼 것(검토자가 짚고 안 고친 것)**: 여자 학습자판에서 상대가 여자 그대로인 편 l2_04·l2_20(다른 편은 남자로 바꿈 — 어느 쪽으로 맞출지 사용자 결정) · l2_16 배역표에 없는 「마리암 엄마」가 B 칸에서 말함(음성 전에 배역 나누기) · 이름 한글 표기(모나/무나, 유수프/유시프/유세프)와 독음 규칙(일/엘, ㄸ/ㅌ, 끝 마침표)이 편마다 다름 → 일괄 통일 · `tools/prompts/ep/*.md` 「넣을 낱말」에 욕설·금지 소재가 섞임(제외 표 `data/freq/cliff_excl_ar.json` 을 주문서 만들 때 빼야 함) · 그대로 둔 어색한 줄: l1_27 8 · l1_29 8 · l1_23 8 · l3_01 14 · l3_02 7 · l3_09 16 · l3_15 11 · l3_19 10(dict) · l3_33 key.
- **글쓴이 표시(written_by)**: c = Claude 밑글 그대로 · cg = + 바꿔쓰기 모델 · x = 다른 모델이 쓴 옛 회화 · ? = 모름. **칸은 새 회화 확정본(저장소 원본)과 저장소 밖 목록 `~/talkverse/train/written_by/ar.tsv` 에만** — 앱에 실리는 자료·서버 원고에는 넣지 않는다(uk a5b1c53b; 한 번 넣었다가 rev 6 으로 덮음). c 134(새 회화 104 · L0 10묶음 · 언어감각 20회) · cg 6 · x 65 · ? 1(문법 스텝 1).
- **메뉴(화면 문구) 전부 Fable 로 다시(사용자 「메뉴전부다시」)**: 준비물은 임시 폴더 `i18n/fable/`(PROMPT.md·src.json·context.json — 짧은 문구 398개가 코드 어느 줄에서 쓰이는지·check.py)라 사라질 수 있다. 다시 만들려면 `data/i18n/ui_src.json` + 지침 `TRANSLATE_BRIEF.md` + 「6글자 이하 문구는 코드 줄을 보고 옮긴다(월~토 = 요일 줄임, 일 = 주제 「일」, 가·한 = 독음 단추 글자, 한국어 = 뜻 쪽 언어 이름, 타·하 = 두 글자가 함께 쓰는 이름)」. **끝난 것: en·ja(1b46927, 서버 rev 6).** zh-Hant 에서 Fable 한도(12-08 09시 풀림) — 그 뒤 zh-Hant → es → 나머지를 2개씩. 끝나면 uk 에 「메뉴 다시 옮김 — 943문구 × 20」.
- 「🇰🇷 한국어와 비교」(옛 미얀마 글자 화면)는 번역하면 깃발과 글이 어긋난다 — 코드에서 깃발을 빼는 정리가 남음.
- 서버 원고 올리기(`script_publish.py --publish`)는 파일이 70개쯤이면 10분 넘게 걸린다 — 뒤에서 돌리고, 도는 동안 대상 파일을 바꾸지 말 것(이번에 그래서 rev 5 에 되돌리기 전 파일이 올라갔다).

## 2026-12-03 밤 멈춤(사용자, uk 전달 「언어세션에 지금 하던 작업 다 멈추고」)

- 모든 작업 멈춤. 다음 지시가 올 때까지 새 작업·하위 에이전트·빌드·올리기를 시작하지 않는다. 뒤에서 도는 것 없음(음성·번역 에이전트·올리기 모두 끝난 상태에서 멈춤).
- 멈춘 자리: 위 「12-03 밤」 항목 그대로 — 메뉴 Fable 재번역 2/21(en·ja), 새 회화 110편 확정본은 리뷰 전(독음·이름 표기 통일과 리뷰 페이지는 시작 전), iOS 빌드 전, 서버 원고 rev 6 까지 올림·커밋됨.

## 2026-12-03 밤(2) — 새 회화 110편 앱 반영·빌드 89 (사용자, uk 전달 「회화만 쓰고 마무리하라고 해」)

- **앱 반영**: `python3 tools/shadow_to_app.py`(확정본 → `app/assets/data/dialogues/R<1~3>/<주제>/l<n>_<nn>.json`, 주제는 편 주문서 첫 줄 갈래: 인사·만남 survival · 친구 friends · 연애 love · 쇼핑·맛집 life · 취미·관심 culture · 학교·직장 work) → app 폴더에서 `~/corpus_work/ar_eg/.venv/bin/python tools/add_lemmas.py`(5분쯤) → `script_publish.py --publish`(서버 rev 7, 30분쯤 — 뒤에서). 앱 묶음에는 pubspec 에 적힌 폴더 것만 들어가고 나머지는 서버에서 받는다.
- **무료**: 새 회화는 id 로 판정(`Access.dialogueFree` — L1 앞 20편 · L2~L4 앞 5편). 옛 65편은 종전대로(1단계 무료) — PAYWALL_SPEC §2 에 맞추려면 옛 회화를 L4 로 묶고 다섯 편만 무료로 바꾸는 일이 남음(무료였던 편이 잠기므로 사용자 확인).
- **빌드 89**(b7766da, CI APK → Zealot https://apps.talkverse.uk/yCwOQ/957). `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 에 적음. iOS 는 아직(디스크 여유 16GB).
- **음성**: 새 회화는 녹음 없음 → 기기 음성. 나중에 한꺼번에 녹음할 줄 `~/talkverse/train/moss_pending/ar.tsv`(2,186줄, new) — uk 가 모아서 돌림. 기준 미달 조각 39개(low)는 아직 그 파일에 안 넣음.
- **남은 것**: 새 회화를 정규과정(커리큘럼 단계)에 넣기(잠긴 편이 코스·시험에 섞이지 않게 하는 처리 필요 — vi cec7ff7c 참고) · 새 회화 뜻풀이 번역(영어 포함, `extract_content.py` 다시) · 구역 이름(R1 「활용 골격」 등)과 L 단계 뜻 맞추기 · 회화 낱말표(`conv_words_ar.json`) 다시 만들기 · 리뷰 전에 손볼 것(위 항목) · 단어장에 없는 낱말 574개(`data/review/write/missing_lemmas.csv`).
- 사용자 알림(Push)은 보내지 않는다(uk 전달) — 진행률 아티팩트 맨 위 두 줄(`TOP2`·`BUILD`)과 두 tsv 로 알림.
- **12-03 22시 iOS(사용자 「IOS빌드해」)**: TestFlight 2611… → **2612032211** 업로드 끝(새 회화 110편, 안드로이드 89 와 같은 앱 코드). 번들 ID `com.talkverse.arabicUniverse`, `bash app/tools/ios_release.sh`. 세션 셸이 `LC_ALL=C` 면 CocoaPods 가 인코딩 오류로 죽음 → `export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8` 뒤 실행.
- **12-03 22시 묶음 수정**: `pubspec.yaml` 에 회화 폴더가 7곳만 있어 빌드 89·iOS 2612032211 에는 175편 중 56편만 묶였음(나머지는 서버에서 받음) → 폴더 34곳 추가(dd4b2a4), `test/dialogue_bundle_test.dart` 로 막음. **안드로이드 90 · iOS TestFlight 2612032214 에 175편 전부**. 새 주제 폴더를 만들면 pubspec 에 등록할 것.

## 2026-12-03 밤(3) — uk 화면 문구 번역표 반영 · 뜻풀이 번역 중간에 멈춤(사용자, uk 전달 「지금 에이전트만 마무리하고 추가 작업은 중지.... 토큰 없음」)
- **다시 시작은 사용자가 말할 때.** 그 전에는 하위 에이전트·번역 묶음·빌드를 시작하지 않는다.
- 번역표(NOTICES 12-04): 반영 끝. 도구 `app/tools/i18n/apply_menu.py` → `pack_ui.py` → `script_publish.py --publish`(서버 rev 9 까지 올림). `MENU_DONE.tsv` 에 적음. 표가 또 바뀌면 같은 차례로. 공용에서 뺀 키는 apply_menu 가 되돌리지 않으므로 손으로 되돌려야 한다(`removed_shared.json`).
- 뜻풀이 번역: 원문 5,798줄(새 회화 포함). **en·ja 끝**, **zh-Hant 2,000줄**(남음 3,798), 나머지 18개 언어는 시작 전.
- **서버에 안 올린 것**: 올라가 있는 것은 en 전부 + ja 앞 2,000줄까지. ja 나머지와 zh-Hant 는 저장소에만 있다 → `cd app && python3 tools/i18n/pack_content.py --upload`.
- 이어 하는 법: `python3 tools/i18n/content_jobs.py split <코드>` → Sonnet 하위 에이전트(지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md`, 한 에이전트 5묶음=2,000줄, 동시에 2개) → `merge <코드>`. `content_chunks/` 는 커밋하지 않음(다시 split 하면 빠진 것만 나온다). 중국어 번체 인물 이름은 라틴 표기(Alex·Nour·Karim…), 기존 `content_tr/zh-Hant` 에 맞출 것.
- 뜻풀이가 다 끝난 뒤: 서버 올리기 → 빌드(안드로이드·iOS) → Zealot → `~/talkverse/TR_DONE.tsv` 에 `ar<TAB>빌드<TAB>commit<TAB>시각` → uk 에 한 줄.
- 번역 담당이 짚은 원문 확인거리: 욕설·성적 낱말이 절벽 단어 뜻풀이에 남아 있음(ja 묶음 1097·1118·1186·1285 근처), 「한국인 학습자(남)」·「M(약자)」·「이름의 일부」 같은 어색한 낱말 뜻, 회화 몇 줄은 한국어와 아랍어가 다름(예: 「내가 켜지 말라고 했던 사람이야」).

## 2026-12-08 저녁 — 뜻풀이 21개 언어 끝·빌드 94
- 뜻풀이(회화 대사 뜻·낱말 뜻·문장·문법) 21개 화면 언어 전부 번역·서버 올림(언어마다 5,797줄, 형식 검사 0건). 원어민 검수는 안 함.
- 빌드 94(5d9e008) Zealot https://apps.talkverse.uk/yCwOQ/1043 · TR_DONE·BUILD_DONE 적음 · READY/ar.md 5번 21/21.
- 남은 것: 화면 찍기 — `~/talkverse/READY/shots/.queue` 에 ar 줄 섬(맨 윗줄이 ar 이고 .lock 이 없을 때만 잡기). 찍기 테스트 `app/integration_test/ready_shots_test.dart`(커밋 안 함), 실행 `python3 tools/pane_shots.py F31F852B-262C-4F8C-9AF6-801243D48582 ~/talkverse/READY/shots/ar integration_test/ready_shots_test.dart` → jpg·sheet·README → 시뮬레이터 끄고 .lock/owner 지우고 rmdir, .queue 에서 ar 줄 지움 → uk 한 줄.
- l2_04·l2_20 은 사용자 결정 대기 그대로.
- 번역을 다시 할 때: `tools/i18n/content_jobs.py split/check/merge`, 에이전트 지시문은 data/i18n/TRANSLATE_CONTENT_BRIEF.md.
- **12-12 회화 음성 VoxCPM2 준비(문법 세션)**: 새 회화 110편 감정 계획 `data/tts/plan/l1_*·l2_*·l3_*`(check_plan 0) + `tools/tts` 에 `TTS_ENGINE=vox`(문장도 2060 VoxCPM2, language 칸 없음)·`TTS_POST=2`(후처리 2단계, 목록 줄에 engine·post)·`TTS_EPS=<파일>`(그 편만) 추가 — 기본 동작은 그대로. 실행은 `~/tts_work/ar/run_1212/go.sh`(아직 안 돌림, 참고 음성 39개 새로 만들어야 함).
- 12-21 20:03 문법 세션(3090 MOSS, 사용자 「모두 진행해」 12-21): 필수 회화 5/5편 음성 만들어 서버에 올림(후처리 2단계). 작업 폴더 ~/tts_work/_moss3090_1221/ar

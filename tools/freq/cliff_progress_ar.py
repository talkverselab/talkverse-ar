#!/usr/bin/env python3
"""「아랍어 절벽구간과 진행률」 페이지(베트남어 페이지와 같은 차례·칸 — 본보기 ~/talkverse/_shared/cliff_progress_sample_vi.html).
  python3 tools/freq/cliff_progress_ar.py <작업폴더>      작업폴더에 dlg_lem.json(dialogue_lemmas_ar.py)·drop.json(lemma_table_ar.py)이 있어야 한다.
구간 확정(사용자 12-03 「1,544위」 — 12-02 의 2,340 을 고침): 모집단 = 상위 1,544 · 베트남어 끊는 법, L4 는 L3 다음부터 1,544위까지. 1,545위부터 학습범위 밖."""
import csv, json, sys, os, html, datetime
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rules
R = os.path.dirname(os.path.dirname(H)); S = sys.argv[1]; CW = os.path.expanduser('~/corpus_work/ar_eg')
POP, HOW = 1544, 'B'                      # 확정(12-03): 상위 1,544 · 베트남어 방식, L4 끝 = 1,544
EXCL = {'صوت': '음향 자막으로 제외', 'موسيقي': '음향 자막으로 제외'}
GOAL = {'L1': 40, 'L2': 30, 'L3': 40}
REVIEW = []   # 새 회화 리뷰 페이지 [(이름, 주소)] — 아직 없음(밑글·젬마 변형 확정이 끝난 뒤)
import glob
SH = R + '/data/review/write/shadow_20261203'     # 새 회화: json/ = Claude 밑글, final/ = 젬마 변형을 검토해 확정한 편
DRAFT = {lv: len(glob.glob(f'{SH}/json/{lv.lower()}_*.json')) for lv in ('L1', 'L2', 'L3')}
FINAL = {lv: len(glob.glob(f'{SH}/final/{lv.lower()}_*.json')) for lv in ('L1', 'L2', 'L3')}
COV = json.load(open(SH + '/coverage.json', encoding='utf-8')) if os.path.exists(SH + '/coverage.json') else []   # shadow_coverage_ar.py 를 먼저 돌린다
REVIEWED = {'L1': 0, 'L2': 0, 'L3': 0}; INAPP = {'L1': 40, 'L2': 30, 'L3': 40}     # 새로 쓰는 회화 목표 편 수(전 언어 기준, NOTICES 12-02)
N = lambda x: f'{x:,}'; E = html.escape

def ends(f, start, targets):
    base, s, out, ti = sum(f[start:]), 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]:
            out.append(i); ti += 1
    return out

def levels(f, how):
    """끝 순위 = 문턱을 넘기 직전. A = 나머지의 60·70·80% / B = 베트남어 방식(나머지의 30·60% + 그 뒤 1,200개)."""
    a, b = ends(f, 0, [55, 60]); (l1,) = ends(f, b, [55])
    if how == 'A': l2, l3, l4 = ends(f, l1, [60, 70, 80])
    else:
        l2, l3 = ends(f, l1, [30, 60]); l4 = min(l3 + 1200, len(f))
    return [a, b, l1, l2, l3, l4]

rows = list(csv.DictReader(open(CW + '/lemma_eg_clean.tsv', encoding='utf-8'), delimiter='\t'))
FULL = [int(r['freq']) for r in rows]; words = [r['lemma'] for r in rows]; rank = {w: i + 1 for i, w in enumerate(words)}
f = FULL[:POP]; tot = sum(f); e = levels(f, HOW); e[5] = POP   # L4 = L3 다음 ~ 학습 범위 끝(사용자 확정)
cum = [0]
for x in f: cum.append(cum[-1] + x)
oldkey = {int(r['rank']): rules.norm(r['lemma']) for r in csv.DictReader(open(CW + '/lemma_eg.tsv', encoding='utf-8'), delimiter='\t')}
info = {}
for r in csv.DictReader(open(R + '/app/assets/data/freq/lang_ar_cliff.csv', encoding='utf-8')): info.setdefault(oldkey[int(r['rank'])], (r['word'], r['reading'], r['ko']))
DROP = json.load(open(S + '/drop.json'))['dropped']

# 회화(편마다 레마 순위) · L0 문장
eps = {}
for x in json.load(open(S + '/dlg_lem.json')):
    eps.setdefault(x['ep'], []).extend(rank.get(l, 10**9) for _, ls in x['toks'] if ls for l in ls)
l0 = json.load(open(R + '/data/review/l0/L0_ar_draft.json'))
l0n = sum(len(s['sentences']) for s in l0['sets'])
l0seen = {rank.get(l, 10**9) for s in l0['sets'] for x in s['sentences'] for l in x['lemmas']}
alltok = [r for t in eps.values() for r in t]

# 옛 회화 분류(베트남어 기준): 낱말의 90% 이상을 알고, 그 레벨 밖 낱말이 4종류 이하, 그 레벨 구간 낱말을 L2 3종류·L3 4종류 이상 쓰면 그 레벨. 아니면 L4.
band = {'L1': (e[1], e[2]), 'L2': (e[2], e[3]), 'L3': (e[3], e[4])}
need = {'L1': 0, 'L2': 3, 'L3': 4}
cls = {}
for ep, t in eps.items():
    cls[ep] = 'L4'
    for lv in ('L1', 'L2', 'L3'):
        a, b = band[lv]
        if sum(r <= b for r in t) / len(t) >= .9 and len({r for r in t if r > b}) <= 4 and len({r for r in t if a < r <= b}) >= need[lv]:
            cls[ep] = lv; break
cnt = {lv: sum(v == lv for v in cls.values()) for lv in ('L1', 'L2', 'L3', 'L4')}
excl_rank = {rank[w] for w in EXCL if w in rank}
LV = [('L0', 'c0', 0, e[1]), ('L1', 'c2', e[1], e[2]), ('L2', 'c3', e[2], e[3]), ('L3', 'c5', e[3], e[4]), ('L4', 'c6', e[4], e[5])]
seen_upto = set(l0seen); anyseen = l0seen | set(alltok)
def meter(c, a, b): return f'<div class="mt"><span class="{c}" style="width:{min(a / b * 100, 100) if b else 0:.0f}%"></span></div><span class="mv">{N(a)}/{N(b)} · {a / b * 100 if b else 0:.0f}%</span>'
r1, r2, stat = [], [], {}
MEAN = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장'), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)'), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)'),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)'), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔')}
for lv, c, a, b in LV:
    if lv != 'L0': seen_upto |= {r for ep, t in eps.items() if cls[ep] == lv for r in t}
    learn = [k for k in range(a + 1, b + 1) if k not in excl_rank]; ex = (b - a) - len(learn); goal = round(len(learn) * .95)
    met = sum(k in seen_upto for k in learn); anyw = sum(k in anyseen for k in learn)
    stat[lv] = dict(learn=len(learn), excl=ex, goal=goal, met=met, anywhere=anyw, eps=cnt.get(lv))
    now = f'문장 {l0n}개' if lv == 'L0' else f'{cnt[lv]}편<span class="sub">옛 {cnt[lv]} · 새 0</span>'
    newc = '—' if lv in ('L0', 'L4') else meter(c, 0, GOAL[lv])
    r1.append(f'<tr><th><span class="dot {c}"></span>{lv}</th><td class="tx">{MEAN[lv][0]}</td><td class="tx">{MEAN[lv][1]}</td><td>{now}</td><td class="m">{newc}</td></tr>')
    plan = f'문장 {l0n}개' if lv == 'L0' else f'{cnt[lv]}편<span class="sub">그대로</span>' if lv == 'L4' else f'{cnt[lv] + GOAL[lv]}편<span class="sub">옛 {cnt[lv]} + 새 {GOAL[lv]}</span>'
    nowc = f'문장 {l0n}개' if lv == 'L0' else f'{cnt[lv]}편'
    if lv == 'L4': r2.append(f'<tr><th><span class="dot {c}"></span>{lv}</th><td>{nowc}</td><td>{plan}</td><td>{N(len(learn))}</td><td>{ex}</td><td>—</td><td class="m"><span class="mv">{met}개 · 목표 없음</span></td><td>—</td><td class="m">{meter(c, anyw, len(learn))}</td></tr>')
    else: r2.append(f'<tr><th><span class="dot {c}"></span>{lv}</th><td>{nowc}</td><td>{plan}</td><td>{N(len(learn))}</td><td>{ex}</td><td>{N(goal)}</td><td class="m">{meter(c, met, goal)}</td><td>{N(max(goal - met, 0))}</td><td class="m">{meter(c, anyw, len(learn))}</td></tr>')

# 구간 표
names = ['L0', 'L1', 'L2', 'L3', 'L4']; C = ['c0', 'c2', 'c3', 'c5', 'c6']; bd = [0] + e[1:]     # L0 는 하나(12-03 전 언어 통합 — 옛 L0A·L0B 경계 e[0] 은 표에 쓰지 않음)
T = [dict(n=names[i], a=bd[i] + 1, b=bd[i + 1], cnt=bd[i + 1] - bd[i], share=(cum[bd[i + 1]] - cum[bd[i]]) / tot * 100, cum=cum[bd[i + 1]] / tot * 100,
          know=sum(r <= bd[i + 1] for r in alltok) / len(alltok) * 100, hi=f[bd[i]], lo=f[bd[i + 1] - 1]) for i in range(5)]
bar1 = ''.join(f'<span class="{C[i]}" style="flex:{t["cnt"]}" title="{t["n"]}"></span>' for i, t in enumerate(T))
bar2 = ''.join(f'<span class="{C[i]}" style="flex:{t["share"]:.1f}" title="{t["n"]}"><b>{t["n"]}</b></span>' for i, t in enumerate(T)) + f'<span class="rest" style="flex:{100 - T[-1]["cum"]:.1f}"></span>'
tr3 = ''.join(f'<tr><th><span class="dot {C[i]}"></span>{t["n"]}</th><td>{N(t["a"])}~{N(t["b"])}위</td><td>{N(t["cnt"])}</td><td>{t["share"]:.1f}%p</td><td>{t["cum"]:.1f}%</td><td>{t["share"] / t["cnt"] * 100:.1f}</td><td class="grp">{t["know"]:.1f}%</td></tr>' for i, t in enumerate(T))
FEAT = [('말의 뼈대', '관사 ال, 대명 접미(ـي · ـه · ـك · ـها), 접속사와 전치사, 부정(مش · ـش), 묻는 말과 가리키는 말, 해야 한다 · 할 수 있다 같은 틀. 낱말이라기보다 문장을 세우는 조각이고, 「자주 쓰는 문장」으로 배우는 범위입니다.', 'ال · و · في · من · مش · إيه · ده · اللي · كان · لازم · ممكن · ليه'),
        ('기본 동사·형용사', '오고 가고 먹고 마시는 동작, 사람과 집, 때를 말하는 낱말, 크고 좋은 것을 말하는 형용사.', 'دلوقتي · مين · كويس · بيت · اسم · ناس · بنت · كبير · رجع · شرب · كتاب'),
        ('생활 낱말', '기분과 상태, 몸과 물건, 전화하고 농담하는 일상 동작. 표준어 꼴(إذا · حول)도 섞여 나옵니다.', 'خايف · غريب · صورة · قريب · اتصل · هزر · حمام · نوع · صحي · راس'),
        ('장면 낱말', '일터·명절·음식·감정처럼 장면이 정해져야 나오는 낱말. 한 편에 한두 번만 나옵니다.', 'اجازة · مدير · عيد · جعان · لذيذ · مبروك · اتعلم · سامح · محترم · اختبار'),
        ('주제 낱말', '주제마다 다른 물건 이름과 추상어. 앱 단어장에 뜻이 없는 낱말이 많습니다.', 'طبيعة · لحم · ريحة · اتجاه · متاخر · تمثيل · احتفل · خبير · درج · غلطان')]
trf = ''.join(f'<tr><th><span class="dot {C[i]}"></span>{T[i]["n"]}</th><td class="tx"><b>{a}</b></td><td class="tx">{b} 낱말 하나가 {N(T[i]["hi"])}~{N(T[i]["lo"])}번 나옵니다.</td><td class="tx" lang="ar" dir="rtl" style="text-align:right">{c}</td></tr>' for i, (a, b, c) in enumerate(FEAT))

# 고를 안
lines = [t for t in eps.values()]
cmp = []
for pop in (len(FULL), 5000, 3000, 2000):
    for how, label in (('A', '나머지의 60 · 70 · 80%'), ('B', '나머지의 30 · 60% + 1,200개(베트남어 방식)')):
        ee = levels(FULL[:pop], how); b = ee[-1]
        cmp.append(dict(pop=pop, how=how, ends=ee, cum=sum(FULL[:b]) / sum(FULL) * 100, know=sum(r <= b for r in alltok) / len(alltok) * 100))
ctr = ''.join(f'<tr{" class=cur" if c["pop"] == POP and c["how"] == HOW else ""}><th>{"전체 " if c["pop"] == len(FULL) else "상위 "}{N(c["pop"])}</th><td class="l">{"나머지의 60 · 70 · 80%" if c["how"] == "A" else "베트남어 방식"}</td>' + ''.join(f'<td>{N(x)}</td>' for x in c['ends'][1:]) + f'<td class="grp">{c["cum"]:.1f}%</td><td>{c["know"]:.1f}%</td></tr>' for c in cmp)

def chart(start, cuts, labels, aria, xmax=POP):
    base = tot - cum[start]; W, Hh, L, Rr, Tp, B = 720, 300, 44, 706, 16, 266
    X = lambda r: L + (r - start) / (xmax - start) * (Rr - L); Y = lambda p: B - p / 100 * (B - Tp); P = lambda r: (cum[r] - cum[start]) / base * 100
    step = max(1, (xmax - start) // 600); o = [f'<svg viewBox="0 0 {W} {Hh}" role="img" aria-label="{aria}">']
    for p in range(0, 101, 20): o.append(f'<line x1="{L}" x2="{Rr}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{L - 6}" y="{Y(p) + 4:.1f}" class="ax" text-anchor="end">{p}%</text>')
    edges = [start] + cuts + [xmax]
    for i in range(len(edges) - 1):
        a, b = edges[i], edges[i + 1]
        if b <= a: continue
        rs = sorted(set(list(range(a, b, step)) + [b]))
        o.append(f'<polygon points="{X(a):.1f},{B} ' + ' '.join(f'{X(r):.1f},{Y(P(r)):.1f}' for r in rs) + f' {X(b):.1f},{B}" fill="var(--{labels[i][1]})" opacity=".8"/>')
        if i < len(cuts): o.append(f'<line x1="{X(b):.1f}" x2="{X(b):.1f}" y1="{Y(P(b)) - 22:.1f}" y2="{B}" class="cut"/>')
    rs = sorted(set(list(range(start, xmax, step)) + [xmax]))
    o.append('<polyline points="' + ' '.join(f'{X(r):.1f},{Y(P(r)):.1f}' for r in rs) + '" fill="none" stroke="var(--fg)" stroke-width="1.6"/>')
    for k in range(5):
        r = round(start + (xmax - start) * k / 4)
        o.append(f'<text x="{X(r):.1f}" y="288" class="ax" text-anchor="{"start" if k == 0 else "end" if k == 4 else "middle"}">{N(max(r, start + 1))}위</text>')
    return '<div class="fig">' + ''.join(o) + '</svg><div class="leg">' + ''.join(f'<span><span class="dot {c}"></span>{n}</span>' for n, c in labels) + '</div></div>'
g1 = chart(0, e[1:2], [('L0', 'c0'), ('그 뒤', 'c4')], 'L0 포함')
g2 = chart(e[1], [e[2]], [('L1', 'c2'), ('그 뒤', 'c4')], 'L0 제외')
g3 = chart(e[2], e[3:], [('L2', 'c3'), ('L3', 'c5'), ('L4', 'c6'), ('학습범위 밖', 'c4')], 'L0·L1 제외')
p0, p1 = cum[e[1]] / tot * 100, cum[e[2]] / tot * 100

def tiles(a, b):
    li = []
    for r in range(a, b + 1):
        k = words[r - 1]; w, rd, ko = info.get(k, (k, '', ''))
        if k in EXCL: li.append(f'<li class="x"><span class="rk">{r}</span><span class="ar" dir="rtl" lang="ar">{E(w)}</span><span class="ko">{EXCL[k]}</span></li>')
        else: li.append(f'<li><span class="rk">{r}</span><span class="ar" dir="rtl" lang="ar">{E(w)}</span>' + (f'<span class="rd">{E(rd)}</span><span class="ko">{E(ko)}</span>' if ko else '') + '</li>')
    return ''.join(li)
lst = []
for i, t in enumerate(T):
    ex = sum(1 for r in range(t['a'], t['b'] + 1) if r in excl_rank)
    lst.append(f'<details class="lv"><summary><span class="dot {C[i]}"></span><b>{t["n"]}</b><span class="sm">{N(t["a"])}~{N(t["b"])}위 · 학습 {N(t["cnt"] - ex)}개' + (f' · 제외 {ex}개' if ex else '') + f'</span></summary><ul class="tiles">{tiles(t["a"], t["b"])}</ul></details>')
OUTN = len(FULL) - e[5]
lst.append(f'<details class="lv"><summary><span class="dot c4"></span><b>학습범위 밖</b><span class="sm">{N(e[5] + 1)}위~ · {N(OUTN)}개 · 지우지 않고 둠(앞 400개만 보임)</span></summary><ul class="tiles">{tiles(e[5] + 1, e[5] + 400)}</ul></details>')
nogloss = sum(1 for r in range(1, e[5] + 1) if words[r - 1] not in info and words[r - 1] not in EXCL)
now = datetime.datetime.now()
# 앱 전체 진행(12-03 uk 전달 — 구간·회화 밖의 것). 수치는 손으로 고친다: 값이 바뀌면 여기만.
ST = [
    ('회화', f'앱에 든 것 {len(eps)}편(602턴). 새로 쓴 밑글 {sum(DRAFT.values())}편 가운데 밑글을 확정한 것 {sum(FINAL.values())}편, 사용자 리뷰 0편, 앱에 넣은 것 0편.'),
    ('무료 범위', 'L0 자주 쓰는 문장 전부 · 커리큘럼 1단계 · 문법 1~2스텝 · 언어감각 1급. 새 규칙(L0 전부 · L1 절반 · L2~L4 다섯 편씩)은 새 회화가 앱에 들어올 때 적용.'),
    ('화면 목록', '96개(무료 51 · 유료 45).'),
    ('화면 언어 — 문구', '22개 언어(한국어 + 번역 21개). 화면 문구 943개를 21개 언어 모두 번역해 서버에 올림(자동 검사 통과, 원어민 검수 전). 빌드 85부터 보임. 번역 언어에서는 한글 독음을 숨김.'),
    ('화면 언어 — 뜻풀이', '회화 뜻·낱말 뜻·문법 설명 3,822문장. 영어 끝(서버에 올림), 나머지 20개 언어 대기.'),
    ('음성', '녹음 있는 줄 1,604줄(회화 65편 1,204줄 · L0 문장 400줄, 남·여 목소리). 받아쓰기 기준에 못 미쳐 가장 나은 판을 쓴 조각 39개. 기기 음성: 언어감각 예문 140줄 · 절벽 단어 · 주제 낱말. 녹음 대기 0줄.'),
    ('낱말 그림', '학습 낱말 1,441개 가운데 그림 있음 1,123개 · 없음 318개(서버 낱말 그림 전체 1,827장). 회화 장면 그림 10장.'),
    ('마지막 빌드', '안드로이드 빌드 85(12월 3일 저녁 — 화면 언어 · 새 구간 표 · 달성률 탭과 배지 · 언어감각 영상 칸 · 부록). iOS 는 빌드 기계의 디스크 여유가 모자라 아직.'),
    ('사용자가 정할 것', '① 화면 문구 번역을 더 좋은 모델로 다시 볼지 ② 부록에 더 넣을 것 ③ 기준에 못 미친 음성 조각 39개를 기기 음성으로 돌릴지 ④ 새 회화 110편 리뷰.'),
]
BUILD = '89 끝 — 안드로이드 설치 https://apps.talkverse.uk/yCwOQ/957 · iOS TestFlight 2612032211'   # 새 회화가 든 빌드: '빌드 n 끝(설치 주소)' — 비어 있으면 「아직」
TOP2 = (f'<p style="font-weight:700;margin:6px 0 2px">회화: 다 씀 {sum(FINAL.values())}편(L1 40 · L2 30 · L3 40) — 앱 · 서버에 넣음</p>'
        f'<p style="font-weight:700;margin:2px 0 10px">빌드: {BUILD or "아직(새 회화가 든 판을 만드는 중 — 지금 판은 빌드 85)"}</p>')
STATUS = '<section><h2>앱 전체 진행 상황</h2><div class="tw"><table><tbody>' + ''.join(f'<tr><th style="text-align:left;white-space:nowrap">{E(k)}</th><td style="text-align:left">{E(v)}</td></tr>' for k, v in ST) + '</tbody></table></div></section>'

css = open(H + '/cliff_progress.css', encoding='utf-8').read()
page = f'''<title>아랍어 절벽구간과 진행률</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Naskh+Arabic:wght@500;700&family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
<style>
{css}
</style>
<main>
<header><h1>아랍어 절벽구간과 진행률</h1>
{TOP2}
<p class="mut">{now.year}년 {now.month}월 {now.day}일 {now:%H:%M} 기준입니다. 절벽구간을 다시 확정했습니다(12월 3일, 학습 범위 끝을 2,340위에서 1,544위로 줄임): 학습 범위는 1~{N(POP)}위이고 그 뒤는 학습범위 밖입니다. 다섯 단계는 L0 1~{N(e[1])}위 · L1 ~{N(e[2])} · L2 ~{N(e[3])} · L3 ~{N(e[4])} · L4 ~{N(e[5])}위이고, 낱말은 사전 표제어 단위입니다. 회화는 이집트 구어 {len(eps)}편입니다.</p></header>
{STATUS}
<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th></tr></thead><tbody>{"".join(r1)}</tbody></table></div>
<p class="mut" style="margin-top:10px">옛 회화 {len(eps)}편은 장면(여행·생활·연애 등)을 먼저 정하고 쓴 것이라 대부분 L4에 두었습니다. 그중 쓸 만한 편만 L1~L3에 남겼습니다. 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 편입니다. L1~L3의 나머지는 절벽구간 낱말에 맞춰 새로 씁니다. 새 회화는 밑글 {sum(DRAFT.values())}편을 썼고, 그중 {sum(FINAL.values())}편은 바꿔 말하기 변형까지 검토해 문장을 확정했습니다. 목표 편 수(L1 40 · L2 30 · L3 40)는 기준일 뿐이라 조금 적거나 많아도 됩니다. L0 문장 {l0n}개는 앱에 들어갔고 음성은 기기 음성입니다. 아랍어는 방언판을 따로 두지 않아 북부 칸이 없습니다.</p></section>
<section><h2>새 회화 리뷰 진행</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>목표</th><th style="text-align:left">밑글을 쓴 편 / 목표</th><th>밑글을 확정한 편</th><th>사용자 리뷰를 마친 편</th><th>앱에 넣은 편</th></tr></thead><tbody>{"".join(f'<tr><th><span class="dot {c}"></span>{lv}</th><td>{GOAL[lv]}편</td><td class="m">{meter(c, DRAFT[lv], GOAL[lv])}</td><td>{FINAL[lv]}</td><td>{REVIEWED[lv]}</td><td>{INAPP[lv]}</td></tr>' for lv, c in (("L1", "c2"), ("L2", "c3"), ("L3", "c5")))}<tr><th><span class="dot c0"></span>L0</th><td>문장 {l0n}개</td><td class="m">{meter("c0", l0n, l0n)}</td><td>{l0n}문장</td><td class="tx">리뷰 없이 게시(사용자 12-02)</td><td>{l0n}문장</td></tr></tbody></table></div>
<p class="mut" style="margin-top:10px">{"리뷰 페이지: " + " · ".join(f'<a href="{u}">{E(n)}</a>' for n, u in REVIEW) if REVIEW else f"리뷰 페이지 없음 — 초안 {sum(DRAFT.values())}편."} 새 회화는 밑글이 곧 본문입니다(12월 3일 밤 결정). 한 번 더 읽어 어색한 줄만 고쳐 {sum(FINAL.values())}편을 확정했습니다 — 1,280줄 가운데 51줄을 고쳤고, 먼저 확정한 6편만 바꿔쓰기 모델을 거쳤습니다. 원어민 검수는 아직 거치지 않았습니다. 12월 3일 밤 앱 · 서버에 넣었습니다(회화 탭 1~3구역, 무료는 L1 앞 20편 · L2~L3 앞 5편씩). 녹음은 아직이라 기기 음성으로 나옵니다. L0 「자주 쓰는 문장」은 사용자 지시로 리뷰 없이 앱에 넣었고, 학습자 이름은 알렉스(남) · 스텔라(여)입니다.</p></section>
<section><h2>새 회화까지 넣은 구간별 커버률</h2>
<div class="tw"><table><thead><tr><th>구간</th><th>학습 낱말</th><th>새 회화 전에 만나던 낱말</th><th style="text-align:left">새 회화까지 넣으면 만나는 낱말 / 학습 낱말</th><th>커버률</th><th>새 회화 편 수</th></tr></thead><tbody>{"".join(f'<tr><th><span class="dot {dict(L0="c0", L1="c2", L2="c3", L3="c5")[x["level"]]}"></span>{x["level"]}</th><td>{N(x["words"])}</td><td>{N(x["before"])}</td><td class="m">{meter(dict(L0="c0", L1="c2", L2="c3", L3="c5")[x["level"]], x["now"], x["words"])}</td><td>{x["pct"]}%</td><td>{x["new_eps"] or "문장 " + str(l0n) + "개"}</td></tr>' for x in COV)}</tbody></table></div>
<p class="mut" style="margin-top:10px">그 구간의 학습 낱말 가운데 L0 문장, 그 레벨까지 남긴 옛 회화, 그 레벨까지의 새 회화에 한 번이라도 나온 낱말의 비율입니다. 확정본으로 셌습니다. 목표는 95%입니다. 아직 못 넣은 낱말에는 욕설 · 표준아랍어 꼴 · 뜻 모를 조각이 섞여 있어, 구간 낱말에 「제외」 표시를 한 뒤 남는 낱말을 보충 편으로 채웁니다.</p></section>
<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{"".join(r2)}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {N(stat["L1"]["learn"])}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고, 새 회화로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 앱의 어느 회화나 L0 문장에든 나오는 낱말 수입니다. 뜻풀이와 독음은 앱 단어장에 있는 낱말에만 붙어 있고, 학습 범위 안에서 {N(nogloss)}개가 아직 비어 있습니다.</p></section>
<h1 style="margin-top:14px">절벽구간</h1>
<section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>
<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">{bar1}</div><span class="lab">덮는 몫</span><div class="bar">{bar2}</div></div>
<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {len(eps)}편에서 아는 낱말(누적)</th></tr></thead><tbody>{tr3}</tbody></table></div><h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{trf}</tbody></table></div>
<p class="mut" style="margin-top:10px">학습 범위는 1~{N(e[5])}위이고, 그 뒤는 학습범위 밖입니다. 덮는 몫과 누적은 모집단 {N(POP)}낱말을 100%로 놓은 값입니다.</p>
<p class="mut" style="margin-top:6px">끊는 법: L0는 전체의 60%. L1은 L0를 뺀 나머지의 55%. L2 · L3는 L0 · L1을 뺀 나머지의 60%까지를 덮는 몫이 같게 둘로 나눈 것. L4는 그 뒤부터 {N(POP)}위까지(사용자가 정한 학습 범위 끝). 끝 순위는 문턱을 넘기 직전 순위입니다.</p>
<p class="mut" style="margin-top:6px">세는 법: 활용형과 복수형은 기본형 하나로 묶었고, 관사 ال · 접속사 و · 전치사 · 대명 접미 · 부정 ـش 도 각각 한 낱말로 셉니다. 사전에 없는 형태 {DROP["사전에 없음"]["pct"]}%({N(DROP["사전에 없음"]["types"])}종, 외국 이름 · 감탄 소리 · 오타가 대부분), 사람 이름 {DROP["이름"]["pct"]}%({N(DROP["이름"]["types"])}종), 약어와 숫자 {DROP["약어·숫자"]["pct"]}%는 세지 않았습니다. 남은 표는 {N(len(FULL))}낱말입니다.</p>
<h2 style="margin-top:22px">견준 안 — 모집단과 끊는 법(참고)</h2>
<div class="tw"><table><thead><tr><th>모집단</th><th class="l">L2 뒤 끊는 법</th><th>L0 끝</th><th>L1 끝</th><th>L2 끝</th><th>L3 끝</th><th>L4 끝</th><th class="grp">표 전체 대비 누적</th><th>회화에서 아는 낱말</th></tr></thead><tbody>{ctr}</tbody></table></div>
<p class="mut" style="margin-top:10px">확정 전에 견준 안들입니다. 확정한 안은 이 표에 없는 「상위 1,544 · L4 끝 1,544」입니다. 모집단은 100%로 놓는 표의 길이입니다. 누적과 회화 칸은 L4 끝까지 배웠을 때의 값이고, 누적은 표 전체 {N(len(FULL))}낱말을 100%로 놓았습니다.</p></section>
<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2>{g1}
<p class="mut" style="margin-top:8px">세로는 전체 대사에서 차지하는 누적 몫입니다. 낱말 {N(e[1])}개가 60%를 덮습니다.</p></section>
<section><h2>그래프 2 — L0 제외, {N(e[1] + 1)}위부터 남은 낱말로</h2>{g2}
<p class="mut" style="margin-top:8px">L0가 덮는 {p0:.0f}%를 빼고 남은 {100 - p0:.0f}%를 100%로 놓았습니다. 그 55%에 닿는 {N(e[2])}위가 L1의 끝입니다.</p></section>
<section><h2>그래프 3 — L0 · L1 제외, {N(e[2] + 1)}위부터 남은 낱말로</h2>{g3}
<p class="mut" style="margin-top:8px">L0 · L1이 덮는 {p1:.0f}%를 빼고 남은 {100 - p1:.0f}%를 100%로 놓았습니다. 30%와 60%에서 끊어 L2 · L3가 되고, 그 뒤 {N(POP)}위까지가 L4입니다.</p></section>
<section><h2>낱말 목록 — {N(e[5])}위가 기준</h2>
<p class="mut">학습 범위 안에서 가르치지 않을 낱말 {len(excl_rank)}개는 지우지 않고 「○○로 제외」라고 적었고, {N(e[5] + 1)}위부터는 「학습범위 밖」으로 두었습니다. 제외 표시는 자막의 소리 표시 때문에 부풀려진 낱말뿐이라, 12세 기준으로 뺄 낱말은 아직 고르지 않았습니다. 뜻이 비어 있는 낱말은 아직 뜻풀이를 만들지 않은 것입니다.</p>
<div style="margin-top:14px">{"".join(lst)}</div></section>
</main>
'''
head, body = page.split('<main>', 1)
page = ('<!DOCTYPE html>\n<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">\n'
        + head + '</head><body>\n<main>' + body + '</body></html>\n')
open(S + '/ar_cliff_levels.html', 'w', encoding='utf-8').write(page)
json.dump({'provisional': False, 'decided': '2026-12-03 사용자가 학습 범위 끝을 1,544위로 고름(12-02 의 2,340 을 고침)', 'pop': POP, 'how': HOW, 'ends': e, 'levels': stat, 'classified': cls, 'l0_sentences': l0n, 'compare': cmp, 'dropped': DROP}, open(R + '/data/freq/cliff_levels_ar.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(e, cnt, len(page) // 1024, 'KB'); [print(k, v) for k, v in stat.items()]

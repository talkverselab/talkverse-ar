#!/usr/bin/env python3
"""새 회화 편별 주문 만들기 — episodes_ar.tsv(상황 110편) + 아직 못 만난 학습 낱말 → tools/prompts/ep/<id>.md
  ~/corpus_work/ar_eg/.venv/bin/python tools/prompts/build_prompts_ar.py <작업폴더(dlg_lem.json 이 있는 곳)>
방 규칙은 shadow_rules_ar.md 한 번, 편마다 보내는 글은 ep/<id>.md 몇 줄(누가 어디서 · 줄 수 · 상황 · 넣을 낱말).
넣을 낱말: 그 레벨 구간의 학습 낱말 가운데 L0 문장과 그 레벨까지 남긴 옛 회화에 아직 안 나온 것을 빈도순으로 편마다 나눔
(편당 한도 L1 5 · L2 8 · L3 13 — vi 경험: 더 넣으면 앞뒤가 안 맞음. 빈도순으로 편마다 돌려 가며 고르게 나눔). 구간이 바뀌면 다시 돌린다(data/freq/cliff_levels_ar.json 의 ends)."""
import csv, json, os, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(os.path.dirname(H)); S = sys.argv[1]; CW = os.path.expanduser('~/corpus_work/ar_eg')
sys.path.insert(0, f'{R}/tools/freq'); import rules
C = json.load(open(f'{R}/data/freq/cliff_levels_ar.json', encoding='utf-8')); e = C['ends']
rows = list(csv.DictReader(open(CW + '/lemma_eg_clean.tsv', encoding='utf-8'), delimiter='\t'))[:C['pop']]
rank = {r['lemma']: i + 1 for i, r in enumerate(rows)}
oldkey = {int(r['rank']): rules.norm(r['lemma']) for r in csv.DictReader(open(CW + '/lemma_eg.tsv', encoding='utf-8'), delimiter='\t')}
ko = {}
for r in csv.DictReader(open(f'{R}/app/assets/data/freq/lang_ar_cliff.csv', encoding='utf-8')): ko.setdefault(oldkey[int(r['rank'])], r['ko'])
seen = {rank.get(l, 0) for s in json.load(open(f'{R}/data/review/l0/L0_ar_draft.json', encoding='utf-8'))['sets'] for x in s['sentences'] for l in x['lemmas']}
eps = {}
for x in json.load(open(S + '/dlg_lem.json', encoding='utf-8')):
    eps.setdefault(x['ep'], set()).update(rank.get(l, 0) for _, ls in x['toks'] if ls for l in ls)
BAND = {'l1': (e[1], e[2], 'L1'), 'l2': (e[2], e[3], 'L2'), 'l3': (e[3], e[4], 'L3')}
SPEC = {'l1': ('8줄', 3, 5), 'l2': ('8~12줄', 4, 8), 'l3': ('12~16줄', 5, 13)}
KIND = {'chat': '채팅', 'talk': '마주 보고 하는 말', 'call': '전화'}
EX = {'صوت', 'موسيقي'}
plan = [l.rstrip('\n').split('|') for l in open(f'{H}/episodes_ar.tsv', encoding='utf-8') if l.strip() and not l.startswith('#')]
os.makedirs(f'{H}/ep', exist_ok=True)
for f in os.listdir(f'{H}/ep'): os.remove(f'{H}/ep/{f}')
order = ['L1', 'L2', 'L3']
for lv in ('l1', 'l2', 'l3'):
    a, b, L = BAND[lv]
    met = set(seen)
    for ep, s in eps.items():
        if C['classified'].get(ep) in order[:order.index(L) + 1]: met |= s
    # 한 글자 조각·접미(ـ)·묶음 표기(/)는 낱말로 주문하지 않는다 — 문장을 쓰면 저절로 나온다
    need = [r for r in rows[a:b] if rank[r['lemma']] not in met and r['lemma'] not in EX and len(r['lemma']) > 1 and 'ـ' not in r['lemma'] and '/' not in r['lemma']]
    mine = [p for p in plan if p[0].startswith(lv)]; lines, nkey, per = SPEC[lv]
    for i, (eid, part, kind, who, situ, twist) in enumerate(mine):
        ws = need[i::len(mine)][:per]      # 빈도순으로 한 바퀴씩 돌려 나눔 — 편마다 쉬운 낱말과 어려운 낱말이 섞이게
        wl = ' · '.join(w['lemma'] + (f"({ko[rules.norm(w['lemma'])]})" if ko.get(rules.norm(w['lemma'])) else '') for w in ws)
        open(f'{H}/ep/{eid}.md', 'w', encoding='utf-8').write(
            f"{eid} | {L} {part} | {KIND[kind]} {lines}\n누가·어디서: {who}\n상황: {situ}\n반전·심쿵: {twist}\n통째 표현(key) {nkey}개\n넣을 낱말: {wl or '(자유)'}\n")
    given = sum(len(need[i::len(mine)][:per]) for i in range(len(mine)))
    print(L, '편', len(mine), '· 못 만난 낱말', len(need), '· 나눠 준 낱말', given, '· 남음', len(need) - given)

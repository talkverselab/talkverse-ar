"""새 회화(data/review/write/shadow_20261203 — final/ 이 있으면 그것, 없으면 밑글 json/)까지 넣은 절벽구간 커버률.
  ~/corpus_work/ar_eg/.venv/bin/python tools/freq/shadow_coverage_ar.py <작업폴더(dlg_lem.json)> [--seed]
구간 낱말 중 「L0 문장 + 그 레벨까지 남긴 옛 회화 + 그 레벨까지의 새 회화」에 한 번이라도 나온 낱말 수 ÷ 구간 학습 낱말 수. 낱말 나누기는 빈도표와 같은 규칙(rules.py)."""
import csv, glob, json, os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rules
from camel_tools.disambig.mle import MLEDisambiguator
R = os.path.dirname(os.path.dirname(H)); S = sys.argv[1]; CW = os.path.expanduser('~/corpus_work/ar_eg'); D = f'{R}/data/review/write/shadow_20261203'
C = json.load(open(f'{R}/data/freq/cliff_levels_ar.json', encoding='utf-8')); e = C['ends']
rows = list(csv.DictReader(open(CW + '/lemma_eg_clean.tsv', encoding='utf-8'), delimiter='\t'))[:C['pop']]
rank = {r['lemma']: i + 1 for i, r in enumerate(rows)}
d = MLEDisambiguator.pretrained('calima-egy-r13'); WORD = re.compile(r'[ء-ْٰ-ۓ]+'); cache = {}
def split(w):
    if w not in cache:
        try: a = d.disambiguate([w])[0].analyses[0].analysis
        except Exception: a = {}
        cache[w] = rules.split(w, a)[0]
    return cache[w]
new = {}
for f in sorted(glob.glob(f'{D}/json/*.json')):
    eid = os.path.basename(f)[:-5]; g = f'{D}/final/{eid}.json'
    ep = json.load(open(g if os.path.exists(g) and '--seed' not in sys.argv else f, encoding='utf-8'))
    s = set()
    for t in ep['turns']:
        for k in ('ar', 'ar_f'):
            for w in WORD.findall(re.sub(r'\{[a-z_]+\}', ' ', t.get(k) or '')):
                for l in split(w) or []: s.add(rank.get(l, 0))
    new[eid] = s
seen0 = {rank.get(l, 0) for s in json.load(open(f'{R}/data/review/l0/L0_ar_draft.json', encoding='utf-8'))['sets'] for x in s['sentences'] for l in x['lemmas']}
old = {}
for x in json.load(open(S + '/dlg_lem.json', encoding='utf-8')):
    old.setdefault(x['ep'], set()).update(rank.get(l, 0) for _, ls in x['toks'] if ls for l in ls)
EX = {rank[w] for w in ('صوت', 'موسيقي') if w in rank}; order = ['L0', 'L1', 'L2', 'L3']
out = []
for i, L in enumerate(order):
    a, b = (0, e[1]) if L == 'L0' else (e[i], e[i + 1])
    learn = set(range(a + 1, b + 1)) - EX
    met_old = set(seen0)
    for ep, s in old.items():
        if C['classified'].get(ep) in order[:i + 1]: met_old |= s
    met = set(met_old)
    for eid, s in new.items():
        if eid[:2].upper() in order[:i + 1]: met |= s
    out.append(dict(level=L, words=len(learn), before=len(learn & met_old), now=len(learn & met), pct=round(len(learn & met) / len(learn) * 100, 1),
                    new_eps=sum(k[:2].upper() == L for k in new)))
    print(L, '낱말', len(learn), '· 새 회화 전', len(learn & met_old), '· 지금', len(learn & met), f"· {out[-1]['pct']}%", '· 새 편', out[-1]['new_eps'])
json.dump(out, open(f'{D}/coverage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

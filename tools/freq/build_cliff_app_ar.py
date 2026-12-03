#!/usr/bin/env python3
"""앱에 넣는 절벽구간 자료를 만든다(2026-12-03). 서버 원고(app/tools/script_publish.py)로도 나가므로 새 빌드 없이 고칠 수 있다.
  python3 -B tools/freq/build_cliff_app_ar.py [--list-missing]
읽는 것
  ~/corpus_work/ar_eg/lemma_eg_clean.tsv        새 순위표(rank, lemma, freq, cum_pct) — 상위 1,544 만 쓴다
  ~/corpus_work/ar_eg/lemma_eg.tsv + app/assets/data/freq/lang_ar_cliff.csv   옛 표의 표기·한글 독음·한국어 뜻(표제어로 잇는다)
  data/freq/cliff_levels_ar.json                확정한 구간 끝 순위(ends)·학습 범위(pop)
  data/freq/cliff_gloss_ar.json                 표제어 → {rd, ko, word?, unsure?} — 옛 표에 없거나 틀린 낱말의 뜻. 옛 표보다 먼저 쓴다
  data/freq/cliff_excl_ar.json                  표제어 → 「분류 · 설명」 — 가르치지 않는 낱말. 지우지 않고 excl 로 싣는다
쓰는 것
  app/assets/data/cliff/words_ar.json   {words:[{rank, lemma, word, reading, ko, level, excl?}]}
  app/assets/data/cliff/levels_ar.json  {cap, levels:[{key, from, to, words, learn, excl, cum}]}  cum = 그 단계 끝까지의 누적 %(전체 낱말 등장 횟수 기준)
앱의 lib/core/cliff.dart 숫자는 levels_ar.json 과 같아야 한다(test/cliff_words_test.dart 가 견준다)."""
import collections, csv, json, os, sys
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rules
os.chdir(os.path.join(H, '..', '..'))
CW = os.path.expanduser('~/corpus_work/ar_eg')
NAMES = ['L0', 'L1', 'L2', 'L3', 'L4']
SFX = 'ـ'   # 접미 표제(ـها 등)

conf = json.load(open('data/freq/cliff_levels_ar.json', encoding='utf-8'))
pop, e = conf['pop'], conf['ends']           # ends[0] 은 쓰지 않는다 — 화면 단계는 L0(1~ends[1]) 부터
bounds = [0] + e[1:]
rows = list(csv.DictReader(open(CW + '/lemma_eg_clean.tsv', encoding='utf-8'), delimiter='\t'))[:pop]
assert len(rows) == pop == bounds[-1] and [int(r['rank']) for r in rows] == list(range(1, pop + 1))

# 옛 표: 순위 → 표제어 → (표기, 독음, 뜻). 접미 표제와 낱말은 따로 둔다(ـهم 과 هم 이 섞이지 않게)
old = {}
for r in csv.DictReader(open(CW + '/lemma_eg.tsv', encoding='utf-8'), delimiter='\t'):
    old[int(r['rank'])] = (r['lemma'].startswith(SFX), rules.norm(r['lemma']))
info = {}
for r in csv.DictReader(open('app/assets/data/freq/lang_ar_cliff.csv', encoding='utf-8')):
    info.setdefault(old[int(r['rank'])], (r['word'], r['reading'], r['ko']))

gloss = json.load(open('data/freq/cliff_gloss_ar.json', encoding='utf-8'))
excl = json.load(open('data/freq/cliff_excl_ar.json', encoding='utf-8'))
gloss.pop('_meta', None); excl.pop('_meta', None)
lemmas = {r['lemma'] for r in rows}
bad = sorted((set(gloss) | set(excl)) - lemmas)
if bad: sys.exit(f'표에 없는 표제어: {bad}')

def level(rank): return next(NAMES[i] for i in range(5) if rank <= bounds[i + 1])

words, missing = [], []
for r in rows:
    k, rank = r['lemma'], int(r['rank'])
    w, rd, ko = info.get((k.startswith(SFX), rules.norm(k)), (k, '', ''))
    g = gloss.get(k)
    if g: w, rd, ko = g.get('word', w), g['rd'], g['ko']
    if not ko or not rd: missing.append(f'{rank}|{k}|{r["freq"]}|{r["top_forms"]}')
    x = {'rank': rank, 'lemma': k, 'word': w, 'reading': rd, 'ko': ko, 'level': level(rank)}
    if k in excl: x['excl'] = excl[k]
    words.append(x)
if '--list-missing' in sys.argv: print('\n'.join(missing)); sys.exit()
if missing: sys.exit(f'뜻·독음이 빈 낱말 {len(missing)}개 — cliff_gloss_ar.json 에 채울 것(--list-missing)')

os.makedirs('app/assets/data/cliff', exist_ok=True)
json.dump({'words': words}, open('app/assets/data/cliff/words_ar.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
levels = []
for i, key in enumerate(NAMES):
    a, b = bounds[i] + 1, bounds[i + 1]; seg = words[a - 1:b]
    levels.append({'key': key, 'from': a, 'to': b, 'words': len(seg), 'learn': sum('excl' not in w for w in seg),
                   'excl': sum('excl' in w for w in seg), 'cum': round(float(rows[b - 1]['cum_pct']), 1)})
json.dump({'cap': pop, 'levels': levels},
          open('app/assets/data/cliff/levels_ar.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
why = collections.Counter(v.split(' · ')[0] for v in excl.values())
print(len(words), '낱말 · 제외', sum('excl' in w for w in words), dict(why))
print([(l['key'], f"{l['from']}~{l['to']}", l['words'], l['learn'], l['excl'], l['cum']) for l in levels])
print('뜻을 채우거나 고친 낱말', len(gloss), '· 그중 확신 없음', sum(bool(g.get('unsure')) for g in gloss.values()))

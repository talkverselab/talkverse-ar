"""L0 문장 초안이 L0 낱말(빈도표 1~N위, 기본 82 = 누적 60% 직전)을 몇 개나 담는지 잰다. 빈도표와 같은 규칙(rules.py).
  ~/corpus_work/ar_eg/.venv/bin/python tools/freq/l0_coverage_ar.py [N]   → data/review/l0/L0_ar_draft.json 도 함께 만든다(20문장씩 세트)."""
import re,json,sys,os,csv,collections
H=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,H); import rules
from camel_tools.disambig.mle import MLEDisambiguator
R=os.path.dirname(os.path.dirname(H)); N=int(sys.argv[1]) if len(sys.argv)>1 else 82
d=MLEDisambiguator.pretrained('calima-egy-r13'); WORD=re.compile(r'[ء-ْٰ-ۓ]+')
top=[r['lemma'] for r in csv.DictReader(open(os.path.expanduser('~/corpus_work/ar_eg/lemma_eg_clean.tsv'),encoding='utf-8'),delimiter='\t')][:N]
sets=[[]]
for l in open(R+'/data/review/l0/L0_ar_draft.txt',encoding='utf-8'):
    l=l.strip()
    if l.startswith('#'): continue
    if not l:
        if sets[-1]: sets.append([])
        continue
    ar,rd,ko=[x.strip() for x in l.split('|')]; sets[-1].append({'ar':ar,'rd':rd,'ko':ko})
F={}
for l in open(R+'/data/review/l0/L0_ar_f.txt',encoding='utf-8'):
    if l.strip() and not l.startswith('#'):
        m,f,rf=[x.strip() for x in l.split('|')]; F[m]=(f,rf)
sets=[s for s in sets if s]; n=0; used=set()
for s in sets:
    for x in s:
        if x['ar'] in F: x['ar_f'],x['rd_f']=F[x['ar']]; used.add(x['ar'])
assert used==set(F),set(F)-used
cnt=collections.Counter()
for s in sets:
    for x in s:
        n+=1; x['id']=f's{n:03d}'; lem=[]
        for w in WORD.findall(x['ar']):
            try: a=d.disambiguate([w])[0].analyses[0].analysis
            except Exception: a={}
            lem+=rules.split(w,a)[0] or []
        x['lemmas']=lem; cnt.update(set(lem))
json.dump({'_meta':'L0 자주 쓰는 문장 — 이집트 아랍어 Claude 초안(검수 전). 원고 L0_ar_draft.txt, 만들기 tools/freq/l0_coverage_ar.py','sets':[{'id':f'l0_{i+1:02d}','title':f'자주 쓰는 문장 {i+1}','sentences':s} for i,s in enumerate(sets)]},
          open(R+'/data/review/l0/L0_ar_draft.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
miss=[w for w in top if not cnt[w]]
# 앱 자산(레마 빼고) — assets/data/sentences/ar_l0_sentences.json
json.dump({'_meta':'L0 자주 쓰는 문장(이집트 아랍어, Claude 글 2026-12-02). 원고 data/review/l0/, 만들기 tools/freq/l0_coverage_ar.py','sets':[{'id':f'l0_{i+1:02d}','sentences':[{k:v for k,v in x.items() if k!='lemmas'} for x in s]} for i,s in enumerate(sets)],'written_by':'c'},
          open(R+'/app/assets/data/sentences/ar_l0_sentences.json','w',encoding='utf-8'),ensure_ascii=False,indent=0)
print('문장',n,'여자판',len(F),'세트',[len(s) for s in sets],'L0 낱말',N,'담음',N-len(miss),f'{(N-len(miss))/N*100:.1f}%','빠짐',miss)
print('적게 나온 낱말',[(w,cnt[w]) for w in top if 0<cnt[w]<3])

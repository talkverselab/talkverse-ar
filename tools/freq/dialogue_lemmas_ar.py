"""회화 줄을 빈도표와 같은 규칙(rules.py — 낱말별 분석, 접어 분리, 이름·사전 밖 형태 제외)으로 쪼갠다.
  ~/corpus_work/ar_eg/.venv/bin/python tools/freq/dialogue_lemmas_ar.py <out.json>"""
import re,json,glob,sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import rules
from camel_tools.disambig.mle import MLEDisambiguator
d = MLEDisambiguator.pretrained('calima-egy-r13')
WORD = re.compile(r'[ء-ْٰ-ۓ]+')
cache={}
def split(w):
    if w not in cache:
        try: a = d.disambiguate([w])[0].analyses[0].analysis
        except Exception: a = {}
        cache[w]=rules.split(w,a)[0]
    return cache[w]
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
res=[]
for f in sorted(glob.glob(R+'/app/assets/data/dialogues/R[0-9]/*/*.json')):
    D=json.load(open(f))
    for t in D['turns']:
        toks=WORD.findall(re.sub(r'\{[a-z_]+\}',' ',t.get('ar') or ''))
        if toks: res.append({'ep':D['id'],'toks':[[w,split(w)] for w in toks]})
json.dump(res,open(sys.argv[1],'w'),ensure_ascii=False)
print(len(res),len(cache),sum(v is None for v in cache.values()))

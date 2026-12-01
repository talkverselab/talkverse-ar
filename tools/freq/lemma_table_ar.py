import json,sys,collections,csv
sys.path.insert(0,sys.argv[1]); import rules
K=['source','pos','lex','prc0','prc1','prc2','prc3','enc0','enc1','enc2']
A=json.load(open(sys.argv[1]+'/ana.json'))
lem=collections.Counter(); forms=collections.defaultdict(collections.Counter); out=collections.Counter(); outT=collections.Counter(); tot=0
for a in A:
    w,c=a[0],a[2]; tot+=c
    t,why=rules.split(w,dict(zip(K,a[3:])))
    if t is None: out[why]+=c; outT[why]+=1; continue
    for x in t: lem[x]+=c
    forms[t[0]][w]+=c
T=sum(lem.values()); cum=0
with open(sys.argv[2],'w',encoding='utf-8') as f:
    f.write('rank\tlemma\tfreq\tcum_pct\ttop_forms\n')
    for rk,(k,c) in enumerate(lem.most_common(),1):
        cum+=c; f.write(f"{rk}\t{k}\t{c}\t{cum/T*100:.3f}\t{' '.join(x for x,_ in forms[k].most_common(3))}\n")
json.dump({'surface_tokens':tot,'lemma_tokens':T,'lemmas':len(lem),'dropped':{k:{'tokens':v,'pct':round(v/tot*100,2),'types':outT[k]} for k,v in out.items()}},open(sys.argv[1]+'/drop.json','w'),ensure_ascii=False)
print(open(sys.argv[1]+'/drop.json').read())

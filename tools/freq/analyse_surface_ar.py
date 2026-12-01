import csv,io,collections,json,sys
from camel_tools.disambig.mle import MLEDisambiguator
d = MLEDisambiguator.pretrained('calima-egy-r13')
rows = list(csv.DictReader(io.open('freq_eg.tsv', encoding='utf-8'), delimiter='\t'))
out=[]
for r in rows:
    try: a=d.disambiguate([r['word']])[0].analyses[0].analysis
    except Exception: a={}
    out.append([r['word'],r['key'],int(r['freq']),a.get('source'),a.get('pos'),a.get('lex'),a.get('prc0'),a.get('prc1'),a.get('prc2'),a.get('prc3'),a.get('enc0'),a.get('enc1'),a.get('enc2')])
json.dump(out,open(sys.argv[1],'w'),ensure_ascii=False)
bo=[o for o in out if o[3]=='backoff']; np=[o for o in out if o[4]=='noun_prop' and o[3]!='backoff']; ab=[o for o in out if o[4]=='abbrev']
print('backoff types',len(bo),'| noun_prop types',len(np))
print('BO',' '.join(f'{o[0]}:{o[2]}' for o in bo[:90]))
print('NP',' '.join(f'{o[0]}({o[5]}):{o[2]}' for o in np[:70]))
print('AB',' '.join(f'{o[0]}:{o[2]}' for o in ab[:25]))

import re,json,glob,sys,csv
from camel_tools.disambig.mle import MLEDisambiguator
DIAC = re.compile(r'[ً-ْٰـ]')
def norm(w): return DIAC.sub('', w).replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا').replace('ى', 'ي')
OVERRIDE = {'عشان': 'عشان', 'علشان': 'عشان'}
PRC1_FORM = {'bi_prep': 'ب', 'li_prep': 'ل', 'fi_prep': 'في', 'ka_prep': 'ك', 'EalaY_prep': 'على', 'min_prep': 'من', 'Ea_prep': 'على'}
PRC2_FORM = {'wa_conj': 'و', 'wa_sub': 'و', 'wa_part': 'و', 'fa_conj': 'ف', 'fa_sub': 'ف', 'fa_rc': 'ف', 'fa_conn': 'ف'}
ENC_FULL = {'part_neg': 'ـش(부정)', 'mA_sub': 'ما'}
ENC_FORM = {'3mp': 'ـهم', '2mp': 'ـكو', '3fp': 'ـهم', '2fp': 'ـكو', '1s': 'ـي/ني', '1p': 'ـنا', '2ms': 'ـك(남)', '2fs': 'ـك(여)', '2p': 'ـكو', '3ms': 'ـه', '3fs': 'ـها', '3p': 'ـهم', '2d': 'ـكو', '3d': 'ـهم'}
d = MLEDisambiguator.pretrained('calima-egy-r13')
WORD = re.compile(r'[ء-ْٰ-ۓ]+')
cache={}
def split(w):
    if w in cache: return cache[w]
    k0=norm(w); out=[]
    if k0 in OVERRIDE: out=[OVERRIDE[k0]]
    else:
        try: a = d.disambiguate([w])[0].analyses[0].analysis
        except Exception: a = {}
        lex = a.get('lex')
        out.append(k0 if (not lex or a.get('pos') in (None, 'noun_prop') and lex in ('NOAN', None)) else norm(lex))
        p0, p1, p2, p3 = a.get('prc0', '0'), a.get('prc1', '0'), a.get('prc2', '0'), a.get('prc3', '0')
        if p0 not in ('0', 'na', None) and p0.startswith('Al'): out.append('ال')
        if p1 in PRC1_FORM: out.append(PRC1_FORM[p1])
        if p2 in PRC2_FORM: out.append(PRC2_FORM[p2])
        if p3 not in ('0', 'na', None): out.append('أ(의문)')
        for e in ('enc0', 'enc1', 'enc2'):
            v = a.get(e, '0')
            if v not in ('0', 'na', None):
                out.append(ENC_FULL.get(v) or ENC_FORM.get(v.split('_')[0], 'ـ' + v.split('_')[0]))
    cache[w]=out; return out
res=[]
for f in sorted(glob.glob('/Users/talkverse/talkverse/ar/app/assets/data/dialogues/R[0-9]/*/*.json')):
    D=json.load(open(f))
    for t in D['turns']:
        for col in ('ar','ar_f'):
            s=t.get(col)
            if not s: continue
            toks=WORD.findall(re.sub(r'\{[a-z_]+\}',' ',s))
            if toks: res.append({'ep':D['id'],'reg':f.split('/')[-3],'col':col,'toks':[[w,split(w)] for w in toks]})
json.dump(res,open(sys.argv[1],'w'),ensure_ascii=False)
print(len(res),len(cache))

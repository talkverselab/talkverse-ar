"""낱말 하나의 분석 → 표제어(레마) 토큰들. 사전에 없는 형태·사람 이름·약어·숫자는 None(세지 않음) — uk 12-01 「반드시 원형으로 묶어 센다」."""
import re
DIAC = re.compile(r'[ً-ْٰـ]')
def norm(w): return DIAC.sub('', w).replace('ٱ', 'ا').replace('أ', 'ا').replace('إ', 'ا').replace('آ', 'ا').replace('ى', 'ي')
ME = 'ـي/ني'
FIX = {'عشان': ['عشان'], 'علشان': ['عشان'], 'علشانك': ['عشان', 'ـك(남)'], 'ايوا': ['ايوه'], 'ايوة': ['ايوه'], 'ايوه': ['ايوه'], 'يالا': ['يلا'], 'ياللا': ['يلا'],
       'لاء': ['لا'], 'معلهش': ['معلش'], 'اوي': ['اوي'], 'ليا': ['ل', ME], 'بيا': ['ب', ME]}   # 표기 변형·오분석(자주 나오는 것만)
KEEP_PROP = {'الله', 'مصر', 'امريكا', 'قاهرة'}   # 고유명사 가운데 남기는 것(하느님·나라·도시)
PRC1_FORM = {'bi_prep': 'ب', 'li_prep': 'ل', 'fi_prep': 'في', 'ka_prep': 'ك', 'EalaY_prep': 'على', 'min_prep': 'من', 'Ea_prep': 'على'}
PRC2_FORM = {'wa_conj': 'و', 'wa_sub': 'و', 'wa_part': 'و', 'fa_conj': 'ف', 'fa_sub': 'ف', 'fa_rc': 'ف', 'fa_conn': 'ف'}
ENC_FULL = {'part_neg': 'ـش(부정)', 'mA_sub': 'ما'}
ENC_FORM = {'3mp': 'ـهم', '2mp': 'ـكو', '3fp': 'ـهم', '2fp': 'ـكو', '1s': ME, '1p': 'ـنا', '2ms': 'ـك(남)', '2fs': 'ـك(여)', '2p': 'ـكو', '3ms': 'ـه', '3fs': 'ـها', '3p': 'ـهم', '2d': 'ـكو', '3d': 'ـهم'}

def split(word, a):
    """a = {source,pos,lex,prc0..3,enc0..2}. 돌려줌: (토큰 목록 | None, 뺀 까닭)"""
    k = norm(word)
    if k in FIX: return FIX[k], ''
    lex = a.get('lex'); pos = a.get('pos'); src = a.get('source')
    if not lex or src not in ('lex', 'spvar'): return None, '사전에 없음'
    if pos == 'noun_prop' and norm(lex) not in KEEP_PROP: return None, '이름'
    if pos in ('abbrev', 'digit'): return None, '약어·숫자'
    out = [norm(lex)]
    p0, p1, p2, p3 = a.get('prc0') or '0', a.get('prc1') or '0', a.get('prc2') or '0', a.get('prc3') or '0'
    if p0 not in ('0', 'na') and p0.startswith('Al'): out.append('ال')
    if p1 in PRC1_FORM: out.append(PRC1_FORM[p1])
    if p2 in PRC2_FORM: out.append(PRC2_FORM[p2])
    if p3 not in ('0', 'na'): out.append('أ(의문)')
    for e in ('enc0', 'enc1', 'enc2'):
        v = a.get(e) or '0'
        if v not in ('0', 'na'): out.append(ENC_FULL.get(v) or ENC_FORM.get(v.split('_')[0], 'ـ' + v.split('_')[0]))
    return out, ''

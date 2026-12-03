#!/usr/bin/env python3
"""새 회화 확정본(data/review/write/shadow_20261203/final/<id>.json) → 앱 편 파일(app/assets/data/dialogues/R<n>/<주제>/<id>.json).
  python3 tools/shadow_to_app.py   (뒤이어 app 폴더에서 <corpus venv>/bin/python tools/add_lemmas.py 로 lemmas 를 채운다)
레벨 l1·l2·l3 → 구역 R1·R2·R3, 주제는 편 주문서(tools/prompts/ep/<id>.md) 첫 줄의 갈래. 채팅 편은 kind chat · 말풍선, 나머지는 long.
확정본에만 두는 칸(src·seed·alt·drop·why·written_by)은 앱 자료에 싣지 않는다."""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ISL = {'인사·만남': 'survival', '친구': 'friends', '연애': 'love', '쇼핑·맛집': 'life', '취미·관심': 'culture', '학교·직장': 'work'}
CHAT = re.compile('채팅|메신저|문자|단톡')
n = 0
for f in sorted(glob.glob(f'{R}/data/review/write/shadow_20261203/final/*.json')):
    d = json.load(open(f, encoding='utf-8')); eid = d['id']; lv = int(eid[1])
    theme = open(f'{R}/tools/prompts/ep/{eid}.md', encoding='utf-8').readline().split('|')[1].split(None, 1)[1].strip()
    pairs = lambda s: {k.strip(): v.strip() for k, v in (x.split('=', 1) for x in s.split(';') if '=' in x)}
    keys = [(a.strip(), b.strip()) for a, b in (x.split('=', 1) for x in d['key'].split(';') if '=' in x)]
    chat = bool(CHAT.search(d['where'])); used = set(); turns = []
    for t in d['turns']:
        note = ''
        for a, b in keys:
            if a not in used and a in t['ar']: note = f'{a} = {b}'; used.add(a); break
        o = {'num': t['num'], 'speaker': t['speaker'], 'ar': t['ar'], 'rd': t['rd'], 'ko': t['ko'], 'note': note, 'tags': [], 'new': [], 'lemmas': []}
        if chat: o['ui'] = 'bubble'; o['at'] = t.get('at', '')
        em = t.get('emotion') or ['neutral']; o['emotion'] = em[0] if isinstance(em, list) else em
        for k in ('ar_f', 'rd_f', 'ko_f'):
            if t.get(k) and t[k] != t[k[:2]]: o[k] = t[k]
        turns.append(o)
    out = {'id': eid, 'region': f'R{lv}', 'level': lv, 'island': ISL[theme], 'kind': 'chat' if chat else 'long', 'variety': 'ar_EG',
           'title': d['title'], 'emoji': d['emoji'], 'scene': d['scene'], 'where': d['where'], 'speakers': pairs(d['cast']), 'gender': pairs(d['gender']),
           'twist': int(d['twist']) if str(d['twist']).isdigit() else 0, 'expressions': [a for a, _ in keys], 'turns': turns}
    p = f"{R}/app/assets/data/dialogues/R{lv}/{ISL[theme]}/{eid}.json"; os.makedirs(os.path.dirname(p), exist_ok=True)
    json.dump(out, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1); n += 1
print('앱 편 파일', n)

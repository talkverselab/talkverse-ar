#!/usr/bin/python3
"""L0 「자주 쓰는 문장」 200문장(하루 20) → 음성용 편 l0_day1~10(턴 = 그날 문장 차례 1~20). 포르투갈어앱 tools/tts/l0_ep.py 와 같은 꼴.
  python3 tools/tts/l0_ep.py   → data/tts/sense_ep/l0_dayN.json(회화 꼴, ttslib.EP 가 읽음) + data/tts/plan/l0_dayN.json
- 앱은 speakL0 로 편 l0_day<N> 의 줄을 문장 글자(text)로 찾는다 — 턴 번호에 기대지 않음.
- 모든 줄이 학습자 말(A): 남성판 am · 여성판 af(여자가 말할 때 달라지는 문장은 ar_f). 감정은 전부 neutral(따라 말하기용)."""
import json, os
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
src = json.load(open(f'{R}/app/assets/data/sentences/ar_l0_sentences.json', encoding='utf-8'))
os.makedirs(f'{R}/data/tts/sense_ep', exist_ok=True); os.makedirs(f'{R}/data/tts/plan', exist_ok=True)
total = nf = 0
for day, st in enumerate(src['sets'], 1):
    ep = f'l0_day{day}'; turns, plan = [], {}
    for n, s in enumerate(st['sentences'], 1):
        t = {'num': n, 'speaker': 'A', 'ar': s['ar'], 'rd': s.get('rd', ''), 'ko': s['ko'], 'sid': s['id']}
        T = {'segs': [['neutral', s['ar']]]}
        if s.get('ar_f') and s['ar_f'] != s['ar']:
            t.update({k: s[k] for k in ('ar_f', 'rd_f', 'ko_f') if s.get(k)}); T['segs_f'] = [['neutral', s['ar_f']]]; nf += 1
        turns.append(t); plan[str(n)] = T
    json.dump({'id': ep, 'title': f'L0 자주 쓰는 문장 {day}일차', 'speakers': {'A': '나'}, 'turns': turns},
              open(f'{R}/data/tts/sense_ep/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'ep': ep, 'cast': {}, 'turns': plan}, open(f'{R}/data/tts/plan/{ep}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    total += len(turns); print(ep, len(turns), '줄')
print('합계', total, '여자판', nf)

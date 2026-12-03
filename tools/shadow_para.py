#!/usr/bin/env python3
"""새 회화의 줄마다 바꿔 말한 문장 2개를 GB10 젬마(gemma4:31b-it-qat)에게 받는다(사용자 12-03, uk 전달).
  python3 tools/shadow_para.py [--watch] [<id>...]   json/<id>.json → para_raw/<id>.json   (한 번에 한 편, 제한 30분, 실패하면 5분 뒤 다시 — 세 번까지)
  --watch = 새 json 이 생길 때까지 기다리며 계속(STOP 파일이 생기면 멈춤). 챗리쉬가 쓰는 서버라 모델·설정은 건드리지 않는다."""
import json, sys, time, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]; D = ROOT / 'data/review/write/shadow_20261203'; OUT = D / 'para_raw'; OUT.mkdir(exist_ok=True)
URL = 'http://100.84.94.23:11434/api/chat'
SYS = ('You are a native speaker of Egyptian Arabic (Cairo). For each numbered line of the dialogue, write 2 paraphrases: '
       'the same meaning, the same speaker, the same tone and politeness, the same difficulty level, natural spoken Cairo Arabic (not Modern Standard Arabic), '
       'about the same length, no vowel marks (tashkeel), Arabic script only. Keep the placeholder {name} unchanged if it appears. '
       'Keep the gender of the speaker and the listener as in the original line. '
       'Answer with JSON only: {"1": ["...", "..."], "2": ["...", "..."], ...} with one key per line number.')
log = lambda *a: print(time.strftime('%H:%M:%S'), *a, flush=True)


def ask(ep):
    who = ep.get('cast', '') + ' / ' + ep.get('gender', '')
    lines = '\n'.join(f"{t['num']}. {t['speaker']}: {t['ar']}" for t in ep['turns'])
    body = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'options': {'temperature': 0.7, 'num_ctx': 4096},
            'messages': [{'role': 'system', 'content': SYS}, {'role': 'user', 'content': f"Speakers: {who}\nScene: {ep.get('scene', '')}\n\n{lines}"}]}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {'Content-Type': 'application/json'})
    txt = json.load(urllib.request.urlopen(req, timeout=1800))['message']['content'].strip()
    a, b = txt.find('{'), txt.rfind('}')
    return json.loads(txt[a:b + 1])


def main():
    watch = '--watch' in sys.argv; ids = [x for x in sys.argv[1:] if x != '--watch']
    while True:
        todo = [p.stem for p in sorted((D / 'json').glob('*.json')) if (not ids or p.stem in ids) and not (OUT / p.name).exists()]
        if not todo:
            if not watch or (D / 'STOP').exists(): break
            time.sleep(60); continue
        for eid in todo:
            if (D / 'STOP').exists(): log('STOP'); return
            ep = json.loads((D / 'json' / f'{eid}.json').read_text(encoding='utf-8'))
            for k in range(3):
                try:
                    t0 = time.time(); r = ask(ep)
                    (OUT / f'{eid}.json').write_text(json.dumps(r, ensure_ascii=False, indent=1), encoding='utf-8')
                    log(eid, '줄', len(r), f'{time.time() - t0:.0f}초'); break
                except Exception as e:
                    log(eid, '실패', k + 1, repr(e)[:120]); time.sleep(300)
    log('끝')


if __name__ == '__main__':
    main()

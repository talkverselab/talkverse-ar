#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py          # 검사하고 묶음을 쓴다

검사: 원본(data/i18n/ui_src.json)에 없는 키는 버리고, 자리표가 원문과 다른 틀·한글이 남은 번역은 빼고 알린다(앱에서는 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]} — 틀은 긴 것부터(먼저 맞는 것을 쓴다).
새 문구가 생기면 tools/i18n/extract_ui.py → 빠진 키만 번역해 tr/<코드>.json 에 더함 → 이 도구 → tools/script_publish.py --publish.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')
ANY = re.compile(r'\{[^{}]*\}')


def main():
    EXTRA = json.loads((ROOT / 'data/i18n/extra.json').read_text(encoding='utf-8'))
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    S, T = set(src['s']), set(src['t'])
    out_dir = ROOT / 'assets/data/i18n'
    out_dir.mkdir(parents=True, exist_ok=True)
    for p in sorted(glob.glob(str(ROOT / 'data/i18n/tr/*.json'))):
        code = Path(p).stem
        d = json.loads(Path(p).read_text(encoding='utf-8'))
        # 문장에도 자리표가 있다(trf 틀) — 원문과 다르면 뺀다
        s = {k: v for k, v in d.get('s', {}).items()
             if k in S and v and not HAN.search(v) and v != k and sorted(PH.findall(k)) == sorted(PH.findall(v))}
        for k, m in EXTRA.items():   # 코드 식 안에 있어 뽑히지 않는 문구(data/i18n/extra.json) + 지금 코드에는 없지만 깔린 옛 앱이 쓰는 문구(「그림 준비 중」 = 빌드 111 까지) — 빼면 옛 앱에 한국어로 나온다
            if code in m: s[k] = m[code]
        badp = sum(1 for k, v in d.get('s', {}).items() if k in S and v and sorted(PH.findall(k)) != sorted(PH.findall(v)))
        t, bad = [], 0
        for k, v in d.get('t', {}).items():
            if k not in T or not v: continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                bad += 1; continue
            t.append([k, v])
        t.sort(key=lambda x: -len(PH.sub('', x[0])))
        # 학습 자료의 이름 틀({name} 문장)도 함께 — 빌드 111 까지는 영어 뜻풀이의 틀을 먼저 써서, 화면 문구 묶음에 있어야 고른 언어로 나온다(12-26)
        have, names = {x[0] for x in t}, []
        for q in sorted((ROOT / f'data/i18n/content_tr/{code}').glob('*.json')):
            for k, v in json.loads(q.read_text(encoding='utf-8')).items():
                k0, v0 = k.replace('{name}', '{0}'), v.replace('{name}', '{0}')
                if '{name}' not in k or not v or k0 in have or HAN.search(v) or sorted(ANY.findall(k)) != sorted(ANY.findall(v)): continue
                have.add(k0); names.append([k0, v0])
        t += names
        han = sum(1 for k, v in d.get('s', {}).items() if k in S and v and HAN.search(v))
        (out_dir / f'{code}.json').write_text(json.dumps({'s': s, 't': t}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
        print(f'{code}: 문장 {len(s)}/{len(S)} · 틀 {len(t) - len(names)}/{len(T)} · 이름 틀 {len(names)} · 뺀 틀 {bad} · 자리표 달라 뺀 문장 {badp} · 한글 남아 뺀 문장 {han}')


if __name__ == '__main__':
    main()

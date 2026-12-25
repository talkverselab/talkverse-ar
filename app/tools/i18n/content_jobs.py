#!/usr/bin/env python3
"""뜻풀이 번역 일감 — 빠진 것만 묶음으로 나누고, 번역 에이전트의 답을 검사해 원고에 합친다.

  python3 tools/i18n/content_jobs.py split <코드>          # data/i18n/content_chunks/<코드>/part_NN.json
  python3 tools/i18n/content_jobs.py check <코드> [NN …]   # part_NN.out.json 검사(합치지 않음)
  python3 tools/i18n/content_jobs.py merge <코드>          # 검사에 통과한 항목을 content_tr/<코드>/<갈래>.json 에 합친다
  python3 tools/i18n/content_jobs.py status                # 언어마다 남은 수

part_NN.json = [{"i": 번호, "area": 갈래, "ko": 원문, "ar": 아랍어}], part_NN.out.json = {"번호": 번역}.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
I18N = ROOT / 'data/i18n'
AREAS = ['sentences', 'grammar', 'cliff', 'vocab', 'dialogues', 'chips']
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')
SIZE = 400
CODES = ['en', 'ja', 'zh-Hant', 'es', 'pt', 'de', 'fr', 'it', 'nl', 'vi', 'th', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn']


def load(p, default):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else default


def ph(x):
    # {낱말|번호} 색칠 표시는 낱말이 번역되므로 번호만 견준다
    return sorted('|' + m.rsplit('|', 1)[1] if '|' in m else m for m in PH.findall(x))


def missing(code):
    out, done = [], set()   # 번역은 갈래를 가리지 않고 한 벌로 묶이므로(pack_content) 어느 갈래에든 있으면 된 것
    for a in AREAS: done |= set(load(I18N / f'content_tr/{code}/{a}.json', {}))
    for a in AREAS:
        out += [{'area': a, **r} for r in load(I18N / f'content_src/{a}.json', []) if r['ko'] not in done]
    return out


def split(code):
    d = I18N / f'content_chunks/{code}'
    d.mkdir(parents=True, exist_ok=True)
    for p in d.glob('part_*'):
        p.unlink()
    rows = [{'i': i, **r} for i, r in enumerate(missing(code))]
    n = 0
    for n, k in enumerate(range(0, len(rows), SIZE), 1):
        (d / f'part_{n:02}.json').write_text(json.dumps(rows[k:k + SIZE], ensure_ascii=False, indent=0), encoding='utf-8')
    print(f'{code}: 빠진 {len(rows)} → 묶음 {n}')


def checked(code, p):
    """(통과 항목, 문제 목록)"""
    rows = json.loads(p.read_text(encoding='utf-8'))
    o = p.with_name(p.stem + '.out.json')
    if not o.exists():
        return [], [f'{o.name} 없음']
    try:
        ans = json.loads(o.read_text(encoding='utf-8'))
    except ValueError as e:
        return [], [f'{o.name} JSON 오류 {e}']
    ok, bad = [], []
    for r in rows:
        v = ans.get(str(r['i']))
        if v is None: bad.append(f'{r["i"]} 빠짐')
        elif not isinstance(v, str): bad.append(f'{r["i"]} 글 아님')
        elif v and HAN.search(PH.sub('', v)): bad.append(f'{r["i"]} 한글 남음: {v[:40]}')
        elif v and ph(r['ko']) != ph(v): bad.append(f'{r["i"]} 자리표 다름: {r["ko"][:40]} → {v[:40]}')
        else: ok.append((r, v))
    # 번호가 밀린 답 잡기: 서로 다른 긴 원문에 같은 번역이 잇따르면 알린다
    for (r1, v1), (r2, v2) in zip(ok, ok[1:]):
        if v1 and v1 == v2 and len(r1['ko']) > 15 and r1['ko'] != r2['ko']:
            bad.append(f'{r1["i"]}·{r2["i"]} 같은 번역(밀림 의심): {v1[:40]}')
    return ok, bad


def main():
    cmd = sys.argv[1]
    if cmd == 'status':
        for c in CODES:
            print(c, len(missing(c)), end=' · ')
        print()
        return
    code = sys.argv[2]
    if cmd == 'split':
        return split(code)
    parts = sorted(p for p in (I18N / f'content_chunks/{code}').glob('part_??.json'))
    if sys.argv[3:]:
        parts = [p for p in parts if p.stem[5:] in [f'{int(x):02}' for x in sys.argv[3:]]]
    add, total = {}, 0
    for p in parts:
        ok, bad = checked(code, p)
        print(f'{p.stem}: 통과 {len(ok)} · 문제 {len(bad)}')
        for b in bad[:15]: print('  ', b)
        for r, v in ok: add.setdefault(r['area'], {})[r['ko']] = v
        total += len(ok)
    if cmd == 'merge':
        d = I18N / f'content_tr/{code}'
        d.mkdir(parents=True, exist_ok=True)
        for a, m in add.items():
            cur = load(d / f'{a}.json', {})
            cur.update(m)
            (d / f'{a}.json').write_text(json.dumps(cur, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{code}: {total} 합침 · 남음 {len(missing(code))}')


if __name__ == '__main__':
    main()

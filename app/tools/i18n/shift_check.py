#!/usr/bin/env python3
"""뜻풀이 번역의 한 칸 밀림 찾기 — 원문 차례(content_src, 갈래 차례)대로 놓고, 줄 k 의 번역 길이가
영어 번역(content_tr/en) 줄 k 보다 줄 k±1 에 더 잘 맞는 구간이 이어지면(12줄 창) 밀림 후보로 적는다.

  python3 tools/i18n/shift_check.py <코드>...
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
I18N = ROOT / 'data/i18n'
AREAS = ['sentences', 'grammar', 'cliff', 'vocab', 'dialogues']


def load(p):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}


def check(code):
    rows = [(a, r['ko']) for a in AREAS for r in json.loads((I18N / f'content_src/{a}.json').read_text(encoding='utf-8'))]
    en = {a: load(I18N / f'content_tr/en/{a}.json') for a in AREAS}
    tr = {a: load(I18N / f'content_tr/{code}/{a}.json') for a in AREAS}
    ref = [en[a].get(k) for a, k in rows]
    out = [tr[a].get(k) for a, k in rows]
    ks = [i for i in range(len(rows)) if ref[i] and out[i]]
    ratio = sum(len(out[k]) for k in ks) / max(1, sum(len(ref[k]) for k in ks))

    def err(k, j):
        if not (0 <= j < len(rows)) or not ref[j]: return 9
        return abs(len(out[k]) - ratio * len(ref[j])) / (ratio * len(ref[j]) + 8)

    W, runs, last = 12, [], -99
    for i in range(1, len(ks) - W - 1):
        w = ks[i:i + W]
        if w[-1] - w[0] != W - 1: continue
        own = sum(err(k, k) for k in w)
        sh = min(sum(err(k, k + d) for k in w) for d in (-1, 1))
        if sh < own * 0.6 and own > W * 0.25:
            if w[0] <= last + 1 and runs: runs[-1] = (runs[-1][0], w[-1])
            else: runs.append((w[0], w[-1]))
            last = w[-1]
    print(code, f'{len(ks)}줄', '밀림 후보', [(a, b, rows[a][0]) for a, b in runs] or '없음')
    return runs


if __name__ == '__main__':
    for c in sys.argv[1:]: check(c)

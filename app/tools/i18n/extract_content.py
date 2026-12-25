#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — assets/data 의 한국어 뜻풀이·설명을 번역 원본 `data/i18n/content_src/<갈래>.json` 으로.

  python3 tools/i18n/extract_content.py

· 갈래 차례 = 배우는 차례(L0 문장 → 문법 → 절벽 단어 → 주제 낱말 → 회화). 앞 갈래에 나온 문장은 뒤 갈래에서 뺀다.
· 한글 독음(rd·read·reading 등)·도구 메모(_meta)·낱말 칩(lemmas)·제외 사유(x)는 뽑지 않는다.
· 항목 = {"ko": 한국어, "ar": 같은 칸의 아랍어(있으면 — 번역할 때 뜻을 잡는 데 쓴다)}.
· 번역 원고 data/i18n/content_tr/<코드>/<갈래>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / 'assets/data'
HAN = re.compile('[가-힣]')
VI = re.compile('[\u0600-\u06FF]')   # 아랍 글자
SKIP = {'rd', 'rd_n', 'rd_f', 'read', 'reading', '_meta', 'lemmas', 'lemmas_f', 'x', 'excl', 'approved'}
CTX = ('ar', 'tl', 'es', 'word', 'lemma', 'text', 'ar_f', 'tl_f', 'phrase', 'q', 'a')
AREAS = ['sentences', 'grammar', 'cliff', 'vocab', 'dialogues']


def blocked(o):
    # 화면에서 빼는 욕설·성적인 말(lib/core/blocked_words.dart blockedExcl 과 같은 규칙) — 번역하지 않는다(문화 점검 12-25)
    e = o.get('excl')
    return isinstance(e, str) and (e.startswith('욕설') or e.startswith('성적인 말'))


def walk(o, out, key=''):
    if isinstance(o, dict):
        if blocked(o): return
        ctx = next((o[k] for k in CTX if isinstance(o.get(k), str) and VI.search(o[k]) and not HAN.search(o[k])), '')
        for k, v in o.items():
            if k in SKIP: continue
            if isinstance(v, str):
                # 여성 학습자판 뜻(ko_f)은 여성판 아랍어(ar_f)와 짝짓는다
                c = next((o[x] for x in ('ar_f', 'tl_f') if isinstance(o.get(x), str)), ctx) if k.endswith('_f') else ctx
                if HAN.search(v): out.append((v, c))
            else:
                walk(v, out, k)
    elif isinstance(o, list):
        for v in o:
            if isinstance(v, str):
                if HAN.search(v): out.append((v, ''))
            else:
                walk(v, out, key)


def main():
    seen, dst = set(), ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    for a in AREAS:
        files = [DATA / a] if a.endswith('.json') else sorted(Path(p) for p in glob.glob(str(DATA / a / '**/*.json'), recursive=True))
        out = []
        for p in files:
            if p.name.startswith('_'): continue   # 도구 메모(_meta.json)는 화면에 안 나온다
            walk(json.loads(p.read_text(encoding='utf-8')), out)
        rows = []
        for ko, vi in out:
            if ko in seen: continue
            seen.add(ko); rows.append({'ko': ko, 'ar': vi} if vi else {'ko': ko})
        name = a.replace('.json', '')
        (dst / f'{name}.json').write_text(json.dumps(rows, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{name}: {len(rows)}문장 · {sum(len(r["ko"]) for r in rows):,}글자 · 아랍어 짝 {sum("ar" in r for r in rows)}')


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""Claude 가 쓴 새 회화(data/review/write/shadow_20261203/<id>.md, 형식 = tools/prompts/shadow_rules_ar.md)를 읽고 형식을 검사한다.
  python3 tools/shadow_parse.py [<id>...]     오류를 찍고, 통과한 편을 <같은 폴더>/json/<id>.json 으로 저장"""
import json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]; D = ROOT / 'data/review/write/shadow_20261203'
EMO = set('neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle'.split())
LINES = {'l1': (8, 8), 'l2': (8, 12), 'l3': (12, 16)}; NKEY = {'l1': 3, 'l2': 4, 'l3': 5}
TASH = re.compile('[ً-ْٰ]'); LAT = re.compile('[A-Za-z]'); AR = re.compile('[؀-ۿ]')
nrm = lambda s: re.sub(r'[\s.!?؟،,…"«»]+', ' ', s).strip()


def parse(eid):
    errs, head, turns = [], {}, []
    txt = (D / f'{eid}.md').read_text(encoding='utf-8')
    for ln in txt.splitlines():
        ln = ln.strip()
        if not ln or ln.startswith('```'): continue
        if ln.startswith('==='):
            head['id'] = ln[3:].strip(); continue
        if '|' not in ln:
            m = re.match(r'^(\w+):\s*(.*)$', ln)
            if m: head[m.group(1)] = m.group(2).strip()
            else: errs.append(f'모르는 줄: {ln[:40]}')
            continue
        c = [x.strip() for x in ln.split('|')]
        if c[0] == 'f':
            if not turns or len(c) != 4: errs.append(f'여자판 줄 꼴: {ln[:40]}'); continue
            turns[-1].update(ar_f=c[1], rd_f=c[2], ko_f=c[3]); continue
        if len(c) != 5: errs.append(f'대사 줄 꼴({len(c)}칸): {ln[:40]}'); continue
        if c[4].startswith('emotion='): c[4] = c[4][8:]      # 감정 칸은 `emotion=` 을 붙여도 빼도 받는다
        sp, at = (c[0].split('@') + [''])[:2]
        emo = c[4].split('+')
        turns.append(dict(num=len(turns) + 1, speaker=sp, at=at, ar=c[1], rd=c[2], ko=c[3], emotion=emo))
        for x in emo:
            if x not in EMO: errs.append(f'{len(turns)}줄 감정 {x}')
    lv = eid[:2]; lo, hi = LINES[lv]
    if head.get('id') != eid: errs.append(f"id {head.get('id')}")
    if not lo <= len(turns) <= hi: errs.append(f'줄 수 {len(turns)}(기대 {lo}~{hi})')
    for k in ('title', 'emoji', 'scene', 'where', 'cast', 'gender', 'twist', 'key', 'dict'):
        if not head.get(k): errs.append(f'{k} 없음')
    body = ' '.join(nrm(t['ar']) for t in turns)
    keys = [k.split('=')[0].strip() for k in head.get('key', '').split(';') if k.strip()]
    if len(keys) < NKEY[lv]: errs.append(f'key {len(keys)}개(기대 {NKEY[lv]})')
    for k in keys:
        if nrm(k) not in body: errs.append(f'key 가 대사에 없음: {k}')
    for s in [x.strip() for x in head.get('dict', '').split(' ; ') if x.strip()]:
        if nrm(s) not in body: errs.append(f'dict 가 대사에 없음: {s[:30]}')
    for t in turns:
        for k in ('ar', 'ar_f'):
            v = t.get(k)
            if v is None: continue
            if TASH.search(v): errs.append(f"{t['num']}줄 모음 부호")
            if LAT.search(v.replace('{name}', '')): errs.append(f"{t['num']}줄 아랍어 칸에 로마자")
            if not AR.search(v): errs.append(f"{t['num']}줄 아랍어 없음")
        for k in ('rd', 'rd_f'):
            v = t.get(k)
            if v and (LAT.search(v.replace('{name}', '')) or re.search(r'\d', v) or AR.search(v)): errs.append(f"{t['num']}줄 독음에 한글 아닌 글자: {v[:20]}")
        if not t['ko']: errs.append(f"{t['num']}줄 뜻 없음")
    sp = {t['speaker'] for t in turns}
    if 'A' not in sp: errs.append('화자 A 없음')
    return dict(head, turns=turns), errs


def main():
    ids = sys.argv[1:] or sorted(p.stem for p in D.glob('l?_??.md'))
    (D / 'json').mkdir(exist_ok=True); bad = 0
    for eid in ids:
        ep, errs = parse(eid)
        if errs:
            bad += 1; print(eid, *errs, sep='\n  ')
        else:
            (D / 'json' / f'{eid}.json').write_text(json.dumps(ep, ensure_ascii=False, indent=1), encoding='utf-8')
    print(f'편 {len(ids)} · 통과 {len(ids) - bad} · 오류 {bad}')


if __name__ == '__main__':
    main()

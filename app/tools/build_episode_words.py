#!/usr/bin/env python3
"""회화 편마다의 새 낱말 → assets/data/vocab/episode_words.json (회화 앞 「새 단어」 화면 · 회화 줄의 줄 긋기).

  python3 tools/build_episode_words.py             # 만든다
  python3 tools/build_episode_words.py --list      # 뺀 낱말·단어 표에 없는 낱말도 보여 준다

새 낱말 = 편을 배우는 차례(회화 단계 → 커리큘럼 차례 → 편 id)로 훑어 처음 나오는 내용어(턴의 lemmas) 가운데 절벽 단어 표에 있고 L0(1~60위)이 아닌 것.
표에는 철자만 적는다 — 읽기·뜻은 앱이 cliff/words_ar.json 에서 찾으므로 단어 표를 고쳐도 여기는 그대로다.
뺌: 단어 표에 없는 낱말 · 「제외」 낱말 · 한 칸에 소리나 뜻이 다른 낱말이 섞인 것 · 문장 속 뜻이 표의 뜻과 다른 것(SKIP, 다른 편에서는 맞으면 MOVE).
회화나 단어 표를 고쳤으면 다시 돌리고, 처음 나오는 문장에서 뜻이 맞는지 눈으로 볼 것(test/episode_words_test.dart 가 꼴만 견준다).
"""
import collections
import glob
import json
import re
import sys
from pathlib import Path

DATA = Path(__file__).resolve().parents[1] / 'assets/data'
L0 = 60

# 한 칸에 소리·뜻이 다른 낱말이 섞임(읽기가 둘인 것은 아래에서 저절로 빠진다)
MIXED = {'مية': '물 / 100', 'عربي': '아랍의 / 차', 'مال': '무슨 일 / 돈', 'عام': '해(년) / 일반적'}
# 회화에서는 굳은 말이나 다른 뜻으로만 나옴
SKIP = {
    'سمح': '「لو سمحت」(부탁해요)로만 나옴', 'نهار': '「يا نهار أبيض」(세상에)로만 나옴', 'دم': '「دمك خفيف」(웃긴다)로만 나옴',
    'شيخ': '감탄 「يا شيخ」로만 나옴', 'حكم': '섣불리 판단하다', 'عاملة': '만든(남) + 그것', 'نظر': '「في نظرها」(그 사람 눈에는)',
    'شرف': '「تشرفنا」(반갑습니다)', 'نور': '「نورت」(와 줘서 고마워) 인사', 'حلاوة': '감탄 「يا حلاوة」', 'قضية': '문제', 'لحم': '「على لحم بطننا」(빈속으로)',
    'موت': '좋아 죽다 / 엄청', 'حارس': '골키퍼', 'شعرة': '「شعري」(내 머리) — شعر 로 배움', 'بقا': '「بقالي」(~째)', 'عيني': '「عينيا」(알았어)',
}
# 처음 나오는 문장에서는 뜻이 달라, 표의 뜻으로 쓰인 편에서 소개
MOVE = {
    'ذوق': 'l2_25', 'درس': 'l1_33', 'طلع': 'l2_11', 'أهل': 'l2_26', 'قلق': 'r2_love_c3', 'أبيض': 'l2_08',
    'رأس': 'l2_15', 'كبر': 'l3_13', 'واخد': 'l3_15', 'خفيف': 'r5_work_b1',
}


def key(w):   # 앱 WordLookup.key 와 같은 맞춤
    w = re.sub('[\u064B-\u0652\u0670\u0640]', '', w)
    return re.sub('[أإآ]', 'ا', w).replace('ى', 'ي').replace('ة', 'ه').strip()


def main():
    exact, by_key = {}, {}
    for w in json.loads((DATA / 'cliff/words_ar.json').read_text(encoding='utf-8'))['words']:
        if w.get('excl') or w['word'].startswith('ـ') or not w['ko']: continue
        exact.setdefault(w['word'], w)
        by_key.setdefault(key(w['word']), w)
    eps = {}
    for p in glob.glob(str(DATA / 'dialogues/R[0-5]/*/*.json')):
        d = json.loads(Path(p).read_text(encoding='utf-8'))
        eps[d['id']] = d
    cur = [i for s in json.loads((DATA.parent / 'curriculum_ar.json').read_text(encoding='utf-8'))['stages'] for i in s['dialogueIds']]
    order = sorted(eps, key=lambda i: (eps[i]['region'], cur.index(i) if i in cur else len(cur), i))

    out, seen, moved = {}, set(), set()
    dropped, missing = {}, collections.Counter()
    for i in order:
        out[i] = []
        for t in eps[i]['turns']:
            for l in t['lemmas']:
                w = exact.get(l[1]) or by_key.get(key(l[1]))
                if w is None:
                    missing[l[1]] += 1
                    continue
                word = exact[w['word']]['word']
                if word in seen or w['rank'] <= L0: continue
                why = MIXED.get(word) or SKIP.get(word) or (f"읽기 {w['reading']}" if '/' in w['reading'] else None)
                if why:
                    dropped[word] = f"{w['ko']} — {why}"
                elif MOVE.get(word, i) != i:
                    continue
                else:
                    moved.add(word)
                    out[i].append(word)
                seen.add(word)
    lost = set(MOVE) - moved
    if lost: sys.exit(f'MOVE 의 편에 낱말이 없음: {lost}')
    unused = (set(MIXED) | set(SKIP)) - set(dropped)
    if unused: print('이제 필요 없는 MIXED·SKIP:', unused)
    (DATA / 'vocab/episode_words.json').write_text(json.dumps(
        {'_meta': '회화 편마다의 새 낱말(단어 표 철자) · tools/build_episode_words.py', 'episodes': dict(sorted(out.items()))},
        ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    n = [len(v) for v in out.values()]
    print(f'편 {len(n)}(새 낱말 있음 {sum(map(bool, n))}) · 새 낱말 {sum(n)} · 가장 많은 편 {max(n)} · 뜻이 갈려 뺌 {len(dropped)} · 단어 표에 없음 {len(missing)}')
    if '--list' in sys.argv:
        for w, why in dropped.items(): print('뺌', w, why, sep='\t')
        for w, c in missing.most_common(): print('없음', w, c, sep='\t')


if __name__ == '__main__':
    main()

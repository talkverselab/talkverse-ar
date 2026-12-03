#!/usr/bin/env python3
"""uk 화면 문구 번역표(~/talkverse/_shared/menu/)를 번역 원고 data/i18n/tr/<코드>.json 에 맞춘다.

  python3 tools/i18n/apply_menu.py      # 그다음 pack_ui.py → script_publish.py --publish

원문(한국어)이 같으면 표의 번역으로 바꾼다. shared 먼저, app/ar 가 이긴다.
표의 값이 "" 인 것(일부러 비움)과 표에 없는 문구는 지금 번역을 그대로 둔다.
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TABLE = Path.home() / 'talkverse/_shared/menu'
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')


def main():
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    for p in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
        tab = {}
        for f in (TABLE / 'shared' / p.name, TABLE / 'app/ar' / p.name):
            tab.update(json.loads(f.read_text(encoding='utf-8')))
        d = json.loads(p.read_text(encoding='utf-8'))
        changed, bad = 0, []
        for kind in ('s', 't'):
            for k in src[kind]:
                v = tab.get(k)
                if not v or v == d[kind].get(k):
                    continue
                if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                    bad.append(k)
                    continue
                d[kind][k] = v
                changed += 1
        p.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{p.stem}: 바꿈 {changed} · 자리표/한글 문제로 둠 {len(bad)} {bad[:3]}')


if __name__ == '__main__':
    main()

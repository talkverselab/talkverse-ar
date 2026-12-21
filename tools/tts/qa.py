#!/usr/bin/env python3
"""생성된 문장 조각을 받아쓰기로 검사하고, 나쁜 조각의 재생성 작업을 만든다(mlx-whisper 필요, 받아쓰기 language ar).
  python qa.py <wav폴더> <편id>... [--jobs <moss_jobs.json>]   결과는 <wav폴더>/qa.json 에 쌓인다(조각 → sim·dur·tries·ok)
아랍 글자만 견준다(모음 부호·띄어쓰기·문장부호 무시, أ/إ/آ→ا·ى→ي·ة→ه). 나쁨 = 비슷함 0.85 미만 또는 길이가 글자 수에 견줘 지나치게 길거나 짧음.
재생성본은 PC 의 out/retake/<편>/<조각>.t<N>.wav — 받아 온 뒤 다시 돌리면 가장 잘 나온 판을 본 파일로 고른다. 세 번 해도 나쁘면 가장 나은 판을 쓰고 qa.json 에 ok=false 로 남긴다."""
import difflib, glob, json, os, re, shutil, subprocess, sys
import mlx_whisper
import ttslib as L
M = 'mlx-community/whisper-large-v3-turbo'
AL = str.maketrans({'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ى': 'ي', 'ة': 'ه', 'ؤ': 'و', 'ئ': 'ي'})
norm = lambda s: re.sub(r'[^\u0621-\u063A\u0641-\u064A]', '', s.translate(AL))   # 아랍어: 모음 부호·문장부호를 떼고 알리프·타마르부타 등을 하나로 견준다
TRIES = int(os.environ.get('TTS_TRIES', '3'))   # 재생성 한도. 나중에 더 만들 때 6 으로 올린다(tries 를 0 으로 돌리지 말 것 — PC 는 있는 t1~t3 을 건너뛰어 옛 파일이 다시 온다)


def dur(f):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)


def peak(f):
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'volumedetect', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'max_volume: (-?[\d.]+) dB', o)
    return float(m.group(1)) if m else -99.0


def voiced(f, d):
    """끝에 붙은 무음을 뺀 길이 — MOSS 는 짧은 낱말 뒤에 2초 남짓 무음을 붙여 내서(아랍어 إزيك 0.4초+무음 2초) 길이 검사가 멀쩡한 조각을 떨어뜨렸다(11-23)."""
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'silencedetect=n=-40dB:d=0.2', '-f', 'null', '-'], capture_output=True, text=True).stderr
    st, en = re.findall(r'silence_start: ([\d.]+)', o), re.findall(r'silence_end: ([\d.]+)', o)
    return float(st[-1]) if st and en and len(st) == len(en) and float(en[-1]) >= d - 0.05 else d


def score(f, text):
    w = norm(text); d = dur(f)
    if d > 0:
        d = voiced(f, d)
    if d <= 0 or peak(f) < -30:            # 거의 무음으로 나온 조각(생성 실패)
        return 0.0, d
    if d > 2.2 + 0.2 * len(w) or d < 0.03 * len(w):
        return 0.0, d
    if len(w) <= 4:                       # 네 글자까지는 받아쓰기를 믿을 수 없다 — 길이만 본다
        return (1.0 if d <= 2.0 else 0.0), d
    raw = mlx_whisper.transcribe(f, path_or_hf_repo=M, language='ar', condition_on_previous_text=False)['text']
    best = 0.0
    for g in num_variants(raw):   # 받아쓰기가 숫자(010 · 100 · ٣٠٠٠)로 적으면 아랍 글자만 남길 때 사라져 0점이 됐다 — 읽기 후보 중 가장 가까운 것(12-21, id cefa0c9 와 같은 방식)
        best = max(best, difflib.SequenceMatcher(None, w, norm(g)).ratio())
    return best, d


ONES = ['صفر', 'واحد', 'اتنين', 'تلاتة', 'اربعة', 'خمسة', 'ستة', 'سبعة', 'تمانية', 'تسعة', 'عشرة',
        'حداشر', 'اتناشر', 'تلتاشر', 'اربعتاشر', 'خمستاشر', 'ستاشر', 'سبعتاشر', 'تمنتاشر', 'تسعتاشر']
TENS = ['', '', 'عشرين', 'تلاتين', 'اربعين', 'خمسين', 'ستين', 'سبعين', 'تمانين', 'تسعين']
HUND = ['', 'مية', 'ميتين', 'تلتمية', 'ربعمية', 'خمسمية', 'ستمية', 'سبعمية', 'تمنمية', 'تسعمية']
THOU = {1: 'الف', 2: 'الفين', 3: 'تلات تلاف', 4: 'اربع تلاف', 5: 'خمس تلاف', 6: 'ست تلاف', 7: 'سبع تلاف', 8: 'تمن تلاف', 9: 'تسع تلاف', 10: 'عشر تلاف'}


def say(n):
    """수 → 카이로 말 읽기(대본이 쓰는 꼴: مية · تلات تلاف · مليون)."""
    if n < 20:
        return ONES[n]
    if n < 100:
        return TENS[n // 10] if n % 10 == 0 else f'{ONES[n % 10]} و{TENS[n // 10]}'
    if n < 1000:
        return HUND[n // 100] + ('' if n % 100 == 0 else ' و' + say(n % 100))
    if n < 1000000:
        k = n // 1000
        return THOU.get(k, f'{say(k)} الف') + ('' if n % 1000 == 0 else ' و' + say(n % 1000))
    k = n // 1000000
    return ('مليون' if k == 1 else f'{say(k)} مليون') + ('' if n % 1000000 == 0 else ' و' + say(n % 1000000))


def num_reads(s):
    """숫자 덩어리 하나 → 읽기 후보(숫자 하나씩 · 수 전체 · 앞/뒤 두 자리로 나눈 시각)."""
    c = {' '.join(ONES[int(x)] for x in s)}
    if len(s) <= 7:
        c.add(say(int(s)))
        if len(s) in (3, 4):
            c.add(say(int(s[:-2])) + ' ' + say(int(s[-2:])))
    return sorted(c)


def num_variants(raw):
    import itertools
    t = raw.translate(str.maketrans('٠١٢٣٤٥٦٧٨٩', '0123456789'))
    t = re.sub(r'(?<=\d)[.,:٬٫](?=\d)', '', t)
    parts = re.split(r'(\d+)', t)
    nums = [i for i, x in enumerate(parts) if x.isdigit()]
    if not nums or len(nums) > 4:
        return [raw]
    out = []
    for combo in itertools.product(*[num_reads(parts[i]) for i in nums]):
        q = list(parts)
        for i, r in zip(nums, combo):
            q[i] = ' ' + r + ' '
        out.append(''.join(q))
    return out[:256] + [raw]


def main():
    a = sys.argv[1:]; jobs_out = None
    if '--jobs' in a:
        i = a.index('--jobs'); jobs_out = a[i + 1]; a = a[:i] + a[i + 2:]
    wav, eps = a[0], a[1:]
    qf = f'{wav}/qa.json'; Q = json.load(open(qf, encoding='utf-8')) if os.path.exists(qf) else {}
    jobs = []; bad = 0
    for ep in eps:
        for name, voice, emo, text in L.seg_files(ep):
            k = f'{ep}/{name}'; f = f'{wav}/{k}'; q = Q.setdefault(k, {'tries': 0})
            if not os.path.exists(f):
                q.update(sim=0.0, ok=False); bad += 1; continue
            mt = int(os.path.getmtime(f))
            if q.get('text') != text:                # 대사가 바뀌었으면 옛 점수·횟수는 버린다(한국어앱이 찾은 버그, 11-23: 같은 파일 이름에 옛 점수가 남아 새 녹음을 안 봄)
                q.pop('sim', None); q['tries'] = 0; q['text'] = text
            if q.get('mtime') != mt or q.get('qv') != 2:   # 파일이 새로 만들어졌거나 채점 판이 바뀌었으면(qv 2 = 숫자 읽기 후보, 12-21) 다시 채점
                q.pop('sim', None); q['qv'] = 2
            if 'sim' not in q:
                q['sim'], q['dur'] = score(f, text); q['mtime'] = mt
            for c in sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav')):          # 받아 온 재생성본 중 더 나은 것을 본 파일로
                s, d = score(c, text)
                if s > q['sim']:
                    shutil.copy(c, f); q['sim'], q['dur'] = s, d; q['mtime'] = int(os.path.getmtime(f))
                os.remove(c)
            q['ok'] = q['sim'] >= 0.85   # 11-07 시험(0.72)이 사용자 판정 실패 → 올림(11-22)
            if not q['ok']:
                bad += 1
                if jobs_out and q['tries'] < TRIES:      # 채점만 할 때(--jobs 없음)는 횟수를 쓰지 않는다(it 65df90b)
                    q['tries'] += 1
                    jobs.append({'out': f"ar/retake/{k[:-4]}.t{q['tries']}.wav", 'text': text, **L.lang(), 'reference': f'out/ref_ar/{voice}_{emo}.wav', 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    if jobs_out:
        json.dump(jobs, open(jobs_out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'QA 편 {len(eps)} 나쁨 {bad} 재생성 {len(jobs)}')


if __name__ == '__main__':
    main()

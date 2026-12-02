import csv,json,sys,html
import math
class CL:
    """끊는 법 두 가지(끝 순위 = 문턱을 넘기 직전 순위). A = 12-01: 나머지의 60·70·80%. B = vi 12-02: 나머지의 30·60% + 그 뒤 1,200개."""
    @staticmethod
    def ends(f, start, targets):
        base, s, out, ti = sum(f[start:]), 0, [], 0
        for i in range(start, len(f)):
            s += f[i]
            while ti < len(targets) and s / base * 100 >= targets[ti]:
                out.append(i); ti += 1
        return out
    @staticmethod
    def levels(f, how='A'):
        a, b = CL.ends(f, 0, [55, 60]); (l1,) = CL.ends(f, b, [55])
        if how == 'A': l2, l3, l4 = CL.ends(f, l1, [60, 70, 80])
        else:
            l2, l3 = CL.ends(f, l1, [30, 60]); l4 = min(l3 + 1200, len(f))
        return list(zip(['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4'], [a, b, l1, l2, l3, l4]))
S=sys.argv[1]
import os,re
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import rules
CW='/Users/talkverse/corpus_work/ar_eg'
rows=list(csv.DictReader(open(CW+'/lemma_eg_clean.tsv',encoding='utf-8'),delimiter='\t'))
DROP=json.load(open(S+'/drop.json'))
f=[int(r['freq']) for r in rows]; words=[r['lemma'] for r in rows]; tot=sum(f); rank={w:i+1 for i,w in enumerate(words)}
lv=CL.levels(f); ends=[e for _,e in lv]; names=[n for n,_ in lv]+['L4 밖']
CAP=3500
bounds=[0]+ends+[CAP]
oldkey={int(r['rank']):rules.norm(r['lemma']) for r in csv.DictReader(open(CW+'/lemma_eg.tsv',encoding='utf-8'),delimiter='\t')}
info={}
for r in csv.DictReader(open('/Users/talkverse/talkverse/ar/app/assets/data/freq/lang_ar_cliff.csv',encoding='utf-8')): info.setdefault(oldkey[int(r['rank'])],(r['word'],r['reading'],r['ko']))
D=json.load(open(S+'/dlg_lem.json'))
dropped=sum(ls is None for x in D for _,ls in x['toks'])
eps=len({x['ep'] for x in D})
lines=[l for l in [[rank.get(l,10**9) for _,ls in x['toks'] if ls for l in ls] for x in D] if l]
alltok=[r for l in lines for r in l]; seen=set(alltok)
cum=[0]
for x in f: cum.append(cum[-1]+x)
T=[]
for i,n in enumerate(names):
    a,b=bounds[i],bounds[i+1]
    T.append(dict(n=n,a=a+1,b=b,cnt=b-a,share=(cum[b]-cum[a])/tot*100,cum=cum[b]/tot*100,per=(cum[b]-cum[a])/tot*100/(b-a)*100,
      know=sum(r<=b for r in alltok)/len(alltok)*100,full=sum(all(r<=b for r in l) for l in lines)/len(lines)*100,
      has=sum((k in seen) for k in range(a+1,b+1))/(b-a)*100))
json.dump({'ends':ends,'table':T,'lines':len(lines),'eps':eps,'tokens':len(alltok),'unknown':sum(r>len(f) for r in alltok),'dialogue_dropped':dropped,'dropped':DROP},open(S+'/ar_levels.json','w'),ensure_ascii=False,indent=1)
N=lambda x:f'{x:,}'
C=['c0','c1','c2','c3','c5','c6','c4']
def chart(start,cuts,labels,xmax,aria):
    base=tot-cum[start]; W,H,L,R,Tp,B=720,300,44,706,16,266
    X=lambda r:L+(r-start)/(xmax-start)*(R-L); Y=lambda p:B-p/100*(B-Tp)
    P=lambda r:(cum[r]-cum[start])/base*100
    step=max(1,(xmax-start)//600)
    o=[f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="{aria}">']
    for p in range(0,101,20): o.append(f'<line x1="{L}" x2="{R}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{L-6}" y="{Y(p)+4:.1f}" class="ax" text-anchor="end">{p}%</text>')
    edges=[start]+cuts+[xmax]
    for i in range(len(edges)-1):
        a,b=edges[i],edges[i+1]; rs=sorted(set(list(range(a,b,step))+[b]))
        pts=' '.join(f'{X(r):.1f},{Y(P(r)):.1f}' for r in rs)
        o.append(f'<polygon points="{X(a):.1f},{B} {pts} {X(b):.1f},{B}" fill="var(--{labels[i][1]})" opacity=".82"/>')
    for i,c in enumerate(cuts):
        up=18 if i%2 else 6
        o.append(f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{Y(P(c))-up-2:.1f}" y2="{B}" class="cut"/><text x="{min(X(c)+3,R-70):.1f}" y="{Y(P(c))-up-5:.1f}" class="ax lb">{N(c)}위 · {P(c):.0f}%</text>')
    rs=sorted(set(list(range(start,xmax,step))+[xmax]))
    o.append('<polyline points="'+' '.join(f'{X(r):.1f},{Y(P(r)):.1f}' for r in rs)+'" fill="none" stroke="var(--fg)" stroke-width="1.6"/>')
    for k in range(5):
        r=round(start+(xmax-start)*k/4); r=max(r,start+1) if k==0 else r
        o.append(f'<text x="{X(r if k else start):.1f}" y="288" class="ax" text-anchor="{"start" if k==0 else "end" if k==4 else "middle"}">{N(r)}위</text>')
    o.append('</svg><div class="leg">'+''.join(f'<span><span class="dot {c}"></span>{n}</span>' for n,c in labels)+'</div>')
    return '<div class="fig">'+''.join(o)+'</div>'
# 모집단(상위 N개를 100%로) × 끊는 법 — 사용자가 고를 표
cmp=[]
for pop in (len(f),5000,3000,2000):
    for how,label in (('A','나머지의 60 · 70 · 80%'),('B','나머지의 30 · 60% + 1,200개')):
        ee=[x for _,x in CL.levels(f[:pop],how)]; b=ee[-1]
        cmp.append(dict(pop=pop,how=how,label=label,ends=ee,cum=cum[b]/tot*100,know=sum(r<=b for r in alltok)/len(alltok)*100,full=sum(all(r<=b for r in l) for l in lines)/len(lines)*100))
json.dump({**json.load(open(S+'/ar_levels.json')),'compare':cmp},open(S+'/ar_levels.json','w'),ensure_ascii=False,indent=1)
ctr=''.join(f'<tr{" class=cur" if c["pop"]==len(f) and c["how"]=="A" else ""}><th>{"전체 "+N(c["pop"]) if c["pop"]==len(f) else "상위 "+N(c["pop"])}</th><td class="l">{c["label"]}</td>'+''.join(f'<td>{N(x)}</td>' for x in c['ends'])+f'<td class="grp">{c["cum"]:.1f}%</td><td>{c["know"]:.1f}%</td><td>{c["full"]:.1f}%</td></tr>' for c in cmp)
def slope():
    W,H,L,R,Tp,B=720,260,44,706,14,226; xmax=3500; bins=[(a,a+50) for a in range(0,xmax,50)]
    v=[(cum[b]-cum[a])/tot*100*2 for a,b in bins]; lo,hi=math.log10(0.05),math.log10(200)
    X=lambda r:L+r/xmax*(R-L); Y=lambda p:B-(math.log10(max(p,0.05))-lo)/(hi-lo)*(B-Tp)
    o=[f'<svg viewBox="0 0 {W} {H}" role="img" aria-label="낱말 100개당 덮는 몫">']
    for p in (0.1,1,10,100): o.append(f'<line x1="{L}" x2="{R}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{L-6}" y="{Y(p)+4:.1f}" class="ax" text-anchor="end">{p:g}</text>')
    for i,c in enumerate(ends): o.append(f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{Tp}" y2="{B}" class="cut"/><text x="{X(c)+3:.1f}" y="{Tp+10+(i%3)*12}" class="ax lb">{names[i]} 끝</text>')
    o.append('<polyline points="'+' '.join(f'{X((a+b)/2):.1f},{Y(x):.1f}' for (a,b),x in zip(bins,v))+'" fill="none" stroke="var(--c0)" stroke-width="2"/>')
    for k in range(0,xmax+1,500): o.append(f'<text x="{X(k):.1f}" y="{B+18}" class="ax" text-anchor="{"start" if k==0 else "end" if k==xmax else "middle"}">{N(max(k,1))}위</text>')
    return '<div class="fig">'+''.join(o)+'</svg></div>'
gs=slope()
old=CL.ends(f,0,[55,60,70,80])
ex=CL.ends(f,ends[1],[55,60,70,80])
g1=chart(0,old,[('1구간','c0'),('2구간','c1'),('3구간','c2'),('4구간','c3'),('그 밖','c4')],1500,'L0 포함 누적 커버율')
g2=chart(ends[1],ex,[('L1','c2'),('55~60%','c3'),('60~70%','c5'),('70~80%','c6'),('그 밖','c4')],CAP,'L0 제외 누적 커버율')
g3=chart(ends[2],ends[3:],[('L2','c3'),('L3','c5'),('L4','c6'),('L4 밖','c4')],CAP,'L0·L1 제외 누적 커버율')
bar1=''.join(f'<span class="{C[i]}" style="flex:{t["cnt"]}" title="{t["n"]} {N(t["cnt"])}개"></span>' for i,t in enumerate(T))
bar2=''.join(f'<span class="{C[i]}" style="flex:{t["share"]:.1f}" title="{t["n"]} {t["share"]:.1f}%p"><b>{t["n"] if t["share"]>4 else ""}</b></span>' for i,t in enumerate(T))
tr=''.join(f'<tr><th><span class="dot {C[i]}"></span>{t["n"]}</th><td>{N(t["a"])}~{N(t["b"])}위</td><td>{N(t["cnt"])}</td><td>{t["share"]:.1f}%p</td><td>{t["cum"]:.1f}%</td><td>{t["per"]:.2f}</td><td class="grp">{t["know"]:.1f}%</td><td>{t["full"]:.1f}%</td><td class="grp">{t["has"]:.0f}%</td></tr>' for i,t in enumerate(T))
E=html.escape; DR=DROP['dropped']
lists=[]
for i,t in enumerate(T):
    li=[]
    for r in range(t['a'],t['b']+1):
        w,rd,ko=info.get(words[r-1],(words[r-1],'',''))
        li.append(f'<li{"" if r in seen else " class=no"}><span class="rk">{r}</span><span class="ar" dir="rtl" lang="ar">{E(w)}</span>'+(f'<span class="rd">{E(rd)}</span><span class="ko">{E(ko)}</span>' if ko else '')+'</li>')
    lists.append(f'<details class="lv"><summary><span class="dot {C[i]}"></span><b>{t["n"]}</b><span class="sm">{N(t["a"])}~{N(t["b"])}위 · {N(t["cnt"])}개 · 회화에 나온 낱말 {t["has"]:.0f}%</span></summary><ul class="tiles">{"".join(li)}</ul></details>')
e=ends
page=f'''<title>아랍어 절벽구간</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Naskh+Arabic:wght@500;700&family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
<style>
/* 배치: 위에 낱말 수 대 덮는 몫 두 줄 막대, 합친 안 표, 누적 그래프 세 개, 접어 둔 구간별 낱말 타일 */
:root{{--bg:#f5f7f8;--card:#fff;--fg:#16202a;--mut:#5a6875;--line:#d8e0e6;
--c0:#c8323c;--c1:#dd7a1e;--c2:#b08a00;--c3:#1e8a70;--c4:#7c8a96;--c5:#2c6eb8;--c6:#7654b4;
--kr:"Noto Sans KR",system-ui,sans-serif;--ar:"Noto Naskh Arabic","Geeza Pro","Noto Sans KR",serif}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#11161b;--card:#1a2129;--fg:#e8eef3;--mut:#98a6b3;--line:#2b3641;--c0:#ef636b;--c1:#f09a4a;--c2:#d8b23a;--c3:#4fc3a2;--c4:#93a1ad;--c5:#6aa5e8;--c6:#aa8ae6;color-scheme:dark}}}}
:root[data-theme="dark"]{{--bg:#11161b;--card:#1a2129;--fg:#e8eef3;--mut:#98a6b3;--line:#2b3641;--c0:#ef636b;--c1:#f09a4a;--c2:#d8b23a;--c3:#4fc3a2;--c4:#93a1ad;--c5:#6aa5e8;--c6:#aa8ae6;color-scheme:dark}}
body{{background:var(--bg);color:var(--fg);font-family:var(--kr);font-size:15px;line-height:1.65;padding-block:28px 56px;padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px))}}
main{{max-width:920px;margin:0 auto;display:flex;flex-direction:column;gap:30px}}
section{{display:flex;flex-direction:column;gap:12px;min-width:0}}
h1{{font-size:28px;font-weight:900;margin:0 0 8px;text-wrap:balance}} h2{{font-size:18px;font-weight:700;margin:0;text-wrap:balance}}
p{{margin:0;max-width:64ch}} .mut{{color:var(--mut)}}
.c0{{background:var(--c0)}}.c1{{background:var(--c1)}}.c2{{background:var(--c2)}}.c3{{background:var(--c3)}}.c4{{background:var(--c4)}}.c5{{background:var(--c5)}}.c6{{background:var(--c6)}}
.bars{{display:grid;grid-template-columns:auto 1fr;gap:10px 12px;align-items:center}}
.bars .lab{{font-size:13px;color:var(--mut);white-space:nowrap}}
.bar{{display:flex;height:34px;border-radius:6px;overflow:hidden;gap:2px;min-width:0}}
.bar span{{display:flex;align-items:center;justify-content:center;min-width:3px}} .bar b{{color:#fff;font-size:12px;font-weight:700}}
.dot{{display:inline-block;width:10px;height:10px;border-radius:50%;margin-right:7px}}
.tw{{overflow-x:auto}}
table{{border-collapse:collapse;width:100%;min-width:760px;font-variant-numeric:tabular-nums}}
th,td{{padding:8px 10px;border-bottom:1px solid var(--line);text-align:right;white-space:nowrap}}
thead th{{font-size:12px;color:var(--mut);font-weight:500;vertical-align:bottom;white-space:normal}}
tbody th,th:first-child,.l{{text-align:left}} tr.cur td,tr.cur th{{font-weight:900;background:var(--card)}} tbody th{{font-weight:700}} .grp{{border-left:1px solid var(--line)}}
.lv{{border-top:1px solid var(--line);padding:10px 0}}
summary{{cursor:pointer;font-size:16px}} summary:focus-visible{{outline:2px solid var(--c3);outline-offset:3px}}
.sm{{font-size:13px;color:var(--mut);margin-left:10px}}
.tiles{{list-style:none;margin:12px 0 4px;padding:0;display:grid;grid-template-columns:repeat(auto-fill,minmax(98px,1fr));gap:8px}}
.tiles li{{background:var(--card);border:1px solid var(--line);border-radius:6px;padding:7px 8px;display:flex;flex-direction:column;min-width:0}}
.tiles li.no{{border-style:dashed}}
.rk{{font-size:10px;color:var(--mut);font-variant-numeric:tabular-nums}}
.ar{{font-family:var(--ar);font-weight:700;font-size:20px;line-height:1.5;text-align:right}}
.rd{{font-size:12px;color:var(--mut)}} .ko{{font-size:12px;overflow-wrap:anywhere}}
svg{{width:100%;height:auto;display:block}} .g{{stroke:var(--line);stroke-width:1}} .cut{{stroke:var(--fg);stroke-width:1;stroke-dasharray:3 3}}
.ax{{fill:var(--mut);font-size:11px;font-family:var(--kr)}} .lb{{fill:var(--fg);font-weight:700}}
.leg{{display:flex;flex-wrap:wrap;gap:4px 14px;font-size:13px;margin:8px 0 0}} .fig{{background:var(--card);border:1px solid var(--line);border-radius:8px;padding:12px}}
</style>
<main>
<header><h1>아랍어 절벽구간</h1>
<p class="mut">이집트 구어 대사에 나오는 말을 자주 쓰는 순서로 세우면 앞쪽 몇십 개가 절반을 넘게 차지하고, 뒤로 갈수록 한 낱말이 보태는 몫이 급하게 줄어듭니다. 같은 끊는 법을 세 번 적용해 구간을 나눴습니다. 순위는 사전 표제어 단위이고, 관사 ال · 접속사 و · 전치사 · 대명 접미(ـي, ـه, ـها) · 부정 ـش 도 각각 한 낱말로 셉니다. 활용형과 복수형은 기본형 하나로 묶었습니다. 분석만 한 것이고 앱의 구간은 아직 바꾸지 않았습니다.</p></header>
<section><h2>합친 안 — L0A · L0B · L1 · L2 · L3 · L4</h2>
<p class="mut">끝 순위는 {N(e[0])} · {N(e[1])} · {N(e[2])} · {N(e[3])} · {N(e[4])} · {N(e[5])}위입니다. 회화 칸은 지금 앱의 회화 {eps}편 {N(len(lines))}줄을 빈도표와 같은 방법으로 원형 분석해 잰 값입니다.</p>
<div class="bars"><span class="lab">낱말 수</span><div class="bar">{bar1}</div><span class="lab">덮는 몫</span><div class="bar">{bar2}</div></div>
<div class="tw"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {eps}편에서 아는 낱말(누적)</th><th>통째로 읽히는 줄(누적)</th><th class="grp">회화에 나온 구간 낱말</th></tr></thead><tbody>{tr}</tbody></table></div>
<p class="mut">「L4 밖」은 {N(e[5]+1)}~{N(CAP)}위까지만 셌습니다. 빈도표 전체는 {N(len(f))}낱말입니다. 회화 낱말 {N(len(alltok))}개 가운데 {N(sum(r>len(f) for r in alltok))}개는 빈도표에 없는 낱말입니다.</p>
<h2>세지 않은 것</h2>
<p class="mut">사전에 없는 형태 {DR['사전에 없음']['pct']}%({N(DR['사전에 없음']['types'])}종, 외국 이름 · 감탄 소리 · 오타가 대부분), 사람 이름 {DR['이름']['pct']}%({N(DR['이름']['types'])}종), 약어와 숫자 {DR['약어·숫자']['pct']}%를 뺐습니다. 합쳐 전체 대사 낱말의 {sum(v['pct'] for v in DR.values()):.1f}%입니다. 고유명사 가운데 الله · مصر 처럼 흔히 쓰는 말은 남겼습니다. 회화 쪽에서도 같은 기준으로 {N(dropped)}개(등장인물 이름, 웃음소리 등)를 뺐습니다.</p></section>
<section><h2>모집단과 끊는 법에 따른 끝 순위</h2>
<p class="mut">100%로 놓는 표의 길이(모집단)와 L2 뒤를 끊는 법을 바꿔 가며 낸 값입니다. 아직 정해지지 않았습니다. 진한 줄이 이 페이지의 나머지 표와 그래프에 쓴 값입니다. 누적과 회화 칸은 L4 끝까지 외웠을 때의 값이고, 누적은 전체 {N(len(f))}낱말 기준입니다.</p>
<div class="tw"><table><thead><tr><th>모집단</th><th class="l">L2 뒤 끊는 법</th><th>L0A 끝</th><th>L0B 끝</th><th>L1 끝</th><th>L2 끝</th><th>L3 끝</th><th>L4 끝</th><th class="grp">전체 누적</th><th>회화에서 아는 낱말</th><th>통째로 읽히는 줄</th></tr></thead><tbody>{ctr}</tbody></table></div>
<p class="mut">L0A · L0B · L1 끝은 끊는 법과 상관없이 모집단에 따라서만 달라집니다. 둘째 끊는 법은 L2와 L3을 덮는 몫이 같게 둘로 나누고, L4는 그 뒤 1,200개로 잡습니다.</p></section>
<section><h2>기울기 — 낱말 100개가 덮는 몫</h2>{gs}
<p class="mut">세로축은 그 자리의 낱말 100개가 전체 대사에서 덮는 몫(%p)이고 로그 눈금입니다. 세로 점선은 위 합친 안의 구간 끝입니다. 선이 급하게 꺾이는 자리와 구간 끝이 맞는지 볼 수 있습니다.</p></section>
<section><h2>L0 포함 — 전체 낱말로 끊기</h2>{g1}
<p class="mut">전체 누적 55 · 60 · 70 · 80%를 넘기 직전 순위가 {N(old[0])} · {N(old[1])} · {N(old[2])} · {N(old[3])}위입니다. 앞의 두 구간(1~{N(old[1])}위)이 L0A · L0B입니다. 지금 앱은 이름과 사전 밖 형태를 빼기 전 표로 68 · 101 · 216 · 512위를 쓰고 있습니다.</p></section>
<section><h2>L0 제외 — {N(e[1]+1)}위부터 남은 낱말로 다시 끊기</h2>{g2}
<p class="mut">L0를 뺀 나머지를 100%로 놓으면 55%를 넘기 직전이 {N(ex[0])}위이고, 여기가 L1 끝입니다. 같은 그래프의 60 · 70 · 80%는 {N(ex[1])} · {N(ex[2])} · {N(ex[3])}위입니다.</p></section>
<section><h2>L0 · L1 제외 — {N(e[2]+1)}위부터 남은 낱말로 다시 끊기</h2>{g3}
<p class="mut">L0와 L1을 뺀 나머지를 100%로 놓고 60 · 70 · 80%를 넘기 직전이 {N(e[3])} · {N(e[4])} · {N(e[5])}위입니다. 좁은 55~60% 구간은 L2에 합쳤습니다.</p></section>
<section><h2>구간별 낱말</h2>
<p class="mut">눌러서 펼칩니다. 독음과 뜻은 앱 단어장에 있는 낱말에만 있습니다. 점선 칸은 지금 회화 {eps}편에 한 번도 나오지 않은 낱말입니다.</p>
<div>{"".join(lists)}</div></section>
</main>
'''
open(S+'/ar_cliff_levels.html','w',encoding='utf-8').write(page)
print(ends,old,ex,len(page)//1024,'KB')
for t in T: print(t['n'],t['a'],t['b'],round(t['share'],1),round(t['cum'],1),round(t['per'],2),round(t['know'],1),round(t['full'],1),round(t['has']))

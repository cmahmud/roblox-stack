import os,sys,math
from pathlib import Path
out=Path(__file__).resolve().parent
os.chdir(out.parent)
exec(Path('refresh.py').read_text().split('def setup')[0])
data=list(csv.DictReader(open('L5b Projected items/values_by_item.csv')))
X=[int(v['newRap']) for v in data]
prices=[2500,5000,17500,50000,125000,250000,1000000]
od=[[float(x)/prices[i] for x in b.odds(i,'A',F(3,25),k)] for k in (0,100) for i in range(7)]
if 'info' in sys.argv:
 print([(len(g),min(i['referenceRap'] for i in g)) for g in b.groups]);print([[round(x*p,5) for x in a] for a,p in zip(od,prices)])
from math import log,exp
from collections import Counter
groups=[Counter(log(x) for x,v in zip(X,data) if int(v['tier'])==j) for j in range(1,8)]
def fit(par):
 l,h,s,t,u=par
 if not (5<l<h<17 and min(s,t,u)>0):return (100,)
 def f(x):return exp((x-l)*t+min(x-l,0)*(s-t)+max(x-h,0)*(u-t))
 means=[sum(f(x)*n for x,n in g.items())/sum(g.values()) for g in groups]
 r=[sum(x*y for x,y in zip(row,means)) for row in od]
 a=min(.95998/max(r[7:]),.9*sum(r[:7])/sum(x*x for x in r[:7]))
 return sum((x*a-.9)**2 for x in r[:7]),a,[round(a*x,5) for x in r],f
if 'fit' in sys.argv:
 import random
 random.seed(44)
 def search(p,power=False):
    if not power and "strict" in sys.argv:p[2]=1;p[0]=7;p[3]=1.8;p[1]=9.5
    best=fit(p)
    for n in range(4500):
        q=p.copy()
        for _ in range(random.randint(1,4)):
            j=random.randrange(5);q[j]+=random.gauss(0,.5*.001**((n%1500)/1500))
        if power:q[2:]=[q[2]]*3
        z=fit(q)
        if not power and "strict" in sys.argv and (len(z)==1 or z[1]*min(q[2],1)<exp(q[0])):continue
        if z[0]<best[0]:best,p=z,q
    print(p,best[:3],flush=True)
 search([7,10,1,1,1],True)
 search([7.7,9.5,.65,1.8,.72])
 search([7.4,9.8,.35,2,.65])
if 'fit' in sys.argv:
 for p in [[8,9,.2,3,.6],[8.1,8.8,.4,4,.6],[7.9,9,.45,3,.65],[8.2,8.6,.5,5,.6]]:search(p)
par=[7.944811837466592,9.313671586176833,.7135936735482907,2.233716398460137,.593826543217497]
def assign(par):
 _,a,r,f=fit(par)
 for v,x,item in zip(data,X,b.rows):
    assert v['assetId']==item['assetId']
    item['unitValue']=max(1,round(a*f(log(x))))
 print(a,r,len(set(X))-len(set(i['unitValue'] for i in b.rows)))
assign(par)
tb.PRICES=prices
tb.START=0
orig=tb.Lever.add_per_click
def trial(m,k=0,n=3):
 tb.Lever.add_per_click=lambda self,*args:round(m*orig(self,*args))
 runs=[tb.play(p,lever,s,(k,'cautious' if k else 'never')) for cat,p in w.build_profiles() if cat=='main' for _,seeds in w.SEED_SETS for s in list(seeds)[:n]]
 print(m,k,len(runs),w.percentile([r['resetSeconds'] or 0 for r in runs],.5)/3600,median(r['level'] for r in runs),median(r['opens'] for r in runs),[median(at(r,s) for r in runs if r['policy'] in profiles) for s in (43.35,73,88,150,3600)],flush=True)
 return runs
if 'test' in sys.argv:
 for m in [1.4,1.5,1.6,1.7,1.8,1.9,2,2.5]:trial(m)
if 'full' in sys.argv:
 for m in [2,1.95,1.96]:trial(m,0,96)
 trial(2,1,96)
def emit(name,a):
 with (out/(name+'.csv')).open('w') as stream:
    z=csv.DictWriter(stream,a[0]);z.writeheader();z.writerows(a)
if 'build' in sys.argv:
 vals,ev,_=config(None)
 values=[dict(assetId=v['assetId'],name=v['name'],tier=v['tier'],source=x,unitValue=i['unitValue']) for v,x,i in zip(data,X,b.rows)]
 pairs=sorted(set((v['source'],v['unitValue']) for v in values))
 assert len(pairs)==len(set(X)) and all(x[1]<y[1] for x,y in zip(pairs,pairs[1:]))
 cases=[]
 for i,p in enumerate(prices):
    rt=[ev(i,k)/p for k in range(101)]
    assert max(rt)==rt[-1]<=F(96,100)
    cases.append(dict(case=b.NAMES[i] if i<6 else 'Divine',price=p,baseRTP=float(rt[0]),maxRTP=float(rt[-1]),tierMin=min(vals[i]),tierMax=max(vals[i])))
 emit('values_by_item',values);emit('case_prices',cases)
 timing=[];traces=[]
 for m,k in [(1.96,1),(1.96,0),(2,0),(2.5,0)]:
    runs=trial(m,k,96)
    assert len(runs)==384 and all(r['resetSeconds'] for r in runs)
    q=lambda key:w.percentile([r[key] for r in runs],.5)
    timing.append(dict(m=m,mode='E1' if k else 'off',n=len(runs),hours=q('resetSeconds')/3600,level=q('level'),minLevel=min(r['level'] for r in runs),maxLevel=max(r['level'] for r in runs)))
    if m==1.96:traces.append([r for r in runs if r['policy'] in profiles])
 emit('timing',timing)
 click=[dict(rank=i,nextCost=500*(i+1),plain=round(1.96*orig(lever,i,False)),charged=round(1.96*orig(lever,i,True,10000))) for i in [0,1,2,5,10,20,25,50,100,200,500,1000]]
 emit('click',click)
 A,C=traces
 report=Path('report.py').read_text()
 stamps=sorted(set(s for r in A for s,v in r['trace']))
 exec(report.split('drift=[]')[0].replace('write(','emit(').replace(' y=rounded(raw(A));limits.append(y)',''' anchor=stamp
 original=rounded(raw(A))
 if limits and original<=limits[-1]:
    stamp=next(s for s in stamps if s>anchor and rounded(median(at(r,s) for r in A))>limits[-1])
 y=rounded(raw(A));limits.append(y)''').replace('d=dict(rev9','d=dict(anchor=anchor,unadjusted=original,rev9'))
 exec('def table'+report.split('def table')[1].split("Path('README.md')")[0])
 examples=[v for v in values if v['assetId'] in ['4390890198','382881237','21070012','253153907']]
 a=fit(par)[1]
 (out/'README.md').write_text(f"""# L6 original prices · detached study

Run in this folder with `python3 -I -B replay.py --fix && python3 -I -B sim.py build`. Replay temporarily writes the L5b outputs here and compares case prices, timing and thresholds byte for byte, rejecting Common 12 instead of 11. Run both commands in order. Optional seeded search with `python3 -I -B sim.py fit strict`. Offline, two jobs maximum. Verify from parent with `grep '  L6 Original prices/' SHA256SUMS.txt | shasum -a 256 -c -`.

## Valuation

L5b newRap is numeric source, retaining its projected-item choices. Equal-weight squared base RTP error against 0.90, scale limited by 0.95998 before rounding. Power search b≈0.9143 missed badly (Legendary ≈26.5%). Four log-log knots at source minimum {min(X)}, exp({par[0]}), exp({par[1]}), maximum {max(X)}. Anchor value {a} at first interior knot. Continuous power segments with exponents {par[2:]}, nearest-even integer, minimum one. Seeded heuristic with lower-segment slope guard, no global optimality claim. All {len(pairs)} distinct sources retain strict order over 1,949 items. All 101 luck levels checked. The 85% soft floor was missed. Tier ranges use original membership, so they can overlap.

{table(cases)}

{table(examples)}

## Zero start

384 trials per row, four L5b profiles, pooled nearest-rank medians. Unchanged Q3, 1B eligibility, E1 cautious buying and 0.0012 tilt. Multiply total click including earned Q3 by 1.96 then round nearest-even per tap. Charged samples assume sufficient score. Costs unchanged. The 20 base is the whole-number alternative. Base 25 is outside tolerance.

{table(click)}

{table(timing)}

## Style exception

192 collectors per mode. Exact L4b timestamps and rounded E1 medians appear as anchor and unadjusted. Repeated zeros prevent a strictly increasing literal replay. For ties only, advance to the earliest observed E1 keep time with a higher two-significant-figure rounded median. This proposed variant changes measurement times, never inserts arbitrary value gaps. Shares and jumps below use that variant. First includes initial keeps.

{table(rows)}

{table(jumps)}
""")

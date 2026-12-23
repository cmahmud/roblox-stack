import os,sys,math
from pathlib import Path
out=Path(__file__).resolve().parent
os.chdir(out.parent)
exec(Path('refresh.py').read_text().split('def setup')[0])
data=list(csv.DictReader(open('L5b Projected items/values_by_item.csv')))
X=[int(v['newRap']) for v in data]
prices=[2500,5000,17500,50000,125000,250000,1000000]
od=[[float(x)/prices[i] for x in b.odds(i,'A',F(3,25),k)] for k in (0,100) for i in range(7)]
pools=[[x for x,v in zip(X,data) if int(v['tier'])==j] for j in range(1,8)]
def solve(a):
 for i,r in enumerate(a):
    z=r[i];r[:]=[v/z for v in r]
    for j,t in enumerate(a):
        if i!=j:t[:]=[v-t[i]*u for v,u in zip(t,r)]
 return [r[-1] for r in a]
means=solve([r+[.9] for r in od[:7]])
def choices(pool,mu,width):
 s=mu*len(pool)/sum(pool)
 lo=(mu-width-.51)*len(pool)/sum(pool)
 hi=(mu+width+.51)*len(pool)/sum(pool)
 edges=sorted({(i+.5)/x for x in pool for i in range(math.floor(lo*x),math.ceil(hi*x)) if lo<(i+.5)/x<hi})
 from bisect import bisect_left
 def avg(t):return sum(round(t*x) for x in pool)/len(pool)
 points=[(a+c)/2 for a,c in zip([lo]+edges,edges+[hi])]+edges
 return [(avg(t),t) for t in points if abs(avg(t)-mu)<=width]
near=[min(choices(p,u,.1),key=lambda t:abs(t[0]-u)) for p,u in zip(pools,means)]
def err(t,i):return abs(sum(x*y[0] for x,y in zip(od[i],t))-.9)
best=max(err(near,i) for i in range(7));answer=near
inv=[solve([r+[float(i==j)] for i,r in enumerate(od[:7])]) for j in range(7)]
widths=[best*sum(map(abs,r))+1e-8 for r in zip(*inv)]
print(best,widths,list(map(len,pools)),flush=True)
options=[sorted(set(choices(p,u,h)),key=lambda t:abs(t[0]-u)) for p,u,h in zip(pools,means,widths)]
def search(t):
 n=len(t)
 if n>=3 and any(err(t,i)>best+1e-14 for i in ({3:[0,1],7:[5,6]}.get(n,[n-2]))):return
 if n==7:return t
 for v in options[n]:
    found=search(t+[v])
    if found:return found
lower=0;upper=best
for _ in range(26):
 best=(lower+upper)/2
 hit=search([])
 if hit:answer=hit;upper=best
 else:lower=best
scales=[s for _,s in answer]
print(upper,scales,flush=True)
for v,x,item in zip(data,X,b.rows):
 assert v['assetId']==item['assetId']
 item['unitValue']=max(1,round(scales[int(v['tier'])-1]*x))
tb.PRICES=prices
tb.START=0
orig=tb.Lever.add_per_click
def trial(m,k=0,n=3):
 tb.Lever.add_per_click=lambda self,*args:round(m*orig(self,*args))
 runs=[tb.play(p,lever,s,(k,'cautious' if k else 'never')) for cat,p in w.build_profiles() if cat=='main' for _,seeds in w.SEED_SETS for s in list(seeds)[:n]]
 print(m,k,len(runs),w.percentile([r['resetSeconds'] or 0 for r in runs],.5)/3600,median(r['level'] for r in runs),median(r['opens'] for r in runs),[median(at(r,s) for r in runs if r['policy'] in profiles) for s in (43.35,73,88,150,3600)],flush=True)
 return runs
def emit(name,a):
 with (out/(name+'.csv')).open('w') as stream:
    z=csv.DictWriter(stream,a[0]);z.writeheader();z.writerows(a)
if 'build' in sys.argv:
 vals,ev,_=config(None)
 values=[dict(assetId=v['assetId'],name=v['name'],tier=v['tier'],source=x,unitValue=i['unitValue']) for v,x,i in zip(data,X,b.rows)]
 pairs=sorted(set((v['source'],v['unitValue']) for v in values))
 cases=[]
 for i,p in enumerate(prices):
    rt=[ev(i,k)/p for k in range(101)]
    assert max(rt)==rt[-1]<=F(96,100)
    cases.append(dict(case=b.NAMES[i] if i<6 else 'Divine',price=p,baseRTP=float(rt[0]),maxRTP=float(rt[-1]),tierMin=min(vals[i]),tierMax=max(vals[i])))
 emit('values_by_item',values);emit('case_prices',cases)
 timing=[];traces=[]
 for m,k in [(1.93,1),(1.93,0),(1.9,0)]:
    runs=trial(m,k,96)
    assert len(runs)==384 and all(r['resetSeconds'] for r in runs)
    q=lambda key:w.percentile([r[key] for r in runs],.5)
    timing.append(dict(m=m,mode='E1' if k else 'off',n=len(runs),hours=q('resetSeconds')/3600,level=q('level'),minLevel=min(r['level'] for r in runs),maxLevel=max(r['level'] for r in runs)))
    if m==1.93:traces.append([r for r in runs if r['policy'] in profiles])
 emit('timing',timing)
 click=[dict(rank=i,nextCost=500*(i+1),plain=round(1.93*orig(lever,i,False)),charged=round(1.93*orig(lever,i,True,10000))) for i in [0,1,2,5,10,20,25,50,100,200,500,1000]]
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
 tiers=[dict(tier=c['case'],scale=str(s),minimum=c['tierMin'],maximum=c['tierMax']) for c,s in zip(cases,scales)]
 emit('tier_scales',tiers)
 inversions=sum((x-y)*(a-bv)<0 for i,(x,a) in enumerate(zip(X,[v['unitValue'] for v in values])) for y,bv in zip(X[:i],[r['unitValue'] for r in values[:i]]))
 affected=sum(r['anchor']!=r['seconds'] for r in rows)
 assert abs(timing[1]['hours']/7.361-1)<.03
 (out/'README.md').write_text(f"""# L6b detached tier study

Run sequentially here with `python3 -I -B replay.py && python3 -I -B study.py build`. L6 timing and case CSVs replay byte for byte in scratch. Common 2501 fails. Offline, no game changes.

L5b newRap, 1,949 rows. Solve the seven base equations for tier means, then bound each possible improvement by the absolute inverse matrix times the nearest rounded solution's worst error. Enumerate rounding intervals and boundaries inside those bounds and bisect the feasible maximum error, pruning completed equations. Positive scales, nearest even, minimum one. Exact 90% infeasible with integer values. Numerical minimax error {upper*100:.10f} percentage points (floating point search). All 101 levels checked, highest at 100. Strict inversions across unordered item pairs excluding ties = {inversions:,}.

{table(tiers)}

{table(cases)}

{table(examples)}

Zero start, 1B eligibility, unchanged L6 Q3 and E1 cautious policy. Round total per tap after multiplying by 1.93. Base 19, whole multiplier-of-base option 1.90 also gives 19. Charged assumes sufficient score. Pooled nearest-rank median across four profiles.

{table(click)}

{table(timing)}

192 collectors per mode. L4b timestamps, E1 median rounded to two significant figures. {affected} collisions moved to earliest later observed E1 keep with higher rounded median. Reach shares are fractions. Jumps count single keeps crossing at least three bands, including first keeps.

{table(rows)}

{table(jumps)}
""")

import sys
sys.path.insert(0,'.')
from driver import *
from collections import defaultdict
D=defaultdict(lambda:defaultdict(list))
for r in map(json.loads,open('trials.jsonl')):D[r['mythical'],r['curve'],r['buy']][r['policy'],r['block']].append(r)
assert len(D)==14
_,ev,_=config(.01)
init(825)
def rtps(k):return [float(ev(i,k)/v) for i,v in enumerate(tb.PRICES)]
assert max(rtps(100))<=.96
write('rtp',[dict(level=k,**dict(zip(b.NAMES,rtps(k)))) for k in range(101)])
write('prices',[dict(level=k+1,**{'E'+str(c):tb.prices[c][k] for c in range(1,5)}) for k in range(100)])
def pct(a,q=50,key='resetSeconds'):return w.percentile([r[key] for r in a],q/100)
S=[];A=[]
for (price,c,j),g in D.items():
 assert len(g)==48 and all(len(a)==48 for a in g.values())
 checks=[]
 for (p,l),a in g.items():
    if p in w.PLAYERS:continue
    ref=pct(g[p.split('_collect')[0]+'_collect',l],50,'quoteSeconds')
    t=pct(a,50,'quoteSeconds')
    checks.append(dict(price=price,curve=c,buy=j,profile=p,block=l,quote=t,reference=ref,timeout=sum(not r['reset'] for r in a),fail=int(t is not None and t<ref*.99)))
 assert len(checks)==40
 A.extend(checks)
 for p in [*w.PLAYERS,'all']:
    def select(data):return [r for (name,l),rs in data.items() if name in w.PLAYERS and p in ('all',name) for r in rs]
    a=select(g);base=select(D[825,0,'never'])
    d=dict(price=price,curve=c,buy=j,profile=p,total=sum(tb.prices[c]),fails=sum(x['fail'] for x in checks),timeouts=sum(x['timeout'] for x in checks),empty=sum(x['quote']==None for x in checks))
    for q in (10,50,90):
        d[f'h{q}']=pct(a,q)/3600;d[f'delta{q}']=100*(pct(a,q)/pct(base,q)-1)
    for k in (10,25,50,75,100):
        t=[r['milestones'][k-1] for r in a if r['level']>=k]
        d[f'L{k}']=w.percentile(t,.5) if t else None;d[f'miss{k}']=100*(1-len(t)/len(a))
    level=pct(a,50,'level')
    d.update(level=level,spend=median(r['spent'] for r in a),share=median(100*r['spent']/(r['clickIncome']+r['quickSaleIncome']) for r in a),after100=w.percentile([r['resetSeconds']/3600-r['milestones'][99] for r in a],.5) if j=='max-first' else None)
    rates=rtps(level)
    if price==804:rates[5]*=825/804
    d.update(peak=max(rates),**dict(zip(b.NAMES,rates)))
    S.append(d)
write('summary',S);write('shortcut_audit',A)

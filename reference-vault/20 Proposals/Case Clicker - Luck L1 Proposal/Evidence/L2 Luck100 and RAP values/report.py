import sys
sys.path.insert(0,'.')
from driver import *
from collections import defaultdict
D=defaultdict(lambda:defaultdict(list))
for r in map(json.loads,open('trials.jsonl')):D[r['scale'],r['curve'],r['buy']][r['policy'],r['block']].append(r)
def pct(a,q=50,key='resetSeconds'):return w.percentile([r[key] for r in a],q/100)
base={};L=[];R=[];A=[]
for (s,c,j),g in D.items():
 assert len(g)==48 and all(len(x)==48 for x in g.values())
 checks=[]
 for (p,l),a in list(g.items()):
    if p in w.PLAYERS:continue
    ref=pct(g[p.split('_collect')[0]+'_collect',l],50,'quoteSeconds')
    t=pct(a,50,'quoteSeconds')
    checks.append(int(t is not None and t<ref*.99))
    A.append(dict(scale=s,curve=c,buy=j,profile=p,block=l,quote=t,reference=ref,fail=checks[-1]))
 assert len(checks)==40
 for p in [*w.PLAYERS,'all']:
    a=[r for (name,l),rs in g.items() if name in w.PLAYERS and p in ('all',name) for r in rs]
    assert all(r['resetSeconds'] and r['reset']['luck']==0 and r['spent']==sum(tb.prices[c][:r['level']]) for r in a)
    d=dict(scale=s,curve=c,buy=j,profile=p,total=sum(tb.prices[c]),fails=sum(checks))
    for q in (10,50,90):
        v=pct(a,q)/3600
        if not s and not c:base[p,q]=v
        d['h'+str(q)]=v;d['delta_pct'+str(q)]=100*(v/base[p,q]-1)
    for k in (25,50,75,100):
        t=[r['milestones'][k-1] for r in a if r['level']>=k]
        d['L'+str(k)]=median(t) if t else None;d['hits'+str(k)]=len(t)
    def med(fn):return median(map(fn,a))
    d.update(level=pct(a,50,'level'),spend_pct=med(lambda r:100*r['spent']/(r['clickIncome']+r['quickSaleIncome'])),qualify_s=med(lambda r:r['times']['qualify']),peak=max(r['peak'] for r in a),gross_item_pct=med(lambda r:100*(r['quickSaleIncome']+r['unlocked'])/(r['clickIncome']+r['quickSaleIncome']+r['unlocked'])),net_item_pct=med(lambda r:100*(r['quickSaleIncome']+r['unlocked']-r['caseSpends'])/(r['cash']+r['unlocked'])),spread_ratio=(d['h90']-d['h10'])/(base[p,90]-base[p,10]))
    d.update(gross_click_pct=100-d['gross_item_pct'],dominant=d['gross_item_pct']>50,wide=d['spread_ratio']>2)
    (R if s else L).append(d)
    if p=='all':print(s,c,j,*[round(d[k] or 0,4) for k in 'h10 h50 h90 delta_pct50 L100 fails gross_item_pct spread_ratio'.split()])
write('luck100_pricing_summary',L);write('shortcut_audit',A)
if R:write('rap_sim_summary',R)

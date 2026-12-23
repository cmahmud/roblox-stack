import sys,json,csv,statistics as st
from collections import defaultdict
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from driver import w,tb,policies
D=defaultdict(list)
for r in map(json.loads,open('trials.jsonl')):
    D[r['curve'],r['buy'],r['policy'],r['seedSet']].append(r)
assert len(D)==864 and all(len(a)==48 for a in D.values())
def write(name,a):
    with open(name+'.csv','w') as out:
        writer=csv.DictWriter(out,fieldnames=list(a[0]))
        writer.writeheader();writer.writerows(a)
def quote(a):return w.percentile([r['quoteSeconds'] for r in a],.5)
summary=[];audit=[];cash=[];base={}
profiles=[p.name for p in tb.PLAYERS]
for c in range(6):
 for b in policies:
    checks=[]
    for (curve,buy,p,s),a in D.items():
        if (curve,buy)!=(c,b) or p in profiles:continue
        ref=quote(D[c,b,p.split('_collect')[0]+'_collect',s])
        t=quote(a)
        checks.append(dict(curve=c,buy=b,profile=p,block=s,quote_s=t,normal_s=ref,fail=int(t is not None and t<ref*.99)))
    assert len(checks)==40
    audit.extend(checks)
    pooled=[]
    for p in profiles+['all']:
        if p!='all':
            a=sum([D[c,b,p,s] for s,_ in w.SEED_SETS],[])
            pooled.extend(a)
        else:a=pooled
        assert all(r['resetSeconds'] and r['reset']['luck']==0 and r['spent']==sum(tb.prices.get(c,[])[:r['level']]) for r in a)
        if c==0 and b=='never':
            cash.append(dict(profile=p,**{f'min{m}':st.median(r['timeline'][i] for r in a) for i,m in enumerate([15,30,60,120,240])}))
        d=dict(curve=c,buy=b,profile=p,total_cost=sum(tb.prices.get(c,[])) if c else None,failures=sum(x['fail'] for x in checks))
        for q in (10,50,90):
            v=w.percentile([r['resetSeconds'] for r in a],q/100)/3600
            if c==0:base[p,q]=v
            d[f'p{q}_h']=v
            d[f'p{q}_change_pct']=100*(v/base[p,q]-1)
        for k in (4,8,12):
            times=[r['milestones'][k-1] for r in a if r['level']>=k]
            d[f'L{k}_h']=st.median(times) if times else None
            d[f'L{k}_miss_pct']=100*(len(a)-len(times))/len(a)
        for key in ['level','spent']:d[key]=st.median(r[key] for r in a)
        d['spend_pct']=st.median(100*r['spent']/(r['clickIncome']+r['quickSaleIncome']) for r in a)
        d['qualify_s']=st.median(r['times']['qualify'] for r in a)
        summary.append(d)
write('summary',summary);write('cash_timeline',cash);write('shortcut_audit',audit)
for r in summary:
 if r['profile']=='all' or r['buy']=='never':continue
 print(r['curve'],r['buy'][0],r['profile'],*[round(r[k],4) if r[k]!=None else '-' for k in ['p50_change_pct','L4_h','L8_h','L12_h','level','failures']])

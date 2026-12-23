from collections import defaultdict
import json,csv,statistics as st,math
data=defaultdict(list)
for r in map(json.loads,open('trials.jsonl')):
    data[r['variant'],r['seedSet'],r['policy']].append(r)
assert len(data)==384 and all(len(v)==48 for v in data.values())
def pct(rows,q,key='quoteSeconds'):
    x=sorted(r[key] for r in rows if r[key]!=None)
    return x[math.ceil(q*len(x))-1]/3600 if x else None
def write(name,rows):
    with open(name,'w') as out:
        w=csv.DictWriter(out,fieldnames=list(rows[0]))
        w.writeheader();w.writerows(rows)
audit=[];summary=[];base={}
for (v,s,p),rows in data.items():
    if rows[0]['category']=='shortcut':
        ref=pct(data[v,s,p.split('_collect')[0]+'_collect'],.5)
        t=pct(rows,.5)
        audit.append(dict(variant=v,seeds=s,policy=p,quote_h=t,ref_h=ref,fail=int(t is not None and t<.99*ref)))
for (v,s,p),rows in data.items():
    if rows[0]['category']!='main' or s!='fresh_905':continue
    a=rows+data[v,'fresh_906',p]
    assert all(r['resetSeconds'] and r['times']['qualify'] for r in a)
    checks=[r for r in audit if r['variant']==v]
    assert len(checks)==40
    d=dict(variant=v,policy=p,failures=sum(r['fail'] for r in checks))
    metrics={f'p{q}_h':pct(a,q/100,'resetSeconds') for q in (10,50,90)}
    metrics.update(qualify_s=st.median(r['times']['qualify'] for r in a),level=st.median(r['level'] for r in a),spent=st.median(r['spent'] for r in a))
    metrics.update({f'case{i+1}_pct':100*sum(r['caseCounts'][i] for r in a)/sum(r['opens'] for r in a) for i in range(7)})
    if v=='base0':base[p]=metrics
    for k,x in metrics.items():
        d[k]=x
        y=base[p][k]
        d[k+'_change_pct']=100*(x/y-1) if y else ''
    summary.append(d)
write('summary.csv',summary);write('shortcut_audit.csv',audit)
with open('table.md','w') as out:
    print('|Variant|Failures /40|Desk sell|Desk collect|Touch sell|Touch collect|\n|---|---|---|---|---|---|',file=out)
    for v in dict.fromkeys(r['variant'] for r in summary):
        a=[r for r in summary if r['variant']==v]
        print('|',v,'|',a[0]['failures'],'|',' | '.join(f"{r['p50_h']:.4f} ({r['p50_h_change_pct']:+.3f}%, {r['qualify_s_change_pct']:+.2f}%)" for r in a),'|',file=out)

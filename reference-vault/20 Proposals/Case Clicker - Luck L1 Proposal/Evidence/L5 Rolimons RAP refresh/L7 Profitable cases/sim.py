import os,sys,inspect
from pathlib import Path
out=Path.cwd()
os.chdir('..')
exec(Path('refresh.py').read_text().split('def setup')[0])
base=Path('L6b Per-tier values')
units=list(csv.DictReader(open(base/'values_by_item.csv')))
tb.START=0
tb.PRICES=[2500,5000,17500,50000,125000,250000,1000000]
orig=tb.Lever.add_per_click
src=inspect.getsource(tb.play).replace('luck=None','luck=None,firstcase=False').replace('peak=0','peak=0;opening=0;ruin=False;gain=0;history={}').replace('time_to_reward=','''if firstcase:case=next((i for i in range(6,-1,-1) if cash>=2*PRICES[i]),0 if cash>=2500 else None)
        time_to_reward=''').replace('elapsed+=time_to_reward','''elapsed+=time_to_reward
            opening+=time_to_reward
            delta=benefit[case][level]
            gain+=delta
            if level:
                history[level]=history.get(level,0)+delta''').replace('if have==0 or already_locked or rarity>=6:', 'if (have==0 and cash>=2000000) if firstcase else (have==0 or already_locked or rarity>=6):').replace('did_lock=already_locked or rarity>=6','did_lock=not firstcase and (already_locked or rarity>=6)').replace('if before>after','if not firstcase and before>after').replace('max_taps=min','''if opens and cash<2500:ruin=True
        if firstcase and cash>=2500:
            if case is None or elapsed+time_to_reward>HORIZON:break
            continue
        max_taps=min''').replace('flat=lever.add','''if firstcase:max_taps=min(max_taps,ceildiv(2500-cash,pay))
        flat=lever.add''').replace('return {"trace"','return dict(opening=opening,ruin=ruin,gain=gain,history=history),{"trace"')
exec(src,tb.__dict__)
def emit(name,a):
 with (out/(name+'.csv')).open('w') as stream:
    z=csv.DictWriter(stream,a[0]);z.writeheader();z.writerows(a)
sc=[];times=[];mix=[];luck=[]
for j,(target,t) in enumerate([(90,12),(95,38),(101,19),(103,25),(138,130)]):
 tag='S'+str(j)
 for v,r in zip(units,b.rows):
    assert v['assetId']==r['assetId']
    r['unitValue']=round(F(int(v['unitValue'])*target,90))
 tb.tilt=F(t,100)
 tb.Lever.add_per_click=lambda self,*a:round(1.93*orig(self,*a))
 _,ev,_=config(None)
 tb.benefit=[]
 for i,p in enumerate(tb.PRICES):
    a=[float(ev(i,k,tb.tilt)) for k in range(101)]
    tb.benefit.append([x-a[0] for x in a])
    sc.append(dict(scenario=tag,case=b.NAMES[i] if i<6 else 'Divine',price=p,f=target/90,t=t/10000,m=1.93,base=a[0]/p,max=a[-1]/p))
 for group in ['b','bE1','a','c']:
    firstcase=group in ['a','c']
    buy=group in ['c','bE1']
    runs=[]
    for name in (['desk_collect'] if firstcase else profiles):
     for _,seeds in w.SEED_SETS:
      for seed in list(seeds)[:(8 if firstcase and j<4 else 96)]:
       d,r=tb.play(w.PLAYERS[name],lever,seed,(1,'cautious') if buy else (0,'never'),firstcase)
       r.update(d);r['clicksec']=r['paidTaps']/float(w.PLAYERS[name].rate)
       runs.append(r)
    if group=='b':C=runs
    if group=='bE1':A=runs
    n=len(runs)
    h=[(r['resetSeconds'] or 1e9)/3600 for r in runs]
    q=lambda x:round(w.percentile(h,x),4) if w.percentile(h,x)<=48 else '>48'
    key=dict(scenario=tag,profile=group,n=n)
    times.append(dict(**key,p10=q(.1),median=q(.5),p90=q(.9),finished=sum(x<=48 for x in h),under1=sum(x<1 for x in h),minHours=min(h) if min(h)<=48 else '>48',level=median(r['level'] for r in runs)))
    total=lambda k:sum(r[k] for r in runs)
    wealth=total('cash')+total('unlocked')
    profit=total('quickSaleIncome')+total('unlocked')-total('caseSpends')
    assert profit+total('clickIncome')-total('upgradesSpent')==wealth
    mix.append(dict(**key,caseGross=profit/(profit+total("clickIncome")),caseShare=profit/wealth,clickShare=total('clickIncome')/wealth,costShare=total('upgradesSpent')/wealth,openTime=total('opening')/total('clock'),clickTime=total('clicksec')/total('clock'),ruin=total('ruin')/n,opens=total('opens')/n,divine=sum(r['caseCounts'][6] for r in runs)/total('opens')))
    spend=total('spent')
    net=total('gain')-spend
    gains=0;be=[]
    for k in range(1,101):
        gains+=sum(r['history'].get(k,0) for r in runs)
        cost=sum(sum(tb.prices[1][:min(k,r['level'])]) for r in runs)
        if cost and gains>=cost and any(r['level']>=k for r in runs):be.append(k)
    luck.append(dict(**key,meanSpend=spend/n,netPerSpent=net/spend if spend else '',firstCumulativeBE=min(be,default='none'),lastCumulativeBE=max(be,default='none'),divine100OpensToRecover=ceil(sum(tb.prices[1])/tb.benefit[6][100])))
    print(tag,group,q(.5),round(profit/wealth,3),luck[-1]['netPerSpent'],flush=True)
 for name,arr in zip(['scenarios','timing','income_mix','luck_payback'],[sc,times,mix,luck]):emit(name,arr)
report=Path('report.py').read_text()
stamps=sorted(set(s for r in A for s,v in r['trace']))
exec(report.split('drift=[]')[0].replace('write(','emit(').replace(' y=rounded(raw(A));limits.append(y)',''' anchor=stamp
 original=rounded(raw(A))
 if limits and original<=limits[-1]:
    stamp=next(s for s in stamps if s>anchor and rounded(median(at(r,s) for r in A))>limits[-1])
 y=rounded(raw(A));limits.append(y)''').replace('d=dict(rev9','d=dict(anchor=anchor,unadjusted=original,rev9'))

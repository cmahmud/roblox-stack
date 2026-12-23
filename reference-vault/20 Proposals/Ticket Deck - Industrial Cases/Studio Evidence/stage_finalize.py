import json,re,sys
from pathlib import Path
log=Path(sys.argv[1]).read_text(errors='replace')
first=int(sys.argv[2])
crop=list(map(int,sys.argv[3:7]))
shotlen=float(sys.argv[7])
defs=[]
for ln in log.splitlines():
 m=re.search(r'\[FLog::CreatorOutput\] INDCASE_(SELECT|RESULT|DONE)\s+(\d+)\s*(.*)',ln)
 if not m or int(m[2])<first:continue
 defs.append((m[1],(int(m[2])-first)/1000,m[3].strip()))
sel=dict();rewards=dict()
for t,sec,p in defs:
 name=p.split()[0] if p else ''
 if t=='SELECT':sel[name]=sec
 if t=='RESULT':rewards[name]=sec
tiers=['Common','Uncommon','Rare','Epic','Legendary','Mythical','Ultimate']
assert set(tiers)<=sel.keys() and set(tiers)<=rewards.keys(),defs
assert any(t=='DONE' for t,_,_ in defs),defs
s=[]
for i,n in enumerate(tiers):
 st=max(.05, sel[n] - (.95 if i==0 else .22))
 end=min(shotlen-.05,(sel[tiers[i+1]]-.25 if i<6 else max(sec for t,sec,_ in defs if t=='DONE')+.50))
 assert st < rewards[n] < end, (n,st,rewards[n],end,defs)
 s.append(dict(i=0,a=st,b=end,title=n+'  /  Native opening and reward',crop=crop,gain=1.35))
print(json.dumps(s,indent=2))

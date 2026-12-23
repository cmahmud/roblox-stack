import json,sys,time
from pathlib import Path
from play08 import D,N,s,run
f=D/'studio08.py'
globalns={'__name__':'local_driver'}
# Reuse official Studio helper with one connection and explicit checks per mutation.
raw=f.read_text().split('mode,*argv=args')[0]
exec(raw,globalns)
s=globalns['s'];evaluate=globalns['evaluate'];save=globalns['save']
d=s.wait(N,'Edit',8)
name='CC08 Deepwild'
def stage(n):
 text=(D/(n+'.luau')).read_text()
 mod='local root=workspace:FindFirstChild("CC08 Deepwild") or Instance.new("Folder",workspace);root.Name="CC08 Deepwild";local g=Instance.new("Folder");g.Name='+json.dumps(n)+';local install=(function()\n'+text+'\nend)(); local result=install(g);local old=root:FindFirstChild(g.Name);if old then old:Destroy() end;g.Parent=root;return {descendants=#g:GetDescendants(),result=result}'
 print('MODULE',n,evaluate(d,mod),flush=True)
for n in ('aquatic08','forest','temple','transit','elder'):stage(n)
s.G=globalns['G']+globalns['EDIT']
for n,p in {
 'CC08SoundingCaves':'aquatic08.client.luau','CC08Lanternfold':'forest.client.luau','CC08TempleServer':'temple.server.luau','CC08TempleClient':'temple.client.luau','Transit08':'transit.server.luau','CC08Elders':'elder.client.luau','CC08Seasons':'seasons.client.luau','WildlightWeather':'weather08.client.luau'
}.items():s.source(d,n,D/p,'server' if p.endswith('.server.luau') else 'client')
save(d)
for inp,out in [('aquatic08.trace.luau','aquatic08.after.json'),('qa08Transit.luau','qa08Transit.after.json'),('elder-check.luau','elder-edit.json')]:
 val=evaluate(d,(D/inp).read_text())
 (D/out).write_text(val+'\n')
 print(out,val[:1600],flush=True)


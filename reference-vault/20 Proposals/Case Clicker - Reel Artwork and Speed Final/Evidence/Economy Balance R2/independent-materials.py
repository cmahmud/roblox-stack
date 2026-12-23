import sys,re,types,statistics
p,place=sys.argv[1:];s=open(p).read()
import xml.etree.ElementTree as ET
for _,e in ET.iterparse(place,events=("end",)):
 if e.tag=="Properties":
  n=e.find("./string[@name='Name']"); body=e.find("./ProtectedString[@name='Source']")
  if n is not None and n.text=="TicketDeckV4" and body is not None: client=body.text;break
 if e.tag=="Item":e.clear()
thresholds={k:int(v.replace("_","")) for v,k in re.findall(r'{min=([0-9_]+),key="([^"]+)"',client)}
s=s.replace('HORIZON=48*HOUR','HORIZON=3*HOUR')
a=types.ModuleType("styleprobe");a.__file__=p;sys.modules[a.__name__]=a;exec(compile(s,p,"exec"),a.__dict__)
a.THRESHOLDS=thresholds
cached={q.key:[a.run(q,seed,a.CURVES[0]) for seed in range(810290,810314)] for q in (a.PROFILES[1],a.PROFILES[2],a.PROFILES[3])}
for name,threshold in thresholds.items():
 print(name,threshold,end=" ")
 for q in (a.PROFILES[1],a.PROFILES[2],a.PROFILES[3]):
  m=[r["milestones"].get(name) for r in cached[q.key]]
  t=[x for x in m if x is not None]
  print((len(t),round(statistics.median(t)/60,2) if t else None),end=" ")
 print()

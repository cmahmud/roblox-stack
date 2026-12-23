from read import *
for p in sorted(Path('r1/exports').glob('*.glb')):
 q=Path('exports')/p.name
 def info(p):
  a=np.vstack([v for n,v,f,w in read(p)])
  r=p.read_bytes();g=json.loads(r[20:20+int.from_bytes(r[12:16],'little')])
  return np.array([a.min(0),a.max(0)]),{n['name']:n.get('translation') for n in g['nodes']}
 a,b=info(p);c,d=info(q)
 assert b==d,(p,b.keys(),d.keys())
 if not np.allclose(a,c,atol=.001):print(p.stem,a.round(2).tolist(),c.round(2).tolist())

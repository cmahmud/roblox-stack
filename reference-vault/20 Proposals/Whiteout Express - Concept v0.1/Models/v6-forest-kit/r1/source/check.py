from read import *
def shells(v,f):
 p={}
 def get(i):
  while p[i]!=i:i=p[i]
  return i
 for a,b,c in np.round(v[f],4):
  t=[tuple(j) for j in (a,b,c)]
  for k in t:p.setdefault(k,k)
  for k in t[1:]:p[get(k)]=get(t[0])
 d={}
 for k in p:d.setdefault(get(k),[]).append(k)
 return [np.array(a) for a in d.values()]
def groups(vv):
 lo=np.array([v.min(0) for v in vv]);hi=np.array([v.max(0) for v in vv])
 edge=np.all(lo[:,None]<=hi[None,:]+.005,2);edge=edge&edge.T
 axes=np.random.default_rng(22).normal(size=(3,220));axes/=np.linalg.norm(axes,axis=0)
 proj=[v@axes for v in vv];mn=np.array([p.min(0) for p in proj]);mx=np.array([p.max(0) for p in proj])
 for i,j in zip(*np.where(np.triu(edge,1))):
  if (mn[i]>mx[j]+.005).any() or (mn[j]>mx[i]+.005).any():edge[i,j]=edge[j,i]=False
 rest=set(range(len(vv)));out=[]
 while rest:
  group=set();q={next(iter(rest))}
  while q:
   i=q.pop();group.add(i);rest.discard(i);q.update(set(np.where(edge[i])[0])&rest)
  out.append((len(group),lo[list(group)].min(0).round(2),hi[list(group)].max(0).round(2)))
 return sorted(out,key=lambda x:-x[0])
report=[]
for path in sorted(Path('exports').glob('*.glb')):
 vv=[];N=0;bad=0
 for n,v,f,w in read(path):
  vv+=shells(v,f);N+=len(f)
  a,b,c=v[f].transpose(1,0,2);bad+=np.sum((np.cross(b-a,c-a)*w[f].mean(1)).sum(1)<=0)
  assert np.isfinite(v).all() and np.min(np.linalg.norm(w,axis=1))>.99
 g=groups(vv);v=np.vstack(vv)
 if len(g)>1 or bad:print(path.stem,'normals',bad,'islands',len(g),g[1:4])
 p=Path('source/'+path.stem+'Round.glb')
 if p.exists():
  r=list(read(p));x=np.vstack([a[1] for a in r])
  if sum(len(a[2]) for a in r)!=N or not np.allclose(np.ptp(x,0),np.ptp(v,0),atol=.005):print('ROUND',path.stem,np.ptp(x,0))
 report.append('| '+path.stem+' | '+' × '.join('%.2f'%x for x in np.ptp(v,0))+' | '+str(N)+' |')
Path('source/table.md').write_text('\n'.join(report))
print('Blender round-trip verification')
for path in sorted(Path('exports').glob('*.glb')):
 r=list(read('source/'+path.stem+'Round.glb'));orig=list(read(path))
 assert sum(len(a[2]) for a in r)==sum(len(a[2]) for a in orig)
 vv=[]
 for n,v,f,w in r:
  vv.extend(shells(v,f))
  a,b,c=v[f].transpose(1,0,2)
  assert np.all((np.cross(b-a,c-a)*w[f].mean(1)).sum(1)>0),n
  assert len(f)<20000
 assert len(groups(vv))==1,path
 a=np.vstack([x[1] for x in orig]);b=np.vstack([x[1] for x in r])
 assert np.allclose(a.min(0),b.min(0),atol=.005) and np.allclose(a.max(0),b.max(0),atol=.005)
 print(path.stem,sum(len(x[2]) for x in r),'tris',len(vv),'shells',len(groups(vv)),'group')

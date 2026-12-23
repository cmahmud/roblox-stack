import build as b,numpy as np,collections
for car in b.cars:
 b.car=car;d=collections.Counter()
 for n,p,m,v,w,u,c,f in b.read('exports/'+car+'.glb'):
  for i in b.islands(v,f):
   a=v[f[i]].reshape(-1,3);t=np.ptp(a,axis=0).min()
   if 1e-5<t<.01999:d[n,round(float(t),4)]+=1
 print(car,d)

# Segment vs. opaque triangles, from seated eye to points along the staged bend
exec(open("source/clearance.py").read().split("for node in")[0])
for s in [-1,1]:
 eye=np.array([-1.69,s*7.05,9.4])
 for dist in [96,102,108,114,120,126]:
  a=(dist-43)/154
  target=np.array([43+154*np.sin(a),s*154*(1-np.cos(a)),0])
  ray=target-eye;blocked=set()
  for node in g['nodes']:
   if node['name'].startswith('Glass'):continue
   for p in g['meshes'][node['mesh']]['primitives']:
    v=(arr(p['attributes']['POSITION'],'<f4').reshape(-1,3)+node['translation'])[:,[0,2,1]]*[1,-1,1]
    A,B,C=v[arr(p['indices'],'<u4').reshape(-1,3)].transpose(1,0,2)
    e=B-A;f=C-A;h=np.cross(ray,f);q=eye-A;k=np.cross(q,e)
    dot=lambda x,y:np.sum(x*y,axis=1)
    with np.errstate(divide='ignore',invalid='ignore'):
     det=dot(e,h);u=dot(q,h)/det;w=dot(k,ray)/det;t=dot(k,f)/det
     if ((u>=0)&(w>=0)&(u+w<=1)&(t>.001)&(t<1)).any():blocked.add(node['name'])
  print(s,dist,blocked)

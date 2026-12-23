import sys
sys.argv=['track','0','Engine']
exec(open('source/build.py').read().split("obj('Body')")[0])
obj('Rail')
def track(x,y,z):
 a=max(0,x-43)/154
 return [min(x,43)+(154+y)*sin(a),-154+(154+y)*cos(a),z]
for i in range(-11,76):
 x=i*3
 for s in S:
  for z,w,r,c in [(-.21,.45,.21,5),(-.52,.28,.17,6)]:
   y=s*4.1
   for t in S:
    face([track(u,y+v*w,z+t*r) for u,v in [(x,-1),(x,1),(x+3,1),(x+3,-1)]],c,[0,0,t])
    face([track(u,y+t*w,z+v*r) for u,v in [(x,-1),(x,1),(x+3,1),(x+3,-1)]],c,[0,t,0])
 tube(track(x,-6.6,-.94),track(x,6.6,-.94),.51,9,6)
save('source/Rails')

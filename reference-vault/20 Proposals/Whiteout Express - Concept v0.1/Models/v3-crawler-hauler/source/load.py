import sys
sys.argv=['','3','SnowCrawler']
exec(open('source/build.py').read().split('exec(Path(')[0])
exec(open('source/hauler.py').read().split('body()\nbox')[0])
obj('DisplayCrates',m=1)
for n,(x,y,z,_) in json.loads(Path('source/SnowCrawler.json').read_text()).items():
 if not n.startswith('Cargo_'):continue
 box(x,y,z+.9,1.69,1.69,1.7,8,.05)
 for s in S:
  for h in [.15,1.65]:
   box(x,y+.84*s,z+h,1.8,.12,.19,2)
   box(x+.84*s,y,z+h,.12,1.58,.19,2)
  for t in S:box(x+.79*s,y+.79*t,z+.9,.19,.19,1.8,2)
  box(x+.48*s,y,z+1.76,.13,1.78,.08,6)
  panel(x,y+.853*s,z+.9,.18,.085,1.84,2,.78)
save('source/Load')

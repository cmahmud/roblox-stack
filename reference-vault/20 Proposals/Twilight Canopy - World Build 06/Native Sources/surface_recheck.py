import json
from pathlib import Path
D=Path('/tmp/cc-world06')
orig=(D/'play06.py').read_text()
exec(orig[:orig.index("d=s.wait(N,'Edit',65)")])
d=s.wait(N,'Edit',70)
for row in [
 ('06 - Oldbound treetop glade',(26,56,214),(0,55,354),67),
 ('06 - Rainshadow trail',(-160,23,289),(-181,25,340),68),
 ('06 - Red Hart fireplace',(149,30,324),(151,28.8,347),70),
 ('06 - Mosswell ruins',(183,31,357),(183,34,383),69),
 ('06 - Grazers on the hillside',(-126,20,268),(-134,17.5,259),62)
]:cam(d,*row)
out=json.loads((D/'play06.json').read_text())
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(3.5)
 for k,route in {
  'Red Hart floorboard recheck':[(150,24.6,305),(150,24.6,319),(150,24.6,335),(150,24.6,330),(169.3,24.6,330),(182,24.6,330),(182,24.6,355),(182,24.6,383),(166,24.6,384),(166,24.6,389),(157,24.6,389)],
  'West hollow entry recheck':routes['West'][:6],
  'East hollow exit recheck':routes['East'][7:2:-1],
  'Sundial secret out and back':[(105,-2,-205.5),(105,-2,-212),(105,-5,-221),(105,-7.8,-231),(105,-7.8,-240),(105,-7.52,-251.2),(105,-7.8,-240),(105,-7.8,-231),(105,-5,-221),(105,-2,-212),(105,-2,-205.5)],
  'West walkable branch':routes['WestBranch'],
  'East walkable branch':routes['EastBranch'],
 }.items():
  out[k]=walk(d,k,route)
  (D/'play06.json').write_text(json.dumps(out,indent=2))
finally:
 (D/'play06.json').write_text(json.dumps(out,indent=2))
 ds=s.docs();found=[x for x in ds if x.get('file')==N]
 if len(found)==1:
  print('STOP',s.txt(s.call(found[0],'start_stop_play',is_start=False)),flush=True)
 for i in range(28):
  ds=s.docs();a=[x for x in ds if x.get('file')==N]
  if len(a)==1 and a[0].get('mode')=='Edit':print('EDIT_CONFIRMED',flush=True);break
  if len(a)==1 and a[0].get('mode')=='Play' and i in (4,11,21):print('STOP AGAIN',s.txt(s.call(a[0],'start_stop_play',is_start=False)),flush=True)
  time.sleep(.5)


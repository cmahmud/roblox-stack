from pathlib import Path
import re
P=Path(__file__).resolve().parent
bearing=[]
for s in (P/'Bearing.sculta').read_text().splitlines():
    if not s or not '=cyl(' in s:continue
    name=s.split('=')[0]
    color=s.split('mat("')[1].split('"')[0]
    radius,width=map(float,s.split('cyl(')[1].split(',')[:2])
    x,_,h=map(float,s.split('at=(')[1].split(')')[0].split(','))
    bearing.append('{"%s","%s",%g,%g,%g,%g,%s}'%(name,color,x,h,width,radius*2,int('axis=z' in s)))
assert len(bearing)==9
s=(P/'edit.tpl').read_text().replace('MILL_INCLUDE',(P/'mill.inc').read_text()).replace('BEARING_INCLUDE','local bearing={\n'+',\n'.join(bearing)+'\n}').replace('CLIENT_INCLUDE',(P/'animate.client.luau').read_text())
(P/'install.luau').write_text(s)


import json,time,sys
from pathlib import Path
from play08 import *
def emit(out,n,v):
 out[n]=v
 (D/'explore08.json').write_text(json.dumps(out,indent=2))
 print(n,v,flush=True)
d=s.wait(N,'Edit',40)
out={}
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True)
 time.sleep(4.6)
 settings(d,'Summer','None',17.5)
 camset(d,(235,10.9,43),(240,12,24),65)
 emit(out,'Forest walk',walk(d,'Lanternfold glade',[(244,8.16,53),(241,7.6,49),(235,6.6,43),(235,6.5,32),(235,7,21),(235,8,11)]))
 snap(d,'08 - Lanternfold forest')
 camset(d,(236,11.2,38),(246.5,14,30),62);time.sleep(.6)
 snap(d,'08 - Lanternfold blooms')
 camset(d,(240,9.6,18.2),(246.7,8,16.4),61);time.sleep(.6)
 snap(d,'08 - Woodland fox')
 camset(d,(125,-22,140),(141,-24,135),68);time.sleep(.7)
 snap(d,'08 - Cyan underwater grotto')
 camset(d,(136,-22,174),(152,-23,182),68);time.sleep(.7)
 snap(d,'08 - Amber underwater grotto')
 for label,name,side in [('Aquatic habitat','aquatic08.check.luau','Client'),('Actual swim','aquatic08.swim.luau','Client')]:
  p=D/name
  if p.is_file():emit(out,label,run(d,p.read_text(),side))
 camset(d,(8,36,140),(44,200,-250),70);time.sleep(.3)
 settings(d,'Summer','Aurora',1);time.sleep(.55)
 snap(d,'08 - Aurora over the valley')
 settings(d,'Summer','Meteor shower',0)
 emit(out,'Meteor live timing',run(d,'''
local f=workspace["CC08 Local Atmosphere"]
local start=os.clock()
repeat
 local hits=0
 for _,p in f:GetDescendants() do if p:IsA("Beam") and p.Enabled then hits+=1 end end
 if hits>0 then return {visibleBeams=hits,elapsed=os.clock()-start} end
 task.wait(.05)
until os.clock()-start>6.0
return {visibleBeams=0}
''','Client'))
 camset(d,(36,15,177),(82,-3.8,146),63)
 settings(d,'Summer','Glowing tide',19)
 time.sleep(.6)
 snap(d,'08 - Glowing tides')
 camset(d,(8,20,100),(-98,100,-180),67)
 settings(d,'Summer','Magical storm',17.5)
 emit(out,'Thunder cycle',run(d,'''
local f=workspace["CC08 Local Atmosphere"]
local start=os.clock()
repeat
 if f:GetAttribute("Lightning") then
  return {lightning=true,waited=os.clock()-start,droplets=f:GetAttribute("Droplets"),shake=f:GetAttribute("Shake")}
 end
 task.wait(.025)
until os.clock()-start>13.5
return {lightning=false}
''','Client'))
finally:stop08()


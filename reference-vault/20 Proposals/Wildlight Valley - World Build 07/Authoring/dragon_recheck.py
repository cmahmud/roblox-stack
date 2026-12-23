from pathlib import Path
D=Path('/tmp/cc-world07')
p=(D/'play07.py').read_text()
exec(p[:p.index("d=s.wait(N,'Edit',60)")])
d=s.wait(N,'Edit',60)
for row in [
 ('07 - Bellfall Keep approach',(-159,21,305),(-184,25,303),70),
 ('07 - Broken span at Bellfall',(-178,59,308),(-215,33,304),65)
]:cam(d,*row)
data={};record=False
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True)
 time.sleep(3)
 follow(d,'Rime',.15,(22,9,24))
 req=s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=True))
 print('RECORD',req,flush=True)
 record=True
 captured={}
 count={}
 for i in range(27):
  c=run(d,'''
   local g=workspace["CC07 Wildlight"].dragons.CC07Dragons
   local info={}
   for _,o in g:GetChildren() do
    local b=o:FindFirstChild("Breath")
    local k={phase=o:GetAttribute("State"),sigh=o:GetAttribute("Sighs"),land=o:GetAttribute("Landings"),visible=0}
    if b then for _,p in b:GetChildren() do if p:IsA("BasePart") and p.Transparency < .73 then k.visible+=1 end end end
    info[o.Name]=k
   end
   return {actors=info,seconds=workspace:GetServerTimeNow()-workspace:GetAttribute("CC07WorldEpoch")}
   ''','Client')
  for n,t in c['actors'].items():
   m=count.setdefault(n,{'shown':0,'phases':[],'maxSighs':0,'maxLandings':0})
   m['phases']=sorted(set(m['phases']+[t.get('phase','unknown')]))
   m['shown']=max(m['shown'],t.get('visible',0))
   m['maxSighs']=max(m['maxSighs'],t.get('sigh',0));m['maxLandings']=max(m['maxLandings'],t.get('land',0))
   if t.get('visible',0)>=3 and n not in captured:
    follow(d,n,.1,(18,7,22));snap(d,'07 - '+n+' elemental breath');captured[n]=c['seconds']
  if all(x['shown']>0 and x['maxLandings']>0 for x in count.values()) and len(count)==3:break
  time.sleep(.36)
 data={'sampled':count,'shotsAtSeconds':captured}
 print('DRAGON_FX',json.dumps(data),flush=True)
 r=obj(s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=False)));record=False
 if r.get('status')=='completed':
  shutil.copy2(r['artifacts']['video'],D/'07 - Elemental drakes in Studio.mp4')
  print('SAVED_VIDEO',(D/'07 - Elemental drakes in Studio.mp4').stat().st_size,flush=True)
finally:
 (D/'dragon-recheck.json').write_text(json.dumps(data,indent=2))
 ds=s.docs();aa=[x for x in ds if x.get('file')==N and x.get('mode')=='Play']
 if len(aa)==1:
  if record:
   try:s.call(aa[0],'video_capture',datamodel_type='Client',is_start=False)
   except Exception:pass
  print('STOP',s.txt(s.call(aa[0],'start_stop_play',is_start=False)),flush=True)
 for j in range(28):
  ds=s.docs();aa=[x for x in ds if x.get('file')==N]
  if len(aa)==1 and aa[0].get('mode')=='Edit':print('EDIT_CONFIRMED',flush=True);break
  if len(aa)==1 and aa[0].get('mode')=='Play' and j in (4,13,21):s.call(aa[0],'start_stop_play',is_start=False)
  time.sleep(.52)


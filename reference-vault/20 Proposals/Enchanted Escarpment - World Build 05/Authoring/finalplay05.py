from pathlib import Path
exec(Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0])
import shutil
d=s.wait(N,'Edit',70)
for row in [
 ('05 - Enchanted Escarpment',(264,175,276),(0,26,-30),65),
 ('05 - Bellflower Steps',(-69,46,31),(-137,39,-10),62),
 ('05 - Reedglass from the west bank',(-27,7,118),(79,12,228),57),
 ('05 - North waterfall and ravine',(22,17,-131),(0,44,-198),67),
 ('05 - The Seventeenth Bell',(0,6.05,-204),(0,7.1,-224),62),
 ('05 - Giant mushroom grove',(171,10,44),(147,11,24),68)
]:cam(d,*row)
out={};video=False
try:
 print('PLAY',s.txt(s.call(d,'start_stop_play',is_start=True)),flush=True);time.sleep(4.2)
 for label,pts in {
 'Springline bridge': [(-55,17,-49),(-68,17,-49),(-90,18.9,-49),(-109,21,-49),(-125,23,-49),(-125,23,-39)],
 'Runoff safe approach':[(56,17,-78),(57,16,-87),(58,11,-105),(56,5.3,-124),(46,2,-143),(46,2,-161)],
 'Across the far hillside':[(135,17,232),(109,17,242),(91,17,249),(74,16,251),(47,15,254)]}.items():
  out[label]=walk(d,label,pts)
 script=(D/'motion_audit.luau').read_text()
 for label,p in [('fall',(43,2,-188)),('lake',(37.5,1.25,108)),('cliff',(-155,51,4)),('grove',(154,6,37))]:
  pose(d,p)
  out[label+' animation']=run(d,script,'Client')
  print(label+' animation',out[label+' animation'],flush=True)
 pose(d,(25,2,-205))
 try:
  raw=s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=True))
  print('RECORD',raw,flush=True)
  video=True
 except Exception as e:
  print('RECORD unavailable',str(e),flush=True)
 out['Secret camera walk']=walk(d,'Secret camera walk',[(25,2,-205),(13,2,-205),(1,2,-205),(0,2,-215),(0,2,-205),(-14,2,-205),(-27,2,-205)])
 if video:
  raw=obj(s.txt(s.call(d,'video_capture',datamodel_type='Client',is_start=False)))
  video=False
  if raw.get('status')=='completed':
   f=raw['artifacts']['video'];shutil.copy2(f,D/'05 - Studio waterfall passage.mp4')
   print('RECORDED',Path(f).stat().st_size,flush=True)
finally:
 (D/'final-play.json').write_text(json.dumps(out,indent=2))
 ds=s.docs();exact=[a for a in ds if a.get('file')==N and not a.get('persistedToCloud')]
 if len(exact)==1:
  if video:
   try:s.call(exact[0],'video_capture',datamodel_type='Client',is_start=False)
   except Exception:pass
  print('STOP',s.txt(s.call(exact[0],'start_stop_play',is_start=False)),flush=True)


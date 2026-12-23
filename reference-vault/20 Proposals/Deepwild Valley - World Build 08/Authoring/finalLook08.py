from play08 import *
d=s.wait(N,'Edit',40)
out={}
try:
 print("PLAY",s.txt(s.call(d,"start_stop_play",is_start=True)),flush=True);time.sleep(4)
 settings(d,'Summer','None',17.5)
 camset(d,(125,-22,140),(141,-24,135),68);time.sleep(1.15)
 out['Underwater grade']=sample(d)
 assert out['Underwater grade']['attributes']['DepthGrade']>.8
 snap(d,'08 - Cyan underwater grotto')
 camset(d,(136,-22,174),(152,-23,182),68);time.sleep(.75)
 snap(d,'08 - Amber underwater grotto')
 camset(d,(99,32.1,304),(99,25,322),69);time.sleep(1)
 out['Surface grade']=sample(d)
 assert out['Surface grade']['attributes']['DepthGrade']<.1
 snap(d,'08 - Rainbell puzzle')
 print(out,flush=True)
finally:
 (D/'final-look08.json').write_text(json.dumps(out,indent=2))
 stop08()


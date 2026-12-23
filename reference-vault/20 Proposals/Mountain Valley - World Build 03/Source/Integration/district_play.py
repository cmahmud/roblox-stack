from valley_qa import *
from shore_play import phase,video,road
B=Q.B
def walk_all(items):
 out=[]
 for name,x,z in items:out.append([name,check_walk(name,x,z,16)])
 return out
def harbor_state(label):
 return v(label,B+'''local a=travel("state");local w=gameAction("state").state;return {region=a.location,display=a.locationName,regular=a.regular.dest,wallet={bux=w.bux,tix=w.tix,copies=#w.inventory}}''')
def run():
 begin()
 rec=False
 out={}
 try:
  phase(0)
  out['road']=road()
  out['footArrived']=harbor_state('Parasol recognized after actually arriving on foot')
  assert out['footArrived']['region']=='parasol'
  if len(sys.argv)>2 and sys.argv[2]=='road':
   return
  video(True);rec=True
  out['lodge']=walk_all([
   ('Parasol arcade to village threshold',168,70.5),('Cross the high shelf gallery seam',177,70.5),
   ('First harbor-view ramp landing',193,70.5),('Walk second rise into village',212,70.5),
   ('Village square center',220.5,70.5),('Pass lodge doorway',232.5,70.5),('Reach lodge interior',246,70.5)])
  video(False,D/'Case Clicker - Lake to lodge original.mp4');rec=False
  aerial('03 - Marten Lodge village player scale',(199,14.4,70.6),(234,17,69),58)
  aerial('03 - Lodge village toward Signal Pier',(227,35,61),(101,5,23),69)
  out['villageLoop']=walk_all([('Return to village square',220.5,70.5),('Walk to Chart House forecourt',220.5,56),('Chart House interior',220.5,46),('Exit Chart House',220.5,56),('Lookout climb approach',211,56),('Walk lake overlook',189,56),('Reach high ridge overlook',184,56)])
  aerial('03 - Ridge lookout toward the village',(184,22,56),(241,14,65),71)
  (D/'district-walk-evidence.json').write_text(json.dumps(out,indent=2))
 finally:
  try:
   if rec:video(False,D/'Case Clicker - Lake road original.mp4')
  finally:stop()
if __name__=='__main__':run()

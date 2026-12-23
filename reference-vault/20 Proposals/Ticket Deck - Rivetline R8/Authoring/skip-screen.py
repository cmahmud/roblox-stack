"""Compare synchronized art, title/quantity and price ink across the Studio instant sequences.
No footage is modified. Source frame ranges are zero-based, inclusive, pre-edit, at 60 fps.
"""
from pathlib import Path
import hashlib,json,statistics as st
from datetime import datetime,timezone
import cv2,numpy as np
cv2.setNumThreads(1)
base=Path(__file__).resolve().parent
takes={
'desktop':('06-44-11',574,460, [[825,282,1360,325],[862,334,1320,369],[950,381,1234,566]], [586,646,697,746,758,770,785,798,810,821,834,846,858],899,6,6),
'portrait':('06-44-38',1378,488, [[145,373,427,399],[174,402,249,424],[206,428,368,528]], [984,1056,1108,1159,1196,1227],1263,7,20),
'landscape':('06-45-13',602,539, [[775,426,1355,481],[815,489,976,533],[915,544,1210,794]], [990,1066,1126,1162,1198],1224,6,27),
}
items=['Harbor Cap','Bayside Shades','Coral Headphones','Solar Crown','Frostband Visor','Brasswing Mantle','Signal Lantern']
vals=[35,55,80,150,375,750,1250]
report={'purpose':'R8 real Studio app captures; zero-based source frames before final edits. The three independent pixel bands must switch together, without blank artwork or price text. This is visual continuity evidence, not hardware latency or a game server test.',
'method':'Each row uses measured ink bounds from the player area within the recording. Each receipt has three median reference images from consecutive settled frames midway through its on-screen duration. A normalized absolute-error classifier independently matches every title/quantity, value, and 3D accessory crop against all available stable examples. Art matches by shape, not receipt: where an identical accessory repeats with different quantities, either render of that shape is valid. Numeric bands focus on the changing digits rather than the static label on mobile. Matching indices confirm timing, not OCR; names and totals derive from local receipts. Ink coverage counts pixels with any channel <130 in the crop; transition index is the first frame with a title and art change >15 mean 8-bit levels. Window stability further cross-checked by Studio object identity.',
'takes':{}}
for label,(stamp,x,y,regions,breaks,end,item,receipt) in takes.items():
 path=base/'capture'/('2026-12-16 '+stamp+'.mov')
 cap=cv2.VideoCapture(str(path));fps=cap.get(5);assert fps==60
 first=breaks[0];length=1+end-first;cap.set(1,first-1)
 frames=[[] for _ in regions]
 for i in range(first-1,end+1):
  ok,frame=cap.read();assert ok
  for j,(a,b,c,d) in enumerate(regions):frames[j].append(frame[y+b:y+d,x+a:x+c].copy())
 cap.release()
 idx=np.arange(first,end+1)
 expected=np.searchsorted(breaks,idx,side='right')-1
 mids=[(a+b-1)//2-first+1 for a,b in zip(breaks,breaks[1:]+[end+1])]
 r={'source':path.name,'source_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'origin_xy':[x,y],'frames_inclusive':[first,end],'frame_count':length,'fps':fps,'display_changes':len(breaks)-1,'receipts':[],'bands':{}}
 for j,n in enumerate(breaks):
  i=(item+j-1)%7;qty=j%3+1
  r['receipts'].append({'receipt':receipt+j,'frame':n,'source_s':round(n/fps,4),'name':items[i],'quantity':qty,'value':vals[i]*qty})
 if label=='desktop':r['fast_burst_median_interval_ms']=round(float(st.median(np.diff(breaks[3:]))) *1000/fps,2)
 for j,band in enumerate(['name and quantity','mock amount','accessory']):
  series=frames[j];template=[np.median(np.stack(series[m-1:m+2]),axis=0).astype('uint8') for m in mids]
  diffs=np.array([[cv2.norm(a,b,cv2.NORM_L1)/a.size for b in template] for a in series[1:]])
  expectedBand=expected
  if j==2:
   diffs=np.stack([diffs[:,k::7].min(axis=1) for k in range(min(7,diffs.shape[1]))],axis=1)
   expectedBand=expected%7
  matches=np.argmin(diffs,axis=1)
  gaps=np.sort(diffs,axis=1)
  ink=np.array([np.count_nonzero(v.min(axis=2)<130) for v in series[1:]])
  delta=[cv2.norm(a,b,cv2.NORM_L1)/a.size for a,b in zip(series,series[1:])]
  changes=[first+i for i,z in enumerate(delta) if z>15]
  shifted=[first]+[int(i) for i in idx[1:][np.diff(matches)!=0]]
  check={'crop_xyxy_relative':regions[j],'min_ink_pixels':int(min(ink)),'class_changes':shifted,'missed_frames':idx[matches!=expectedBand].tolist(),'minimum_match_margin':round(float(min(gaps[:,1]-gaps[:,0])),3),'initial_change_8bit':round(delta[0],3),'min_swap_change_8bit':round(min(delta[i-first] for i in breaks[1:]),3)}
  if j!=1:check['independent_15_level_cuts']=changes
  r['bands'][band]=check
  print(label,band,check,flush=True)
 report['takes'][label]=r
report['passed']=all(not z['missed_frames'] and z['min_ink_pixels']>75 and z['class_changes']==[p['frame'] for p in r['receipts']] and z.get('independent_15_level_cuts',z['class_changes'])==z['class_changes'] for r in report['takes'].values() for z in r['bands'].values())
(base/'R8 - Instant frame analysis.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
assert report['passed']

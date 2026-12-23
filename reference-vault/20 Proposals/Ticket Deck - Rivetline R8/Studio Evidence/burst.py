import json,glob,cv2,numpy as np,pathlib
cv2.setNumThreads(1)
verified=[]
for p in sorted(glob.glob("R8?-06-4[45]*.json")):
 d=json.load(open(p))
 mode=d["mode"]; markers=[(t,n) for t,k,n in d["markers"] if k=="STATE" and "Reward  instant true" in n]
 assert len(markers)>1 and all(n.endswith('true true') for _,n in markers[1:])
 cap=cv2.VideoCapture('../capture/'+d['take'])
 fps=cap.get(5); assert fps==60
 a=round((markers[0][0]+.17)*fps); b=round((markers[-1][0]+.22)*fps)
 cap.set(1,a)
 X,Y,W,H=d['crop']
 boxes=[]; header=[];item=[];button=[]
 for i in range(a,b):
  ok,pic=cap.read();assert ok
  crop=pic[Y:Y+H,X:X+W]
  white=cv2.inRange(crop,(175,175,175),(255,255,255)); c,_=cv2.findContours(white,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)
  box=cv2.boundingRect(max(c,key=cv2.contourArea)); boxes.append(box)
  x,y,w,h=boxes[0]; panel=white[y:y+h,x:x+w]; center=w//2
  item.append(round((panel[int(.36*h):int(.79*h),int(.31*w):int(.69*w)]==0).mean(),5))
  header.append(round((panel[int(.01*h):int(.11*h),int(.29*w):int(.71*w)]==0).mean(),5))
  button.append(round((panel[int(.84*h):int(.93*h),int(.05*w):int(.95*w)]==0).mean(),5))
 cap.release()
 data=dict(take=d["take"],screen=mode,firstFrame=a,stopExclusive=b,frames=len(boxes),normalisedMarkerCount=len(markers),repeatCount=len(markers)-1,uniquePanelBounds=[list(s) for s in sorted(set(boxes))],minDarkFractions=[min(header),min(item),min(button)],zeroDarkPixelsInAccessoryFrames=item.count(0))
 print(data,flush=True)
 verified.append(data)
pathlib.Path('VerifiedFrames.json').write_text(json.dumps(verified,indent=2))

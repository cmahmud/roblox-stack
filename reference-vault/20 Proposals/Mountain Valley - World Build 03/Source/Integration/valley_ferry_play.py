from valley_qa import *
import shutil,os
B=Q.B
line='workspace["CC Expansion"].TidalLine.Greenfinch'
def state():
 return Q.obj(Q.client(B+'''
 local r=travel("state"); local a=r.regular
 local h=LP.Character:FindFirstChildOfClass("Humanoid");local p=LP.Character.HumanoidRootPart.Position;local boat='''+line+''';local k=boat.PrimaryPart.Position
 return {p={x=p.X,y=p.Y,z=p.Z},k={x=k.X,z=k.Z},loc=LP:GetAttribute("CCTravelLocation"),ride=LP:GetAttribute("CCFerryRide"),underway=LP:GetAttribute("CCFerryUnderway"),seat=h.SeatPart and h.SeatPart.Name or "none",floor=h.FloorMaterial.Name,beforeDeparture=a.closeAt and a.closeAt-r.serverNow or 0,phase=a.phase,at=a.atBerth,eligible=a.available and a.ticket~=nil,target=a.dest}
 '''))
def safe(s):
 return {k:s[k] for k in ['p','k','loc','ride','underway','seat','floor','phase','target'] if k in s}
def wallet():
 return Q.obj(Q.client(B+'local d=gameAction("state").state;return {bux=d.bux,tix=d.tix,copies=#d.inventory}'))
def expect(test,check,time_limit):
 end=time.monotonic()+time_limit
 sample={}
 while time.monotonic()<end:
  sample=state()
  if check(sample):
   print('PASS',test,json.dumps(safe(sample)),flush=True);return sample
  time.sleep(.34)
 raise AssertionError((test,safe(sample)))
def button(label):
 try:return Q.selector(label)[0]
 except Exception:return None
def click_xy(n,addY=0):
 h=Q.selector(n)[0]
 print('NATIVE COORD FALLBACK',h['name'],h['x'],h['y']+addY,flush=True)
 Q.call(Q.d,'user_mouse_input',datamodel_type='Client',actions=[{'action':'moveTo','x':h['x'],'y':h['y']+addY},{'action':'wait','wait_time_ms':130},{'action':'mouseButtonClick','mouse_button':'left'}])
def click_board():
 if not button('Boardregular'):
  print('OPEN AT WHARF E',Q.txt(Q.call(Q.d,'user_keyboard_input',datamodel_type='Client',actions=[{'action':'keyDown','key_code':'E'},{'action':'wait','wait_time_ms':240},{'action':'keyUp','key_code':'E'}])),flush=True)
  time.sleep(1.15)
 if not button('Boardregular') and not button('CloseHarbor'):
  click_xy('Harbor / Journal',36);time.sleep(.8)
 if not button('Boardregular'):
  for j in range(3):
   time.sleep(.42)
   if button('Boardregular'):break
 assert button('Boardregular'),Q.gui_dump()
 Q.click('Boardregular');time.sleep(.32)
 if not button('ConfirmDialog'):
  click_xy('Boardregular',36);time.sleep(.26)
 assert button('ConfirmDialog'),Q.gui_dump()
 Q.click('ConfirmDialog');time.sleep(.55)
 if button('ConfirmDialog'):
  click_xy('ConfirmDialog',36);time.sleep(.42)
 return 'native wharf input, then visible boarding and confirm clicks'
def vstart():
 print('VIDEO',Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=True)),flush=True)
def vstop(name='outbound'):
 o=Q.obj(Q.txt(Q.call(Q.d,'video_capture',datamodel_type='Client',is_start=False)))
 print('VIDEO',o.get('status'),o.get('warnings'),flush=True)
 if o.get('status')=='completed':
  dst=D/('Case Clicker - Greenfinch '+name+' original.mp4');shutil.copy2(o['artifacts']['video'],dst);print('VIDEO BYTES',dst.stat().st_size,flush=True)
def run():
 begin();rec=False
 try:
  initial=wallet()
  # Place controlled avatar on an existing dry East Promenade point, then walk to the dock.
  pos(68.8,3.83,-14.7);time.sleep(.40)
  check_walk('East promenade to scheduled pier',74.70,-15)
  Q.camera((-9,6,-17),(4,2,0))
  expect('published outbound ticket appears only at actual loading berth',lambda z:z.get('eligible') and 10<z.get('beforeDeparture',0)<20,75)
  failed=Q.obj(Q.client(B+'local r=travel("go",{dest="crossing"});return {ok=r.ok,error=r.error}'))
  assert not failed['ok'],failed
  vstart();rec=True
  one=click_board()
  boarded=expect('native click occupies outbound ferry seat without changing island',lambda z:z.get('ride')=='crossing' and z.get('seat')!='none' and z.get('loc')=='pier',6)
  Q.camera((-12,6,-15),(4,2,0))
  off=expect('in-transit avatar remains seated and moves through water with hull',lambda z:z.get('underway') and z.get('ride')=='crossing' and z['k']['z']<-27 and abs(z['p']['x']-z['k']['x'])<6 and abs(z['p']['z']-z['k']['z'])<8,34)
  Q.audit_vis('03 - Greenfinch outbound in channel')
  end=expect('outbound disembarks to Crossing dock, dry and unseated',lambda z:z.get('loc')=='crossing' and z['seat']=='none' and z['floor'] not in ('Air','Water') and 110<z['p']['x']<122,27)
  vstop('outbound');rec=False
  Q.camera((12,6,8),(-2,1,-4));Q.audit_vis('03 - Greenfinch alongside Crossing dock')
  expect('return berth offers physically seated next load',lambda z:z.get('eligible') and z.get('target')=='pier' and 10<z.get('beforeDeparture',0)<19,25)
  vstart();rec=True
  two=click_board()
  aboard=expect('native click occupies return ferry seat',lambda z:z.get('ride')=='pier' and z['seat']!='none',6)
  Q.camera((12,6,16),(-4,1,-2))
  sea=expect('return avatar stays with same hull through channel',lambda z:z.get('underway') and z.get('ride')=='pier' and z['k']['z']<-27 and abs(z['p']['x']-z['k']['x'])<6 and abs(z['p']['z']-z['k']['z'])<8,34)
  ret=expect('return reaches Signal Pier dock dry and unseated',lambda z:z.get('loc')=='pier' and z['seat']=='none' and z['floor'] not in ('Air','Water') and 68<z['p']['x']<80,27)
  last=wallet()
  assert initial==last,('Travel changed wallet or inventory',initial,last)
  print('PASS World ferry round trip preserves mock wallet and custody',initial,last,flush=True)
  Q.audit_vis('03 - Greenfinch after round trip')
  (D/'ferry-roundtrip-evidence.json').write_text(json.dumps({'mode':'Studio one actual player, natural authoritative clock, non-production','actualInput':[one,two],'depart':safe(boarded),'crossing':safe(end),'return':safe(ret),'midpointOutbound':safe(off),'midpointInbound':safe(sea),'walletBefore':initial,'walletAfter':last},indent=2))
 finally:
  try:
   if rec:vstop('return' if 'aboard' in locals() else 'incomplete')
  finally:stop()
run()

from world02_qa import *
B=Q.B
def phase(n):
 x=v('FIXTURE PHASE',f'local w=workspace["CC Expansion"];w:SetAttribute("CCTravelTestTime",{n});return {{set=true}}','Server');time.sleep(.4);return x
def accept(dest):
 return v('BOARD EXPECTATION',B+f'''local r=travel("state"); local a=r.regular;assert(a.available and a.ticket and a.dest=={json.dumps(dest)},{json.dumps(dest)});local q=travel("board",{{service="regular",dest=a.dest,ticket=a.ticket}});return {{ok=q.ok,error=q.error}}''')
def read():
 return v('TRAVEL',B+'''local r=travel("state"); local a=r.regular; local p=LP.Character.HumanoidRootPart.Position;local h=LP.Character:FindFirstChildOfClass("Humanoid");local k=workspace["CC Expansion"].TidalLine.Greenfinch.PrimaryPart.Position;return {loc=r.location,p={x=p.X,y=p.Y,z=p.Z},k={x=k.X,z=k.Z},ride=LP:GetAttribute("CCFerryRide"),u=LP:GetAttribute("CCFerryUnderway"),phase=a.phase,seat=h.SeatPart and h.SeatPart.Name or "none",floor=h.FloorMaterial.Name,hasPass=a.ticket~=nil}''')
begin()
try:
 phase(13)
 pos(62,3.83,-15);time.sleep(.4)
 assert not read()['hasPass']
 pos(68.8,3.83,-14.7);time.sleep(.4)
 check_walk('East approach shared transfer',74.70,-15)
 assert accept('crossing')['ok']
 time.sleep(.45)
 assert read()['seat']!='none'
 phase(29)
 m=read(); assert m['u'] and m['k']['z']<-26 and abs(m['p']['x']-m['k']['x'])<5.6 and abs(m['p']['z']-m['k']['z'])<8,m
 phase(36)
 a=read();assert a['loc']=='crossing' and a['seat']=='none' and a['floor'] not in ['Air','Water'],a
 phase(49)
 assert accept('pier')['ok']
 time.sleep(.45)
 assert read()['seat']!='none'
 phase(65)
 m2=read();assert m2['u'] and m2['k']['z']<-26 and abs(m2['p']['x']-m2['k']['x'])<5.6 and abs(m2['p']['z']-m2['k']['z'])<8,m2
 phase(72)
 b=read();assert b['loc']=='pier' and b['seat']=='none' and b['floor'] not in ['Air','Water'],b
 (D/'ferry-fixture-evidence.json').write_text(json.dumps({'outboundInWater':m,'crossingArrival':a,'inboundInWater':m2,'pierArrival':b,'fullRealClock':False,'clientPath':'Studio RemoteFunction, Studio-only test phase override'},indent=2))
 print('PASS controlled schedule and both mechanical journeys',flush=True)
finally:stop()

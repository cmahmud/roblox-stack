from pathlib import Path
import hashlib,subprocess,json,sys,os
d=Path('/tmp/rivetline-r8')
s=Path(sys.argv[1] if len(sys.argv)>1 else 'skip-local.luau').read_text()
srcsha=hashlib.sha256(s.encode()).hexdigest()
assert 'local function nextSample(chain)' in s
old=Path('/tmp/ticketcases-r7/qa/Harness.luau').read_text()
pre=old[:old.index('local rgb=')].replace('function Obj:Play() calls+=1 end','''local snd={}
function Obj:Play() calls+=1;snd[#snd+1]=self.Name end''').replace('function Obj:ClearAllChildren() table.clear(self.children) end','''local clearCount={}
function Obj:ClearAllChildren()
 clearCount[self.Name]=(clearCount[self.Name] or 0)+1
 for _,c in ipairs(self.children) do c.Parent=nil end
 table.clear(self.children)
end''')+'''local Font={fromEnum=function()return {} end,new=function()return {} end}
function Obj:IsA(class) return self.ClassName==class or class=='GuiButton' and self.ClassName=='TextButton' end
function Obj:GetChildren()return table.clone(self.children)end
function UIS:GetLastInputType() return self.TouchEnabled and Enum.UserInputType.Touch or Enum.UserInputType.MouseButton1 end
function Obj:Destroy() self.Parent=nil;table.clear(self.children) end
local cold=true
'''
src=s[s.index('local rgb='):s.index('local function billboard(')]+s[s.index('local function mountMockCases()'):]
src=src.replace('pg.ScreenOrientation=Enum.ScreenOrientation.Sensor','')
src=src.replace('local function awaitingModel(i)','local function awaitingModel(i)\n   if cold then return true end')
post=old[old.index('local function expect(v,msg)'):old.index('--for _,profile in profiles do')]
body=r'''
local function f(n)
 local b=root:FindFirstChild(n,true)
 expect(b,n.." missing")
 return b
end
local prices={35,55,80,150,375,750,1250}
local verified=0
local simulated=0
local lastScripted=0
local pressed=0
local timer0=0
local handoff=0
local beforeAll=now
local function replay(i,taps,dt)
 local k=sf:GetAttribute("CaseReceipt")
 local oldOpen=f("PreviewOpen")
 expect(oldOpen.Active,"blocked by cold mesh")
 hit("PreviewOpen");mode("Reward")
 k+=1; attr("CaseReceipt",k);attr("CaseCompletion","instant")
 local held={f("OpenAgain"), f("Equip"), f("Keep"), f("Quicksell"), f("ItemName"), f("Amount"), f("CasePanel"), f("PrizeHousing"), f("Preview19"), f("SampleAccessory"),f("Result"),f("CutPaper")}
 local cap=held[10].CurrentCamera
 local initial=table.clone(clearCount)
 local timerBase=#timers
 local previousName=sf:GetAttribute("MockOutcome")
 for j=1,taps do
  local sn=calls
  timerBase=#timers
  local begin=now
  held[1].Activated:Fire()
  expect(now==begin,"deferred delivery")
  expect(calls==sn+2,"extra sound cues")
  expect(snd[#snd-1]:find("Cases_Steel",1,true) and snd[#snd]:find("Cases_Bell",1,true),"delayed or normal cues")
  expect(#timers==timerBase,"scheduled side effects")
  expect(#RS.RenderStepped.handlers==0,"animation was mounted")
  local id=(i-1+j)%7+1
  local qty=j%3+1
  attr("MockQuantity",qty);attr("MockUnitValue",prices[id]);attr("MockValue",prices[id]*qty)
  attr("MockPayout",0);attr("MockReopenFrom",k)
  mode("Reward")
  k+=1;attr("CaseReceipt",k);attr("CaseCompletion","instant")
  local current=sf:GetAttribute("MockOutcome")
  expect(current~=previousName,"frozen title")
  previousName=current
  expect(held[5].Text==current.." (×"..qty..")","stale name or quantity")
  expect(held[6].Text:find(compact(prices[id]*qty),1,true),"stale amount")
  expect(held[10].CurrentCamera==cap,"camera remount")
  expect(#held[10].children==2,"duplicate render tree")
  expect(held[10]:FindFirstChild("Local miniature") and #held[10]:FindFirstChild("Local miniature").children>=6,"missing geometry")
  for _,o in ipairs(held) do expect(o==f(o.Name),"remounted "..o.Name) end
  for _,name in {"CasePanel","PrizeHousing","Result","Art","SampleAccessory"} do expect(initial[name]==clearCount[name],"recleared "..name) end
  for _,name in {"TicketRibbon","Skip","ModelBench","UpperPin","LowerPin","Preview18","Preview20","Outwash"} do expect(not root:FindFirstChild(name,true),"unnecessary "..name) end
  if dt>0 then liveSeconds(dt);simulated+=dt end
  pressed+=1
 end
 local v=sf:GetAttribute("MockValue")
 hit("Quicksell");mode("Confirm")
 local stale=f("ConfirmSale");liveSeconds(.36)
 hit("CancelSale");mode("Reward")
 for _,btn in ipairs({held[1],held[2],held[3],held[4],stale}) do btn.Activated:Fire();mode("Reward");attr("CaseReceipt",k);attr("MockPayout",0) end
 hit("OpenAgain");k+=1;attr("CaseReceipt",k)
 expect(sf:GetAttribute("MockValue")~=v,"stale quote")
 hit("Quicksell");liveSeconds(.36);stale.Activated:Fire();mode("Confirm");attr("MockPayout",0)
 local sale=hit("ConfirmSale");mode("Sold");attr("MockPayout",sf:GetAttribute("MockValue"))
 sale.Activated:Fire();mode("Sold");attr("CaseReceipt",k)
 hit("CloseCases");mode("Closed");hit("Cases");mode("Select")
 liveSeconds(1.5);mode("Select")
 attr("Balance",10000);attr("Tix",36)
 verified+=1
end
for t=1,7 do
 UIS.TouchEnabled=t%2==0
 root.AbsoluteSize=Vector2.new( t%2==0 and 389 or 1094, t%2==0 and 704 or 559)
 pref=({90,100,115})[t%3+1]
 layout();hit("Cases");hit(tiers[t])
 if not sf:GetAttribute("SkipAnimation") then
   expect(not f("PreviewOpen").Active,"cold control false positive")
   hit("SkipAnimation")
 end
 replay(t,21,.2);replay(t,60,0)
 hit("SkipAnimation");attr("SkipAnimation",false)
 expect(not f("PreviewOpen").Active,"cold skipped after restore")
 hit("CloseCases")
end
print("PASS",verified,"cold starts",pressed,"repeats",simulated,"seconds real-reference cadence simulated",sf:GetAttribute("CaseReceipt"),"receipts")
'''
tests={}
for name,code in [('positive',src),('negative',src.replace('quantity=chain and (quantity%3+1) or 1','quantity=1'))]:
 t=pre+code+'\n'+post+body
 place=d/('skip-'+name+'.luau')
 place.write_text(t)
 r=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','25','--heap-mib','192','--json',str(place)],text=True,capture_output=True,timeout=40,cwd=d,env=dict(HOME=str(d),TMPDIR=str(d),PATH='/usr/bin:/bin'))
 j=json.loads(r.stdout)
 q=j['results'][0]
 print(name,q.get('log','')[-600:],q.get('error',''))
 tests[name]={'input_sha256':srcsha,'fixture_sha256':hashlib.sha256(t.encode()).hexdigest(),'headless':j}
 (d/'skip-test.json').write_text(json.dumps(tests,indent=2))
 if name=='positive':assert r.returncode==0 and 'PASS' in q['log']
 else:assert r.returncode!=0 and 'MockQuantity' in str(q)

from pathlib import Path
import json
p=Path(__file__).parent
D=Path.home()/'ROBLOX/Project Knowledge/20 Proposals/Ticket Deck v4 - Build 11 Prototype/Verification/Live Studio matrix.jsonl'
records=[json.loads(l) for l in D.read_text().splitlines()]
safe=[item for item in records if item['scale']==100 and item['requestedWallet']=='Docked']
def tbl(v):
 if isinstance(v,(tuple,list)):return '{'+','.join(map(tbl,v))+'}'
 return json.dumps(v)
matrix=tbl([(i['id'],i['safe'],i['touch'],i['native']) for i in safe])
raw=(p/'Industrial.Cases.client.luau').read_text()
helpers=raw[raw.index('local rgb='):raw.index('local function billboard')]
helpers=helpers.replace('pg.ScreenOrientation=Enum.ScreenOrientation.Sensor','').replace('local premium=Font.fromEnum(Enum.Font.Oswald)','local premium={}')
own=raw[raw.index('local function mountMockCases()'):]
preamble="""-- Isolated mock UI state test. No world, Roblox sessions, network or actual rendering.
local function signal()
 local s={handlers={}}
 function s:Connect(fn) table.insert(self.handlers,fn);return {Disconnect=function()table.clear(self.handlers)end} end
 function s:Fire(...) for _,fn in self.handlers do fn(...) end end
 return s
end
local calls=0
local Obj={}
function Obj:Clone() return self.instance.new('Sound') end
function Obj:Play() calls+=1 end
function Obj:Stop() end
function Obj:PivotTo(x) self.pivot=x end
function Obj:GetPropertyChangedSignal(k) return signal() end
function Obj:GetAttributeChangedSignal(k) return signal() end
function Obj:SetAttribute(k,v) self.attrs[k]=v end
function Obj:GetAttribute(k) return self.attrs[k] end
function Obj:ClearAllChildren() table.clear(self.children) end
function Obj:FindFirstChild(key,rec)
 for _,v in self.children do if v.Name==key then return v end end
 if rec then for _,v in self.children do local t=v:FindFirstChild(key,true);if t then return t end end end
end
local Instance={}
function Instance.new(c,parent)
 local o=setmetatable({instance=Instance,ClassName=c,Name=c,attrs={},children={},Activated=signal(),MouseEnter=signal(),MouseLeave=signal(),InputBegan=signal(),InputEnded=signal(),Changed=signal(),Visible=true,Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(0,0),AbsolutePosition=Vector2.new(0,0),AbsoluteSize=Vector2.new(1279,662)},{
 __index=Obj,__newindex=function(a,k,v) rawset(a,k,v); if k=='Parent' and v then table.insert(v.children,a) end end})
 o.Parent=parent;return o
end
local pg=Instance.new("PlayerGui")
local UIS={TouchEnabled=false,InputBegan=signal()}
local GuiService={ReducedMotionEnabled=false}
local TS={}
function TS:Create(obj,props,goal) return {Play=function()for k,v in goal do obj[k]=v end end,Cancel=function()end}end
local TweenInfo={new=function()return {} end}
local RS={IsStudio=function()return false end,RenderStepped=signal()}
local game={GetService=function(_,n) if n=="RunService" then return RS end error(n) end}
local timers={}
local task={spawn=function() end,delay=function(a,f)table.insert(timers,f)end,defer=function(f)table.insert(timers,f)end}
"""
tests="""
local function expect(v,msg)if not v then error(msg,2)end end
local function hit(name)
 local b=root:FindFirstChild(name,true);expect(b and b.Activated,'missing '..name)
 b.Activated:Fire({UserInputType=Enum.UserInputType.MouseButton1})
 return b
end
local function attr(key,eq)expect(sf:GetAttribute(key)==eq,key..' expected '..tostring(eq)..' got '..tostring(sf:GetAttribute(key))) end
local function mode(value)attr('CaseState',value) end
local function record(b) return {b.Position.X.Offset,b.Position.Y.Offset,b.Size.X.Offset,b.Size.Y.Offset} end
local function checkFit(title,bx,w,h,native)
 local x,y,bw,bh=unpack(bx)
 expect(x>=0 and y>=0 and (x+bw)<=w and (y+bh)<=h,title..' beyond safe area '..x..','..y..' '..bw..'x'..bh..' in '..w..'x'..h)
 for _,item in native do
  local a,b=item[2][1],item[2][2];local p,q=item[3][1],item[3][2]
  expect(x+bw<=a or y+bh<=b or x>=a+p or y>=b+q,title..' overlaps '..item[1])
 end
end
local profiles="""+matrix+"""
local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local choices,panes,actions,frames=0,0,0,0
local function geometries(title,w,h,native)
 local p=root:FindFirstChild("CasePanel",true);local x,y,bw,bh=unpack(record(p))
 checkFit(title,{x,y,bw,bh},w,h,native)
 local tar={"PreviewOpen","Odds","CloseCases","Skip","Keep","Quicksell","CancelSale","ConfirmSale","ShowCasePreview"}
 for _,id in tar do
  local button=p:FindFirstChild(id,true)
  if button then expect(button.Size.Y.Offset>=48 and button.Size.X.Offset>=48,title..' undersized '..id) end
 end
end
local function liveSeconds(n)
 for _=1,math.ceil(n*60) do
  RS.RenderStepped:Fire(1/60)
  local work=table.clone(timers);table.clear(timers)
  for _,fn in work do fn() end
  frames+=1
 end
end
for _,profile in profiles do
 local id,wh,touch,native=unpack(profile);local w,h=unpack(wh)
 UIS.TouchEnabled=touch;root.AbsoluteSize=Vector2.new(w,h)
 for _,scale in {90,100,115} do for _,top in {false,true} do
  walletTop=top;pref=scale;layout()
  checkFit(id..' gear',record(grip),w,h,native);checkFit(id..' wallet',record(wal),w,h,native)
  hit('SettingsGear');expect(opts.Visible,'settings missing')
  checkFit(id..' settings',record(opts),w,h,native)
  hit('Done');expect(not opts.Visible,'settings should close')
  hit('Cases');mode('Select')
  geometries(id..' register',w,h,native)
  attr('CaseView','Industrial Register');panes+=1
  if sf:GetAttribute('CaseLayout')=='Tabbed' then
   hit('ShowCasePreview');expect(root:FindFirstChild('SelectedCaseArt',true),'show art missing')
   geometries(id..' short exhibit',w,h,native);hit('ShowCasePreview');panes+=1
  end
  hit('Odds');attr('CaseOdds',true);hit('Odds');attr('CaseOdds',false)
  for i,name in tiers do hit(name);attr('CaseTier',name);choices+=1 end
  local rid=sf:GetAttribute('CaseReceipt')
  hit('PreviewOpen');mode('Opening');geometries(id..' opening',w,h,native)
  hit('Skip');mode('Reward');attr('CaseCompletion','skip')
  attr('CaseReceipt',rid+1);attr('MockOutcome','Coral Headphones')
  hit('Quicksell');mode('Confirm');hit('CancelSale');mode('Reward')
  hit('Quicksell');local sale=hit('ConfirmSale');mode('Select');sale.Activated:Fire();mode('Select');attr('MockDisposition','Quicksold #'..tostring(rid+1))
  if sf:GetAttribute('CaseLayout')=='Tabbed' and not root:FindFirstChild('Common',true) then hit('ShowCasePreview') end
  hit('Common');sf:SetAttribute('ReducedMotion',false)
  hit('PreviewOpen');mode('Opening')
  liveSeconds(.15);attr('CasePhase','latch')
  sf:SetAttribute('ReducedMotion',true)
  liveSeconds(.26);mode('Reward')
  hit('Keep');mode('Select');attr('MockDisposition','Kept #'..tostring(rid+2))
  attr('Balance',10000);attr('Tix',36)
  sf:SetAttribute('ReducedMotion',false)
  hit('PreviewOpen');mode('Opening');hit('CloseCases');mode('Closed')
  local count=calls
  liveSeconds(.10);expect(count==calls,'cancelled audio fired')
  actions+=1
 end end
end
for _,name in tiers do
 hit('Cases');hit(name);local rid=sf:GetAttribute('CaseReceipt')
 hit('PreviewOpen');mode('Opening');liveSeconds(.51)
 attr('CasePhase','hinge')
 UIS.TouchEnabled=true;root.AbsoluteSize=Vector2.new(390,730);layout()
 liveSeconds(.72);attr('CasePhase','reel')
 liveSeconds(2.05);mode('Reward');attr('CaseReceipt',rid+1);attr('CaseCompletion','natural')
 local strip=root:FindFirstChild("Ribbon",true)
 local item=strip:FindFirstChild("Preview19")
 local offset=strip.Position.X.Offset+item.Position.X.Offset+item.Size.X.Offset/2
 expect(math.abs(offset)<=.5,'winner pointer drift')
 hit('CloseCases');mode('Closed')
end
sf:SetAttribute('SoundEnabled',false)
local count=calls
hit('Cases');hit('Common');hit('PreviewOpen');liveSeconds(2.72);mode('Reward')
hit('CloseCases');mode('Closed');expect(count==calls,'mute leakage')
print('PASSED',actions,'viewport profiles;',panes,'selector paths;',choices,'tier choices;',frames,'frames;',sf:GetAttribute('CaseReceipt'),'mock receipts')
"""
(p/'fixture.luau').write_text(preamble+helpers+own+tests)


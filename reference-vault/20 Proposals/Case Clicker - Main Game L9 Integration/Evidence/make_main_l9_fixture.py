from pathlib import Path
out=Path(__file__).resolve().parent
base=Path('/private/tmp/caseclicker-live-l8-thumbnails/l8-entry-fixture.luau').read_text()
pre=base[:base.index('local RunService=game:GetService("RunService")')]
pre=pre.replace('local function boot(vw,vh)','local function boot(vw,vh,localMode)')
pre=pre.replace(' local Node={}',' local Node={}\n local previewRequests={}\n local attrs={}')
pre=pre.replace(' CanvasPosition=vector(0,0),IsLoaded=false,',' CanvasPosition=vector(0,0),IsLoaded=true,').replace('CanvasPosition=vector(0,0),IsLoaded=false,','CanvasPosition=vector(0,0),IsLoaded=true,')
pre=pre.replace(' local Instance={new=node}', ''' function Node:SetAttribute(k,v)
  local p=rawget(self,"props")
  local a=p.attributes or {};p.attributes=a;a[k]=v
  self:GetAttributeChangedSignal(k):Fire()
 end
 function Node:GetAttribute(k) return (rawget(self,"props").attributes or {})[k] end
 function Node:GetAttributeChangedSignal(k) return self:GetPropertyChangedSignal("Attr_"..k) end
 function Node:Invoke(...) return self.OnInvoke(...) end
 function Node:Destroy() self.Parent=nil end
 local Instance={new=node}''')
pre=pre.replace(' local Color3={fromHex=function(h)return h end}', ' local Color3={fromHex=function(h)return h end,fromRGB=function(r,g,b)return {r,g,b}end}')
pre=pre.replace(' local CatalogSearchParams=', ''' Enum.HumanoidRigType={R6={Name="R6"},R15={Name="R15"}}
 local CatalogSearchParams=''')
pre=pre.replace('RunService={IsStudio=function()return true end},','RunService={IsStudio=function()return localMode~=false end},')
pre=pre.replace('Players={LocalPlayer=localPlayer},UserInputService=', '''Players={LocalPlayer=localPlayer,CreateHumanoidModelFromDescriptionAsync=function(_,desc,kind,verification)
   previewRequests[#previewRequests+1]={id=desc.HatAccessory,rig=kind.Name,verification=verification}
   error("permission denied in test double")
  end},UserInputService=''')
pre=pre.replace('    if id==6803395856 then return {AssetId=id,AssetTypeId=46,Creator={CreatorType="User",CreatorTargetId=1}} end', '''    if id==10476359 or id==1365767 then return {AssetId=id,AssetTypeId=8,Creator={CreatorType="User",CreatorTargetId=1}} end
    if id==6803395856 then return {AssetId=id,AssetTypeId=46,Creator={CreatorType="User",CreatorTargetId=1}} end''')
pre=pre.replace('local game={PlaceId=0,','local game={PlaceId=localMode~=false and 0 or 1,')
pre=pre.replace('  delay=function(seconds,f)', '  wait=function() end,delay=function(seconds,f)')
pre=pre.removesuffix(' local exports\n do\n')
addon=(out/'CCLiveCatalogueL9Integration.client.luau').read_text()
adapter=(out/'main-catalogue-adapter.luau').read_text()
legacy=(out/'TicketDeckMainL9Bridge.client.luau').read_text()
desk='if pop or not inv.active then return end'
narrow='if not inv.active or pop~="Filter" then return end'
def snippet(marker):
    i=legacy.index(marker)
    return legacy[i:legacy.index('\n\t\tend,16,black,0,"filter") end',i)] if marker==desk else legacy[i:legacy.index('\n\t\t\tend,16,black,0,"filter")',i)]
desktop=snippet(desk)
tiny=snippet(narrow)
assert 'catalogueView.show()' in desktop and 'dropPopup();catalogueView.show()' in tiny
start='''local RS=services.RunService
local pg=playersGui
local ctr={open=0,close=0,hidden=0,denied=0}
local inv={active=true}
local pop=nil
local function dropPopup() pop=nil end
'''
middle='''local catalogueView=mountCatalogue({
    opened=function() ctr.open+=1 end,closed=function() ctr.close+=1 end,
    hidden=function() ctr.hidden+=1 end,unavailable=function(reason) ctr.denied+=1;ctr.deniedReason=reason end,
})
local invDesk=node("TextButton")
local invFilter=node("TextButton")
invDesk.Activated:Connect(function()
'''
middle+=desktop+'''
end)
invFilter.Activated:Connect(function()
'''+tiny+'''
end)
if localMode~=false then
 do
'''+addon+'''
 end
end
local function testFilter() pop="Filter";invFilter.Activated:Fire() end
return pg:FindFirstChild("TicketDeckLiveCatalogueL9"),catalogueView,invDesk,testFilter,ctr,calls,previewRequests,flush
end
'''
(out/'main-l9-entry-fixture.luau').write_text(pre+'\n'+start+adapter+middle+(out/'main-l9-entry-extra.luau').read_text())

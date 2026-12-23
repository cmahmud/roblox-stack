local sources=require("./place_sources")
local s=sources["StarterPlayer/StarterPlayerScripts/TicketDeckV4"]
local b=assert(s:find("-- Native, read-only per-item disclosure.",1,true))
local e=assert(s:find("local clientCustomTag = {",b,true))
local bind=assert(loadstring("return function(NetRE,clientEntitlements,lp,RemotesFolder,task)\n"..s:sub(b,e-1).."\nend"))()
local function m(path)return assert(loadstring(sources[path]))()end
local mods={}
for i=1,8 do mods[i]=m(("ServerScriptService/Config/RewardPools/Data%02d"):format(i)) end
local reg=m("ServerScriptService/Config/PoolRegistry").build(m("ServerScriptService/Config/CaseConfig"),mods)
local loot=m("ServerScriptService/Config/LootRng")
local pg=Instance.new("Folder");pg.Name="GuiSandbox";pg.Parent=workspace
local player={FindFirstChildOfClass=function(self,name)assert(name=="PlayerGui");return pg end}
local a=Instance.new("TextButton");a.Parent=pg
local luck=0;local requests=0
local rf={IsA=function(_,n)return n=="RemoteFunction"end}
function rf:InvokeServer(c,p)
	requests+=1
	return loot.skipOddsPage(c,luck,p,reg)
end
local remotes={FindFirstChild=function(self,n)assert(n=="SkipOdds","unrequested purchase route");return rf end}
local n={};local state={skipUnlock={enabled=false,ready=false,eligible=false,owned=false,priceId=0}}
bind(n,state,player,remotes,{spawn=function(fn) fn() end})
n.SkipDetails(a,1,1,false)
local gui=assert(pg:FindFirstChild("CaseOddsDisclosure"))
local host=assert(gui:FindFirstChild("CaseOdds"));local list=assert(host:FindFirstChild("FinalOutcomes"));assert(#list:GetChildren()==48,"24 real items and numeric odds")
assert(host.Case.Text=="Common Case · Luck 0" and host.Pages.Text:find("outcomes",1,true))
assert(not host.Unlock.Visible and not host.Unlock.Interactable and host.Meaning.Text:find("100%",1,true))
a:Destroy();assert(gui.Parent==pg,"modal is not tied to shop redraw")
luck=100;n.SkipRefresh(100);assert(requests==2);assert(host.Case.Text=="Common Case · Luck 100")
local anchor2=Instance.new("TextButton");anchor2.Parent=pg
n.SkipDetails(anchor2,7,999,true)
local g2=pg:FindFirstChild("CaseOddsDisclosure");local h=g2.CaseOdds
assert(gui.Parent==nil and h.Meaning.Text:find("Independent draws ×999",1,true))
assert(h.Unlock.Visible and not h.Unlock.Interactable and h.Unlock.Text=="Purchase unavailable")
assert(requests==3)
g2:Destroy();n.SkipRefresh(99);assert(requests==3)
print("Disabled actual modal: 24 real outcome rows + chances; live Luck refresh; 999-draw explanation; persistent during Shop repaint; disabled purchase control; no product prompt/quote; no orphan requests.")

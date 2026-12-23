-- U1: confined to the local mock client and one live wallet for the preview.
do
local Model=(function()
__MODEL__
end)()
local UpgradesArt=(function()
__ART__
end)()
__VIEW__
if UpgradesArt.observe then UpgradesArt.observe(sf) end
upgrade.model=Model.new({
 get=function(currency) return currency=="Tix" and tickets or balance end,
 set=function(currency,v)
  if currency=="Tix" then
   tickets=v
   tval.Text=compact(v)
   sf:SetAttribute("Tix",v)
  else
   balance=v
   sf:SetAttribute("Balance",v)
   tween(vv,{Value=v},.24)
  end
  task.defer(layout)
 end,
 skip=function() return sf:GetAttribute("SkipAnimation")==true end,
})
local up=mountUpgrades({
 root=root,sf=sf,frame=frame,box=box,scale=scale,label=label,button=button,
 TS=TS,s1=s1,s2=s2,play=play,fmt=compact,UpgradesArt=UpgradesArt,model=upgrade.model,
 close=function() if selected==8 then change(8);layout() end end,
 facetPaper=shopSurface.facetPaper,sound=shopSurface.u1Sound,scalePercent=function() return pref end,
 reduced=reduced,UIS=UIS,
})
local geometry
upgrade.reflow=function()
 if not upgrade.active then return end
 local w,h=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
 local f=pref/100
 local m=w<620 and 6 or 16
 -- Mobile CoreUI player list can overlap the far-right close control.
 local top=math.max(upgrade.walletBottom+8,h>w and 82 or 11)
 local dockY=deck.Position.Y.Offset
 local floor=dockY-7
 upgrade.narrow=floor-top<274
 if upgrade.narrow then floor=h-8 end
 local pw=math.min(w-m*2,math.floor(616*f))
 -- Keep the central content clear of thumbstick/jump in both landscape sizes.
 if h<w and h<435 and w>=530 then pw=math.min(pw,w-196,math.floor(w*.55)) end
 local ph=math.max(1,math.min(floor-top,math.round(458*f)))
 local x=math.floor((w-pw)/2)
 local y=math.max(top,floor-ph)
 upgrade.panelY=y
 deck.Visible=not upgrade.narrow
 local k=tostring(x)..":"..y..":"..pw..":"..ph..":"..pref
 if geometry~=k then geometry=k;up.Layout(x,y,pw,ph) end
end
upgrade.walletFits=function(y) wal.Visible=upgrade.walletBottom>0 and y>=upgrade.walletBottom end
upgrade.show=function()
 upgrade.active=true
 geometry=nil
 upgrade.reflow()
 up.Open()
end
upgrade.hide=function()
 upgrade.active=false;upgrade.narrow=false;upgrade.panelY=nil
 geometry=nil
 up.Close()
end
upgrade.back=function() if selected==8 then change(8);layout() end end
for _,key in ipairs({"Tix","Balance","SkipAnimation","ReducedMotion"}) do
 sf:GetAttributeChangedSignal(key):Connect(function() if upgrade.active then up.Refresh() end end)
end
sf:SetAttribute("UpgradesMockOnly",true)
end

"""Apply once to the assembled S2 client after the ShopView replacement.
All hooks are inside Ticket Deck's local preview; the HUD never modifies the model.
"""
import re

HUD = r'''
-- S2: a second face on the same mock clock, never a multiplier or an entitlement.
-- Position relative to the CoreUISafeInsets canvas, including a raised topbar wallet.
do
 local strip=frame(root,"LuckStrip",C("DEF8ED"),.055)
 strip.Visible=false
 local function round(o,r)
  local c=Instance.new("UICorner");c.CornerRadius=UDim.new(r,0);c.Parent=o
 end
 round(strip,.5)
 local outline=Instance.new("UIStroke")
 outline.Color=C("265847");outline.Thickness=1;outline.Transparency=.36;outline.Parent=strip
 local emblem=frame(strip,"Clover",ink,1)
 local stem=bar(emblem,.44,.42,.11,.57,C("14674B"),0);stem.Rotation=21
 for i=0,3 do
  local leaf=bar(emblem,.08+i%2*.43,.03+math.floor(i/2)*.4,.41,.4,
   i%3==0 and C("11734D") or C("209D68"),0)
  round(leaf,.45)
 end
 local pip=bar(emblem,.42,.35,.17,.17,C("FFD972"),0);round(pip,.5)
 local title=label(strip,"Luck","2× Luck","bold",14,C("125A40"))
 local clock=label(strip,"TimeLeft","","number",14,C("F3FFF9"))
 clock.BackgroundColor3=C("184839");clock.BackgroundTransparency=.025;round(clock,.5)
 local titleLimit,clockLimit=fitCaption(title),fitCaption(clock)
 local queued=false
 local function show(visible)
  if strip.Visible~=visible then strip.Visible=visible end
  if sf:GetAttribute("ShopS2BoostVisible")~=visible then sf:SetAttribute("ShopS2BoostVisible",visible) end
 end
 local function sync()
  if not sf.Parent then return end
  -- While open the Shop owns its live readouts; the extra HUD clock is dormant.
  if shopSurface.active then show(false);return end
  local now=os.clock()
  local left,expires=shopSurface.readMockLuck(now)
  if sf:GetAttribute("ShopLuckSeconds")~=left then sf:SetAttribute("ShopLuckSeconds",left) end
  if sf:GetAttribute("ShopS1BoostRemaining")~=left then sf:SetAttribute("ShopS1BoostRemaining",left) end
  if left<=0 then show(false);return end
  if not queued then
   queued=true
   -- Resolve from expiresAt on each wake: frame stalls and extensions cannot accumulate drift.
   task.delay(math.clamp(expires-now-left+1,.02,1),function() queued=false;sync() end)
  end
  local w,h=math.floor(root.AbsoluteSize.X),math.floor(root.AbsoluteSize.Y)
  if not wal.Visible or opts.Visible or tray.Visible or surface.active or inventorySurface.active
    or selected~=0 or w<260 or h<210 then show(false);return end
  local top=sf:GetAttribute("ResolvedWallet")=="Top center"
  local y=top and math.max(3,wal.Position.Y.Offset+wal.Size.Y.Offset+4) or 3
  local ceiling=math.min(deck.Position.Y.Offset,top and h or wal.Position.Y.Offset)-3
  local factor=math.clamp(pref/100,.9,1.15)
  if w<440 or h<360 then factor=math.min(factor,1.02) end
  local height=math.min(math.round(24*factor),ceiling-y)
  if height<19 then show(false);return end
  local value=ShopModel.clock(left)
  local width=math.min(math.round((128+math.max(#value-5,0)*8)*factor),w-12)
  local x=math.floor((w-width)/2)
  local gx,gy=grip.Position.X.Offset,grip.Position.Y.Offset
  if grip.Visible and gx<x+width+2 and gx+48>x-2 and gy<y+height+2 and gy+48>y-2 then show(false);return end
  local digitW=math.round((52+math.max(#value-5,0)*8)*factor)
  box(strip,x,y,width,height)
  box(emblem,5,math.floor((height-16)/2),16,16)
  box(title,22,0,width-digitW-26,height)
  box(clock,width-digitW-2,2,digitW,height-4)
  titleLimit.MaxTextSize=math.round(13*factor)
  clockLimit.MaxTextSize=math.round(14*factor)
  clock.Text=value
  show(true)
 end
 shopSurface.reflowLuck=sync
 shopSurface.luckStrip=strip
end
'''

CREDIT = r'''
	-- Preserve the +10 feedback without letting it cross the timer on short phones.
	local badge=shopSurface.luckStrip
	if badge and badge.Visible then
		local bx,by=badge.Position.X.Offset-wal.Position.X.Offset,badge.Position.Y.Offset-wal.Position.Y.Offset
		local bottom=by+badge.Size.Y.Offset
		if x+72>bx-2 and x<bx+badge.Size.X.Offset+2 and y+(top and 34 or 21)>by-2 and y-(top and 0 or 13)<bottom+2 then
			if top and wal.Position.Y.Offset+bottom+38<deck.Position.Y.Offset then
				y=bottom+3
			else
				local cw=math.min(72,badge.Position.X.Offset-6)
				credit.Size=UDim2.fromOffset(cw,21)
				x=bx-cw-4
			end
		end
	end'''

def apply(src):
    def one(anchor, new):
        nonlocal src
        if src.count(anchor)!=1:
            raise ValueError(f'S2 luck HUD: expected one {anchor!r}, found {src.count(anchor)}')
        src=src.replace(anchor,new)
    if 'shopSurface.reflowLuck' in src:
        raise ValueError('HUD already installed')
    model='local session = Model.new()'
    one(model,model+'\n    surface.readMockLuck=function(now) return session:remaining(now),session.expiresAt end')
    # Preserve the legacy diagnostics while showing the mock clock outside Shop.
    layout='sf:SetAttribute("UIScale",pref)'
    one(layout,layout+'\n\tif shopSurface.reflowLuck then shopSurface.reflowLuck() end')
    credit='local y=top and wal.Size.Y.Offset or -21'
    one(credit,credit+CREDIT)
    if len(hooks:=re.findall(r'local component=installShop\w*\(ctx,ShopModel,ShopArt\)',src))!=1:
        raise ValueError('S2 luck HUD: could not resolve Shop installation site')
    one(hooks[0],hooks[0]+'\n'+HUD)
    return src

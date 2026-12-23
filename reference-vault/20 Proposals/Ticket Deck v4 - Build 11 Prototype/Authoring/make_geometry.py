from pathlib import Path
src=Path('TicketDeckV4.client.luau').read_text()
geom=src.split('layout=function()',1)[1].split('root:GetPropertyChangedSignal',1)[0]
fmt=src[src.index('local function comma'):src.index('local function updateBalance')]
prefix=r'''
local MAX=9007199254740991
local root={AbsoluteSize={X=0,Y=0}}
local UIS={TouchEnabled=false}
local sf={v={}}
function sf:SetAttribute(k,v) self.v[k]=v end
local pref=100
local walletTop=false
local selected=0
local cells={}
for i=1,8 do cells[i]={button={AbsolutePosition={X=0}},pad={},face={},ic={},title={},sub={},inlay={}} end
local workTick={{Position={Y={Scale=.3}}}}
local bLimit,tLimit={},{}
local szButtons={{{},{},{},90},{{},{},{},100},{{},{},{},115}}
local UDim2={new=function(a,b,c,d) return {Y={Scale=c}} end,fromOffset=function(w,h) return {w=w,h=h} end}
local Enum={TextXAlignment={Left="Left",Center="Center"}}
local C=function(h) return h end
local full={"CLICK","INVENTORY","CASES","TRADE","SHOP","UPGRADES","MARKETPLACE","REBIRTH"}
local shorter={"CLICK","INVENTORY","CASES","TRADE","SHOP","UPGRADES","MARKET","REBIRTH"}
local tiny={"CLICK","INV.","CASES","TRADE","SHOP","UPGR.","MARKET","REBIRTH"}
local deck,bill,ticket,bval,tval,credit,bx,ti,grip,wal,tray,trayK,trayH,trayD,trayGlyph,close,opts,optTitle,relocate,done,relText={AbsolutePosition={X=0}},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{},{}
local function settle() end
local function box(obj,x,y,w,h) obj.rect={x=x,y=y,w=w,h=h}; if obj.AbsolutePosition then obj.AbsolutePosition.X=x end end
'''
test=r'''
local rows={{"720p",1280,720,false},{"1080p",1920,1080,false},{"1440p",2560,1440,false},{"4K",3840,2160,false},{"Ultrawide",3440,1440,false},{"Tablet portrait",768,966,true},{"Tablet landscape",1024,710,true},{"iPhone portrait",388,704,true},{"iPhone landscape",749,330,true},{"Compact phone portrait",320,503,true},{"Compact phone landscape",536,256,true}}
local n=0
local function intersects(a,b)return a.x<b.x+b.w and b.x<a.x+a.w and a.y<b.y+b.h and b.y<a.y+a.h end
for _,row in ipairs(rows) do
	for _,p in ipairs({90,100,115}) do for _,top in ipairs({false,true}) do
		local name,w,h,t=table.unpack(row)
		root.AbsoluteSize.X=w;root.AbsoluteSize.Y=h;UIS.TouchEnabled=t
		pref=p;walletTop=top;layout()
		local D,W=deck.rect,wal.rect
		assert(D.x>=0 and D.y>=0 and D.x+D.w<=w and D.y+D.h<=h,name.." deck out")
		assert(W.x>=0 and W.y>=0 and W.x+W.w<=w and W.y+W.h<=h,name.." wallet out")
		assert(not intersects(D,W),name.." wallet overlap")
		assert(D.w<=1010,name.." exceeds dock cap")
		for i,v in ipairs(cells) do
			local b=v.button.rect
			assert(b.w>=48 and b.h>=48,name.." below minimum: "..i.."/"..b.w.."x"..b.h)
			assert(b.x>=0 and b.y>=0 and b.x+b.w<=D.w and b.y+b.h<=D.h,name.." button out")
			for j=i+1,8 do assert(not intersects(b,cells[j].button.rect),name.." hitboxes overlap") end
		end
		n+=1
	end end
end
assert(compact(999)=="999")
assert(compact(1000)=="1,000")
assert(compact(999999)=="999,999")
assert(compact(1000000)=="1M")
assert(compact(99999999999999)=="99.99T")
assert(compact(9007199254740991)=="9Q")
assert(compact(98765432109,true)=="98.76B")
print("TD4_OFFLINE "..n.." geometry cases and seven amount formats passed. Real device GUI metrics not tested by this harness.")
'''
Path('geometry.luau').write_text(prefix+fmt+'\nlocal layout=function()'+geom+'\n'+test)


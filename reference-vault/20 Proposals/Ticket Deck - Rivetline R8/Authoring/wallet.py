"""Rivetline R8: the pair, not just Case-Bux, owns the screen center."""
def apply(source):
    def replace(a,b):
        nonlocal source
        assert source.count(a)==1,(a[:70],source.count(a))
        source=source.replace(a,b)
    def span(a,b,value):
        i=source.index(a)
        j=source.index(b,i+len(a))
        replace(source[i:j],value)

    replace('-- Videos 7–9: one light, amount-first capsule centered on the playfield.',
            '-- Videos 7–9: amount first. The Case-Bux + Tix pair owns the centerline.')
    span('local function comma(v)','local function updateBalance(v)',r'''-- R8: one notation for every counter, quote, quantity, receipt and overhead.
-- Slice digits instead of dividing by powers: 999,999,999 must never read 1B.
local function compact(v)
	if type(v)~="number" or v~=v or math.abs(v)==math.huge then return "—" end
	local negative=v<0 and "-" or ""
	local value=math.floor(math.abs(v))
	local digits=tostring(value)
	if value<1000 then return negative..digits end
	if value<1e6 then return negative..digits:sub(1,-4)..","..digits:sub(-3) end
	local base,power=digits:match("^([%d%.]+)[eE]%+?(%d+)$")
	local exponent=power and tonumber(power) or #digits-1
	if base then digits=base:gsub("%.","") end
	local suffix={"M","B","T","QD","QN","SX","SP","OC","NO","DC","UD","DD","TD","QDD","QND","SXD","SPD","OCD","NOD","VG"}
	local unit=suffix[math.floor(exponent/3)-1]
	local n=unit and (exponent%3)+1 or 1
	digits=digits.."00"
	local fraction=digits:sub(n+1,n+2):gsub("0+$","")
	return negative..digits:sub(1,n)..(fraction=="" and "" or "."..fraction)..(unit or "e"..exponent)
end
local comma=compact
''')
    replace('local shown=math.clamp(math.floor(v),0,MAX)','local shown=math.max(0,math.floor(v))')
    replace('local add=math.min(10,MAX-balance)','-- Larger Studio display fixtures are read-only: +10 is not exact above the safe integer limit.\n\tif balance>=MAX then return end\n\tlocal add=math.min(10,MAX-balance)')
    replace('credit.Text="+"..add','credit.Text="+"..compact(add)')
    replace('v==v and v>=0 and v<=MAX','v==v and v>=0 and v<math.huge')
    replace('t==t and t>=0 and t<=MAX','t==t and t>=0 and t<math.huge')
    replace('tval.Text=compact(tickets,true)','tval.Text=compact(tickets)')
    replace('local rap=label(q,"RAP","24,680 RAP",','local rap=label(q,"RAP",compact(24680).." RAP",')
    replace('local function fitCaption(t)','local function fitCaption(t)')
    replace('for _,t in ipairs({bval,tval}) do t.Font=Enum.Font.SourceSansBold end','for _,t in ipairs({bval,tval}) do t.Font=Enum.Font.SourceSansBold;t.TextWrapped=false end')
    span('\tlocal gap=4\n\tlocal cashW=','\tbLimit.MaxTextSize=',r'''	-- Use a symmetric gutter even on split screens. Compress the artwork
	-- before the figures. A large Tix sample never pushes Case-Bux off-axis.
	local gap=4
	local cashW=math.round(wh*3.74)
	local tixW=math.round(th*(2.32+math.max(0,#tval.Text-2)*.35))
	local lane=math.min(170,math.max(84,math.ceil(w*.24)))
	local available=effectiveTop and math.max(150,w-2*lane) or w-68
	if cashW+tixW+gap>available then
		local share=math.round((available-gap)*cashW/(cashW+tixW))
		cashW=math.clamp(share,math.floor((available-gap)*.50),math.floor((available-gap)*.61))
		tixW=available-gap-cashW
	end
	local ww=cashW+gap+tixW
	local wx=xx+4
	local wy=yy-54+math.floor((48-wh)/2)
	if effectiveTop then
		wx=math.floor((w-ww)/2)
		wy=1
		-- Roblox reports the unoccupied top bar in CoreUISafeInsets coordinates.
		-- Only move above 0 when the entire centered group fits; on portrait
		-- phones stay directly below the toolbar, not in its right-hand gap.
		if GuiService.TopbarInset then
			local barArea=GuiService:GetInsetArea(Enum.ScreenInsets.TopbarSafeInsets)
			if barArea and barArea.Min.X+5<=wx and wx+ww+5<=barArea.Max.X
				and barArea.Height>=wh+6 and barArea.Max.Y<=0 then
				wy=math.floor((barArea.Min.Y+barArea.Max.Y-wh)/2)
			end
		end
	else
		wx=math.max(6,math.min(wx,w-ww-60))
		if landscape and h<=425 then wx=7 end
	end
	box(wal,wx,wy,ww,wh)
	local inset=math.min(cashW,tixW)<73 and 3 or 5
	local billSize=math.min(wh-4,math.max(14,cashW-2*inset-59))
	local stubSize=math.min(th-4,math.max(14,tixW-2*inset-#tval.Text*7-2))
	local stubX=cashW+gap
	local stubY=math.floor((wh-th)/2)
	box(cashPaper,0,0,cashW,wh)
	box(tixPaper,stubX,stubY,tixW,th)
	box(bill,cashW-billSize-inset,math.floor((wh-billSize)/2),billSize,billSize)
	box(ticket,stubX+tixW-stubSize-inset,stubY+math.floor((th-stubSize)/2),stubSize,stubSize)
	box(bval,inset+2,0,cashW-billSize-2*inset-3,wh)
	box(tval,stubX+inset+1,stubY,tixW-stubSize-2*inset-2,th)
''')
    replace('surface.walletBottom=effectiveTop and wy+wh+5 or 0','surface.walletBottom=effectiveTop and math.max(1,wy+wh+5) or 0')
    replace('root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)','root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)\nif GuiService.TopbarInset then GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(layout) end')
    return source

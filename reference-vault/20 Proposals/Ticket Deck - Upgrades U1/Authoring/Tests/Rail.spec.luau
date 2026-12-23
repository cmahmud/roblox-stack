local UIS={TouchEnabled=false}
local cells=table.create(9,true)
local deck={}
local ticks=0
local function box(rail,x,y,w,h)
 rail.x=x; rail.y=y; rail.w=w; rail.h=h
end
local function verify(w,h,pref,canTouch)
 UIS.TouchEnabled=canTouch
 local lastY,lastX,upgX,upgY,upgW=-1,-1
 local portrait=h>w
	-- Use the same compact threshold as Cases, independent of whether a panel is open.
	local touch=UIS.TouchEnabled or h<420 or w<650
	local landscape=not portrait and touch
	local factor=pref/100
	local two=portrait or (landscape and w<472)
	local rows=two and 2 or 1
	local reserve=portrait and math.clamp(math.floor(h*.24),138,243) or landscape and (h>550 and math.max(224,math.floor(h*.323)) or math.clamp(math.floor(h*.31),108,148)) or 21
	-- Nine actions within the existing width cap. Narrow layouts use a double-width Click over two cells.
	local height=math.max(48,math.floor((portrait and 55 or landscape and 48 or 62)*factor+.5))
	local g=w<276 and 2 or w<600 and 3 or landscape and 4 or math.floor(6*factor+.5)
	local pad=w<276 and 3 or landscape and 5 or 6
	local margins=portrait and 10 or landscape and (two and 62 or 104) or 20
	local cap=math.floor((portrait and 530 or landscape and 790 or 900)*factor+.5)
	cap=math.min(cap,portrait and 570 or landscape and 835 or 1010)
	local dx=math.min(w-2*margins,cap)
	local needed=two and (48*5+4*g+2*pad) or (48*9+8*g+2*pad)
	if dx<needed then dx=math.min(w-6,needed) end
	-- Short, almost-square safe canvases: protect movement controls before growing the two rows.
	if two then height=math.max(48,math.min(height,math.floor((h-reserve-48-g-2*pad)/2))) end
	local dy=rows*height+(rows-1)*g+2*pad
	local xx=math.floor((w-dx)/2)
	local yy=math.max(48,h-reserve-dy)
	box(deck,xx,yy,dx,dy)
	local n=two and 5 or 9
	local useful=dx-2*pad-(n-1)*g
	local primary=two and 0 or math.min(useful-48*8,math.floor(useful*(landscape and .158 or .17)))
	for i,q in ipairs(cells) do
		local row=two and i>4 and 1 or 0
		local x,b
		if two then
			local col=i==1 and 0 or row==0 and i or i-5
			local span=i==1 and 2 or 1
			local start=math.floor(useful*col/5)
			x=pad+start+g*col;b=math.floor(useful*(col+span)/5)-start+(span-1)*g
		elseif i==1 then
			x=pad;b=primary
		else
			local rest=useful-primary
			local start=math.floor(rest*(i-2)/8)
			x=pad+primary+start+(i-1)*g;b=math.floor(rest*(i-1)/8)-start
		end

  local y=pad+row*(height+g)
  assert(x>=pad and y>=pad and x+b<=dx-pad and y+height<=dy-pad)
  assert(b>=48 and height>=48)
  assert((y==lastY and x-lastX==g) or (y>lastY and x==pad))
  if (two and i==4) or i==9 then assert(x+b==dx-pad) end
  if i==8 then upgX=x;upgY=y;upgW=b end
  if i==9 then assert(y==upgY and x==upgX+upgW+g) end
  lastY=y;lastX=x+b
 end
 assert(xx>=0 and xx+dx<=w and yy>=0 and yy+dy<=h and dx<=cap)
 assert(two==(portrait or (landscape and w<472)))
 assert(height>=48 and dx<=1010 and math.abs(2*xx+dx-w)<=1)
 if h>=300 then assert(yy+dy<=h-reserve) end
 for _,effectiveTop in ipairs({true,false}) do
 local shortSettings=(yy<298 or (landscape and h<560))
 	local ow,oh=math.min(330,w-16),math.min(236,h-16)
	local ox=math.clamp(xx+dx-pad-ow,8,math.max(8,w-ow-8))
	local oy=yy-oh-(effectiveTop and 9 or 61)
	if shortSettings then
		ox=math.floor((w-ow)/2);oy=math.max(5,math.floor((h-oh)/2))
		if landscape then ow=math.min(ow,math.max(240,w-212));ox=math.floor((w-ow)/2) end
	end

  oy=math.max(5,oy)
  assert(ox>=0 and oy>=0 and ox+ow<=w and oy+oh<=h)
  if not shortSettings then
    assert(oy+oh<=yy-7)
    if not effectiveTop then assert(oy+oh<=yy-54) end
  end
 end
 ticks+=1
end
for _,pref in ipairs({90,100,115}) do
 for _,touch in ipairs({true,false}) do
  for w=260,1200 do
   for _,h in ipairs({210,275,299,320,331,360,375,414,420,530,550,650,700,800,920,1024,1366}) do
    verify(w,h,pref,touch)
   end
  end
  for _,d in ipairs({{1280,720},{1920,1080},{2560,1440},{3840,2160},{3440,1440},{1366,768},{320,568},{393,852},{749,331},{844,390},{1024,768},{768,1024}}) do verify(d[1],d[2],pref,touch) end
 end
end
assert(ticks==96054)
print("PASS: "..ticks.." dock geometries; two settings modes each")

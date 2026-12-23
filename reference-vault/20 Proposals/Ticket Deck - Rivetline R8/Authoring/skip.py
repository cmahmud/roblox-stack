"""R8 instant openings: a local accessibility/gamepass preview, no entitlement or gameplay."""
def apply(source):
    s=source
    def sub(a,b):
        nonlocal s
        assert s.count(a)==1, (a,s.count(a))
        s=s.replace(a,b,1)
    # Retain the winner viewport, camera and model root; swap only its static miniature.
    sub('local function perspective(host,name)\n\tlocal v=Instance.new("ViewportFrame");', '''local function perspective(host,name,reuse)
	local v=reuse or Instance.new("ViewportFrame");''')
    sub('''	scale(v,0,0,1,1);v.Parent=host
	local cam=Instance.new("Camera");cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam
	local base=Instance.new("Model");base.Name="Local miniature";base.Parent=v''','''	if not reuse then scale(v,0,0,1,1);v.Parent=host end
	local cam=v.CurrentCamera or Instance.new("Camera")
	if not reuse then cam.FieldOfView=22;cam.Parent=v;v.CurrentCamera=cam end
	local base=v:FindFirstChild("Local miniature")
	if base then base:ClearAllChildren()
	else base=Instance.new("Model");base.Name="Local miniature";base.Parent=v end''')
    sub('''local function itemView(host,n)
	local P,lens,_,_,vp=perspective(host,"SampleAccessory")''','''local function itemView(host,n,reuse)
	local P,lens,_,_,vp=perspective(host,"SampleAccessory",reuse)''')
    sub('n>=5 and .30 or .39))\nend','n>=5 and .30 or .39))\n\treturn vp\nend')
    sub('local itemIndex=3','''local itemIndex=3
-- Local mock preference only. Distinct from one-shot Skip and Reduced Motion.
local instant=false
local quantity=1
local function quote() return pool[itemIndex][3]*quantity end
sf:SetAttribute("SkipAnimation",instant)''')
    sub('local ready=not awaitingModel(index)','local ready=instant or not awaitingModel(index)')
    sub('and open.Active and not awaitingModel(index) and balance','and open.Active and (instant or not awaitingModel(index)) and balance')
    # Existing title strip: full-height target, no extra row or world obstruction.
    a=s.index('    local headingW=oddsOpen and ')
    b=s.index('        if w>=418 then',a)
    s=s[:a]+'''    if not oddsOpen then
        local rightEdge=wide and listW-5 or tabbed and w-119 or w-51
        local sw=math.min(151,math.floor(rightEdge*.64))
        local sx=math.max(61,rightEdge-sw)
        sw=rightEdge-sx
        readout(panel,"Heading",title,5,0,sx-9,47,sx<83 and 22 or 27,text,Enum.Font.SourceSansBold,center)
        local toggle=button(panel,"SkipAnimation");box(toggle,sx,0,sw,48)
        local chip=edge(toggle,"Switch",sheet,0,9,sw,30)
        local tagW=sw<107 and 30 or 35
        local desc=readout(chip,"Caption",sw<110 and "Skip" or "Skip animation",2,0,sw-tagW-5,30,17,text,Enum.Font.SourceSansSemibold)
        local tag=edge(chip,"Status",sheet,sw-tagW-3,4,tagW,22)
        local flag=readout(tag,"State","",1,0,tagW-2,22,15,text,Enum.Font.SourceSansBold)
        local function paintSwitch()
            chip.BackgroundColor3=instant and C("C8F7D9") or C("E3EBF2")
            desc.TextColor3=instant and C("134D36") or C("2A445A")
            tag.BackgroundColor3=instant and C("176742") or C("455E74")
            flag.TextColor3=sheet;flag.Text=instant and "ON" or "OFF"
        end
        paintSwitch()
        toggle.Activated:Connect(function()
            if not active("Select") or panel:FindFirstChild("SkipAnimation")~=toggle then return end
            instant=not instant;sf:SetAttribute("SkipAnimation",instant)
            paintSwitch();syncDecision();soundMotion("catchA",instant and 1.24 or .89,.13)
        end)
    else
        readout(panel,"Heading",title,10,0,w>=418 and w-267 or w-66,47,26,text,Enum.Font.SourceSansBold,left)
'''+s[b:]
    sub('showArt and "Back to list" or "Preview",w-137,0,87,48','showArt and "List" or "Preview",w-117,0,68,48')
    # The direct pass does not allocate a ribbon, an opening rig, dust or a clock.
    sub('local winner=19','''local winner=19
local function nextSample(chain)
	-- Seven local previews and a demo stack size, not an RNG or inventory count.
	receipt+=1
	itemIndex=chain and (itemIndex%#pool+1) or index
	quantity=chain and (quantity%3+1) or 1
	ticket[winner]=itemIndex
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	sf:SetAttribute("MockUnitValue",pool[itemIndex][3])
	sf:SetAttribute("MockQuantity",quantity)
	sf:SetAttribute("MockValue",quote())
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
	sf:SetAttribute("CaseCompletion",instant and "instant" or "")
end
local function instantCue()
	-- One short, pooled confirmation; no latch, reel, delayed chord or sound gate.
	soundMotion("instant",({1,1.12,1.25,1.335,1.50,1.665,1.875})[itemIndex],.21)
end''')
    sub('elseif cue=="kept" then','''elseif cue=="instant" then
			hit("Steel",1.88,gain*.84)
			hit("Bell",pitch,gain*.76)
		elseif cue=="kept" then''')
    a=s.index('\tlocal framing={',s.index('local function makeRibbon('))
    b=s.index('\tlocal mask=frame(',a)
    table=s[a:b]
    s=s[:a]+s[b:]
    sub('local function makeRibbon(p,w,room,middle,chip,lip)',table.lstrip()+'''local function makeRibbon(p,w,room,middle,chip,lip)''')
    sub('itemName.Text=entry[1].." (×1)"','itemName.Text=entry[1].." (×"..compact(quantity)..")"')
    sub('amountLabel.Text=comma(entry[3])','amountLabel.Text=comma(quote())')
    sub('''	local bench=frame(panel,"ModelBench",ink,1)
	box(bench,bx,by,bw,bh)''','''	local bench
	if not instant then
		bench=frame(panel,"ModelBench",ink,1)
		box(bench,bx,by,bw,bh)
	end''')
    sub('''	local renderRibbon=makeRibbon(panel,w,room,middle,chip,lip)
	local particles=glowFx(panel,metal,index)''','''	local renderRibbon=not instant and makeRibbon(panel,w,room,middle,chip,lip)
	local particles=not instant and glowFx(panel,metal,index)
	local swapPrize
	if instant then
		local oldTitle=panel:FindFirstChild("Name")
		if oldTitle then oldTitle.Visible=false end
		box(housing,ox,prizeY,middle,prizeH)
		local hero=frame(panel,"Preview"..winner,ink,1)
		hero.ClipsDescendants=true
		box(hero,ox,prizeY+headH,middle,room)
		local art=frame(hero,"Art",ink,1)
		local size=math.min(room,middle)
		box(art,math.round((middle-size)/2),math.round((room-size)/2),size,size)
		local vp,shown
		swapPrize=function()
			if shown==itemIndex then return end
			shown=itemIndex
			-- One synchronous rebind. Same ViewportFrame, camera and card,
			-- with exactly the winning crop and key light of a normal opening.
			vp=itemView(art,itemIndex,vp)
			local cfg=framing[itemIndex];local zoom=cfg[1]
			scale(vp,.5-(.5-cfg[2])*zoom,.5-(.5-cfg[3])*zoom,zoom,zoom)
			vp.LightDirection=Vector3.new(-.10,-.86,.93)
			vp.Ambient=C("CCD4E0"):Lerp(C("ADBCCD"),.70)
		end
	end''')
    sub('local value,amount=entry[3],comma(entry[3])','local value,amount=quote(),comma(quote())')
    sub('and value==entry[3]','and value==quote()')
    sub('or pool[itemIndex][3]~=quoted','or quote()~=quoted')
    sub('''				if not ready() or balance<costs[index] or awaitingModel(index) then return end
				stampReceipt=k
				sf:SetAttribute("MockReopenFrom",k)
				state="Select";start()''','''				if not ready() or balance<costs[index] or (not instant and awaitingModel(index)) then return end
				stampReceipt=k
				sf:SetAttribute("MockReopenFrom",k)
				if instant then
					-- No rebuild, close, yield, debounce, replay or animation controller.
					-- Keep the four buttons, keyboard focus, title and stage mounted.
					nextSample(true)
					resultVersion+=1
					k,token=receipt,resultVersion
					entry=pool[itemIndex];value=quote();amount=comma(value)
					swapPrize();resetTitle();event();instantCue()
					return
				end
				state="Select";start()''')
    sub('''		apply(latest or OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false))
		result(fresh)''','''		if instant then swapPrize()
		else apply(latest or OpeningMotion.Sample(index,OpeningMotion.Duration(index,false),false)) end
		result(fresh)''')
    sub('''start=function()
	if not active("Select") then return end''','''start=function()
	if not active("Select") or balance<costs[index] then return end
	if instant then
		halt();sf:SetAttribute("MockReopenFrom",0)
		nextSample(false)
		oddsOpen=false;state="Reward"
		rebuild();instantCue()
		return
	end''')
    sub('halt();receipt+=1;itemIndex=index;ticket[winner]=itemIndex','halt();nextSample(false)')
    sub('''	sf:SetAttribute("MockPayout",0);sf:SetAttribute("CaseCompletion","")
	oddsOpen=false;state="Opening"
	sf:SetAttribute("MockOutcome",pool[itemIndex][1]);sf:SetAttribute("MockDisposition","")''','''	oddsOpen=false;state="Opening"''')
    return s

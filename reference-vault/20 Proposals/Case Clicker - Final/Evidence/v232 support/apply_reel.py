"""Case Clicker v2.3.2 art pacing, transform actual v2.3.1 place script map."""
from pathlib import Path
HERE = Path(__file__).resolve().parent

def one(source, before, after):
    assert source.count(before) == 1, "unexpected v2.3.1 anchor: " + before[:130]
    return source.replace(before, after, 1)

def apply(sources):
    key = next(k for k in sources if k.endswith("/TicketDeckV4"))
    h = sources[key]

    # Separate the belt's timebase from the existing latch/hinge schedule.
    # At every speed its midpoint still begins continuous deceleration.
    h = one(h, 'local v=limit((t-p.reel)/(p.lock-p.reel))\n\tlocal reel=reelDistance(t-p.reel,p.lock-p.reel)',
                  'local v=limit(t/p.lock)\n\tlocal reel=reelDistance(t,p.lock)')
    h = one(h, 'slot(p.reel-.042,"feed",1.35-p.mass*.32,.16+.115*p.heat)',
                  'slot(.02,"feed",1.35-p.mass*.32,.16+.115*p.heat)')
    h = one(h, 'local receipt=0\nlocal animation=nil',
        'local receipt=0\n' + (HERE/"reel_timing.luau").read_text() + 'local animation=nil')
    h = one(h, 'local function nextSample(requested,from)', 'local function nextSample(requested,from,clickedAt)')
    h = one(h, 'pendingOpenFrom=from or 0\n\topenInFlight=true',
                  'pendingOpenFrom=from or 0\n\tcaseArtTiming.dispatched(reqId,clickedAt)\n\topenInFlight=true')
    h = one(h, 'lastPresentedReceiptId=r.id\n\tserverLastReceipt=r',
                  'caseArtTiming.accepted(r.id,r.requestId,(instant or skipAnim or r.skipApplied==true) and "skip" or "normal")\n\tlastPresentedReceiptId=r.id\n\tserverLastReceipt=r')
    h = one(h, '''sf:SetAttribute("CaseArtReceiptId",r.id)
	sf:SetAttribute("CaseArtRevealMode",(instant or skipAnim or r.skipApplied==true) and "skip" or "normal")
	sf:SetAttribute("CaseArtRevealState","pending")
	sf:SetAttribute("CaseArtWaitMs",nil);sf:SetAttribute("CaseSkipVeilMs",nil);sf:SetAttribute("CaseArtPreloadState",nil)
	''', '')
    h = one(h, 'start=function(count,from)\n\tif batchActions:size()>0 then',
                  'start=function(count,from)\n\tlocal clickedAt=os.clock()\n\tif batchActions:size()>0 then')
    h = one(h, 'local okOpen,errCode=nextSample(count,dispatchFrom)',
                  'local okOpen,errCode=nextSample(count,dispatchFrom,clickedAt)')
    # Observe actual accepted presses, including those queued behind Skip opens.
    # Timestamps never influence pacing, eligibility, or sending.
    h = one(h, 'local q={running=false,cancelled=false,waiting=0,selling=false}',
                  'local q={running=false,cancelled=false,waiting=0,selling=false,pressTimes={}}')
    h = one(h, 'self.waiting=0\n\t\tself.cancelled=self.running',
                  'self.waiting=0;table.clear(self.pressTimes)\n\t\tself.cancelled=self.running')
    h = one(h, 'self.waiting+=1\n\t\t\treturn true',
                  'self.waiting+=1;table.insert(self.pressTimes,context.clickedAt or false)\n\t\t\treturn true')
    h = one(h, 'self.running=true;self.cancelled=false\n\t\tlocal function nextStep()',
                  'self.running=true;self.cancelled=false\n\t\tlocal clickedAt=context.clickedAt\n\t\tlocal function nextStep()')
    h = one(h, 'local nextContext=step(context)',
                  'local nextContext=step(context,clickedAt)')
    h = one(h, 'self.waiting-=1;context=nextContext;defer(nextStep);return',
                  'self.waiting-=1;clickedAt=table.remove(self.pressTimes,1);context=nextContext;defer(nextStep);return')
    h = one(h, 'self.waiting=0;self.running=false;self.cancelled=false;self.fullNotice=false',
                  'self.waiting=0;table.clear(self.pressTimes);self.running=false;self.cancelled=false;self.fullNotice=false')
    h = one(h, 'repeatOpen:submit({id=from,qty=count,tier=index,back=back},function(c)',
                  'repeatOpen:submit({id=from,qty=count,tier=index,back=back,clickedAt=os.clock()},function(c,pressedAt)')
    h = one(h, 'local ok,code=nextSample(c.qty,c.id)', 'local ok,code=nextSample(c.qty,c.id,pressedAt)')
    # Remove the old readiness gate. Keep both preload lanes; they do not own motion.
    a = h.index('    function api.ready()\n')
    b = h.index('    function api.takeSamples(index,hosts)',a)
    h = h[:a]+h[b:]
    a = h.index('\t-- A receipt is already committed. Hold the closed case for cold assets,')
    b = h.index('\tlocal reduceQueued=false\n\tanimation=OpeningMotion.Begin',a)
    h = h[:a]+'\tcaseArtTiming.opening(id)\n'+h[b:]
    h = one(h, '\t\t\tanimation=nil;state="Reward";sf:SetAttribute("CaseCompletion",why)',
                  '\t\t\tcaseArtTiming.ended(id)\n\t\t\tanimation=nil;state="Reward";sf:SetAttribute("CaseCompletion",why)')

    # Preserve a real band while native ImageLabels load. The distinct rarity
    # cards themselves remain visible; no result or preload gate on movement.
    h = one(h, 'local shift=math.round(pos)\n\t\tbelt.Position=', '''local shift=math.round(pos)
		-- Record a real pixel step of the moving strip only. The physical case,
		-- initial stationary frame and reduced-motion static pose do not count.
		if not f.reduced and shift~=math.round(5.5*chip) and active("Opening") then
			caseArtTiming.reel(receipt)
			if r>=1 then caseArtTiming.reelEnded(receipt) end
		end
		belt.Position=''')
    h = one(h, '''local open=f.reduced and reveal or math.clamp((f.reelFrame or 0)/.125,0,1)
		local feed=open*open*(3-2*open)
		local moving=feed<1 and reveal==0''', '''local feed=f.reduced and reveal or 1
		local fade=math.clamp(((f.lift or 0)-.54)/.46,0,1)
		local moving=not f.reduced and fade<1 and reveal==0''')
    h = one(h, 'box(bench,bx+j,by+math.round(bh*.05*feed),bw,bh)', '''-- The latches and lid still animate, above the already moving reel.
			local headroom=math.max(22,math.floor(midY-chip*.5-8))
			local modelW=math.min(bw,math.floor(headroom*1.85))
			box(bench,math.floor((w-modelW)*.5)+j,0,modelW,headroom)''')
    h = one(h, 'art.ImageTransparency=feed\n\t\t\t\tart.Ambient', 'art.ImageTransparency=fade\n\t\t\t\tart.Ambient')
    # Remove the obsolete veil timestamp (now receipt-bound in caseArtTiming).
    h = one(h, 'local api={veilStarted=nil}', 'local api={}')
    h = one(h, 'chosen=nil;table.clear(picker.queue);api.veilStarted=nil', 'chosen=nil;table.clear(picker.queue)')
    h = one(h, 'chosen=nil;api.veilStarted=nil;table.clear(picker.queue);table.clear(result.queue)',
                  'chosen=nil;table.clear(picker.queue);table.clear(result.queue)')
    a = h.index('-- Measure the *currently displayed* receipt,')
    b = h.index('-- Reusable, bounded row pool:',a)
    h = h[:a]+(HERE/"reel_result_art.luau").read_text()+'\n'+h[b:]
    h = one(h, 'revealPictures(host,list,3,y0,rh-3,sh,nil) -- veil only the art gutter, never a row action',
                  'revealPictures(list,false) -- per-row art placeholders, never a sale/action cover')
    h = one(h, 'if hero then revealPictures(panel,hero,ox,prizeY+headH,middle,room,{[collectibleUri(currentStack.entry)]=true}) end', '''local artwork=hero and hero:FindFirstChild("Art")
			revealPictures(artwork,true)''')
    sources[key]=h
    return sources

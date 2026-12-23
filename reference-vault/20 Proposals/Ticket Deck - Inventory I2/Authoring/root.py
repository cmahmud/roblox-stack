def apply(s):
    before='\tlocal data=InventoryModel.new()\n\tlocal inv=inventorySurface'
    after='\tlocal function stressOn() return RS:IsStudio() and sf:GetAttribute("InventoryStress")==true end\n\tlocal stress=stressOn()\n\tlocal data=InventoryModel.new(stress)\n\tlocal inv=inventorySurface'
    assert s.count(before)==1
    s=s.replace(before,after,1)
    before='\tinv.show=function()\n'
    after='\tinv.show=function()\n\t\tif stress~=stressOn() then stress=stressOn(); data=InventoryModel.new(stress) end\n'
    assert s.count(before)==1
    s=s.replace(before,after,1)
    before='''	local function sound(cue)
		soundMotion(cue or "tick",1.08,cue=="sold" and .58 or .34)
	end'''
    after='''	local lastGalleryTick=-math.huge
	local function sound(cue)
		cue=cue or "tick"
		if cue=="sold" then soundMotion("sold",1.12,.49)
		elseif cue=="amount" or cue=="tick" or cue=="select" or cue=="filter" then
			local now=os.clock()
			if now-lastGalleryTick<.052 then return end
			lastGalleryTick=now
			local pitch=cue=="amount" and 1.25 or cue=="filter" and 1.04 or 1.12
			soundMotion("tick",pitch,.31)
		elseif cue=="kept" then soundMotion("kept",1.15,.38)
		else soundMotion(cue,1.08,.31) end
	end'''
    assert s.count(before)==1
    return s.replace(before,after,1)

-- Sequential requests for explicit repeat presses only. The callback must
-- return the newly displayed receipt or stop. Never retry a failed request.
local function makeCaseRepeat(defer)
	local q={running=false,cancelled=false,waiting=0,selling=false}
	function q:cancel()
		self.waiting=0
		self.cancelled=self.running
	end
	function q:submit(context, step)
		if self.running then
			if self.cancelled then return false end
			if self.waiting>=16 then return false,"FULL" end
			self.waiting+=1
			return true
		end
		self.running=true;self.cancelled=false
		local function nextStep()
			if not self.cancelled then
				local nextContext=step(context)
				if nextContext and not self.cancelled and self.waiting>0 then
					self.waiting-=1;context=nextContext;defer(nextStep);return
				end
			end
			self.waiting=0;self.running=false;self.cancelled=false;self.fullNotice=false
		end
		nextStep()
		return true
	end
	return q
end

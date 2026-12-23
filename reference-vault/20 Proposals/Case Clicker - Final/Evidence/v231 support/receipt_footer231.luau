	local confirm,confirming
	local function hideConfirm()
		if confirm then confirm:Destroy();confirm=nil;confirming=nil end
	end
	local function syncConfirm()
		local a=batchActions.current
		if not a or a.receiptId~=id or a.phase~="confirm" then hideConfirm();return end
		if confirm and confirming==a then return end
		hideConfirm()
		confirming=a
		confirm=edge(host,"ConfirmSale",white,1,h-fh-39,bw-2,fh+38,0)
		local cb=math.max(63,math.min(103,math.floor(bw*.26)))
		readout(confirm,"Prompt",a.stackId and "Sell this reward?" or "Sell eligible rewards?",5,0,bw-12,25,16,text,Enum.Font.SourceSansBold,left)
		local check
		check=key(confirm,"DontAskAgain",(a.noAsk and "☑" or "□").." Don't ask again",3,27,bw-2*cb-9,fh,C("EAF1F7"),function()
			a.noAsk=not a.noAsk
			check.Caption.Text=(a.noAsk and "☑" or "□").." Don't ask again"
		end)
		check.Caption.TextScaled=true
		key(confirm,"Cancel","Cancel",bw-2*cb-4,27,cb-2,fh,C("D6E6F2"),function() a.respond(false) end)
		key(confirm,"Confirm","Confirm",bw-cb-3,27,cb-2,fh,C("FFA29C"),function() a.respond(true,a.noAsk) end)
	end
	key(host,"OpenAgain","Open Again",3,h-fh,fkey,fh,C("95CAFF"),function()
		surface.repeatCase("Reward",id)
	end)
	key(host,"SellResults","Sell All Results",5+fkey,h-fh,fkey,fh,C("FFA29C"),function() queueBatchAction(r,"Sell",nil) end)
	key(host,"KeepAll","Keep All",7+2*fkey,h-fh,fkey,fh,C("DBCAFF"),function()
		if batchActions:size()>0 then
			if netToastHook then pcall(netToastHook,"Let your queued reward actions finish first.",false) end
			return
		end
		if not openInFlight and not resyncLocked and not repeatOpen.running and not repeatOpen.selling then
			state="Select";soundMotion("kept",1,.30);rebuild()
		end
	end)

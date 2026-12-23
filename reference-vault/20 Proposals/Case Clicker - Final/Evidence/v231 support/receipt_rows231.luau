			local quantityLine=readout(row,"QuantityValue","",rh+3,math.floor(rh*.46),info,rh*.45,14,mid,Enum.Font.SourceSansSemibold,left)
			local canSell,canEquip,nextWear=false,false,"Equip"
			local b=key(row,"Sell","Sell",bw-2*kw-19,3,kw,rh-9,C("FFC2BC"),function()
				if canSell then queueBatchAction(r,"Sell",g[1]) end
			end)
			local eb=key(row,"Equip","Equip",bw-kw-16,3,kw,rh-9,C("ACEAC2"),function()
				if canEquip then queueBatchAction(r,nextWear,g[1]) end
			end)
			local function updateRow()
				-- Only update text and availability; a delayed acknowledgment must
				-- not replace the button another finger has just started to press.
				local owned=batchOwned(g[1])
				local group=r.groups[pos] or g
				local sold=(group[3] or 0)>=group[2]
				local unavailable=not sold and not owned
				quantityLine.Text=(sold and "SOLD  ·  " or "×"..comma(group[2]).."  ·  ")..compact(e.unitValue*group[2])
				canSell=not not eligibleBatchSale(group)
				canEquip=not sold and owned~=nil and owned.equippable==true
				local equipped=owned and (owned.equipped or table.find(serverEquipped,tostring(e.assetId)))
				nextWear=if equipped then "Unequip" else "Equip"
				local sellPending=batchActions.pending[batchActions:key(id,"Sell",g[1])]
				local wearPending=batchActions.pending[batchActions:key(id,"Equip",g[1])] or batchActions.pending[batchActions:key(id,"Unequip",g[1])]
				b.Caption.Text=sellPending and (sellPending.phase=="sending" and "Selling…" or "Queued")
					or sold and "Sold" or unavailable and "Gone" or owned and owned.locked and "Locked" or "Sell"
				eb.Caption.Text=wearPending and (wearPending.phase=="sending" and "Applying…" or "Queued") or nextWear
				b.BackgroundColor3=canSell and C("FFC2BC") or C("E0E5EA")
				eb.BackgroundColor3=canEquip and C("ACEAC2") or C("E0E5EA")
				b.Active=canSell;b.Interactable=canSell
				eb.Active=canEquip;eb.Interactable=canEquip
			end
			mounted[pos]={object=row,update=updateRow};updateRow()

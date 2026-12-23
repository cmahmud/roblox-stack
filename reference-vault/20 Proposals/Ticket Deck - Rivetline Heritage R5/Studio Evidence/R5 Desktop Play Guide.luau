task.spawn(function()
 local g=game.Players.LocalPlayer.PlayerGui:WaitForChild("TicketDeckV4",8)
 assert(game.PlaceId==0 and g and g:GetAttribute("Ready"))
 local r=g.SafeCanvas
 local f=r.CaseStudio
 local v=game:GetService("UserInputService"):CreateVirtualInput()
 local inset=game:GetService("GuiService"):GetGuiInset()
 local function stamp(tag,...) print("R5CAP_"..tag,DateTime.now().UnixTimestampMillis,...) end
 local function stampState(n)
  assert(g:GetAttribute("CaseState")==n,"Wanted "..n.." got "..tostring(g:GetAttribute("CaseState")))
 end
 local function waitFor(s,t)
  local d=os.clock()+t
  repeat task.wait(.025) until g:GetAttribute("CaseState")==s or os.clock()>=d
  stampState(s)
 end
 local function button(where,n)
  local b=where:FindFirstChild(n,true)
  assert(b and b:IsA("GuiButton") and b.AbsoluteSize.Y>=10,"Cannot locate actionable "..n)
  return b
 end
 local function point(b)
  local sc=b:FindFirstAncestorWhichIsA("ScrollingFrame")
  if sc then
   local dy=b.AbsolutePosition.Y-sc.AbsolutePosition.Y
   if dy<0 or dy+b.AbsoluteSize.Y>sc.AbsoluteSize.Y then
    sc.CanvasPosition=Vector2.new(0,math.max(0,sc.CanvasPosition.Y+dy-math.floor((sc.AbsoluteSize.Y-b.AbsoluteSize.Y)/2)))
    task.wait(.13)
   end
  end
  return b.AbsolutePosition+b.AbsoluteSize/2+inset
 end
 local function at(q,pause)
  v:SendMousePosition(q)
  task.wait(.06)
  v:SendMouseButton(q,Enum.UserInputType.MouseButton1,true,0)
  task.wait(.054)
  v:SendMouseButton(q,Enum.UserInputType.MouseButton1,false,0)
  task.wait(pause or .10)
 end
 local function tap(where,n,pause) at(point(button(where,n)),pause) end
 local function geometry(tier)
  local deadline=os.clock()+4
  while g:GetAttribute("CaseModelSource")=="Authored preview loading" and os.clock()<deadline do task.wait(.03) end
  assert(g:GetAttribute("CaseTier")==tier,tier.." not selected")
  assert(g:GetAttribute("CaseModelSource")=="Authoring mesh",tostring(g:GetAttribute("CaseModelSource")))
 end
 workspace:SetAttribute("CC07PreviewClock",13.5)
 if g:GetAttribute("CaseState")=="Closed" then tap(r.Deck,"Cases",.30) end
 stampState("Select")
 local wallet=g:GetAttribute("Balance")
 local prior=g:GetAttribute("CaseReceipt") or 0
 local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
 stamp("BEGIN",workspace.CurrentCamera.ViewportSize,r.AbsoluteSize,wallet)
 for i,tier in ipairs(tiers) do
  tap(f,tier,.20)
  geometry(tier)
  stamp("SELECT",tier,g:GetAttribute("CaseModelSource"),g:GetAttribute("CaseMeshStage"),g:GetAttribute("CaseLayout"))
  task.wait(i==6 and .47 or .31)
  local began=os.clock()
  tap(f,"PreviewOpen",.06)
  stampState("Opening")
  waitFor("Reward",6)
  assert(g:GetAttribute("CaseReceipt")==prior+1,"duplicate or skipped receipt")
  assert(g:GetAttribute("Balance")==wallet,"wallet mutated")
  prior+=1
  stamp("RESULT",tier,g:GetAttribute("MockOutcome"),prior,g:GetAttribute("CaseCompletion"),g:GetAttribute("CaseSampleAudioLoaded"),math.floor((os.clock()-began)*1000))
  task.wait(.62)
  if i==7 then
   local q=point(button(f,"Quicksell"));at(q,.13)
   stampState("Confirm");local b=button(f,"ConfirmSale")
   local p=point(b);assert((q-p).Magnitude>=47,"Double-tap target not separated")
   at(q,.06)
   assert(g:GetAttribute("CaseState")~="Sold","repeat tap caused sale")
   if g:GetAttribute("CaseState")=="Reward" then tap(f,"Quicksell",.27) end
   stampState("Confirm")
   task.wait(.25)
   tap(f,"ConfirmSale",.10)
   stampState("Sold")
   assert(g:GetAttribute("MockPayout")>0,"missing mock payout")
   stamp("SALE",g:GetAttribute("MockPayout"),g:GetAttribute("MockDisposition"))
   waitFor("Select",3)
  else 
   tap(f,"Keep",.10)
   assert(g:GetAttribute("CaseState")=="Kept" or g:GetAttribute("CaseState")=="Select","Keep did not commit")
   waitFor("Select",3)
  end
  assert(g:GetAttribute("Balance")==wallet,"mock disposition changed balance")
 end
 stamp("DONE",prior,wallet,g:GetAttribute("MockDisposition"))
end)

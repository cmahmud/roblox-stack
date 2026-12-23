-- Run only in the local mock Industrial Cases Play client via Studio Command Bar.
task.spawn(function()
 local g=game.Players.LocalPlayer.PlayerGui:WaitForChild("TicketDeckV4",8)
 assert(game.PlaceId==0 and g and g:GetAttribute("Ready"))
 local r=g.SafeCanvas
 local f=r.CaseStudio
 local v=game:GetService("UserInputService"):CreateVirtualInput()
 local inset=game:GetService("GuiService"):GetGuiInset()
 local function stamp(tag,...) print("INDCASE_"..tag,DateTime.now().UnixTimestampMillis,...) end
 local function note(x)
  assert(g:GetAttribute("CaseState")==x,"State wanted "..x..", got "..tostring(g:GetAttribute("CaseState")))
 end
 local function find(where,n)
  local b=where:FindFirstChild(n,true)
  assert(b and b:IsA("GuiButton"),"Cannot locate "..n)
  return b
 end
 local function scrollIntoView(b)
  local sc=b:FindFirstAncestorWhichIsA("ScrollingFrame")
  if sc then
   local dy=b.AbsolutePosition.Y-sc.AbsolutePosition.Y
   if dy<0 or dy+b.AbsoluteSize.Y>sc.AbsoluteSize.Y then
    sc.CanvasPosition=Vector2.new(0,math.max(0,sc.CanvasPosition.Y+dy-math.floor((sc.AbsoluteSize.Y-b.AbsoluteSize.Y)/2)))
    task.wait(.18)
   end
  end
 end
 local function tap(where,n,pause)
  local b=find(where,n)
  scrollIntoView(b)
  local q=b.AbsolutePosition+b.AbsoluteSize/2+inset
  v:SendMousePosition(q)
  task.wait(.09)
  v:SendMouseButton(q,Enum.UserInputType.MouseButton1,true,0)
  task.wait(.075)
  v:SendMouseButton(q,Enum.UserInputType.MouseButton1,false,0)
  task.wait(pause or .20)
 end
 workspace:SetAttribute("CC07PreviewClock",13.5)
 if g:GetAttribute("CaseState")=="Closed" then tap(r.Deck,"Cases",.30) end
 note("Select")
 local wallet=g:GetAttribute("Balance")
 local prior=g:GetAttribute("CaseReceipt") or 0
 stamp("BEGIN",workspace.CurrentCamera.ViewportSize,r.AbsoluteSize,wallet)
 for i,tier in ipairs({"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}) do
  tap(f,tier,.65)
  assert(g:GetAttribute("CaseTier")==tier,tier.." not selected")
  local deadline=os.clock()+4
  while g:GetAttribute("CaseMeshStage")=="Loading" and os.clock()<deadline do task.wait(.10) end
  stamp("SELECT",tier,g:GetAttribute("CaseModelSource"),g:GetAttribute("CaseMeshStage"),g:GetAttribute("CaseLayout"))
  tap(f,"PreviewOpen",.09)
  note("Opening")
  deadline=os.clock()+6
  repeat task.wait(.05) until g:GetAttribute("CaseState")~="Opening" or os.clock()>=deadline
  note("Reward")
  assert(g:GetAttribute("CaseReceipt")==prior+1,"duplicate or skipped receipt")
  assert(g:GetAttribute("Balance")==wallet,"wallet mutated")
  prior+=1
  stamp("RESULT",tier,g:GetAttribute("MockOutcome"),prior,g:GetAttribute("CaseCompletion"),g:GetAttribute("CaseSampleAudioLoaded"))
  task.wait(.68)
  if i==7 then
   tap(f,"Quicksell",.32)
   note("Confirm")
   tap(f,"ConfirmSale",.32)
  else tap(f,"Keep",.18) end
  note("Select")
  assert(g:GetAttribute("Balance")==wallet,"mock disposition changed balance")
 end
 stamp("DONE",prior,wallet,g:GetAttribute("MockDisposition"))
end)

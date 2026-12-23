-- Rebinding can silently leak old tint, old material or unsupported ink.
-- Check all 336 by ID across three different orderings and a reflow.
local p=profiles[MODEINDEX]
pref=100;walletTop=true;rotate(p)
function RS:IsStudio() return true end
sf:SetAttribute("InventoryStress",true)
enter()
local model=InventoryModel.new(true)
local fingerprints,used={},{}
local total,projected,lowest,highest,minGap,maxCenter,peak=0,0,1,0,1e9,0,0
local expected={6,9,30,18,12,17,17}
local artCounts={}
local function signature(b)
  local v=b:FindFirstChild("SampleAccessory",true)
  local pieces={}
  for _,part in v:GetDescendants() do
    if part:IsA("BasePart") then
     local color=part.Color
     table.insert(pieces,string.format("%.5f/%.5f/%.5f",color.R,color.G,color.B))
    end
  end
  local bk=b:FindFirstChild("Stock",true).BackgroundColor3
  local ink=b:FindFirstChild("ItemName",true).TextColor3
  return tostring(bk).." "..tostring(ink).." "..table.concat(pieces,","),#pieces
end
local function pass(sort,shouldProject)
  local rows=model:visible("",sort,"All")
  local list=iobj("Items")
  local n=ia("Columns")
  local pitch=iobj("Item"..rows[2].id).Position.X.Offset
  local side=ia("TileSize")
  local maxScroll=list.CanvasSize.Y.Offset-list.Size.Y.Offset
  local visited={}
  local bindCount=0
  for idx,row in rows do
    local y=math.floor((idx-1)/n)*pitch
    if idx%n==1 then
      list.CanvasPosition=Vector2.new(0,math.min(y,maxScroll));delta(.1)
    end
    local b=iobj("Item"..row.id)
    local who=b:GetAttribute("ItemId")
    expect(who==row.id and b:GetAttribute("Accessory")==row.name,"incorrect binding "..tostring(who))
    expect(b.Visible and not visited[who],"nonunique")
    visited[who]=true;bindCount+=1;total+=1
    local sig,count=signature(b)
    if fingerprints[who] then
      expect(fingerprints[who]==sig,"tint changed on rebind "..who..": "..row.name)
    else
      fingerprints[who]=sig
    end
    artCounts[row.art]=artCounts[row.art] or count
    expect(artCounts[row.art]==count,"part leak while recycling "..who)
    local pane=b:FindFirstChild("Accessory",true)
    for _,key in {"ItemName","Value","Quantity","LockMark","Equipped"} do
      local child=b:FindFirstChild(key,true)
      if child.Visible then
        disjoint(pane,child,p[1].." art "..who)
        contains(b,child,p[1].." decoration "..who)
      end
    end
    local qty=b:FindFirstChild("Quantity",true)
    expect(qty.Text=="×"..compact(row.quantity),"quantity stale")
    if shouldProject then
      local key=row.art.."/"..pane.Size.Y.Offset
      if not used[key] then
        used[key]=true
        local W,H,dx,dy,gap=report(b:FindFirstChild("SampleAccessory",true),pane)
        projected+=1
        lowest=math.min(lowest,math.max(W,H))
        highest=math.max(highest,math.max(W,H))
        minGap=math.min(minGap,gap)
        maxCenter=math.max(maxCenter,math.abs(dx),math.abs(dy))
        expect(math.abs(dx)<1 and math.abs(dy)<1 and gap>0,"art not centered "..row.id.." gap "..gap)
      end
    end
    peak=math.max(peak,ia("Pool"))
  end
  expect(bindCount==336,"missing fixtures")
end
pass("Recent",true)
sortby("RAP");pass("RAP",false)
sortby("Name");pass("Name",false)
sortby("Recent")
local names={}
for k,sig in pairs(fingerprints) do names[sig]=true end
local distinct=0
for k in pairs(names) do distinct+=1 end
expect(distinct==336,"some identical signatures "..distinct)
local b=iobj("Item21")
tap("Item21");tap("Equip");tap("Lock")
local panel=iobj("InventoryPanel")
local list=iobj("Items")
list.CanvasPosition=Vector2.new(0,list.CanvasSize.Y.Offset-list.Size.Y.Offset);delta(.2)
expect(iobj("SelectionName").Text=="Aurora Lantern","lost selection")
tap("Sell");ic("LastAction","Protected")
local target=MODEINDEX==8 and profiles[9] or profiles[8]
pref=115;rotate(target);delta(.3)
ic("Selected",21)
expect(iobj("SelectionName").Text=="Aurora Lantern","stale selection reflow")
local b=iobj("Item21")
contains(iobj("Items"),b,"selected card reflow")
local pad=b:FindFirstChild("LockMark",true)
local worn=b:FindFirstChild("Equipped",true)
local qty=b:FindFirstChild("Quantity",true)
local preview=b:FindFirstChild("Accessory",true)
expect(pad.Visible and worn.Visible,"lost lock / equip")
disjoint(pad,preview,"lock vs art");disjoint(worn,preview,"worn vs art")
tap("DismissItem");tap("CloseInventory")
print("PASS",p[1],"bindings",total,"distinct",distinct,"peak",peak,"projected",projected,"occupancy",lowest,highest,"gap",minGap,"center",maxCenter,"parts by art",table.concat(artCounts,","))


-- Detached sale UI: actual I2 sale patch with I1 shell, representative I2 stress rows.
rotate(profiles[1]);enter()
local a=ia("RAP");local b=ia("Quantity")
local function verifyPaid(q,p)
 ic("LastSoldQuantity",q);ic("LastPayout",p)
 a-=p;b-=q;ic("Quantity",b);ic("RAP",a);attr("Balance",10000);attr("Tix",36)
end
local function offer(n,price)
 ic("OfferValid",true);ic("OfferQuantity",n);ic("OfferTotal",n*price)
 expect(iobj("Total").Text:find(compact(n*price),1,true),"wrong payout label")
end
tap("Item1");tap("Sell",false)
local early=iobj("ConfirmSale");expect(not early.Active,"armed immediately")
early.Activated:Fire();ic("RAP",a);ic("Quantity",b)
tap("DontAskAgain");attr("ConfirmSales",true)
tap("CancelSale");attr("ConfirmSales",true);ic("RAP",a)
tap("Sell");delta(.4)
local m=iobj("Amount")
expect(m.ClassName=="TextBox" and m.Text=="1","typed amount missing")
local raw={"","00","0"," 3","3 ","1 1","1 2 3","-1","+2","1.0","1.2",".5","e","nan","NaN","INF","0xff","1e0","1,000","١","十九","19","99999999999999999",string.rep("2",1024)}
for _,v in raw do
 local old=iobj("ConfirmSale")
 m.Text=v;delta(.4);ic("OfferValid",false);ic("OfferTotal",0);ic("OfferQuantity",0)
 local invalid=iobj("ConfirmSale");expect(not invalid.Active and not invalid.Selectable,"enabled invalid text")
 old.Activated:Fire();invalid.Activated:Fire();m.FocusLost:Fire(true);ic("RAP",a);ic("Quantity",b)
end
m.Text="00003";offer(3,35);m.Focused:Fire();m.FocusLost:Fire(true);ic("RAP",a)
local stale=iobj("ConfirmSale");m.Text="4";stale.Activated:Fire();ic("RAP",a);offer(4,35)
tap("SellAll");offer(18,35);tap("AddOne");offer(18,35);tap("TakeOne");offer(17,35)
tap("AddOne");offer(18,35);m.Text="";tap("AddOne");offer(1,35)
m.Text="2.0";rotate(profiles[8]);delta(.4);expect(iobj("Amount").Text=="2.0","lost invalid text")
ic("OfferValid",false);iobj("ConfirmSale").Activated:Fire();ic("RAP",a)
iobj("Amount").Text="12";rotate(profiles[9]);delta(.4);offer(12,35)
expect(iobj("Amount").Text=="12","lost after rotation")
tap("DontAskAgain");local sold=tap("ConfirmSale");sold.Activated:Fire();verifyPaid(12,420)
attr("ConfirmSales",false);has(1,"Quantity",6)
tap("Item1");tap("Sell");expect(find("Amount"),"off removed picker")
expect(not find("DontAskAgain"),"asked twice");ic("SaleMode","Quantity")
iobj("Amount").Text="5";offer(5,35)
confirmnow();verifyPaid(5,175);has(1,"Quantity",1)
tap("Item1");tap("Sell");verifyPaid(1,35);expect(not find("Item1"),"last copy remains")
tap("Item6");tap("Sell");ic("LastAction","Protected");ic("RAP",a)
tap("Item19");tap("Sell");ic("SaleMode","Quantity")
qaData:lock({19},true);delta(.5);iobj("ConfirmSale").Activated:Fire();ic("OfferValid",false);ic("RAP",a)
qaData:lock({19},false);iobj("Amount").Text="4";ic("OfferValid",false);ic("RAP",a);tap("CancelSale");tap("DismissItem")
tap("Bulk");tap("Item19");tap("BulkSell");ic("SaleMode","Quantity")
offer(5,1025);iobj("Amount").Text="2";offer(2,1025);confirmnow();verifyPaid(2,2050);has(19,"Quantity",3)
tap("Bulk");tap("Item19");tap("Item6");tap("BulkSell");verifyPaid(3,3075);ic("LastSkippedLocks",1);has(6,"Quantity",2)
tap("Item36");tap("Sell");tap("SellAll");offer(987654321098,35)
expect(iobj("Amount").Text=="987654321098","abbr quantity field")
expect(iobj("ExactPayout").Text=="34,567,901,238,430","incorrect exact payout: "..iobj("ExactPayout").Text)
tap("TakeOne");offer(987654321097,35);confirmnow();verifyPaid(987654321097,34567901238395)
has(36,"Quantity",1)
tap("Item109");tap("Sell");verifyPaid(1,1800000000000000)
setSaleConfirmEnabled(true)
tap("Item17");tap("Sell")
local configurations,targets=0,0
table.insert(profiles,{"square",{455,455},true,{}})
table.insert(profiles,{"short",{507,210},true,{}})
for _,p in profiles do
 for _,scale in {90,100,115} do
  for _,wallet in {false,true} do
   pref=scale;walletTop=wallet;rotate(p);delta(.4);ic("State","Confirm")
   iobj("Amount").Text="7";offer(7,325)
   local panel=iobj("Window")
   contains(iobj("InventoryPanel"),iobj("WindowRim"),titled(p));contains(root,panel,titled(p))
   local controls={"Product","Amount","TakeOne","AddOne","SellAll","Total","DontAskAgain","ConfirmSale","CancelSale"}
   for i,name in controls do
    local u=iobj(name)
    contains(panel,u,titled(p))
    if (u.ClassName=="TextButton" or u.ClassName=="TextBox") and p[3] then
     expect(u.Size.Y.Offset>=48 and u.Size.X.Offset>=48,titled(p)..name.." under touch")
     targets+=1
    end
    for j=1,i-1 do
      disjoint(u,iobj(controls[j]),titled(p))
    end
   end
   configurations+=1
  end
 end
end
tap("SellAll");confirmnow();verifyPaid(8,2600)
tap("Bulk");tap("Item6");tap("Item20");tap("BulkSell");ic("OfferQuantity",1);ic("OfferTotal",1425000)
expect(iobj("Product").Text:find("1 locked stack excluded",1,true),"grammar")
confirmnow();verifyPaid(1,1425000);ic("LastSkippedLocks",1)
print("PASS","bad inputs",#raw,"layouts",configurations,"touch targets",targets,"version/lock/opt-out/rotation/bulk/mixed/replay/keyboard/12-digit/1.8QD")

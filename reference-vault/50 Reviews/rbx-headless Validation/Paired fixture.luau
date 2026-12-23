local balances=table.create(32,10000)
local log={}
local applied,repeated,rejected=0,0,0
for i=1,24000 do
 local from=(i*29)%32+1
 local to=(i*11+7)%32+1
 local amount=i%8+1
 local id=if i%4==0 then i-1 else i
 if log[id] then
  repeated+=1
 elseif from==to or balances[from]<amount then
  rejected+=1
 else
  balances[from]-=amount
  balances[to]+=amount
  log[id]=true
  applied+=1
 end
end
local sum=0
local split=0
for i,v in ipairs(balances) do
 assert(v>=0)
 sum+=v
 split+=i*v
end
assert(sum==320000)
assert(applied+repeated+rejected==24000)
return {sum=sum,weighted=split,applied=applied,repeated=repeated,rejected=rejected}

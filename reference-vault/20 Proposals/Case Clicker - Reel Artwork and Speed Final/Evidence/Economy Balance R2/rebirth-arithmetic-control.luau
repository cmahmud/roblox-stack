local desired=100
local level=100
local price,unitValue = 3500,5350
local draws = 0
local function opening(cash, request)
  if request<1 or request>level or request%1~=0 or request>math.floor(cash/price) then return nil end
  draws += 1
  return cash-request*price, request*unitValue
end
assert(opening(349999,desired)==nil and draws==0)
local left,sale=opening(350000,desired)
assert(left==0 and sale==535000 and draws==1)
local billion=1000000000
local locked=9000000000
local cash,unlocked=660000000,340000000
assert(cash+unlocked-1<billion and cash+unlocked==billion and locked>billion)
local bank,remainder=0,0
for _,earned in ipairs({1500000000,1500000000}) do
  local micros=remainder+earned
  bank += math.floor(micros/billion)
  remainder=micros%billion
end
assert(bank==3 and remainder==0)
for l=0,50 do assert(math.max(30,80-l)==80-l) end
print("Detached invariant checks passed")

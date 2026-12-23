local players=game:GetService('Players'):GetPlayers()
assert(#players==2,'run with exactly two simulated clients')
local q=game:GetService('ReplicatedStorage'):FindFirstChild('SampleQuote')
assert(q and q:IsA('RemoteFunction'),'server startup must create fixture remote')
local totals={}; local balance=10000
for i=1,500000 do
    local prize=(i*17)%41
    local price=(i*7)%53
    if balance>=price then balance+=prize-price end
    assert(balance>=0,'mock balance must never become negative')
    totals[prize]=(totals[prize] or 0)+1
end
local n=0;for _,v in pairs(totals) do n+=v end
assert(n==500000 and totals[0]==12195,'ledger fixture count mismatch')
print('LEDGER_OK',balance)

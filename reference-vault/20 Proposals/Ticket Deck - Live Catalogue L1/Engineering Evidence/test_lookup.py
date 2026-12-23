from lookup import lookup
from copy import deepcopy
state={"identity":{"id":1365767,"name":"Valkyrie Helm","itemType":"Asset","assetType":8,"creatorType":"User",
   "creatorTargetId":1,"itemRestrictions":["Limited"],"collectibleItemId":"0d1d5570-68e5-49d8-8c9e-fdb777863bd0"},
   "rap":{"recentAveragePrice":276828,"priceDataPoints":[{"date":"2022-11-24T00:00:00Z"},{"date":"invalid"},
   {"date":"2025-01-31T00:00:00Z"}],"lowestResalePrice":99999}}
def run(records,aid="1365767"):
    calls=[]
    def fetch(url):
        calls.append(url)
        src="identity" if url.startswith("https://catalog.roblox.com") else "rap"
        return records[src],{"url":url}
    try:
        return lookup(aid,fetch),calls
    except ValueError:
        return None,calls
base,calls=run(state)
assert base["robloxReportedRap"]==276828 and base["currency"]=="Robux" and base["assetId"]=="1365767"
assert len(calls)==2 and calls[1]=="https://economy.roblox.com/v1/assets/1365767/resale-data" and base["collectibleItemId"] not in calls[1]
assert base["effectiveUtc"] is None and base["inGameValuation"] is None and base["latestSaleChartUtc"]=="2025-01-31T00:00:00+00:00"
for value in (None,0,-25,False,"123",123.0):
    s=deepcopy(state);s["rap"]["recentAveragePrice"]=value
    row,calls=run(s)
    assert row["robloxReportedRap"] is None and row["quoteStatus"]=="no_positive_rap_returned" and len(calls)==2
for flags in ([],None,["Collectible"],["Limited","LimitedUnique"]):
    s=deepcopy(state);s["identity"]["itemRestrictions"]=flags
    row,calls=run(s)
    assert len(calls)==1 and row["robloxReportedRap"] is None and row["rapSource"] is None
for key,bad in [("id",1365768),("creatorTargetId",True),("creatorTargetId",2),("creatorType","Group"),("assetType",19),("itemType","Bundle")]:
    s=deepcopy(state);s["identity"][key]=bad
    row,calls=run(s)
    assert row is None and len(calls)==1
s=deepcopy(state);s["rap"]["assetId"]=1365768
assert run(s)[0] is None
for aid in ("0","01365767","abc","-1365767","9007199254740992"):
    row,calls=run(state,aid)
    assert row is None and not calls
print("23 fixture cases passed: exact identity/ID domains, source metadata, verification-before-price, no fallback estimates.")


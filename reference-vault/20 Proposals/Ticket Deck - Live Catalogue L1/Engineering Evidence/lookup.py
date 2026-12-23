#!/usr/bin/env python3
"""Single explicitly nominated official accessory; local metadata/RAP receipt only."""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.error
import urllib.request
import uuid

ACCESSORY_TYPES={8,18,41,42,43,44,45,46,47,64,65,66,67,68,69,70,71,72,76,77,79,88,89,90}
MAX_BODY=512_000

def exact_id(token):
    if not re.fullmatch(r"[1-9][0-9]{0,15}",token) or int(token)>2**53-1:
        raise ValueError("Use one canonical decimal Roblox asset ID.")
    return token

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs):
        return None

def utc():
    return dt.datetime.now(dt.timezone.utc).isoformat()

def official_get(url):
    req=urllib.request.Request(url,headers={"Accept":"application/json"},method="GET")
    # No cookie processor, auth handler or redirects; no proxies or endpoint switching.
    client=urllib.request.build_opener(urllib.request.ProxyHandler({}),NoRedirect())
    with client.open(req,timeout=8) as response:
        payload=response.read(MAX_BODY+1)
        if len(payload)>MAX_BODY or response.status!=200:
            raise ValueError("Unusable provider response.")
        data=json.loads(payload)
        if not isinstance(data,dict):
            raise ValueError("Expected a JSON object.")
        receipt={"url":url,"observedUtc":utc(),"serverDate":response.headers.get("Date"),
          "cacheAgeSeconds":response.headers.get("Age"),"sha256":hashlib.sha256(payload).hexdigest()}
        return data,receipt

def classical_status(flags):
    if not isinstance(flags,list) or not all(isinstance(v,str) for v in flags):
        return "unknown"
    limited,unique="Limited" in flags,"LimitedUnique" in flags
    if limited and unique:
        return "conflicting_classic_flags"
    if limited or unique:
        return "Limited U" if unique else "Limited"
    return "Collectible (not confirmed classic Limited)" if "Collectible" in flags else "not_classic_limited"

def uuid_string(v):
    try:
        return str(uuid.UUID(v)) if isinstance(v,str) and len(v)==36 else None
    except ValueError:
        return None

def latest(data):
    latest_date=None
    if not isinstance(data,list):
        return None
    for point in data:
        if not isinstance(point,dict) or not isinstance(point.get("date"),str):
            continue
        t=point["date"]
        if len(t)>40:
            continue
        try:
            d=dt.datetime.fromisoformat(t.replace("Z","+00:00"))
        except ValueError:
            continue
        if d.tzinfo is not None:
            d=d.astimezone(dt.timezone.utc)
            latest_date=d if latest_date is None or d>latest_date else latest_date
    return latest_date.isoformat() if latest_date is not None else None

def lookup(token, fetch=official_get):
    aid=exact_id(token)
    identity_url=f"https://catalog.roblox.com/v1/catalog/items/{aid}/details?itemType=Asset"
    asset,identity_receipt=fetch(identity_url)
    name=asset.get("name")
    if (type(asset.get("id")) is not int or asset["id"]!=int(aid)
            or asset.get("itemType")!="Asset" or asset.get("creatorType")!="User"
            or type(asset.get("creatorTargetId")) is not int or asset["creatorTargetId"]!=1
            or type(asset.get("assetType")) is not int or asset["assetType"] not in ACCESSORY_TYPES
            or not isinstance(name,str) or not name.strip() or len(name)>240):
        raise ValueError("Identity was not confirmed as an official Roblox accessory.")
    status=classical_status(asset.get("itemRestrictions"))
    out={
      "assetId":aid,"collectibleItemId":uuid_string(asset.get("collectibleItemId")),
      "creatorType":"User","creatorId":"1","name":name,"assetType":asset["assetType"],
      "classicStatus":status,"identitySource":identity_receipt,
      "robloxReportedRap":None,"currency":"Robux","effectiveUtc":None,"latestSaleChartUtc":None,
      "rapSource":None,"quoteStatus":"not_confirmed_classic_limited","inGameValuation":None
    }
    if status not in {"Limited","Limited U"}:
        return out
    rap_url=f"https://economy.roblox.com/v1/assets/{aid}/resale-data"
    resale,rap_receipt=fetch(rap_url)
    reported_asset=resale.get("assetId")
    if reported_asset is not None and (type(reported_asset) is not int or reported_asset!=int(aid)):
        raise ValueError("Resale response identified a different asset.")
    out["rapSource"]=rap_receipt
    out["latestSaleChartUtc"]=latest(resale.get("priceDataPoints"))
    value=resale.get("recentAveragePrice")
    if type(value) is int and 0<value<=2**53-1:
        out["robloxReportedRap"]=value
        out["quoteStatus"]="observed_legacy_quote_effective_time_unknown"
    else:
        out["quoteStatus"]="no_positive_rap_returned"
    return out

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("assetId")
    args=parser.parse_args()
    try:
        print(json.dumps(lookup(args.assetId),ensure_ascii=False,indent=2))
    except urllib.error.HTTPError as e:
        # Do not retry on the user's behalf, switch hosts, or guess a reset time.
        print(json.dumps({"quoteStatus":"request_failed","httpStatus":e.code,
                          "retryAfter":e.headers.get("Retry-After") if e.code==429 else None}),file=sys.stderr)
        return 2
    except (OSError, ValueError) as e:
        print(json.dumps({"quoteStatus":"request_failed","message":str(e)}),file=sys.stderr)
        return 2
    return 0

if __name__=="__main__":
    sys.exit(main())


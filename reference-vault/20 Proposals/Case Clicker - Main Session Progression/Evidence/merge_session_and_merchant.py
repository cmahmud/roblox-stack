from pathlib import Path
import json, hashlib, subprocess, difflib
OUT=Path(__file__).resolve().parent
base=OUT/'Main L9 Integration - verified backup.rbxlx'
raw=base.read_bytes()
r=json.loads((OUT/'main-session-report.json').read_text())
assert hashlib.sha256(raw).hexdigest()==r['baseline_sha256']
merchant=Path('/private/tmp/caseclicker-main-merchant-proposal/disable_unbacked_merchants.py').read_text()
merchant=merchant.replace('settings.setSkipOwned(sf:GetAttribute("ShopS1SkipOwned")==true)','settings.setSkipOwned(false)')
merchant=merchant.replace('mountMockCases()', 'mountSessionCases()')
(OUT/'apply_merchant_guard.py').write_text(merchant)
client=OUT/'TicketDeckMainSession.client.luau'
final=OUT/'TicketDeckMainSessionFinal.client.luau'
subprocess.run(['python3',str(OUT/'apply_merchant_guard.py'),str(client),str(final)],check=True)
s=final.read_bytes()
mark=raw.index(b'<string name="Name">TicketDeckV4</string>')
begin=raw.index(b'<![CDATA[',mark)+9; end=raw.index(b']]>',begin)
before=raw[begin:end]
assert raw.count(before)==1 and b']]>' not in s
assert b'OpeningMotion.Duration(index,false)/upgrade.model:quote("speed").value' in s
assert b'grantOriginal(sample.id,pool[sample.id],sample.count)' in s
assert b'InventoryStress' not in s and b'ShopModel:confirm' not in s
assert b'CCCatalogueOwnedWearA6' not in s and b'HttpService' not in s
assert b'PreviewTrade' not in s
release=raw[:begin]+s+raw[end:]
assert release.count(s)==1 and release.replace(s,before,1)==raw
place=OUT/'Case Clicker - Main Local Session Final Review.rbxlx'
place.write_bytes(release)
r.update(place=place.name,sha256=hashlib.sha256(release).hexdigest(),source_bytes=len(s),shop_and_trade_and_market_live=False,autosell_available=False,
         luck_and_trading_slots_available=False,original_wear_available=False)
(OUT/'main-session-final-report.json').write_text(json.dumps(r,indent=2)+'\n')
(OUT/'main-session-final.diff').write_text(''.join(difflib.unified_diff(before.decode().splitlines(keepends=True),
    s.decode().splitlines(keepends=True),fromfile='verified integrated source',tofile='session final')))
print(json.dumps(r,indent=2))

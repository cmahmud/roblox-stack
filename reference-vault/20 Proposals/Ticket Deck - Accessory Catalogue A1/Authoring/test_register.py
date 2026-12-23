"""Synthetic index/rights controls, no Roblox calls; timings are SQLite-only."""
import json, pathlib, sqlite3, statistics, subprocess, sys, tempfile, time
base=pathlib.Path(__file__).resolve().parent
reference=pathlib.Path(sys.argv[1]).resolve()
with tempfile.TemporaryDirectory(prefix="catalogue-register-benchmark-") as folder:
 p=pathlib.Path(folder)
 original={"permission":"original-local","playable":True,"name":"Fivepoint Test","inGameRap":55,"category":"Hat","creator":"Synthetic QA"}
 stock=[dict(original,id="test:"+str(i),rarity=i) for i in range(1,9)]
 src=p/"orig.json"; src.write_text(json.dumps(stock))
 def build(r,s,o): return subprocess.run([sys.executable, str(base/"build_register.py"), str(r),str(s),str(o)],capture_output=True,text=True)
 db=p/"test.sqlite"; res=build(reference,src,db)
 assert res.returncode==0,res.stderr
 print("Curated fixture + eight synthetic originals:",res.stdout.strip())
 for name, corrupt in (("imported-id",dict(stock[0],robloxAssetId="123")),("unverified-rights",dict(stock[0],permission="pending")),("duplicate-id",dict(stock[0],id=stock[1]["id"]))):
  src.write_text(json.dumps([corrupt,*stock[1:]]))
  fail=build(reference,src,p/(name+".sqlite"))
  assert fail.returncode and not (p/(name+".sqlite")).exists(),name
 print("Caught all three known defects: external ID, unverified rights, duplicate ID.")
 src.write_text(json.dumps([dict(original,id=f"test:{i}",name=f"Synthetic Record {i:05}",rarity=i%8+1) for i in range(12000)]))
 large=p/"large.sqlite"; start=time.perf_counter()
 r=build(reference,src,large); duration=time.perf_counter()-start
 assert r.returncode==0,r.stderr
 with sqlite3.connect(large) as c:
  ts=[]
  for i in range(1000):
   t=time.perf_counter_ns()
   rows=c.execute("SELECT item_id,name FROM items WHERE origin=? AND rarity=? AND name>=? COLLATE NOCASE ORDER BY name COLLATE NOCASE LIMIT 24",("project-original","Unobtainable",f"Synthetic Record {i*8:05}")).fetchall()
   assert len(rows)==24
   ts.append((time.perf_counter_ns()-t)/1e6)
 print(json.dumps({"scope":"SQLite-only, warm cache, 1000 indexed 24-row reads, no Roblox",
  "synthetic_rows":12000,"build_s":round(duration,3),"file_bytes":large.stat().st_size,
  "median_ms":round(statistics.median(ts),4),"p95_ms":round(sorted(ts)[949],4)},sort_keys=True))

import hashlib,json,os,pathlib,subprocess,sys
root=pathlib.Path('/tmp/caseclicker-settings-s1/logic')
source=(root/'SettingsModel.luau').read_text()
raw=(root/'tests.luau').read_text()
def choose(x,y): return x if x in source else y
keys={"AUTO":choose("autoSellEnabled","autoSell"),"RAPKEY":choose("row.unitRap","row.rap").split(".")[1],
      "TRADE":choose("incomingTrades","tradeRequests"),"TRANS":choose("uiTransparency","hudTransparency"),
      "SFX":choose("sfxVolume","uiVolume"),"RADIO":choose("radioVolume","radiosVolume"),"GFX":choose("graphicsQuality","graphicsPreset")}
keydefs='\n'.join(f'local {k}="{v}"' for k,v in keys.items())
def test(mod,name,repeat=2):
    f=root/(name+'.test.luau')
    f.write_text('local Settings=(function()\n'+mod+'\nend)()\n'+keydefs+'\n'+raw)
    p=subprocess.run(["~/.local/bin/rbx-headless","--empty","--plain","--jobs","1","--repeat",str(repeat),"--timeout","30","--json",str(f)],text=True,capture_output=True,env={**os.environ,'HOME':str(root/'home'),'TMPDIR':str(root/'tmp')},cwd=root)
    (root/(name+'.json')).write_text(p.stdout)
    return p
(root/'home').mkdir(exist_ok=True);(root/'tmp').mkdir(exist_ok=True)
print("Model SHA256:",hashlib.sha256(source.encode()).hexdigest())
p=test(source,"SettingsModel.rbx");print(p.stdout.strip());print(p.stderr.strip())
if p.returncode: sys.exit(p.returncode)
for name,old,new in (
    ("ignores-protection","if row.locked or row.protected then","if false then"),
    ("ignores-rarity","if not s.autoSellRarities[row.rarity] then","if false then"),
    ("ignores-maxrap",f"if row.{keys['RAPKEY']}>s.autoSellMaxRap then",f"if false then"),
    ("inherits-consent",f"if s.{keys['AUTO']} and (key==\"autoSellRarities\" or key==\"autoSellMaxRap\") then","if false then"),
    ("bypasses-pass", "and valid and not self._skipOwned then","and false then"),
):
    assert source.count(old)==1, (name,old)
    p=test(source.replace(old,new),name,1)
    assert p.returncode and json.loads(p.stdout)['failed']==1 and 'expected=' in p.stdout,(name,p.stdout,p.stderr)
    print("Detected defect:",name)

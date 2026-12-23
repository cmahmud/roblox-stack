from pathlib import Path
import hashlib,json,os,subprocess,tempfile
import patch
folder=Path(__file__).resolve().parent
s1=folder.parents[1]/"caseclicker-s1"
model=(s1/'logic'/'ShopModel.luau').read_text()
view=patch.apply((s1/'ui'/'ShopView.luau').read_text())
(folder/'ShopView.luau').write_text(view)
spec=(s1/'ui'/'ShopView.spec.luau').read_text()
assert all(b not in view+model+spec for b in ('game:', 'require(', 'loadstring', 'MarketplaceService', 'DataStoreService', 'HttpService', 'FireServer','InvokeServer'))
# Extend the controls fixture; keep the original controller's double-press,
# expiry, reflow, and scroll checks as regression coverage.
def patch_spec(a,b):
    global spec
    assert spec.count(a)==1
    spec=spec.replace(a,b)
patch_spec('    {844,390,true}', '''    {320,462,true},{375,628,true},{393,703,true},{420,724,true},{430,851,true},{440,824,true},
    {480,264,true},{503,292,true},{550,322,true},{640,300,true},{740,320,true},{780,344,true},
    {812,331,true},{892,362,true},{916,372,true},{1024,464,true},{1280,683,true},{1024,727,true},
    {1280,660,false},{1440,811,false},{1600,813,false},{2560,1381,false},{3440,1350,false},
    {844,390,true}''')
patch_spec('local small={}', '''local small={}
local seen,motion,dialogs,previewNoScroll,codeNoScroll,priceCount=0,0,0,0,0,0''')
patch_spec('local list=find("ShopScroll")', '''local list=find("ShopScroll")
        local foil=find("Flagship"):FindFirstChild("Foil")
        verify(foil~=nil,"missing skip foil")
        now=1.28;events:fire(.06);verify(foil.Visible,"missing highlight at 1.28s")
        local grad=foil:FindFirstChild("UIGradient")
        local x=grad.Offset.X
        now+=.12;events:fire(.12)
        verify(grad.Offset.X>x,"hero reflection frozen")
        reduce=true;events:fire(.1);verify(not foil.Visible,"motion override")
        reduce=false;now=3.18
        local vip=find("Product_vip")
        local vipY=vip.Position.Y.Offset
        local vp=vip:FindFirstChild("Foil",true)
        list.CanvasPosition=Vector2.new(0,vipY);events:fire(.1)
        verify(vp.Visible and not foil.Visible,"VIP sweep not isolated")
        list.CanvasPosition=Vector2.new(0,0)
        motion+=1
        local dark=find("Product_unobtainables"):FindFirstChild("Tint",true)
        verify(dark.BackgroundColor3==Color3.fromHex("0D101A"),"charcoal ink missing")
        local function inspectPrices(items)
            for _,v in ipairs(items) do
                local offer=find("Product_"..v.id)
                local action=offer:FindFirstChild("Action",true)
                local amount=offer:FindFirstChild("Price",true)
                verify(action and action.Text=="Preview","unmarked preview "..v.id)
                verify(amount and (amount.Text:gsub(",","")==tostring(v.price).." Robux"),"price mismatch "..v.id)
                priceCount+=1
            end
        end
        inspectPrices(model.passes)
        local function peek()
            local panel=find("ShopPanel")
            local scroll=find("ShopScroll")
            verify(panel.Size.X.Offset<=498 and panel.Size.Y.Offset<=267,"preview not compact")
            dialogs+=1
            if scroll.CanvasSize.Y.Offset<=scroll.Size.Y.Offset then previewNoScroll+=1
            else print("Scrollable preview",tag,scroll.CanvasSize.Y.Offset,scroll.Size.Y.Offset) end
            local button=panel:FindFirstChild("PreviewConfirm",true)
            if button then
                verify(button:FindFirstChild("Caption").Text:find("Preview")==1,"unsafe confirmation")
            end
        end
        seen+=1''')
patch_spec('checkattr("State","Preview");checkattr("Product",id)', '''checkattr("State","Preview");checkattr("Product",id);peek()
            verify(find("PreviewNote").Text:find("Proposed regular")~=nil,"missing proposed regular")''')
patch_spec('checkattr("OwnedCount",6)','''checkattr("OwnedCount",6)
        for _,v in ipairs(model.passes) do
            local offer=find("Product_"..v.id)
            verify(offer:FindFirstChild("Owned",true) and not offer:FindFirstChild("Price",true),"owned still priced")
        end''')
patch_spec('press("TabBoosts");press("Product_luck15")','''press("TabBoosts");inspectPrices(model.boosts);press("Product_luck15")''')
patch_spec('checkattr("S1BoostRemaining",890)','''checkattr("S1BoostRemaining",890)
        verify(find("LuckCountdown").Text:find("14:50") and not find("ExtensionRule").Text:find("15:00"),"frozen countdown")
        verify(not find("TabClock").Visible,"boost timer duplicated")''')
patch_spec('press("TabBux")','''press("TabBux");inspectPrices(model.packs)
        verify(find("TabClock").Visible,"missing tab clock")''')
patch_spec('press("TabCodes");find("CodeInput").Text="bad"','''press("TabCodes")
        local codeScroll=find("ShopScroll")
        if codeScroll.CanvasSize.Y.Offset<=codeScroll.Size.Y.Offset then codeNoScroll+=1
        else print("Scrollable code panel",tag,codeScroll.CanvasSize.Y.Offset,codeScroll.Size.Y.Offset) end
        find("CodeInput").Text="PIE";verify(not find("CodeMessage").Text:find("Unknown"),"premature invalid")
        find("CodeInput").Text="bad"''')
patch_spec('press("CodeExample");press("CodeRedeem")','''press("CodeExample");verify(find("CodeMessage").Text:find("Pier Pennant"),"preview not named");press("CodeRedeem")''')
patch_spec('for k,m in pairs(small)','''print("S2 extra checks: configs, foil tests, previews, previews no scroll, code views no scroll, price checks",seen,motion,dialogs,previewNoScroll,codeNoScroll,priceCount)
for k,m in pairs(small)''')

def run(code):
    source=spec.replace('-- MODEL_HERE',model).replace('-- VIEW_HERE',code)
    with tempfile.TemporaryDirectory(dir=folder) as td:
        p=Path(td)/'CheckS2UI.luau'
        p.write_text(source)
        r=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','20','--heap-mib','144','--json',str(p)],cwd=td,text=True,capture_output=True,timeout=26,env=dict(HOME=td,TMPDIR=td,PATH='/usr/bin:/bin'))
        if not r.stdout: raise RuntimeError(r.stderr)
        out=json.loads(r.stdout.replace(td,'<fixture>'))
        print(out)
        return out
summary={'sha256':hashlib.sha256(view.encode()).hexdigest(),'model_sha256':hashlib.sha256(model.encode()).hexdigest(),'note':'S2 view only; S1 model, tag and art stubs. Isolated control/state & logical layout; no claim of rendered Studio or native touch tests.'}
summary['result']=run(view)
assert summary['result']['passed']==1
summary['negative_control']=run(view.replace('ctx.deck.Visible=not view.hide','ctx.deck.Visible=view.hide'))
assert summary['negative_control']['failed']==1 and 'stale dock' in str(summary['negative_control'])
(folder/'Shop S2 - detached view checks.json').write_text(json.dumps(summary,indent=2)+'\n')

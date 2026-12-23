"""Read-only UI model/interaction tests with isolated runtime, not a Studio or native touch claim."""
from pathlib import Path
import hashlib,json,os,subprocess,tempfile
from patch import apply
folder=Path(__file__).resolve().parent
base=folder.parents[1]/'caseclicker-s1'
model=(base/'logic'/'ShopModel.luau').read_text()
view=apply((folder.parent/'view'/'ShopView.luau').read_text())
spec=(base/'ui'/'ShopView.spec.luau').read_text()
assert all(b not in view+model+spec for b in ('game:', 'require(', 'loadstring', 'MarketplaceService', 'DataStoreService', 'HttpService', 'FireServer','InvokeServer'))
spec=spec.replace('UIS={TouchEnabled=touch,', '''GuiService={}, UIS={TouchEnabled=touch,InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal(),''')
spec=spec.replace('        press("TagSwatch4");press("TagChroma")','''        find("TagHex").Text="#0099ff"
        checkattr("TagHex","0099FF")
        checkattr("TagValid",true)
        verify(find("SampleText").TextColor3==Color3.fromHex("0099FF"),"hex on sample")
        find("TagHex").Text="#QZ"
        press("TagApply");checkattr("State","Tag");checkattr("TagValid",false);checkattr("OwnedCount",0)
        find("TagHex"):CaptureFocus()
        resize(H,W);surface.reflow()
        verify(find("TagHex").Text=="#QZ" and find("TagHex")==focus,"invalid draft retained on rotation")
        resize(W,H);surface.reflow();focus=nil
        find("TagHex").Text="ff0000"
        local shade=find("Shade");local spectrum=find("Spectrum")
        for _,obj in ipairs({shade,spectrum}) do
            obj.AbsolutePosition=Vector2.new(100,50)
            obj.AbsoluteSize=Vector2.new(200,180)
        end
        local point={UserInputType=Enum.UserInputType.Touch,Position=Vector3.new(189,50,0)}
        find("TagHue").InputBegan:fire(point)
        verify(not find("ShopScroll").ScrollingEnabled,"touch blocked scroll")
        point.Position=Vector3.new(100,110,0)
        ctx.UIS.InputChanged:fire(point)
        checkattr("TagHex","00FF00")
        ctx.UIS.InputEnded:fire(point)
        verify(find("ShopScroll").ScrollingEnabled,"touch restored scroll")
        local mouse={UserInputType=Enum.UserInputType.MouseButton1,Position=Vector3.new(200,50,0)}
        find("TagSV").InputBegan:fire(mouse)
        checkattr("TagHex","80FF80")
        ctx.UIS.InputChanged:fire({UserInputType=Enum.UserInputType.MouseMovement,Position=Vector3.new(20,350,0)})
        checkattr("TagHex","000000")
        ctx.UIS.WindowFocusReleased:fire()
        verify(find("ShopScroll").ScrollingEnabled,"focus restored scroll")
        ctx.GuiService.SelectedObject=find("TagSV")
        ctx.UIS.InputBegan:fire({KeyCode=Enum.KeyCode.Up})
        checkattr("TagHex","030303")
        press("TagPrism")
        checkattr("TagMode","Prism");checkattr("Chroma",true)
        now=.1;events:fire(.1)
        local prism=find("SampleText"):FindFirstChild("UIGradient")
        local oldOffset=prism.Offset
        now=.5;events:fire(.1)
        verify(prism.Enabled and prism.Offset~=oldOffset,"animated prism")
        reduce=true;events:fire(.1)
        verify(not prism.Enabled and find("SampleText").TextColor3==Color3.fromHex("030303"),"prism reduced")
        reduce=false;press("TagSolid");checkattr("Chroma",false)
        for _,sample in ipairs({"PIER CREW","WWWWWWWWWWWW","mmm-W_W123ZZ","W","WWWWWWWWWWWW"}) do
            find("TagInput").Text=sample;layout()
            local tagHead,tagName,scene=find("SampleText"),find("SampleName"),find("TagSample")
            local t=tagHead:FindFirstChild("UITextSizeConstraint")
            local n=tagName:FindFirstChild("UITextSizeConstraint")
            local function conservativeEm(str)
                local em=0
                for k=1,#str do
                    local c=str:sub(k,k)
                    em+=c:find("[WMwm]") and 1.06 or c:find("[Iil1_%-%[%] ]") and .56 or .77
                end
                return em
            end
            verify(scene.ClipsDescendants and tagHead.ClipsDescendants and tagName.ClipsDescendants,"unmasked nameplate")
            verify(t.MaxTextSize==n.MaxTextSize and t.MaxTextSize>=6 and t.MaxTextSize<=25,"divergent text fit")
            verify(tagHead.Size.X.Offset>=conservativeEm(tagHead.Text)*t.MaxTextSize
                and tagName.Size.X.Offset>=conservativeEm(tagName.Text)*n.MaxTextSize,"estimated text overflows fit")
            verify(tagHead.Position.X.Offset>=6
                and tagName.Position.X.Offset+tagName.Size.X.Offset<=scene.Size.X.Offset-6,
                "combined nameplate passes padding")
            verify(tagName.Position.X.Offset>=tagHead.Position.X.Offset+tagHead.Size.X.Offset+6,
                "combined nameplate overlaps its neighbor")
        end
        find("TagInput").Text="Pixel 101"
        press("TagSwatch4");press("TagChroma")''')
spec=spec.replace('        verify(find("TagInput").Text=="Pixel 101","tag retained")','''        verify(find("TagInput").Text=="Pixel 101","tag retained")
        checkattr("TagMode","Chroma");checkattr("TagHex",model.colors[4])
        verify(#ctx.UIS.InputEnded.fns==1 and #ctx.UIS.InputChanged.fns==1,"only one color handler")
        find("TagHex").Text="123ABC"
        press("TagPrism");press("TagApply")
        press("TagBack");press("Product_tag")
        checkattr("TagMode","Prism");checkattr("TagHex","123ABC")
        find("TagHex").Text="#bA7"
        press("TagApply");checkattr("TagValid",false)
        press("TagBack");press("Product_tag")
        verify(find("TagHex").Text=="#123ABC","bad hex must not overwrite saved color")
        for _,opt in ipairs({"Solid","Prism","Chroma","Solid"})do
            press("Tag"..opt);checkattr("TagMode",opt)
        end
        find("TagInput").Text="Bad<>Tag"
        press("TagApply");checkattr("TagValid",false)
        press("TagBack");press("Product_tag")
        checkattr("TagMode","Prism");checkattr("TagHex","123ABC")
        verify(find("SampleText").Text=="[Pixel 101]","bad tag overwrote saved sample")
        local oldSV=find("TagSV")
        local oldShade=find("Shade")
        oldShade.AbsolutePosition=Vector2.new(100,50);oldShade.AbsoluteSize=Vector2.new(200,180)
        oldSV.InputBegan:fire(point)
        resize(H,W);surface.reflow()
        verify(#ctx.UIS.InputEnded.fns==1 and #ctx.UIS.InputChanged.fns==1,"rotation duplicated drag listeners")
        local lastColor=sf:GetAttribute("ShopTagHex")
        point.Position=Vector3.new(109,140,0)
        ctx.UIS.InputChanged:fire(point)
        checkattr("TagHex",lastColor)
        resize(W,H);surface.reflow()''')
spec=spec.replace('        checkattr("State","Closed");verify', '''        verify(#ctx.UIS.InputEnded.fns==0 and #ctx.UIS.InputChanged.fns==0 and #ctx.UIS.InputBegan.fns==0 and #ctx.UIS.WindowFocusReleased.fns==0,"leaked control listeners")
        checkattr("State","Closed");verify''')
def test(src):
    program=spec.replace('-- MODEL_HERE',model).replace('-- VIEW_HERE',src)
    with tempfile.TemporaryDirectory(dir=folder) as td:
        p=Path(td)/'TestTag.luau'
        p.write_text(program)
        r=subprocess.run([str(Path.home()/'.local/bin/rbx-headless'),'--empty','--jobs','1','--timeout','25','--heap-mib','144','--json',str(p)],cwd=td,text=True,capture_output=True,timeout=33,env=dict(HOME=td,TMPDIR=td,PATH='/usr/bin:/bin'))
        if not r.stdout: raise RuntimeError(r.stderr)
        out=json.loads(r.stdout.replace(td,'<fixture>'))
        print(out)
        if not out.get('passed'):
            for i,l in enumerate(program.splitlines(),1):
                if f':{i}:' in str(out):print(i,l)
        return out
summary={'sha256':hashlib.sha256(view.encode()).hexdigest(),'model_sha256':hashlib.sha256(model.encode()).hexdigest(),'note':'S2 view + S2 tag / S1 model. Isolated control/state & logical layout; no claim of rendered Studio or native touch tests.'}
summary['result']=test(view)
assert summary['result']['passed']==1
summary['negative_control']=test(view.replace('not valid.ok or not validHex()','not valid.ok'))
assert summary['negative_control']['failed']==1 and 'State expected Tag' in str(summary['negative_control'])
(folder/'tag-integrated-test.json').write_text(json.dumps(summary,indent=2)+'\n')

"""Local Signal Sample verifier. No app launch, save, close, publication or unrelated place handling."""
from pathlib import Path
import argparse, base64, datetime, hashlib, json, os, signal, subprocess, sys, time, xml.etree.ElementTree as ET
D=Path(__file__).resolve().parent
FILE=D/'SignalSample.rbxlx'
SHA='2ad2729f030aacf724ba3bf961ed2d1ab796d2086defde9a053410466f68cc0c'
TRANSPORT=Path('/tmp/cc-pier-craft/studio_link.py')
HELPER_HASH='9a411282113f3273aac964bc077d782bf7ea61bb1b3c9011114c713b5e8e4fdb'
def refuse(condition,why):
    if not condition: raise RuntimeError(why)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def single_process():
    rows=subprocess.check_output(['/bin/ps','-axo','pid,comm='],text=True).splitlines()
    ids=[int(row.split()[0]) for row in rows if row.strip().endswith('/RobloxStudio.app/Contents/MacOS/RobloxStudio')]
    refuse(len(ids)==1,'Need exactly one Studio process, found '+str(len(ids)))
    return ids[0]
def timeout(*_):raise TimeoutError("Studio response timed out. Do not repeat uncertain actions.")
def bounded(f,*args,**kw):
    signal.alarm(25)
    try:return f(*args,**kw)
    finally:signal.alarm(0)
def one():
    refuse(single_process()==pid,"Studio process changed")
    docs=bounded(link.docs)
    refuse(len(docs)<=1,"Multiple MCP studios")
    return docs[0] if docs else {}
def is_home(row):
    return row.get('state')=='Place is not open' and not row.get('file') and not row.get('persistedToCloud')
def check(row,mode):
    refuse(row.get('id')==sid and row.get('file')==FILE.name and row.get('mode')==mode and row.get('persistedToCloud') is False,'Wrong document, mode, identity or persistence')
def wait_for(mode,limit=30):
    end=time.monotonic()+limit
    while time.monotonic()<end:
        row=one()
        if row:
            refuse(row.get('id')==sid and row.get('file') in (None,FILE.name) and not row.get('persistedToCloud'),"Another document or Studio appeared")
            if row.get('mode')==mode and row.get('file')==FILE.name:
                check(row,mode);return row
        time.sleep(.4)
    raise TimeoutError(mode+' not confirmed')
def call(mode,name,**kw):
    check(one(),mode)
    return bounded(link.t,name,studio_id=sid,**kw)
guard='''assert(game.GameId==0 and game.PlaceId==0 and workspace:FindFirstChild("SignalPilotSpawn") and not workspace:GetAttribute("CCWorldBuild"),"isolated sample only")
local sg=game:GetService("StarterGui"):FindFirstChild("SignalSample")
assert(sg and sg:IsA("ScreenGui") and sg.Canvas.Card.Content.Button.Caption and sg.Controller and sg.Activate,"sample marker required")
'''
def lu(mode,src):
    vals=link.txt(call(mode,'execute_luau',code=guard+src,datamodel_type='Client' if mode=='Play' else 'Edit'))
    refuse(len(vals)==1,"Luau result unavailable")
    try:return json.loads(vals[0])
    except ValueError:raise RuntimeError("Malformed Studio response: "+str(vals[0])[:300])
def verify_source():
    refuse(not FILE.is_symlink() and sha(FILE)==SHA,'Local sample changed')
    src='assert(not game:GetService("RunService"):IsRunning())\n'
    for n in ET.parse(FILE).getroot().findall('.//Item'):
        if n.attrib['class'] not in {'ModuleScript','LocalScript'}:continue
        name=n.findtext('Properties/string[@name="Name"]')
        body=n.findtext('Properties/string[@name="Source"]')
        refuse(name in ('Activate','Controller') and ']===]' not in body,'Unexpected sample script')
        src+='assert(sg.'+name+'.Source:gsub("\\r\\n","\\n")==[===['+body+']===],"Different script source")\n'
    src+='''for _,k in {"StarterGui","Workspace","ReplicatedStorage","ReplicatedFirst","ServerScriptService","ServerStorage","StarterPlayer","StarterPack","Lighting","SoundService","Teams","Players"} do
        for _,o in game:GetService(k):GetDescendants() do
            if o:IsA("LuaSourceContainer") then assert(o==sg.Controller or o==sg.Activate,"foreign source in local place") end
        end
    end
    return {verified=true}'''
    refuse(lu('Edit',src).get('verified')==True,'No source proof')
CLIENT='''local lp=game:GetService("Players").LocalPlayer
local g=lp:WaitForChild("PlayerGui"):WaitForChild("SignalSample",5)
assert(g and g.Enabled and g:IsA("ScreenGui"))
local c=g.Canvas; local p=c.Card; local s=p.Content;local b=s.Button
local v=workspace.CurrentCamera.ViewportSize
'''
READ='''local function box(f)
    local o=f.AbsolutePosition-c.AbsolutePosition
    return {x=o.X,y=o.Y,w=f.AbsoluteSize.X,h=f.AbsoluteSize.Y}
end
local function label(f)
    local t=box(f);t.tw=f.TextBounds.X;t.th=f.TextBounds.Y;t.fits=f.TextFits;t.text=f.Text;return t
end
return {viewport={x=v.X,y=v.Y},canvas={x=c.AbsolutePosition.X,y=c.AbsolutePosition.Y,w=c.AbsoluteSize.X,h=c.AbsoluteSize.Y},card=box(p),kicker=label(s.Kicker),title=label(s.Title),message=label(s.Message),button=box(b),caption=label(b.Caption),buttonRgb=b.BackgroundColor3:ToHex(),reduced=game:GetService("GuiService").ReducedMotionEnabled}'''
def metrics():
    row=lu('Play',CLIENT+READ)
    w,h=row['canvas']['w'],row['canvas']['h']
    width=min(420,w-40)
    x=(w-width)/2; y=(h-220)/2
    refs={'card':(x,y,width,220),'button':(x+20,y+127,width-40,48),'kicker':(x+20,y+20,width-40,20),'title':(x+20,y+49,width-40,36),'message':(x+20,y+94,width-40,24),'caption':(x+34,y+127,width-68,48)}
    row['max_geometry_error_px']=max(abs(row[n][key]-nval) for n,values in refs.items() for key,nval in zip('xywh',values))
    row['all_text_fits']=all(row[n]['fits'] for n in ('kicker','title','message','caption'))
    return row
def click():
    path='LocalPlayer.PlayerGui.SignalSample.Canvas.Card.Content.Button'
    call('Play','user_mouse_input',datamodel_type='Client',actions=[{'action':'moveTo','instance_path':path},{'action':'wait','wait_time_ms':125},{'action':'mouseButtonClick','mouse_button':'left'}])
    time.sleep(.45)
def state(row,active):
    return (row['caption']['text'],row['message']['text'],row['buttonRgb'].upper())==(('Reset signal','Signal active.','95502A') if active else ('Test signal','Waiting for a signal.','28534A'))
def save():
    (out/'evidence.json').write_text(json.dumps(results,indent=2))
def record(tag,active):
    row=metrics(); results['samples'][tag]=row
    row['state_match']=state(row,active)
    save()
    images=[x for x in call('Play','screen_capture',capture_id='Signal-'+tag) if x.get('type')=='image']
    refuse(len(images)==1,"Expected one image")
    raw=base64.b64decode(images[0]['data'])
    suffix='.jpg' if raw[:2]==b'\xff\xd8' else '.png' if raw[:4]==b'\x89PNG' else None
    refuse(suffix,"Unknown image format")
    path=out/(tag+suffix); path.write_bytes(raw)
    row['capture']=path.name
    row['capture_sha256']=sha(path)
    try:
        from PIL import Image
        with Image.open(path) as i: row['capture_dimensions_px']=list(i.size)
    except ImportError:pass
    save()
    print(tag,row['canvas'],row['max_geometry_error_px'],row['all_text_fits'],row['state_match'],flush=True)
    refuse(row['state_match'],"Input state mismatch; no retries")
def exercise():
    time.sleep(1.8)
    record('live-rest',False)
    click();record('live-active',True)
    click();ref=metrics();results['live_reset']=ref;save();refuse(state(ref,False),'Reset not confirmed')
    viewport=ref['viewport']
    for w,h in [(390,844),(1440,900),(768,1024),(320,568)]:
        name=f'panel-{w}x{h}'
        if w>viewport['x'] or h>viewport['y']:
            results['skips'][name]='Does not fit the actual viewport at native scale';save();continue
        tag=lu('Play',CLIENT+f'''assert(v.X>={w} and v.Y>={h})
c.AnchorPoint=Vector2.new(.5,.5)
c.Position=UDim2.new(.5,0,.5,0)
c.Size=UDim2.fromOffset({w},{h})
return {{ok=true}}''')
        refuse(tag['ok']==True,'panel not established')
        time.sleep(.4)
        record(name+'-rest',False)
        click();record(name+'-active',True)
        click();refuse(state(metrics(),False),'Panel reset not confirmed')
    lu('Play',CLIENT+'g:SetAttribute("ReduceMotion",true);return {ok=true}')
    click();results['reduced_override']=metrics();save()
    refuse(state(results['reduced_override'],True),'Reduced-motion override state failed')
def main():
    global link, pid, sid, out, results
    ap=argparse.ArgumentParser()
    ap.add_argument('--run',action='store_true',help='Run only on an already-open, verified local SignalSample.rbxlx')
    ap.add_argument('--open-in-confirmed-blank',action='store_true',help='Permit opening only from an explicit empty Studio home state')
    args=ap.parse_args()
    refuse(not FILE.is_symlink() and sha(FILE)==SHA,'Missing or changed sample')
    refuse(sha(TRANSPORT)==HELPER_HASH,'Local transport helper changed')
    if not args.run:
        print('Offline preflight only: expected sample and helper hashes match; no MCP, UI or Play interaction.');return
    signal.signal(signal.SIGALRM,timeout)
    pid=single_process()
    import types
    link=types.ModuleType('isolated_studio_transport')
    raw=TRANSPORT.read_bytes();refuse(hashlib.sha256(raw).hexdigest()==HELPER_HASH,'Unpinned helper')
    bounded(exec,compile(raw,str(TRANSPORT),'exec'),link.__dict__)
    for _ in range(24):
        row=one()
        if row and ('mode' in row or is_home(row)):break
        time.sleep(.5)
    refuse(row and row.get('id'),'No registered Studio')
    sid=row['id']
    if is_home(row):
        refuse(args.open_in_confirmed_blank,'No open sample and no blank-window consent')
        fresh=one();refuse(is_home(fresh) and fresh.get('id')==sid,'Home state changed')
        bounded(link.t,'open_place',studio_id=sid,file_path=str(FILE.resolve()))
        wait_for('Edit',50)
    verify_source()
    out=D/('studio-'+datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%dT%H%M%S%fZ'));out.mkdir(mode=0o700)
    results={'scope':'One existing Studio process. Live refers to its viewport. Panels are fixed 1:1 client frames, NOT device emulation or touch tests.','file_sha256':sha(FILE),'samples':{},'skips':{},'stopped':False}
    save()
    issued=False
    try:
        check(one(),'Edit')
        issued=True
        call('Edit','start_stop_play',is_start=True)
        wait_for('Play',45)
        exercise()
    finally:
        if issued:
            cur=one()
            if cur.get('mode')=='Play':
                check(cur,'Play')
                call('Play','start_stop_play',is_start=False)
                wait_for('Edit',30)
                results['stopped']=True
            else:
                check(cur,'Edit')
                results['stopped']=True
        results['unchanged_on_disk']=sha(FILE)==SHA
        save();print(out,flush=True)
if __name__=='__main__':main()


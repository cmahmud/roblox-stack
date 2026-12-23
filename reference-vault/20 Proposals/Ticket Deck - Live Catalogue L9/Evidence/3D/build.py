from pathlib import Path
import hashlib,difflib,sys,runpy,tempfile
D=Path(__file__).resolve().parent
base=next(Path('Backups').glob('L8*rbxlx')).read_bytes()
assert hashlib.sha256(base).hexdigest()=='551bd6a01adc4b34ac3935195dc099b84504029ad5c510636977270ec960090c'
i=base.rindex(b'<![CDATA[',0,base.index(b'local remote=nil\nlocal draw'))+9
j=base.index(b']]>',i)
old=base[i:j].decode()
with tempfile.TemporaryDirectory() as tmp:
 t=Path(tmp);(t/'client').write_text(old)
 sys.argv=['pilot',str(t/'client'),tmp]
 runpy.run_path(str(next(Path('..').glob('*L8/Evidence/3D pilot*/build_preview.py'))))
 s=next(t.glob('*.luau')).read_text()
def splice(a,b,x):
 global s
 start=s.index(a);s=s[:start]+x+s[s.index(b,start):]
splice('-- Unpublished, local mannequin','local function prepareMannequin',(D/'load.luau').read_text())
splice('local function showMannequin','local function badges',(D/'show.luau').read_text())
splice('local function prepareMannequin','local function showMannequin',(D/'prepare.luau').read_text())
splice(' if not mannequinSlot(r) then return y',' local half=math.floor((width-6)*.5)', ''' if review~=r then return y end
 if not mannequinSlot(r) then
  local reason=partnerImageHold[r.id] and "Partner preview withheld" or r.nativeType==19 and "Gear preview blocked" or "3D preview unsupported in L9"
  dimLabel(results,"PreviewBlock",reason,7,y,width-6,30,12)
  return y+34
 end
 local p=mannequin
 if not p then
  local w=math.floor((width-6)/2)
  for i,kind in ipairs({Enum.HumanoidRigType.R15,Enum.HumanoidRigType.R6}) do
   button(results,"Preview"..kind.Name,"PREVIEW "..kind.Name,4+(i-1)*(w+6),y,w,40,slate,white,function() showMannequin(kind) end).TextSize=12
  end
  return y+46
 end
''')
splice('  dimLabel(results,"MannequinScope"',' local state=dimLabel(results,"MannequinStatus"', '''  dimLabel(results,"MannequinScope",p.kind.Name.." · Preview only — not owned, not equipped, not a reward",7,y+h+42,width-6,40,12).TextWrapped=true
  return y+h+86
 end
 local message=p.phase=="loading" and "Loading "..p.kind.Name.." preview…" or p.phase
''')
s=s.replace('"LocalR15Preview"','"Local"..p.kind.Name.."Preview"')
s=s.replace('message,7,y,width-6,28,12)','message,7,y,width-6,46,12)').replace('"CLOSE PREVIEW",4,y+30','"CLOSE PREVIEW",4,y+48').replace('return y+72\nend\nlocal function chipStrip','return y+90\nend\nlocal function chipStrip')
s=s.replace('local function prepareMannequin',(D/'visual.luau').read_text()+'local function prepareMannequin')
splice('  local angle=-.27','  cam.FieldOfView','  local direction=previewDirection(p.fit.front,p.angle)\n')
s=s.replace('  local h=math.clamp(visibleHeight-56,88,206)','''  local h=math.max(math.clamp(visibleHeight-56,88,206),math.floor(results.AbsoluteSize.Y*.8))
  if not p.scrolled then
   p.scrolled=true
   p.scrollTo=math.max(0,y+40-math.clamp(visibleHeight-h,4,44))
  end''')
s=s.replace(' if oldAt>0 then results.CanvasPosition',''' if mannequin and mannequin.scrollTo then
  oldAt=mannequin.scrollTo
  mannequin.scrollTo=nil
 end
 if oldAt>0 then results.CanvasPosition''')
s=s.replace(' image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)\n image.Image=uri',''' if statusName=="ThumbStatus" then
  bindDetail(image,status,uri)
 else
  image:GetPropertyChangedSignal("IsLoaded"):Connect(refresh)
  image.Image=uri
 end''')
prior=next(Path('Studio Test Build').glob('*.rbxlx')).read_bytes()
if hashlib.sha256(prior).hexdigest()=='b59e62849c84fd480d6bb6bb7af077a73b2fc904768298cc01e19dadb9d693b4':
 end=prior.index(b']]>',i)
 assert prior[:i]==base[:i] and prior[end:]==base[j:]
 (D/'round2.patch').write_text(''.join(difflib.unified_diff(prior[i:end].decode().splitlines(True),s.splitlines(True))))
else:
 assert prior==base[:i]+s.encode()+base[j:]
(D/'client.patch').write_text(''.join(difflib.unified_diff(old.splitlines(True),s.splitlines(True))))
out=base[:i]+s.encode()+base[j:]
next(Path('Studio Test Build').glob('*.rbxlx')).write_bytes(out)
print(hashlib.sha256(out).hexdigest())

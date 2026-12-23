"""Exact-referent plaza replacement for v2.3. No filesystem writes on import or apply().
Keep GlobalRankService.luau, GlobalRankFaces.client.luau and before-removal-manifest.json beside this module.
"""
from pathlib import Path
import collections, hashlib, json, math, re, xml.etree.ElementTree as ET
from xml.sax.saxutils import escape
HOME=Path(__file__).resolve().parent
HALL="RBXd24eaf084594404f8a6580a0a0ad1d20"
BOOT="RBXRC2A7d3f3d54eebc4e4799baed00"
DECK="RBXTD31160AEB3714594B8B95419981104F0"
LO=9007199254740991

def tagspan(t,ref):
 m=re.search(r'(?m)^(\t*)<Item class="[^"]+" referent="'+re.escape(ref)+r'">',t)
 assert m,ref
 end=t.index("\n"+m[1]+"</Item>",m.end())+len("\n"+m[1]+"</Item>")
 return m.start(),end,m[1]

def uid(s): return 'RBX'+hashlib.sha256(('CaseClicker:v23:plaza:'+s).encode()).hexdigest()[:32].upper()
def ind(x,i):return '\n'.join(i+l for l in x.splitlines())
def item(cls,n,key,props='',children=''):
 return f'<Item class="{cls}" referent="{uid(key)}">\n\t<Properties>\n\t\t<string name="Name">{escape(n)}</string>\n'+(ind(props,"\t\t")+'\n' if props else '')+'\t</Properties>\n'+(ind(children,"\t")+'\n' if children else '')+'</Item>'
def v(key,d):
 return f'<Vector3 name="{key}">'+''.join(f'<{s}>{a:.7g}</{s}>' for s,a in zip('XYZ',d))+'</Vector3>'
def part(n,key,pos,size,color,mat=256,angle=0,collide=True,shape=1):
 c=math.cos(angle); s=math.sin(angle)
 tf=(*pos,c,0,s,0,1,0,-s,0,c)
 cf='<CoordinateFrame name="CFrame">'+''.join(f'<{l}>{w:.9g}</{l}>' for l,w in zip(('X','Y','Z','R00','R01','R02','R10','R11','R12','R20','R21','R22'),tf))+'</CoordinateFrame>'
 p=[cf,v('size',size),'<bool name="Anchored">true</bool>',f'<bool name="CanCollide">{str(collide).lower()}</bool>','<bool name="CanQuery">true</bool>','<bool name="CanTouch">false</bool>','<token name="TopSurface">0</token>','<token name="BottomSurface">0</token>',f'<Color3uint8 name="Color3uint8">{int(color,16)+4278190080}</Color3uint8>',f'<token name="Material">{mat}</token>',f'<token name="shape">{shape}</token>']
 return item('Part',n,key,'\n'.join(p))
def records():
 # Face is the negative local Z face. The four panels face the central walking aisle and angle toward the approach.
 locs=[('Cash',46.6,20.25,179,'78AD90'),('RAP',56.3,20.65,165,'729FB6'),('Rebirths',46.6,35.75,1,'AA93C4'),('Tix',56.3,35.35,15,'CDA663')]
 faces=[]; frames=[]
 for stat,x,z,yaw,accent in locs:
  ang=math.radians(yaw);c,s=math.cos(ang),math.sin(ang)
  def local(n,dx,y,dz,size,col,mat=256,collide=True):
   return part(n,stat+':'+n,(x+c*dx+s*dz,y,z-s*dx+c*dz),size,col,mat,ang,collide)
  faces.append(local(stat,0,5.4,0,(6.20,6.60,.28),'EEEAE1'))
  for ix,dx in enumerate((-3.30,3.30)):
   frames.append(local('Pier standard '+str(ix+1),dx,4.35,.09,(.38,6.18,.42),'74543E',512))
   frames.append(local('Limestone foot '+str(ix+1),dx,1.54,.09,(.75,.46,.76),'AEA594',820))
   frames.append(local('Copper shoe '+str(ix+1),dx,1.93,.09,(.46,.38,.47),'897661',1088))
   frames.append(local('Copper pin '+str(ix+1),dx,6.77,-.16,(.18,.18,.09),accent,1088,False))
  frames.append(local('Upper timber lintel',0,8.79,.06,(7.12,.31,.57),'785C47',512))
  frames.append(local('Painted crown',0,9.01,.06,(7.36,.13,.63),accent,256))
  frames.append(local('Copper drip edge',0,2.02,-.025,(6.68,.16,.48),'927958',1088))
  frames.append(local('Rear brace',0,5.4,.25,(6.62,.28,.35),'614D41',512,False))
 # Slab meets the retained round court. Top 1.30 vs. court top 1.137; terrain top is 1.00.
 # Do not rewrite any turf or garden transforms.
 floor=part('Records terrace','floor',(51.80,1.12,28),(20.5,.36,18.3),'AFAD9F',880)
 return [item('Folder','CC23RankFaces','faces',children='\n'.join(faces)),item('Folder','CC23RankJoinery','joinery',children='\n'.join([floor]+frames))]
def new_script(cls,name,body):
 assert ']]>' not in body
 return f'<Item class="{cls}" referent="{uid("script:"+name)}">\n\t<Properties>\n\t\t<string name="Name">{name}</string>\n\t\t<ProtectedString name="Source"><![CDATA[{body}]]></ProtectedString>\n\t</Properties>\n</Item>'
def insert_sibling(t,ref,markup):
 a,z,spaces=tagspan(t,ref)
 # Do NOT indent CDATA, otherwise the script and its source mirror diverge.
 markup=spaces+markup
 return t[:a]+markup+"\n"+t[a:]
def apply(xml,*,before_screenshot,before_manifest_path=None):
 before=Path(before_screenshot).read_bytes()
 assert len(before)>4000 and (before.startswith(b'\x89PNG\r\n\x1a\n') or before.startswith(b'\xff\xd8\xff')), 'A real pre-removal Studio screenshot is required'
 manifest=json.loads(Path(before_manifest_path or HOME/'before-removal-manifest.json').read_text())
 assert manifest['base_sha']=='de4b555ac47b73382dbc75e7e923ba55ecee989d4337c7761d523eda6b4d6ecd' and manifest['model']==HALL
 keep={e['referent'] for e in manifest['preserve']}; gone={e['referent'] for e in manifest['remove']}; assert len(keep)==20 and len(gone)==139 and not keep.intersection(gone)
 a,z,hi=tagspan(xml,HALL); h=xml[a:z]
 hall=ET.fromstring(h)
 assert {i.get('referent') for i in hall.iter('Item')}==keep|gone|{HALL}
 for ch in hall.findall('Item'):
  if ch.attrib['referent'] in gone:
   names={p.get('referent') for p in ch.iter('Item')}; assert names<=gone
   i,j,_=tagspan(h,ch.attrib['referent']);h=h[:i]+h[j+1:]
 assert {p.get('referent') for p in ET.fromstring(h).iter('Item')}==keep|{HALL}
 h=h[:h.rindex('\n'+hi+'</Item>')]+'\n'+'\n'.join(ind(obj,hi+'\t') for obj in records())+'\n'+hi+'</Item>'
 xml=xml[:a]+h+xml[z:]
 for parentref,cls,n,file in [(DECK,'LocalScript','GlobalRankFaces','GlobalRankFaces.client.luau'),(BOOT,'ModuleScript','GlobalRankService','GlobalRankService.luau')]:
  xml=insert_sibling(xml,parentref,new_script(cls,n,(HOME/file).read_text()))
 a,z,bi=tagspan(xml,BOOT); boot=xml[a:z]
 anchor='local function onPlayerRemoving(player)\n\tlocal uid = player.UserId'
 assert boot.count(anchor)==1 and 'GlobalRankService' not in boot
 inject='''-- The four rankings only project state and their failure must never prevent a player save.
if workspace and workspace:FindFirstChild("CCWorld04EastHall") then
	local ok, callback = pcall(function()
		return require(Services:WaitForChild("GlobalRankService")).start({
			rep=ReplicatedStorage, players=Players,isStudio=isStudio,
			getProfile=function(uid) return playerData:get(uid) end,
		})
	end)
	if ok then playerData.beforeRankRelease=callback else warn("[Case Clicker] rankings unavailable:",callback) end
end

'''
 xml=xml[:a]+boot.replace(anchor,inject+anchor)+xml[z:]
 a,z,_=tagspan(xml,"RBXRC2Acf2ed3a3f7f545e4a8548ea9");pd=xml[a:z]
 anchor='\tlocal releaseLock = o.releaseLock == true\n\tlocal leaseExpiring ='
 assert pd.count(anchor)==1 and 'beforeRankRelease' not in pd
 body='''	local releaseLock = o.releaseLock == true
	-- Both departure and shutdown reach this point before the durable save releases the lock.
	if releaseLock and self.beforeRankRelease and not self._isStudio then
		local okProjection, errProjection = pcall(self.beforeRankRelease, userId, profile)
		if not okProjection then self:log("warn", "rank_cleanup_deferred", { reason = tostring(errProjection) }) end
	end
	local leaseExpiring ='''
 return xml[:a]+pd.replace(anchor,body)+xml[z:]


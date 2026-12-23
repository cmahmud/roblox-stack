from pathlib import Path
import hashlib,json,zipfile
D=Path(__file__).resolve().parent
P=Path.home()/'ROBLOX/Project Knowledge/20 Proposals'
src=P/'Ticket Deck - Settings S1/Ticket Deck v4 - Settings S1.rbxlx'
backup=P/'Ticket Deck - Accessory Catalogue A1/Backups/Ticket Deck - Before Accessory Catalogue A1.rbxlx'
if not backup.exists():
    options=list(backup.parent.glob('*.rbxlx'))
    assert len(options)==1
    backup=options[0]
sha=lambda data:hashlib.sha256(data).hexdigest()
old=backup.read_bytes()
assert not src.samefile(backup) and old==src.read_bytes() and sha(old)=='f608a6d58be5be4c41b01a9aa7441cbbd540ca52944d0de8dc52fb3fa3b759c5'
i=old.index(b'<![CDATA[',old.index(b'<Item class="LocalScript" referent="RBXTD31160AEB3714594B8B95419981104F0">'))+9
j=old.index(b']]>',i)
s=old[i:j].decode()
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(a[:100],s.count(a),n)
    s=s.replace(a,b)
def after(a,b):rep(a,a+b)
start=s.index('local fixtures = {')
end=s.index('-- Local art variants',start)
fixtures=s[start:end].strip().replace('\n}','\n    {"Blackglass Signal",7,8,1,25000,true},\n}')
official=D/'separate-reference-only.json'
records=[]
if official.exists():
    doc=json.loads(official.read_text())
    records=doc if isinstance(doc,list) else doc.get('items',doc.get('records',[]))
assert isinstance(records,list)
allowed={'robloxAssetId','name','creator','category','releaseDate','status','referenceRap','referenceSource','observedUtc','permission','availability','sourceUrls'}
def lua(v):
    if v is None:return 'nil'
    if isinstance(v,str):return json.dumps(v,ensure_ascii=False).replace('\\u2028',' ')
    if isinstance(v,bool):return str(v).lower()
    if isinstance(v,(int,float)):return str(v)
    if isinstance(v,list):return '{'+','.join(lua(x) for x in v)+'}'
    return '{'+','.join('['+lua(str(k))+']='+lua(x) for k,x in v.items() if x is not None)+'}'
research=[]
seen=set()
for r in records:
    if not isinstance(r,dict):continue
    n=r.get('robloxAssetId')
    if not isinstance(n,int) or n<=0 or n in seen or not isinstance(r.get('name'),str):continue
    seen.add(n);r={k:v for k,v in r.items() if k in allowed}
    for key in ('creator','category','status','availability'):
        if not isinstance(r.get(key),str):r[key]='Unknown'
    r.update(id='ref:'+str(n),permission='research-only',playable=False)
    research.append(r)
fixtures=fixtures.replace('"Bayside Shades"','"Marshlight Mask"').replace('"Frostband Visor"','"Glacier Forkhorns"').replace('"Signal Lantern"','"Quaykeeper Tablet"')
model=(D/'CatalogueTemplate.luau').read_text().replace('__STOCK__',fixtures).replace('__REFERENCES__',lua(research))
(D/'Catalogue.luau').write_text(model)
rep(s[start:end],'local fixtures = Catalogue.stock\n\n')
after('Players.PlayerRemoving:Connect(function(p) local q=pg:FindFirstChild("TicketTag_"..p.UserId);if q then q:Destroy() end end)\n','local Catalogue=(function()\n'+model+'\nend)()\n')
rep('local pool={{"Harbor Cap",1,35},{"Bayside Shades",2,55},{"Coral Headphones",3,80},{"Solar Crown",4,150},\n    {"Frostband Visor",5,375},{"Brasswing Mantle",6,750},{"Signal Lantern",7,1250}}','local pool=Catalogue.casePool()')
# Existing large randomized-color fixtures remain an isolated Studio stress mode only.
rep('    for i,pigment in ipairs(colors) do','    if stress then for i,pigment in ipairs(colors) do')
rep('    local total=0\n    for _,row in ipairs(rows) do','    end\n    local total=0\n    for _,row in ipairs(rows) do',1)
after('            id=id, name=f[1], art=f[2], rarity=f[3], quantity=f[4], value=f[5],\n','            catalogueId=Catalogue.originals[id].id,\n')
after('sf:SetAttribute("MockOutcome",pool[itemIndex][1])\n','\tsf:SetAttribute("MockCatalogueId",pool[itemIndex].id)\n')
view=(D/'CatalogueView.luau').read_text()
after('local function installInventory()\n',view+'\n')
after('\tlocal inv=inventorySurface\n','\tlocal catalogueView\n')
rep('\t\tlocal sw=w-titleW-rapW-filterW-closeW-(tiny and 4 or 14)','\t\tlocal catalogueW=w>=360 and 48 or 0\n\t\tlocal sw=w-titleW-rapW-filterW-closeW-catalogueW-(tiny and 4 or 14)')
rep('local rap=line(p,"TotalRAP","",fx+filterW+(tiny and 1 or 3),','local rap=line(p,"TotalRAP","",fx+filterW+catalogueW+(tiny and 1 or 3),')
after('\t\tui.search,ui.rap,ui.filter,ui.clear=search,rap,filterKey,erase\n','''\t\tif catalogueW>0 then hit(p,"OpenCatalogue","List",fx+filterW,0,catalogueW,h,ice,function()
\t\t\tif pop or not inv.active then return end
\t\t\tstage.Visible=false;rarityFx:clear();catalogueView.show()
\t\tend,16,black,0,"filter") end
''')
rep('\tinv.show=function()\n','''\tcatalogueView=mountCatalogue({root=root,frame=frame,label=label,box=box,button=button,compact=compact,db=Catalogue,
\t\tdraw=function(host,art) return itemView(host,art) end,
\t\tclosed=function() if inv.active then stage.Visible=true;construct(false) end end})
\tinv.show=function()
''')
rep('\tinv.reflow=function()\n\t\tif inv.active and area~=fingerprint() then construct(false) end','\tinv.reflow=function()\n\t\tif catalogueView.active() then catalogueView.resize();return end\n\t\tif inv.active and area~=fingerprint() then construct(false) end')
after('\tinv.hide=function()\n','\t\tcatalogueView.hide()\n')
after('\tinv.back=function()\n','\t\tif catalogueView.active() then catalogueView.back();return end\n')
geo=(D/'NewGeometry.luau').read_text()
rep('local function itemView(host,n,reuse)','local function itemView(host,n,reuse,role)')
rep('if n==1 then\n\t\tP(C("14315A")',geo+'\n\telseif n==1 then\n\t\tP(C("14315A")')
rep('itemView(artwork,i)','itemView(artwork,i,nil,Catalogue.originals[i].role)')
rep('if not stamp then itemView(art,i) end','if not stamp then itemView(art,i,nil,Catalogue.originals[i].role) end')
rep('vp=itemView(art,itemIndex,vp)','vp=itemView(art,itemIndex,vp,Catalogue.originals[itemIndex].role)')
rep('t.vp=itemView(t.preview,row.art,t.vp)','t.vp=itemView(t.preview,row.art,t.vp,role)')
rep('if not t.vp or t.liveShape~=row.art then','local a=row.catalogueId and Catalogue.find(row.catalogueId)\n\t\t\tlocal role=a and a.role\n\t\t\tif not t.vp or t.liveShape~=row.art or t.liveRole~=role then\n\t\t\t\tt.liveRole=role')
rep('local kind=not t.button and "live" or mode=="hidden" and "hidden" or t.inspect and "live" or mode','local a=row.catalogueId and Catalogue.find(row.catalogueId)\n\t\t\tlocal kind=not t.button and "live" or mode=="hidden" and "hidden" or (t.inspect or a and a.role) and "live" or mode')
rep('draw=function(host,art) return itemView(host,art) end','sf=sf,draw=function(host,art,role) return itemView(host,art,nil,role) end')
manifest=[]
import re
categories=['Caps','Face accessories','Headphones','Crowns','Visors','Wings and mantles','Gear']
for index,(name,art,rarity,qty,rap) in enumerate(re.findall(r'\{"([^"]+)",\s*(\d+),\s*(\d+),\s*(\d+),\s*([\d_]+)',fixtures),1):
    category={2:'Face accessories',5:'Horns',7:'Cosmetic gear'}.get(index,categories[int(art)-1])
    slug=re.sub('[^a-z0-9]+','-',name.lower()).strip('-')
    manifest.append(dict(id='original:'+slug,name=name,creator='Case Clicker prototype',category=category,
      rarity=int(rarity),inGameRap=int(rap.replace('_','')),caseMembership='All seven placeholder pools' if index<=7 else None,
      robloxAssetId=None,permission='original-local',availability='Local prototype',
      thumbnail='Generated in Roblox from authored geometry or cached original atlas',
      equipment='Block mannequin fit study, no live avatar equip',
      model={2:'marsh-mask',5:'forkhorn',7:'collector-tablet'}.get(index,'baseline-silhouette-'+art)))
(D/'playable-originals.json').write_text(json.dumps(manifest,indent=2)+'\n')
rep('local stamp = j~=winner and reelStamp(art,i)','local stamp = j~=winner and not Catalogue.originals[i].role and reelStamp(art,i)')
after('			scrolling.CanvasSize=UDim2.fromOffset(0,canvasH)\n'.replace('\t\t\t','\t\t'), '') if False else None
after('		scrolling.CanvasSize=UDim2.fromOffset(0,canvasH)\n',"""		if byStock and (ui.headerW or ui.w)<360 then
			scrolling.CanvasSize=UDim2.fromOffset(0,canvasH+48)
			hit(scrolling,"OpenCatalogue","Accessory catalogue",4,canvasH,width-24,48,ice,function()
				if not inv.active or pop~="Filter" then return end
				dropPopup();stage.Visible=false;rarityFx:clear();catalogueView.show()
			end,16,black,0,"filter")
		end
""")
rep('local function fitPrize(vp,i,width,height,cx,cy,slipSize,t)', '''local roleBounds={
 mask={.5033,.5450,.5624,.3362}, horns={.4979,.5211,.8658,.5381},
 tablet={.5120,.5635,.4899,.7207},
}
local function fitPrize(vp,i,width,height,cx,cy,slipSize,t)''')
rep('local b=prizeBounds[i]','local b=roleBounds[Catalogue.originals[i].role] or prizeBounds[i]')
rep('local b=prizeBounds[itemIndex]','local b=roleBounds[Catalogue.originals[itemIndex].role] or prizeBounds[itemIndex]')
rep('local b=prizeBounds[row.art]','local b=(a and roleBounds[a.role]) or prizeBounds[row.art]')
rep('local cfg=framing[i]','local bounds=roleBounds[Catalogue.originals[i].role]\\n\\t\\tlocal cfg=bounds and {math.min(.85/bounds[3],.85/bounds[4]),bounds[1],bounds[2]} or framing[i]')
assert ']]>' not in s
client=s.encode()
place=old[:i]+client+old[j:]
assert place[:i]+old[i:j]+place[i+len(client):]==old
out=D/'release';out.mkdir(exist_ok=True)
stem='Ticket Deck v4 - Accessory Catalogue A1'
p=out/(stem+'.rbxlx');p.write_bytes(place)
(out/'CaseClicker.AccessoryA1.client.luau').write_bytes(client)
z=out/(stem+'.zip')
with zipfile.ZipFile(z,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as arc:arc.write(p,p.name)
with zipfile.ZipFile(z) as arc:assert arc.read(p.name)==place
qa=D/'qa';qa.mkdir(exist_ok=True)
(qa/'Accessory Catalogue A1 - QA.rbxlx').write_bytes(place)
r=dict(backup=sha(old),place=sha(place),client=sha(client),zip=sha(z.read_bytes()),referenced=len(research),
unchanged_xml_outside_client=sha(old[:i]+old[j:]),mock_only=True)
(out/'assembly.json').write_text(json.dumps(r,indent=2)+'\n')
print(r)

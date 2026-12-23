import bpy,bmesh,math,json
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
D=Path('/tmp/cc-parallel-cases')
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene
S.render.engine='BLENDER_WORKBENCH'
sh=S.display.shading
sh.light='STUDIO';sh.studio_light='paint.sl';sh.color_type='MATERIAL';sh.show_cavity=True
sh.cavity_type='BOTH';sh.curvature_ridge_factor=1.35;sh.curvature_valley_factor=0.95;sh.show_shadows=True
S.view_settings.view_transform='Standard';S.render.film_transparent=True
S.render.image_settings.file_format='PNG';S.render.image_settings.color_mode='RGBA'
S.render.resolution_x=800;S.render.resolution_y=650;S.render.resolution_percentage=100
pal={
'blue':'1B5BB6','navy':'13356D','brightblue':'468DE0','green':'1B6946','pine':'174C34','mint':'429D61',
'red':'A53536','wine':'702833','coral':'D45045','gold':'C59635','latte':'DFB957','bronze':'806136',
'yellow':'C89524','ochre':'806027','honey':'EDB747','black':'25292C','graphite':'3C444B','smoke':'5D6567',
'violet':'663680','plum':'412753','lilac':'8E56AA','orange':'B85B22','rust':'743721','sun':'EB8030',
'steel':'AAAFAF','pewter':'626C70','slate':'303945','light':'C4C3B3','umber':'694335','wood':'9F613F'}
def lin(t):return t/12.92 if t<.04045 else ((t+.055)/1.055)**2.4
M={}
for name,h in pal.items():
 m=bpy.data.materials.new(name.capitalize());m.diffuse_color=tuple(lin(int(h[i:i+2],16)/255) for i in (0,2,4))+(1.0,)
 m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=m.diffuse_color
 p.inputs['Metallic'].default_value=.71 if name in ('steel','pewter','gold','latte','bronze') else .12
 p.inputs['Roughness'].default_value=.41 if name in ('steel','gold','latte') else .62
 M[name]=m
def put(n,v,f,m,b=.030):
 me=bpy.data.meshes.new(n);me.from_pydata(v,[],f);me.update()
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(me);bm.free()
 o=bpy.data.objects.new(n,me);C.objects.link(o);me.materials.append(M[m])
 if b:
  p=o.modifiers.new('Manufacturing edge', 'BEVEL');p.width=b;p.segments=1;p.affect='EDGES'
 return o
def block(n,x,y,z,w,d,h,m,b=.035):
 v=[(x+sx*w/2,y+sy*d/2,z+sz*h/2) for sz in (-1,1) for sy in (-1,1) for sx in (-1,1)]
 return put(n,v,[(0,2,3,1),(4,5,7,6),(0,1,5,4),(1,3,7,5),(3,2,6,7),(2,0,4,6)],m,b)
def outline(w,d,c):
 a=w/2;b=d/2
 return [(-a+c,-b),(a-c,-b),(a,-b+c),(a,b-c),(a-c,b),(-a+c,b),(-a,b-c),(-a,-b+c)]
def band(n,r,m,x=0,y=0,b=.035):
 q=[[(a+x,c+y,z) for a,c in outline(w,d,k)] for z,w,d,k in r]
 f=[tuple(range(7,-1,-1)),tuple(range((len(r)-1)*8,len(r)*8))]
 for j in range(len(r)-1):
  for i in range(8):
   u=(i+1)%8;f.append((j*8+i,j*8+u,(j+1)*8+u,(j+1)*8+i))
 return put(n,sum(q,[]),f,m,b)
def cylinder(n,x,y,z,r,d,m,axis='y',N=10,b=.008):
 f=[tuple(range(N-1,-1,-1)),tuple(range(N,N*2))]
 for i in range(N):
  k=(i+1)%N;f.append((i,k,N+k,N+i))
 v=[]
 for h in (-d*.5,d*.5):
  for i in range(N):
   c,s=r*cos(i*2*pi/N),r*sin(i*2*pi/N)
   v.append((x+c,y+h,z+s) if axis=='y' else (x+c,y+s,z+h))
 return put(n,v,f,m,b)
def latch(x,y,z,accent='steel',back='slate',wide=.28):
 block('Catch backing',x,y+.015,z,wide+.16,.14,.40,back,.034)
 block('Stamped catch',x,y-.067,z,wide,.10,.31,accent,.021)
 block('Bent hook',x,y-.101,z+.13,wide*.87,.092,.074,accent,.012)
 cylinder('Catch pin',x,y-.126,z-.065,.039,.035,'graphite',N=8)
def grip(x,y,z,w,m):
 block('Recessed grip well',x,y,z,w+.34,.51,.08,'slate',.040)
 for sign in (-1,1):block('Grip pivot',x+sign*w*.46,y,z+.091,.18,.19,.16,m,.035)
 block('Grip span',x,y,z+.17,w,.165,.115,m,.038)
def feet(w,d,z,m='slate',l=.42):
 for x in (-w,w):
  for y in (-d,d):block('Rubber isolation foot',x,y,z,l,.32,.14,m,.035)
def faceplate(x,y,z,w,h,m):
 block('Original blank ID plate',x,y,z,w,.07,h,m,.031)
 for i in (-1,1):cylinder('Countersunk fastener',x+i*(w/2-.11),y-.050,z,.033,.019,'pewter',N=8)
def common():
 # Low rectangular folded-plate cash tote on two obvious skids.
 band('Folded plate body',[(.24,3.85,2.21,.20),(.31,4.03,2.32,.23),(.93,4.12,2.40,.26)],'blue')
 band('Shadow gasket',[(.90,4.13,2.41,.26),(1.02,4.14,2.41,.26)],'navy',b=.015)
 band('Shallow crown lid',[(1.00,4.20,2.45,.29),(1.17,4.15,2.40,.29),(1.27,3.98,2.23,.23)],'brightblue')
 # Visible genuine wood body panels are captured by blue pressed corner shoes.
 for py in (-1.177,1.177):
  for z in (.39,.56,.73):block('Oiled crate front board',0,py,z,3.40,.075,.151,'wood',.011)
 for px in (-2.01,2.01):
  for z in (.39,.56,.73):block('Oiled crate end board',px,0,z,.11,1.87,.151,'wood',.011)
 for x in (-1.47,1.47):
  block('Full length skid',x,0,.135,.42,2.45,.23,'navy',.042)
  for a in (-1,1):block('Front corner armor',x+a*.13,-1.105,.56,.115,.18,.58,'navy',.029)
 for x in (-1.27,1.27):latch(x,-1.235,.93)
 grip(0,.02,1.254,1.02,'pewter')
 beam=block('Diagonal exposed crate brace',0,-1.246,.56,2.40,.091,.168,'wood',.018)
 turn=.197
 for p in beam.data.vertices:
  x,z=p.co.x,p.co.z-.56;p.co.x=x*cos(turn)-z*sin(turn);p.co.z=.56+x*sin(turn)+z*cos(turn)
 for x in (-1.01,1.01):cylinder('Crate pinned timber end',x,-1.300,.56+x*sin(turn),.066,.022,'latte',N=8)
def uncommon():
 band('Narrow tall crate shell',[(.22,2.70,2.22,.27),(.29,2.88,2.40,.27),(1.65,2.83,2.35,.25),(1.81,2.64,2.21,.27)],'green')
 band('Tight rim seal',[(1.55,2.93,2.44,.27),(1.66,2.94,2.45,.28)],'pine')
 band('Recessed insert lid',[(1.64,2.89,2.39,.31),(1.80,2.80,2.28,.30),(1.88,2.58,2.09,.25)],'mint')
 for x in (-1.21,1.21):
  block('Stacking tower',x,-.98,1.05,.37,.46,1.70,'pine')
  block('Raised loop foot',x,.88,.28,.41,.55,.40,'pine')
  block('Molded rim cap',x,-.82,1.82,.37,.51,.24,'mint',.048)
 # External open lifting yokes rise above the insert and stay isolated from the lid sweep.
 for x in (-1.52,1.52):
  for y in (-.77,.66):block('Stacking yoke rise',x,y,1.96,.23,.22,.74,'pine',.029)
  block('Stacking yoke carry bridge',x,-.055,2.31,.24,1.66,.19,'mint',.038)
 for i in range(3):block('Drawn side rib',-.46+i*.46,-1.164,.78,.119,.14,.73,'pine',.029)
 latch(0,-1.274,1.56,'steel','pine',.38);grip(0,.27,1.862,.80,'pewter')
def rare():
 # Chamfered, trapezoidal rescue chest. Upper handle offset leaves the oblique shoulders exposed.
 band('Raked body',[(.20,3.55,2.02,.45),(.36,3.85,2.19,.56),(1.22,3.55,2.40,.58)],'red')
 band('Seal lands squarely',[(1.18,3.57,2.45,.54),(1.30,3.54,2.43,.53)],'wine')
 band('Tapered lid',[(1.28,3.56,2.45,.55),(1.53,3.27,2.05,.46),(1.70,2.74,1.72,.35)],'coral')
 feet(1.3,.72,.16)
 for x in (-1.11,1.11):
  block('Brace rib on tapered shoulders',x,-.02,1.704,.18,1.45,.123,'wine',.046)
  latch(x*.86,-1.23,1.20,'pewter','wine',.27)
 grip(0,.39,1.692,.89,'steel');faceplate(0,-1.193,.90,.71,.23,'wine')
 # Flatten the equipment folio in its own manufacturing frame, not postprocessing pixels.
 for ob in C.objects:
  for v in ob.data.vertices:v.co.z*=.73
 block('Hinged slim back plate',0,1.05,.90,1.68,.11,.17,'pewter',.022)
def epic():
 # Low broad barrel-lid case. Roof is a real curved longitudinal section, not a stepped block.
 band('Rounded base tray',[(.16,3.75,2.51,.34),(.29,4.02,2.66,.38),(.81,4.03,2.65,.39)],'yellow')
 band('Barrel-lid seat',[(.79,4.05,2.66,.38),(.96,4.11,2.71,.39)],'ochre',b=.015)
 def arch(n,x1,x2,m,inset=0):
  points=[(-1.28,.91),(1.28,.91)]+[(1.28*cos(i*pi/7),.94+.90*sin(i*pi/7)) for i in range(8)]
  v=[(x,y*(1+inset),z+inset) for x in [x1,x2] for y,z in points];N=len(points)
  f=[tuple(range(N-1,-1,-1)),tuple(range(N,N*2))]+[(i,(i+1)%N,N+(i+1)%N,N+i) for i in range(N)]
  return put(n,v,f,m,.030)
 arch('Rolled vault roof',-1.96,1.96,'honey')
 for x in (-1.39,1.39):arch('Outer hoop strap',x-.11,x+.11,'bronze',.035)
 feet(1.42,.88,.13,'ochre')
 for x in (-1.38,1.38):latch(x,-1.332,.93,'steel','ochre')
 block('Pull grip inset',0,-1.285,.60,.90,.13,.28,'ochre',.055)
 block('Pull grip bar',0,-1.362,.60,.59,.105,.079,'steel',.019)
 for x in (-1.38,1.38):block('Rolled back hinge',x,1.31,.96,.34,.18,.16,'bronze',.031)
 for ob in C.objects:
  for v in ob.data.vertices:v.co.x*=.88
def legend():
 # Broad square mechanical safe, black below gold upper rim and an offset unlatch wheel.
 band('Safe foot',[(.13,3.42,2.60,.18),(.28,3.60,2.76,.21)],'graphite')
 band('Thick graphite safe body',[(.22,3.55,2.72,.23),(.38,3.63,2.79,.23),(1.85,3.63,2.79,.23)],'black')
 band('Protective black roof',[(1.79,3.75,2.85,.25),(1.99,3.75,2.85,.26),(2.11,3.56,2.65,.22)],'graphite')
 for x in (-1.27,1.27):
  block('Gold strike bars',x,-1.397,1.10,.39,.17,1.46,'gold',.044)
  for z in (.57,1.62):cylinder('Strike bar bolt',x,-1.50,z,.09,.027,'bronze',N=6)
 block('Safe door',0,-1.388,1.10,2.22,.16,1.27,'smoke',.085)
 cylinder('Fixed gold collar',.32,-1.54,1.11,.48,.12,'bronze')
 cylinder('Spun dial face',.32,-1.628,1.11,.35,.11,'latte')
 cylinder('Dial inset',.32,-1.695,1.11,.132,.051,'black')
 block('Offset turning handle',-.63,-1.55,.98,.20,.18,.68,'steel',.046)
 faceplate(0,-1.465,1.95,1.22,.146,'gold')
 for z in (.64,1.51):
  block('External safe door hinge',-1.06,-1.512,z,.185,.16,.30,'bronze',.025)
 for ob in C.objects:
  for v in ob.data.vertices:
   v.co.x*=.93
   v.co.z*=1.13
def myth():
 # Upright octagonal collector canister. Hex/octagonal family makes this read even without purple.
 band('Bottom impact shoe',[(.13,2.64,2.55,.72),(.36,2.80,2.67,.78)],'plum')
 band('Purplish octagonal shell',[(.32,2.56,2.48,.72),(.49,2.76,2.58,.77),(1.69,2.56,2.47,.72)],'violet')
 band('Flush quiet gold seam',[(1.62,2.67,2.60,.79),(1.69,2.68,2.60,.79)],'gold',b=.015)
 band('Octagonal shouldered cap',[(1.68,2.67,2.57,.77),(1.82,2.59,2.52,.76),(2.10,2.03,1.97,.63)],'lilac')
 for x in (-.72,.72):block('Vertical armor seam',x,-1.214,.96,.13,.10,1.10,'plum',.025)
 latch(0,-1.30,1.59,'latte','plum',.33)
 grip(0,0,2.092,.67,'pewter')
 block('Rear captive pin',0,1.21,1.70,.56,.21,.16,'pewter',.035)
def ultimate():
 # Long stepped ceremony strongbox. Port and starboard gold shoulders structure the silhouette.
 band('Overhanging reinforced runner',[(.10,4.55,2.53,.34),(.25,4.66,2.64,.36)],'rust')
 band('Orange stepped strongbox',[(.22,4.39,2.43,.43),(.36,4.48,2.52,.47),(1.28,4.48,2.52,.47)],'orange')
 band('Lid outline in restrained gold',[(1.19,4.55,2.62,.48),(1.33,4.56,2.64,.49)],'gold')
 band('Shouldered rise',[(1.31,4.51,2.60,.47),(1.61,3.91,2.42,.53),(1.82,3.28,2.17,.45)],'sun')
 for x in (-1.67,1.67):
  band('Protective end crown',[(.20,.76,2.48,.25),(.42,.83,2.58,.29),(1.60,.76,2.52,.28),(1.77,.60,2.36,.26)],'latte',x=x)
  latch(x*.93,-1.34,1.16,'gold','rust',.32)
  for z in (.48,1.30):cylinder('Shoulder hex bolt',x,-1.325,z,.070,.034,'bronze',N=6)
 block('Inset front belt',0,-1.260,.75,1.57,.11,.44,'rust',.052)
 cylinder('Folded device seal base',0,-1.354,.76,.31,.12,'bronze',N=6)
 cylinder('Folded enamel seal',0,-1.430,.76,.23,.042,'latte',N=6)
 grip(0,.05,1.815,1.00,'pewter')
 for x in (-1.23,1.23):block('Counterbalanced rear hinge',x,1.252,1.27,.38,.23,.20,'bronze',.039)
 for ob in C.objects:
  for v in ob.data.vertices:
   v.co.x*=1.09
   v.co.z*=1.06
choices=[('Common','Skid Tote',common),('Uncommon','Stack Tower',uncommon),('Rare','Rescue Wedge',rare),('Epic','Arc Carrier',epic),('Legendary','Bullion Safe',legend),('Mythical','Octant Canister',myth),('Ultimate','Signal Strongbox',ultimate)]
CAMD=bpy.data.cameras.new('Orthographic reference');cam=bpy.data.objects.new('Orthographic reference',CAMD);S.collection.objects.link(cam);CAMD.type='ORTHO';S.camera=cam
cam.location=(7.8,-11.6,7.35);look=Vector((0,0,.89));cam.rotation_euler=(look-cam.location).to_track_quat('-Z','Y').to_euler();CAMD.ortho_scale=6.55
from bpy_extras.object_utils import world_to_camera_view
stats=[]; collections=[]
for tier,name,func in choices:
 C=bpy.data.collections.new(tier+' | '+name);S.collection.children.link(C);collections.append(C);func()
 dg=bpy.context.evaluated_depsgraph_get();nn=0;open_edges=0;mat=set()
 for o in C.objects:
  ev=o.evaluated_get(dg);me=ev.to_mesh();me.calc_loop_triangles();nn+=len(me.loop_triangles)
  bm=bmesh.new();bm.from_mesh(me);open_edges+=sum(not e.is_manifold for e in bm.edges);bm.free()
  mat.update(x.name for x in me.materials);ev.to_mesh_clear()
 stats.append(dict(tier=tier,construction=name,objects=len(C.objects),triangles=nn,open_edges=open_edges,materials=sorted(mat)))
for i,(tier,name,func) in enumerate(choices):
 for j,C in enumerate(collections):C.hide_render=(i!=j)
 S.render.filepath=str(D/f'Case {tier}.png');bpy.ops.render.render(write_still=True)
for i,C in enumerate(collections):
 C.hide_render=False
 dx=(i-3)*5.8
 for o in C.objects:o.location.x+=dx
cam.location=(1.9,-45,25);cam.rotation_euler=(Vector((0,0,.87))-cam.location).to_track_quat('-Z','Y').to_euler();CAMD.ortho_scale=43
bpy.ops.wm.save_as_mainfile(filepath=str(D/'Case Clicker - Seven Case Construction Study.blend'),compress=True)
(D/'Seven Case geometry audit.json').write_text(json.dumps(stats,indent=2))
print('CASE_AUDIT',stats)

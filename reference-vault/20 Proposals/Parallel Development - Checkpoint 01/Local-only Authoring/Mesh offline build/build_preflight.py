"""Run through Blender, with save/export confined to a new scratch folder."""
from collections import defaultdict
from pathlib import Path
from xml.etree import ElementTree as ET
import argparse, hashlib, json, re, sys
import bpy, bmesh, mathutils

ROOT=Path('/tmp/cc-parallel-mesh').resolve()
sys.path.insert(0,str(ROOT))
from glb_check import geometry, glb

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def jsonfile(path, obj):
    path.write_text(json.dumps(obj, indent=2, sort_keys=True, ensure_ascii=False) + '\n')

arg=argparse.ArgumentParser()
arg.add_argument('--out',choices=['run-a','run-b','run-c','run-d','run-e','run-f','run-g','run-h','run-i','run-j'],required=True)
opt=arg.parse_args(sys.argv[sys.argv.index('--')+1:])
out=ROOT/opt.out
out.mkdir()
(out/'Geometry').mkdir()
source=Path(bpy.data.filepath)
old_path=Path('/tmp/cc-pier-craft/Crafted meshes.json')
review=Path('/tmp/cc-pier-master/Case Clicker - Signal Pier Perimeter Review.rbxlx')
inputs={source:'1a3bcb77ab049eea6e8db5279cbccab38ce5a38498ca502ffd48e9aff7643870',
        old_path:'ff2383cce443ced0d721550ec578ca57c540ece55c7b023780b617ab6c784881',
        review:'a97fccfdc89984c2b35e1d19120d78ac0d87f3d8e2d1cf9e220665f204d06761'}
for f,expected in inputs.items():
    assert digest(f)==expected, f'changed input {f.name}; deliberately review and repin'
old=json.loads(old_path.read_text())
placements={}
def measure_block(e, labels):
    return [float(e.find(k).text) for k in labels.split()]
def walk(node, chain=()):
    for x in node.findall('Item'):
        props={e.get('name'):e for e in x.findall('Properties/*')}
        name=props['Name'].text
        if x.get('class')=='MeshPart':
            group,color=name.split(' | ');k=group+'|'+color
            assert k in old and k not in placements
            rgb=props['Color3uint8']
            assert f"{int(rgb.text)&0xffffff:06X}" == color
            assert props['Material'].text=='272'
            anchored=[props[f].text=='true' for f in ('Anchored','CanCollide','CanTouch','CanQuery')]
            assert anchored == [True,False,False,True]
            placements[k]=dict(instance=name, parent_path=' / '.join(chain),
                cframe_row_major=measure_block(props['CFrame'],'X Y Z R00 R01 R02 R10 R11 R12 R20 R21 R22'),
                size_studs=measure_block(props['size'],'X Y Z'),color_hex=color,
                material='SmoothPlastic', anchored=True,can_collide=False,can_touch=False,can_query=True,
                mesh_content_expected_today='null (local placeholder)', platform_mesh_id=None)
        walk(x, chain + (name,))
walk(ET.parse(review).getroot())
assert set(placements)==set(old) and len(old)==30

def kind(name):
    name=name.casefold()
    if any(k in name for k in ('fountain','rim','punt','thwart','stone plinth chip')): return 'Landmark'
    if any(k in name for k in ('rope','landing timber')): return 'Dock prop'
    return 'Shore'

objects=sorted((o for o in bpy.context.scene.objects if o.type=='MESH'),key=lambda o:o.name)
depg=bpy.context.evaluated_depsgraph_get()
groups=defaultdict(list)
object_proofs=[]
tx=lambda v: (round(v.x,4),round(v.z,4),round(-v.y,4))

def close_known_cap(bm, name):
    broken=[e for e in bm.edges if not e.is_manifold]
    if not broken:
        assert not name.startswith('Grassy brow'), f'checked pristine source expected open cap: {name}'
        return 0
    assert name.startswith('Grassy brow'),f'unexpected topology blocker: {name}'
    assert len(broken)==9 and all(e.is_boundary for e in broken),f'unexpected boundary profile: {name}'
    ring=defaultdict(list)
    for e in broken:
        a,b=e.verts;ring[a].append(b);ring[b].append(a)
    assert len(ring)==9 and all(len(n)==2 for n in ring.values()),f'not a simple boundary: {name}'
    start=next(iter(ring)); ring_seen={start}; queue=[start]
    while queue:
        for v in ring[queue.pop()]:
            if v not in ring_seen: ring_seen.add(v);queue.append(v)
    assert len(ring_seen)==9,f'not a single gap: {name}'
    cap=bmesh.ops.holes_fill(bm,edges=broken,sides=9)['faces']
    assert len(cap)==1 and len(cap[0].verts)==9 and all(e.is_manifold for e in bm.edges)
    return 7

for o in objects:
    m=bpy.data.meshes.new_from_object(o.evaluated_get(depg))
    m.transform(o.matrix_world)
    assert len(m.materials)==1
    color=m.materials[0].name
    assert re.fullmatch(r'[0-9A-F]{6}',color)
    group=kind(o.name)+'|'+color
    m.calc_loop_triangles()
    old_tri=len(m.loop_triangles)
    bm=bmesh.new();bm.from_mesh(m)
    cap=close_known_cap(bm,o.name)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(m);bm.free()
    m.update();m.calc_loop_triangles()
    verts=[tx(v.co) for v in m.vertices]
    faces=[tuple(tr.vertices) for tr in m.loop_triangles]
    assert old_tri+cap==len(faces)
    # The archival preview rounded to four decimals too. Collapse only duplicate
    # positions in allowlisted bevel failures, leaving every distinct point intact.
    verts0=verts
    verts=list(dict.fromkeys(verts))
    bump={v:i for i,v in enumerate(verts)}
    faces=[tuple(bump[verts0[i]] for i in f) for f in faces]
    ok_faces=[f for f in faces if len(set(f))==3]
    collapsed=len(faces)-len(ok_faces)
    expected=(16 if o.name.startswith('Low stone plinth chip') else
              64 if o.name=='Static enamel fountain water' else 0)
    assert collapsed==expected, (o.name,collapsed,expected)
    faces=ok_faces
    try: stats=geometry(verts,faces)
    except ValueError as ex: raise ValueError(f"{o.name}: {ex}") from ex
    groups[group].append((o.name,verts,faces))
    object_proofs.append(dict(source=o.name,group=group,source_triangles=old_tri,
                              added_cap_triangles=cap,removed_collapsed_triangles=collapsed,**stats))
    bpy.data.meshes.remove(m)
assert len(object_proofs)==102 and sum(bool(x['added_cap_triangles']) for x in object_proofs)==21
assert groups.keys()==old.keys()

bpy.ops.object.select_all(action='DESELECT')
compiled=[]
for key,entries in sorted(groups.items()):
    target=placements[key]
    previous={tuple(v) for v in old[key]['v']}
    verts, faces = [], []
    for _,vs,fs in entries:
        offset=len(verts)
        verts.extend(vs)
        faces.extend(tuple(i+offset for i in f) for f in fs)
    assert previous=={tuple(round(x,4) for x in v) for v in verts}, f'not a vertex-only-invariance patch: {key}'
    center=[round((max(v[j] for v in previous)+min(v[j] for v in previous))/2,5) for j in range(3)]
    xyz=[tuple(x-y for x,y in zip(v,center)) for v in verts]
    for j, old_size in enumerate(target['size_studs']):
        assert abs(max(v[j] for v in xyz)-min(v[j] for v in xyz)-old_size) < 0.0004
    # Blender default Y-up GLB export yields Roblox axes from this inverse rotation.
    m=bpy.data.meshes.new('render_geometry')
    m.from_pydata([(x,-z,y) for x,y,z in xyz],[],faces)
    m.update()
    material=bpy.data.materials.new('Export_Mesh_Color')
    # Intentionally do not include a material; apply saved Roblox flat color & material on placement.
    slug='SP_'+key.replace(' | ','|').replace(' ','_').replace('|','_')
    copy=bpy.data.objects.new(slug,m);bpy.context.collection.objects.link(copy)
    bpy.context.view_layer.objects.active=copy;copy.select_set(True)
    f=out/'Geometry'/f'{slug}.glb'
    bpy.ops.export_scene.gltf(filepath=str(f),export_format='GLB',use_selection=True,
                             export_materials='NONE',export_animations=False, export_yup=True)
    proof=glb(f)
    assert proof['material_elements']==0
    assert proof['triangles']==len(faces)
    expected_bounds=[[min(v[j] for v in xyz) for j in range(3)], [max(v[j] for v in xyz) for j in range(3)]]
    assert all(abs(l-r)<0.0001 for a,b in zip(expected_bounds,proof['bounds']) for l,r in zip(a,b)), 'unexpected exported axes, pivot or scale'
    bpy.data.objects.remove(copy,do_unlink=True);bpy.data.meshes.remove(m);bpy.data.materials.remove(material)
    compiled.append(dict(candidate=key,export_file=str(f.relative_to(out)),
        source_objects=[e[0] for e in entries],old_geometry_center_before_studio_translation=center,
        **target, **proof))
    
totals=dict(source_objects=len(objects),candidate_glbs=len(compiled),asset_uploads=0,source_triangles=sum(x['source_triangles'] for x in object_proofs),
            sealed_grass_caps=sum(x['added_cap_triangles']>0 for x in object_proofs),
            added_cap_triangles=sum(x['added_cap_triangles'] for x in object_proofs),
            removed_collapsed_triangles=sum(x['removed_collapsed_triangles'] for x in object_proofs),
            triangulated_total=sum(x['triangles'] for x in compiled),
            candidate_bytes=sum(x['bytes'] for x in compiled),max_group_triangles=max(x['triangles'] for x in compiled),
            max_group_studs=max(max(x['size_studs']) for x in compiled))
for f,expected in inputs.items():
    assert digest(f)==expected, f'input changed during preflight: {f.name}'
jsonfile(out/'Asset manifest.json',dict(status='OFFLINE_EXPORT_CANDIDATES_ONLY_NOT_IMPORT_APPROVAL',settings=dict(axis='Roblox XYZ via Blender GLB Y-up',
        units='numeric studs; check import scale before confirmation', color='match engine MeshPart.Color not Blender',collision='native colliders untouched'),
        version=bpy.app.version_string, input_hashes={f.name:h for f,h in inputs.items()}, totals=totals,candidates=compiled))
jsonfile(out/'Source topology proof.json',object_proofs)
print('PREFLIGHT_TOTAL',json.dumps(totals,sort_keys=True))

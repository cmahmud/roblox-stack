import bpy,math,json,re
from pathlib import Path
from mathutils import Vector
P=Path(__file__).resolve().parent
s=bpy.context.scene
axis=next(o for o in s.objects if o.type=='EMPTY')
a=[]
for f in [1,109,217,325,433]:
    s.frame_set(f)
    x,y,z=axis.rotation_euler
    assert abs(x+math.tau*(f-1)/432)<1e-5
    a.append((f,round(math.degrees(x),3)))
geom=[o for o in s.objects if o.type=='MESH']
assert len(geom)==110
assert sum(o.parent==axis for o in geom)==98
checks=json.loads('['+(P/'mill.inc').read_text().split('local members={')[1].rsplit('}',1)[0].replace('{','[').replace('}',']')+']')
assert len(checks)==110
fixed=[r for r in checks if r[-1] or r[0] in ('Core','Spindle','Boss')]
assert len(fixed)==24
reaches=[] 
for o in geom:
    if o.parent==axis:
        reaches.extend(math.hypot(*(o.matrix_world @ Vector(v))[1:]) for v in o.bound_box)
maxr=max(reaches)
assert maxr < 3.5
assert 39-maxr > 32
print("BLENDER_QA",a, 'radius', maxr, 'clear of bridge', 39-maxr-32, 'blocks', len(geom)-len(fixed), 'sculta', (P/'Bearing.glb').read_bytes()[:4])
assert (P/'Bearing.glb').read_bytes()[:4]==b'glTF'
(Path(P/'checkpoint.json')).write_text(json.dumps({'rotation_frames':a,'upper_radius_bound':maxr,'bridge_margin':39-maxr-32,'core_dynamic_count':len(geom)-len(fixed),'axis_static_count':len(fixed)+12},indent=2))
s.render.resolution_x=520;s.render.resolution_y=416
s.frame_start=1;s.frame_end=96;s.render.fps=24
s.cycles.samples=2
s.render.filepath=str(P/'Mill-motion.mp4')
s.render.image_settings.media_type='VIDEO'
s.render.image_settings.file_format='FFMPEG'
s.render.ffmpeg.format='MPEG4'
s.render.ffmpeg.codec='H264'
s.render.ffmpeg.audio_codec='NONE'
s.render.ffmpeg.constant_rate_factor='HIGH'
bpy.ops.render.render(animation=True)

"""Rivetline I4. Offline attribute bake of our seven local I3 placeholder Parts.
No readback, image edits, third party assets, imports or network.
RBX wire format: a zstd-compressed, single RGBA8 atlas, 3 strips x 7 cells.
The upper pair contain full-paint and paint-under-variant. Bottom strip is
neutral pigment multiplied by the mock stack color in a second ImageLabel.
The GUI never reads pixels, updates textures or enqueues per-row tasks.
"""
import numpy as np, math, json, hashlib, base64, sys
from pathlib import Path
from compression import zstd
np.seterr(divide='ignore',invalid='ignore')
HERE=Path(__file__).parent
N=144
S=4
# Orientation in Roblox World space, matching perspective()'s CFrame.lookAt.
def unit(v):
    a=np.asarray(v,dtype='float64')
    return a/np.maximum(1e-9,np.linalg.norm(a,axis=-1,keepdims=True))
def mat(a,b): return np.einsum('...i,ij->...j',a,b,optimize=False)
def dot(a,b): return np.einsum('...i,...i->...',a,b,optimize=False)
def hit(d,o,parts,shape):
    color,c,r,T,metal=parts
    ray=mat(d,T)/r
    eye=mat(o-c,T)/r
    if shape=='Block':
        a=(-1-eye)/ray
        b=(1-eye)/ray
        ents=np.minimum(a,b)
        hit=ents.max(-1)
        ok=(hit>0)&(hit<=np.maximum(a,b).min(-1))
        normal=np.eye(3)[ents.argmax(axis=-1)]*(-np.sign(ray))
    else:
        planar=shape=='Cylinder'
        ax=slice(1 if planar else 0,3)
        dr=ray[...,ax];q=eye[ax]
        a=dot(dr,dr);b=dot(dr,q);f=dot(q,q)-1.
        discr=b*b-a*f
        hit=(-b-np.sqrt(np.maximum(0.,discr)))/a
        ok=(discr>=0)&(hit>0)
        normal=(eye+ray*hit[...,None])/r
        if planar:
            normal[...,0]=0
            ok &= (np.abs(hit*ray[...,0]+eye[0])<=1)
            axis=ray[...,0]
            cap=(-np.sign(axis)-eye[0])/axis
            rad=dr*cap[...,None]+q
            want=(cap>0)&(dot(rad,rad)<=1)&((cap<hit)|~ok)
            normal[want]=np.stack((-np.sign(axis[want]),np.zeros(want.sum()),np.zeros(want.sum())),axis=-1)
            hit=np.where(want,cap,hit);ok |= want
    return np.where(ok,hit,np.inf),unit(mat(normal,T.T))
def render(parts,lens):
    half,center,left=lens
    focal=half/math.tan(math.radians(11))
    back=unit([left,.34,1.])
    eye=np.array([0,center,0])+focal*back
    r=unit(np.cross([0.,1.,0.],back))
    up=np.cross(back,r)
    SS=N*S
    xx=np.arange(SS)
    cx=((xx+.5)/SS-.5)*half*2
    rays=-focal*back+cx[None,:,None]*r-cx[:,None,None]*up
    depth=np.full((SS,SS),np.inf)
    normal=np.zeros((*depth.shape,3))
    color=np.zeros((*depth.shape,4))
    metal=np.zeros_like(depth)
    for p,shape in parts:
        col,c,radius,T,met=p
        # Conservative projected sphere bounds limit temporary work to local crops.
        delta=c-eye
        z=-dot(delta,back);R=np.linalg.norm(radius)
        projected=SS*.5*focal/half
        box=[]
        for direction in [-up,r]:
            z0=dot(delta,direction)
            q=SS*.5+projected*z0/z
            w=projected*R/(z-R)*(1.+abs(z0)/z)
            box.append(slice(max(0,math.floor(q-w-1)),min(SS,math.ceil(q+w+1))))
        crop=tuple(box)
        t,norm=hit(rays[crop],eye,p,shape)
        hitThis=t<depth[crop]
        depth[crop][hitThis]=t[hitThis]
        normal[crop][hitThis]=norm[hitThis]
        color[crop][hitThis]=col
        metal[crop][hitThis]=met
    opaque=np.isfinite(depth)
    yy,xx=np.where(opaque)
    x0,x1=xx.min()/SS,(xx.max()+1)/SS
    y0,y1=yy.min()/SS,(yy.max()+1)/SS
    print('bounds',*[round(q,5) for q in [(x0+x1)/2,(y0+y1)/2,x1-x0,y1-y0]])
    assert min(x0,y0,1-x1,1-y1)>.018
    # Local ambient + overhead amber key and soft edge reflection.
    # Sculpted rim avoids overbright specular spots on the tiny carousel.
    key=unit([-.52,.84,.41])
    fill=unit([.74,.38,-.46])
    view=unit(-rays)
    halfDir=unit(view+key)
    light=np.maximum(0,dot(normal,key))
    reverse=np.maximum(0,dot(normal,fill))
    facing=np.maximum(0,dot(normal,view))
    gloss=np.maximum(0,dot(normal,halfDir))**24
    illumination=.775+.244*light+.095*reverse+.036*normal[...,1]
    # Slight occlusion at depth discontinuities, sampled entirely on our geometry.
    occ=np.zeros_like(depth)
    for dx,dy in ((0,6),(5,3),(5,-3),(0,-6),(-5,-3),(-5,3)):
        gap=focal*(depth-np.roll(depth,(dy,dx),axis=(0,1)))
        occ += ((gap>.036)&(gap<.48)) * np.clip((.5-np.nan_to_num(gap,posinf=1,neginf=-1))/0.35,0,1)
    gain=illumination*(1.-.026*occ)
    glint=(.11+.09*metal)*gloss+.07*(1.-facing)**3
    shade=(gain[...,None]*np.array([.985,.998,1.0]))
    raw=(color[...,:3]*shade+glint[...,None])*opaque[...,None]
    # Store product mix terms separately, including exact coverage on subpixel edges.
    def resolve(channel):
        return channel.reshape(N,S,N,S,*channel.shape[2:]).mean(axis=(1,3))
    cov=resolve(opaque.astype('float64'))[...,None]
    normalRGB=resolve(np.minimum(raw,1.))
    normalRGBA=np.concatenate([normalRGB/np.maximum(cov,1e-6),cov],-1)
    # Pigment has coverage a, undercoat c. Over operator:
    # RGB = a*Pigment*tint + (1-a)*c*Undercoat. alpha = a+(1-a)c
    # Bake pigment alpha a and color (shaded) separately so no color metadata needed.
    weight=color[...,3,None]
    a=resolve(weight)
    pig=resolve(np.minimum(shade,1)*weight)/np.maximum(a,1e-6)
    under=resolve((raw-color[...,:3]*shade*weight))/np.maximum(cov-a,1e-6)
    baseAlpha=(cov-a)/np.maximum(1.-a,1e-6)
    underRGBA=np.concatenate([under,baseAlpha],-1)
    pigRGBA=np.concatenate([pig,a],-1)
    # Keep RGB at 0 alpha neutral black; no visible blue/white fringe at atlas edges.
    plate=np.concatenate([normalRGBA,underRGBA,pigRGBA],axis=0)
    plate[plate[...,3]<.5/255]=0
    return np.clip(np.rint(plate*255),0,255).astype('uint8')
def bake():
    outputs=[]
    for s in (HERE/'scene.txt').read_text().splitlines():
        tok=s.split()
        if not tok: continue
        if tok[0]=='SHAPE':
            parts=[]
        if tok[0]=='PART':
            col,x,dim=np.array(tok[1:5],float),np.array(tok[5:8],float),np.array(tok[8:11],float)
            mat3=np.array(tok[-9:],float).reshape(3,3)
            assert abs(np.linalg.det(mat3)-1)<1e-5 and min(dim)>0
            parts.append(((col,x,dim/2,mat3,int(tok[12])),tok[11]))
        if tok[0]=='LENS':
            outputs.append(render(parts,map(float,tok[1:])))
    atlas=np.concatenate(outputs,axis=1)
    assert atlas.shape==(3*N,7*N,4)
    body=atlas.tobytes()
    packed=zstd.compress(body,level=14)
    assert zstd.decompress(packed)==body
    b64=base64.b64encode(packed)
    (HERE/'atlas.b64').write_bytes(b64)
    (HERE/'atlas.json').write_text(json.dumps(dict(N=N,S=S,rgba=len(body),zstd=len(packed),base64=len(b64),sha256=hashlib.sha256(body).hexdigest()),indent=2))
    print((HERE/'atlas.json').read_text())
if __name__=='__main__': bake()

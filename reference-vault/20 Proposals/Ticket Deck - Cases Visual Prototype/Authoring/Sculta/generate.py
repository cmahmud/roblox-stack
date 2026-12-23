from pathlib import Path
def sect(z,x,y,c,dx=0):
 return (z,[(dx-x+c,-y),(dx+x-c,-y),(dx+x,-y+c),(dx+x,y-c),(dx+x-c,y),(dx-x+c,y),(dx-x,y-c),(dx-x,-y+c)])
def loft(n,rows,material,rgb):
 return f'{n}=loft({rows}) | mat("{material}",color={rgb},roughness=0.50)'
# Three genuinely different shell studies, not final render geometry.
shapes={
 'Common':(
 [(0,.95,.66,.065),(.06,1,.71,.075),(.67,1,.71,.075),(.73,.96,.67,.065)],
 [(.75,.97,.69,.065),(.80,1.015,.72,.075),(1.03,1.015,.72,.075),(1.08,.97,.68,.06)],
 (0.04,0.28,0.83),(0.07,0.39,0.95)),
 'Legendary':(
 [(0,1.10,.66,.11),(.07,1.20,.75,.12),(.76,1.16,.74,.11),(.84,1.12,.71,.1)],
 [(.85,1.12,.71,.10),(.91,1.18,.77,.11),(1.02,1.17,.76,.10),(1.18,1.08,.68,.09),(1.34,.86,.52,.08),(1.38,.67,.40,.07)],
 (.055,.074,.090),(.09,.11,.135)),
 'Ultimate':(
 [(0,1.21,.72,.16),(.09,1.36,.86,.18),(.18,1.36,.86,.18),(.33,1.22,.72,.14),(.80,1.22,.72,.14),(.93,1.34,.81,.15)],
 [(.95,1.34,.81,.16),(1.02,1.41,.87,.17),(1.14,1.41,.87,.17),(1.36,1.24,.73,.15,.055),(1.54,.95,.66,.135,.135),(1.59,.88,.62,.13,.15)],
 (.75,.18,.026),(.94,.31,.032)),
}
for name,(lower,lid,body,cap) in shapes.items():
 top=lower[-1]
 brass=(.74,.48,.16) if name!='Common' else (.40,.47,.52)
 rows=[sect(top[0]-.04,top[1]+.012,top[2]+.012,top[3]),sect(lid[0][0]+.01,top[1]+.012,top[2]+.012,top[3])]
 text=['units("m")',
   loft("body",[sect(*r) for r in lower],"body",body),
   loft("seam",rows,"rim",brass),loft("lid",[sect(*r) for r in lid],"lid",cap)]
 Path(name+'.sculta').write_text('\n'.join(text)+'\n')

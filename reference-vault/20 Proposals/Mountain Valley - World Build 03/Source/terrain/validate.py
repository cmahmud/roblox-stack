import math,re,pathlib,numpy as np
s=pathlib.Path('height.luau').read_text()
code='import math\n'; indent=0
for line in s.splitlines():
 q=line.split('--')[0].strip().replace('^','**')
 if not q: continue
 q=q.replace('local function ','def ').replace('local ','').replace('math.min','min').replace('math.max','max')
 if q=='end': indent-=1;continue
 if q.startswith('def '):q+=':'
 if q.endswith(' then'):q=q[:-5]+':'
 code+='  '*indent+q+'\n'
 if q.endswith(':'):indent+=1
exec(code)
xs=range(-306,476,4);zs=range(-338,300,4)
a=np.array([[geography(x,z) for x in xs] for z in zs])
print('size',a.shape,'wet columns',np.count_nonzero(a<-.81),'peaks',a.max(),'mountain columns >=55',np.count_nonzero(a>=55))
for i in range(0,len(zs),3):
 print('%4d'%zs[i],''.join('~.,:;/+=@H#'[int(j)] for j in np.digitize(a[i,::2],[-1,1,4,9,15,23,36,60,80,100])))
def xy(x,z):
 return round(geography(x,z),2)
def region(label,u,v,n,s):
 heights=[geography(x,z) for x in xs for z in zs if u<=x<=v and n<=z<=s]
 print(label,round(min(heights),2),round(max(heights),2))
for l in [('ferry',72,116,-57,-4),('east',177,194,35,100),('east2',213,267,35,100),('west',-144,-87,-127,-84),('westpool',-135,-101,-93,-62),('weststairs',-143,-124,-85,-63),('rootpath',52,66,24,69),('rootbridge',67,84,53,69),('original',-15,39,-33,34),('eastern',38,72,-28,24),('market',-7,51,-96,-54),('ridge',-89,-29,-96,-57),('crossing',117,164,-56,-12),('court',85,138,41,87),('gallery',136,172,52,84),('orchard',118,166,-151,-121),('high',205,241,-151,-93),('trestle',164,233,-50,-39),('hinter',150,198,-86,-67)]:region(*l)
for x,z in [(-124,-133),(-150,-105),(-130,-87),(74,-15),(106,-30),(185,-130),(260,-145),(177,66),(62,-110),(229,100),(169,70),(175,70),(193,70),(212,70)]:print('sample',x,z,xy(x,z))

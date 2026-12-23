from pathlib import Path
import textwrap
src=Path('source/base.py').read_text().splitlines()
def lines(a,b):return textwrap.dedent('\n'.join(src[a-1:b]))
exec(lines(1,124).replace("palette[14]","if car!='GarageCar':palette[:2]=['28626a','163c45']\npalette[14]").replace('if stage==4:', 'if stage==4:'))
def run(a,b):exec(lines(a,b),globals())
def shift(names,d):
 for n in names:P[n]=P[n]+d
def seat(i,x,y,z):
 obj('Seat_'+str(i),(x,y,z));box(x,y,z-.025,.04,.04,.04,6)
exec(Path("source/hauler.py").read_text())
Path('source/'+car+'.json').write_text(json.dumps({n:[*map(float,P[n]),sum(len(a[3])//3 for a in bs.values())] for n,bs in D.items()},indent=1))
run(532,len(src))

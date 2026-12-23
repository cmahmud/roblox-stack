from pathlib import Path
a=Path('source/base.py').read_text().splitlines(True)
def p(l,r):return ''.join(a[l-1:r])
s=p(1,121).replace(",'Pine']","]").replace('x-a/2<4 and x+a/2>-1','x-a/2<-4.5 and x+a/2>-9.5').replace('min(-1,x','min(-9.5,x').replace('max(4,x','max(-4.5,x').replace('solid(1.5,y','solid(-7,y')
s+=p(122,127).replace('box(0,0,3.14,36','box(-7,0,3.14,22').replace('16,8.75))+[17.5]','3,8.75))+[3.5]')+'def windows(s):return [-14,0] if s<0 else [-14,-7,0]\n'
s+=p(129,186).replace('(0,36,','(-7,22,').replace('+[18]', '+[4]').replace('box(0,s*9.29,13.775,36','box(-7,s*9.29,13.775,22').replace('arch(0,36.9','arch(-7,22.9').replace('18.57,67','4.57,43')
s+=p(187,236).replace('box(0,9.69*s,z,36','box(-7,9.69*s,z,22').replace('range(33)','range(20)').replace('-1<x<4','-9.5<x<-4.5').replace('-11.24,-3.5,10.54,17.7','-11.52,-3.28,3.7').replace('box(-3.5,9.98','box(-11.52,9.98').replace('box(0,s*9.97,14.13,37','box(-7,s*9.97,14.13,23').replace('range(16)','range(10)').replace('box(0,s*8.9,2.94,36.55','box(-7,s*8.9,2.94,22.55').replace('box(0,s*9.22,3.21,36.6','box(-7,s*9.22,3.21,22.6')
s+=p(239,240)+' if s>0:continue\n'+p(241,265)
s+=p(266,305).replace('arch(0,35','arch(-7,21').replace('-11.3,-3.5,4,10.5,17.34','-11.3,-3.5,3.34').replace('range(35)','range(21)').replace('box(0,s*8.84,z,35','box(-7,s*8.84,z,21').replace('box(0,s*8.995,12.24+j*.31,35','box(-7,s*8.995,12.24+j*.31,21').replace('[s*17.5,s*18]','([-17.5,-18] if s<0 else [3.5,4])').replace('abs(X)==18','X in [-18,4]')
s+=p(306,321).replace('[-12,-4,4,12]','[-13,-6,1]').replace('item(\'Lamp\',x,0','item(\'Lamp\',x,0')
def group(code,x,y=0):
 return ' before=set(D)\n'+code+' for k in D.keys()-before:P[k]=P[k]+A(['+str(x)+','+str(y)+',0])\n'
s+=group(p(334,347),-8.5)+group(p(394,398),-3.38)+group(p(399,405).replace("desk('Tools',-4,-7,4.66);",""),-15)+group(p(406,407).replace('2.73,3,','2.73,2.76,').replace('.6,3,3.45','.6,2.76,3.45'),-13.6,-2.26)+group(p(408,412).replace("5.17,2.88","3.94,2.88").replace("5.36,.27","4.06,.27").replace("5.31,1.53","4.05,1.53").replace("1.62,7.35,.66","1.31,7.35,.58").replace("1.65;Z","1.29;Z"),-14.05,-.72)+group(" desk('Tools',-4,-7,4.66)\n"+p(420,423),3,14)
Path('source/build.py').write_text(s+Path('source/loco.py').read_text()+'\n'+p(529,540))

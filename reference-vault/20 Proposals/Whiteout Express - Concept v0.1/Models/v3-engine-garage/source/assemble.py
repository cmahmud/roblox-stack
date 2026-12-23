from pathlib import Path
lines=Path('source/template.py').read_text().splitlines(True)
def part(a,b):return ''.join(lines[a-1:b])
s=part(1,5)+"""
car=sys.argv[2];E=car=='Engine'
end=-1 if E else 1
"""+part(6,8)+"""
palette[:2]=['a44035','552830'] if E else ['bc6033','43343a']
palette[14]=palette[1]
"""+part(9,50).replace("'03'","'01' if E else '05'").replace("name+'.png'","car+name+'.png'")+"""
cut=False
def box(x,y,z,a,b,h,c,r=0):
 if cut and E and y<-8 and z-h/2<11.7 and x-a/2<4 and x+a/2>-1:
  for l,u in [(x-a/2,min(-1,x+a/2)),(max(4,x-a/2),x+a/2)]:
   if u>l:solid((u+l)/2,y,z,u-l,b,h,c,min(r,(u-l)/3))
  if z+h/2>11.7:solid(1.5,y,(11.7+z+h/2)/2,5,b,z+h/2-11.7,c)
 else:solid(x,y,z,a,b,h,c,r)
"""+part(51,111).replace('def box','def solid').replace("textures/'+n","textures/'+car+n").replace('name=="exports/BunkCar"','stage==4').replace('source/AO.png','source/"+car+"AO.png')
s+=part(112,123)+part(124,130)
s=s.replace('for s in S:\n obj(\'Body\')','cut=True\nfor s in S:\n wins=windows(s)\n obj(\'Body\')',1).replace('wins=[-14,-8.5,1.3,6.5,14]','def windows(s):return [-14,-8.5,6.5,14] if E and s<0 else [-14,-8.5,1.3,6.5,14]').replace(' for t in S:box(17.75',' if s!=end:continue\n for t in S:box(17.75')
s+='cut=False\n'+part(131,168)+' wins=windows(s);cut=True\n'+part(169,172)+'  if E and s<0 and -1<x<4:continue\n'+part(173,186)+' cut=False\n'+part(187,190)
s+=part(191,227)
s=s.replace(" for t in S:\n  obj('Vestibules')"," if s==end:\n  for t in S:\n   obj('Vestibules')")
# indent remainder of vestibule
a=s.index("   obj('Vestibules')");b=s.index(" obj('Chassis')",a)
s=s[:a]+s[a:b].replace('\n','\n ')[:-1]+s[b:]
s+=part(228,228)+part(231,248)+' wins=windows(s);cut=True\n'+part(249,252)+' if s==end:\n'+''.join(' '+x for x in lines[252:256])+part(257,260)+part(265,265)+'cut=False\n'+part(350,355)+' if s!=end:continue\n'+part(356,362)
s+=Path('source/details.py').read_text()+'\n'+part(371,382).replace("source/aoProxy","source/'+car+'Proxy").replace("exports/BunkCar","exports/'+car+'")
s=s.replace(" box(18.9*s"," if s==end:box(18.9*s").replace(" Z(19.72*s"," if s==end:Z(19.72*s").replace("source/inside","source/"+chr(39)+"+car+"+chr(39)+"Draft")
Path('source/build.py').write_text(s)

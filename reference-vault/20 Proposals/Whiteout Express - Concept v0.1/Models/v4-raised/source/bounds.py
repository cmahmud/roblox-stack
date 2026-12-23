import build as b
import numpy as np
for car in b.cars:
 b.car=car
 for n,p,m,v,w,u,c,f in b.read('exports/'+car+'.glb'):
  if n in ['NearWall','FarWall','RearEnd','FrontEnd','Deck','Chassis','Floor','Bogie1','Roof'] and m<2: print(car,n,m,v.min(0).round(2),v.max(0).round(2))

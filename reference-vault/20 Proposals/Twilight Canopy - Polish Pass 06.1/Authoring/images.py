from pathlib import Path
D=Path('/tmp/cc-polish061')
import sys
stage=sys.argv[1] if len(sys.argv)>1 else 'Before'
q=Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0].replace('/tmp/cc-world05','/tmp/cc-polish061').replace('Case Clicker - Enchanted Escarpment Build 05.rbxlx','Case Clicker - Twilight Canopy Polish 06.1.rbxlx').replace('==5 and','==6 and workspace:GetAttribute("CCWorldPolish")==1 and')
exec(q)
d=s.wait(N,'Edit',55)


rows=[
 ('Valley seam', (102,147,225),(0,23,-82),66),
 ('Canopy join',(26,56,214),(0,55,354),67),
 ('Bark detail',(-65,25,316),(-52,27,344),62),
 ('Bluecap brook',(208,14,67),(219,5,48),67),
 ('Rainshadow',(-160,23,289),(-181,25,340),68),
 ('Red Hart hearth',(149,30,324),(151,28.8,347),70),
 ('Ruins',(183,31,357),(183,34,383),69),
 ('Sundial Hollow',(106,2.3,-204),(107,2,-230),70),
 ('Reedglass shore',(56,13,91),(39,1,174),63),
 ('Bellflower interchange',(-76,43,31),(-137,33,-10),65),
 ('East rim ridge',(305,138,-98),(167,43,19),67),
 ('Southern treeline',(75,56,445),(-17,26,318),65)
]
for row in rows:cam(d,f'{stage} - {row[0]}',*row[1:])


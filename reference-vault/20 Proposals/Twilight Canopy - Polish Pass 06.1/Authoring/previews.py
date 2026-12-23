from pathlib import Path
D=Path('/tmp/cc-polish061')
q=Path('/tmp/cc-world05/play05.py').read_text().split("d=s.wait(N,'Edit',40)")[0].replace('/tmp/cc-world05','/tmp/cc-polish061').replace('Case Clicker - Enchanted Escarpment Build 05.rbxlx','Case Clicker - Twilight Canopy Polish 06.1.rbxlx').replace('==5 and','==6 and workspace:GetAttribute("CCWorldPolish")==1 and')
exec(q)
d=s.wait(N,'Edit',65)
for row in [
 ('After - Farshore cottages',(91,44,231),(90,20,265),70),
 ('After - Canopy roots and trail',(-30,25,310),(-38,25,341),65),
 ('After - East rim overview',(246,176,-84),(155,27,19),62),
 ('After - Bluecap finish',(210,19,75),(220,7,52),68)
]:
 cam(d,*row)

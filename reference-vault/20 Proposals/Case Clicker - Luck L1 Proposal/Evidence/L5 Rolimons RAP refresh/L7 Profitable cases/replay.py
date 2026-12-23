from pathlib import Path
import subprocess,sys,tempfile
base=Path('../L6b Per-tier values')
with tempfile.TemporaryDirectory(dir='.') as d:
 p=Path(d)
 (p/'study.py').write_text((base/'study.py').read_text().replace('os.chdir(out.parent)','os.chdir(out.parent.parent)'))
 subprocess.run([sys.executable,'-I','-B',str(p/'study.py'),'build'],check=True,stdout=subprocess.DEVNULL)
 for name in ['timing.csv','case_prices.csv']:
  a=(base/name).read_bytes()
  assert a==(p/name).read_bytes()
 assert a!= (p/name).read_bytes().replace(b'Common,2500,',b'Common,2501,')
 print('Replay PASS, wrong price rejected')

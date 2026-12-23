from pathlib import Path
import tempfile,subprocess,sys
here=Path(__file__).resolve().parent
base=here.parent/'L6 Original prices'
with tempfile.TemporaryDirectory(dir=here) as temp:
 p=Path(temp)
 src=(base/'sim.py').read_text().replace('os.chdir(out.parent)','os.chdir(out.parent.parent)')
 (p/'sim.py').write_text(src)
 subprocess.run([sys.executable,'-I','-B',str(p/'sim.py'),'build'],check=True,stdout=subprocess.DEVNULL)
 def match(name,content):
    assert content==(base/name).read_bytes()
 for name in ['timing.csv','case_prices.csv']:
    content=(p/name).read_bytes()
    match(name,content)
 try:match(name,content.replace(b'Common,2500,',b'Common,2501,'))
 except AssertionError:print('L6 replay PASS, wrong price rejected')
 else:raise AssertionError('control accepted')

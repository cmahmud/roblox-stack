import sys
sys.path.insert(0,'.')
from driver import *
from pathlib import Path
assert Path('replay.csv').read_bytes()==Path('../L4 Style thresholds/thresholds.csv').read_bytes()
init(826)
try:simulate('../L3 Expensive luck/trials.jsonl')
except AssertionError as e:
 assert e.__traceback__.tb_next.tb_lineno==next(i for i,l in enumerate(open('driver.py'),1) if 'assert all(v==refs' in l)
 print('10k replay byte-identical. Wrong Mythical price 826 rejected by archived field comparison.')
else:raise AssertionError('control passed')

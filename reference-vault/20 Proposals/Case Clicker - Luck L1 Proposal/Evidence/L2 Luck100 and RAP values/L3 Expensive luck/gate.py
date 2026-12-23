import sys,json,csv,time
sys.path.insert(0,'.')
import run_w4 as w
from run_w4 import tb
from fractions import Fraction as F
tb.tilt=F(3,25)
lever=w.LEVERS['graded_earned_d18_q3']

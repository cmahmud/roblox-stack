for name in ['case_prices','timing','thresholds']:
 data=(out/(name+'.csv')).read_bytes()
 expected=(out.parent/'L5b Projected items'/(name+'.csv')).read_bytes()
 assert data==expected
 if name=='case_prices':assert data.replace(b',11,11,',b',11,12,')!=expected
print('PASS')

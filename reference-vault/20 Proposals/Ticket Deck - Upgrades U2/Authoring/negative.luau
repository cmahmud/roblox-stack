local h=Batch.roll(1,4,{{"Sample",1,35}},{1},Random.new(8))
assert(Batch.sell(h,1,0,1)==35)
assert(Batch.sell(h,1,1)==140,"EXPECTED_NEGATIVE_ALL_EXCLUDES_ALREADY_SOLD")

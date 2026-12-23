
#### RTP verification on actual Luau roll implementation

Independent (non-Studio), deterministic 3,000,000 draws per case per luck endpoint: 42M base-line, 42M revised, plus 2 × 42M holdout. Rows report expected and sampled return as percentages of case price. RNG inside the suite uses Random.new(100) for the original sample path and new independent seeds 17317/84957 for holdouts. All three revised seeds passed the existing statistical limits; short-run payout is not guaranteed to equal expected return. The analytical floor/ceiling gate targets 156% and 195% exactly; ordinary starting EV tolerance is 138 ± 0.5 percentage points. Rare extreme-value outcomes give a larger natural spread for Divine and Mythical.

|Case|Luck|v2.3 expected|v2.3 sampled|v2.3.1 expected|v2.3.1 sampled|holdout 17317|holdout 84957|1 SE, pp|
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|1|0|137.9987|137.9468|137.9987|137.9464|137.8209|138.1232|0.0858|
|1|100|186.4356|186.3780|186.4353|186.3773|186.4405|186.4338|0.1485|
|2|0|137.9995|137.8446|137.9994|137.8446|138.0520|137.9751|0.0788|
|2|100|178.2544|178.3264|178.2540|178.3258|178.1947|178.1211|0.1073|
|3|0|138.0000|137.9963|137.9994|137.9960|138.1378|138.1021|0.0735|
|3|100|173.3959|173.5140|173.3953|173.5134|173.5261|173.4553|0.0942|
|4|0|138.0000|138.0025|138.0649|138.0670|138.0047|137.9770|0.0774|
|4|100|169.3895|169.2421|169.5513|169.4011|169.6532|169.5659|0.0987|
|5|0|138.0000|138.0194|138.3640|138.3840|138.4192|138.5616|0.0758|
|5|100|155.7698|155.6676|156.1639|156.0564|156.1286|156.0764|0.0861|
|6|0|138.0000|137.8193|138.0651|137.8849|138.0145|138.2979|0.2621|
|6|100|194.5971|194.7037|194.6278|194.7342|194.9680|194.7603|0.4038|
|7|0|138.0000|138.0971|138.0065|138.1034|137.9873|137.4801|0.2168|
|7|100|172.4805|172.1169|172.4822|172.1184|172.0078|172.6987|0.2440|

Exhaustive original row-ID/filtered drawing tests covered all seven tiers and cases, both luck endpoints, the two exact endpoints of every nonzero ticket interval, ordinary and million-item batches, all decorative reel indices, quantity conservation, and a deliberately injected prohibited draw failing. Independently reloaded all 73 previously equipped/locked or unlocked item stacks across the old-to-new in-memory save/rejoin path: values, quantities, IDs, names, locks and equipped flags retained; unaffected fresh account received no inventory. These are headless tests, not hosted save or Studio evidence.

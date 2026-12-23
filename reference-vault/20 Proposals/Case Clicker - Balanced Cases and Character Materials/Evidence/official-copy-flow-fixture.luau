local MAX=9007199254740991
local frameCallback=nil
local clock={}
function clock:Connect(cb)
 frameCallback=cb
 return {Disconnect=function()frameCallback=nil end}
end
local game={GetService=function(_,n) assert(n=="RunService");return {RenderStepped=clock} end}
local rebirth={arith={checkedProduct=function(a,b)return a*b end,checkedSum=function(a,b)return a+b end}}

local dataModules={
 ["CCOfficialCopyCaseConfig"]=function()
return {{25,{90,9,1,0,0,0,0},{25110,2511,278,0,0,0,0},7756200},{75,{25,70,5,0,0,0,0},{6975,19530,1390,0,0,0,0},7756200},{150,{0,25,70,5,0,0,0},{0,6975,19460,1395,0,0,0},7756200},{350,{0,0,25,70,5,0,0},{0,0,6950,19530,1390,0,0},7756200},{750,{0,0,0,25,70,5,0},{0,0,0,6975,19460,1395,0},7756200},{1500,{0,0,0,0,25,70,5},{0,0,0,0,6950,19530,1390},7756200},{3500,{0,0,0,0,10,27,63},{0,0,0,0,2780,7533,17514},7756200}}

end,
 ["CCOfficialCopyData01"]=function()
return {
 {"4771632715","Eggmunition",8,1,12},
 {"2528066922","Catrin Dia de Muertos Mask",42,1,12},
 {"4771629993","Deteggctive W. Wolf",8,1,12},
 {"3016722037","Eggcient Woolly Mammoth",8,1,12},
 {"1556235379","Teapot Egg",8,1,12},
 {"4771699155","Egg of Hidden Treasures",8,1,12},
 {"4773591735","Saber Boss Egg",8,1,12},
 {"2528067691","Catrina Dia de Muertos Mask",42,1,12},
 {"3016210752","Rocket Eggscape",8,1,12},
 {"3016590511","Tallaheggsee, Zombie Slayer",8,1,12},
 {"3798248888","Cake Topper",8,1,12},
 {"3798239844","Frosting Flyers",46,1,12},
 {"4786877411","Tiny Tank Egg",8,1,12},
 {"2470988022","Spider Antlers",8,1,12},
 {"4786869155","Eggraging Shark of the Sea",8,1,12},
 {"4773588762","Despacitegg",8,1,12},
 {"102631707","Eggrachnophobia",8,1,12},
 {"3798251754","Sugar Shades",42,1,12},
 {"2470988571","Spider Headphones",8,1,13},
 {"4773569689","Epic Egg",8,1,13},
 {"3798243238","Party Fedora",8,1,13},
 {"3581868178","Goldrow",44,1,13},
 {"3798231832","Party Unicorn Floatie",47,1,13},
 {"1556204905","Inkwell Egg",8,1,13},
 {"102611450","Cannonical Egg",8,1,13},
 {"110706539","Supersonic Egg",8,1,13},
 {"108150260","Tiger Egg",8,1,13},
 {"152980589","Bellegg",8,1,13},
 {"102617886","Eggo-trip",8,1,13},
 {"152980428","Egg of Life",8,1,13},
 {"152980450","Egg of Time",8,1,13},
 {"152980734","Poached Egg",8,1,13},
 {"4773579034","Brainfreeze Egg",8,1,13},
 {"152980324","Basic Egg 2014",8,1,13},
 {"24826840","Unassuming Egg of Shyness",8,1,13},
 {"76692381","Hyperactive Egg of Hyperactivity",8,1,13},
 {"110705572","Outrageous Egg",8,1,13},
 {"76692437","Combo Egg of Trolllolol",8,1,13},
 {"102611668","Chocolate Egg",8,1,13},
 {"11235114092","TH Calavera Bag",46,1,13},
 {"123375593579461","Roblox Innovation Awards 24 Ribbon Wings",46,1,13},
 {"102618732","Full Moon Egg",8,1,13},
 {"152980413","Egg of Friendship",8,1,13},
 {"4786883113","Fried Chicken Egg",8,1,13},
 {"152980796","Mercurial Egg",8,1,13},
 {"76692739","Subterranean Egg",8,1,13},
 {"152980772","Egg of Frost",8,1,13},
 {"327317662","Hanukkah Beanie",8,1,13},
 {"152980783","Malicious Egg",8,1,13},
 {"136613436441070","Roblox Innovation Awards 24 Sparkle Buddy",44,1,13},
 {"152980442","Egg of Luck",8,1,13},
 {"76692269","Egg Timer",8,1,13},
 {"332744533","Super Happy Elf Hat",8,1,14},
 {"51245998","Zipper Cap",8,1,14},
 {"24826800","Specular Egg of Red, No Blue",8,1,14},
 {"76692077","Futuristic Egg of Antigravity",8,1,14},
 {"10714092124","NARS Holographic Backpack 1.0",46,1,14},
 {"24826693","Shiny Gold Egg of Switcheroo",8,1,14},
 {"24826811","Agonizingly Ugly Egg of Screensplat",8,1,14},
 {"24826737","POW! To the Moon! Egg",8,1,14},
 {"153563617","Souvenir Egg",8,1,14},
 {"76692831","Vampiric Egg of Twilight",8,1,14},
 {"24826787","Rusty Egg of Magnetism",8,1,14},
 {"76692637","Elevated Egg of the Eyrie",8,1,14},
 {"153563710","Egg of the Phoenix",8,1,14},
 {"152980763","Egg of Cooperation",8,1,14},
 {"10714116899","NARS Holographic Backpack 3.0",46,1,14},
 {"11530449367","Elton John - Elton Earring",8,1,14},
 {"152980606","Egg of Partnership",8,1,14},
 {"102611965","Egg of Epic Growth",8,1,14},
 {"3064215952","Royal Rabbit Ears",8,1,14},
 {"76692515","Molten Meteoric Core Egg",8,1,14},
 {"110706148","Deviled Egg",8,1,14},
 {"250364732","Lime Glasses",42,1,14},
 {"27345567","Fiery Egg of Egg Testing",8,1,14},
 {"24826640","Chrome Egg of Speeding Bullet",8,1,14},
 {"76692532","Office Professional Egg",8,1,14},
 {"76692249","Eggsterminator Egg",8,1,14},
 {"152980639","Egg of Verticality",8,1,14},
 {"402757021","Recycled Cardboard Scarf",43,1,14},
 {"24826656","Egg of Equinox: Day",8,1,14},
 {"6807139994","GucciGhost Bag",46,1,14},
 {"175134660","Rain Bophones",8,1,14},
 {"152980777","Luregg",8,1,14},
 {"106713287","Watermelon",8,1,14},
 {"153563557","Egg of Shield",8,1,14},
 {"439944384","Summer Bowler",8,1,14},
 {"8763364938","Super Bowl LVI Crown",8,1,15},
 {"243009946","Ultimate Competition Laser Swordpack",46,1,15},
 {"1016167673","Orange Peel Fedora",8,1,15},
 {"153563680","Egg of the Hill",8,1,15},
 {"1241183979","Present Head",8,1,15},
 {"3267569146","Rainbow Pixels Bandana",42,1,15},
 {"76692790","Terrordactyl Egg",8,1,15},
 {"153563520","Egg of Flawless Teamwork",8,1,15},
 {"31157811","Zeno's Egg of Paradox",8,1,15},
 {"94116435","Halloween Boo Bow Beanie",8,1,15},
 {"243854130","Purple Crazy Glasses",42,1,15},
 {"2620478831","Pizza Bandit",42,1,15},
 {"31151864","Starry Egg of the Wild Ride",8,1,15},
 {"1678362868","Glorious Unicorn Headpiece",8,1,15},
 {"153563497","Egg of Flawless Deduction",8,1,15},
 {"128159229","Snow Leopard Fedora",8,1,15},
 {"6803404717","GucciGhost Bag",46,1,15},
 {"76692196","Insanely Valuable Crystal Egg",8,1,15},
 {"153563580","Eggy Pop",8,1,15},
 {"1180428959","Gingerbread Visor",8,1,15},
 {"10857332979","NARS Yachiyo Brush Back Accessory",46,1,15},
 {"152980628","Egg of Space",8,1,15},
 {"67995955","Spring into Christmas",8,1,15},
 {"138844851","Reindeer Cap",8,1,15},
 {"398673908","Katana Traveling Pack",46,1,15},
 {"102607079","Builderman Egg",8,1,15},
 {"158068226","ROBLOX Camo Cap",8,1,15},
 {"42781797","Candy Cane Cap",8,1,15},
 {"76692214","Eggcognito Egg",8,1,15},
 {"96678344","LOL Day Cap",8,1,15},
 {"110706992","GGE",8,1,15},
 {"184745025","Halloween Baseball Cap 2014",8,1,15},
 {"31156903","Extinct Egg of Dino On Ice",8,1,15},
 {"153581784","Alien Arteggfact",8,1,15},
 {"42781787","Christmas Tree",8,1,15},
 {"10161485821","BURBERRY LOLA BAG - HYDRO 1.0",45,1,16},
 {"111776247","The Last Egg of 2013",8,1,16},
 {"24826755","Explosive Egg of Kaboom!",8,1,16},
 {"100933389","Cataclysmic Egg",8,1,16},
 {"187483689","Pumpkin Piephones",8,1,16},
 {"532181076","Shoulder Shark Cat",44,1,16},
 {"1230404580","Back Axe Guitar",46,1,16},
 {"76692172","Crossroads Sugar Egg",8,1,16},
 {"33810096","Mildly Disturbing Mask",8,1,16},
 {"190204972","Frozen Swordpack",46,1,16},
 {"67318983","Jolly Elf",8,1,16},
 {"76692582","Ruby Filigree Fabergé Egg",8,1,16},
 {"91675439","Ultimate Victory",8,1,16},
 {"153581866","Rabid Egg",8,1,16},
 {"1191150322","White Unicorn Helm",8,1,16},
 {"10161498326","BURBERRY LOLA BAG - HYDRO 3.0",45,1,16},
 {"76692143","Chaos Canyon Sugar Egg",8,1,16},
 {"12716490360","Man City Crown",8,1,16},
 {"96079422","Spiky Halloween Shades",42,1,16},
 {"390972175","Tickets Tie",43,1,16},
 {"76692611","Sword Fight on the Heights Sugar Egg",8,1,16},
 {"189963585","Joyful Bell Helmet",8,1,16},
 {"11821664799","Golden Sleigh - Mariah Carey",47,1,16},
 {"105342700","iEgg",8,1,16},
 {"10927612825","NARS Black Sunglasses with Spikes",42,1,16},
 {"76692866","Aqueous Egg of River Riding",8,1,16},
 {"553878047","Powerface: Wretched Wind",8,1,16},
 {"140469731","Festive Narwhal",46,1,16},
 {"51243520","Homemade Robot",8,1,16},
 {"18174901","Guardia in Exile",8,1,16},
 {"152980504","Aqua Fabergé Egg of Never-ending Winter",8,1,16},
 {"8785294898","Los Angeles Rams Super Bowl LVI Helmet",8,1,16},
 {"24826704","Radioactive Egg of Undead Apocalypse",8,1,16},
 {"10370321127","White Fedora - George Ezra",8,1,16},
 {"10856293131","XXL Football Head",8,1,17},
 {"380566976","Tabby Egg",8,1,17},
 {"11453075278","Elton John Eyewear - The Elton",42,1,17},
 {"76692318","Azurewrath Fabergé Egg",8,1,17},
 {"94262384","Candy Corn Knit",8,1,17},
 {"17450058","Ruby Serpent Mummy Mask",8,1,17},
 {"12279887415","2 Baddies Fur Hat - NCT 127",8,1,17},
 {"76692350","Self Replicating Egg of Grey Goo",8,1,17},
 {"76692407","The Last Egg of 2012",8,1,17},
 {"102614621","Dreamweaver Fabergé Egg",8,1,17},
 {"136758649","Steampunk Robin Hood",8,1,17},
 {"1191150083","Black Unicorn Helm",8,1,17},
 {"2830454962","Noob Attack: Frozen Crossbow Collision",8,1,17},
 {"136217608","Golden Pilgrim Hat",8,1,17},
 {"18448414","Gobble Gobble",8,1,17},
 {"987022351","Master of Disguise Mustache",42,1,17},
 {"119040562647325","Ember Guardia",8,1,17},
 {"244160118","Purple Steampunk Robin Hood",8,1,17},
 {"241670187","Broken Tee Vee",8,1,17},
 {"22151762","Heart Hat",8,1,17},
 {"120757139","Steampunk Headphones",8,1,17},
 {"11821667294","Golden Butterfly Wings - Mariah Carey",46,1,17},
 {"67250836","Santa Earmuffs",8,1,17},
 {"10159872338","BURBERRY LOLA BAG - GEM 1.0",45,1,17},
 {"2566105661","Noob Attack: Laser Scythe Scuffle",8,1,17},
 {"1117744489","Dangerous Eye Patch",42,1,17},
 {"1191129536","Cosmo Sloth",8,1,17},
 {"11123556756","Lip Guard Grills",42,1,17},
 {"331486631","Portrait of a Hero in ROBLOX",47,1,17},
 {"135470796","Zebra Bow Tie",43,1,17},
 {"2878664734","Noob Assist: Astronaut Action",8,1,17},
 {"24826853","Vicious Egg of Singularity",8,1,17},
 {"24826683","Egg of Equinox: Night",8,1,17},
 {"10159948454","BURBERRY LOLA BAG - NIMBUS 3.0",45,1,17},
 {"13753760092","Puffy Puffer Fish",8,1,17},
 {"1380773753","Horns of Yesterday, Today",8,1,18},
 {"76692291","Egg of All-Devouring Darkness",8,1,18},
 {"10161512424","BURBERRY LOLA BAG - BLOOM 1.0",45,1,18},
 {"98421766","Turkey Tie 2012",43,1,18},
 {"1229962410","Icicles Swordpack",46,1,18},
 {"18803866","Sports Elf",8,1,18},
 {"1609402609","Black Iron Branches",8,1,18},
 {"1744071203","The Locksmith's Secret",8,1,18},
 {"18171366","Arctic Hood",8,1,18},
 {"144506778","Captain Steampunk",8,1,18},
 {"121389389","Business Cat",44,1,18},
 {"3339364587","Mid-Summer Lapel Pin",45,1,18},
 {"2830432345","Ornate Creature Horns",8,1,18},
 {"1974901902","Aqua Emperor Of The Sky",8,1,18},
 {"2620416387","Noob Assist: Gingerbread Gratitude",8,1,18},
 {"23999354","Lucky Clover Cap",8,1,18},
 {"928911381","Viridian Animal Hoodie",8,1,18},
 {"10161556185","BURBERRY LOLA BAG - REFLEX 3.0",45,1,18},
 {"10159934779","BURBERRY LOLA BAG - NIMBUS 1.0",45,1,18},
 {"55224802","AmeriPhones",8,1,18},
 {"187845352","White Krazy Kitty",8,1,18},
 {"10161528810","BURBERRY LOLA BAG - BLOOM 3.0",45,1,18},
 {"110705006","Regal Dragon Fabergé Egg",8,1,18},
 {"76692101","Charles Babbage Fabergé Egg",8,1,18},
 {"17408283","Outrageous Builders Club Hard Hat",8,1,18},
 {"1530795","Stationary Egg of Boring",8,1,18},
 {"95245701","The Irish Guard",8,1,18},
 {"42846005","Snowflake Winter Cap",8,1,18},
 {"1250879150","Santa Paws Dog",44,1,18},
 {"24826725","Scenic Egg of the Clouds",8,1,18},
 {"202074359","Rockstar Guitar Baseball Cap",8,1,18},
 {"152980562","Elegant Fabergé Egg of Fancy Times",8,1,18},
 {"145834328","Valentine's Day Cap 2014",8,1,18},
 {"152980754","Black Iron Fabergé Egg",8,1,18},
 {"113327754","Reindeer Hood",8,1,18},
 {"10159911699","BURBERRY LOLA BAG - GEM 3.0",45,1,19},
 {"153584045","Eggressor",8,1,19},
 {"16985920","Pink Penguin",8,1,19},
 {"62720331","Harbinger of the Neverending Winter",8,1,19},
 {"91679217","Sailing Hat",8,1,19},
 {"139152194","Camo Santa",8,1,19},
 {"24826771","Violently Pink Egg of Violent Opinions",8,1,19},
 {"2830416348","Ivory Bloom Pauldrons",44,1,19},
 {"2830411358","Crimson Bloom Pauldrons",44,1,19},
 {"44113968","Kuddle E. Koala",8,1,19},
 {"1213485673","Holiday Split Shades",42,1,19},
 {"1532381","Blinking Egg of Relocation",8,1,19},
 {"25267790","Cloaked Assassin",8,1,19},
 {"1229958370","Hanukkah Scarf",43,1,19},
 {"186956843","Happy Robot",8,1,19},
 {"35686181","Frankencap",8,1,19},
 {"6379764","Racing Helmet",8,1,19},
 {"76692331","Ethereal Ghost Egg",8,1,19},
 {"1301384400","Noob Attack: Scythe Strike",8,1,19},
 {"90249069","Red Futurion Foot Soldier",8,1,19},
 {"50430337","Earth Day 2011 Tie",43,1,19},
 {"1532395","Kind Egg of Sharing",8,1,19},
 {"124730147","Happy Time Magic Flower Bowler",8,1,19},
 {"8785277745","Cincinnati Bengals Super Bowl LVI Helmet",8,1,19},
 {"24826625","Duskeye Egg of the Crossroads",8,1,19},
 {"2830413360","Ebony Bloom Pauldrons",44,1,19},
 {"1191142249","Hot Pink Snow Leopard Fedora",8,1,19},
 {"119917015","Shooting Star",8,1,19},
 {"553879651","Crimson Demon-lite",8,1,19},
}

end,
 ["CCOfficialCopyData02"]=function()
return {
 {"3339385534","Blue Tired Tortoise",44,1,19},
 {"111971346951906","Winter Lodge Snowglobe",8,1,19},
 {"136171998","Cornucopia Headphones",8,1,19},
 {"1241224444","Noob Attack: Pirate Peril",8,1,19},
 {"1117746294","Noob Assist: Undead Unrest",8,1,19},
 {"105332493","Blue Knit Beanie",8,1,20},
 {"1241223847","Noob Assist: Sandwich Scramble",8,1,20},
 {"35246042","Double Rainbow",8,1,20},
 {"11564129929","Elton John x Karlie Kloss Headphones",8,1,20},
 {"321570512","Chill Cap",8,1,20},
 {"10467322128","Gold Headphones",8,1,20},
 {"833771102","Noob Attack: Golden Sword Gladiator",8,1,20},
 {"69344141","Noob Assist: Donut Dash",8,1,20},
 {"250394348","Bombastic Bathysphere",8,1,20},
 {"477858669","BIG: Galaxy Girl",8,1,20},
 {"134210943426188","Snowflake Bowtie",43,1,20},
 {"493492747","Noob Attack: Pitch Fork Pacification",8,1,20},
 {"115301218","Grumpy Robot",8,1,20},
 {"928819079","Overseer Overload Headphones",8,1,20},
 {"2566017817","Gold Rose Headphones",8,1,20},
 {"33097647","Korblox Ice Zombie",8,1,20},
 {"29283289","Citizen 01",8,1,20},
 {"128206477","Zombie Ninja",8,1,20},
 {"42840130","Grotesque Pile of One Hundred Thousand Eyeballs",8,2,60},
 {"1191119857","Noob Attack: Crescendo Crusher",8,2,60},
 {"117410734","Retro Pattern Shades",42,2,60},
 {"17925914","Commando Skullcap",8,2,60},
 {"11844853","Turbo Builders Club Hard Hat",8,2,61},
 {"61847146","Halloween 2011 Paintball Cap",8,2,61},
 {"153028352","Springtime Swordpack",46,2,61},
 {"17735309","Sand Tempest Nomad",8,2,61},
 {"152980818","Gilded Fabergé Egg of Bygone Days",8,2,61},
 {"163500897","Bacon Ninja",8,2,61},
 {"13793909","Neon Calaca",8,2,61},
 {"78002439","Eco Bot",8,2,62},
 {"187846091","Neon Party Mask",42,2,62},
 {"67200878","Snowflake Styles",8,2,62},
 {"1180428350","Farce of the Federation",8,2,62},
 {"106690067","Scrambled Egg",8,2,62},
 {"100929743","Noob Assist: Basketball Buddy",8,2,62},
 {"149599156","Thrill Seeker",8,2,62},
 {"833771311","Noob Assist: Golden Shield Guardian",8,2,63},
 {"24830979","Blue Fabergé Egg",8,2,63},
 {"1402319378","Glitz and Glitter Heart Top Hat",8,2,63},
 {"17394804","Red Monster League Baseball Cap",8,2,63},
 {"102618069","Royal Fabergé Egg",8,2,63},
 {"1929751013","Noob Assist: Fantastic Father",8,2,63},
 {"1532384","Bouncing Egg of Boing Boing",8,2,63},
 {"108147339","Knit Lephrachaun",8,2,64},
 {"1744078238","Noob Attack: Fallen Artemis Fatality",8,2,64},
 {"34111862","Gentlemen of Stratus",8,2,64},
 {"25535420","Blue Swashbuckler",8,2,64},
 {"139617823","Noob Assist: Burger Boost",8,2,64},
 {"168167114","Wanwood Visor",8,2,64},
 {"11452955059","Elton John - Classic Hair",41,2,64},
 {"20945159","Chill Classic",8,2,65},
 {"19112105","Ninja Elf",8,2,65},
 {"628769409","Adurite Bowler",8,2,65},
 {"628783410","Viridian Visor",8,2,65},
 {"89615783","Ancient Lucky Top Hat",8,2,65},
 {"493496072","Snakepack",46,2,65},
 {"10161543780","BURBERRY LOLA BAG - REFLEX 1.0",45,2,65},
 {"1974896683","Mid-Summer Cape",46,2,66},
 {"26943415","Mathzilla",8,2,66},
 {"833773264","Red 8-Bit Bow Tie",43,2,66},
 {"15727771","Halloween Harbinger",8,2,66},
 {"489170175","Neon Bombastic Animal Hoodie",8,2,66},
 {"1469827401","Noob Assist: Fearless Filmer",8,2,66},
 {"259425946","Yellow Sleepy Owl",44,2,66},
 {"11721340","2009 Graduation Cap",8,2,67},
 {"1532386","Puzzling Egg of Enigma",8,2,67},
 {"147971127","Malachite Rock Helmet",8,2,67},
 {"161265873","Star Player Headphones",8,2,67},
 {"413199286","Metal Feathers of Fate",8,2,67},
 {"151787490","Brilliant Samurai",8,2,67},
 {"489176525","Omega Rainbow Top Hat",8,2,68},
 {"144302847","BreezeKreig Adventurer",8,2,68},
 {"10860580","The Viridium Skull",8,2,68},
 {"1380767576","Noob Attack: Gearworks Grapple",8,2,68},
 {"188004281","Eldritch Harbinger of the Great Old Ones",8,2,68},
 {"120756198","Rainbow Band Fedora",8,2,68},
 {"19364658","Pirate Elf",8,2,68},
 {"241543635","Eye Snake Shades",42,2,69},
 {"24832637","Green Fabergé Egg",8,2,69},
 {"116778405","Technicolor Shades",42,2,69},
 {"250395756","Sk8r Grl",8,2,69},
 {"67584499","Adorable Holiday Mouse",8,2,69},
 {"142283157","Comically Oversized Hat",8,2,69},
 {"95954984","Angry Cyclops",8,2,69},
 {"477860100","BIG: Rainbow Shades",42,2,70},
 {"10467139030","Joaquin's Guitar",46,2,70},
 {"159229378","Gold Cut Out Shades",42,2,70},
 {"493482011","DIY Rainbow Shaggy",8,2,70},
 {"63239668","Bat Tie",43,2,70},
 {"102606672","Long Lost: Green Pork Pie",8,2,70},
 {"1272713","Christmas Baseball Cap",8,2,70},
 {"904518348","Noob Assist: S'mores Snacker",8,2,71},
 {"24832618","Red Fabergé Egg",8,2,71},
 {"63647492","Fried Egg Eye Patch",42,2,71},
 {"583141755","Hanukkah Fedora",8,2,71},
 {"139152348","Christmas Fedora",8,2,71},
 {"26733710","Cogswell McGear",8,2,71},
 {"419752586","Noob Attack: Amerilaser Ambush",8,2,71},
 {"35685477","Crocheted Cthulhu",8,2,72},
 {"1609387306","Noob Assist: Taxing Taxation",8,2,72},
 {"16437015","Happy Jack-o'-Lantern",8,2,72},
 {"113325566","Earth Knight",8,2,72},
 {"563294861","Crimson Horns of Magic",8,2,72},
 {"1974973389","Sleepy Brown Sloth",8,2,72},
 {"19043710","Fantasy Santa",8,2,72},
 {"100425864","Deluxe Game Headset",8,2,73},
 {"141740648","Starry Sleeping Cap",8,2,73},
 {"22070807","Fuchsia Kitty Ears",8,2,73},
 {"114385254","Bolt Biter",8,2,73},
 {"35167841","Ladies Who Lunch",8,2,73},
 {"745788688","Recycled Wings",46,2,73},
 {"1241182524","Peppermint Boa",43,2,73},
 {"11829528061","Googly Eye Shark Hat",8,2,74},
 {"27398610","Dark Crimson Egg of Nemesis",8,2,74},
 {"116073602","Toxic Urchin",8,2,74},
 {"37818500","Dark Knight of the Order of the Ram",8,2,74},
 {"100932574","Emerald Voidthrasher",8,2,74},
 {"3377530077","Americone the Beautiful",8,2,74},
 {"273965627","Breakfast Shades",42,2,74},
 {"1533893","Bluesteel Egg of Genius",8,2,75},
 {"113333065","Toothy Cap",8,2,75},
 {"25977727","Earth Day 2010 Cap",8,2,75},
 {"11631083376","Gobble Gobble Googly Eyes",8,2,75},
 {"102619387","Greyson the Spiny Forked",8,2,75},
 {"553726283","Shinestone Eyes: Emerald Extreme",42,2,75},
 {"1974903936","Amber Emperor Of The Sky",8,2,75},
 {"72082097","Valentine's Day 2012 Cap",8,2,76},
 {"26777611","Evil Sultan",8,2,76},
 {"138932273","Gingerbread Headrow",44,2,76},
 {"136803262","The King's Knight",8,2,76},
 {"140481297","Noob Attack: Periastron Punishment",8,2,76},
 {"1051578","Target Hat",8,2,76},
 {"29283299","Kid Robot",8,2,76},
 {"74174927","Panda Knit",8,2,77},
 {"16412796","Sk9r Boi",8,2,77},
 {"553718984","Noob Attack: Artemis Annhilation",8,2,77},
 {"250395444","Pink Eye",8,2,77},
 {"1744198126","Casual Sunglasses Pocket",45,2,77},
 {"553724913","Shinestone Eyes: Sapphire Sass",42,2,77},
 {"100932509","Powerface: Extreme Fire",42,2,77},
 {"19644587","Subzero Ski Specs",42,2,78},
 {"243853798","Noob Attack: Raig Table Revenge",8,2,78},
 {"13121630","Red Wizard Hat of Flames",8,2,78},
 {"150337838","Spring Bow Tie",43,2,78},
 {"11297746","White Ninja Headband of the Unimpeachable Soul",8,2,78},
 {"33615137","Doom Bunny",8,2,78},
 {"1744249207","Overseer Oversleeper Sleep Mask",42,2,78},
 {"11188705","Take a Chance",8,2,79},
 {"96079188","Spider Ninja Headband",8,2,79},
 {"259425810","Red Sleepy Owl",44,2,79},
 {"161211433","Shooting Star 2014",8,2,79},
 {"19296155","Wild West Santa",8,2,79},
 {"19398258","Swordpack",46,2,79},
 {"5785985","Rusty Tetramino of Competence",8,2,79},
 {"102619219","Earth's Fire Headdress",8,2,80},
 {"13334984","Summertime 2009 R&R&R",8,2,80},
 {"48039204","Kilty McJig's Irish Bowler 2011",8,2,80},
 {"1609384691","Black Cat Scarf",43,2,80},
 {"139152118","Raig Tree",8,2,80},
 {"12503326","Canadian Baseball Cap",8,2,80},
 {"63687750","Iron Flying Viking",8,2,81},
 {"1402442557","Fallen Pocket Pal",45,2,81},
 {"362029747","Valentine Bounce Boppers",8,2,81},
 {"69228932","Samurai 3000 AD",8,2,81},
 {"11394133357","Elton John - Feather Neck Piece",43,2,81},
 {"10159606132","8-Bit Extra Life",8,2,81},
 {"18775619","Sports Santa",8,2,81},
 {"1149615185","Autumn King Crown",8,2,82},
 {"15013035","Werewolf Mask",8,2,82},
 {"1645055518","Recycling Samurai",8,2,82},
 {"67996263","Deluxe Ninja Swordpack",46,2,82},
 {"156095442","Purple Fiesta Sombrero",8,2,82},
 {"215718576","Steampunk Tricorn",8,2,82},
 {"18971358","Horror Santa",8,2,82},
 {"48156111","Roblocop",8,2,83},
 {"430063272","Neon Party Top Hat",8,2,83},
 {"153563851","Ruby Fabergé Egg of Sparkle Time",8,2,83},
 {"689381514","Celtic Necklace of Mystery",43,2,83},
 {"568891763","Fruitcake Topper",8,2,83},
 {"46138556","Valentine's Day 2011 Cap",8,2,83},
 {"1301378557","Ninja Master: Dojo of Despair",8,2,83},
 {"356210196","Purple Bowler",8,2,84},
 {"658757624","Blue Pocket Pal",45,2,84},
 {"425119181","Chocolate Business Top Hat",8,2,84},
 {"18821226","Adventure Santa",8,2,84},
 {"51243169","Dark Realm Soldier",8,2,84},
 {"507783603","Blue 8-Bit Antlers",8,2,84},
 {"5671970","Gold Buckle Capotain",8,2,84},
 {"169286712","Ring of Fire Fedora",8,2,85},
 {"10159617728","8-Bit Tabby Cat",44,2,85},
 {"1241181482","Festive Bucket",8,2,85},
 {"46363750","Swashbuckler",8,2,85},
 {"88781614","Space Recon Helm",8,2,85},
 {"42800436","Marginally Less Modest Pile of Hat",8,2,85},
 {"327318405","Nuclear Winter",8,2,85},
 {"10467314620","Black Headphones",8,2,86},
 {"1402448461","Noob Assist: Pizza Pal",8,2,86},
 {"46839155","Ninja of the Jade Order",8,2,86},
 {"120759721","Americat the Beautiful",8,2,86},
 {"19395368","Your Head, a Marshmallow Floating in Hot Chocolate",8,2,86},
 {"132123882","Dr. Spooks Magic Top Hat",8,2,86},
 {"2544538622","Ninja Smoke Screen Bandolier",46,2,86},
 {"14492461","Bloxxadore Domino Mask",42,2,87},
 {"15857936","Tee Vee",8,2,87},
 {"1028606","Red Baseball Cap",8,2,87},
 {"268197771","For the Ages: William Shakespeare",8,2,87},
 {"22151828","Queen of Hearts",8,2,87},
 {"54586667","Water Mage Hood",8,2,87},
 {"155508530","May Day 2014",8,2,87},
 {"105342773","Disguised Ice Prince",8,2,88},
 {"96680926","Lucky Clover Necklace",43,2,88},
 {"230766388","Battle Bunny Knight",8,2,88},
 {"153028036","Nerdy Bunny",8,2,88},
 {"302282031","Spider Web Collar",43,2,88},
 {"567531362","BIG: Bighead Santa",8,2,88},
 {"128159389","Leopard Fedora",8,2,88},
 {"15884864","Wicked Racing Helmet",8,2,89},
 {"119085466","Ice Coldphones",8,2,89},
 {"302281542","Omega Rainbow Fedora",8,2,89},
 {"78033496","Kooky Wizard",8,2,89},
 {"835063865","Chillin' Headrow",44,2,89},
 {"52558745","Sacred Fighter of the Ninth Wonder",8,2,89},
 {"96691219","Infinity Baseball Cap",8,2,89},
 {"5832475","Cool Snowman Head",8,2,90},
 {"149594126","Luckysphere",8,2,90},
 {"129533515","Friday the 13th Top Hat",8,2,90},
 {"116786719","Bluesteel Bathysphere",8,2,90},
 {"52501424","Teenage Monster",8,2,90},
 {"31541373","Beach Day",8,2,90},
 {"259426115","Blue Sleepy Owl",44,2,90},
 {"323417020","8-Bit Rainbow Bowler",8,2,91},
 {"293318142","Violet Princess of the North",8,2,91},
 {"22023239","Greenbot",8,2,91},
 {"1743912362","Noob Assist: Marvelous Mom",8,2,91},
 {"19107800","Modern Military Santa",8,2,91},
 {"20721136","Benjamin Franklin",8,2,91},
 {"5786047","Gold Tetramino of Mastery",8,2,91},
 {"134822876","Flaming Hotphones",8,2,92},
 {"5786026","Silver Tetramino of Accomplishment",8,2,92},
 {"232492903","DIY Clockwork",8,2,92},
 {"1090029941","Halloween Plungerpack",46,2,92},
 {"49048854","Order of the Cobalt Diamond",8,2,92},
 {"293315415","Cobolt Lightning Pauldrons",44,2,92},
 {"174794956","Jade Warrior",8,2,92},
 {"105342573","Silver Sentinel",8,2,93},
 {"52489477","Dangerface: The Hat",8,2,93},
 {"54933878","Dedrick Edmond Darcy, V",8,2,93},
 {"77359568","Moustache Warrior",8,2,93},
 {"50453938","Egg Tie 2011",43,2,93},
 {"119916848","Cool Moon Shades",42,2,93},
}

end,
 ["CCOfficialCopyData03"]=function()
return {
 {"114549522","Captain Bluesteel",8,2,94},
 {"439984032","Purple and White Sleep Cap",8,2,94},
 {"114384958","Dr. Crazybot",8,2,94},
 {"135470756","Bright Fighter",8,2,94},
 {"151787264","The Bright One",8,2,94},
 {"507791112","8-Bit Eyeball",8,2,94},
 {"71484026","Sinister Branches",8,2,94},
 {"114693174","Fiesta Sombrero",8,2,95},
 {"44561064","Noob Attack: Luchador Liability",8,2,95},
 {"57678134","Epic Failrus",8,2,95},
 {"132720324","Frankenstein Top Hat",8,2,95},
 {"10467162863","XXL Basketball Head",8,2,95},
 {"55620437","Lost Slayer",8,2,95},
 {"140483668","Well Accessorized Time Punk",8,2,95},
 {"25309103","United Kingdom Hat",8,2,96},
 {"29715020","American Baseball Cap",8,2,96},
 {"89622944","BaseSkull Cap",8,2,96},
 {"273964898","Cantaloupe Samurai",8,2,96},
 {"387255786","Fuzzy Bunny Headgear",8,2,96},
 {"10159622004","8-Bit Roblox Coin",8,2,96},
 {"58247707","The Wise Ruler",8,2,96},
 {"155504606","Noble Hood of Shining Virtue",8,2,97},
 {"1744233582","Mid-Summer Horns",8,2,97},
 {"7319168","The Moon",8,2,97},
 {"190786095","Steampunk Santa",8,2,97},
 {"33872761","Sebastian, the Fancy Crab",8,2,97},
 {"74939534","St. Patrick's Day 2012",8,2,97},
 {"1532387","Golden Egg of Kings",8,2,97},
 {"23962549","Kilty McJig's Irish Bowler",8,2,98},
 {"100933289","Junk Bot",8,2,98},
 {"29715001","Gentleman Patriot",41,2,98},
 {"62721575","Ivory Lion",8,2,98},
 {"127505604","Knights of the Splintered Sky: Mindsmasher",8,2,98},
 {"259424300","Universal Fedora",8,2,98},
 {"49763745","RoBLING",43,2,98},
 {"14860671","Tokyokhaos Giraffe",8,2,99},
 {"110295354","Naval Brigade",8,2,99},
 {"121259978","Red, White, and Bow Tie",8,2,99},
 {"1402441004","Amber Crystal Circlet",8,2,99},
 {"153558902","Major Overseer",8,2,99},
 {"430063819","Neon Party Glasses",42,2,99},
 {"51245885","Ultraviolet Pilot",8,2,99},
 {"19327404","Town and City Santa",8,2,100},
 {"34126856","Aztec Golden Eagle",8,2,100},
 {"17981849","Liberty Bell",8,2,100},
 {"52553970","Dragon Guard",8,2,100},
 {"163491866","America's Swordpack",46,3,107},
 {"67318186","Christmas Tie",43,3,107},
 {"23726438","Brighteyes' Treasure Chest",8,3,107},
 {"1532396","Wanwood Egg of ZOMG!",8,3,107},
 {"346675113","Flying Squirrel Friend",44,3,108},
 {"1974905841","Amethyst Emperor Of The Sky",8,3,108},
 {"6512277","Tixsplosion",8,3,108},
 {"18729820","Sci-Fi Santa",8,3,108},
 {"17238263","Thunderdrone",8,3,109},
 {"277859296","Citrine Vision Visor",42,3,109},
 {"188003527","Winter King Crown",8,3,109},
 {"67574202","Disloyal Order of the Draphant",8,3,109},
 {"163501040","Coolbraham Lincoln",8,3,110},
 {"1191112079","Blizzard Beast Mode Bandana",42,3,110},
 {"20573078","Shaggy",41,3,110},
 {"192557792","Blue Swag Shades",42,3,110},
 {"283749923","Omega Rainbow Bowler",8,3,111},
 {"131592484","Scare Mayor Top Hat",8,3,111},
 {"186957762","Xtreme Monochrome Hair",41,3,111},
 {"139589595","Cool Santa",8,3,111},
 {"28998459","Noob Attack: Katana Khaos",8,3,112},
 {"1772352570","Rockin' Headrow",44,3,112},
 {"160207626","Watermelon Samurai",8,3,112},
 {"12313606","Green Martian Space Helmet",8,3,112},
 {"58364249","Metal Ogre",8,3,113},
 {"106708987","Demon-lite",8,3,113},
 {"115992039","Blox U Grad Cap 2013",8,3,113},
 {"67996003","El Presidente",8,3,113},
 {"52454955","Emerald Crescent Samurai",8,3,114},
 {"35167822","Advanced Scuba Gear",8,3,114},
 {"1286495","Buildermaster Headband",8,3,114},
 {"87714679176829","A Darker Presence",8,3,114},
 {"24727799","Portrait of Genius: Einstein",8,3,115},
 {"19112109","Ninja Santa",8,3,115},
 {"35685588","Bull Moose Sympathizer",8,3,115},
 {"115300940","Icy Depths Fedora",8,3,115},
 {"315550913","Magic Wizard Owl",44,3,116},
 {"67584675","Homemade Christmas Beanie",8,3,116},
 {"106622910","Affectionately Armored",8,3,116},
 {"383507092","Celtic Knight",8,3,116},
 {"24389601","Telamon's Crafting Jewel",8,3,117},
 {"158066152","Breakfast Top Hat",8,3,117},
 {"30390398","Noob Attack: Bad Hair Day",8,3,117},
 {"857265983","Robot Fedora",8,3,117},
 {"19112087","Cursed Mummy Mask",42,3,118},
 {"60062169","Extraterrestrial Sunglasses",42,3,118},
 {"119917040","Sleepy Owl Friend",44,3,118},
 {"121925071","8-Bit Viking",8,3,119},
 {"46363235","For the Ages: Abraham Lincoln",8,3,119},
 {"51243561","Peace Sign Glasses",42,3,119},
 {"439942851","Purple Sleepy Koala",8,3,119},
 {"154414770","Bloxy Cola Recycled Aluminum Cap",8,3,120},
 {"184742903","Cthulhu in Disguise",8,3,120},
 {"1117719397","Mischief Bowler",8,3,120},
 {"1309918","Blue Winter Cap",8,3,120},
 {"323476300","Blue Wool Winter Hat",8,3,121},
 {"204162122","Purple Horns of the Mystic",8,3,121},
 {"375820845","Neon Cheetah Tie",43,3,121},
 {"125861106","New York",8,3,121},
 {"727321432","Green Leaf Scarf",43,3,122},
 {"96079349","Kilty McJig's 8-Bit Fedora",8,3,122},
 {"145833395","Anti-Valentine's Day Tie",43,3,122},
 {"139152232","Festive Monster",8,3,122},
 {"413196934","Unlucky Top Hat",8,3,123},
 {"18482403","The Viper Band",8,3,123},
 {"144506837","Treasure Patch",42,3,123},
 {"163492277","United States Bow Tie",43,3,123},
 {"64495874","Medieval Ninja",8,3,124},
 {"61769697","Octopus's Garden",8,3,124},
 {"52463255","Rainbow Sunglasses",42,3,124},
 {"2041985255","8-Bit Phoenix Winged Knight Helmet",8,3,124},
 {"472605952","Surfboard Hat for your Back",46,3,125},
 {"21802112","27th Century Centurion",8,3,125},
 {"53461320","Mardi Skull Mask",42,3,125},
 {"17449403","Guardia Helm",8,3,125},
 {"48039013","Lucky Shades",42,3,126},
 {"111903483","Gold Beach Time Hat",8,3,126},
 {"583147959","Krampus Shoulder Friend",44,3,126},
 {"16924470","The Masked Popcorn Enthusiast!",8,3,126},
 {"136803300","Korblox Keeper",8,3,127},
 {"23172653","Telamon's Mystery Box",8,3,127},
 {"1230403652","Camo Commando",42,3,127},
 {"64493637","Scarecrow on my Head",8,3,127},
 {"553707410","Rusty Chrome Shades",42,3,128},
 {"128158617","Storm Lonedoom",8,3,128},
 {"92800147120500","Halloween Knightmare",8,3,128},
 {"110295245","Cake Topper",8,3,128},
 {"233609198","Mrs. Rabbit",8,3,129},
 {"67319708","Snowflake Tie",43,3,129},
 {"91676854","Core Magma Top Hat",8,3,129},
 {"19364667","Pirate Santa",8,3,129},
 {"111902100","Ocher Helm of the Lord of the Fire Dragon",8,3,130},
 {"49939692","Brainwave Detector",8,3,130},
 {"122277161","International Bowler",8,3,130},
 {"25308989","Reese's Mystery Pony Pinata",8,3,131},
 {"4390875496","Diamond Crystal Circlet",8,3,131},
 {"49939702","Wizard of Time, Of All Times",8,3,131},
 {"51243216","Exclamation",8,3,131},
 {"100511988","The Commissioner",8,3,132},
 {"2705893733","Wanwood Autumn King Crown",8,3,132},
 {"48159678","Hydra Horned Soldier",8,3,132},
 {"16887291","The Nightmare Before Chrizzmax",8,3,132},
 {"22432792","Blue Mardi Gras Mask",42,3,133},
 {"97101393","Post Apocalypse General",8,3,133},
 {"1082935","Headrow",44,3,133},
 {"57603998","Knitted Beanie Dino",8,3,133},
 {"10467173753","Guardian Angel Wings",46,3,134},
 {"97078575","Inferno Monster",8,3,134},
 {"556821517","Golden Chrome Shades",42,3,134},
 {"182774977","Slimy Eye Ball Top Hat",8,3,134},
 {"33337041","Tasteless Baseball Cap",8,3,135},
 {"113325603","Recycled Cardboard Shades",42,3,135},
 {"383606760","Mad Scientist Hare",8,3,135},
 {"81708766","Robot Patriot",8,3,135},
 {"64560491","Pumpkin Shutter Shades",42,3,136},
 {"119917063","Starlight Shades",42,3,136},
 {"53459092","Mischief Maker",8,3,136},
 {"43704873","Soldier of Misfortune",8,3,136},
 {"94265084","Demon Cap",8,3,137},
 {"15595872","Labor Day 2009 Gear Goggles",42,3,137},
 {"557059780","Gold Mechaknight Mantle",44,3,137},
 {"53466788","Flying Meteor",8,3,137},
 {"144506058","Pirate Chicken",8,3,138},
 {"563291875","Festive Traffic Cone",8,3,138},
 {"557060334","Futurevision Green Gaze",42,3,138},
 {"27319532","RobloTim's Sagehen",8,3,138},
 {"19112220","Mr. Chompers",8,3,139},
 {"94248837","Skull and Crossbones Fedora",8,3,139},
 {"149591908","CotM: March Chicken Pot Pi",8,3,139},
 {"190247723","Bombastic Shutter Shades",42,3,139},
 {"293316227","Bombastic Boa",43,3,140},
 {"108830165","Pastel Guardia",8,3,140},
 {"1974902858","Onyx Emperor Of The Sky Crown",8,3,140},
 {"116770724","Robot Baseball Cap",8,3,140},
 {"27858204","Rocketman",8,3,141},
 {"53055197","Mystical Techno Sand Walker",8,3,141},
 {"66303576","Autumn Wizard",8,3,141},
 {"1532389","Invisible Egg of Shadow",8,3,141},
 {"271015669","Bucket of the Sea",8,3,142},
 {"93723594","Yellow Bucket Hat",8,3,142},
 {"29532608","Furious Master Shen",42,3,142},
 {"51243261","Fortune Teller",8,3,143},
 {"52554739","Kuddly Kraken",8,3,143},
 {"2180163807","Gadgets Bandolier",45,3,143},
 {"25740835","Comrade",8,3,143},
 {"24485058","Brighteyes' Pink Egg of Anticipation",8,3,144},
 {"332772333","Korblox Ice Crown",8,3,144},
 {"50943378","10 Lives",43,3,144},
 {"878912595","Sleepy Pink Raccoon",8,3,144},
 {"38971471","Telamon's Mystery Donuts",8,3,145},
 {"30328933","Noob Attack: Energy Crisis",8,3,145},
 {"136789842","Penguin Friend",44,3,145},
 {"67250704","Peppermint Headphones",8,3,145},
 {"96080771","Halloween 2012 Top Hat",8,3,146},
 {"133553782","The Reaper's Claw",8,3,146},
 {"164174205","Patriot Locator Top Hat",8,3,146},
 {"536826524","Loch Ness Monster Cap",8,3,146},
 {"5207053","White Witch Hat",8,3,147},
 {"568918670","Santa Headrow",44,3,147},
 {"182774739","Halloween Top Hat",8,3,147},
 {"181354245","Skull of Robloxians Past",8,3,147},
 {"63700646","The King's Steward",8,3,148},
 {"162069243","Classy ROBLOX Bow Tie",43,3,148},
 {"28039679","One Star General's Beret",8,3,148},
 {"136172584","Turkey Shoulderfriend",44,3,148},
 {"52464382","Dino Jaw Crown",8,3,149},
 {"56944284","Summer Sophistication",8,3,149},
 {"63695803","Scythe Sayer",8,3,149},
 {"928908332","Black Iron Commando",42,3,149},
 {"27171057","Noob Attack: Ninja Nuisance",8,3,150},
 {"102623976","Master Incinerator",8,3,150},
 {"1098277","Santa Hat",8,3,150},
 {"10630526","I Heart Mom Sign",8,3,150},
 {"1225163762","Platinum Eye",8,3,151},
 {"1483632","Bluesteel Viking Helm of Infinite Pillage",8,3,151},
 {"327318111","Icy Blue Viking Helm of Frozen Victory",8,3,151},
 {"45093148","Jazzy Gentleman",8,3,151},
 {"22547636","Head Extension",8,3,152},
 {"277861858","1337 Gaming Headset",8,3,152},
 {"51353061","Art Tie",43,3,152},
 {"493489234","Chicken Fried Sunglasses",42,3,152},
 {"416832414","Ermine Cloak",44,3,153},
 {"181644522","Scary Bloxxing Pumpkin",8,3,153},
 {"38248947","Knittin' Chicken",8,3,153},
 {"153474594","Violet Equinox",41,3,153},
 {"61894723","Dare Devil Helmet",8,3,154},
 {"583153791","Sparkle Time Santa Hat",8,3,154},
 {"50453968","Mr. Rabbit",8,3,154},
 {"327319628","Candy Crusher",44,3,155},
 {"395201780","Amethyst Vision Visor",42,3,155},
 {"1082932","Traffic Cone",8,3,155},
 {"204490997","Phoenix Winged Knight Helmet",8,3,155},
 {"313544522","Mysterious Witch Pumpkin",8,3,156},
 {"503947022","Putrid Green Head in A Jar",8,3,156},
 {"52555336","Flora",8,3,156},
 {"172307790","Trashy Hat",8,3,156},
 {"1213428661","Portrait of a Hero on a Snow Day",47,3,157},
 {"1744048439","Chartreuse Periastron Crown",8,3,157},
 {"73151254","Zombie Fiend",8,3,157},
 {"10072631","The Earth",8,3,157},
 {"53041013","Grand Master Knight",8,3,158},
 {"44014154","Steampunk Kilty McJig",8,3,158},
 {"62150694","Winged Helm of the Northern Brothers",8,3,158},
 {"128158439","Back to School for N00bs",8,3,158},
 {"78002486","Aluminum Recycled Bowler",8,3,159},
 {"8331190","Cheezburger: The Complete History",8,3,159},
 {"68259924","Winter Bowler",8,3,159},
 {"583651344","Portrait of a Hero on a Tropical Vacation",47,3,159},
 {"69938945","Pocket Top Hat",8,3,160},
}

end,
 ["CCOfficialCopyData04"]=function()
return {
 {"1136590","Reading Textbook",8,3,160},
 {"62729995","Crazed Viking",8,3,160},
 {"417456880","Lady Liberty Headphones",8,3,160},
 {"155504507","Robot Wizard",8,3,161},
 {"52544038","Brontosaurus Shades",42,3,161},
 {"557058485","Gold Mechaknight Wings",46,3,161},
 {"97926163","King of the Sea Folk",42,3,161},
 {"1320952795","Crown Of the Overseer Overlord",8,3,162},
 {"124727442","Canute the Great",8,3,162},
 {"52462233","Summer Hat",8,3,162},
 {"69434631","Order of the Raven Hood",8,3,162},
 {"29532225","Black Lightning",8,3,163},
 {"137714292","Angry Snowman Head",8,3,163},
 {"63245697","Sorcerer's Top Hat",8,3,163},
 {"80273693","Nordic Conqueror",8,3,163},
 {"50943435","Hypnobot",8,3,164},
 {"52491335","Desert Special Ops",8,3,164},
 {"17614445","Hollywood Sign",8,3,164},
 {"1048037","Bighead",8,3,164},
 {"153962038","Xanwood Bunny Ears",8,3,165},
 {"362081939","Living Art: A New President",43,3,165},
 {"85157065680913","Winter Top Hat",8,3,165},
 {"52502129","Dare Devil",8,3,165},
 {"133553667","Bat O' Lantern",8,3,166},
 {"233609363","Steampunk Bunny",8,3,166},
 {"243854211","Crimsonwrath Guardia",8,3,166},
 {"45941295","Gnome",8,3,167},
 {"114385449","Radioactive Robot",8,3,167},
 {"553723613","Shinestone Eyes: Ruby Radiance",42,3,167},
 {"80274859","Knight King",8,3,167},
 {"489171096","Bombastic Swordpack",46,3,168},
 {"1536054971","Eggs Bandolier",45,3,168},
 {"60115725","Cool Story Bro Tie",43,3,168},
 {"23658148","Improved Solar System",8,3,168},
 {"32278866","Ronald McCenturion",8,3,169},
 {"1173851","Halloween Santa Hat",8,3,169},
 {"116778440","Firestarter Sunshades",42,3,169},
 {"183834442","Lava Monster",8,3,169},
 {"51353085","Game Over",8,3,170},
 {"212971414","Neon Green Equinox",41,3,170},
 {"26018282","Das Deutschlandlied",8,3,170},
 {"119095672","Striped Red Fedora",8,3,170},
 {"10749130","Yellow Dealy Boppers",8,3,171},
 {"387254823","Fabulous Ladies Hat",8,3,171},
 {"273968642","Sparkle Time Yum Phones",8,3,171},
 {"157361023","Inspector Catpunk",8,3,171},
 {"100931472","Zip it!",8,3,172},
 {"152187346","Piano Man Bowler",8,3,172},
 {"232503325","Rainboa",43,3,172},
 {"439942445","Blue Sleepy Koala",44,3,172},
 {"51243161","Captain Jupiter",8,3,173},
 {"27052155","Cyborg Soldier",8,3,173},
 {"134822899","Light Student",8,3,173},
 {"24125295","Living Art: Abstract",43,3,173},
 {"52489004","Lone Spaceman",8,3,174},
 {"113329705","Thrift Shop Fedora",8,3,174},
 {"69344020","Fashionable Contraption",8,3,174},
 {"51245193","Great White Warrior",8,3,174},
 {"37820239","Pumpkin Necklace",43,3,175},
 {"55702704","White Wolf of the North",8,3,175},
 {"97926101","Gigantohorns",8,3,175},
 {"40892523","Master Sergeant",8,3,175},
 {"26421468","Noob Attack: Ray Gun Rumble",8,3,176},
 {"139618317","Sk12r Boi",8,3,176},
 {"81688937","1337 Cyber Assassin",8,3,176},
 {"125378514","Silver Snake Fedora",8,3,176},
 {"48078122","McBrighteyes Shamrockin' Headphones",8,3,177},
 {"63707964","Batty Shades",42,3,177},
 {"27171229","Roblox Headphones",8,3,177},
 {"114706745345742","Frosty Fedora",8,3,178},
 {"155504056","Lady May Day",8,4,263},
 {"74174970","Magma Realm Mage",8,4,263},
 {"60331861","Dark Soldier of SQL",8,4,264},
 {"60039346","Lightning Tie",43,4,264},
 {"134087662","Sapphire Vision Visor",42,4,265},
 {"33873132","Gilded Warrior",8,4,266},
 {"131311248","Dark Tidings",8,4,266},
 {"15929967","Blue Plaid Fedora",8,4,267},
 {"12314312","Harold",8,4,268},
 {"57612224","Flora's Knight",8,4,268},
 {"74970701","Submarine Commander",8,4,269},
 {"28502997","Golden Bow Tie",43,4,269},
 {"18482382","Evil Vizer",8,4,270},
 {"58419365","Super HypnoGoggles",42,4,271},
 {"202073256","Crazy Styles Cap and Shades",8,4,271},
 {"11821652461","Queen's Winter Tiara - Mariah Carey",8,4,272},
 {"31839042","The Keymaster",8,4,273},
 {"3210243135","Emerald Valk Shades",42,4,273},
 {"101008467","Profit Vision Goggles",42,4,274},
 {"3210189360","Crimson Periastron Crown",8,4,275},
 {"65417509","Level Up Troll - Level Up Prize",8,4,275},
 {"41453045","Tree Master",8,4,276},
 {"14861078","Iceworld Smuggler",8,4,276},
 {"31149956","Hot Pink Fabergé Egg",8,4,277},
 {"62718789","Dark Dragon Lord",8,4,278},
 {"26020654","Masked Hood of the Truest Seer",8,4,278},
 {"155671106","Rusted Steampunk Pirate",8,4,279},
 {"25609915","Kung Fu Soldier",41,4,280},
 {"64511877","Steamroller",8,4,280},
 {"19264489","LOL Santa",8,4,281},
 {"190247659","Bluesteel Shutter Shades",42,4,281},
 {"52564187","Black Magic Top Hat",8,4,282},
 {"185894927","Starlet Disguise",43,4,283},
 {"10748238","Heat Vision Goggles",42,4,283},
 {"8798254","Fishes Are Friends Not Food",8,4,284},
 {"105341547","Blizzaria Warlock",8,4,285},
 {"28672561","Star Pupil",8,4,285},
 {"44561035","Desert Warrior",8,4,286},
 {"69434624","Dark Hooded Assassin of the All Seeing Order",8,4,287},
 {"67250863","Santa Chimney Top Hat",8,4,287},
 {"147974365","Mardi Gras Jester",8,4,288},
 {"147986375","Space Trojan",8,4,288},
 {"61904706","Oceanic Guard Helmet",8,4,289},
 {"64485985","Spider Shoulder Friend",44,4,290},
 {"64570331","Patriot Vision",42,4,290},
 {"24487396","O Canada",8,4,291},
 {"18213609","Niagara Falls",8,4,292},
 {"51245277","Violet Sneaking Slytherer",8,4,292},
 {"46363291","For the Ages: George Washington",8,4,293},
 {"1285300","Failed Proofs of the Riemann Hypothesis",8,4,293},
 {"62682888","Metal Cthulhu Minion",8,4,294},
 {"53429817","Courageous Warrior King",8,4,295},
 {"9910514","Treehugger Visor",8,4,295},
 {"166896278","Bacon Crown",8,4,296},
 {"64499327","Dark Sorcerer",8,4,297},
 {"402303026","Lightning Cobalt Pauldrons",44,4,297},
 {"44522568","Steampunk Cadet",8,4,298},
 {"133360542","Zombie Headrow",44,4,299},
 {"97852226","Robopunk",8,4,299},
 {"111903124","Classy Classic",8,4,300},
 {"44856567","Danger's Minion",8,4,300},
 {"68358746","Neon Trihawk",41,4,301},
 {"82331895","Soldier Of The Fade",8,4,302},
 {"1532390","Bombastic Egg of Annihilation",8,4,302},
 {"2257539462","Honored Redcliff Crown",8,4,303},
 {"295456141","Lost Boy of Summer Hair",41,4,304},
 {"51242846","Cardboard Dino",8,4,304},
 {"62679779","A Dark Omen",42,4,305},
 {"321570597","White Beanie with Rainbow Hair",8,4,305},
 {"113329394","Desert Airbreather",42,4,306},
 {"136803374","Cyanime Super Star",41,4,307},
 {"140479922","Noob Locator Top Hat",8,4,307},
 {"67312131","Studded Trucker Hat",8,4,308},
 {"161212509","Nightvision Holoscope",42,4,309},
 {"17450053","Sinister P.",8,4,309},
 {"27319496","Magented Masked Saboteur",8,4,310},
 {"51242770","Bam",43,4,311},
 {"76063064","The Reckoner",8,4,311},
 {"241542424","Friendly Fedora",8,4,312},
 {"46353878","In Her Majesty's Service",8,4,312},
 {"18482375","Cleopatra",41,4,313},
 {"105340931","Crazy Spiked Hood",8,4,314},
 {"143627212","CotM: January Camo Chicken",8,4,314},
 {"121260788","Steam of Columbia",42,4,315},
 {"19027209","Perfectly Legitimate Business Hat",8,4,316},
 {"46363684","Naval Vet",8,4,316},
 {"323476145","Purple Unicorn Knit",8,4,317},
 {"14129301","Xenotargeting Oculus",42,4,317},
 {"120756377","Redcliff Headphones",8,4,318},
 {"243773554","Fancy Purple Hat",8,4,319},
 {"66747287","Tiny Elf Hat",8,4,319},
 {"207158727","Gentleman Tyrannosaurus",8,4,320},
 {"2316681099","Blue Chrome Glasses",42,4,321},
 {"14817131","Outlawed Vampumatiger Hybrid",8,4,321},
 {"66303534","Thanksgiving Parade Balloon 2011: Fried Turkey Tel",8,4,322},
 {"162592142","Portrait of a Hero at Carnival",8,4,323},
 {"100932762","Cyberforce Detective",8,4,323},
 {"55617090","Space Lulz",8,4,324},
 {"52539791","Paranoia Attack",42,4,324},
 {"154414843","Earth Day Cowboy",8,4,325},
 {"93716784","Jack O' The Mist - A Target Exclusive",8,4,326},
 {"154414805","Cardboard Bowler",8,4,326},
 {"45940736","ROBLOX Drill Sergeant",8,4,327},
 {"135470884","Cyan Equinox",41,4,328},
 {"115300683","Midnight Top Hat",8,4,328},
 {"54528375","Shady Shades",42,4,329},
 {"57790413","League of the Minotaur",8,4,329},
 {"153689274","Golden Cloak Of Heroic Adventures",8,4,330},
 {"22960112","Touched by Lightning",8,4,331},
 {"53920070","Dancing Strawberry",8,4,331},
 {"6837513","Red Hat of the Orient",8,4,332},
 {"148834245","Pie Knit",8,4,333},
 {"36883659","Green Submarineman",8,4,333},
 {"164204164","Noob Attack: Venomshank Vengeance",8,4,334},
 {"134087261","Gold Visor",42,4,335},
 {"68352624","Da Money",8,4,335},
 {"1139753","Chemistry Textbook",8,4,336},
 {"11441821","Hedge Wizard's Hat",8,4,336},
 {"16598538","Hallowreaper",8,4,337},
 {"153955806","Hip-Hop Bunny",8,4,338},
 {"5161514","Hockey Mask",42,4,338},
 {"16158562","Sir Burnsalot",8,4,339},
 {"16744173343","Vault Glider Wings",46,4,340},
 {"94266158","Unorthodox Pot of Gold",8,4,340},
 {"335134238","Living Art: Number Four",43,4,341},
 {"124726369","Emerald Clawed One",8,4,341},
 {"116777969","Captain Y. S. Boat",8,4,342},
 {"80293435","Twisted Darkling",8,4,343},
 {"153059612","The Darkest Alchemist Faceplate",8,4,343},
 {"67995863","Tropical Holiday Shoulder Bird",44,4,344},
 {"1191109087","Portrait of a Hero on Thanksgiving",47,4,345},
 {"90716909","Supreme Dark Mage",8,4,345},
 {"321345425","Dance Police",8,4,346},
 {"52504099","Kitty Monster",8,4,347},
 {"286511631","Overseer Hooded Cloak",8,4,347},
 {"9255011","Silverthorn Antlers",8,4,348},
 {"63993845","Raven Lightning Hood",8,4,348},
 {"64508973","Great Northern Conqueror",8,4,349},
 {"362029470","Bombastic Scary Hood",8,4,350},
 {"27296626","Beat Blasters",8,4,350},
 {"67200745","St. Nick's Leisure Wear",8,4,351},
 {"158066632","Tea Cup",8,4,352},
 {"23301644","Knife-Haired Monster",8,4,352},
 {"118279832","ROBLOX Hexagon Headphones",8,4,353},
 {"108829742","Frog Beanie",8,4,353},
 {"201970142","Super Shimmer Shine Hat and Glasses",8,4,354},
 {"71499557","Slithering Slayer",8,4,355},
 {"264984497","American Eagle",8,4,355},
 {"170893265","Order of the Ruby Dragon",8,4,356},
 {"58789949","Cyan Top Hat of the Frozen North",8,4,357},
 {"2588169261","Lost Boy of Winter",41,4,357},
 {"45201887","Serpent's Servant",8,4,358},
 {"183834762","Cool Bones",8,4,359},
 {"111904118","Azure Arcanist",8,4,359},
 {"179547632","Orinthian Cape",46,4,360},
 {"445116836","American Warrior: White Hot Fury",44,4,360},
 {"23300068","Banana Crown",8,4,361},
 {"356210746","Futurevision Eye Patch",42,4,362},
 {"95245137","Pumpkin Headrow",44,4,362},
 {"16853477","Canadian Thanksgiving Hat",8,4,363},
 {"124753681","Silver Helmed Hero",8,4,364},
 {"10159610478","8-Bit HP Bar",8,4,364},
 {"118277164","Laser Beam Mohawk",41,4,365},
 {"74175056","Decorated Soldier",8,4,365},
 {"143635868","Ice Monster",8,4,366},
 {"162067330","The Sleepy Elder God",8,4,367},
 {"49939639","Frank",8,4,367},
 {"36883922","Champion of Azurewrath",8,4,368},
 {"64507797","Dark Northern Conqueror",8,4,369},
 {"17238307","Noramros the Hero's Hero",8,4,369},
 {"68358679","Dark Lord",42,4,370},
 {"69939573","Dark Minion",8,4,371},
 {"564449640","Beautiful Hair for Beautiful Space People",41,4,371},
 {"69486761","Seein' Stars + Stripes",42,4,372},
 {"32348239","Lost World Paragon",8,4,372},
 {"32203846","Knight of Swift Approaching Destiny",8,4,373},
 {"68352536","Blue Spartan of the Future",8,4,374},
 {"37747682","Brighteyes' Halloween Leftovers",8,4,374},
 {"53918608","Dancing Apple",8,4,375},
 {"22823649","Kindergarten Cop",8,4,376},
 {"16984917","Gearloose Goggles",42,4,376},
 {"25609906","Living Art: The Scream",43,4,377},
 {"16899436","Boo Visor",8,4,377},
 {"321353278","Living Art: Psychadelic Pop Art",43,4,378},
 {"46158937","Heartbreaker Shades",42,4,379},
}

end,
 ["CCOfficialCopyData05"]=function()
return {
 {"136172656","Angry Pilgrim",8,4,379},
 {"13476999","Rusty McBucketton",8,4,380},
 {"113332841","Red Illusion Fedora",8,4,381},
 {"53898421","King Poseidon's Crown",8,4,381},
 {"141740195","Sleepy Puppy",8,4,382},
 {"106712830","Rooster Foot Soldier",8,4,383},
 {"9254521","Black Paintball Mask",42,4,383},
 {"151327351","Purple Crystal Circlet",8,4,384},
 {"386663459","Violet Spring Butterfly Wings",46,4,384},
 {"28276664","The Reaper",8,4,385},
 {"102618797","DJ Remix's Goldphones",8,4,386},
 {"78621687","Timelord",8,4,386},
 {"259425258","Overseer Oversleeper",8,4,387},
 {"549058243","Golden Specttofocals",42,4,388},
 {"10351018","Black Iron Warhelm of Pwnage",8,4,388},
 {"61458403","Palm Tree Sunglasses",42,4,389},
 {"402303179","Fool of the Federation",8,4,389},
 {"330295337","Frozen Swordpack Crown of the Northern Tundra",8,4,390},
 {"89611341","Founding Fathers' Tricorn",8,4,391},
 {"148816890","Upside Down Cherry Pie",8,4,391},
 {"55610781","Knight of the Night",8,4,392},
 {"16733641790","Vault Commando",8,4,393},
 {"17363660","Golden Gate Bridge",8,4,393},
 {"81688955","Silver Drake of the Light",8,4,394},
 {"192465416","Winged Headphones of Beautiful Music",8,4,395},
 {"11647212","Robotron 9000",8,4,395},
 {"904541305","Portrait of a Hero Camping",47,4,396},
 {"140469106","2014 Shades",42,4,396},
 {"130106618","Virtual BLOXcon Top Hat",8,4,397},
 {"102613165","Black Sun's Zenith",8,4,398},
 {"74937900","Crimson Catseye Top Hat",8,4,398},
 {"24123924","General Turtle",8,4,399},
 {"62152671","Poison Horns",8,4,400},
 {"20044751","2010 Party Cap",8,4,400},
 {"61901074","Abraham Dusek",8,4,401},
 {"51245692","King of New Calclica",8,4,401},
 {"317590827","Neon Pink Pirate Patch",42,4,402},
 {"74937568","Irish Gentleman",8,4,403},
 {"60674719","Dark Wolf",8,4,403},
 {"362082707","Rainbow Lost Boy",41,4,404},
 {"26421759","Lei Day 2010",43,4,405},
 {"1016144971","Evil Hatbot",8,4,405},
 {"209983989","YOLO Sombrero",8,4,406},
 {"327318670","Blue Top Hat with White Band",8,4,407},
 {"87967152274203","Real Scorching Frost Stunnas",42,4,407},
 {"22432795","Red Mardi Gras Mask",42,4,408},
 {"46363048","Ultracrimson Time Lord",8,4,408},
 {"55224996","Starry Eyed Shades",42,4,409},
 {"41452381","Winter Warrior",8,4,410},
 {"153028011","Cool Snowbunny",8,4,410},
 {"218674480","Shocked Retro Robot Head",8,4,411},
 {"121925647","8-Bit SwordPack",46,4,412},
 {"102627682","Radomir The Rogue",8,4,412},
 {"3210204459","The Hematite Eye",8,4,413},
 {"1191812","Mandrake Root",8,4,413},
 {"25555262","Pinky The Cyclops",8,4,414},
 {"1049198","ROBLOX Classic: Wizard's Hat",8,4,415},
 {"250395898","Tasteless Bow Tie",43,4,415},
 {"150182742","Awkward Locator Top Hat",8,4,416},
 {"44114352","Fireman of Yore",8,4,417},
 {"5808105","Black Tricorne",8,4,417},
 {"128207293","Copper Hat of Cents",8,4,418},
 {"4765718","The Riddling Skull",8,4,419},
 {"39247220","Steampunk Sniper",42,4,419},
 {"1560602573","DIY Headrow",44,4,420},
 {"105342986","Balthor the Sightless",8,4,420},
 {"121260372","Masked Hood of the Patriot",8,4,421},
 {"125378389","Mr. Fancy Top Hat",8,4,422},
 {"28878110","Oak Avenger",8,4,422},
 {"60115606","Flora Fighter",8,4,423},
 {"51244757","Sabretooth Leader",8,4,424},
 {"67584747","Wicked Santa",8,4,424},
 {"10628294","Mr. Quackers",8,4,425},
 {"56861526","Skull Tie",43,4,425},
 {"1034433","The Agonizingly Ugly Yellow Baseball Cap",8,4,426},
 {"22970114","Red Chill",8,4,427},
 {"55628694","Chipper Chap",8,4,427},
 {"1143116","I, LOLRUS",8,4,428},
 {"1180425924","Lord of the Fedoration",8,4,429},
 {"1374328","Teakettle Hat",8,4,429},
 {"148816843","Piephones",8,4,430},
 {"77359927","The Stranger",8,4,431},
 {"1139755","Learn to Program C++",8,4,431},
 {"1185264","Emerald Eye",8,4,432},
 {"15967494","Helm of the Ice Gods of Midgard",8,4,432},
 {"23301877","Sunflower Monster",8,4,433},
 {"40892630","Minty Fresh Fedora",8,4,434},
 {"149598968","Skull Patrick",8,4,434},
 {"101081225","Conductor's Gold Pocket Watch",45,4,435},
 {"63241985","Sk11r",8,4,436},
 {"20335699","The Adventure of the Birthday Surprise",8,4,436},
 {"280896465","Horns of the Magmawrath",8,4,437},
 {"93068184","All Seeing Necromancer",8,4,438},
 {"74214775","Valkyrie 3000",8,5,543},
 {"147983227","Alien Bird Soldier",8,5,544},
 {"112609138","Rock 'n Shades",8,5,546},
 {"47256011","Golden Samurai Lord of the Fifth House",8,5,547},
 {"32711023","Digital Ninja",8,5,548},
 {"67201116","Santa's Formal Attire",8,5,550},
 {"32278846","Mathemagician",8,5,551},
 {"63996592","Solemn Dark One",8,5,552},
 {"1081300","Golden Crown",8,5,553},
 {"60674516","The Party",42,5,555},
 {"113325481","Recycled Cardboard Top Hat",8,5,556},
 {"110891817","Dark Chocolate Top Hat",8,5,557},
 {"9470887","The Tale of EPIC DUCK",8,5,559},
 {"113329638","Steampunk Sweetheart Top Hat",8,5,560},
 {"151786902","Neon Green Beautiful Hair",41,5,561},
 {"118280164","Crimsonpunk",42,5,563},
 {"67200851","American Woman",8,5,564},
 {"63646305","Bacon Tie",43,5,565},
 {"55271090","True Patriot",8,5,566},
 {"69344084","Evil Henchman",8,5,568},
 {"177433041","Wolf Knight",8,5,569},
 {"241542617","Frozen Horns of the Dangerous One",8,5,570},
 {"145833203","<3 Fedora",8,5,572},
 {"27004138","Ancient Warrior",8,5,573},
 {"42846134","Feathered Sultan",8,5,574},
 {"98349022","Roadtrippin' Shades",42,5,576},
 {"262399119","Neon Pink Trihawk",41,5,577},
 {"51243313","Frominator",41,5,578},
 {"33172050","Naga Helm",8,5,579},
 {"136803077","Brilliant Bombastique",41,5,581},
 {"99855478","Aether Adept",8,5,582},
 {"20573103","Classic Green Mohawk",41,5,583},
 {"387254417","Crabby Bunny Cat",44,5,585},
 {"19704937","A Santa for All Seasons",8,5,586},
 {"188695491","Xanwood Fedora",8,5,587},
 {"340623941","Ninja Bandolier",45,5,589},
 {"44559754","Highfive!",8,5,590},
 {"64497156","Dwarven Healing Warrior",8,5,591},
 {"80293983","Psychedelic Top Hat",8,5,592},
 {"187845483","Neon Lights Bowler and Mustache",8,5,594},
 {"76807520","Eggcellent Shades",42,5,595},
 {"30391731","Steampunk Samurai",8,5,596},
 {"20044845","2010 New Year's Top Hat",8,5,598},
 {"89609550","The Darkest Archmage Faceplate",8,5,599},
 {"10487228860","NARS Lip Crossbody Bag 3.0",45,5,600},
 {"57033901","Ruler of the Night",8,5,602},
 {"46839229","Cheesy Top Hat",8,5,603},
 {"1051574","Tornado Hat",8,5,604},
 {"93078804","Rogue Masquerader",8,5,606},
 {"77359620","Manix Ironstench",8,5,607},
 {"46839333","Undead Sailor",8,5,608},
 {"172307617","Hat-Eating Hat",8,5,609},
 {"48395604","Crimson Sultan of 1000 Troubles",8,5,611},
 {"42847576","Igloo",8,5,612},
 {"64486485","Hooded Dragon Tamer",8,5,613},
 {"227695091","Gaelic Guardian",8,5,615},
 {"44560752","Visormetic Holoscope",8,5,616},
 {"100929831","Hazardous Waste Goggles",42,5,617},
 {"395201183","Korblox Polar Defense Helm",8,5,619},
 {"10911965","WWII General's Helmet (Limited Edition)",8,5,620},
 {"58809024","\"Like Clockwork\" Top Hat",8,5,621},
 {"25872570","O RLY?",44,5,622},
 {"26017873","8-Bit Wonder",8,5,624},
 {"250394663","Elven Princess",8,5,625},
 {"151787372","Bright Blue Porkpie",8,5,626},
 {"67200694","Humbug Tie",43,5,628},
 {"402302006","Rustlika: Punk",43,5,629},
 {"15926904","Coffee House Intellectual Imposter",8,5,630},
 {"1028720","Classic ROBLOX Viking Helm",8,5,632},
 {"187846264","Neon Chrome Glasses",42,5,633},
 {"707981077","Caveman Cloak",46,5,634},
 {"61893436","Epic Failosaurus",8,5,635},
 {"54578891","ROBLOX CS Headset",8,5,637},
 {"51243190","Bi-horned Warrior",8,5,638},
 {"7248672","Inaugural Top Hat",8,5,639},
 {"68358847","The Dark Slayer",8,5,641},
 {"17204526","Alien Death Panda",8,5,642},
 {"22547523","Horror Movie Reject",8,5,643},
 {"398674411","Black Iron Antlers",8,5,645},
 {"56935215","Bearded Beanie",8,5,646},
 {"1117739716","Halloween Formal Top Hat",8,5,647},
 {"20643329","Red Ear Flap Hat",8,5,648},
 {"295451740","Pig with Aviators",8,5,650},
 {"244097060","Maker Wrench Pack 2015",46,5,651},
 {"116776982","Ornate Headdress",8,5,652},
 {"20258994","Newton",8,5,654},
 {"64510677","Roman Flank Soldier",8,5,655},
 {"151789690","DIY Dominus Empyreus",8,5,656},
 {"878904755","Deluxe Periastron Crown",8,5,658},
 {"57134043","Vicious Fishes",8,5,659},
 {"44114473","Lightweight Top Hat",8,5,660},
 {"48039333","For the Ages: Saint Patrick",8,5,661},
 {"343585127","Overseer Collar",43,5,663},
 {"128206864","Evil Assassin from the Bleakest Timeline",8,5,664},
 {"20643315","Ice Wizard",8,5,665},
 {"22151837","Steampunk Gorilla",8,5,667},
 {"51245739","Steampunk Lincoln",8,5,668},
 {"48156452","Camera Obscura",8,5,669},
 {"250394028","Portrait of a Hero Crossing the Delaware",47,5,671},
 {"69938512","Yachting Fedora",8,5,672},
 {"91679561","Proud Knight",8,5,673},
 {"29051524","Golden Headphones",8,5,675},
 {"136777171","Holiday Bot",8,5,676},
 {"1286496","Ninja Mask of Awesome",8,5,677},
 {"16678095","Worst. Halloween Costume. Ever.",8,5,678},
 {"100928653","Atomic Neon Top Hat",8,5,680},
 {"63990657","Halloween Bat Shades",42,5,681},
 {"128158768","Flying Nightmare",46,5,682},
 {"362081769","Virtual Commando",42,5,684},
 {"26424215","LOLWHY",8,5,685},
 {"5013628","Halloween Sombrero",8,5,686},
 {"62684484","Lord of the Skeletons",8,5,688},
 {"140484519","Steampunk Bobbie",8,5,689},
 {"64489875","Gray Assassin",8,5,690},
 {"286511038","Overseer Overlord",8,5,691},
 {"116777778","Maroon Marvel",8,5,693},
 {"483899424","Cursed Korblox Pendant",43,5,694},
 {"78635484","Dark Summoning Hood",8,5,695},
 {"35246020","Pin-tastic Felt Cap",8,5,697},
 {"136758455","Business Cat",8,5,698},
 {"1193534","Halloween Lorebook One",8,5,699},
 {"51243486","Heart Shutter Shades",42,5,701},
 {"124745962","Masked Hood of the Slitherspeaker",8,5,702},
 {"140493381","Steampunk Cowboy",8,5,703},
 {"215762773","Neon Pink Shaggy",41,5,704},
 {"57028494","Royal Guard",8,5,706},
 {"42847638","Snowflake Necklace",43,5,707},
 {"67200948","Snowman Headrow",44,5,708},
 {"43704705","Griffin Warrior",8,5,710},
 {"100933335","King Of Gore",8,5,711},
 {"62139501","Brighteyes' Summer Vacation Leftovers",42,5,712},
 {"6551281","Helm of the Flashing Bolt",8,5,714},
 {"20011840","Goldenface",8,5,715},
 {"146083020","Katana Crown of the Silent Sun",8,5,716},
 {"1563352","Green Banded Top Hat",8,5,717},
 {"1037673","Jester's Cap",8,5,719},
 {"63653969","Demon Trucker",8,5,720},
 {"36883448","The Grand Pumpkin",8,5,721},
 {"158068502","Omega Rainbow Helmet",8,5,723},
 {"108147460","Deluxe Roman Helmet",8,5,724},
 {"10487204569","NARS Lip Crossbody Bag 1.0",45,5,725},
 {"21070789","Noob Attack!",8,5,727},
 {"131311508","Skeleton Lord Wizard",8,5,728},
 {"29109054","Busted Top Hat",8,5,729},
 {"55707362","Invidia- Chief Ruler of the Realm of Blessed Roots",8,5,731},
 {"163496075","Furry Rock Star Hat",8,5,732},
 {"553720598","Overseer Guardia",8,5,733},
 {"50382508","LOLEARTH",8,5,734},
 {"37754408","Stitches",8,5,736},
 {"96079286","Scythe Headphones",8,5,737},
 {"1396360","Official's Hat",8,5,738},
 {"37819478","Sinister S.",8,5,740},
 {"46839188","Pirate Luv",42,5,741},
 {"21070090","Servant of the Secret Fire",8,5,742},
 {"49048816","Egypt's Greatest Ruler",8,5,744},
 {"98348459","Laser Spec Ops Goggles",42,5,745},
 {"27309800","Epic Duck Racer",8,5,746},
 {"1744356057","Portrait of a Hero at the Beach",47,5,747},
 {"41312638","Forgotten King",8,5,749},
 {"77359785","Warrior of the Third Eye",8,5,750},
 {"93119240","Tracer Shades",42,5,751},
 {"63995612","Weekend Warrior",42,5,753},
}

end,
 ["CCOfficialCopyData06"]=function()
return {
 {"62134823","Gadgetron 2700",8,5,754},
 {"67995931","8-Bit Fedora",8,5,755},
 {"1492181189","Portrait of a Hero at the Colosseum",47,5,757},
 {"48607845","Robot Luv",43,5,758},
 {"31313697","Captain Universe",8,5,759},
 {"1086814","Blue Snipers Visor",8,5,760},
 {"122276806","Macaw Shoulder Friend",44,5,762},
 {"15432399","Feared Skull of All Eternity's Doom",8,5,763},
 {"100932833","Dark Warrior",8,5,764},
 {"113328574","Magical Mystery Hat",8,5,766},
 {"53420165","Zeppelin Top Hat",8,5,767},
 {"52456325","Dragon Tamer",8,5,768},
 {"64508400","Monster Slayer",8,5,770},
 {"2470750640","Infernal Undead Immortal Sword",46,5,771},
 {"62129759","Stones of History",8,5,772},
 {"131310899","Bewitching Amphibian",44,5,773},
 {"77359723","Dark Masquerade",8,5,775},
 {"25687227","LOLHOW",8,5,776},
 {"17696983","Korblox Chosen",8,5,777},
 {"10159600649","8-Bit Royal Crown",8,5,779},
 {"158066212","Portrait of a Hero in the Alps",47,5,780},
 {"174794851","Spiked Fedora",8,5,781},
 {"76698522","Bunny Brigade",8,5,783},
 {"156485890","Korblox Ice Crystal Circlet",8,5,784},
 {"119916756","Royal Faerie Wings",46,5,785},
 {"15318156","Hotdog Head",8,5,787},
 {"21719280","Ronald McNinja",41,5,788},
 {"38322945","Ramblin' Man",8,5,789},
 {"1081239","Bucket",8,5,790},
 {"32861090","Ancient Etruscan Warrior",8,5,792},
 {"158068446","Platinum Pirate Headphones",8,5,793},
 {"32204217","Hammerhead on your Head",8,5,794},
 {"130106467","Virtual BLOXcon Headphones",8,5,796},
 {"258183582","When Animals Attack: Tiger Tussle",8,5,797},
 {"128160626","Firebrand Wings",46,5,798},
 {"241671482","Disco Time Bowler",8,5,800},
 {"6548058","Thought Fortress",8,5,801},
 {"50943405","Princess Top Hat",8,5,802},
 {"236398601","Bright Star Top Hat",8,5,803},
 {"187845028","Arctic Wanderer",8,5,805},
 {"169284783","Hot Jams Headphones",8,5,806},
 {"321570401","Nuclear Sombrero",8,5,807},
 {"241671883","Sparkle Time Chicken",8,5,809},
 {"9254254","Rubber Duckie",8,5,810},
 {"62742199","Master General",8,5,811},
 {"89624140","Shady Business Hat",8,5,813},
 {"31313617","Panspectrum Digital Noobfinders",42,5,814},
 {"1082936","Floppy Fish",8,5,815},
 {"39998453","Desert Ninja",8,5,816},
 {"162374695","Mayor of Summer",8,5,818},
 {"20980122","Burning Otaku, the Firesouled",41,5,819},
 {"67200777","Holly Jolly Bow Tie",43,5,820},
 {"55615103","Rakar The Dangerous",8,5,822},
 {"71499591","Magical Merlin's Cap",8,5,823},
 {"97926244","Notable Bowler",8,5,824},
 {"63994749","Hazardous Material Headphones",8,5,826},
 {"110892321","London BLOXcon Black Fedora",8,5,827},
 {"63993237","Cardinal Fedora",8,5,828},
 {"162372650","LOL Moon",8,5,829},
 {"17450902","Uncle Zom's Hat",8,5,831},
 {"24941896","Norseman",8,5,832},
 {"23634704","Ornate Valkyrie",8,5,833},
 {"96678436","Bolt Brain",8,5,835},
 {"20945145","The Raven",44,5,836},
 {"30378927","Vlad the Impaler, V",8,5,837},
 {"61771419","Twilight Emperor",8,5,839},
 {"147971190","King of Mardi Gras",8,5,840},
 {"250405532","Gilded Wings of Glory",46,5,841},
 {"44114719","Peacock Fedora",8,5,842},
 {"57476524","Roblox Rally 2011 Top Hat",8,5,844},
 {"357832740","Overseer Armor Pauldrons",44,5,845},
 {"64498308","Elvish Hood",8,5,846},
 {"146082964","Coolest Founding Father",41,5,848},
 {"42847619","New Sheriff in Town",8,5,849},
 {"17735371","Goldbot Goldbot",8,5,850},
 {"16171848","Collector's Item",8,5,852},
 {"153027826","Intergalactic Bunny",8,5,853},
 {"158068171","America's Steampunk Crown",8,5,854},
 {"71484109","Mo' horns Helmet",8,5,856},
 {"483306493","Overseer All-Seeing Pendant",43,5,857},
 {"42781810","Holly Jolly Top Hat",8,5,858},
 {"35685137","Brass Top Hat",8,5,859},
 {"162066057","Adurite Antlers",8,5,861},
 {"467134564","Silver Cyborg Face Gear",42,5,862},
 {"37819953","Robot Costume",8,5,863},
 {"40893248","Bejeweled Necklace",43,5,865},
 {"48607745","Mighty Ruler of Dragon's Fire",8,5,866},
 {"133560053","Zombie Shedletsky",8,5,867},
 {"236399087","Steampunk Pirate Captain",8,5,869},
 {"82332313","Rainbow Equinox",41,5,870},
 {"33615415","Picklace",43,5,871},
 {"63690289","Lord Evil",8,5,872},
 {"178393560","Gentleman Penguin",8,5,874},
 {"52541563","Mischievous Raccoon",42,5,875},
 {"64559537","Crimsonwrath",8,5,876},
 {"145310594","Sparkle Time Cheese Hat",8,5,878},
 {"89609498","Prosperous Gent",8,5,879},
 {"19399000","Orange Goggles",42,5,880},
 {"42847558","Guitar Glasses",42,5,882},
 {"96079316","Monster Hat",8,5,883},
 {"16725702","Wicked Top Hat",8,5,884},
 {"28455752","Dr. Eightball",8,5,885},
 {"134086163","Chrome Glasses",42,5,887},
 {"102631634","Astraeus",8,5,888},
 {"63990268","Crown of Autumn Laurels",8,5,889},
 {"102633300","The Empress' Guard",8,5,891},
 {"28278529","Dancing Banana",8,5,892},
 {"50430316","Earthphones",8,5,893},
 {"209983860","Square Waffle Top Hat",8,5,895},
 {"63994465","Halloween Headrow 2011",44,5,896},
 {"51352999","Epic Face Tie",43,5,897},
 {"136803120","Forest Emerald Crest",8,5,898},
 {"60674654","Fire Fighter",8,5,900},
 {"35685368","Scorpion Pendant",43,5,901},
 {"49763737","Rockstar Disguise",8,5,902},
 {"2222728373","Ruler of Light",8,5,904},
 {"22499928","Ultraman",8,5,905},
 {"47256194","Legend of the Four Winds",8,6,1050},
 {"253153907","Beach House Fedora",8,6,1053},
 {"1743932756","Dice Crown",8,6,1055},
 {"116777149","Watermelon Helm",8,6,1058},
 {"462220417","Fire Wizard",8,6,1060},
 {"77359855","Desert Scout",8,6,1063},
 {"134087578","Laser Blue Riding Hood",8,6,1065},
 {"1532385","Cracked Egg of Pwnage",8,6,1068},
 {"74938783","Captain Greenshanks the Lucky",42,6,1070},
 {"1081240","Got Milk Visor",8,6,1073},
 {"60662873","Eyephones",8,6,1075},
 {"149594188","Rainbow Hatbot",8,6,1078},
 {"191102109","Green Glowphones",8,6,1080},
 {"30380922","Bling Clock",43,6,1083},
 {"63992958","Blue Jay Fedora",8,6,1085},
 {"2606191948","Gingerbread Immortal Sword",46,6,1088},
 {"29716461","Sophisticated Seagull",8,6,1090},
 {"34394424","Sir Gideon, the Sinister",8,6,1093},
 {"1081392","Police Sergeants Cap",8,6,1095},
 {"319655275","Undersmeller Major General",8,6,1098},
 {"1098273","Vegetable Hat",8,6,1101},
 {"25306182","LOLHOO",8,6,1103},
 {"23301616","When Animals Attack : Gorilla Grievance",8,6,1106},
 {"343585234","Periastron Crown",8,6,1108},
 {"22547617","The Crown of Nachos",8,6,1111},
 {"23551803","When Animals Attack : Shark Situations",8,6,1113},
 {"259425017","Masked Hood of the Midsummers Night Rogue",8,6,1116},
 {"63997108","Halloween Headphones",8,6,1118},
 {"64496525","Master of Swordermonies",8,6,1121},
 {"24533767","Poseidon",8,6,1123},
 {"1213029","Happy 100K Day",8,6,1126},
 {"70437291","The Devil's Cowboy",8,6,1128},
 {"7622285","Blue Hat of the Orient",8,6,1131},
 {"867827055","8-Bit Dark Horns of Pwnage",8,6,1133},
 {"293316320","Crimson Shaggy",41,6,1136},
 {"383507353","Gold 8-Bit Headphones",8,6,1138},
 {"67584629","Mauve Visor",8,6,1141},
 {"162066176","Adurite Fedora with Black Iron Accent",8,6,1144},
 {"69434797","Kronoboss",8,6,1146},
 {"5013615","Sapphire Eye",8,6,1149},
 {"2316714645","Blue Sparkle Time Bandana",42,6,1151},
 {"74891367","Smart Chocolate Cap",8,6,1154},
 {"12314127","Geisha Hair",41,6,1156},
 {"1532388","Legendary Egg of Gygax",8,6,1159},
 {"1172161","The Bluesteel Bathelm",8,6,1161},
 {"64559858","All Hallows Warrior",8,6,1164},
 {"306968119","Dark Skeleton Crown",8,6,1166},
 {"182640918","Sinister Q.",8,6,1169},
 {"1744068357","Horns of Frozenfaic",8,6,1171},
 {"34871016","Dark Magic Top Hat",8,6,1174},
 {"16598444","Purple Bow Tie",43,6,1176},
 {"31107926","ROBLOX Tie",43,6,1179},
 {"74215671","Squid Overlord",8,6,1181},
 {"53524217","Lock N Key Necklace",43,6,1184},
 {"259423513","Bluesteel Bucket",8,6,1186},
 {"20573098","The Bribe",8,6,1189},
 {"31149244","Golden Fabergé Egg of Hivemind",8,6,1192},
 {"182774911","Brain Power Top Hat",8,6,1194},
 {"18015896","Black Crisis",8,6,1197},
 {"188668491","CotM: November Football Fowl",8,6,1199},
 {"62332732","Sheriff Wilson",8,6,1202},
 {"439941904","Orange Shaggy",41,6,1204},
 {"22597302","Oven Monster",8,6,1207},
 {"90821356","Dangerous Brain Infecting Parasite",8,6,1209},
 {"146082923","Energy Crown of the Farthest Universe",8,6,1212},
 {"13416321","Mrs. Tentacles",8,6,1214},
 {"835066252","Immortal Sword: Burning Embrace",46,6,1217},
 {"117411380","Ruby Shades",42,6,1219},
 {"17173665","Dr. Elephant",8,6,1222},
 {"48039287","St Patrick's Fedora",8,6,1224},
 {"298071907","Ceremonial Guard of the Duke of the Federation",44,6,1227},
 {"23301787","Laser Red Riding Hood",8,6,1229},
 {"192562352","New Years Doge",8,6,1232},
 {"11297766","Orange Ninja Headband of All Earth's Fire",8,6,1234},
 {"16954107","Viridian Hood",8,6,1237},
 {"33384642","Epic Smiley",8,6,1240},
 {"22157580","Mr. Mountain",8,6,1242},
 {"6552812","Golden Top Hat of Bling Bling",8,6,1245},
 {"35685322","Sundae Best",8,6,1247},
 {"293318274","Sapphire Crystal Circlet",8,6,1250},
 {"250394595","When Animals Attack: Elephant Aggression",8,6,1252},
 {"31313130","Sniper Relay Helmet",8,6,1255},
 {"1184599","The Necrobloxicon",8,6,1257},
 {"1861997","Teddy Bear Hat",8,6,1260},
 {"169448080","Portrait of a Hero at ROBLOX HQ",47,6,1262},
 {"215724072","President Doge",8,6,1265},
 {"102612531","Skeleton King's Face Mask",42,6,1267},
 {"435115571","Ultimate Pink Victory",8,6,1270},
 {"46355320","Radioactive Man",8,6,1272},
 {"29532260","Space Cowboy",8,6,1275},
 {"243853512","Son of Korblox: Azurewrath King",8,6,1277},
 {"34394007","Cap'n James McSkulligan",8,6,1280},
 {"20721282","Pwnda",8,6,1282},
 {"376806474","Neon Pink Top Hat",8,6,1285},
 {"67201161","Snowflake Shutter Shades",42,6,1288},
 {"40893465","Even Eviler Jester",8,6,1290},
 {"155670995","Captain Doge",8,6,1293},
 {"16678098","I'm Secretly A Vampire, The Hat",8,6,1295},
 {"1272715","Helm of the Secret Fire",8,6,1298},
 {"18821202","Diademed Barbarian Prince",8,6,1300},
 {"87262381","Eccentric Dark Wizard",8,6,1303},
 {"46355702","Ace of Hearts",8,6,1305},
 {"286513125","Korblox Shoulder Pauldrons",44,6,1308},
 {"16954081","Visage of Mordo",42,6,1310},
 {"31252891","Skull Bandit",42,6,1313},
 {"22151798","Hat of the Week: Year of the Tiger Dragon",8,6,1315},
 {"58339489","Ye Olde Sea Captain",8,6,1318},
 {"102627528","Frost Guardian of the Frozen North",8,6,1320},
 {"135470904","Kleos Phóteinos",8,6,1323},
 {"21802141","Metal Horus",8,6,1325},
 {"71427264","Ninja Master: Dojo of Doom",8,6,1328},
 {"60115663","Something Dark Within",44,6,1331},
 {"183834914","Mr. Fancy Skeleton",8,6,1333},
 {"1609394530","Green Top Hat with White Band",8,6,1336},
 {"15054210","Tentacles Junior",8,6,1338},
 {"97852159","Alien Monarch",8,6,1341},
 {"2566018860","Blue Sparkle Time Shutter Shades",42,6,1343},
 {"226189986","Lucky Doge",8,6,1346},
 {"153955396","Doge Bunny",8,6,1348},
 {"51243302","ROBLOX Friendship Right",43,6,1351},
 {"135470963","Lime Green Shaggy",41,6,1353},
 {"30371876","Vaiobot's Moneylicious Tie",43,6,1356},
 {"78002464","Earth Rocks Shades",42,6,1358},
 {"16641209","Halloween Beanie",8,6,1361},
 {"25880554","Pin Head",8,6,1363},
 {"346675875","Fire Flash Shades",42,6,1366},
 {"477859537","BIG: Purple Banded Top Hat",8,6,1368},
 {"175134718","Blackvalk Shades",42,6,1371},
 {"1032641","Princess Hat",8,6,1373},
 {"1279019","Pink Winter Cap",8,6,1376},
 {"29283273","W1NN3R",8,6,1379},
 {"79402992","Bluesteel Sombrero",8,6,1381},
 {"63653372","Enchanted Ruler",8,6,1384},
 {"1376466","Lightbulb",8,6,1386},
 {"37238566","Robosquid",8,6,1389},
 {"163491813","Uncle Doge",8,6,1391},
 {"1138390","Geography Textbook",8,6,1394},
 {"20641998","Crimson Destiny Turban",8,6,1396},
}

end,
 ["CCOfficialCopyData07"]=function()
return {
 {"39104808","Wooly Bully",8,6,1399},
 {"108147416","Bunny Ear Fedora",8,6,1401},
 {"71499731","Wanderer Vampire Slayer",8,6,1404},
 {"32858948","Lava Reactor",8,6,1406},
 {"106709262","Timeless Top Hat",8,6,1409},
 {"125861676","Mr X",8,6,1411},
 {"154818967","Bay Area Maker Top Hat 2014",8,6,1414},
 {"102627792","The Bull",8,6,1416},
 {"60675871","Green Flash Shades",42,6,1419},
 {"16598440","Red Bow Tie",43,6,1421},
 {"43704842","Pirate Vision",42,6,1424},
 {"145833294","Lovestruck Robot",8,6,1427},
 {"51243280","ROBLOX Friendship Left",43,6,1429},
 {"147144571","Bombastic Antlers",8,6,1432},
 {"13844730","Spiked Helm of Shining Righteous Truth",8,6,1434},
 {"81688984","Illumivision Mystic",8,6,1437},
 {"172327379","Beach Ball Head",8,6,1439},
 {"54380918","Zombie Cat",8,6,1442},
 {"25308473","Eagle Warrior",8,6,1444},
 {"172309861","Purple Shaggy",41,6,1447},
 {"17138062","Flower Power",8,6,1449},
 {"1594180","Golden Teapot of Pwnage",8,6,1452},
 {"2226807244","Sparkle Time Wizard",8,6,1454},
 {"42900229","2011 New Year's Top Hat",8,6,1457},
 {"38322996","Wildcard",8,6,1459},
 {"31765091","Bharama Guardian",8,6,1462},
 {"14719555","Robber Baron Top Hat",8,6,1464},
 {"29715011","American Cowboy",8,6,1467},
 {"73151293","Elven Prince",8,6,1469},
 {"16744155285","Vault Swordpack",46,6,1472},
 {"19045610","Enraged Monkey Droid",8,6,1475},
 {"207206653","Aer Draco",8,6,1477},
 {"97078407","DJ Money",8,6,1480},
 {"138859529","Musica Infernus Dominator",8,6,1482},
 {"65417235","Azure Pinstripe Fedora",8,6,1485},
 {"8795504","Bronze ROBLOX Music Video Award",8,6,1487},
 {"82332662","Azurewrath: Lord of Destruction",8,6,1490},
 {"58438853","Ancalagon",8,6,1492},
 {"34818900","The Red King",8,6,1495},
 {"1076571965","Immortal Sword: Vlad's Lament",46,6,1497},
 {"15177020","Eyes of the Overworld",8,6,1500},
 {"259424866","Midnight Commando",42,6,1502},
 {"27724716","Stunna Shades",42,6,1505},
 {"69937602","Rock N' Roll Necktie",43,6,1507},
 {"17449580","Warthulu",8,6,1510},
 {"69344107","Crazy Crown",8,6,1512},
 {"46357082","Blue Banded Top Hat",8,6,1515},
 {"16855096","Ruby Eye",8,6,1518},
 {"14515496","General Protection Fault",8,6,1520},
 {"1609401184","Supa Dupa Fly Cap",8,6,1523},
 {"435115951","Blue Sparkle Time Bowler",8,6,1525},
 {"321346616","Neon Green Crazy Crown",8,6,1528},
 {"121260153","Red, White, and Shaggy",41,6,1530},
 {"48039359","Dr. Shamrock",42,6,1533},
 {"34818884","Nerdy Computer Necklace",43,6,1535},
 {"1743906481","Golden Crown of Warlords",8,6,1538},
 {"67571288","Glaurung the Greedy",8,6,1540},
 {"19400408","NVG360 Hawkeyes",42,6,1543},
 {"2606192523","Festive Domino Crown",8,6,1545},
 {"158068251","Collision Top Hat",8,6,1548},
 {"114385498","Redspybot",8,6,1550},
 {"16646369","Crazy Glasses",42,6,1553},
 {"164204277","Tasteless Top Hat",8,6,1555},
 {"121260018","American Commando",42,6,1558},
 {"71429414","Ninja Necktie",43,6,1560},
 {"121926643","Chicago: The Windy City",8,6,1563},
 {"3271938","Black Iron Ring of Olympia",8,6,1566},
 {"1744094169","The Scariest Hood",8,6,1568},
 {"8796225","Black Knight Helmet",8,6,1571},
 {"46354572","Classical Glory",8,6,1573},
 {"152173424","Crown of Tones",8,6,1576},
 {"115363212","The Maker Fedora",8,6,1578},
 {"135470710","Transparent Icephones",8,6,1581},
 {"139618147","Xanwood Crown",8,6,1583},
 {"105344861","Rubywrath Dragon",8,6,1586},
 {"26380828","Sinister Top Hat",8,6,1588},
 {"477860473","BIG: Silverthorn Antlers",8,6,1591},
 {"52492417","Korblox King",8,6,1593},
 {"82665932","Overseer's Eye",8,6,1596},
 {"128208025","Ultimate Victory Headband",8,6,1598},
 {"244160357","Copper Steampunk Top Hat",8,6,1601},
 {"188703010","Doge Santa",8,6,1603},
 {"52550492","Platinum and Sapphire Circlet of the Elven King",8,6,1606},
 {"298084718","Dethroned Ruler of the Universe",8,6,1608},
 {"67239941","Fuzzy Snowman Hat",8,6,1611},
 {"323419816","Glorious Pink Party Queen",41,6,1614},
 {"90994633","Scrap Metal Cap",8,6,1616},
 {"105344365","Emeraldwrath Dragon",8,6,1619},
 {"38858257","Magenta Crystal Circlet",8,6,1621},
 {"28676186","Crimson Warlord",8,6,1624},
 {"323476069","Ruby Crystal Circlet",8,6,1626},
 {"114385354","Donald P Sullivan - Gold Edition",8,6,1629},
 {"173780221","Cookie Clicker Crown",8,6,1631},
 {"18015836","Mr. Hatbot",8,6,1634},
 {"82332418","Azurewrath Duke Of Demons",8,6,1636},
 {"1744246930","Sapphire Starstone of the Federation",43,6,1639},
 {"376805952","Glorious Cyan Party Queen",41,6,1641},
 {"207207025","Crimson Thug Shades",42,6,1644},
 {"60662839","Discophones",8,6,1646},
 {"241543974","Tasteful Top Hat",8,6,1649},
 {"7636350","Supa Fly Cap",8,6,1651},
 {"220248530","Knight of the Violet Abyss",8,6,1654},
 {"154415221","Recycled Cardboard Headphones",8,6,1656},
 {"78033596","Striped Perfection",8,6,1659},
 {"362029970","Musica Frigidus Dominator",8,6,1662},
 {"169454280","Brighteyes' Top Hat",8,6,1664},
 {"315549086","Monster Bow Tie",43,6,1667},
 {"19704809","Elf Ears",8,6,1669},
 {"29410313","Benthic Deephunter",8,6,1672},
 {"1086815","Monstars Visor",8,6,1674},
 {"376805769","Neon Purple Crazy Crown",8,6,1677},
 {"40497339","Sinister King",8,6,1679},
 {"2264398","The Crown of Warlords",8,6,1682},
 {"12908164","Parallel Universe Roman Empire Centurion Helmet",8,6,1684},
 {"1513251995","Emerald Starstone of the Federation",43,6,1687},
 {"568920079","Ruby Starstone of the Federation",43,6,1689},
 {"5162497","Happy Time Magic Flower Hat",8,6,1692},
 {"19112054","DaVinci Copter",8,6,1694},
 {"193811031","Winter Conjurer",8,6,1697},
 {"22314719","Dr. Love",42,6,1699},
 {"11814935276","Karlie’s Winter Krown",8,6,1702},
 {"891980433","Immortal Sword: American Splendor",46,6,1705},
 {"17521857429","Daemonshank",46,6,1707},
 {"23301478","Chaplin",8,6,1710},
 {"35686000","Baron von Bot",8,6,1712},
 {"20721173","Green Laurel Wreath",8,6,1715},
 {"304718708","Zombie Doge",8,6,1717},
 {"62718352","Crimsonwrath, Duke of Danger",8,6,1720},
 {"13370505","Dark Cerulean Crown of Ozymandias",8,6,1722},
 {"102617707","Scytheface: The Sharpest One",8,6,1725},
 {"149599125","Viridian Headphones",8,6,1727},
 {"2397732794","Glorious Vampire Party Queen",41,6,1730},
 {"82331933","Masked Hood of the Lightning Striker",8,6,1732},
 {"64560336","Jack O'Bandit",42,6,1735},
 {"380201576","A Lucky Presence",8,6,1737},
 {"207207466","JurasSICK Cap",8,6,1740},
 {"74939231","Emerald Crystal Circlet",8,6,1742},
 {"149594212","Fancy St. Patrick's Fedora",8,6,1745},
 {"1402447683","Immortal Sword: Shameless Scimitar",46,6,1747},
 {"35686056","The Bull Moose Vengeance",8,6,1750},
 {"6552254","The Ice Skull of Nevermoor",8,7,3210},
 {"12313531","W's Top Hat",8,7,3218},
 {"144507154","Hooded Firelord",8,7,3225},
 {"321346744","A Bright Presence",8,7,3233},
 {"15731113","Admiral of the Royal Skyfleet",8,7,3241},
 {"1223107595","Santa Tentacles",8,7,3248},
 {"64559699","Grim Glow",8,7,3256},
 {"1279018","Night Vision Goggles",42,7,3264},
 {"82332012","Rainbow Fedora",8,7,3272},
 {"1587175771","Overseer Wings of Terror",46,7,3279},
 {"689391156","Immortal Sword: Celtic Blade",46,7,3287},
 {"97852103","Peach Thug Shades",42,7,3295},
 {"62253088","The Duke of Death",8,7,3302},
 {"142285694","Classic Hat Stack",8,7,3310},
 {"124745913","Chronoinitium: The Harbinger Helm",8,7,3318},
 {"4390848511","8-Bit Immortal Sword: Venom's Byte",46,7,3325},
 {"36839669","Crimsonwrath, Lord of Entropy",8,7,3333},
 {"62674732","Undead Prince Robot",8,7,3341},
 {"15013006","Vlad the Impaler, IV",8,7,3349},
 {"21070350","Crown of Om Nom Nom",8,7,3356},
 {"2830451846","Immortal Sword: Shattered Earth",46,7,3364},
 {"32278729","Vengeful Geisha",41,7,3372},
 {"57013875","Batty Owl",8,7,3379},
 {"62720062","Azurewrath: Lord of the Frost",8,7,3387},
 {"44114667","Red Erikson's Lament",8,7,3395},
 {"27295772","Iron Octopus",8,7,3402},
 {"100929398","Silicon Valley Shades",42,7,3410},
 {"88777059","Stone Samurai",8,7,3418},
 {"185813692","Ultimate Robling",43,7,3426},
 {"31046644","Crown of the Undead Hoard",8,7,3433},
 {"553970961","Green Queen of the Night",8,7,3441},
 {"141742418","Winter Fairy",8,7,3449},
 {"55633111","Bastet: The Cat Goddess",8,7,3456},
 {"17739050","Hot Spot",8,7,3464},
 {"362080535","Tasteless Bluesteel Shades",42,7,3472},
 {"73791866","Dark Assassin",8,7,3479},
 {"9465511","Red Crown of Ozymandias",8,7,3487},
 {"96079550","Skeleton Lord",8,7,3495},
 {"53039427","Pretty Pretty Princess",8,7,3503},
 {"119916824","Midnight Blue Shaggy",41,7,3510},
 {"55907562","Memento Mori",8,7,3518},
 {"417458345","Real Flaming Hot Stunnas",42,7,3526},
 {"14671091","Gaze of Socom1880",42,7,3533},
 {"1119645320","King of the Dark Crop",8,7,3541},
 {"25308748","Knightmare",8,7,3549},
 {"18482398","Headdress of Aken-Aten, the Sun King",8,7,3556},
 {"1230409188","Chronobonum: The Blessed Helm",8,7,3564},
 {"568921483","ColdLika: Snowman",43,7,3572},
 {"24826823","Arborist's Verdant Egg of Leafyness",8,7,3579},
 {"100929295","Real Ice Cold Stunnas",42,7,3587},
 {"69226736","New Years Crown 2012",8,7,3595},
 {"169444030","Sorcus' Lightning Fedora",8,7,3603},
 {"116786741","Crimsonwrath, Lord of the Magma",8,7,3610},
 {"22946161","The Azure Gate Bridge",8,7,3618},
 {"27858560","Enthroned Ruler of the Universe",8,7,3626},
 {"12565866","Washington's Hat",8,7,3633},
 {"121389847","Musica Dominator",8,7,3641},
 {"2565909803","Ivory Immortal Sword",46,7,3649},
 {"29844011","Retro 80s Headphones",8,7,3656},
 {"13793866","Mighty Mask of Zeus",42,7,3664},
 {"36466277","Galaxy Emperor",8,7,3672},
 {"23962538","Uncle Sean's Top Hat",8,7,3680},
 {"17735316","Fire Ruby Crest",8,7,3687},
 {"878895806","Gold Emperor of the Night",8,7,3695},
 {"1560601706","Counterfeit Domino Crown",8,7,3703},
 {"24485062","Brighteyes' Lavender Egg of Anticipation",8,7,3710},
 {"52458643","Bling Boy's Raiment",43,7,3718},
 {"26424059","Steampunkometer",8,7,3726},
 {"22157971","Helm of the Sacred Earth",8,7,3733},
 {"8795516","Silver ROBLOX Music Video Award",8,7,3741},
 {"323419455","Goldlika: Hero",43,7,3749},
 {"14404355","The Dread Visage of xMaximusx",42,7,3757},
 {"22547702","Bitter Chill: Guardian of All Ice",8,7,3764},
 {"64560136","Masked Hood of the All Hallows Warlock",8,7,3772},
 {"20908915","A Dark Presence",8,7,3780},
 {"553970606","Blue Queen of the Night",8,7,3787},
 {"40893128","Steampunkoneer",42,7,3795},
 {"60115635","Sinister Fedora",8,7,3803},
 {"1425150624","Immortal Sword: The Heartshaker",46,7,3810},
 {"568920951","Immortal Sword: Endless Ice Slasher",46,7,3818},
 {"182509980","Death Metal Headphones",8,7,3826},
 {"416832622","Wings of Liberty",46,7,3834},
 {"93131552","Dark Conjurer",8,7,3841},
 {"2830463943","Ornate Back Katana of Illusion",46,7,3849},
 {"169444294","Stickmasterluke's Peanut Butter Sparkle Time",41,7,3857},
 {"553971858","Purple Queen of the Night",8,7,3864},
 {"1323367","Helm of the Frozen North",8,7,3872},
 {"106689944","Blizzaria: The Frozen",8,7,3880},
 {"1286490","The Agonizingly Ugly Bucket of Doom",8,7,3887},
 {"61895706","Seeking Sea King",8,7,3895},
 {"62720797","Gold Spartan",8,7,3903},
 {"638089422","Immortal Sword: Venom's Bite",46,7,3911},
 {"1048338","Flag",8,7,3918},
 {"416833339","Glorious Blue Party Queen",41,7,3926},
 {"215719463","Chronomalum: The Wicked Helm",8,7,3934},
 {"173783297","SFOTH IV Crown of Fire",8,7,3941},
 {"70437153","Blue Mystic Advisor",8,7,3949},
 {"1743903423","Blue Clockwork Headphones",8,7,3957},
 {"226189871","St Patrick's Day Fairy",44,7,3964},
 {"4765323","Darkseed the Fallen",8,7,3972},
 {"4255053867","Dominus Formidulosus",8,7,3980},
 {"151784526","Sparkle Time Traffic Cone",8,7,3987},
 {"4390890198","Viridian Domino Crown",8,7,3995},
 {"136802867","Hooded Frostlord",8,7,4003},
 {"493486164","Immortal Sword: Skull Slayer",46,7,4011},
 {"2222720521","Immortal Sword - Wicked Heart",46,7,4018},
 {"638087256","Neon Pink Crazy Crown",8,7,4026},
 {"878899787","Silver Emperor of the Night",8,7,4034},
 {"102605392","Agonizingly Red Bucket of Cheer",8,7,4041},
 {"42846048","Emo King",8,7,4049},
 {"9910420","Helm of the Great Tree",8,7,4057},
 {"148791559","Antenna Antlers",8,7,4064},
 {"55909280","Ops Warrior",8,7,4072},
 {"2566015124","Onyx Immortal Sword",46,7,4080},
 {"62245191","Prince of the Gilded Feather",8,7,4088},
}

end,
 ["CCOfficialCopyData08"]=function()
return {
 {"26769281","Masked Hood of the Doomspeaker",8,7,4095},
 {"2015363653","Old Glory Wings",46,7,4103},
 {"6550129","Scissors",8,7,4111},
 {"1073690","JJ5x5's White Top Hat",8,7,4118},
 {"1678356850","Immortal Sword: Future Falchion",46,7,4126},
 {"493477472","GoldLika: STAR",43,7,4134},
 {"32199211","Chair Racing Intern",8,7,4141},
 {"306969564","Vampire Sunglasses",42,7,4149},
 {"553858732","WC Ultimates: Peridot Panic",8,7,4157},
 {"271015154","CW Ultimate: Emerald Entropy",8,7,4165},
 {"461492845","Mystic Ruby",43,7,4172},
 {"15095717","Classicx89's Stylin' Intern Shades",42,7,4180},
 {"1272714","Wanwood Antlers",8,7,4188},
 {"20980138","Fuchsia Fantastique",41,7,4195},
 {"1193866","The Crimson Catseye",8,7,4203},
 {"74891545","Scary Hood",8,7,4211},
 {"17109706","Azurewrath, Lord of the Void",8,7,4218},
 {"286524947","CW Ultimate: Wulfinite Will",8,7,4226},
 {"2041982658","8-Bit Immortal Sword: The Pixel Maker",46,7,4234},
 {"16385361","Cthulhu",8,7,4242},
 {"8795521","Gold ROBLOX Music Video Award",8,7,4249},
 {"102606919","Agonizingly Violet Bucket of Cheer",8,7,4257},
 {"51352983","Umadbro?",43,7,4265},
 {"628771505","Black Iron Horns",8,7,4272},
 {"193696233","Green Ice Crown",8,7,4280},
 {"46348897","Soviet Ushanka",8,7,4288},
 {"193696583","Red Ice Crown",8,7,4295},
 {"161211371","Chrononoctis: The Ominous Helm",8,7,4303},
 {"116076177","Off the Chain Style",8,7,4311},
 {"102604869","Agonizingly Green Bucket of Cheer",8,7,4318},
 {"193659065","Golden Antlers",8,7,4326},
 {"193696364","Purple Ice Crown",8,7,4334},
 {"128159108","Black Iron Bucket of Ultimate Pwnage",8,7,4342},
 {"12908119","Steampunk Aetherspectacles",8,7,4349},
 {"33872839","BFF Lock",43,7,4357},
 {"439985494","Sparkle Time Happy Time Magic Flower Hat",8,7,4365},
 {"49048671","Knight of the Stygian Abyss",8,7,4372},
 {"362029620","GoldLika: Boss",43,7,4380},
 {"188888052","CW Ultimate: Sapphire Serenity",8,7,4388},
 {"258184056","Glorious Purple Party Queen",41,7,4395},
 {"1191152570","WC Ultimates: Citrine Celebration",8,7,4403},
 {"878908562","WC Ultimates: Sugilite Satisfaction",8,7,4411},
 {"507795810","8-Bit Mr. Tentacles",8,7,4419},
 {"553971558","Pink Queen of the Night",8,7,4426},
 {"439946101","Adurite King of the Night",8,7,4434},
 {"25308781","Chronoterminus: The Epochalypse Helm",8,7,4442},
 {"24123795","Al Capwn",8,7,4449},
 {"14462955","Cultural Item",8,7,4457},
 {"156105465","Wanwood Sombrero",8,7,4465},
 {"250394771","): Green Sidewinder",8,7,4472},
 {"562478132","Voidwrath",8,7,4480},
 {"398674241","GoldLika: Troll",43,7,4488},
 {"439945864","Gold King of the Night",8,7,4496},
 {"33872870","BFF Key",43,7,4503},
 {"39247498","Arctic Commando",42,7,4511},
 {"24487029","Chrysophylax",8,7,4519},
 {"286524574","Bombastic Clockwork Shades",42,7,4526},
 {"1402433072","Agonizingly White Bucket of Ultimate Doom",8,7,4534},
 {"33337038","Tasteless Shades",42,7,4542},
 {"321346550",":( Front Stand",8,7,4549},
 {"1365767","Valkyrie Helm",8,7,4557},
 {"23301681","Moon Seeing Stars",8,7,4565},
 {"63692675","Hooded Spacelord",8,7,4573},
 {"4390888537","Disgraced Starstone of the Federation",43,7,4580},
 {"833772556","Frozen Dragon Soul Hood",8,7,4588},
 {"40493240","Magnaspectro Inspectors",42,7,4596},
 {"92142710","Dark Star Top Hat",8,7,4603},
 {"2566024668","WC Ultimates - Garnet Gratitude",8,7,4611},
 {"97078419","Living Art: Starry Night",43,7,4619},
 {"188004500","CW Ultimate: Amethyst Addiction",8,7,4626},
 {"22546563","): Gold Ollie",8,7,4634},
 {"445115703","Goldlika: Patriot",43,7,4642},
 {"489196035","Bluesteel Bling $$ Necklace",43,7,4649},
 {"4390891467","Ice Valkyrie",8,7,4657},
 {"228449574","CW Ultimate: Rose Quartz Rebellion",8,7,4665},
 {"383605854","Pastel Rainbow Shaggy",41,7,4673},
 {"1029025","The Classic ROBLOX Fedora",8,7,4680},
 {"416828455","Immortal Sword: The Piece Maker",46,7,4688},
 {"24114402","Brighteyes' Bloxy Cola Hat",8,7,4696},
 {"583635712","CW Ultimate: Ruby Rapture",8,7,4703},
 {"47697285","): Purple Indy",8,7,4711},
 {"16598513","Green Bow Tie",43,7,4719},
 {"4390896732","Viscount of the Federation",8,7,4726},
 {"39247441","Subarctic Commando",8,7,4734},
 {"1180419690","Disgraced Baroness of the Federation",8,7,4742},
 {"1744051187","Real Electric Stunnas",42,7,4750},
 {"362032819","The Fire Crown",8,7,4757},
 {"1340199684","Duke of the Fallen Federation",8,7,4765},
 {"24826614","Royal Agate Egg of Beautiful Dreams",8,7,4773},
 {"557057917","Interstellar Wings",46,7,4780},
 {"439945661","Silver King of the Night",8,7,4788},
 {"24112667","Telamon's Chicken Suit",8,7,4796},
 {"135470997","Dr. Ishmael",8,7,4803},
 {"439984665","Duchess of the Federation",8,7,4811},
 {"68258723","Bluesteel Domino Crown",8,7,4819},
 {"4390900302","Viscountess of the Federation",8,7,4827},
 {"527365852","Dominus Praefectus",8,7,4834},
 {"26943368","Eccentric Shop Teacher",8,7,4842},
 {"35292167","Double Platinum DJ",8,7,4850},
 {"26011378","): Star Tailslide",8,7,4857},
 {"71499623","Dark Horns of Pwnage",8,7,4865},
 {"20573086","): Red Grind",8,7,4873},
 {"32567578","Decklace",43,7,4880},
 {"1323384","The Ice Crown",8,7,4888},
 {"31312357","Telamon Hair",41,7,4896},
 {"1235488","Clockwork's Headphones",8,7,4904},
 {"878889105","Archduchess of the Federation",8,7,4911},
 {"169444515","Rbadam's Smokestack Top Hat",8,7,4919},
 {"188003914","Countess of the Federation",8,7,4927},
 {"17449820","The Crown of Roses",8,7,4934},
 {"23705521","): Euro 180",8,7,4942},
 {"98346834","Bluesteel Fedora",8,7,4950},
 {"146134358","Earl of the Federation",8,7,4957},
 {"315549204","WC Ultimates: Pink Diamond Distraction",8,7,4965},
 {"33171947","Bling $$ Necklace",43,7,4973},
 {"100425940","Tough Guy Cap",8,7,4981},
 {"323417812","WC Ultimates: Aquamarine Attitude",8,7,4988},
 {"33070696","Transient Harmonica",43,7,4996},
 {"207207782","Lady of the Federation",8,7,5004},
 {"183468963","Ghosdeeri",8,7,5011},
 {"96103379","Dominus Vespertilio",8,7,5019},
 {"11748356","Clockwork's Shades",42,7,5027},
 {"382881237","Tixvalk",8,7,5034},
 {"88885069","Lord of the Federation",8,7,5042},
 {"439946249","Black Iron King of the Night",8,7,5050},
 {"1744060292","Poisoned Horns of the Toxic Wasteland",8,7,5057},
 {"1180419124","Disgraced Baron of the Federation",8,7,5065},
 {"1285307","Sparkle Time Fedora",8,7,5073},
 {"382881373","Tix Shaggy",41,7,5081},
 {"42211680","Red Domino Crown",8,7,5088},
 {"382880833","Lord of the Tixeration",8,7,5096},
 {"74891470","Frozen Horns of the Frigid Planes",8,7,5104},
 {"215718515","Fiery Horns of the Netherworld",8,7,5111},
 {"147180077","Teal Sparkle Time Fedora",8,7,5119},
 {"2799053","The Golden Robloxian",8,7,5127},
 {"31101391","Dominus Infernus",8,7,5134},
 {"293316452","Archduke of the Federation",8,7,5142},
 {"1191135761","Red Void Star",8,7,5150},
 {"1158416","Eerie Pumpkin Head",8,7,5158},
 {"9910070","The Wanwood Crown",8,7,5165},
 {"1125510","The Void Star",8,7,5173},
 {"1180433861","Sparkle Time Valkyrie",8,7,5181},
 {"1016143686","White Sparkle Time Fedora",8,7,5188},
 {"64444871","Dominus Messor",8,7,5196},
 {"250395631","Dominus Rex",8,7,5204},
 {"128158708","Duke of the Federation",8,7,5211},
 {"493476042","Sky Blue Sparkle Time Fedora",8,7,5219},
 {"64082730","Rainbow Shaggy",41,7,5227},
 {"259423244","Black Sparkle Time Fedora",8,7,5235},
 {"2830437685","Emerald Valkyrie",8,7,5242},
 {"22850569","Red Bandana of SQL Injection",42,7,5250},
 {"72082328","Red Sparkle Time Fedora",8,7,5258},
 {"100929604","Green Sparkle Time Fedora",8,7,5265},
 {"138932314","Dominus Aureus",8,7,5273},
 {"1031429","Domino Crown",8,7,5281},
 {"334663683","Pink Sparkle Time Fedora",8,7,5288},
 {"124730194","Blackvalk",8,7,5296},
 {"335080779","Dominus Pittacium",8,7,5304},
 {"215751161","Orange Sparkle Time Fedora",8,7,5312},
 {"63043890","Purple Sparkle Time Fedora",8,7,5319},
 {"119916949","Midnight Blue Sparkle Time Fedora",8,7,5327},
 {"21070012","Dominus Empyreus",8,7,5335},
 {"162067148","Dominus Astra",8,7,5342},
 {"48545806","Dominus Frigidus",8,7,5350},
}

end,
}
local script={FindFirstChild=function(_,k) return dataModules[k] and k or nil end}
local require=function(k)return dataModules[k]() end

local Catalogue=(function()
local Catalogue={}
local fixtures = {
    {"Harbor Cap",       1,1,18,       35},
    {"Marshlight Mask",   2,2,11,       55},
    {"Coral Headphones", 3,3, 5,       80},
    {"Solar Crown",      4,4, 4,      150},
    {"Glacier Forkhorns",  5,5, 3,      375},
    {"Brasswing Mantle", 6,6, 2,      750,true},
    {"Quaykeeper Tablet",   7,7, 1,    1_250},
    {"Willow Cap",       1,2,24,      120},
    {"Quarry Shades",    2,1, 9,       45},
    {"Tide Headphones",  3,4, 3,    2_700},
    {"Ember Crown",      4,7, 1,  837_500,true},
    {"Gullwing Visor",   5,3, 6,      840},
    {"Cobalt Mantle",    6,5, 2,   35_900},
    {"Vale Lantern",     7,6, 1,  131_500},
    {"Port Cap",         1,1,14,       25},
    {"Pier Shades",      2,4, 5,    1_500},
    {"Mist Headphones",  3,2, 8,      325,false,true},
    {"Gale Crown",       4,6, 1,  182_500,true},
    {"Drift Visor",      5,3, 5,    1_025},
    {"Twilight Mantle",  6,7, 1,1_425_000},
    {"Aurora Lantern",   7,5, 3,   27_500},
    {"Blackglass Signal",7,8,1,25000,true},
}
local references={
{id="roblox:1365767",robloxAssetId=1365767,name="Valkyrie Helm",creator="Roblox",category="Avatar accessory",status="Limited",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:628771505",robloxAssetId=628771505,name="Black Iron Horns",creator="Roblox",category="Avatar accessory",status="Limited U",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:172309919",robloxAssetId=172309919,name="Workclock Headphones",creator="Roblox",category="Avatar accessory",status="Off-sale",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:10468797",robloxAssetId=10468797,name="Ban Hammer",creator="Roblox",category="Gear",status="Historical gear",playable=false,permission="research-only",nativeType=19,nativeKind=nil,permitRig=false},
{id="roblox:1029025",robloxAssetId=1029025,name="Classic ROBLOX Fedora",creator="Roblox",category="Avatar accessory",status="Classic hat",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=false},
{id="roblox:10476359",robloxAssetId=10476359,name="Paper Hat",creator="Roblox",category="Avatar accessory",status="Official preview sample",playable=false,permission="research-only",nativeType=8,nativeKind='HatAccessory',permitRig=true},
{id="roblox:11884330",robloxAssetId=11884330,name="Nerd Glasses",creator="Roblox",category="Avatar accessory",status="Official preview sample",playable=false,permission="research-only",nativeType=42,nativeKind='FaceAccessory',permitRig=true},
{id="roblox:1285307",name="Sparkle Time Fedora",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=1285307,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:21070012",name="Dominus Empyreus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=21070012,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:31101391",name="Dominus Infernus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=31101391,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:20573078",name="Shaggy",creator="Roblox",category="Hair",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=20573078,nativeType=41,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1028606",name="Red Baseball Cap",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=1028606,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1230406650",name="Goldlika: Genius",creator="Roblox",category="Neck",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=1230406650,nativeType=43,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:628803591",name="Wanwood Round Shades",creator="Roblox",category="Face accessory",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=628803591,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:10855907451",name="TH Monogram Backpack",creator="Roblox",category="Back",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=10855907451,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:2528067691",name="Catrina Dia de Muertos Mask",creator="Roblox",category="Face accessory",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=2528067691,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:107334338147739",name="The Requiem",creator="Roblox",category="Back",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=107334338147739,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:103851361938518",name="Tereggcotta Flower Pot",creator="Roblox",category="Waist",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=103851361938518,nativeType=47,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:99742784495587",name="Tortegga",creator="Roblox",category="Shoulder",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=99742784495587,nativeType=44,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:112278583934553",name="Holo Vestiges",creator="Roblox",category="Shoulder",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="primary status unknown; no inference from limited flag",robloxAssetId=112278583934553,nativeType=44,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:103271384871218",name="Plus-Enhanced Wrenchpack",creator="Roblox",category="Back",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=103271384871218,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:93251876472765",name="Plus Days-igner Shades",creator="Roblox",category="Face accessory",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=93251876472765,nativeType=42,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:109199573202904",name="WASD Necklace",creator="Roblox",category="Neck",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=109199573202904,nativeType=43,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:417457461",name="ROBLOX 'R' Baseball Cap",creator="Roblox",category="Hat",status="Catalogue item",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Free",robloxAssetId=417457461,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:6590454426",name="Paw Lapel Pin",creator="Roblox",category="Front",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=6590454426,nativeType=45,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1213426586",name="Frozen Hair for Cold People",creator="Roblox",category="Hair",status="Off-sale",permission="research-only",recordScope="A1 archive",observedDate="2026-12-13",availabilityNote="Off Sale",robloxAssetId=1213426586,nativeType=41,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:98253569",name="Plad's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="Off Sale",robloxAssetId=98253569,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:97886188",name="TheGamer101's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=97886188,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:99254437",name="Scython's ROBLOX Tablet",creator="Roblox",category="Gear",status="Limited U",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=99254437,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:264611665",name="Black Iron Domino Crown of Interns",creator="Roblox",category="Hat",status="Historic program",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="Off Sale",robloxAssetId=264611665,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1235488",name="Clockwork's Headphones",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=1235488,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1323384",name="The Ice Crown",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=1323384,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:193659065",name="Golden Antlers",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A1 archive",observedDate="2026-12-18",availabilityNote="catalogue reports purchasable",robloxAssetId=193659065,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1055296",name="Teapot Turret",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=1055296,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:89171071",name="Boss White Hat",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=89171071,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:48545806",name="Dominus Frigidus",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=48545806,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:1031429",name="Domino Crown",creator="Roblox",category="Hat",status="Limited",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=1031429,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:382881117",name="Tix Wings",creator="Roblox",category="Back",status="Off-sale",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=382881117,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:6845619373",name="Sparks' Winner Wings",creator="Roblox",category="Back",status="Historic program",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=6845619373,nativeType=46,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:169602388",name="Intern Racing Chair 2014",creator="Roblox",category="Gear",status="Historic gear",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Catalogue reports purchasable",robloxAssetId=169602388,nativeType=19,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:72082328",name="Red Sparkle Time Fedora",creator="Roblox",category="Hat",status="Limited U",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale; resale observed",robloxAssetId=72082328,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:5731050224",name="Gold Crown of O’s",creator="Roblox",category="Hat",status="Historic program",permission="research-only",recordScope="A4 targeted",observedDate="2026-12-18",availabilityNote="Off sale",robloxAssetId=5731050224,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
{id="roblox:383223827",name="Eggmin Bunny Ears",creator="Roblox",category="Hat",status="Off-sale",permission="research-only",recordScope="A5 targeted",observedDate="2026-12-18",availabilityNote="Off sale; no resale reported",robloxAssetId=383223827,nativeType=8,playable=false,nativeKind=nil,permitRig=false},
}
local ids,keywords={},{}
local originals={}
local categories={"Caps","Face accessories","Headphones","Crowns","Visors","Wings and mantles","Gear"}
for i,f in ipairs(fixtures) do
 local a=table.freeze({id="original:"..string.lower(f[1]):gsub("[^%w]+","-"),name=f[1],category=i==5 and "Horns" or i==7 and "Cosmetic gear" or categories[f[2]],creator="Case Clicker prototype",rarity=f[3],inGameRap=f[5],art=f[2],role=({[2]="mask",[5]="horns",[7]="tablet"})[i],permission="original-local",availability="Local",playable=true,status="Original",thumbnail="Native viewport",model="Local geometry",equipment="Viewport only"})
 originals[i]=a;ids[a.id]=a
 keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator)
end
for _,a in ipairs(references) do
 assert(not ids[a.id]);ids[a.id]=table.freeze(a)
 local archiveName=a.status=="Classic hat" and " Limited" or ""
 keywords[a.id]=string.lower(a.name.." "..a.category.." "..a.creator.." "..a.status..archiveName.." "..a.robloxAssetId)
end
Catalogue.stock=table.freeze(fixtures)
Catalogue.originals=table.freeze(originals)
Catalogue.research=table.freeze(references)
function Catalogue.find(id) return ids[id] end
function Catalogue.isPlayable(a)
 return type(a)=="table" and ids[a.id]==a and a.playable==true and a.permission=="original-local" and not a.robloxAssetId
end
function Catalogue.casePool()
 local p={}
 for i=1,7 do
  local a=originals[i]
  assert(Catalogue.isPlayable(a) and a.rarity==i and a.art==i)
  p[i]=table.freeze({a.name,a.rarity,a.inGameRap,id=a.id,art=a.art})
 end
 return table.freeze(p)
end
function Catalogue.query(raw,rarity)
 local result={}
 local needle=string.lower(raw or ""):sub(1,80)
 for _,group in ipairs({originals,references}) do
  for _,a in ipairs(group) do
   if (not rarity or rarity==0 or a.rarity==rarity or (rarity==9 and not a.playable))
       and string.find(keywords[a.id],needle,1,true) then
    result[#result+1]=a
   end
  end
 end
 return result
end
return table.freeze(Catalogue)

end)()
-- Native-reference experience copies. These never confer Roblox ownership or avatar wear.

local OfficialRegistry=(function()
local rows,byId,tiers,odds,widths={},{},{},{},{}
for i=1,7 do tiers[i]={} end
local source=assert(script:FindFirstChild("CCOfficialCopyCaseConfig"),"Missing copy case configuration")
local cfg=require(source)
for i=1,8 do
    local shard=assert(script:FindFirstChild(("CCOfficialCopyData%02d"):format(i)),"Missing copy shard")
    for _,t in ipairs(require(shard)) do
        local id,name,kind,tier,unit=t[1],t[2],t[3],t[4],t[5]
        local localId,key=tonumber(id),"reference:"..id
        assert(not byId[localId] and localId<9007199254740992 and string.format("%.0f",localId)==id)
        assert(kind==8 or kind>=41 and kind<=47)
        assert(tiers[tier] and unit>=1 and unit%1==0)
        local entry=table.freeze({name,tier,unit,id=key,localId=localId,assetId=id,name=name,
            art=tier,rarity=tier,nativeType=kind,permission="local-experience-copy"})
        rows[#rows+1]=entry
        byId[localId]=entry
        tiers[tier][#tiers[tier]+1]=#rows
    end
end
for t=1,7 do assert(#tiers[t]>0);table.freeze(tiers[t]) end
for case=1,7 do
    local c=cfg[case]
    local total=0
    for t=1,7 do total+=#tiers[t]*c[3][t] end
    assert(total==c[4] and total>0 and total<2147483648)
    odds[case]=table.freeze(c[2]);widths[case]=table.freeze(c[3])
end
local M={rows=table.freeze(rows),byId=table.freeze(byId),odds=table.freeze(odds),cfg=cfg}
function M.atTicket(case,ticket)
    local c=cfg[case]
    if not c or ticket<1 or ticket>c[4] or ticket%1~=0 then return nil end
    for t=1,7 do
        local per=widths[case][t]
        local n=per*#tiers[t]
        if ticket<=n then return tiers[t][math.floor((ticket-1)/per)+1] end
        ticket-=n
    end
    return nil
end
function M.total(case)return cfg[case][4]end
function M.variantCount(case,t)return widths[case][t]>0 and #tiers[t] or 0 end
return table.freeze(M)
end)()


local InventoryModel=(function()
-- Inventory I2: local visual fixtures only; replay starts from the same set.
-- Each row is one stack. Its lock and equip preview apply to that stack.
local InventoryModel = {}
InventoryModel.__index = InventoryModel

-- A new local play session has no stock. Art/catalogue definitions are not ownership.
function InventoryModel.new()
    return setmetatable({
        rows={}, selected=nil, picked={}, _recent=0,
        _version=0, _quotes=setmetatable({}, {__mode="k"}),
    },InventoryModel)
end

function InventoryModel:capacityFor(unit)
    local total=self:totals()
    if type(unit)~="number" or unit<1 or unit>MAX or unit%1~=0 or total<0 or total>MAX then return 0 end
    return math.floor((MAX-total)/unit)
end

function InventoryModel:grantCopy(entry,count)
    if type(entry)~="table" or OfficialRegistry.byId[entry.localId]~=entry then return false end
    local id,value=entry.localId,entry[3]
    if type(count)~="number" or not (count>=1 and count%1==0 and count<=self:capacityFor(value)) then return false end
    local row=self.rows[id]
    if row and (row.catalogueId~=entry.id or row.value~=value or row.quantity>MAX-count) then return false end
    self._recent+=1
    if row then
        row.quantity+=count
        row.recent=self._recent
    else
        self.rows[id]={id=id, catalogueId=entry.id, officialCopy=entry, name=entry.name, art=entry.art, rarity=entry.rarity,
            value=value, quantity=count, locked=false, equipped=false, recent=self._recent, search=entry.name:lower()}
    end
    self._version+=1
    return true
end

function InventoryModel:get(id)
    return self.rows[id]
end

function InventoryModel:totals()
    local total, count, distinct = 0, 0, 0
    for _, row in pairs(self.rows) do
        total += row.value * row.quantity
        count += row.quantity
        distinct += 1
    end
    return total, count, distinct
end

-- Inventory I4. A set of rarities is a union. Each item property further
-- narrows it; changing lock state replaces the mutually exclusive choice.
InventoryModel.filters=table.freeze({"Equipped","Locked","Unlocked","Duplicates",1,2,3,4,5,6,7,8})
function InventoryModel.toggleFilter(set,key)
    if key=="All" then table.clear(set);return end
    if not table.find(InventoryModel.filters,key) then return end
    if key=="Locked" then set.Unlocked=nil elseif key=="Unlocked" then set.Locked=nil end
    set[key]=not set[key] or nil
end

function InventoryModel.describeFilters(set)
    local out,first={},nil
    for _,key in ipairs(InventoryModel.filters) do
        if set[key] then
            first=first or key
            out[#out+1]=tostring(key)
        end
    end
    return #out==0 and "All" or table.concat(out,"+"),#out,first
end

local function matches(row, filter, byRarity)
    if type(filter)=="table" then
        return (not byRarity or filter[row.rarity])
            and (not filter.Equipped or row.equipped)
            and (not filter.Duplicates or row.quantity>1)
            and (not filter.Locked or row.locked)
            and (not filter.Unlocked or not row.locked)
    end
    if filter == nil or filter == "All" then return true end
    if filter == "Equipped" then return row.equipped end
    if filter == "Duplicates" then return row.quantity > 1 end
    if filter == "Locked" then return row.locked end
    if filter == "Unlocked" then return not row.locked end
    return row.rarity == filter
end
local function rank(row, sort)
    if sort == "Quantity" then return row.quantity end
    if sort == "Value" or sort == "Lowest" then return row.value end
    if sort == "RAP" then return row.value * row.quantity end
    if sort == "Name" then return row.name end
    return row.recent
end

function InventoryModel:visible(query, sort, filter)
    -- Literal terms in any order. Deduplicate repeated words, and exit early:
    -- no display name is longer than two words of 10 characters each.
    local terms,result={},{}
    local used={}
    for term in string.gmatch(string.lower(query or ""),"%S+") do
        if #term>120 then return result end
        if not used[term] then
            used[term]=true
            table.insert(terms,term)
        end
    end
    local byRarity=false
    if type(filter)=="table" then
        for i=1,8 do
            if filter[i] then byRarity=true;break end
        end
    end
    for _,row in pairs(self.rows) do
        if matches(row,filter,byRarity) then
            local found=true
            for _,term in ipairs(terms) do
                if not string.find(row.search,term,1,true) then found=false;break end
            end
            if found then table.insert(result,row) end
        end
    end
    table.sort(result, function(a,b)
        local x, y = rank(a,sort), rank(b,sort)
        if x == y then return a.id > b.id end
        if sort == "Name" or sort == "Lowest" then return x < y end
        return x > y
    end)
    return result
end

function InventoryModel:select(id)
    if id ~= nil and not self.rows[id] then return false end
    self.selected = id
    return true
end
function InventoryModel:pick(id)
    if not self.rows[id] then return false end
    self.picked[id] = not self.picked[id] or nil
    return self.picked[id] == true
end
function InventoryModel:picks()
    local ids = {}
    for id in pairs(self.picked) do
        if self.rows[id] then table.insert(ids, id) end
    end
    table.sort(ids)
    return ids
end
-- Count copies, including protected stacks. Sale eligibility is computed
-- independently by quote(); a selection must not be presented as a payout.
function InventoryModel:selectionTotals()
    local quantity,total,stacks,sellable,payout=0,0,0,0,0
    for id in pairs(self.picked) do
        local row=self.rows[id]
        if row then
            stacks+=1
            quantity+=row.quantity
            total+=row.quantity*row.value
            if not row.locked then
                sellable+=row.quantity
                payout+=row.quantity*row.value
            end
        end
    end
    return quantity,total,stacks,sellable,payout
end
function InventoryModel:clear()
    table.clear(self.picked)
end
function InventoryModel:pickAll(visibleRows)
    for _, row in ipairs(visibleRows) do
        if self.rows[row.id] then self.picked[row.id] = true end
    end
end

function InventoryModel:lock(ids, locked)
    local changed = 0
    if type(locked) ~= "boolean" then return changed end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and row.locked ~= locked then
            row.locked = locked
            changed += 1
        end
    end
    if changed > 0 then self._version += 1 end
    return changed
end

function InventoryModel:equip(id)
    local row = self.rows[id]
    if not row then return false end
    row.equipped = not row.equipped
    return row.equipped
end

function InventoryModel:unequipAll()
    local changed = 0
    for _, row in pairs(self.rows) do
        if row.equipped then
            row.equipped = false
            changed += 1
        end
    end
    return changed
end

-- Quotes freeze the exact visible decision. A delayed modal can never
-- apply to a different selection or expand after an unlock. Never charge.
function InventoryModel:quote(ids, singleCount)
    local quoted, amounts, seen = {}, {}, {}
    local total, quantity, locked = 0, 0, 0
    if singleCount ~= nil and (#ids ~= 1 or type(singleCount) ~= "number"
        or singleCount < 1 or singleCount % 1 ~= 0) then
        ids = {}
    end
    for _, id in ipairs(ids) do
        local row = self.rows[id]
        if row and not seen[id] then
            seen[id] = true
            if row.locked then
                locked += 1
            elseif singleCount == nil or singleCount <= row.quantity then
                local count = singleCount or row.quantity
                amounts[id] = count
                table.insert(quoted, id)
                total += count * row.value
                quantity += count
            end
        end
    end
    local q = table.freeze({
        ids=table.freeze(quoted), quantity=quantity, total=total, locked=locked,
    })
    self._quotes[q] = {version=self._version, amounts=amounts}
    return q
end

function InventoryModel:sell(q)
    local pending = self._quotes[q]
    if not pending then return false, "Invalid quote" end
    self._quotes[q] = nil
    if pending.version ~= self._version then return false, "Selection changed" end
    if q.quantity == 0 then return false, "No unlocked items" end
    -- Validate the entire batch before mutating any row. Confirmation
    -- preferences bypass only the prompt, never these checks.
    local total = 0
    for _, id in ipairs(q.ids) do
        local row, count = self.rows[id], pending.amounts[id]
        if not row or row.locked or count > row.quantity then
            return false, "Selection changed"
        end
        total += count * row.value
    end
    if total ~= q.total then return false, "Selection changed" end
    for _, id in ipairs(q.ids) do
        local row = self.rows[id]
        row.quantity -= pending.amounts[id]
        self.picked[id] = nil
        if row.quantity == 0 then
            self.rows[id] = nil
            if self.selected == id then self.selected = nil end
        end
    end
    self._version += 1
    return true, total
end
-- Rebirth uses this same row table, including the player's existing locks
-- and equip previews. Exact math handles the aggregate, even at a carry.
function InventoryModel:rebirthSnapshot()
    local rap,unlockedStacks,lockedStacks,lockedEquipped=0,0,0,0
    local arithmetic=rebirth.arith
    for _,row in pairs(self.rows) do
        if row.locked then
            lockedStacks+=1
            if row.equipped then lockedEquipped+=1 end
        else
            local stack=arithmetic.checkedProduct(row.quantity,row.value)
            rap=stack and arithmetic.checkedSum(rap,stack)
            if rap==nil then return nil end
            unlockedStacks+=1
        end
    end
    return table.freeze({rap=rap,version=self._version,unlockedStacks=unlockedStacks,
        lockedStacks=lockedStacks,lockedEquipped=lockedEquipped})
end

function InventoryModel:rebirthReset(expected)
    -- Verify current inventory against the receipt. Keep each actual locked
    -- row intact: not a regrant, recreation, unequip or different RAP value.
    if not expected or self._version~=expected.version then return false end
    local seen=self:rebirthSnapshot()
    if not seen or seen.rap~=expected.rap or seen.unlockedStacks~=expected.unlockedStacks
        or seen.lockedStacks~=expected.lockedStacks or seen.lockedEquipped~=expected.lockedEquipped then return false end
    for id,row in pairs(self.rows) do
        if not row.locked then self.rows[id]=nil end
    end
    self.selected=nil;table.clear(self.picked);table.clear(self._quotes)
    self._version+=1
    return true
end

return InventoryModel

end)()

local OpeningMotion=(function()
-- Ticket Deck / Cases opening: deterministic, presentation only.
local RunService = game:GetService("RunService")
local Motion = {}

-- Times are seconds from confirmed preview. Lid = hinge start; reel = start of belt;
-- lock = winning artwork reaches the fixed pointer; finish = reward handoff.
-- pitch/gain tint local bundled cues only. Mass affects the 3D recoil transform.
local profiles = {
	Common    = {a=.12,b=.23,lid=.28,reel=.64,lock=2.35,finish=2.64,pitch=1.12,mass=.36,mode="paired-catch",heat=.22},
	Uncommon  = {a=.10,b=.29,lid=.32,reel=.69,lock=2.44,finish=2.76,pitch=1.22,mass=.32,mode="offset-catch",heat=.30},
	Rare      = {a=.14,b=.20,lid=.26,reel=.62,lock=2.42,finish=2.75,pitch=1.01,mass=.59,mode="linked-clamps",heat=.40},
	Epic      = {a=.16,b=.30,lid=.34,reel=.75,lock=2.55,finish=2.91,pitch=1.18,mass=.48,mode="rotary-release",heat=.52},
	Legendary = {a=.15,b=.35,lid=.40,reel=.86,lock=2.62,finish=3.04,pitch=.84,mass=.81,mode="heavy-bolt",heat=.62},
	Mythical  = {a=.11,b=.31,lid=.34,reel=.76,lock=2.62,finish=3.03,pitch=1.09,mass=.29,mode="sliding-sleeve",heat=.72},
	Ultimate  = {a=.16,b=.39,lid=.45,reel=.94,lock=2.80,finish=3.23,pitch=.76,mass=1,mode="bilateral-dogs",heat=.77},
}
local order = {"Common","Uncommon","Rare","Epic","Legendary","Mythical","Ultimate"}
local openingSeconds = 8
local settleSeconds = .52
local reelTiles = 96
for _,p in pairs(profiles) do
 local ratio=openingSeconds/p.finish
 for _,phase in ipairs({"a","b","lid","reel"}) do p[phase]*=ratio end
 p.lock=openingSeconds-settleSeconds
 p.finish=openingSeconds
end
local reducedEnd = .20
local minTickInterval = 1/9
local tickGate = .035
local function limit(x) return math.clamp(x,0,1) end
local function ease(x) return x*x*(3-2*x) end
local function smooth(a,b,t) return ease(limit((t-a)/(b-a))) end

local function forTier(tier)
	if typeof(tier) == "number" then return profiles[order[tier]] or profiles.Common end
	return profiles[tier] or profiles.Common
end
function Motion.Profile(tier) return table.clone(forTier(tier)) end
function Motion.Duration(tier,reduced) return if reduced then reducedEnd else forTier(tier).finish end
function Motion.ReelTravel() return reelTiles end
-- Integrate a brief ramp, a constant fast coast, then a short quadratic brake.
-- Hinge timing, committed result and the independent reduced-motion path are unchanged.
local function reelDistance(elapsed,span)
 local ramp,brake=.18,.34
 local t=math.clamp(elapsed,0,span)
 local distance=span-(ramp+brake)*.5
 if t==0 then return 0 end
 if t==span then return 1 end
 if t<ramp then return (t*t/(2*ramp))/distance end
 if t>span-brake then return 1-((span-t)^2/(2*brake))/distance end
 return (t-ramp*.5)/distance
end
function Motion.ReelCell(first,slot,period)
 return first+(slot-1-first)%period
end

-- Normalized sample fields: latchA/latchB, latch, lid, lift, reel, landing, settle,
-- light, spark, reward are [0,1]; shake is signed [-1,1]. The reel endpoints are
-- exactly 0 and 1; multiply by current-layout start/end Δ to keep the winner pinned.
-- light is a warm in-case rig intensity, spark only a short masked dust plume.
-- No shader, full-screen flash or camera motion should be attached to either value.
-- "mode" is per-tier creative intent (pivot rig interpretation is a renderer choice).
function Motion.Sample(tier,elapsed,reduced)
	local p=forTier(tier)
	local t=math.max(0,elapsed)
	if reduced then
		local reward=smooth(.085,reducedEnd,t)
		-- Direct still-open pose on alternate static frame; no mechanical transform
		-- interpolation, lift, scroll, brightening, or transient particles.
		return {elapsed=t,latchA=1,latchB=1,latch=1,lid=1,lift=1,reel=1,reelFrame=1,
			landing=1,settle=1,light=0,spark=0,reward=reward,shake=0,mode=p.mode,
			phase=if t>=reducedEnd then "done" else "reduced",reduced=true}
	end
	local a=smooth(p.a,p.a+.065,t)
	local b=smooth(p.b,p.b+.075,t)
	local rawLid=limit((t-p.lid)/(p.reel-p.lid))
	local lid=if p.mode=="heavy-bolt" or p.mode=="bilateral-dogs"
		then ease(rawLid) else 1-(1-rawLid)^2
	local lift=smooth(p.lid+.045,p.reel+.085,t)
	local v=limit((t-p.reel)/(p.lock-p.reel))
	local reel=reelDistance(t-p.reel,p.lock-p.reel)
	local landing=smooth(p.lock-.21,p.lock,t)
	local settle=smooth(p.lock,p.finish,t)
	-- Steel catches turn under the key light; a softer warm fill rises as the
	-- lid clears and dies before the reel is fully out. No camera or world FX.
	local key=smooth(p.b-.02,p.b+.06,t)*(1-smooth(p.b+.06,p.b+.17,t))
	local bloom=smooth(p.lid+.015,p.lid+.16,t)*(1-smooth(p.reel-.035,p.reel+.085,t))
	local light=limit(.085*key+(.15+.44*p.heat)*bloom)
	local dust=limit((.53+.53*p.heat)*smooth(p.lid+.04,p.lid+.115,t)*(1-smooth(p.reel-.115,p.reel+.035,t)))
	local n=t-p.b
	local shake=if n<=0 or n>.25 then 0 else p.mass*math.sin(n*38)*math.exp(-n*18)
	return {elapsed=t,latchA=a,latchB=b,latch=(a+b)*.5,lid=lid,lift=lift,reel=reel,reelFrame=v,
		landing=landing,settle=settle,light=light,spark=dust,reward=smooth(p.lock+.035,p.finish,t),
		shake=shake,mode=p.mode,phase=if t>=p.finish then "done" elseif t>=p.lock then
			"settle" elseif t>=p.reel then "reel" elseif t>=p.lid then "hinge" else "latch",reduced=false}
end

-- Begin({tier=string|1..7,reduced=bool,ticks=number,callbacks={
--   frame(frame), sound(cue,pitch,gain), complete(reason), hush()
-- }}) -> controller with :Reduce(), :Cancel(), :LastFrame(), :IsActive()
-- Any orientation/wallet/layout rebuild may reapply controller:LastFrame() to
-- a replacement renderer; never restart the clock, result, or sound sequence.
-- "ticks" = number of center distances crossed; the visible reel recycles static cards.
-- The final cell is always the committed reward; no overshoot or replayed tick sounds.
function Motion.Begin(config)
	local p=forTier(config.tier)
	local cb=config.callbacks
	local ticks=math.clamp(math.floor(config.ticks or reelTiles),1,128)
	local speed=math.clamp(config.speed or 1,1,1.15)
	local reduced=config.reduced==true
	local life=true
	local conn
	local elapsed=0
	local emitted={}
	local lastTick=-math.huge
	local tickIndex=0
	local lastFrame
	local controller={}
	local function slot(t,id,pitch,gain)
		if elapsed<t or emitted[id] or not life then return end
		emitted[id]=true
		-- Do not play late hinge cues over an already-visible later phase after a
		-- large frame hitch. Actual terminal reward remains correct regardless.
		if elapsed-t<.19 and cb.sound then cb.sound(id,pitch,gain) end
	end
	local function disconnect()
		if conn then conn:Disconnect();conn=nil end
	end
	local function stepFrame(t)
		lastFrame=Motion.Sample(config.tier,t,reduced)
		cb.frame(lastFrame)
		return lastFrame
	end
	local function finish(reason,alreadyFramed)
		if not life then return end
		life=false
		disconnect()
		if reason~="natural" and cb.hush then cb.hush() end
		if not alreadyFramed then stepFrame(Motion.Duration(config.tier,reduced)) end
		cb.complete(reason)
	end
	function controller:Cancel()
		if not life then return end
		life=false
		disconnect()
		if cb.hush then cb.hush() end
	end
	function controller:Reduce()
		if not life or reduced then return end
		reduced=true
		elapsed=0
		if cb.hush then cb.hush() end
		stepFrame(0)
	end
	function controller:LastFrame() return lastFrame end
	function controller:IsActive() return life end
	local function step(dt)
		if not life then return end
		elapsed+=math.max(0,dt)*(reduced and 1 or speed)
		local f=stepFrame(elapsed)
		if not life then return end
		if not reduced then
			slot(p.a,"catchA",p.pitch*1.16,.24)
			slot(p.b,"catchB",p.pitch*.88,.32)
			slot(p.lid+.05,"hinge",p.pitch*.84,.21+p.mass*.14)
			-- The ribbon takes weight just as the lid reaches its stop.
			slot(p.reel-.042,"feed",1.35-p.mass*.32,.16+.115*p.heat)
			local n=math.min(ticks-1,math.floor(f.reel*ticks+.00001))
			if n>tickIndex then
				tickIndex=n -- never replay skipped ticks after a hitch or rAF pause
				if elapsed-lastTick>=minTickInterval*speed and elapsed<p.lock-tickGate and cb.sound then
					lastTick=elapsed
					cb.sound("tick",(1.49-.37*f.reel)*(1+.015*(n%2)),.143+.061*f.reel)
				end
			end
			-- Resolve at exactly the fixed index. The extra upper partial is
			-- reserved for the three brass tiers, never a longer celebration.
			local root=if p.mode=="heavy-bolt" then .90 elseif p.mode=="sliding-sleeve" then 1.15 elseif p.mode=="bilateral-dogs" then 1.0 else 1+.08*p.heat
			slot(p.lock,"seat",root,.37+.06*p.heat)
			if p.heat>=.62 then
				slot(p.lock+.078,"chord",root*(p.mode=="sliding-sleeve" and 1.20 or 1.25),.19)
				if p.mode=="bilateral-dogs" then slot(p.lock+.24,"crown",root*2,.15) end
			end
			slot(p.lock+.151,"accent",root*(p.heat>=.52 and 1.50 or 1.335),.24+.09*p.heat)
		end
		if f.phase=="done" then finish("natural",true) end
	end
	stepFrame(0)
	if life then conn=(config.clockSignal or RunService.RenderStepped):Connect(step) end
	return controller
end

-- A local cut-up of three bundled, non-spatial samples. The first 20–55ms
-- of the two percussion files are mostly silence. Trim those at the source;
-- no external assets, SoundService mix changes, loops or upload dependencies.
local click="rbxasset://sounds/volume_slider.ogg"
local body="rbxasset://sounds/action_jump_land.mp3"
local pin="rbxasset://sounds/action_jump.mp3"
function Motion.MakeAudio(parent, mutedGetter)
	local api={}
	local destroyed=false
	local generation=0
	local pools={}
	local samples={}
	local function bank(key,asset,n,seek)
		local pack={next=1,voices={},seek=seek}
		for i=1,n do
			local v=Instance.new("Sound")
			v.Name="Cases_"..key..i;v.SoundId=asset;v.Volume=0;v.Parent=parent
			table.insert(pack.voices,v)
		end
		pools[key]=pack
		table.insert(samples,pack.voices[1])
	end
	bank("Steel",pin,3,.057)
	bank("Oak",body,2,.018)
	bank("Bell",click,4,0)
	if ContentProvider then
		task.spawn(function() pcall(function() ContentProvider:PreloadAsync(samples) end) end)
	end
	local function hit(key,rate,gain)
		local pool=pools[key]
		local voice=pool.voices[pool.next]
		pool.next=pool.next%#pool.voices+1
		voice:Stop()
		voice.PlaybackSpeed=math.clamp(rate,.60,2.18)
		voice.Volume=math.clamp(gain,0,.92)
		voice.TimePosition=pool.seek
		voice:Play()
	end
	function api:Stop()
		generation+=1
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Stop() end
		end
	end
	function api:Play(cue,pitch,gain)
		if destroyed then return end
		if mutedGetter and mutedGetter() then self:Stop();return end
		if cue=="catchA" then
			hit("Steel",pitch*1.40,gain*2.22)
			hit("Bell",pitch*1.04,gain*.36)
		elseif cue=="catchB" then
			hit("Oak",pitch*1.63,gain*1.79)
			hit("Steel",pitch*1.39,gain*2.04)
		elseif cue=="hinge" then
			hit("Oak",pitch,gain*2.3)
		elseif cue=="feed" then
			hit("Steel",pitch*1.25,gain*2.6)
			hit("Bell",pitch*.75,gain*.32)
		elseif cue=="tick" then
			-- Keep the pulse dry. High register and no pitched stock menu
			-- beeps on each ticket; the brass interval belongs to the winner.
			hit("Steel",pitch*1.36,gain*2.83)
		elseif cue=="seat" then
			hit("Oak",1.34,gain*1.83)
			hit("Bell",pitch,gain*.59)
		elseif cue=="chord" or cue=="accent" or cue=="crown" then
			hit("Bell",pitch,gain*.63)
		elseif cue=="instant" then
			hit("Steel",1.88,gain*.84)
			hit("Bell",pitch,gain*.76)
		elseif cue=="kept" then
			hit("Steel",pitch*1.4,gain*2.08)
			hit("Bell",pitch*.90,gain*.38)
		elseif cue=="sold" then
			-- A two-part cash drawer and high coin reply. No queued sound can
			-- escape a close, a new preview, or a mute/unmute in between.
			hit("Oak",1.8,gain*1.58)
			hit("Bell",pitch*1.335,gain*.52)
			local id=generation
			task.delay(.079,function()
				if destroyed or generation~=id or (mutedGetter and mutedGetter()) then return end
				hit("Bell",pitch*2,gain*.50)
			end)
		end
	end
	function api:Loaded()
		if destroyed then return false end
		for _,voice in ipairs(samples) do if not voice.IsLoaded then return false end end
		return true
	end
	function api:Destroy()
		if destroyed then return end
		self:Stop()
		destroyed=true
		for _,pool in pairs(pools) do
			for _,voice in ipairs(pool.voices) do voice:Destroy() end
		end
		table.clear(pools);table.clear(samples)
	end
	return api
end

return Motion

end)()

local pool=OfficialRegistry.rows
local Stack=(function()
-- U3: pure, local preview math. One weighted choice per receipt, no per-copy loop.
local Stack = {}
local MAX_SAFE = 9007199254740991
local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

function Stack.roll(receipt,count,case,rng)
    assert(whole(receipt) and whole(count) and count > 0,"Invalid local receipt")
    local id=assert(OfficialRegistry.atTicket(case,rng:NextInteger(1,OfficialRegistry.total(case))),"Invalid exact ticket")
    local entry=assert(pool[id])
    local unit=entry[3]
    assert(whole(unit) and count<=math.floor(MAX_SAFE/unit),"Invalid exact value")
    return table.freeze({receipt=receipt,id=id,entry=entry,count=count,unit=unit,total=unit*count})
end

return table.freeze(Stack)

end)()

local Qty=(function()
-- Cases quantity preview • local, mock-only. No service access or wallet mutation.
local Qty = {}
local MAX_SAFE = 9007199254740991
local SAFE_TEXT = "9007199254740991"

local function whole(n)
    return type(n) == "number" and n >= 0 and n <= MAX_SAFE and n % 1 == 0
end

-- A TextBox may temporarily be empty or invalid while the user types. Return
-- nil, never coerce to a permitted count or consume a draw on that input.
function Qty.parse(raw)
    if type(raw) == "string" then
        if raw == "" or raw:find("[^0-9]") then return nil end
        local digits = raw:match("^0*(%d+)$")
        if #digits > #SAFE_TEXT or (#digits == #SAFE_TEXT and digits > SAFE_TEXT) then return nil end
        raw = tonumber(digits)
    end
    if not whole(raw) or raw == 0 then return nil end
    return raw
end

local function maxMultiplier(unit)
    return unit == 0 and MAX_SAFE or math.floor(MAX_SAFE / unit)
end

-- Price, level, balance, and highest possible unit RAP are safe integers.
-- q.cap is MAX (0 if no legal affordable opening). q.cost is available even
-- for representable invalid requests above cap, so the sheet can show why.
-- q.remaining is a hypothetical mock quote, not a wallet operation.
function Qty.quote(price, level, balance, highestUnit, requested)
    local count = Qty.parse(requested)
    if (not whole(price) or price == 0) or not whole(level) or level == 0 or not whole(balance) or not whole(highestUnit) then
        return {count=count, cap=0, accepted=false, reason="precision"}
    end
    local priceBound, payoutBound = maxMultiplier(price), maxMultiplier(highestUnit)
    local affordable = math.floor(balance / price)
    local cap = math.min(level, affordable, priceBound, payoutBound)
    local cost = count and count <= priceBound and count * price or nil
    local shortfall = cost and math.max(0, cost - balance) or nil
    local reason
    if not count then reason = "quantity"
    elseif count > level then reason = "limit"
    elseif not cost or count > payoutBound then reason = "precision"
    elseif shortfall > 0 then reason = "shortfall" end
    local accepted = reason == nil
    return {
        count=count, cap=cap, cost=cost, accepted=accepted, reason=reason,
        shortfall=shortfall, remaining=accepted and balance - cost or nil,
    }
end

function Qty.debit(q)
    return type(q) == "table" and q.accepted and q.remaining or nil
end

function Qty.credit(balance,payout)
    if not whole(balance) or not whole(payout) or balance > MAX_SAFE - payout then return nil end
    return balance + payout
end

return table.freeze(Qty)

end)()

local Model=(function()
-- U3 local UI fixture. All prices, levels, increments and limits demonstrate
-- interface states, not production progression. No persistence or grants.
local Model = {}
Model.__index = Model

-- Starts with 10 Case-Bux per click (R1). One tap can demonstrate a capped
-- standard upgrade on Slots. Neither Click Power nor Multi-Open has a game cap.
local catalog = {
    {id="click", title="Click Power", currency="Case-Bux",
        description="Earn more per click.", price=500, step=500, base=10, gain=5},
    {id="luck", title="Case Luck", currency="Case-Bux",
        description="Better odds for rare finds.", price=1250, step=1000, base=0, gain=1, limit=5},
    {id="speed", title="Case Opening Speed", currency="Case-Bux",
        description="Shorten the opening animation.", price=1000, step=1000, base=80, gain=-1, limit=3},
    {id="slots", title="Trading Slots", currency="Case-Bux",
        description="Offer more items per trade.", price=2500, step=1250, base=25, gain=5, limit=1},
    {id="multi", title="Multi-Open", currency="Tix", permanent=true,
        description="Higher level raises your opening limit.", price=10, step=5, base=1, gain=1},
}
local byId = {}
for _, item in ipairs(catalog) do
    item.permanent = item.permanent == true
    byId[item.id] = table.freeze(item)
end
Model.items = table.freeze(catalog)

function Model.new(io)
    local levels = {}
    for _, item in ipairs(catalog) do levels[item.id] = 0 end
    levels.multi = 1 -- initial case; the first Tix upgrade takes this to 2
    return setmetatable({io=io, levels=levels}, Model)
end

local function display(id, n, fmt)
    if id == "click" then return n .. " / click" end
    if id == "luck" then return "+" .. n .. "% luck" end
    if id == "speed" then return string.format("%.1f sec", n / 10) end
    if id == "slots" then return n .. " slots" end
    return (fmt or tostring)(n) .. (n == 1 and " case" or " cases")
end

function Model:quote(id)
    local item = assert(byId[id], "Unknown upgrade")
    local level = self.levels[id]
    local purchases = id == "multi" and level - 1 or level
    local value = item.base + item.gain * purchases
    local capped = item.limit ~= nil and level >= item.limit
    local cost = capped and 0 or (item.price + purchases * item.step)
    local balance = self.io.get(item.currency)
    -- Never treat a malformed demo wallet as a successful purchase.
    if type(balance) ~= "number" or not (balance >= 0 and balance < math.huge) then balance = 0 end
    local shortfall = math.max(0, cost - balance)
    local note
    if id == "speed" then
        note = self.io.skip() and "No benefit with Skip Animation on." or "Skip Animation bypasses speed."
    elseif id == "multi" then
        note = "Survives rebirth · Works with Skip"
    end
    return {
        id=id, level=level, value=id == "speed" and value/10 or value,
        current=display(id, value, self.io.fmt), next=capped and "" or display(id, value+item.gain, self.io.fmt),
        cost=cost, currency=item.currency, balance=balance, shortfall=shortfall,
        reason=(id=="luck" or id=="slots") and "unavailable" or capped and "max" or (shortfall > 0 and "insufficient" or nil),
        note=note, permanent=item.permanent,
    }
end

function Model:buy(id)
    -- Always re-quote: a stale card cannot overdraw the mock wallet.
    local q = self:quote(id)
    if q.reason or self.updating then return false, q end
    if id == "multi" and (q.level < 1 or q.level % 1 ~= 0 or q.cost > 9007199254740991
        or q.balance > 9007199254740991 or q.balance % 1 ~= 0) then return false, q end
    self.updating = true
    self.levels[id] = q.level + 1
    self.io.set(q.currency, q.balance - q.cost)
    self.updating = false
    return true, self:quote(id)
end

function Model:resetStandard()
    for _,item in ipairs(catalog) do
        if not item.permanent then self.levels[item.id]=0 end
    end
end

return table.freeze(Model)

end)()

local data=InventoryModel.new()
local reportCount=0
local attrs={}
local sf={}
function sf:SetAttribute(k,v) attrs[k]=v end
function sf:GetAttribute(k)return attrs[k] end
local surface={active=true}
local inventorySurface={rebirthData=function() return data end,rebirthChanged=function() reportCount+=1 end}
local shopSurface={}
rebirth.active=false
local settings={}
local balance,tickets=10000,0
local upgrade={}
upgrade.model=Model.new({get=function(c)return c=="Case-Bux" and balance or tickets end,
 set=function(c,n)if c=="Case-Bux" then balance=n else tickets=n end end,fmt=tostring,skip=function() return false end})
local function box(w,h)return {X={Offset=w},Y={Offset=h}} end
local UDim2={fromOffset=box}
local vv={Value=0}
local wal={Size=box(160,28)}
local credit={Size=box(72,21)}
local cashPaper={Size=box(118,28)}
local creditEpoch=0
local function tween(o,props)for k,v in pairs(props) do o[k]=v end end
local function compact(v)return tostring(v)end
local function play() end
local reducedOn=false
local function reduced() return reducedOn end
local task={delay=function() end,defer=function(f)f()end}
local function check(a,b,why)assert(a==b,why or tostring(a).." ~= "..tostring(b))end
local firstId=pool[1].localId
local odds={}
for i=1,7 do odds[i]={1,0,0,0,0,0,0} end
local costs={25,75,150,350,750,1500,3500}
local highestUnit=0
for _,p in ipairs(pool) do highestUnit=math.max(highestUnit,p[3]) end
local stackRng={calls=0,NextInteger=function(self,a,b)assert(b>=a);self.calls+=1;return a end}
local state,index="Quantity",1
local receipt,itemIndex,quantity=0,3,1
local currentStack=nil
local function stackCount() return upgrade.model:quote("multi").value end
local instant=false
local active=function(n)return surface.active and state==n end
local committedWinner=3
local winner=102
local stampReceipt,resultVersion=0,1
local saleErrorReceipt,autoPreviewText
local quantityDraft={tier=1,from=0}
local cadence,latest,applyFrame
local animation,award,start
local audio={Stop=function()end}
local function soundMotion() end
local function instantCue() end
local function halt() if animation then animation:Cancel() end;animation=nil;latest=nil end
local function event() end
local function rebuild() end
local function showReward() end
local function awaitingModel() return false end
local function prepareWithoutView() error("unexpected") end
local function refreshQuantity() end
local function openQuantity() end
local oddsOpen=false
local confirmation=true
local function saleConfirmEnabled()return confirmation end
local function setSaleConfirmEnabled(v)confirmation=v end
local inv={active=true}
local offer,pop,skipFuture
local doneSale
local function dropPopup()pop=nil end
local function resetSelection() end
local function paint() end
local lastStatus
local function report(v)lastStatus=v end
local function notice() end
local function sound() end
local function tag() end

local function minted()
	-- Larger Studio display fixtures are read-only: +10 is not exact above the safe integer limit.
	if balance>=MAX then return end
	local add=math.min(upgrade.model and upgrade.model:quote("click").value or 10,MAX-balance)
	if add==0 then return end
	balance+=add;sf:SetAttribute("Balance",balance)
	if balance>=1e12 then tween(vv,{Value=balance},0) else tween(vv,{Value=balance},.24) end
	creditEpoch+=1;local epoch=creditEpoch
	credit.Text="+"..compact(add)
	credit.TextTransparency=0;credit.TextStrokeTransparency=.15;credit.Visible=true
	-- Top-center feedback travels away from CoreUI. Never send it into a modal.
	if surface.active or inventorySurface.active or shopSurface.active or upgrade.active or rebirth.active or settings.active then credit.Visible=false end
	local top=sf:GetAttribute("ResolvedWallet")=="Top center"
	local x=math.floor((cashPaper.Size.X.Offset-credit.Size.X.Offset)/2)
	local y=top and wal.Size.Y.Offset or -21
	-- Preserve the +10 feedback without letting it cross the timer on short phones.
	local badge=shopSurface.luckStrip
	if badge and badge.Visible then
		local bx,by=badge.Position.X.Offset-wal.Position.X.Offset,badge.Position.Y.Offset-wal.Position.Y.Offset
		local bottom=by+badge.Size.Y.Offset
		if x+72>bx-2 and x<bx+badge.Size.X.Offset+2 and y+(top and 34 or 21)>by-2 and y-(top and 0 or 13)<bottom+2 then
			if top and wal.Position.Y.Offset+bottom+38<deck.Position.Y.Offset then
				y=bottom+3
			else
				local cw=math.min(72,badge.Position.X.Offset-6)
				credit.Size=UDim2.fromOffset(cw,21)
				x=bx-cw-4
			end
		end
	end
	credit.Position=UDim2.fromOffset(x,y)
	if not reduced() then tween(credit,{Position=UDim2.fromOffset(x,y+(top and 13 or -13)),TextTransparency=1,TextStrokeTransparency=1},.43) end
	task.delay(reduced() and .18 or .44,function() if epoch==creditEpoch then credit.Visible=false end end)
	play(s1)
end

local function openingQuote(count)
    local q=Qty.quote(costs[index],stackCount(),balance,highestUnit,count)
    local inventory=inventorySurface.rebirthData and inventorySurface.rebirthData()
    local capacity=inventory and inventory:capacityFor(highestUnit) or 0
    q.cap=math.min(q.cap,capacity)
    if q.accepted and q.count>capacity then q.accepted=false;q.reason="inventory";q.remaining=nil end
    return q,inventory
end
local function setCaseBux(value)
    balance=value
    sf:SetAttribute("Balance",value)
    tween(vv,{Value=value},(instant or value>=1e12) and 0 or .16)
end
local function quote() return currentStack and currentStack.total or 0 end

local function nextSample(requested,from)
	-- Re-quote at the action, never trust stale TextBox or prior-wallet state.
	if from and from~=0 and from~=receipt then return false end
	local q,inventory=openingQuote(requested)
	local remaining=Qty.debit(q)
	if remaining==nil or receipt>=MAX or not inventory then return false end
	local sample=Stack.roll(receipt+1,q.count,index,stackRng)
	-- Commit the stock before showing any reveal frame. Closing cannot take back a paid reward.
	if not inventory:grantCopy(sample.entry,sample.count) then return false end
	currentStack=sample;receipt=sample.receipt;itemIndex=sample.id;quantity=sample.count
	committedWinner=itemIndex
	setCaseBux(remaining)
	if inventorySurface.rebirthChanged then inventorySurface.rebirthChanged() end
	sf:SetAttribute("MockReopenFrom",from or 0)
	sf:SetAttribute("MockOpeningCost",q.cost)
	sf:SetAttribute("MockOutcome",pool[itemIndex][1])
	sf:SetAttribute("MockCatalogueId",pool[itemIndex].id)
	sf:SetAttribute("MockUnitValue",currentStack.unit)
	sf:SetAttribute("MockQuantity",quantity)
	autoPreviewText=nil
	sf:SetAttribute("MockValue",quote())
	sf:SetAttribute("MockPayout",0);sf:SetAttribute("MockDisposition","")
	sf:SetAttribute("CaseCompletion",instant and "instant" or "")
	return true
end

award=function(disposition,k,source,quoted,noAsk)
	-- One resolved action per displayed receipt. Stock was granted at opening, not here.
	-- This is local Case-Bux only; no Roblox ownership, transfer or server operation.
	local sale=disposition=="Quicksold"
	local confirmed=sale and state=="Confirm"
	if sale and not confirmed and saleConfirmEnabled() then return end
	if not active(confirmed and "Confirm" or "Reward") or source~=resultVersion then return end
	if receipt~=k or stampReceipt==k or itemIndex~=committedWinner or quote()~=quoted then return end
	if not currentStack or currentStack.receipt~=k or currentStack.id~=itemIndex or currentStack.entry~=pool[itemIndex] or currentStack.count~=quantity then return end
	if sale then
		local credit=Qty.credit(balance,quoted)
		local inventory=inventorySurface.rebirthData()
		local saleQuote=inventory:quote({currentStack.entry.localId},quantity)
		-- Only the confirmed, unprotected stock from this receipt can be cashed out.
		if not credit or saleQuote.quantity~=quantity or saleQuote.total~=quoted or not inventory:sell(saleQuote) then
			saleErrorReceipt=k;state="Reward";event();showReward()
			return
		end
		saleErrorReceipt=nil
		stampReceipt=k
		setCaseBux(credit)
		inventorySurface.rebirthChanged()
	end
	stampReceipt=k
	if confirmed and noAsk then setSaleConfirmEnabled(false) end
	local nextState=sale and "Sold" or "Kept"
	state=nextState
	halt()
	sf:SetAttribute("MockDisposition",disposition.." #"..k)
	sf:SetAttribute("MockPayout",sale and quoted or 0)
	soundMotion(sale and "sold" or "kept",disposition=="Equipped" and 1.27 or 1,sale and .43 or .32)
	event();showReward(not instant)
	if sale then return end -- Remain SOLD until explicit repeat or dismissal.
	task.delay(disposition=="Equipped" and 1.10 or .70,function()
		if not active(nextState) or receipt~=k or stampReceipt~=k then return end
		state="Select";oddsOpen=false;rebuild()
	end)
end
start=function(count,from)
	local picked=active("Quantity") and quantityDraft
	local repeating=(active("Sold") or active("Reward")) and from==receipt
	if not picked and not repeating then return end
	if picked and (picked.tier~=index or picked.from~=(from or 0)) then return end
	if not instant and awaitingModel(index) then prepareWithoutView(index);return end
	if not openingQuote(count).accepted then
		if picked and refreshQuantity then refreshQuantity()
		elseif repeating then openQuantity(state,count,from) end
		return
	end
	halt()
	if not nextSample(count,from) then return end
	quantityDraft=nil;refreshQuantity=nil;oddsOpen=false
	if instant then
		state="Reward";rebuild();instantCue()
		return
	end
	state="Opening";rebuild()
	local id=receipt
	local reduceQueued=false
	animation=OpeningMotion.Begin({tier=index,reduced=reduced(),ticks=winner-6,speed=upgrade.model and OpeningMotion.Duration(index,false)/upgrade.model:quote("speed").value or 1,callbacks={
		frame=function(f)
			if not active("Opening") or receipt~=id then return end
			latest=f
			if sf:GetAttribute("CasePhase")~=f.phase then sf:SetAttribute("CasePhase",f.phase) end
			if applyFrame then applyFrame(f) end
			if not f.reduced and reduced() and not reduceQueued then reduceQueued=true;task.defer(function()
				if active("Opening") and receipt==id and animation then animation:Reduce() end
			end) end
		end,
		sound=soundMotion,
		hush=function() audio:Stop() end,
		complete=function(why)
			if not active("Opening") or receipt~=id then return end
			animation=nil;state="Reward";sf:SetAttribute("CaseCompletion",why)
			applyFrame=nil;event();showReward()
		end
	}})
end
	doneSale=function(q)
		if not inv.active or not q or q~=offer then return end
		offer=nil
		local wasConfirmed=pop=="Confirm"
		local trusted=wasConfirmed and skipFuture
		local payout=q.total
		local credit=type(payout)=="number" and payout>=0 and payout<=MAX and payout%1==0
			and balance>=0 and balance<=MAX-payout and balance%1==0 and balance+payout or nil
		local ok,amount=false,nil
		if credit then
			ok,amount=data:sell(q)
			if ok then
				balance=credit
				sf:SetAttribute("Balance",balance)
				tween(vv,{Value=balance},balance>=1e12 and 0 or .16)
			end
		end
		if wasConfirmed then dropPopup() end
		if ok and trusted then setSaleConfirmEnabled(false) end
		resetSelection();paint(false,ok and q.ids or nil)
		if not ok then
			report("Declined");notice("Not sold. Check the selection.",false);sound("hinge")
			return
		end
		local credit="SOLD   +"..compact(amount).." CASE-BUX"
		if q.locked>0 then credit=credit.."   ·   "..compact(q.locked).." locked" end
		tag("LastPayout",amount);tag("LastSoldQuantity",q.quantity)
		tag("LastSkippedLocks",q.locked);report("Sold")
		notice(credit,true);sound("sold")
	end
check(data:totals(),0);check(balance,10000);check(tickets,0); balance=0 -- funding/insufficient test fixture only
assert(not data:grantCopy({id="roblox:10476359",localId=10476359},1))
assert(not data:grantCopy(pool[1],0))
assert(not data:grantCopy(pool[1],math.huge))
assert(not data:grantCopy(pool[1],0/0))
start(1,nil);check(balance,0);check(data:totals(),0);check(stackRng.calls,0)
minted();minted();check(balance,20);start(1,nil);check(data:totals(),0);check(stackRng.calls,0)
minted();check(balance,30)
start(1,nil);check(balance,5);check(state,"Opening");check(receipt,1);check(stackRng.calls,1);check(data:get(firstId).quantity,1)
assert(data:get(firstId).catalogueId:match("^reference:") and not data:get(firstId).robloxAssetId)
start(1,nil);check(stackRng.calls,1);check(data:get(firstId).quantity,1)
assert(frameCallback and animation)
frameCallback(7.99);check(state,"Opening")
frameCallback(.01001);check(state,"Reward");assert(not frameCallback)
award("Kept",1,1,quote());check(state,"Kept");check(data:get(firstId).quantity,1);check(balance,5)
award("Kept",1,1,quote());check(data:get(firstId).quantity,1)
minted();minted();check(balance,25)
state="Quantity";quantityDraft={tier=1,from=0}
start(1,nil);check(receipt,2);check(balance,0);check(data:get(firstId).quantity,2)
halt();state="Closed";surface.active=false
check(data:get(firstId).quantity,2);check(balance,0)
surface.active=true
state="Reward";resultVersion=2
award("Quicksold",2,2,quote());check(data:get(firstId).quantity,2);check(balance,0)
state="Confirm"
local unit=pool[1][3]
assert(data:lock({firstId},true)==1)
award("Quicksold",2,2,quote());check(data:get(firstId).quantity,2);check(balance,0);check(state,"Reward")
assert(data:lock({firstId},false)==1)
state="Confirm";award("Quicksold",2,2,quote());check(data:get(firstId).quantity,1);check(balance,unit);check(state,"Sold")
award("Quicksold",2,2,quote());check(data:get(firstId).quantity,1);check(balance,unit)
offer=data:quote({firstId},1);local q=offer
doneSale(q);check(lastStatus,"Sold");check(balance,2*unit);check(data:totals(),0)
doneSale(q);check(balance,2*unit)
-- Stale and wallet-overflow paths leave stock unchanged.
assert(data:grantCopy(pool[1],2));offer=data:quote({firstId},1);local stale=offer
assert(data:lock({firstId},true)==1);doneSale(stale);check(lastStatus,"Declined");check(data:get(firstId).quantity,2)
assert(data:lock({firstId},false)==1);balance=MAX
offer=data:quote({firstId},1);doneSale(offer);check(lastStatus,"Declined");check(balance,MAX);check(data:get(firstId).quantity,2)
check(data:capacityFor(unit),math.floor((MAX-2*unit)/unit))
assert(not data:grantCopy(pool[1],data:capacityFor(unit)+1))
for tier=1,7 do
 check(OpeningMotion.Duration(tier,false),8);check(OpeningMotion.Duration(tier,true),.2)
 local profile=OpeningMotion.Profile(tier)
 assert(profile.a<profile.reel and profile.reel<profile.lock and profile.lock<8)
 local settled
 OpeningMotion.Begin({tier=tier,reduced=false,callbacks={frame=function()end,complete=function()settled=true end}})
 frameCallback(7.999);assert(not settled);frameCallback(.00101);assert(settled and not frameCallback)
end
check(upgrade.model:quote("speed").value,8)
assert(upgrade.model:buy("speed"));check(upgrade.model:quote("speed").value,7.9)
assert(not upgrade.model:buy("luck") and not upgrade.model:buy("slots"))
local reducedOK
OpeningMotion.Begin({tier=1,reduced=true,callbacks={frame=function()end,complete=function()reducedOK=true end}})
frameCallback(.199);assert(not reducedOK);frameCallback(.00101);assert(reducedOK)
local zero=InventoryModel.new()
check(zero:totals(),0)
print("PASS extracted production click, start, award, inventory sale and opening clock. Empty/zero start, click funding, reject insufficient before draw, one experience-copy grant, close retains it, lock/duplicate/overflow protected, inventory credited exactly, all seven 8-second profiles, reduced motion 0.2, speed upgrade 7.9, unavailable upgrades fail closed.")

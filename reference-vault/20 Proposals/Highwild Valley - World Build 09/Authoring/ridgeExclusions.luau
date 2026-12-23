-- Highwild 09. Coordinates are absolute X, ground Y, Z. Do not duplicate local identifiers downstream.
local rhV = Vector3.new
local rhRoads = {
 -- 1 eastern ice escarpment upper route, toward Stag Lodge
 {rhV(345,252,-197),rhV(365,252,-209),rhV(400,245,-253),rhV(392,230,-309),rhV(446,212,-364),rhV(493,203,-388),rhV(500,188,-446),rhV(468,188,-488),rhV(456,188,-540),rhV(330,188,-540)},
 -- 2 snowy foot route, kept on south flank of railway before dropping under it
 {rhV(330,188,-540),rhV(329,188,-515),rhV(325,188,-505),rhV(297,188,-505),rhV(297,188,-531),rhV(290,188,-538),rhV(260,174,-511),rhV(225,158,-512),rhV(195,144,-544),rhV(170,144,-581),rhV(161,144,-591),rhV(146,144,-591),rhV(127,144,-603),rhV(112,144,-612),rhV(36,144,-612)},
 -- 3 high pass hamlet to castle. Stay to south of overhead rail.
 {rhV(36,144,-612),rhV(16,144,-595),rhV(-25,156,-583),rhV(-53,168,-580),rhV(-87,184,-595),rhV(-109,184,-626),rhV(-206,184,-626)},
 -- 4 western valley trail, slopes of obsidian and scoria
 {rhV(-206,184,-626),rhV(-253,177,-648),rhV(-302,164,-648),rhV(-362,140,-616),rhV(-404,135,-574),rhV(-472,147,-573),rhV(-514,153,-605),rhV(-577,140,-592),rhV(-600,132,-533),rhV(-645,120,-495),rhV(-655,112,-430),rhV(-607,108,-362),rhV(-547,120,-339),rhV(-500,136,-338),rhV(-447,146,-300)},
 -- 5 Coalheart Kiln southwest gallery from den apron to cinder highway
 {rhV(-242,274.5,-151),rhV(-252,274,-135),rhV(-286,263,-124),rhV(-327,243,-130),rhV(-346,226,-165),rhV(-379,207,-188),rhV(-418,191,-182),rhV(-464,176,-199),rhV(-473,160,-240),rhV(-447,146,-300)},
 -- 6 lower highland road to Build06 Rainshadow trail. Zero reliance on vehicles/truss stops.
 {rhV(-155,15.3,239),rhV(-180,16,238),rhV(-220,23,219),rhV(-267,32,221),rhV(-307,44,185),rhV(-355,55,167),rhV(-411,68,181),rhV(-458,79,149),rhV(-478,82,108),rhV(-452,80,77),rhV(-460,92,23),rhV(-498,105,-24),rhV(-534,115,-59),rhV(-560,123,-104),rhV(-555,126,-168),rhV(-518,140,-215),rhV(-473,160,-240)},
 -- 7 river ravine south of castle. Timber crossing X−42..34 at Y176
 {rhV(-206,184,-626),rhV(-201,184,-609),rhV(-195,184,-591),rhV(-195,184,-579),rhV(-189,162,-545),rhV(-147,153,-532),rhV(-103,158,-545),rhV(-72,176,-518),rhV(-42,176,-510),rhV(34,176,-510),rhV(84,161,-483),rhV(136,139,-475),rhV(166,135,-503),rhV(195,144,-544)},
 -- 8 lower pass across wooded gorge to red crags
 {rhV(-189,162,-545),rhV(-207,140,-501),rhV(-259,119,-470),rhV(-310,103,-457),rhV(-336,87,-422),rhV(-384,92,-406),rhV(-403,110,-373),rhV(-395,128,-328),rhV(-447,146,-300)},
 -- 9 through gully, climbs to the north on the lee of Pinion Wood
 {rhV(-310,103,-457),rhV(-294,109,-499),rhV(-315,129,-553),rhV(-349,130,-566),rhV(-362,140,-616)},
 -- 10 snowy high lake route behind rail: join hamlet from north and lodge from east.
 {rhV(36,144,-612),rhV(36,144,-654),rhV(57,146,-689),rhV(120,158,-725),rhV(197,160,-696),rhV(254,165,-702),rhV(314,179,-680),rhV(372,179,-692),rhV(430,188,-664),rhV(462,185,-618),rhV(456,188,-540)},
 -- 11 west vent summit lookout
 {rhV(-655,112,-430),rhV(-688,130,-463),rhV(-689,153,-520),rhV(-673,181,-582),rhV(-634,201,-619),rhV(-579,219,-653),rhV(-535,223,-655)},
 -- 12 lower ravine and crossing below the river bridge
 {rhV(-147,153,-532),rhV(-126,134,-495),rhV(-91,119,-482),rhV(-58,109,-471),rhV(-32,106,-487),rhV(-26,104,-509),rhV(-28,104,-542),rhV(-16,112,-565),rhV(6,124,-572),rhV(24,135,-573),rhV(42,144,-561),rhV(42,144,-536),rhV(57,146,-515),rhV(84,161,-483)}
}
-- Endpoint platforms plus shoulders. [left, right, north, south, level].
local rhPads={
 {350,418,-552,-471,188},{44,141,-624,-535,144},{-196,-88,-738,-614,184},
 {293,337,-569,-497,188},{107,186,-643,-598,144},{-98,-56,-642,-606,184},
 {-245,-203,-612,-576,184},{-519,-477,-588,-552,148},
 {320,352,-222,-181,252},{-551,-518,-669,-642,223},
}
local rhTransit={
 {rhV(336,252,-205),rhV(315,188,-517)},
 {rhV(315,188,-552),rhV(164,144,-624)},
 {rhV(130,144,-624),rhV(-78,184,-624)},
 {rhV(-224,184,-594),rhV(-498,148,-570)},
}
local rhRill={rhV(0,204,-410),rhV(12,182,-446),rhV(-7,142,-477),rhV(-15,125,-498),rhV(6,100,-534)}
local function rhProject(x,z,a,b)
 local vx,vz=b.X-a.X,b.Z-a.Z
 local u=math.clamp(((x-a.X)*vx+(z-a.Z)*vz)/(vx*vx+vz*vz),0,1)
 local dx,dz=x-a.X-u*vx,z-a.Z-u*vz
 return dx*dx+dz*dz,a.Y+(b.Y-a.Y)*u,u
end
local function rhGap(x,z,p)
 return math.max(0,p[1]-x,x-p[2],p[3]-z,z-p[4])
end
local function ridgeAvoid(x,z,margin)
 local m=margin or 3
 for _,p in rhPads do if rhGap(x,z,p)<m+4 then return true end end
 for _,r in rhRoads do for i=2,#r do if rhProject(x,z,r[i-1],r[i])<(m+9)^2 then return true end end end
 for _,r in rhTransit do if rhProject(x,z,r[1],r[2])<(m+17)^2 then return true end end
 for i=2,#rhRill do if rhProject(x,z,rhRill[i-1],rhRill[i])<(m+10)^2 then return true end end
 return (x-6)^2+(z+534)^2<(m+21)^2 or (x+544)^2+(z+730)^2<(m+52)^2
end


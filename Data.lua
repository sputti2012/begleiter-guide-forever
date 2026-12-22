local _, A = ...
local D = {}
A.data = D
-- Small, independently curated set of public game facts for the Alliance alpha.
D.zone = {
 [27]={"Dun Morogh","Dun Morogh",1},[37]={"Wald von Elwynn","Elwynn Forest",2},
 [48]={"Loch Modan","Loch Modan",1},[52]={"Westfall","Westfall",2},
 [49]={"Rotkammgebirge","Redridge Mountains",2},[47]={"Dämmerwald","Duskwood",2},
 [56]={"Sumpfland","Wetlands",1},[62]={"Dunkelküste","Darkshore",3},
 [63]={"Eschental","Ashenvale",3},[84]={"Sturmwind","Stormwind City",2},
 [87]={"Eisenschmiede","Ironforge",1},[25]={"Vorgebirge von Hillsbrad","Hillsbrad Foothills",1},
}
D.zone[14]={"Arathihochland","Arathi Highlands",4}
D.zone[15]={"Ödland","Badlands",5}
D.zone[17]={"Verwüstete Lande","Blasted Lands",5}
D.zone[50]={"Schlingendorntal","Stranglethorn Vale",2}
D.zone[51]={"Sümpfe des Elends","Swamp of Sorrows",5}
D.zone[66]={"Desolace","Desolace",6}
D.zone[69]={"Feralas","Feralas",6}
D.zone[70]={"Marschen von Dustwallow","Dustwallow Marsh",7}
D.zone[71]={"Tanaris","Tanaris",7}
D.zone[77]={"Teufelswald","Felwood",3}
D.zone[83]={"Winterquell","Winterspring",3}
D.zone[22]={"Westliche Pestländer","Western Plaguelands",4}
D.zone[198]={"Hyjal","Mount Hyjal",3}
D.zone[26]={"Hinterland","The Hinterlands",4}
D.zone[-55]={"Flusslande","Riverglades",4} -- Internal ID, not a Blizzard map ID.
-- Canonical Forever UI map IDs. The keys are internal zone keys, not map IDs.
-- Local names and the client's hierarchy can differ between clients.
D.zoneNames={
 [84]={"Stadt Sturmwind","Stormwind","City of Stormwind"},
 [87]={"Iron Forge","Stadt Eisenschmiede"},
 [-55]={"Die Flusslande","The Riverglades"},
}
D.mapAliases={[14]=1417,[15]=1418,[17]=1419,[22]=1422,[25]=1424,[26]=1425,[27]=1426,
 [37]=1429,[47]=1431,[48]=1432,[49]=1433,[50]=1434,[51]=1435,[52]=1436,[56]=1437,
 [62]=1439,[63]=1440,[66]=1443,[69]=1444,[70]=1445,[71]=1446,[77]=1448,[83]=1452,
 [84]=1453,[87]=1455}
D.unlockDwarf={name="Grif Wildheart",zone=27,where="Kharanos · Jägerquest ab Stufe 10",x=.458,y=.530}
D.trainer = {
 {name="Peria Lamenur",zone=27,where="Kharanos · 46,7 / 54,0",x=.467,y=.540},
 {name="Belia Thundergranite",zone=87,where="Halle der Waffen · 70,9 / 85,8",x=.709,y=.858},
 {name="Karrina Mekenda",zone=84,where="Zwergendistrikt · 67,4 / 36,8", x=.674, y=.368},
}
D.family = {
 bear={"Bär","Bear"}, cat={"Katze","Cat"}, boar={"Eber","Boar"}, wolf={"Wolf","Wolf"},
 turtle={"Schildkröte","Turtle"},scorpid={"Skorpid","Scorpid"},owl={"Raubvogel","Bird of Prey"},carrion={"Aasvogel","Carrion Bird"},
 spider={"Spinne","Spider"}, crab={"Krebs","Crab"}, croc={"Krokilisk","Crocolisk"},
}
D.abilities = {
 growl={de="Knurren",en="Growl",trainer=true,levels={ [1]=1,[2]=10,[3]=20,[4]=30,[5]=40,[6]=50,[7]=60 }},
 claw={de="Kralle",en="Claw",families={bear=true,cat=true,crab=true,owl=true,carrion=true,scorpid=true},levels={ [1]=1,[2]=8,[3]=16,[4]=24,[5]=32,[6]=40,[7]=48,[8]=56 }},
 bite={de="Beißen",en="Bite",families={bear=true,cat=true,boar=true,wolf=true,spider=true,croc=true,turtle=true,carrion=true},
       aliases={"Biss"},levels={ [1]=1,[2]=8,[3]=16,[4]=24,[5]=32,[6]=40,[7]=48,[8]=56 }},
 armor={de="Natürliche Rüstung",en="Natural Armor",trainer=true,levels={ [1]=1,[2]=12,[3]=18,[4]=24,[5]=30,[6]=36,[7]=42,[8]=48,[9]=54,[10]=60 }},
 stamina={de="Große Ausdauer",en="Great Stamina",trainer=true,levels={ [1]=1,[2]=12,[3]=18,[4]=24,[5]=30,[6]=36,[7]=42,[8]=48,[9]=54,[10]=60 }},
}
-- Pet spell IDs verified in Forever; never inferred from action IDs.
D.petSpellIDs={}
for k,ids in pairs({claw={16827,16828,16829,16830,16831,16832,3010,3009},
                    growl={2649,14916,14917,14918,14919,14920,14921}}) do
 for rank,id in ipairs(ids) do D.petSpellIDs[id]={k,rank} end
end
D.petSpellIDs[17256]={"bite",3} -- Forever: Beißen Rang 3
-- name, family, creature level range, zone, skills, availability. English fallback for unverified German names.
local function beast(name,family,lo,hi,zone,teaches,flag)
 return {name=name,family=family,lo=lo,hi=hi,zone=zone,teaches=teaches or {},flag=flag}
end
D.beasts = {
 beast("Eisklauenbär","bear",7,8,27,{claw=1}),
 beast("Winterwolf","wolf",7,8,27,{bite=1}),
 beast("Gray Forest Wolf","wolf",7,8,37,{bite=1}),
 beast("Junger Waldbär","bear",8,9,37,{claw=2}),
 beast("Ghostfang","cat",10,10,27,{claw=2},"Selten"),
 beast("Mangeclaw","bear",11,11,27,{claw=2},"Questgegner"),
 beast("Distelbär","bear",11,12,62,{claw=2}),
 beast("Black Bear Patriarch","bear",16,17,48,{claw=3}),
 beast("Küstenkriecher","crab",17,18,52,{claw=3}),
 beast("Ghost Saber","cat",19,20,62,{claw=3},"Besonderer Spawn"),
 beast("Elder Ashenvale Bear","bear",25,26,63,{claw=4}),
 beast("Mondpirscher","cat",14,15,62),
 beast("Starving Mountain Lion","cat",23,24,25),
 beast("Prowler","wolf",9,10,37,{bite=2}),
 beast("Forest Lurker","spider",10,11,48,{bite=2}),
 beast("Kojote","wolf",10,11,52,{bite=2}),
 beast("Wood Lurker","spider",17,18,48,{bite=3}),
 beast("Greater Tarantula","spider",19,20,49,{bite=3}),
 beast("Green Recluse","spider",21,22,47,{bite=3}),
 beast("Black Ravager","wolf",24,25,47,{bite=4}),
 beast("Giant Wetlands Crocolisk","croc",25,26,56,{bite=4}),
 beast("Ghostpaw Alpha","wolf",27,28,63,{bite=4}),
 beast("Giant Ashenvale Bear","bear",29,30,63),
 beast("Young Stranglethorn Tiger","cat",30,31,50),
 beast("Scorpashi Lasher","scorpid",34,35,66,{claw=5}),
 beast("Giant Plains Creeper","spider",35,36,14,{bite=5}),
 beast("Crag Coyote","wolf",35,36,15,{bite=5}),
 beast("Drywallow Crocolisk","croc",35,36,70,{bite=5}),
 beast("Ridge Stalker","cat",36,37,15),
 beast("Low Plains Buzzard","carrion",37,38,-55,{claw=5}),
 beast("Scorpid Hunter","scorpid",40,41,71,{claw=6}),
 beast("Silt Crawler","crab",40,41,51,{claw=6}),
 beast("Drywallow Daggermaw","croc",40,41,70,{bite=6}),
 beast("Longtooth Runner","wolf",40,41,69,{bite=6}),
 beast("Ridge Stalker Patriarch","cat",40,41,15),
 beast("Ironfur Bear","bear",41,42,69,{claw=6}),
 beast("King Bangalash","cat",43,43,50,{claw=6},"Elite"),
 beast("Ironfur Patriarch","bear",48,49,69,{claw=7}),
 beast("Angerclaw Mauler","bear",49,50,77,{claw=7}),
 beast("Saltwater Snapjaw","turtle",49,50,26,{bite=7}),
 beast("Felpaw Ravager","wolf",51,52,77,{bite=7}),
 beast("Diseased Wolf","wolf",53,54,22,{bite=7}),
 beast("Frostsaber Cub","cat",55,56,83),
 beast("Diseased Grizzly","bear",55,56,22,{claw=7}),
 beast("Ghostfang Alpha","wolf",56,57,198,{bite=8}),
 beast("Elder Shardtooth","bear",57,58,83,{claw=8}),
}

-- Read as search areas, not exact or currently occupied spawns.
D.searchAreas={
 ["Küstenkriecher"]={[52]={.32,.81,"Südwestküste"}},
 ["Wood Lurker"]={[48]={.758,.38,"Östliches Seeufer"}},
 ["Green Recluse"]={[47]={.68,.23,"Nordöstlicher Dämmerwald"}},
}

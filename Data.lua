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
 [198]={"Mount Hyjal","Berg Hyjal"},
 [-55]={"Die Flusslande","The Riverglades"},
}
D.mapAliases={[14]=1417,[15]=1418,[17]=1419,[22]=1422,[25]=1424,[26]=1425,[27]=1426,
 [37]=1429,[47]=1431,[48]=1432,[49]=1433,[50]=1434,[51]=1435,[52]=1436,[56]=1437,
 [62]=1439,[63]=1440,[66]=1443,[69]=1444,[70]=1445,[71]=1446,[77]=1448,[83]=1452,
 [84]=1453,[87]=1455,[198]=2482,[-55]=2548}
D.unlockDwarf={name="Grif Wildheart",zone=27,where="Kharanos · Jägerquest ab Stufe 10",x=.458,y=.530}
D.trainer = {
 {name="Peria Lamenur",zone=27,where="Kharanos · 46,7 / 54,0",x=.467,y=.540},
 {name="Belia Thundergranite",zone=87,where="Halle der Waffen · 70,9 / 85,8",x=.709,y=.858},
 {name="Karrina Mekenda",zone=84,where="Zwergendistrikt · 67,4 / 36,8", x=.674, y=.368},
}
D.family = {
 bear={"Bär","Bear"}, cat={"Katze","Cat"}, boar={"Eber","Boar"}, wolf={"Wolf","Wolf"},
 turtle={"Schildkröte","Turtle"},scorpid={"Skorpid","Scorpid"},owl={"Raubvogel","Bird of Prey","Eule","Owl"},carrion={"Aasvogel","Carrion Bird"},
 spider={"Spinne","Spider"}, crab={"Krebs","Crab","Krabbe"}, croc={"Krokilisk","Crocolisk"},
 bat={"Fledermaus","Bat"}, fox={"Fuchs","Fox"}, gorilla={"Gorilla","Gorilla"}, hyena={"Hyäne","Hyena"},
 raptor={"Raptor","Raptor"}, tallstrider={"Weitschreiter","Tallstrider","Schreiter","Plainstrider"},
 windserpent={"Windnatter","Wind Serpent","Windserpent"},
}
-- The five curated core skills retain their existing learning sources.
-- Only family eligibility changed, based on the publicly documented
-- in-game families and ability rules; no additional creature database imported.
D.abilities = {
 growl={de="Knurren",en="Growl",trainer=true,levels={ [1]=1,[2]=10,[3]=20,[4]=30,[5]=40,[6]=50,[7]=60 }},
 claw={de="Kralle",en="Claw",families={bear=true,cat=true,crab=true,owl=true,carrion=true,scorpid=true,raptor=true},levels={ [1]=1,[2]=8,[3]=16,[4]=24,[5]=32,[6]=40,[7]=48,[8]=56 }},
 bite={de="Beißen",en="Bite",families={bear=true,cat=true,boar=true,wolf=true,spider=true,croc=true,turtle=true,carrion=true,bat=true,fox=true,gorilla=true,hyena=true,raptor=true,tallstrider=true,windserpent=true},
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

-- One independently selected search point per curated creature and zone.
-- See docs/fundorte.md for the Forever references. These are not live spawns.
D.searchAreas={
 ["Eisklauenbär"]={[27]={0.621,0.54,"Eisklauenbär"}},
 ["Winterwolf"]={[27]={0.512,0.44,"Winterwolf"}},
 ["Gray Forest Wolf"]={[37]={0.593,0.698,"Gray Forest Wolf"}},
 ["Junger Waldbär"]={[37]={0.434,0.661,"Junger Waldbär"}},
 ["Ghostfang"]={[27]={0.82,0.55,"Ghostfang (selten)"}},
 ["Mangeclaw"]={[27]={0.797,0.363,"Mangeclaw"}},
 ["Distelbär"]={[62]={0.374,0.497,"Distelbär"}},
 ["Black Bear Patriarch"]={[48]={0.706,0.37,"Black Bear Patriarch"}},
 ["Küstenkriecher"]={[52]={0.32,0.81,"Südwestküste"}},
 ["Ghost Saber"]={[62]={0.612,0.216,"Ghost Saber · Katzenfigurinen"}},
 ["Elder Ashenvale Bear"]={[63]={0.702,0.547,"Elder Ashenvale Bear"}},
 ["Mondpirscher"]={[62]={0.376,0.688,"Mondpirscher"}},
 ["Starving Mountain Lion"]={[25]={0.554,0.26,"Starving Mountain Lion"}},
 ["Prowler"]={[37]={0.724,0.668,"Prowler"}},
 ["Forest Lurker"]={[48]={0.261,0.189,"Forest Lurker"}},
 ["Kojote"]={[52]={0.422,0.304,"Kojote"}},
 ["Wood Lurker"]={[48]={0.758,0.38,"Östliches Seeufer"}},
 ["Greater Tarantula"]={[49]={0.449,0.418,"Greater Tarantula"}},
 ["Green Recluse"]={[47]={0.68,0.23,"Nordöstlicher Dämmerwald"}},
 ["Black Ravager"]={[47]={0.675,0.355,"Black Ravager"}},
 ["Giant Wetlands Crocolisk"]={[56]={0.171,0.273,"Giant Wetlands Crocolisk"}},
 ["Ghostpaw Alpha"]={[63]={0.678,0.713,"Ghostpaw Alpha"}},
 ["Giant Ashenvale Bear"]={[63]={0.927,0.561,"Giant Ashenvale Bear"}},
 ["Young Stranglethorn Tiger"]={[50]={0.324,0.132,"Young Stranglethorn Tiger"}},
 ["Scorpashi Lasher"]={[66]={0.589,0.442,"Scorpashi Lasher"}},
 ["Giant Plains Creeper"]={[14]={0.477,0.399,"Giant Plains Creeper"}},
 ["Crag Coyote"]={[15]={0.553,0.193,"Crag Coyote"}},
 ["Drywallow Crocolisk"]={[70]={0.407,0.275,"Drywallow Crocolisk"}},
 ["Ridge Stalker"]={[15]={0.665,0.364,"Ridge Stalker"}},
 ["Low Plains Buzzard"]={[-55]={0.64,0.478,"Low Plains Buzzard"}},
 ["Scorpid Hunter"]={[71]={0.584,0.254,"Scorpid Hunter"}},
 ["Silt Crawler"]={[51]={0.74,0.039,"Silt Crawler"}},
 ["Drywallow Daggermaw"]={[70]={0.385,0.7,"Drywallow Daggermaw"}},
 ["Longtooth Runner"]={[69]={0.676,0.474,"Longtooth Runner"}},
 ["Ridge Stalker Patriarch"]={[15]={0.26,0.64,"Ridge Stalker Patriarch"}},
 ["Ironfur Bear"]={[69]={0.588,0.612,"Ironfur Bear"}},
 ["King Bangalash"]={[50]={0.374,0.358,"King Bangalash (Elite)"}},
 ["Ironfur Patriarch"]={[69]={0.478,0.254,"Ironfur Patriarch"}},
 ["Angerclaw Mauler"]={[77]={0.426,0.651,"Angerclaw Mauler"}},
 ["Saltwater Snapjaw"]={[26]={0.748,0.632,"Saltwater Snapjaw"}},
 ["Felpaw Ravager"]={[77]={0.512,0.147,"Felpaw Ravager"}},
 ["Diseased Wolf"]={[22]={0.458,0.465,"Diseased Wolf"}},
 ["Frostsaber Cub"]={[83]={0.539,0.118,"Frostsaber Cub"}},
 ["Diseased Grizzly"]={[22]={0.517,0.557,"Diseased Grizzly"}},
 ["Ghostfang Alpha"]={[198]={0.27,0.43,"Ghostfang Alpha"}},
 ["Elder Shardtooth"]={[83]={0.624,0.526,"Elder Shardtooth"}},
}

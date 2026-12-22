local _, A = ...
-- Adapted factual vendor records from FindingAmmo 1.1.1 by Icekei (MIT),
-- original database reference: Wowhead WoW Forever, 2026-12-11.
-- See Media/AMMO-DATA-LICENSE.txt. No Finder UI or executable code reused.
-- Allianz + neutral, only ordinary level-based ammunition; travelling
-- sellers and special/reputation ammunition deliberately excluded.
local D = A.data
local zones={}
for key,id in pairs(D.mapAliases) do zones[id]=key end
local extra={
 [1416]={"Alteracgebirge","Alterac Mountains"},[1423]={"Östliche Pestländer","Eastern Plaguelands"},
 [1427]={"Sengende Schlucht","Searing Gorge"},[1438]={"Teldrassil","Teldrassil"},
 [1441]={"Tausend Nadeln","Thousand Needles"},[1442]={"Steinkrallengebirge","Stonetalon Mountains"},
 [1447]={"Azshara","Azshara"},[1449]={"Krater von Un'Goro","Un'Goro Crater"},
 [1450]={"Mondlichtung","Moonglade"},[1451]={"Silithus","Silithus"},[1457]={"Darnassus","Darnassus"},
 [2521]={"Zephras-Insel","Zephras Isle"},
}
for id,z in pairs(extra) do
 local key=-id
 z[3]=key;D.zone[key]=z;D.mapAliases[key]=id;zones[id]=key
end
local records={
 {151,"Brog Hamfist",1429,0.438,0.660,{2512,2516}},
 {152,"Brother Danil",1429,0.474,0.414,{2512,2516}},
 {227,"Mabel Solaj",1431,0.738,0.456,{2515,3030,2519,3033}},
 {228,"Avette Fellwood",1431,0.730,0.444,{2512,2515,3030,11285}},
 {491,"Quartermaster Lewis",1436,0.568,0.472,{2512,2515,2516,2519}},
 {734,"Corporal Bluth",1434,0.380,0.030,{2515,3030,11285,2519,3033,11284}},
 {789,"Kimberly Hiett",1433,0.218,0.454,{2512,2515,3030}},
 {791,"Lindsay Ashlock",1433,0.234,0.474,{2512,2515,2516,2519}},
 {829,"Adlin Pridedrift",1426,0.300,0.714,{2512,2516}},
 {1198,"Rallic Finn",1429,0.832,0.660,{2512,2515}},
 {1243,"Hegnar Rumbleshot",1426,0.406,0.650,{2516,2519}},
 {1250,"Drake Lindgren",1429,0.830,0.664,{2512,2516}},
 {1285,"Thurman Mullby",1453,0.644,0.720,{2512,2515,3030,11285,2516,2519,3033,11284}},
 {1287,"Marda Weller",1453,0.640,0.684,{2512,2515,3030}},
 {1297,"Lina Stover",1453,0.584,0.690,{2512,2515,3030,2516,2519,3033,11284}},
 {1298,"Frederick Stover",1453,0.584,0.690,{2512,2515,3030,11285}},
 {1448,"Neal Allen",1437,0.106,0.568,{2515,3030,2519,3033}},
 {1452,"Gruham Rumdnul",1437,0.120,0.578,{2515,3030,2519,3033}},
 {1459,"Naela Trance",1437,0.112,0.584,{2512,2515}},
 {1461,"Murndan Derth",1437,0.114,0.594,{2516,2519,3033,11284}},
 {1462,"Edwina Monzor",1437,0.110,0.584,{2512,2515,3030}},
 {1469,"Vrok Blunderblast",1432,0.352,0.426,{2516,2519}},
 {1668,"William MacGregor",1436,0.574,0.538,{2512,2515}},
 {1682,"Yanni Stoutheart",1432,0.348,0.484,{2512,2515,2516,2519}},
 {1685,"Xandar Goodbeard",1432,0.824,0.632,{2512,2515,2516,2519}},
 {1686,"Irene Sureshot",1432,0.830,0.634,{2516,2519,3033}},
 {1687,"Cliff Hadin",1432,0.830,0.630,{2512,2515}},
 {1691,"Kreg Bilmn",1426,0.472,0.524,{2512,2516}},
 {2084,"Natheril Raincaller",1452,0.514,0.308,{2515,3030,11285,2519,3033,11284}},
 {2803,"Malygen",1448,0.622,0.254,{2515,3030,11285,2519,3033,11284}},
 {2808,"Vikki Lonsav",1417,0.464,0.474,{2515,3030,11285,2519,3033,11284}},
 {2839,"Haren Kanmae",1434,0.282,0.744,{2512,2515,3030,11285}},
 {3053,"Synge",1441,0.804,0.768,{2516,2519,3033,11284}},
 {3088,"Henry Chapal",1433,0.186,0.414,{2516,2519,3033}},
 {3541,"Sarah Raycroft",1424,0.490,0.552,{2515,3030,11285,2519,3033,11284}},
 {3587,"Lyrai",1438,0.594,0.410,{2512,2516}},
 {3589,"Keina",1438,0.594,0.412,{2512,2515}},
 {3608,"Aldia",1438,0.554,0.572,{2512,2516}},
 {3610,"Jeena Featherbow",1438,0.558,0.592,{2512,2515}},
 {3951,"Bhaldaran Ravenshade",1440,0.502,0.672,{2512,2515}},
 {3962,"Haljan Oakheart",1440,0.348,0.508,{2515,3030,2519,3033}},
 {4084,"Chylina",1442,0.354,0.062,{2512,2515,2516,2519}},
 {4170,"Ellandrieth",1457,0.644,0.530,{2512,2515,3030,2516,2519,3033}},
 {4173,"Landria",1457,0.630,0.676,{2512,2515,3030,11285}},
 {4182,"Dalmond",1439,0.374,0.404,{2512,2515,2516,2519}},
 {4203,"Ariyell Skyshadow",1457,0.584,0.444,{2512,2515}},
 {4241,"Mydrannul",1457,0.700,0.444,{2512,2515,2516,2519}},
 {4889,"Torq Ironblast",1445,0.674,0.480,{2516,2519,3033,11284}},
 {4892,"Jensen Farran",1445,0.678,0.498,{2512,2515,3030,11285}},
 {4896,"Charity Mipsy",1445,0.674,0.514,{2515,3030,11285,2519,3033,11284}},
 {5101,"Bryllia Ironbrand",1455,0.390,0.734,{2515,3030,11285,2519,3033,11284}},
 {5122,"Skolmin Goldfury",1455,0.712,0.676,{2512,2515,3030,11285}},
 {5123,"Bretta Goldfury",1455,0.722,0.658,{2516,2519,3033,11284}},
 {5510,"Thulman Flintcrag",1453,0.618,0.362,{2516,2519}},
 {7942,"Faralorn",1444,0.306,0.434,{2512,2515,3030,11285,2516,2519,3033,11284}},
 {7976,"Thalgus Thunderfist",1455,0.608,0.898,{2512,2515,3030,2516,2519}},
 {8131,"Blizrik Buckshot",1446,0.508,0.274,{2516,2519,3033,11284}},
 {8139,"Jabbey",1446,0.670,0.220,{2515,3030,11285,2519,3033,11284}},
 {11038,"Caretaker Alen",1423,0.698,0.536,{2515,3030,11285,2519,3033,11284}},
 {11184,"Wixxrak",1452,0.616,0.380,{2516,2519,3033,11284}},
 {12021,"Daeolyn Summerleaf",1450,0.452,0.344,{2515,3030,11285,2519,3033,11284}},
 {12029,"Narianna",1450,0.532,0.426,{2512,2515,3030}},
 {12959,"Nergal",1449,0.432,0.078,{2515,3030,11285,2519,3033,11284}},
 {12960,"Christi Galvanis",1443,0.664,0.068,{2512,2515,3030,11285,2516,2519,3033,11284}},
 {14301,"Brinna Valanaar",1447,0.120,0.782,{2512,2515,3030,11285}},
 {14624,"Master Smith Burninate",1427,0.384,0.284,{2515,3030,11285,2519,3033,11284}},
 {15174,"Calandrath",1451,0.518,0.390,{2515,3030,11285,2519,3033,11284}},
 {28989,"Aemara",1416,0.172,0.714,{2512,2515,3030}},
 {43411,"Lenedil Moonwing",2482,0.708,0.504,{2512,2515,3030,11285,2516,2519,3033,11284}},
 {251537,"Uualia Suncrest",2521,0.428,0.244,{2512,2516}},
 {252390,"Antelariaa Cloudgaze",2521,0.630,0.778,{2512,2515,2516,2519}},
 {254358,"Veena Vericloud",2521,0.446,0.454,{2512,2515,2516,2519}},
 {255895,"Grizzek",2548,0.766,0.532,{2515,3030,11285,2519,3033,11284}},
 {255897,"Friz Frazzlespark",2548,0.772,0.528,{2515,3030,11285,2519,3033,11284}},
 {257421,"Tephri Thriceforged",2521,0.448,0.442,{2512,2515}},
 {258380,"Caitir Flinthew",2482,0.156,0.504,{2512,2516}},
 {259860,"Martha Wellsworth",2548,0.642,0.840,{2515,3030,11285,2519,3033,11284}},
 {260566,"Fizzix Boomshot",2548,0.784,0.536,{2516,2519,3033,11284}},
}
D.ammoBase={}
D.ammoVendors={} -- local observations only, never seeded from the list
for _,r in ipairs(records) do
 assert(zones[r[3]], "unknown ammunition map")
 D.ammoBase[#D.ammoBase+1]={npc=r[1],name=r[2],map=r[3],zone=zones[r[3]],x=r[4],y=r[5],items=r[6],ammo=true,bundled=true}
end

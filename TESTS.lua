local A={}
for _,file in ipairs({"Data","Model","AmmoData","Ammo","Training"}) do assert(loadfile(""..file..".lua"))("BegleiterGuide",A) end
local M,D=A.model,A.data
assert(#D.beasts>=15)
for _,b in ipairs(D.beasts) do
 assert(D.zone[b.zone] and D.family[b.family] and b.lo<=b.hi)
 for key,r in pairs(b.teaches) do assert(D.abilities[key].levels[r]) end
end
assert(M.scale(nil)==100 and M.scale(86)==85 and M.scale(102)==100 and M.scale(300)==140 and M.scale(0/0)==100)
local x,y=M.placement(100,100,60,70,-1,2)
assert(x==30 and y==65)
assert(M.zone(0,"Wald von Elwynn")==37 and M.zone(nil,"Loch Modan")==48)
assert(M.family("Bär")=="bear" and M.family("Cat")=="cat" and M.family("gar nichts")==nil)
local key,rank=M.spellRank("Kralle","Rang 2");assert(key=="claw" and rank==2)
assert(not M.spellRank("Knurren",""))
local k,r=M.spellRank("Kralle","",16829);assert(k=="claw" and r==3)
k,r=M.spellRank(nil,nil,14917);assert(k=="growl" and r==3)
k,r=M.spellRank("Kralle (Rang 3)","");assert(k=="claw" and r==3)
assert(not M.spellRank("Kralle","25 Fokus"))
assert(not M.spellRank("Kralle",nil,999999))
local function get(ctx,key)
 for _,p in ipairs(M.plan(ctx)) do if p.id==key then return p end end
end
-- Independently enumerated expected core-skill matrix, not a check against
-- the implementation's own membership sets.
local expected={
 bear="cb",cat="cb",raptor="cb",carrion="cb",
 crab="c",owl="c",scorpid="c",
 boar="b",wolf="b",spider="b",croc="b",turtle="b",bat="b",fox="b",
 gorilla="b",hyena="b",tallstrider="b",windserpent="b",
}
local count=0
for family,names in pairs(D.family) do
 count=count+1
 local abilities=assert(expected[family],family)
 for _,name in ipairs(names) do assert(M.family(name)==family, name) end
 for lvl=10,60 do
  local context={faction="Alliance",level=lvl,petLevel=lvl,pet="Test",family=family,zone=84}
  assert((get(context,"claw")~=nil)==(abilities:find("c")~=nil),family)
  assert((get(context,"bite")~=nil)==(abilities:find("b")~=nil),family)
  for _,id in ipairs({"growl","armor","stamina"}) do assert(get(context,id),family) end
 end
end
assert(count==18)
for family in pairs(expected) do assert(D.family[family]) end
assert(M.family(" RAPTOR ")=="raptor" and M.family("HYÄNE")=="hyena" and M.family("Wind  Serpent")=="windserpent")
assert(M.family("Eule")=="owl" and M.family("Krabbe")=="crab" and M.family("Schreiter")=="tallstrider")
assert(not M.family("unbekannt") and not M.family(nil) and not M.family(11))
local secretFamily={}
issecretvalue=function(v)return v==secretFamily end
assert(not M.family(secretFamily))
issecretvalue=nil
local carnage={faction="Alliance",level=36,petLevel=33,pet="Carnage",family=M.family("Raptor"),zone=84}
assert(get(carnage,"claw").rank==5 and get(carnage,"claw").source)
assert(get(carnage,"bite").rank==5 and get(carnage,"bite").source)
print("18 Familien: deutsche/englische Erkennung, Aliasnamen und zulässige Grundfähigkeiten: OK")
local demo=M.demo()
local p=get(demo,"claw")
assert(p and p.rank==2 and p.source.name=="Junger Waldbär" and not p.petConfirmed)
p=get(demo,"growl");assert(p and p.rank==2 and p.trainer.zone==84)
demo.manual.claw=2;assert(get(demo,"claw").learned)
demo.petRanks.claw=2;assert(get(demo,"claw").petConfirmed)
local other=M.demo();assert(not get(other,"claw").learned)
other.family="boar";assert(not get(other,"claw") and get(other,"bite"))
other.family=nil;assert(not get(other,"bite") and get(other,"growl"))
other.family="bear";other.level=24;other.petLevel=24
assert(get(other,"bite").rank==4 and get(other,"bite").source.lo==24)
assert(get(other,"claw").rank==4 and get(other,"claw").source==nil)
other.petLevel=14;assert(get(other,"claw").rank==2)
for _,b in ipairs(M.tames(other,function() return true end)) do assert(b.b.lo<=other.level) end
other.level=9;assert(#M.plan(other)==0)
other.level=31;assert(#M.plan(other)>0)
other.level=10;other.faction="Horde";assert(#M.plan(other)==0)
local high={faction="Alliance",race="Dwarf",family="bear",level=9,zone=27}
assert(M.phase(high)=="prepare" and M.unlock(high).name=="Grif Wildheart" and #M.plan(high)==0)
high.level=1;assert(M.phase(high)=="prepare")
high.level=10;assert(M.phase(high)=="train" and get(high,"growl").rank==2)
high.level=32; high.zone=14; high.petLevel=32
assert(get(high,"claw").rank==5 and not get(high,"claw").source and get(high,"claw").future.lo==34)
high.level=35
assert(get(high,"bite").source.lo==35 and get(high,"bite").rank==5)
high.level=48;high.petLevel=48;high.zone=69
assert(get(high,"claw").rank==7 and get(high,"claw").source.zone==69)
assert(get(high,"bite").rank==7 and get(high,"bite").future.lo==49)
high.level=60;high.petLevel=60;high.zone=83
assert(get(high,"claw").rank==8 and get(high,"claw").source.zone==83)
assert(get(high,"bite").rank==8 and get(high,"bite").source.lo==56)
assert(get(high,"armor").rank==10 and get(high,"stamina").rank==10 and get(high,"growl").rank==7)
high.level=61;assert(M.phase(high)=="unsupported" and #M.plan(high)==0)
-- Locale and coordinate rules for existing and future sources.
assert(M.zone(1453,"unbekannt")==84 and M.zone(nil,"Stadt Sturmwind")==84)
assert(M.zone(1453,"Stormwind")==84 and M.zone(nil,"The Riverglades")==-55)
for key,id in pairs(D.mapAliases) do assert(D.zone[key] and M.zone(id)==key) end
for _,row in ipairs(D.trainer) do
 local x,y,label,isArea=M.mapLocation(row)
 assert(x and y and label==row.name and not isArea)
end
assert(M.mapLocation(D.unlockDwarf)==.458)
assert(M.zone(2482)==198 and M.zone(2548)==-55)
for _,row in ipairs(D.beasts) do
 local x,y,label,isArea=M.mapLocation(row)
 assert(x and y and label and isArea and D.mapAliases[row.zone],row.name.." fehlt ein Suchpunkt oder eine Karten-ID")
end

for name,byZone in pairs(D.searchAreas) do
 for zone,pos in pairs(byZone) do
  local found
  for _,row in ipairs(D.beasts) do
   if row.name==name and row.zone==zone then found=row;break end
  end
  local x,y,label,isArea=M.mapLocation(found)
  assert(x==pos[1] and y==pos[2] and label==pos[3] and isArea)
 end
end
local future={zone=52,name="Neuer Fundort",x=.5,y=.7}
assert(M.mapLocation(future)==.5)
future.y=1.1;assert(not M.mapLocation(future))
future.x=nil;assert(not M.mapLocation(future))
future.zone=999999;future.x=.5;future.y=.7;assert(not M.mapLocation(future))
-- Every level, family and supported zone: all suggested rows must be usable by
-- the same resolver; entries without position are an intentional zone-only.
for level=1,60 do for family in pairs(D.family) do for zone in pairs(D.zone) do
 local ctx={faction="Alliance",race="Dwarf",level=level,petLevel=level,family=family,zone=zone}
 for _,p in ipairs(M.plan(ctx)) do
  local source=p.source or p.trainer or p.future
  if source then
   assert(D.zone[source.zone])
   local x,y=M.mapLocation(source)
   assert((not x and not y) or (x>=0 and x<=1 and y>=0 and y<=1))
  end
 end
end end end
print("Daten, Stufe 1–60, Zähmquest, Ränge, Fundorte und Vorschau: OK")

-- Exact rank knowledge and future eligibility.
local check={faction="Alliance",race="Dwarf",level=22,pet="Gringer",petLevel=21,family="cat",petRanks={claw=2},petBookReadable=true}
local nextRank=M.nextUpgrade(check)
assert(nextRank.id=="claw" and nextRank.rank==4 and nextRank.min==24 and nextRank.sourceLevel==25 and nextRank.count==4)
check.hunterRanks={claw={[4]=true}}
assert(not get(check,"claw").hunterKnown)
check.hunterRanks.claw[3]=true
assert(get(check,"claw").hunterKnown and not get(check,"claw").petConfirmed)
check.trainingCosts={claw={[3]=9}};assert(get(check,"claw").cost==9)
local T=A.training;local known=T.sanitize({claw={[3]=true,[4]="yes",[99]=true},fake={[1]=true}})
assert(known.claw[3] and not known.claw[4] and not known.claw[99] and not known.fake)
ERR_LEARN_SPELL_S="Ihr habt einen neuen Zauber erlernt: %s."
assert(T.learnMessage("Ihr habt einen neuen Zauber erlernt: Beißen (Rang 3).",known) and known.bite[3])
assert(not T.learnMessage("Euer Begleiter hat Kralle (Rang 4) erlernt.",known))
assert(not T.learnMessage("Ihr habt einen neuen Zauber erlernt: Knurren.",known))
assert(T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:14918|h[Knurren]|h.",known) and known.growl[4])
assert(not T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:14919|h[Knurren (Rang 2)]|h.",known))
assert(not known.growl[5] and not known.growl[2])
check.petLevel=60;assert(not M.nextUpgrade(check))
print("Exakte Jäger-Ränge, eindeutige Lernmeldungen und nächstes Upgrade: OK")

for family in pairs(D.family) do
 for lvl=10,60 do
  local context={faction="Alliance",level=lvl,pet="Test",petLevel=lvl,family=family}
  local n=M.nextUpgrade(context)
  if n then
   assert(n.min>lvl and n.min<=60 and n.count>=1)
   assert(n.ability.trainer or n.ability.families[family])
  else assert(lvl==60) end
 end
end
print("Nächstes Upgrade für alle unterstützten Familien und Level: OK")

-- Cost data may not survive a missing spellbook, a temporary empty trainer,
-- or contradictory duplicate service entries. Positive rank knowledge does.
do
 local c={pet="Gringer",family="cat",petLevel=21,petBookReadable=true,petRanks={claw=2}}
 local rows={{"Kralle","available","Rang 3",12}}
 Enum={TrainerType={Pet=2}}
 ClassTrainerFrame={IsShown=function()return true end}
 C_Trainer={GetTrainerType=function()return 2 end}
 function GetNumTrainerServices()return #rows end
 function GetTrainerServiceInfo(i)local r=rows[i];return r[1],r[2],nil,16,r[3] end
 function GetTrainerServiceCost(i)return rows[i][4] end
 local k={}
 assert(T.scan(c,k) and k.claw[3])
 local costs,states=T.currentCosts(c)
 assert(costs.claw[3]==12 and states.claw[3]=="available")
 c.petBookReadable=false;assert(not T.currentCosts(c))
 c.petBookReadable=true;assert(not T.currentCosts(c),"old snapshot must not reappear")
 assert(T.scan(c,k));rows={}
 assert(not T.scan(c,k) and not T.currentCosts(c) and k.claw[3])
 rows={{"Kralle","available","Rang 3",12},{"Kralle","available","Rang 3",1}}
 assert(T.scan(c,k))
 costs,states=T.currentCosts(c)
 assert(costs.claw[3]==nil and states.claw[3]=="conflict")
 rows={{"Kralle","available","Rang 3",12.5}}
 assert(T.scan(c,k));costs=T.currentCosts(c);assert(costs.claw[3]==nil)
end
print("Kostensicherheit: leere, widersprüchliche und vorübergehend unlesbare Daten: OK")

-- Empty on installation; synthetic test records (not distributable game data).
do
 local F=A.ammo
 local originalBase=D.ammoBase
 assert(#D.ammoBase==78 and #D.ammoVendors==0)
 local unique={}
 for _,v in ipairs(D.ammoBase) do
  assert(v.bundled and not unique[v.npc] and D.mapAliases[v.zone]==v.map);unique[v.npc]=true
  for _,id in ipairs(v.items) do assert(F.items[id]) end
 end
 D.ammoBase={} -- isolate synthetic merchant observation tests
 assert(#D.ammoVendors==0)
 assert(#F.load(nil)==0)
 local sub=3
 GetInventoryItemID=function(_,slot) assert(slot==18);return 123 end
 GetInventorySlotInfo=function(name) assert(name=="RangedSlot");return 18 end
 C_Item={GetItemInfoInstant=function(id)assert(id==123);return id,"Weapon","Weapon","",1,2,sub end}
 assert(F.weapon()=="bullet");sub=2;assert(F.weapon()=="arrow");sub=18;assert(F.weapon()=="arrow");sub=16;assert(not F.weapon())
 C_Item.GetItemInfoInstant=function()error("unreadable")end;assert(not F.weapon())
 C_Item.GetItemNameByID=function()return nil end;assert(F.itemName(2519)=="Kugeln (Stufe 10)")
 local row={items={2512,2515,3030,11285,2516,2519,3033,11284}}
 assert(F.bestStock(row,"arrow",1)==2512 and F.bestStock(row,"arrow",24)==2515)
 assert(F.bestStock(row,"bullet",25)==3033 and F.bestStock(row,"bullet",60)==11284)
 local map,px,py=1453,.2,.3
 local function vec(x,y)return {GetXY=function()return x,y end}end
 CreateVector2D=vec
 C_Map={
  GetBestMapForUnit=function(unit)assert(unit=="player");return map end,
  GetMapInfo=function(id)return {name=({[1453]="Sturmwind",[1436]="Westfall",[9999]="Testgebiet"})[id] or "Testkarte"} end,
  GetPlayerMapPosition=function(id,unit)assert(id==map and unit=="player");return vec(px,py) end,
  GetWorldPosFromMapPos=function(id,p)
   local x,y=p:GetXY()
   if id==1453 then return 0,vec(x*1000,y*1000) end
   if id==1436 then return 0,vec(5000+x*1000,5000+y*1000) end
   if id==9999 then return 1,vec(x*1000,y*1000) end
   if id==1419 then return 0,vec(5500+x*1000,5500+y*1000) end
  end,
  GetMapWorldSize=function()return 1000,1000 end,
 }
 IsInInstance=function()return false end
 InCombatLockdown=function()return false end
 local faction="Alliance"
 UnitFactionGroup=function()return faction end
 UnitIsPlayer=function()return false end
 local visible,name,npc=true,"Testhändler A",999001
 MerchantFrame={IsShown=function()return visible end}
 UnitName=function(unit)assert(unit=="npc");return name end
 UnitGUID=function(unit)assert(unit=="npc");return "Creature-0-1-2-3-"..npc.."-00001" end
 local stock={2519,2515,12345}
 GetMerchantNumItems=function()return #stock end
 GetMerchantItemID=function(i)return stock[i] end
 function BuyMerchantItem()error("Never buy items")end
 assert(not F.scan())
 F.begin();assert(F.scan() and F.count()==1)
 assert(not F.scan() and F.count()==1)
 assert(D.ammoVendors[1].npc==999001 and #D.ammoVendors[1].items==2)
 stock={2519};assert(not F.scan() and #D.ammoVendors[1].items==2)
 stock={3033,2519};assert(F.scan() and #D.ammoVendors[1].items==3)
 -- Delayed events cannot add another merchant after closing or changing identity.
 name="Testhändler B";npc=999002;assert(not F.scan() and F.count()==1)
 F.finish();assert(not F.scan())
 px,py=.3,.4;stock={11285,2515};F.begin();assert(F.scan() and F.count()==2);F.finish()
 map=1436;px,py=.5,.5;name="Testhändler C";npc=999003;stock={2516};F.begin();assert(F.scan());F.finish()
 map=9999;px,py=.2,.3;name="Testhändler D";npc=999004;stock={2515};F.begin();assert(F.scan());F.finish()
 assert(D.mapAliases[D.ammoVendors[4].zone]==9999)
 -- Secret or unavailable GUID falls back to the exact visible merchant name
 -- and nearby point; unreadable item ID can use a readable item link.
 UnitGUID=function()return nil end
 GetMerchantItemID=function()return nil end
 GetMerchantItemLink=function(i)return "|Hitem:"..stock[i]..":0|h[Test]|h" end
 F.begin();assert(not F.scan() and F.count()==4);F.finish()
 local ctx={level=22,faction="Alliance",activeMap=map}
 local r=F.nearest(ctx,"arrow");assert(r and r.row.name=="Testhändler D")
 map=1453;ctx.activeMap=map;px,py=.2,.3
 r=F.nearest(ctx,"bullet");assert(r.row.name=="Testhändler A" and r.item==2519 and r.yards<1)
 ctx.level=40;px,py=.3,.4
 r=F.nearest(ctx,"arrow");assert(r.row.name=="Testhändler B" and r.item==11285)
 map=1419;ctx.activeMap=map;px,py=.05,.03
 r=F.nearest(ctx,"bullet");assert(r.row.map==1436 and r.yards>0,"cross-zone fallback")
 map=9999;ctx.activeMap=map;px,py=.2,.3
 r=F.nearest(ctx,"arrow");assert(r and r.row.map==9999)
 C_Map.GetWorldPosFromMapPos=nil;C_Map.GetMapWorldSize=nil
 r=F.nearest(ctx,"arrow");assert(r and not r.yards and r.row.map==9999)
 map=1453;ctx.activeMap=map;px,py=.2,.3
 C_Map.GetWorldPosFromMapPos=function(id,p)
  local x,y=p:GetXY();if id==1453 and x~=.3 then return 0,vec(x*1000,y*1000) end
 end
 r=F.nearest(ctx,"arrow");assert(r and r.row.name=="Testhändler A" and not r.yards)
 IsInInstance=function()error("restricted")end;assert(not F.nearest(ctx,"arrow"))
 IsInInstance=function()return true end;assert(not F.nearest(ctx,"arrow"))
 IsInInstance=function()return false end
 ctx.faction="Horde";assert(not F.nearest(ctx,"arrow"));ctx.faction="Alliance"
 faction="Horde";F.begin();assert(not F.scan());F.finish();faction="Alliance"
 visible=false;F.begin();assert(not F.scan());F.finish();visible=true
 C_Map.GetPlayerMapPosition=function()return vec(0,0) end;assert(not F.nearest(ctx,"arrow"))
 F.begin();assert(not F.scan());F.finish()
 local old=D.ammoVendors
 local loaded=F.load({old[1],old[2],{name="bad",map=1,x=2,y=2,items={2512}}})
 assert(#loaded==2 and loaded[1].name=="Testhändler A")
 assert(F.forget(loaded[1]) and F.count()==1)
 -- A local observation supersedes the bundled coordinates without
 -- pretending unseen source stock was seen locally.
 D.ammoBase={{npc=999002,name="Bundled sample",map=1453,zone=84,x=.8,y=.8,items={3030,11285},ammo=true,bundled=true}}
 local rows=F.catalogue()
 assert(#rows==1 and rows[1].name=="Testhändler B" and rows[1].x==.3 and rows[1].y==.4)
 assert(F.observation(rows[1])==loaded[1] and F.stockOrigin(rows[1],11285)=="Selbst erfasst" and F.stockOrigin(rows[1],3030)=="Quellliste")
 assert(#loaded[1].items==2 and #rows[1].items==3)
 assert(F.forget(F.observation(rows[1])))
 rows=F.catalogue();assert(#rows==1 and rows[1].bundled and rows[1].x==.8 and not F.observation(rows[1]))
 D.ammoBase=originalBase
 assert(F.baseCount()==78 and F.count()==0 and #F.catalogue()==78)
end
print("Munition: eigene Beobachtungen, geschlossene Händler, Duplikate, Sortiment, lokale Speicherung, Karten und sichere Fallbacks: OK")

-- Both the curated guide and exact matches outside it can trigger a real
-- learning notification. A pet learning something is not the hunter learning.
do
 local known={}
 ERR_LEARN_SPELL_S="Ihr habt einen neuen Zauber erlernt: %s."
 ERR_LEARN_ABILITY_S="Ihr habt eine neue Fähigkeit erlernt: %s."
 local ok,title,token=T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:16829|h[Kralle]|h (Rang 3).",known)
 assert(ok and title=="Kralle · Rang 3" and token=="claw:3" and known.claw[3])
 assert(not T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:16829|h[Zorn]|h.",known))
 local secret={}
 function issecretvalue(v)return v==secret end
 assert(not T.learnMessage(secret,known))
 Enum={SpellBookSpellBank={Pet=1}}
 C_SpellBook={HasPetSpells=function()return 1 end,GetSpellBookItemInfo=function(i,b)
  assert(i==1 and b==1);return {name="Sprint",subName="Rang 1",spellID=23109}
 end}
 ok,title,token=T.learnMessage("Ihr habt eine neue Fähigkeit erlernt: Sprint (Rang 1).",known)
 assert(ok and title=="Sprint · Rang 1" and token=="Sprint:1" and not known.sprint)
 assert(not T.learnMessage("Ihr habt eine neue Fähigkeit erlernt: Sprint (Rang 2).",known))
 assert(not T.learnMessage("Ihr habt eine neue Fähigkeit erlernt: Sprint.",known))
 assert(not T.learnMessage("Euer Begleiter hat Sprint (Rang 1) erlernt.",known))
 ok,title=T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:23109|h[Sprint]|h.",known)
 assert(ok and title=="Sprint · Rang 1")
 C_SpellBook.GetSpellBookItemInfo=function()return {name=secret,subName=secret,spellID=secret} end
 assert(not T.learnMessage("Ihr habt eine neue Fähigkeit erlernt: Sprint (Rang 1).",known))
 -- Missing item info still allows an exact link/name/subtext read; map
 -- unlisted curated spell IDs to their canonical rank and deduplication key.
 C_SpellBook.GetSpellBookItemInfo=function()return nil end
 C_SpellBook.GetSpellBookItemName=function()return "Beißen"," Rang 4 " end
 C_SpellBook.GetSpellBookItemType=function()return 1,42,987654 end
 ok,title,token=T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:987654|h[Beißen]|h.",known)
 assert(ok and title=="Beißen · Rang 4" and token=="bite:4" and known.bite[4])
 ok,title,token=T.learnMessage("Ihr habt eine neue Fähigkeit erlernt: Beißen ( Rang  4 ).",known)
 assert(ok and token=="bite:4")
 assert(not T.learnMessage("Ihr habt einen neuen Zauber erlernt: |Hspell:16829|h[Kralle ( Rang  4 )]|h.",known))
 issecretvalue=nil
end
print("Lernmeldung: lokalisierte Systemtexte, exakte Ränge, Links, weitere Tierfähigkeiten und geheime Werte: OK")
assert(M.alertValue("learnVolume",-10)==0 and M.alertValue("learnVolume",300)==100)
assert(M.alertValue("learnSize",0/0)==100 and M.alertValue("learnSize",math.huge)==100)
assert(M.alertValue("learnDuration",nil)==7 and M.alertValue("learnDuration",99)==20)
assert(M.alertValue("learnDuration",-3)==2 and M.alertValue("learnSize",65)==70)
local x,y,scale=M.alertPosition(1920,1080,1,0,180)
assert(math.abs(x+440*scale/2-1920)<1e-8 and math.abs(y-96*scale/2)<1e-8)
x,y,scale=M.alertPosition(320,180,0,1,180)
assert(scale<1 and x>=440*scale/2 and y+96*scale/2<=180+1e-8)
print("Lernmeldung: begrenzte Werte und Bildschirmposition: OK")

-- Actual pet-known ranks disappear, not merely hunter-known ranks or manual
-- notes. Future upgrades remain visible and affordable lower ranks require
-- explicit, current, exact trainer availability, cost, and points.
do
 local c={faction="Alliance",level=36,petLevel=33,pet="Carnage",zone=84,family="raptor",petBookReadable=true,
  petRanks={claw=5,bite=5,growl=4,armor=5,stamina=5},hunterRanks={},points=4}
 local function byID(id)
  for _,p in ipairs(M.learningPlan(c)) do if p.id==id then return p end end
 end
 local open=M.learningPlan(c);assert(#open==5)
 assert(open[1].min==36 and open[2].min==36)
 for _,p in ipairs(open) do assert(p.futureTier and not p.petConfirmed and p.rank>p.petRank) end
 assert(byID("claw").rank==6 and byID("claw").min==40)
 assert(byID("bite").rank==6 and byID("bite").min==40)
 assert(byID("growl").rank==5 and byID("growl").min==40)
 assert(byID("armor").rank==6 and byID("armor").min==36)
 assert(byID("stamina").rank==6 and byID("stamina").min==36)
 -- The original current ranks stay available for reviewing personal notes.
 assert(get(c,"claw").rank==5 and get(c,"claw").petConfirmed)
 c.petRanks.claw=3;c.hunterRanks.claw={[4]=true,[5]=true}
 c.trainingCosts={claw={[4]=4,[5]=13}};c.trainingStates={claw={[4]="available",[5]="unavailable"}}
 local lower=byID("claw")
 assert(lower.rank==4 and lower.targetRank==5 and M.ready(c,lower) and not lower.petConfirmed)
 c.points=3;assert(byID("claw").rank==5 and not M.ready(c,byID("claw")))
 c.points=4;c.trainingStates.claw[4]="unavailable";assert(byID("claw").rank==5)
 c.trainingStates.claw[4]="available";c.trainingCosts.claw[4]=nil;assert(byID("claw").rank==5)
 c.trainingCosts.claw[4]=4;c.points=nil;assert(byID("claw").rank==5)
 c.points=20;c.trainingStates.claw[5]="available";assert(byID("claw").rank==5 and M.ready(c,byID("claw")))
 c.petRanks.claw=5;c.hunterRanks.claw[6]=true
 assert(byID("claw").rank==6 and byID("claw").futureTier and not M.ready(c,byID("claw")))
 c.petLevel=40;c.level=40;assert(byID("claw").rank==6 and not byID("claw").futureTier and byID("claw").hunterKnown)
 c.petLevel=60;c.level=60;c.petRanks={claw=8,bite=8,growl=7,armor=10,stamina=10}
 assert(#M.learningPlan(c)==0 and #M.plan(c)==5)
 c.petRanks={};c.petBookReadable=false;assert(#M.learningPlan(c)==5)
 -- Manual hunter notes alone cannot hide a rank needed by the active pet.
 c.manual={claw=8};assert(byID("claw").rank==8 and not byID("claw").petConfirmed)
end
print("Lernplan: gelernte Tierränge, Zukunft, bekannte Jäger-Ränge, bezahlbare Alternativen und Maximalstufe: OK")

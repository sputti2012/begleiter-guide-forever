local A={}
for _,file in ipairs({"Data","Model","Training"}) do assert(loadfile(""..file..".lua"))("BegleiterGuide",A) end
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

for _,family in ipairs({"cat","bear","wolf","boar","spider","turtle","owl","crab","croc","scorpid","carrion"}) do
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

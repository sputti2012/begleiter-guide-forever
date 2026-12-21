local A={}
for _,file in ipairs({"Data","Model"}) do assert(loadfile("BegleiterGuide/"..file..".lua"))("BegleiterGuide",A) end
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
print("Daten, Stufe 1–60, Zähmquest, Ränge, Fundorte und Vorschau: OK")

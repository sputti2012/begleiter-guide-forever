local _, A = ...
local D = A.data
local M = {}; A.model = M
function M.scale(n)
 if type(n)~="number" or n~=n then return 100 end
 return math.max(85,math.min(140,math.floor(n/5+.5)*5))
end
-- Separate character settings for the learning notification.
M.alertLimits={learnVolume={0,100,10,100},learnSize={60,180,10,100},learnDuration={2,20,1,7}}
function M.alertValue(key,n)
 local l=M.alertLimits[key]
 if type(n)~="number" or n~=n or math.abs(n)==math.huge then return l[4] end
 return math.max(l[1],math.min(l[2],math.floor(n/l[3]+.5)*l[3]))
end
function M.alertPosition(w,h,x,y,percent)
 if w<=0 or h<=0 then return end
 local scale=math.min(M.alertValue("learnSize",percent)/100,math.max(1,w-20)/440,math.max(1,h-20)/96)
 local px,py=M.placement(w,h,440*scale,96*scale,x,y)
 return px,py,scale
end
function M.fraction(n)
 if type(n)~="number" or n~=n then return .5 end
 return math.max(0,math.min(1,n))
end
function M.placement(w,h,fw,fh,x,y)
 local a,b=math.min(w/2,fw/2),math.min(h/2,fh/2)
 return math.max(a,math.min(w-a,w*M.fraction(x))),math.max(b,math.min(h-b,h*M.fraction(y)))
end
local function zoneKey(name)
 return type(name)=="string" and name:lower():gsub("[%s%p]+","") or nil
end
function M.zone(id,name)
 local q=zoneKey(name)
 if q and q~="" then
  for key,z in pairs(D.zone) do
   if q==zoneKey(z[1]) or q==zoneKey(z[2]) then return key end
   for _,alias in ipairs(D.zoneNames[key] or {}) do
    if q==zoneKey(alias) then return key end
   end
  end
 end
 if id then
  for key,mapID in pairs(D.mapAliases) do if id==mapID then return key end end
  if not q and id>0 and D.zone[id] then return id end
 end
end
local function unitCoord(v)
 return type(v)=="number" and v>=0 and v<=1
end
function M.mapLocation(row)
 if not row or not D.zone[row.zone] then return end
 if unitCoord(row.x) and unitCoord(row.y) then return row.x,row.y,row.name,false end
 local area=D.searchAreas[row.name] and D.searchAreas[row.name][row.zone]
 if area and unitCoord(area[1]) and unitCoord(area[2]) then return area[1],area[2],area[3],true end
end
local function familyKey(name)
 if type(name)~="string" or (issecretvalue and issecretvalue(name)) then return end
 return (name:lower():gsub("Ä","ä"):gsub("Ö","ö"):gsub("Ü","ü"):gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," "))
end
function M.family(name)
 local key=familyKey(name)
 if not key or key=="" then return end
 for k,n in pairs(D.family) do
  for _,alias in ipairs(n) do if familyKey(alias)==key then return k end end
 end
end
function M.spellRank(name,sub,id)
 local exact=D.petSpellIDs[id]
 if exact then return exact[1],exact[2] end
 if type(name)~="string" then return end
 local function explicitRank(text)
  if type(text)~="string" then return end
  return tonumber(text:match("^%s*Rang%s+(%d+)%s*$") or text:match("^%s*Rank%s+(%d+)%s*$"))
 end
 local base,suffix=name:match("^(.-)%s*%(([^()]*)%)$")
 local r=explicitRank(sub) or explicitRank(suffix)
 if not r then return end
 if explicitRank(suffix) then name=base end
 for key,ability in pairs(D.abilities) do
  if name==ability.de or name==ability.en then return key,r end
  for _,alias in ipairs(ability.aliases or {}) do if name==alias then return key,r end end
 end
end
local function geo(a,b)
 if a==b then return 0 end
 if D.zone[a] and D.zone[b] and D.zone[a][3]==D.zone[b][3] then return 1 end
 return 2
end
function M.scoreBeast(b,level,zone)
 return geo(b.zone,zone)*30 + math.max(0,level-b.hi)*2 + (b.hi>level and 6 or 0) + (b.flag and 110 or 0)
end
function M.tames(ctx,predicate)
 local out={}
 for i,b in ipairs(D.beasts) do
  if b.lo<=ctx.level and predicate(b) then out[#out+1]={b=b,i=i,score=M.scoreBeast(b,ctx.level,ctx.zone)} end
 end
 table.sort(out,function(x,y) return x.score==y.score and x.i<y.i or x.score<y.score end)
 return out
end
function M.trainer(zone)
 local best,d
 for _,t in ipairs(D.trainer) do
  local q=geo(t.zone,zone)
  if not d or q<d then best,d=t,q end
 end
 return best
end
function M.phase(ctx)
 if ctx.faction~="Alliance" or not ctx.level or ctx.level<1 or ctx.level>60 then return "unsupported" end
 if ctx.level<10 then return "prepare" end
 return "train"
end
function M.unlock(ctx)
 if M.phase(ctx)=="unsupported" then return end
 if ctx.race=="Dwarf" then return D.unlockDwarf end
end
function M.fit(ctx)
 local cat=M.tames(ctx,function(b) return b.family=="cat" and b.hi>=ctx.level-6 end)[1]
 local bear=M.tames(ctx,function(b) return b.family=="bear" and b.hi>=ctx.level-6 end)[1]
 local robust=bear or M.tames(ctx,function(b)
  return not b.flag and b.hi>=ctx.level-5 and (b.family=="croc" or b.family=="turtle" or b.family=="wolf")
 end)[1]
 local alt=ctx.family=="cat" and robust or cat
 return robust and robust.b, alt and alt.b, cat and cat.b
end
-- Build exact rank records from the same verified learning sources.
local function rankPlan(ctx,key,rank)
 local a=D.abilities[key]
 local level=ctx.petLevel or ctx.level
 local manual,known=ctx.manual or {},ctx.petRanks or {}
 local hunterRanks=ctx.hunterRanks or {}
 local costs,states=ctx.trainingCosts or {},ctx.trainingStates or {}
 local source=M.tames(ctx,function(beast) return beast.teaches[key]==rank end)[1]
 local future
 if not source and not a.trainer then
  for _,beast in ipairs(D.beasts) do
   if beast.teaches[key]==rank and beast.lo>ctx.level
    and (not future or beast.lo<future.lo or (beast.lo==future.lo and future.flag and not beast.flag)) then future=beast end
  end
 end
 return {id=key,rank=rank,min=a.levels[rank],ability=a,source=source and source.b,future=future,
  trainer=a.trainer and M.trainer(ctx.zone) or nil,learned=(manual[key] or 0)>=rank,
  petConfirmed=(known[key] or 0)>=rank,petRank=known[key],
  hunterKnown=hunterRanks[key] and hunterRanks[key][rank]==true or false,
  cost=costs[key] and costs[key][rank],trainingState=states[key] and states[key][rank],
  futureTier=a.levels[rank]>level}
end
function M.plan(ctx)
 local out={}
 if M.phase(ctx)~="train" then return out end
 local level=ctx.petLevel or ctx.level
 for _,key in ipairs({"claw","bite","growl","armor","stamina"}) do
  local a=D.abilities[key]
  -- Without a readable/known family offer only the generally trainable skills.
  if a.trainer or a.families[ctx.family] then
   local best
   for rank,min in pairs(a.levels) do
    if min<=level and (not best or rank>best) then best=rank end
   end
   if best then out[#out+1]=rankPlan(ctx,key,best) end
  end
 end
 return out
end
function M.ready(ctx,p)
 return ctx.pet~=nil and ctx.petBookReadable==true and not p.petConfirmed and not p.futureTier and p.hunterKnown
  and p.trainingState=="available" and p.cost~=nil and ctx.points~=nil and p.cost<=ctx.points
end
-- One row per curated skill: prefer an actionable lower rank only when the
-- actual training window confirms its cost and availability. Replace a rank
-- already on the pet with the next future tier, never with an already learned
-- current rank. The separate current-ranks view stays available for notes.
function M.learningPlan(ctx)
 local current=M.plan(ctx)
 if not ctx.pet or not ctx.petLevel then return current end
 local out={}
 for i,p in ipairs(current) do
  local key,a=p.id,p.ability
  local known=p.petRank or 0
  local selected
  if p.petConfirmed then
   local nextRank
   for rank,min in pairs(a.levels) do
    if rank>known and min>ctx.petLevel and (not nextRank or rank<nextRank) then nextRank=rank end
   end
   if nextRank then selected=rankPlan(ctx,key,nextRank) end
  else
   selected=p
   if not M.ready(ctx,p) then
    for rank=p.rank-1,known+1,-1 do
     local candidate=rankPlan(ctx,key,rank)
     if M.ready(ctx,candidate) then candidate.targetRank=p.rank;selected=candidate;break end
    end
   end
  end
  if selected then selected.order=i;out[#out+1]=selected end
 end
 table.sort(out,function(x,y)
  local function priority(p)
   if M.ready(ctx,p) then return 1 end
   if p.futureTier then return 3 end
   return 2
  end
  local a,b=priority(x),priority(y)
  if a~=b then return a<b end
  if a==3 and x.min~=y.min then return x.min<y.min end
  return x.order<y.order
 end)
 return out
end
-- Next eligible tier, ordered by usefulness for the active pet. Keep the
-- unlock level separate from the player's level needed to tame its source.
function M.nextUpgrade(ctx)
 if M.phase(ctx)~="train" or not ctx.pet or not ctx.petLevel or ctx.petLevel>=60 then return end
 local winner,count
 for _,key in ipairs({"claw","bite","growl","armor","stamina"}) do
  local a=D.abilities[key]
  if a.trainer or a.families[ctx.family] then
   local best
   for rank,min in pairs(a.levels) do
    if min>ctx.petLevel and rank>((ctx.petRanks or {})[key] or 0) and (not best or min<best.min) then
     best={id=key,rank=rank,min=min,ability=a}
    end
   end
   if best then
    if not winner or best.min<winner.min then winner,count=best,1
    elseif best.min==winner.min then count=count+1 end
   end
  end
 end
 if winner and not winner.ability.trainer and not ((ctx.hunterRanks or {})[winner.id] or {})[winner.rank] then
  for _,b in ipairs(D.beasts) do
   if b.teaches[winner.id]==winner.rank and (not winner.sourceLevel or b.lo<winner.sourceLevel) then winner.sourceLevel=b.lo end
  end
 end
 if winner then winner.count=count end
 return winner
end
function M.demo()
 return {level=10,petLevel=10,pet="Bär",family="bear",zone=37,faction="Alliance",race="Dwarf",manual={},petRanks={claw=1},petBookReadable=true,points=12,hunterRanks={growl={[2]=true}},trainingCosts={growl={[2]=0}}}
end

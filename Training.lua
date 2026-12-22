local _, A = ...
local M,D=A.model,A.data
local T={};A.training=T
local function readable(v,kind)
 return (not issecretvalue or not issecretvalue(v)) and type(v)==kind
end
local function number(v)
 return readable(v,"number") and v==v and v>=0 and v<math.huge and v%1==0
end
local function read(kind,fn,...)
 if not fn then return end
 local ok,v=pcall(fn,...)
 if ok and readable(v,kind) then return v end
end
function T.points()
 local fn=C_PetInfo and C_PetInfo.GetPetTrainingPoints
 if not fn then return end
 local ok,total,used=pcall(fn)
 if ok and number(total) and number(used) then return math.max(0,total-used),total,used end
end
-- Per character, remember only exact ranks positively observed in the real
-- Beast Training list. A higher known rank doesn't establish a lower rank.
function T.sanitize(raw)
 local out={}
 if type(raw)~="table" then return out end
 for key,ranks in pairs(raw) do
  if D.abilities[key] and type(ranks)=="table" then
   for rank,value in pairs(ranks) do
    if type(rank)=="number" and D.abilities[key].levels[rank] and value==true then
     out[key]=out[key] or {};out[key][rank]=true
    end
   end
  end
 end
 return out
end
local order={"claw","bite","growl","armor","stamina"}
local function signature(ctx)
 if not (ctx and ctx.pet and ctx.petLevel and ctx.family and ctx.petBookReadable) then return end
 local s={ctx.pet,tostring(ctx.petLevel),ctx.family}
 for _,key in ipairs(order) do s[#s+1]=tostring((ctx.petRanks or {})[key] or 0) end
 return table.concat(s,"\31")
end
function T.clearCosts() T.costs=nil;T.states=nil;T.signature=nil end
function T.currentCosts(ctx)
 if T.signature and T.signature==signature(ctx) then return T.costs,T.states end
 -- Do not let an old snapshot reappear if temporarily unreadable data later
 -- looks like the same pet. Require a fresh read of the training window.
 T.clearCosts()
end
-- The client identifies the points-based Beast Training window as TrainerType.Pet.
-- Only read the rows the player has actually opened; never flip its filters,
-- select a service, call Train, or infer missing ranks from filtered rows.
local function isBeastTraining()
 local petType=Enum and Enum.TrainerType and Enum.TrainerType.Pet
 local frame=ClassTrainerFrame
 return petType~=nil and frame and read("boolean",frame.IsShown,frame)==true
  and read("number",C_Trainer and C_Trainer.GetTrainerType)==petType
end
function T.scan(ctx,known)
 if not (ctx and ctx.pet and known and isBeastTraining()) or read("boolean",InCombatLockdown) then return false end
 -- A new scan replaces the previous snapshot even if no rows are readable.
 T.clearCosts()
 local n=read("number",GetNumTrainerServices)
 if not number(n) or n<1 or n>1000 or not GetTrainerServiceInfo then return false end
 local costs,states={},{}
 local saw=false
 for i=1,n do
  local ok,name,state,_,level,rankText=pcall(GetTrainerServiceInfo,i)
  if ok and readable(name,"string") and readable(state,"string")
   and (state=="used" or state=="available" or state=="unavailable") then
   local key,rank=M.spellRank(name,readable(rankText,"string") and rankText or nil)
   -- Some UI rows omit the subtext; use an exact verified pet spell ID
   -- only if the visible ability name also matches.
   if not key then
    local tip=read("table",C_TooltipInfo and C_TooltipInfo.GetTrainerService,i)
    local id=tip and readable(tip.id,"number") and tip.id
    local entry=id and D.petSpellIDs[id]
    if entry then
     local a=D.abilities[entry[1]]
     if name==a.de or name==a.en then key,rank=entry[1],entry[2] end
    end
   end
   if key and D.abilities[key].levels[rank] then
    local a=D.abilities[key]
    if a.trainer or a.families[ctx.family] then
     known[key]=known[key] or {};known[key][rank]=true;saw=true
     -- A used row shows zero even if the upgrade had a positive cost.
     -- Keep costs only for not-yet-trained rows, for this pet and rank.
     local cost=state~="used" and read("number",GetTrainerServiceCost,i)
     costs[key]=costs[key] or {}
     states[key]=states[key] or {}
     local old=states[key][rank]
     if old and (old~=state or costs[key][rank]~=cost) then
      states[key][rank]="conflict";costs[key][rank]=nil
     else
      states[key][rank]=state
      if number(cost) then costs[key][rank]=cost end
     end
    end
   end
  end
 end
 if saw then
  T.signature=signature(ctx);T.costs=T.signature and costs or nil;T.states=T.signature and states or nil
 end
 return saw
end

-- Match only the client's own localized hunter-learned messages. Ignore pet
-- learn messages, rankless plain text and any value the client marks secret.
local function stripColor(s)
 return (s:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""))
end
-- For abilities outside our curated guide, require an exact match to the
-- active pet spellbook. Never mistake a normal hunter spell for a pet skill.
local function splitRank(name)
 if not readable(name,"string") then return end
 name=name:match("^%s*(.-)%s*$")
 local base,rank=name:match("^(.-)%s*%(%s*Rang%s+(%d+)%s*%)$")
 if not base then base,rank=name:match("^(.-)%s*%(%s*Rank%s+(%d+)%s*%)$") end
 return base or name,tonumber(rank)
end
local function rankNumber(text)
 if readable(text,"string") then
  return tonumber(text:match("^%s*Rang%s+(%d+)%s*$") or text:match("^%s*Rank%s+(%d+)%s*$"))
 end
end
local function matchPet(name,id)
 local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
 local book=C_SpellBook
 if not (bank and book) then return end
 local n=read("number",book.HasPetSpells)
 if not number(n) then return end
 local base,rank=splitRank(name)
 if not base or (not rank and not id) then return end
 for i=1,math.min(n,100) do
  -- Some clients return no item info but expose readable name/subtext or type.
  local info=read("table",book.GetSpellBookItemInfo,i,bank) or {}
  local bookName,bookRank=splitRank(info.name)
  local spellID=readable(info.spellID,"number") and info.spellID or nil
  bookRank=bookRank or rankNumber(info.subName)
  if (not bookName or not bookRank) and book.GetSpellBookItemName then
   local ok,slotName,sub=pcall(book.GetSpellBookItemName,i,bank)
   if ok then
    local b,r=splitRank(slotName)
    bookName=bookName or b;bookRank=bookRank or r or rankNumber(sub)
   end
  end
  if not spellID and book.GetSpellBookItemType then
   local ok,_,_,sid=pcall(book.GetSpellBookItemType,i,bank)
   if ok and readable(sid,"number") then spellID=sid end
  end
  if spellID and C_Spell then
   bookName=bookName or read("string",C_Spell.GetSpellName,spellID)
   bookRank=bookRank or rankNumber(read("string",C_Spell.GetSpellSubtext,spellID))
  end
  if base==bookName and ((rank and rank==bookRank) or
    (not rank and id and id==spellID)) then
   local r=rank or bookRank
   return base,r,spellID
  end
 end
end
local function matchesAbility(name,a)
 if name==a.de or name==a.en then return true end
 for _,alias in ipairs(a.aliases or {}) do if name==alias then return true end end
 return false
end
function T.learnMessage(msg,known)
 if not readable(msg,"string") or not known then return false end
 msg=stripColor(msg)
 for _,key in ipairs({"ERR_LEARN_SPELL_S","ERR_LEARN_ABILITY_S","ERR_LEARN_PASSIVE_S"}) do
  local fmt=_G[key]
  if readable(fmt,"string") then
   fmt=stripColor(fmt)
   local first,last=fmt:find("%%s")
   if not first then first,last=fmt:find("%%1%$s") end
   if first then
    local prefix,suffix=fmt:sub(1,first-1),fmt:sub(last+1)
    if #msg>#prefix+#suffix and msg:sub(1,#prefix)==prefix and
       (suffix=="" or msg:sub(-#suffix)==suffix) then
     local raw=msg:sub(#prefix+1,#msg-#suffix)
     local id=tonumber(raw:match("|Hspell:(%d+)"))
     local name=raw:gsub("|H.-|h(.-)|h",function(link)
      return link:gsub("^%[",""):gsub("%]$","")
     end):gsub("^%[",""):gsub("%]$","")
     local base,visibleRank=splitRank(name)
     local subtext=visibleRank and ("Rang "..visibleRank) or nil
     local explicit,explicitRank=M.spellRank(base,subtext)
     local ability,rank=M.spellRank(base,subtext,id)
     -- Names with explicit ranks and linked IDs must not disagree.
     if explicit and (explicit~=ability or explicitRank~=rank) then return false end
     if ability then
      local a=D.abilities[ability]
      if not a.levels[rank] or not matchesAbility(splitRank(name),a) then return false end
      known[ability]=known[ability] or {};known[ability][rank]=true
      return true,a.de.." · Rang "..rank,ability..":"..rank
     end
     local bookName,bookRank,bookID=matchPet(name,id)
     if bookName then
      -- A link with an unmapped spell ID can still establish a curated rank
      -- through the exact pet-book match. Keep the same canonical alert token.
      local k,r=M.spellRank(bookName,bookRank and ("Rang "..bookRank) or nil)
      if k and D.abilities[k].levels[r] then
       known[k]=known[k] or {};known[k][r]=true
       return true,D.abilities[k].de.." · Rang "..r,k..":"..r
      end
      return true,bookName..(bookRank and (" · Rang "..bookRank) or ""),bookName..":"..tostring(bookRank or bookID)
     end
    end
   end
  end
 end
 return false
end

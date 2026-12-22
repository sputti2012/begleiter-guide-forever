local _, A = ...
local D,M=A.data,A.model
local F={};A.ammo=F

-- Only ordinary unlimited vendor ammunition. Item IDs and minimum levels
-- are game facts; special PvP, crafted or reputation ammo is not inferred.
F.items={
 [2512]={"arrow",1},[2515]={"arrow",10},[3030]={"arrow",25},[11285]={"arrow",40},
 [2516]={"bullet",1},[2519]={"bullet",10},[3033]={"bullet",25},[11284]={"bullet",40},
}
local function readable(v,kind)
 return (not issecretvalue or not issecretvalue(v)) and type(v)==kind
end
local function number(v)
 return readable(v,"number") and v==v and math.abs(v)<math.huge
end
local function call(fn,...)
 if not fn then return false end
 return pcall(fn,...)
end
local function read(kind,fn,...)
 local ok,v=call(fn,...)
 if ok and readable(v,kind) then return v end
end
local function xy(v)
 if issecretvalue and issecretvalue(v) then return end
 if type(v)~="table" and type(v)~="userdata" then return end
 local ok,x,y=pcall(function() return v:GetXY() end)
 if ok and number(x) and number(y) then return x,y end
end
local function validPoint(x,y)
 return number(x) and number(y) and x>=0 and x<=1 and y>=0 and y<=1
end
local function vector(x,y)
 local ok,v=call(CreateVector2D,x,y)
 if ok and (not issecretvalue or not issecretvalue(v)) then return v end
end
local function world(id,x,y)
 if not validPoint(x,y) then return end
 local v=vector(x,y)
 if not v then return end
 local ok,c,p=call(C_Map and C_Map.GetWorldPosFromMapPos,id,v)
 if not ok or not number(c) then return end
 local u,w=xy(p)
 if u then return c,u,w end
end
local function distance(x,y,u,v)
 return math.sqrt((x-u)^2+(y-v)^2)
end
function F.weapon()
 local slot=read("number",GetInventorySlotInfo,"RangedSlot") or 18
 local id=read("number",GetInventoryItemID,"player",slot)
 if not id or id<=0 then return nil,"Keine Fernkampfwaffe erkannt" end
 local ok,_,_,_,_,_,class,subclass=call(C_Item and C_Item.GetItemInfoInstant or GetItemInfoInstant,id)
 if not ok or not number(class) or not number(subclass) then return nil,"Waffentyp nicht lesbar" end
 if class~=2 then return nil,"Keine passende Fernkampfwaffe" end
 if subclass==2 or subclass==18 then return "arrow" end
 if subclass==3 then return "bullet" end
 return nil,"Diese Waffe nutzt keine Pfeile oder Kugeln"
end
function F.bestStock(row,kind,level)
 if not number(level) then return end
 local best,rank
 for _,id in ipairs(row.items) do
  local info=F.items[id]
  if info and info[1]==kind and info[2]<=level and (not rank or info[2]>rank) then best,rank=id,info[2] end
 end
 return best,rank
end
function F.itemName(id)
 local info=F.items[id]
 if not info then return "" end
 local name=read("string",C_Item and C_Item.GetItemNameByID,id)
 return name and name~="" and name or ((info[1]=="arrow" and "Pfeile" or "Kugeln").." (Stufe "..info[2]..")")
end
function F.position(ctx)
 local ok,inside=call(IsInInstance)
 if IsInInstance and (not ok or not readable(inside,"boolean") or inside) then return end
 local map=ctx.activeMap
 if not number(map) or map<=0 then return end
 local pOk,p=call(C_Map and C_Map.GetPlayerMapPosition,map,"player")
 if not pOk then return end
 local x,y=xy(p)
 if not validPoint(x,y) or (x==0 and y==0) then return end
 return map,x,y
end
-- Local observations. Merchant names, map identity and stock come
-- from the player's currently open merchant window. Kept separately from the credited source list.
local function safeName(s)
 return readable(s,"string") and #s>0 and #s<=200 and not s:find("[|%z\1-\31]")
end
local function int(n)
 return number(n) and n>0 and n%1==0 and n<1000000000
end
local function zoneFor(map,name)
 for key,id in pairs(D.mapAliases) do if id==map then return key end end
 local key=-1000000-map
 D.mapAliases[key]=map
 D.zone[key]={name,name,key}
 return key
end
local function cleanedItems(items)
 local out,seen={},{}
 if type(items)=="table" then
  for _,id in ipairs(items) do
   if int(id) and F.items[id] and not seen[id] then out[#out+1]=id;seen[id]=true end
  end
 end
 table.sort(out)
 return out
end
function F.load(raw)
 local out={}
 if type(raw)=="table" then
  for _,r in ipairs(raw) do
   if type(r)=="table" and safeName(r.name) and safeName(r.mapName) and int(r.map)
      and validPoint(r.x,r.y) and not (r.x==0 and r.y==0) then
    local items=cleanedItems(r.items)
    if #items>0 then
     out[#out+1]={npc=int(r.npc) and r.npc or nil,name=r.name,mapName=r.mapName,map=r.map,
       zone=zoneFor(r.map,r.mapName),x=r.x,y=r.y,items=items,ammo=true}
    end
   end
  end
 end
 D.ammoVendors=out
 return out
end
local function observeContext()
 if read("string",UnitFactionGroup,"player")~="Alliance" then return end
 if read("boolean",InCombatLockdown) or read("boolean",UnitIsPlayer,"npc") then return end
 local name=read("string",UnitName,"npc")
 if not safeName(name) then return end
 local guid=read("string",UnitGUID,"npc")
 local npc=guid and tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
 if guid and not npc then return end -- never record a player or another unit type
 local map=read("number",C_Map and C_Map.GetBestMapForUnit,"player")
 if not int(map) then return end
 local mapInfo=read("table",C_Map and C_Map.GetMapInfo,map)
 local mapName=mapInfo and mapInfo.name
 if not safeName(mapName) then return end
 local _,x,y=F.position({activeMap=map})
 if not x then return end
 return {npc=npc,name=name,map=map,mapName=mapName,x=x,y=y,guid=guid}
end
function F.begin()
 F.session={context=observeContext()}
end
function F.finish() F.session=nil end
local function listedItem(i)
 local id=read("number",GetMerchantItemID,i)
 if not int(id) then
  local link=read("string",GetMerchantItemLink,i)
  id=link and tonumber(link:match("|Hitem:(%d+)"))
 end
 if int(id) and F.items[id] then return id end
end
local function findObservation(ctx)
 for i,row in ipairs(D.ammoVendors) do
  if row.map==ctx.map then
   if ctx.npc and row.npc then
    if row.npc==ctx.npc then return row,i end
   elseif row.name==ctx.name and distance(ctx.x,ctx.y,row.x,row.y)<=.018 then
    return row,i
   end
  end
 end
end
function F.scan()
 if not F.session or not MerchantFrame or not read("boolean",MerchantFrame.IsShown,MerchantFrame) then return false end
 local live=observeContext()
 if not live then return false end
 local first=F.session.context
 if first then
  if live.map~=first.map or live.name~=first.name or
    (live.guid and first.guid and live.guid~=first.guid) or
    distance(live.x,live.y,first.x,first.y)>.018 then return false end
 else
  F.session.context=live;first=live
 end
 local n=read("number",GetMerchantNumItems)
 if not int(n) or n>1000 then return false end
 local observed={}
 for i=1,n do local id=listedItem(i);if id then observed[#observed+1]=id end end
 local items=cleanedItems(observed)
 if #items==0 then return false end
 local row=findObservation(first)
 local merged={}
 if row then for _,id in ipairs(row.items) do merged[#merged+1]=id end end
 for _,id in ipairs(items) do merged[#merged+1]=id end
 merged=cleanedItems(merged)
 local npc=first.npc or live.npc or (row and row.npc)
 if row and row.x==first.x and row.y==first.y and row.name==first.name and row.npc==npc
    and #row.items==#merged then return false end
 if row then
  -- Keep the same table identity so an existing map pin can still be
  -- associated with this learned merchant and removed when forgotten.
  row.npc=npc;row.name=first.name;row.mapName=first.mapName;row.x=first.x;row.y=first.y;row.items=merged
 else
  D.ammoVendors[#D.ammoVendors+1]={npc=npc,name=first.name,map=first.map,mapName=first.mapName,
    zone=zoneFor(first.map,first.mapName),x=first.x,y=first.y,items=merged,ammo=true}
 end
 return true
end
function F.forget(row)
 for i,r in ipairs(D.ammoVendors) do if r==row then table.remove(D.ammoVendors,i);return true end end
end
function F.count() return #D.ammoVendors end
function F.baseCount() return #D.ammoBase end
function F.observation(row)
 if row.observation then return row.observation end
 if not row.bundled then return row end
end
function F.stockOrigin(row,id)
 local own=F.observation(row)
 if own then for _,item in ipairs(own.items) do if item==id then return "Selbst erfasst" end end end
 return "Quellliste"
end
local function sameVendor(a,b)
 if a.map~=b.map then return false end
 if a.npc and b.npc then return a.npc==b.npc end
 return a.name==b.name and distance(a.x,a.y,b.x,b.y)<=.018
end
function F.catalogue()
 local result,used={},{}
 -- Positive observations supersede the source location for that merchant.
 -- Keep previously listed items as unconfirmed fallback, not observed stock.
 for _,own in ipairs(D.ammoVendors) do
  local base
  for i,row in ipairs(D.ammoBase) do
   if not used[i] and sameVendor(own,row) then base=row;used[i]=true;break end
  end
  if base then
   local merged,stock={},{}
   for k,v in pairs(own) do merged[k]=v end
   for _,id in ipairs(own.items) do stock[#stock+1]=id end
   for _,id in ipairs(base.items) do stock[#stock+1]=id end
   merged.items=cleanedItems(stock);merged.observation=own
   result[#result+1]=merged
  else result[#result+1]=own end
 end
 for i,row in ipairs(D.ammoBase) do if not used[i] then result[#result+1]=row end end
 return result
end
local function mapSuitable(row)
 local info=read("table",C_Map and C_Map.GetMapInfo,row.map)
 if info and readable(info.name,"string") then
  local actual=M.zone(nil,info.name)
  if actual and actual~=row.zone and info.name~=row.mapName then return false end
 end
 return true
end
-- Distances on the native common world coordinate system (yards, straight
-- line); never compare across different world IDs. A same-map estimate
-- may be used if the native transform is unavailable. No fabricated route.
function F.nearest(ctx,kind)
 if ctx.faction~="Alliance" then return nil,"Nur für Allianz-Jäger verfügbar." end
 if kind~="arrow" and kind~="bullet" then return nil,"Munitionstyp wählen." end
 if not number(ctx.level) or ctx.level<1 or ctx.level>60 then return nil,"Jägerstufe nicht lesbar." end
 if F.count()==0 and F.baseCount()==0 then return nil,"Noch keine Munitionshändler bekannt." end
 local map,x,y=F.position(ctx)
 if not map then return nil,"Position nicht lesbar. Suche außerhalb der Instanz versuchen." end
 local c,u,v=world(map,x,y)
 local ok,w,h=call(C_Map and C_Map.GetMapWorldSize,map)
 local sized=ok and number(w) and number(h) and w>0 and h>0
 local best,approx,localUncertain
 local function prefer(current,row,id,rank,d,units)
  if not number(d) then return current end
  if not current or d<current.score or (d==current.score and rank>current.rank) or
    (d==current.score and rank==current.rank and (row.name..":"..tostring(row.npc or ""))<(current.row.name..":"..tostring(current.row.npc or ""))) then
   return {row=row,item=id,rank=rank,score=d,yards=units and d or nil}
  end
  return current
 end
 for _,row in ipairs(F.catalogue()) do
  local item,rank=F.bestStock(row,kind,ctx.level)
  if item and mapSuitable(row) then
   local rc,rx,ry=world(row.map,row.x,row.y)
   if row.map==map then
    -- Rank ALL local candidates in the same units. If one native transform
    -- fails and map size is unknown, the local estimate must include even
    -- those candidates whose native projection happened to succeed.
    approx=prefer(approx,row,item,rank,distance(x,y,row.x,row.y),false)
   end
   if c~=nil and rc==c and rx then
    best=prefer(best,row,item,rank,distance(u,v,rx,ry),true)
   elseif row.map==map then
    if sized then
     best=prefer(best,row,item,rank,distance(x*w,y*h,row.x*w,row.y*h),true)
    else
     localUncertain=true
    end
   end
  end
 end
 -- If a candidate in the current map couldn't be compared in yards,
 -- prefer the local candidate rather than claiming a far-away one is nearest.
 if localUncertain and approx then return approx end
 return best or approx,not (best or approx) and "Kein passender bekannter Händler mit vergleichbarer Position." or nil
end

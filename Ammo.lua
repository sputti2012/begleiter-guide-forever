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
local function mapSuitable(row)
 local info=read("table",C_Map and C_Map.GetMapInfo,row.map)
 if info and readable(info.name,"string") then
  local actual=M.zone(nil,info.name)
  if actual and actual~=row.zone then return false end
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
 local map,x,y=F.position(ctx)
 if not map then return nil,"Position nicht lesbar. Suche außerhalb der Instanz versuchen." end
 local c,u,v=world(map,x,y)
 local ok,w,h=call(C_Map and C_Map.GetMapWorldSize,map)
 local sized=ok and number(w) and number(h) and w>0 and h>0
 local best,approx,localUncertain
 local function prefer(current,row,id,rank,d,units)
  if not number(d) then return current end
  if not current or d<current.score or (d==current.score and rank>current.rank) or
    (d==current.score and rank==current.rank and row.npc<current.row.npc) then
   return {row=row,item=id,rank=rank,score=d,yards=units and d or nil}
  end
  return current
 end
 for _,row in ipairs(D.ammoVendors) do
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

local _, A = ...
local unpack=unpack or table.unpack
local M,D,T=A.model,A.data,A.theme
local C=T.color
local Training,Ammo=A.training,A.ammo
local ammoView,ammoOverride=false,nil
local ammoButton,ammoRefresh,ammoArrows,ammoBullets,ammoForget,ammoResult
local merchantEpoch=0
local db, panel, anchor, setMinimapVisible, category, ctx
local stopCornerResize, syncSizeLabels
local preview, dragging, tab, hunter=false,false,"Für dich",false
local skillsAll,skillsToggle=false,nil
local WIDTH,HEIGHT=790,510
local labels, buttonFonts={},{}
local refresh, fitText
local foot, footerBox, overviewHeading, heroHeading, petBadge, petPoints, nextUpgrade
local trainingEpoch=0
local tabButtons={}
local trainingLabel, trainingAction, trainingActive, trainingX, trainingY, trainingScale
local BEAST_TRAINING=5149
local OPTIONS_COMMAND,OPTIONS_SHORT_COMMAND="/begleiter","/bgopt"
local syncTraining

local function readable(v,kind)
 return (not issecretvalue or not issecretvalue(v)) and type(v)==kind
end
local function read(kind,fn,...)
 if not fn then return end
 local ok,v=pcall(fn,...)
 if ok and readable(v,kind) then return v end
end
local function petRanks()
 local out={}
 local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Pet
 if not (bank and C_SpellBook) then return out,false end
 local n=read("number",C_SpellBook.HasPetSpells)
 local sawItem=false
 for i=1,math.min(100,n or 0) do
  local info=read("table",C_SpellBook.GetSpellBookItemInfo,i,bank)
  if info then
   sawItem=true
   local name=readable(info.name,"string") and info.name or nil
   local sub=readable(info.subName,"string") and info.subName or nil
   local id=readable(info.spellID,"number") and info.spellID or nil
   if (not name or not sub) and C_SpellBook.GetSpellBookItemName then
    local ok,bookName,bookSub=pcall(C_SpellBook.GetSpellBookItemName,i,bank)
    if ok then
     if not name and readable(bookName,"string") then name=bookName end
     if not sub and readable(bookSub,"string") then sub=bookSub end
    end
   end
   if not id and C_SpellBook.GetSpellBookItemType then
    local ok,_,_,bookSpell=pcall(C_SpellBook.GetSpellBookItemType,i,bank)
    if ok and readable(bookSpell,"number") then id=bookSpell end
   end
   if id and C_Spell then
    sub=sub or read("string",C_Spell.GetSpellSubtext,id)
    name=name or read("string",C_Spell.GetSpellName,id)
   end
   local key,rank=M.spellRank(name,sub,id)
   if key then out[key]=math.max(out[key] or 0,rank) end
  end
 end
 -- Ask for exact, documented pet-book entries as a second check when
 -- the client omits ranks and IDs from the slot metadata.
 for spell,entry in pairs(D.petSpellIDs) do
  local key,rank=entry[1],entry[2]
  if rank>(out[key] or 0) and read("boolean",C_SpellBook.IsSpellInSpellBook,spell,bank,false) then
   out[key]=rank;sawItem=true
  end
 end
 return out,sawItem
end
local function player()
 if preview then return M.demo() end
 local zone=read("number",C_Map and C_Map.GetBestMapForUnit,"player")
 local pet=read("boolean",UnitExists,"pet")
 local petLevel=pet and read("number",UnitLevel,"pet") or nil
 local race
 if UnitRace then
  local ok,_,code=pcall(UnitRace,"player")
  if ok and readable(code,"string") then race=code end
 end
 local ranks,bookReadable={},false
 if pet then ranks,bookReadable=petRanks() end
 local familyName=pet and read("string",UnitCreatureFamily,"pet") or nil
 local result={level=read("number",UnitLevel,"player"),faction=read("string",UnitFactionGroup,"player"),race=race,
  zone=M.zone(zone,read("string",GetRealZoneText) or read("string",GetZoneText)),activeMap=zone,
  pet=pet and read("string",UnitName,"pet") or nil,
  petLevel=(petLevel and petLevel>=1) and petLevel or nil,
  family=M.family(familyName),familyName=familyName,
  petRanks=ranks,petBookReadable=bookReadable,manual=db.manual,hunterRanks=db.hunterRanks}
 if pet then result.points=Training.points() end
 result.trainingCosts,result.trainingStates=Training.currentCosts(result)
 return result
end
local function readTraining()
 if hunter and db and not preview then
  Training.scan(player(),db.hunterRanks)
 end
end

local function place()
 if not anchor or dragging then return end
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 if w<=0 or h<=0 then return end
 local s=panel:GetEffectiveScale()/UIParent:GetEffectiveScale()
 local x,y=M.placement(w,h,WIDTH*s,HEIGHT*s,db.x,db.y)
 anchor:ClearAllPoints();anchor:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,y)
 panel:ClearAllPoints();panel:SetPoint("CENTER",anchor,"CENTER")
 trainingX,trainingY,trainingScale=x,y,s
 if syncTraining then syncTraining() end
end
local function apply(left,top)
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 local fit=math.min(1.40,math.max(1,w-24)/WIDTH,math.max(1,h-24)/HEIGHT)
 local scale=math.min(db.window/100,fit)
 panel:SetScale(scale)
 if left and top and w>0 and h>0 then
  db.x=M.fraction((left+WIDTH*scale/2)/w)
  db.y=M.fraction((top-HEIGHT*scale/2)/h)
 end
 local text=db.text/100*math.min(1,fit/.85)/scale
 fitText(text)
 place()
end
local function stopMove()
 if not dragging then return end
 panel:StopMovingOrSizing();dragging=false
 local x,y=panel:GetCenter()
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 if x and y and w>0 and h>0 then
  local s=panel:GetEffectiveScale()/UIParent:GetEffectiveScale()
  db.x=M.fraction((x*s-(UIParent:GetLeft() or 0))/w)
  db.y=M.fraction((y*s-(UIParent:GetBottom() or 0))/h)
 end
 place()
end
local textRatio=1
local buttonNumber=0
local function setGuideFont(f,file,size,flags)
 -- The original client font remains a safe fallback should a custom font fail.
 local ok=f:SetFont(file,size,flags or "")
 if ok==false then f:SetFont("Fonts/ARIALN.TTF",size,flags or "") end
end
local function fitButton(entry)
 local b,fs,fonts,w,base,scaled=entry[1],entry[2],entry[3],entry[4],entry[5],entry[6]
 local size=math.min(base*(scaled and textRatio or 1),17)
 setGuideFont(fs,T.bold,size,"")
 local measure=fs.GetUnboundedStringWidth or fs.GetStringWidth
 if measure then
  local measured=measure(fs)
  if type(measured)=="number" and measured>w and measured>0 then size=math.max(7,size*w/measured) end
 end
 for _,f in ipairs(fonts) do setGuideFont(f,T.bold,size,"") end
 setGuideFont(fs,T.bold,size,"")
end
fitText=function(ratio)
 textRatio=ratio or textRatio
 for _,entry in ipairs(labels) do
  local f,file,base,flags,width,cap=entry[1],entry[2],entry[3],entry[4],entry[5],entry[6]
  local size=math.min(base*textRatio,cap or 28)
  setGuideFont(f,file,size,flags)
  local measure=f.GetUnboundedStringWidth or f.GetStringWidth
  if width and measure then
   local measured=measure(f)
   if type(measured)=="number" and measured>width and measured>0 then
    setGuideFont(f,file,math.max(7,size*width/measured),flags)
   end
  end
 end
 for _,entry in ipairs(buttonFonts) do fitButton(entry) end
end
local function label(parent,text,x,y,w,font,size,bold,cap)
 local f=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 f:SetPoint("TOPLEFT",x,-y); f:SetWidth(w)
 f:SetJustifyH("LEFT");f:SetWordWrap(false);f:SetMaxLines(1)
 if parent==panel then
  local file=bold and T.bold or T.regular
  labels[#labels+1]={f,file,size or 12,"",w,cap}
  setGuideFont(f,file,size or 12,"")
  f:SetTextColor(unpack(C.text))
 end
 f:SetText(text or "")
 return f
end
local function buttonFont(kind)
 buttonNumber=buttonNumber+1
 local f=CreateFont("BegleiterGuide20Button"..buttonNumber)
 f:CopyFontObject(GameFontNormal)
 f:SetTextColor(unpack(kind=="Disable" and C.muted or C.gold))
 return f
end
local function button(parent,text,x,y,w,fn,idle,height)
 local b=CreateFrame("Button",nil,parent)
 b:SetSize(w,height or 29);b:SetPoint("TOPLEFT",x,-y)
 b:EnableMouse(true);b:RegisterForClicks("LeftButtonUp")
 local fs=b:CreateFontString(nil,"OVERLAY","GameFontNormal")
 fs:SetPoint("CENTER");fs:SetWidth(w-8);fs:SetJustifyH("CENTER")
 fs:SetWordWrap(false);fs:SetMaxLines(1)
 b:SetFontString(fs)
 local normal,highlight,disabled=buttonFont("Normal"),buttonFont("Highlight"),buttonFont("Disable")
 b:SetNormalFontObject(normal);b:SetHighlightFontObject(highlight);b:SetDisabledFontObject(disabled)
 b.guideLabel=fs
 local entry={b,fs,{normal,highlight,disabled},w-8,parent==panel and 11 or 12,parent==panel}
 buttonFonts[#buttonFonts+1]=entry
 T.styleButton(b,w,height or 29,idle)
 b:SetText(text);fitButton(entry);b:SetScript("OnClick",fn)
 return b
end
-- A real, user-clicked secure spell button opens Blizzard's training window.
-- Keep it independent of the movable guide: the guide must not become protected.
local function trainingKnown()
 local bank=Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
 if not (bank and C_SpellBook) then return false end
 return read("boolean",C_SpellBook.IsSpellKnown,BEAST_TRAINING,bank)==true
     or read("boolean",C_SpellBook.IsSpellInSpellBook,BEAST_TRAINING,bank,false)==true
end
syncTraining=function()
 if not trainingLabel then return end
 local visible=panel:IsShown() and tab=="Tierfähigkeiten"
 local combat=InCombatLockdown and InCombatLockdown()
 local known=not preview and hunter and trainingKnown()
 local pet=not preview and read("boolean",UnitExists,"pet")
 local ready=visible and not combat and not dragging and known and pet and trainingAction and trainingX~=nil
 trainingLabel:SetShown(visible)
 trainingLabel:SetEnabled(not not ready)
 if preview then trainingLabel:SetText("Tiertraining öffnen (Vorschau)")
 elseif combat then trainingLabel:SetText("Tiertraining (nach dem Kampf)")
 elseif not known then trainingLabel:SetText("Wildtierausbildung zuerst lernen")
 elseif not pet then trainingLabel:SetText("Zuerst Begleiter rufen")
 else trainingLabel:SetText("Tiertraining öffnen") end
 if not trainingAction or combat then return end
 if ready then
  trainingAction:SetSize(250*trainingScale,29*trainingScale)
  trainingAction:ClearAllPoints()
  trainingAction:SetPoint("CENTER",UIParent,"BOTTOMLEFT",trainingX+(22+125-WIDTH/2)*trainingScale,trainingY+(HEIGHT/2-474-14.5)*trainingScale)
  trainingAction:SetFrameLevel(panel:GetFrameLevel()+5)
  if not trainingActive then
   RegisterStateDriver(trainingAction,"visibility","[combat] hide; show")
   trainingActive=true
  end
  trainingAction:Show()
 else
  if trainingActive then UnregisterStateDriver(trainingAction,"visibility");trainingActive=false end
  trainingAction:Hide()
 end
end
local function left(text,x,y,w,size,gold,bold,cap)
 local f=label(panel,text,x,y,w,"GameFontHighlight",size,bold,cap)
 if gold then f:SetTextColor(unpack(C.gold)) end
 return f
end
local function show(asPreview)
 if not asPreview and not hunter then return end
 if preview~=asPreview then tab="Für dich";skillsAll=false;ammoView=false;ammoOverride=nil end
 preview=asPreview
 if panel:IsShown() then refresh() else panel:Show() end
 if panel.Raise then panel:Raise() end
end
local function zoneName(id) return D.zone[id] and D.zone[id][1] or "Gebiet unbekannt" end
local marker,markTarget,hookedMap,hookedOpenMap,clearMarkerButton
local hookedCanvases=setmetatable({}, {__mode="k"})
local callbackOwner={}
local clearMarker,updateMarker
local function hideMarkerTooltip(self)
 if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
end
local function watchCanvas(c)
 if c and not hookedCanvases[c] and c.HookScript then
  hookedCanvases[c]=true
  c:HookScript("OnSizeChanged",function() updateMarker() end)
 end
end
local function pair(fn,...)
 if not fn then return end
 local ok,x,y=pcall(fn,...)
 if ok and readable(x,"number") and readable(y,"number") and
    x==x and y==y and math.abs(x)<10000 and math.abs(y)<10000 then return x,y end
end
updateMarker=function()
 local m,t,om=WorldMapFrame,markTarget,OpenMapAPI
 local active=t and m and read("number",m.GetMapID,m)
 local stitched=om and read("boolean",om.IsStitched)
 local x,y
 if active and active==t.id then x,y=t.x,t.y
 elseif active and stitched then
  local u,v=pair(om.WorldFromMap,t.id,t.x,t.y)
  if u then x,y=pair(om.MapFromWorld,active,u,v) end
 end
 local c=x and read("table",m.GetCanvas,m)
 local w=c and read("number",c.GetWidth,c)
 local h=c and read("number",c.GetHeight,c)
 if not (w and h and w>0 and h>0 and w<math.huge and h<math.huge) then
  if marker then marker:Hide() end
  return false
 end
 watchCanvas(c)
 if not marker then
  -- SetPassThroughButtons is restricted during combat. The delayed map
  -- refresh may run after combat starts even when the original click was safe.
  if read("boolean",InCombatLockdown) then return false end
  marker=CreateFrame("Button",nil,c)
  marker.isGuideMapMarker=true
  marker:SetSize(30,30);marker:EnableMouse(true)
  marker:RegisterForClicks("RightButtonUp")
  -- Only our own marker handles a right-click. Leave the map's usual mouse
  -- actions available through the marker where the client supports it.
  if marker.SetPassThroughButtons then pcall(marker.SetPassThroughButtons,marker,"LeftButton","MiddleButton","Button4","Button5") end
  marker:SetScript("OnClick",function(_,mouse)
   if mouse=="RightButton" and markTarget then clearMarker(true) end
  end)
  marker:SetScript("OnEnter",function(self)
   if not (markTarget and GameTooltip) then return end
   GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
   GameTooltip:SetText(markTarget.label)
   GameTooltip:AddLine(("%s · %s"):format(zoneName(markTarget.zone),
    (("%.1f / %.1f"):format(100*markTarget.x,100*markTarget.y):gsub("%.",","))))
   if markTarget.area then GameTooltip:AddLine("Ungefähres Suchgebiet, kein Live-Spawnpunkt.",.82,.77,.69) end
   if markTarget.ammo then GameTooltip:AddLine(markTarget.merchant and "Selbst erfasste Position; Angebot vor Ort prüfen." or "Mitgelieferter Händler; Position und Angebot vor Ort prüfen.",.82,.77,.69) end
   GameTooltip:AddLine("Rechtsklick: Markierung entfernen",.95,.79,.53)
   GameTooltip:Show()
  end)
  marker:SetScript("OnLeave",hideMarkerTooltip)
  marker:SetScript("OnHide",hideMarkerTooltip)
  local bg=marker:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints()
  bg:SetColorTexture(.12,.08,.04,.96)
  local icon=marker:CreateTexture(nil,"ARTWORK")
  icon:SetPoint("TOPLEFT",3,-3);icon:SetPoint("BOTTOMRIGHT",-3,3)
  marker.icon=icon
  local caption=marker:CreateFontString(nil,"OVERLAY","GameFontNormal")
  caption:SetPoint("BOTTOM",marker,"TOP",0,3)
  caption:SetTextColor(1,.82,.39)
  marker.caption=caption
 elseif marker:GetParent()~=c then marker:SetParent(c) end
 local artTop=stitched and read("number",om.ArtTopLevel) or 0
 marker:SetFrameLevel(math.max(c:GetFrameLevel()+100,artTop+4))
 marker:ClearAllPoints()
 marker:SetPoint("CENTER",c,"TOPLEFT",w*x,-h*y)
 marker.icon:SetTexture(t.ammo and "Interface/AddOns/BegleiterGuide/Media/AmmoIcon.tga" or t.area and "Interface/AddOns/BegleiterGuide/Media/MinimapIcon.tga" or "Interface/AddOns/BegleiterGuide/Media/TrainerIcon.tga")
 if marker.guideTarget~=t then hideMarkerTooltip(marker);marker.guideTarget=t end
 marker.caption:SetText(t.label)
 marker:Show()
 return true
end
local function syncMarkerButton()
 if clearMarkerButton then
  clearMarkerButton:SetShown(not preview and tab=="Fundorte" and markTarget~=nil)
 end
end
clearMarker=function(fromMap)
 if preview and fromMap~=true then return end
 markTarget=nil
 updateMarker()
 syncMarkerButton()
 if panel:IsShown() and tab=="Fundorte" and not preview then
  foot:SetText("Kartenmarkierung entfernt.");fitText()
 end
end
local function watchMap()
 local m,om=WorldMapFrame,OpenMapAPI
 if m and hookedMap~=m then
  if hooksecurefunc and m.OnMapChanged then hooksecurefunc(m,"OnMapChanged",updateMarker) end
  if m.HookScript then m:HookScript("OnShow",updateMarker) end
  hookedMap=m
 end
 local c=m and read("table",m.GetCanvas,m)
 watchCanvas(c)
 if om and hookedOpenMap~=om and om.RegisterCallback then
  for _,event in ipairs({"OpenMap_ViewChanged","OpenMap_StitchedChanged","OpenMap_Showing"}) do
   pcall(om.RegisterCallback,callbackOwner,event,updateMarker)
  end
  hookedOpenMap=om
 end
end
local function showMapResult(row,id,opened)
 local x,y,label,area=M.mapLocation(row)
 markTarget=opened and id and x and {id=id,zone=row.zone,x=x,y=y,label=label,area=area,ammo=row.ammo,merchant=row.ammo and Ammo.observation(row) or nil} or nil
 syncMarkerButton()
 if markTarget then
  watchMap()
  local om=OpenMapAPI
  if om and read("boolean",om.IsStitched) then
   local u,v=pair(om.WorldFromMap,id,x,y)
   if u and om.ShowWorld then pcall(om.ShowWorld,u,v) end
  end
 end
 local function report()
  local marked=updateMarker()
  if not opened then
   foot:SetText("Karte nicht verfügbar. Fundgebiet: "..zoneName(row.zone)..".")
  elseif not id then
   foot:SetText("Karte geöffnet. Fundgebiet: "..zoneName(row.zone).." (keine direkte Zuordnung).")
  elseif marked then
   foot:SetText(("%s: %s · %s"):format(area and "Suchgebiet" or "Kartenmarker",label,(("%.1f / %.1f"):format(100*x,100*y):gsub("%.",","))))
  elseif markTarget then
   foot:SetText("Position: "..label.." · "..(("%.1f / %.1f"):format(100*x,100*y):gsub("%.",",")).." · kein Marker auf dieser Karte")
  else
   foot:SetText("Gebiet: "..zoneName(row.zone).." · keine verifizierte Position hinterlegt.")
  end
  fitText()
 end
 report()
 local t=markTarget
 if t and C_Timer and C_Timer.After then
  C_Timer.After(.2,function() if markTarget==t then
   watchMap()
   if panel:IsShown() and tab=="Fundorte" and not preview then report() else updateMarker() end
  end end)
 end
end
local function zoneMap(row)
 if not row or preview then return end
 if read("boolean",InCombatLockdown) then
  foot:SetText("Die Gebietskarte lässt sich nach dem Kampf öffnen.");fitText()
  return
 end
 local z=D.zone[row.zone]
 if not z then return end
 local canonical=D.mapAliases[row.zone]
 local function mapInfo(id)
  if id and id>0 then return read("table",C_Map and C_Map.GetMapInfo,id) end
 end
 local function matches(map)
  return readable(map,"table") and readable(map.name,"string") and M.zone(nil,map.name)==row.zone
 end
 local id
 local known=mapInfo(canonical)
 if canonical and known and (not readable(known.name,"string") or not M.zone(nil,known.name) or matches(known) or (row.ammo and known.name==row.mapName)) then
  id=canonical
 elseif canonical and not known then
  local om=OpenMapAPI
  if om and pair(om.WorldFromMap,canonical,.5,.5) then id=canonical end
 end
 if not id and matches(mapInfo(ctx.activeMap)) then id=ctx.activeMap end
 local shown=WorldMapFrame and read("number",WorldMapFrame.GetMapID,WorldMapFrame)
 if not id and matches(mapInfo(shown)) then id=shown end
 -- Other client layouts occasionally expose the same zone under a different ID.
 if not id and matches(mapInfo(row.zone)) then id=row.zone end

 if not id and C_Map and C_Map.GetMapChildrenInfo then
  -- Follow the live client's map hierarchy for zones with different IDs.
  local roots,visited={947,946,1415,1414,12,13},{}
  local current=ctx.activeMap
  for _=1,5 do
   if not current or visited[current] then break end
   visited[current]=true
   local parent=read("table",C_Map.GetMapInfo,current)
   current=parent and readable(parent.parentMapID,"number") and parent.parentMapID or nil
   if current and current>0 then table.insert(roots,1,current) end
  end
  local looked={}
  for _,root in ipairs(roots) do
   if not looked[root] then
    looked[root]=true
    local child=read("table",C_Map.GetMapChildrenInfo,root,nil,true)
    if child then
     for _,info in ipairs(child) do
      if matches(info) and readable(info.mapID,"number") and info.mapID>0 then
       id=info.mapID;break
      end
     end
    end
    if id then break end
   end
  end
 end

 if not OpenWorldMap and C_AddOns and C_AddOns.LoadAddOn then pcall(C_AddOns.LoadAddOn,"Blizzard_WorldMap") end
 local opened
 if OpenWorldMap then
  if id then opened=pcall(OpenWorldMap,id) else opened=pcall(OpenWorldMap) end
 elseif WorldMapFrame and ShowUIPanel then
  opened=pcall(ShowUIPanel,WorldMapFrame)
  if opened and id and WorldMapFrame.SetMapID then opened=pcall(WorldMapFrame.SetMapID,WorldMapFrame,id) end
 end
 -- Some map layouts keep the previous zone when the map is already open.
 local m=WorldMapFrame
 if opened and id and m and m.GetMapID and m.SetMapID and read("number",m.GetMapID,m)~=id and
    not (OpenMapAPI and read("boolean",OpenMapAPI.IsStitched)) then
  pcall(m.SetMapID,m,id)
 end
 showMapResult(row,id,opened)
end
local summary,tag,hero,sub
local cards,rows={},{}
local focus,destination
local function describe(row,trainer)
 if not row then return "" end
 if trainer then return row.name.." · "..zoneName(row.zone) end
 return ("%s · Stufe %d%s%s"):format(row.name,row.lo,row.hi>row.lo and ("–"..row.hi) or "",
    row.flag and " · "..row.flag or "")
end
local function abilityName(p)
 return ("%s · Rang %d"):format(p.ability.de,p.rank)
end
local function status(p)
 if p.futureTier then
  if p.hunterKnown then
   return p.cost~=nil and ("Jäger kennt Rang · %d Punkte nötig"):format(p.cost) or "Jäger kennt Rang · noch nicht trainierbar"
  end
  if p.future then return "Lerntier ab Jägerstufe "..p.future.lo end
  return "Nächster Rang · noch nicht trainierbar"
 end
 if p.petConfirmed then
  if p.hunterKnown then return "Tier und Jäger kennen Rang" end
  if not p.ability.trainer then
   return p.learned and "Tier hat Rang · Jäger-Lernstand notiert" or "Tier hat Rang · Jäger-Lernstand offen"
  end
  return "Im Tierzauberbuch bestätigt"
 end
 if p.hunterKnown then
  if not ctx.pet then return "Jäger kennt Rang · Begleiter rufen" end
  if M.ready(ctx,p) then
   return ("Jetzt trainierbar · %d Punkte"):format(p.cost)..(p.targetRank and " · Rang "..p.targetRank.." später" or "")
  elseif p.cost~=nil and ctx.points~=nil and p.cost>ctx.points then
   return ("Jäger kennt Rang · %d Punkte fehlen"):format(p.cost-ctx.points)
  elseif p.trainingState=="unavailable" then
   return "Jäger kennt Rang · Voraussetzungen prüfen"
  elseif p.cost~=nil then
   return ("Jäger kennt Rang · %d Punkte nötig"):format(p.cost)
  end
  return "Jäger kennt Rang · Tiertraining prüfen"
 end
 if p.learned then return "Von dir als gelernt markiert" end
 if p.petRank then return "Aktives Tier: Rang "..p.petRank.." vorhanden" end
 if not ctx.pet then return "Kein aktives Tier" end
 if ctx.petBookReadable then return "Rang nicht im Tierbuch bestätigt" end
 return "Tierzauberbuch nicht auslesbar"
end
local function focusSource(row,isTrainer)
 if not row then return end
 tab="Fundorte";ammoView=false;focus={row=row,trainer=isTrainer};refresh()
 zoneMap(row)
end
local toggleLearned
local function cardData(card,p)
 local isTrainer=card.kind=="trainer"
 card.heading:SetText(isTrainer and "BEIM TIERTRAINER" or "VON EINEM LERNTIER")
 card.name:SetText(p and abilityName(p) or (ctx.pet and ctx.petBookReadable and "Keine offenen Ränge" or "Kein Vorschlag vorhanden"))
 local source=p and (p.trainer or p.source)
 local future=p and p.future
 card.source:SetText(source and describe(source,isTrainer)
   or (future and ("Erste bekannte Quelle ab Jägerstufe "..future.lo))
   or (p and "Keine passende Quelle in dieser Version" or ""))
 local route=""
 if source then
  route=isTrainer and source.where or zoneName(source.zone)
  if not isTrainer and source.hi>ctx.level then route=route.." · nur Tiere bis Stufe "..ctx.level end
 end
 card.where:SetText(future and (future.name.." · "..zoneName(future.zone)) or route)
 card.status:SetText(p and status(p) or "")
 if p and p.futureTier then card.heading:SetText("NÄCHSTER RANG · AB TIERSTUFE "..p.min) end
 local petOnly=p and p.petConfirmed and not p.hunterKnown and not p.ability.trainer
 card.action.toTraining=p and not p.futureTier and ((p.hunterKnown and not p.petConfirmed) or petOnly) or false
 card.action:SetText(card.action.toTraining and (petOnly and "Lernstatus prüfen" or "Zum Tiertraining") or (isTrainer and "Trainer finden" or "Fundgebiet zeigen"))
 if petOnly then
  card.heading:SetText("BEGLEITER HAT DEN RANG")
  card.source:SetText("Dein Tier beherrscht diese Fähigkeit.")
  card.where:SetText(p.learned and "Jäger-Lernstand ist von dir notiert." or "Im Tiertraining den Jäger-Lernstand prüfen.")
 elseif card.action.toTraining then
  card.heading:SetText("DEM TIER BEIBRINGEN")
  card.source:SetText("Dein Jäger kennt diesen Rang.")
  card.where:SetText(ctx.pet and "Im Tiertraining beim Begleiter prüfen." or "Rufe deinen Begleiter.")
 end
 if p and p.futureTier and p.hunterKnown then
  card.source:SetText("Dein Jäger kennt diesen Rang.")
  card.where:SetText("Dein Begleiter braucht Tierstufe "..p.min..".")
  card.action:SetText("Noch nicht trainierbar");source=nil;future=nil
 end
 card.action:SetShown(p~=nil)
 card.action:SetEnabled(card.action.toTraining and not preview or (not card.action.toTraining and (source or future)~=nil))
 card.action.row=source or future
 card.mark.skill=p
 card.mark:SetShown(p~=nil and not p.futureTier and not p.hunterKnown and (not p.petConfirmed or not p.ability.trainer))
 card.mark:SetEnabled(not preview)
 card.mark:SetText(p and p.learned and "Zurücksetzen" or petOnly and "Jäger gelernt markieren" or "Gelernt markieren")
end
local function setCardVisible(card,value)
 for _,f in ipairs(card.parts) do f:SetShown(value) end
end
local function bestFor(plan,isTrainer)
 local ready,check,missing,blocked,future,other
 for _,p in ipairs(plan) do
  if (p.ability.trainer==true)==isTrainer and not p.petConfirmed then
   if p.futureTier then future=future or p
   elseif M.ready(ctx,p) then ready=ready or p
   elseif p.hunterKnown then
    if (p.cost~=nil and ctx.points~=nil and p.cost>ctx.points) or p.trainingState=="unavailable" then blocked=blocked or p
    else check=check or p end
   elseif not p.learned and (p.source or p.trainer) then missing=missing or p
   else other=other or p end
  end
 end
 return ready or check or blocked or missing or other or future
end
toggleLearned=function(p)
 if preview or not p then return end
 if (db.manual[p.id] or 0)>=p.rank then db.manual[p.id]=nil else db.manual[p.id]=p.rank end
 refresh()
end
local function rowText(i,title,detail,p,directMap)
 local row=rows[i]
 row.title:SetText(title or "");row.detail:SetText(detail or "")
 row.bg:SetShown(title~=nil and title~="")
 local marked=p and not p.futureTier and not p.hunterKnown and (not p.petConfirmed or not p.ability.trainer)
 row.mark:SetShown(marked and true or false)
 row.mark:SetEnabled(not preview)
 row.mark.skill=p
 row.loc.skill=p
 row.loc.directMap=directMap
 row.loc:SetShown(directMap~=nil or (p~=nil and not p.hunterKnown and (p.trainer or p.source or p.future)~=nil))
 row.loc:SetEnabled(not preview)
 if marked then row.mark:SetText(p.learned and "Zurücksetzen" or p.petConfirmed and "Jäger gelernt markieren" or "Als gelernt markieren") end
end
refresh=function()
 if not panel then return end
 if not panel:IsShown() then syncTraining();return end
 ctx=player()
 local level=ctx.level
 local phase=M.phase(ctx)
 local supported=phase=="train"
 for name,b in pairs(tabButtons) do b:SelectTab(name==tab) end
 heroHeading:SetText(supported and ctx.pet and "DEIN AKTIVER BEGLEITER" or "DEIN BEGLEITER")
 petBadge:SetShown(supported and ctx.pet~=nil);tag:SetShown(supported and ctx.pet~=nil)
 petPoints:SetShown(supported and ctx.pet~=nil)
 petPoints:SetText(ctx.points~=nil and ("Ausbildungspunkte: %d frei"):format(ctx.points) or "Ausbildungspunkte nicht lesbar")
 petPoints:SetTextColor(unpack(ctx.points~=nil and C.gold or C.muted))
 local unlock=M.unlock(ctx)
 summary:SetText((preview and "VORSCHAU · " or "").."Jäger · "..(level and "Stufe "..level or "Stufe unbekannt").." · "..zoneName(ctx.zone))
 local starter,alt,cat
 if supported then starter,alt,cat=M.fit(ctx) end
 local plan=supported and M.learningPlan(ctx) or {}
 local currentPlan=supported and tab=="Tierfähigkeiten" and skillsAll and M.plan(ctx) or {}
 if supported and ctx.pet then
  hero:SetText(ctx.pet..(ctx.petLevel and " · Stufe "..ctx.petLevel or ""))
  sub:SetText(ctx.family and "Familie: "..D.family[ctx.family][1].." · Ein Wechsel ist für neue Ränge nicht nötig."
   or ctx.familyName and ctx.familyName~="" and ("Familie: "..ctx.familyName.." · Nur allgemeine Fähigkeiten hinterlegt.")
   or "Tierfamilie nicht erkannt. Es erscheinen nur allgemeine Fähigkeiten.")
  tag:SetText("Behalten")
 elseif supported then
  hero:SetText(starter and "Ohne Tier: "..starter.name or "Kein aktiver Begleiter")
  sub:SetText(starter and zoneName(starter.zone).." · Empfehlung fürs Solo-Leveln" or "Ruf dein Tier für persönliche Vorschläge.")
  tag:SetText("")
 elseif phase=="prepare" then
  hero:SetText("Dein erstes Tier kannst du ab Stufe 10 zähmen.")
  sub:SetText(unlock and (unlock.name.." · Kharanos, Dun Morogh") or "Sprich auf Stufe 10 mit deinem Jäger-Ausbilder.")
  tag:SetText("")
 else
  hero:SetText("Der Guide unterstützt Allianz-Jäger von Stufe 1 bis 60.")
  sub:SetText("Über Optionen → AddOns lässt sich die Vorschau öffnen.")
  tag:SetText("")
 end
 local main=tab=="Für dich"
 skillsToggle:SetShown(tab=="Tierfähigkeiten" and supported)
 skillsToggle:SetText(skillsAll and "Nur offene Ränge" or "Aktuelle Ränge anzeigen")
 local starterHelp=not ammoView and (phase=="prepare" or (supported and not ctx.pet and level==10))
 ammoButton:SetShown(main and (supported or phase=="prepare"))
 ammoButton:SetEnabled(not preview)
 ammoRefresh:SetShown(ammoView);ammoArrows:Hide();ammoBullets:Hide();ammoForget:Hide();ammoResult=nil
 overviewHeading:SetShown(main and supported and not starterHelp)
 footerBox:SetShown(main and supported and not starterHelp)
 local upcoming=main and supported and not starterHelp and M.nextUpgrade(ctx)
 nextUpgrade:SetShown(upcoming and true or false)
 if upcoming then
  local info=("Ab Tierstufe %d: %s Rang %d"):format(upcoming.min,upcoming.ability.de,upcoming.rank)
  if upcoming.sourceLevel and upcoming.sourceLevel>math.max(ctx.level,upcoming.min) then
   info=info..(" · Lerntier ab Jägerstufe %d"):format(upcoming.sourceLevel)
  end
  if upcoming.count>1 then info=info..(" · +%d weitere"):format(upcoming.count-1) end
  nextUpgrade:SetText(info)
 end
 setCardVisible(cards[1],main and supported and not starterHelp)
 setCardVisible(cards[2],main and supported and not starterHelp)
 for i=1,#rows do rowText(i) end
 destination:SetShown(false);destination.row=nil
 if ammoView then
  local kind,why=Ammo.weapon()
  kind=ammoOverride or kind
  if not kind then
   rowText(1,"Munition kaufen",why or "Munitionsart nicht erkannt")
   rowText(2,"Munition wählen","Pfeile für Bogen / Armbrust, Kugeln für Schusswaffen.")
   ammoArrows:Show();ammoBullets:Show()
   foot:SetText("Wähle die Munition, nach der du suchen möchtest.")
  else
   local result,reason=Ammo.nearest(ctx,kind)
   local kindText=kind=="arrow" and "Pfeile" or "Kugeln"
   if result then
    local v=result.row
    ammoResult=Ammo.observation(v);ammoForget:SetShown(ammoResult~=nil)
    local coords=("%.1f / %.1f"):format(v.x*100,v.y*100):gsub("%.",",")
    rowText(1,"Nächster bekannter Händler · "..kindText,v.name.." · "..zoneName(v.zone),nil,v)
    rowText(2,"Passende Munition",Ammo.itemName(result.item).." · ab Jägerstufe "..result.rank.." · "..Ammo.stockOrigin(v,result.item))
    rowText(3,ammoResult and "Beim Besuch erfasste Position" or "Position aus Quellliste",zoneName(v.zone).." · "..coords)
    local dist=result.yards and ("Ca. %d Yards Luftlinie"):format(math.floor(result.yards+.5)) or "Im Gebiet · Kartenabstand geschätzt"
    rowText(4,"Entfernung",dist)
    foot:SetText(("Quellliste: %d · Eigene Händler: %d · Kein Live-Bestand."):format(Ammo.baseCount(),Ammo.count()))
   else
    rowText(1,"Munition kaufen · "..kindText,reason or "Kein passender Händler gefunden.")
    if Ammo.count()==0 then
     rowText(2,"So füllt sich deine Händlerliste","Öffne im Spiel ganz normal einen Händler, der Munition verkauft.")
     rowText(3,"Automatisch gespeichert","Position und Angebot werden lokal für deine Allianz-Charaktere erfasst.")
    end
    foot:SetText(("Quellliste: %d · Eigene Händler: %d · Beim Händlerbesuch aktualisiert."):format(Ammo.baseCount(),Ammo.count()))
   end
  end
 elseif starterHelp then
  rowText(1,"Jägerquest zum Zähmen",unlock and (unlock.name.." · "..unlock.where) or "Auf Stufe 10 bei deinem Jäger-Ausbilder nach der Quest fragen.")
  rowText(2,"Danach","Ein Tier auf deinem Level oder darunter zähmen.")
  if starter then rowText(3,"Fürs Solo-Leveln",describe(starter,false).." · "..zoneName(starter.zone),nil,starter) end
  if unlock then destination:SetShown(true);destination:SetEnabled(not preview);destination.row=unlock end
  foot:SetText("Der Guide zeigt Lernwege. Das Zähmen und Trainieren machst du im Spiel.")
 elseif main then
  if supported then
   cardData(cards[1],bestFor(plan,false));cardData(cards[2],bestFor(plan,true))
  end
  foot:SetText(alt and ("Alternative · "..describe(alt,false).." · "..zoneName(alt.zone)) or "Fundorte sind bekannte Gebiete, keine Live-Positionen.")
 elseif tab=="Tierfähigkeiten" then
  local shown=skillsAll and currentPlan or plan
  for i,p in ipairs(shown) do
   rowText(i,abilityName(p),("Ab Tierstufe %d · %s · %s"):format(p.min,p.ability.trainer and "Trainer" or "Lerntier",status(p)),p)
  end
  if #shown==0 and supported and ctx.pet then
   rowText(1,"Keine offenen Standardränge","Dein Begleiter hat alle hier empfohlenen Ränge gelernt.")
  end
  foot:SetText(skillsAll and "Aktuelle Ränge · Markierungen sind eigene Notizen."
   or "Offene und nächste Ränge · Kosten nach Öffnen des Tiertrainings prüfen.")
 else
  if focus then
   local r=focus.row
   rowText(1,describe(r,focus.trainer),focus.trainer and r.where or zoneName(r.zone))
   if focus.trainer then rowText(2,"Beim Tiertrainer lernen","Danach die Fähigkeit im Spiel deinem Tier beibringen.")
   else
    rowText(2,"1. Passendes Exemplar zähmen","Stallplatz prüfen und ein Tier auf deinem Level oder darunter wählen.")
    rowText(3,"2. Fähigkeit nutzen, bis du den Rang lernst","Danach dem eigentlichen Begleiter über das Tiertraining beibringen.")
   end
   destination:SetShown(true);destination:SetEnabled(not preview);destination.row=r
  elseif supported then
   if starter then rowText(1,"Robuster Begleiter",describe(starter,false).." · "..zoneName(starter.zone),nil,starter) end
   -- The overview's alternative is relative to the active pet. In Fundorte,
   -- do not list the same animal a second time when the active pet is a cat.
   local alternative=alt
   if starter and alternative==starter then alternative=cat end
   if alternative then rowText(2,"Alternative",describe(alternative,false).." · "..zoneName(alternative.zone),nil,alternative) end
   local t=M.trainer(ctx.zone)
   rowText(3,"Tiertrainer",describe(t,true).." · "..t.where,nil,t)
  end
  foot:SetText(preview and "Vorschaudaten · Kartenaktion ist im Beispiel deaktiviert." or "Die Karte zeigt hinterlegte Positionen oder nur das Gebiet, keine Live-Spawnpunkte.")
 end
 syncMarkerButton()
 syncTraining()
 fitText()
end

local function openOptions()
 if category and Settings and Settings.OpenToCategory then
  Settings.OpenToCategory(category:GetID())
 end
end

local function build()
 panel=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
 anchor=CreateFrame("Frame",nil,UIParent);anchor:SetSize(1,1)
 panel:SetSize(WIDTH,HEIGHT);panel:SetClampedToScreen(true);panel:SetFrameStrata("DIALOG")
 panel:EnableMouse(true);panel:SetMovable(not db.locked)
 -- Draw only addon-owned artwork; no global theme or other frames are changed.
 T.box(panel,0,0,WIDTH,HEIGHT,9,C.panel,C.border,-4)
 T.box(panel,22,18,42,42,7,C.brown,C.brownBorder,1)
 T.paw(panel,30,26,26,C.gold)
 left("Begleiter-Guide",78,13,650,23,true,true,30)
 summary=left("",79,43,650,12,false,false,20)
 summary:SetTextColor(unpack(C.muted))
 local grip=CreateFrame("Frame",nil,panel)
 grip:SetPoint("TOPLEFT");grip:SetSize(WIDTH-48,68)
 grip:EnableMouse(true);grip:RegisterForDrag("LeftButton")
 grip:SetScript("OnDragStart",function() if not db.locked and not dragging then dragging=true;syncTraining();panel:StartMoving() end end)
 grip:SetScript("OnDragStop",stopMove)
 button(panel,"×",WIDTH-42,17,25,function() panel:Hide() end,true,25)
 for i,name in ipairs({"Für dich","Tierfähigkeiten","Fundorte"}) do
  tabButtons[name]=button(panel,name,22+(i-1)*153,82,145,function() tab=name;focus=nil;ammoView=false;ammoOverride=nil;refresh() end,true)
 end
 button(panel,"Einstellungen",481,82,148,openOptions,true)
 ammoButton=button(panel,"Munition kaufen",639,82,129,function()
  tab="Fundorte";focus=nil;ammoView=true;ammoOverride=nil;refresh()
 end)
 ammoButton:Hide()
 T.box(panel,22,123,746,77,7,C.card,C.cardBorder,1)
 T.box(panel,35,138,43,43,7,{.13,.16,.11,1},C.greenBorder,3)
 T.paw(panel,43,146,27,C.greenText)
 heroHeading=left("",92,129,360,10,false,true,15)
 petPoints=left("",435,129,319,10,false,true,15);petPoints:SetJustifyH("RIGHT")
 heroHeading:SetTextColor(unpack(C.muted))
 hero=left("",92,145,535,17,false,true,25)
 sub=left("",92,172,659,11,false,false,18)
 sub:SetTextColor(unpack(C.muted))
 petBadge=T.box(panel,665,144,89,25,12,C.green,C.greenBorder,3)
 tag=left("",673,149,73,11,false,false,15)
 tag:SetJustifyH("CENTER");tag:SetTextColor(unpack(C.greenText))
 overviewHeading=left("DEINE NÄCHSTEN LERNSCHRITTE",24,209,740,11,true,true,18)
 local function makeCard(x,w,kind)
  local c={kind=kind}
  local bg=T.box(panel,x,233,w,198,7,C.card,C.cardBorder,1)
  local accent=T.rule(panel,x+1,244,2,176,kind=="wild" and C.gold or C.border,4)
  c.heading=left("",x+14,242,w-28,10,true,true,16)
  c.name=left("",x+14,264,w-28,17,false,true,25)
  c.source=left("",x+14,293,w-28,12,false,false,19)
  c.where=left("",x+14,316,w-28,11,false,false,18)
  local divider=T.rule(panel,x+14,337,w-28,1,C.line,4)
  c.status=left("",x+14,347,w-28,10,false,false,17)
  c.status:SetTextColor(unpack(C.muted))
  local bw=kind=="wild" and 164 or 137
  c.action=button(panel,kind=="trainer" and "Trainer finden" or "Fundgebiet zeigen",x+14,387,bw,
    function(b)
     if b.toTraining then tab="Tierfähigkeiten";focus=nil;ammoView=false;refresh() else focusSource(b.row,kind=="trainer") end
    end)
  c.mark=button(panel,"Gelernt markieren",x+14+bw+7,387,kind=="wild" and 166 or 139,function(b) toggleLearned(b.skill) end)
  c.parts={bg,accent,divider,c.heading,c.name,c.source,c.where,c.status,c.action,c.mark}
  return c
 end
 cards[1]=makeCard(22,423,"wild");cards[2]=makeCard(457,311,"trainer")
 -- Rows are separate cards; the same controls still use the existing logic.
 for i=1,5 do
  local y=217+(i-1)*45
  local r={bg=T.box(panel,22,y-4,746,42,5,C.card,C.cardBorder,1),
   title=left("",31,y,450,12,true,true,17),detail=left("",31,y+20,450,10,false,false,16)}
  r.mark=button(panel,"Als gelernt markieren",581,y+5,186,function(b) toggleLearned(b.skill) end)
  r.loc=button(panel,"Karte",493,y+5,78,function(b)
   local p=b.skill
   if b.directMap then zoneMap(b.directMap)
   elseif p then focusSource(p.trainer or p.source or p.future,p.trainer~=nil) end
  end)
  rows[i]=r
 end
 destination=button(panel,"Gebietskarte öffnen",22,411,182,function(b) zoneMap(b.row) end)
 clearMarkerButton=button(panel,"Markierung entfernen",214,411,185,function() clearMarker(false) end);clearMarkerButton:Hide()
 ammoRefresh=button(panel,"Neu suchen",411,411,130,function() refresh() end);ammoRefresh:Hide()
 ammoForget=button(panel,"Eigene Position vergessen",552,411,216,function()
  if ammoResult and not preview then
   if markTarget and markTarget.merchant==ammoResult then clearMarker(false) end
   Ammo.forget(ammoResult);refresh()
  end
 end);ammoForget:Hide()
 ammoArrows=button(panel,"Pfeile",22,365,136,function() ammoOverride="arrow";refresh() end);ammoArrows:Hide()
 ammoBullets=button(panel,"Kugeln",169,365,136,function() ammoOverride="bullet";refresh() end);ammoBullets:Hide()
 footerBox=T.box(panel,22,443,746,53,6,C.card,C.cardBorder,1)
 foot=left("",35,451,716,11,false,false,17)
 nextUpgrade=left("",35,475,716,11,true,true,17);nextUpgrade:Hide()
 skillsToggle=button(panel,"Aktuelle Ränge anzeigen",547,474,221,function()
  skillsAll=not skillsAll;refresh()
 end,true)
 skillsToggle:Hide()
 trainingLabel=button(panel,"Tiertraining öffnen",22,474,250,function() end)
 trainingLabel:SetEnabled(false);trainingLabel:Hide()
 if hunter and RegisterStateDriver and UnregisterStateDriver then
  trainingAction=CreateFrame("Button",nil,UIParent,"SecureActionButtonTemplate")
  trainingAction:SetFrameStrata("DIALOG");trainingAction:EnableMouse(true)
  trainingAction:RegisterForClicks("LeftButtonDown","LeftButtonUp")
  trainingAction:SetAttribute("type1","spell")
  trainingAction:SetAttribute("spell",BEAST_TRAINING)
  trainingAction:Hide()
 end
 stopCornerResize=A.installCornerResize(panel,WIDTH,HEIGHT,M.scale,function(size,left,top)
  db.window=size
  apply(left,top)
 end,function() if syncSizeLabels then syncSizeLabels() end end)
 panel:SetScript("OnShow",function() apply();refresh() end)
 panel:SetScript("OnHide",function() syncTraining();stopCornerResize();stopMove();preview=false;tab="Für dich";skillsAll=false;focus=nil;ammoView=false;ammoOverride=nil;syncMarkerButton() end)
 panel:Hide();apply()
end
-- Independent of the guide, including while fighting with a newly tamed pet.
-- This is a purely informational, mouse-transparent notification.
local learnToast,learnTitle,learnHeading,learnAnchor
local learnPositioning,learnDragging=false,false
local learnPositionButton,learnTestButton
local announced={}
local learnReal,learnQueue=false,{}
local function placeLearnToast()
 if not learnToast or learnDragging then return end
 local x,y,scale=M.alertPosition(UIParent:GetWidth(),UIParent:GetHeight(),db.learnX,db.learnY,db.learnSize)
 if not x then return end
 learnToast:SetScale(scale)
 learnAnchor:ClearAllPoints();learnAnchor:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,y)
 learnToast:ClearAllPoints();learnToast:SetPoint("CENTER",learnAnchor,"CENTER")
end
local function stopLearnDrag()
 if not learnDragging then return end
 learnToast:StopMovingOrSizing();learnDragging=false
 local x,y=learnToast:GetCenter()
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 if x and y and w>0 and h>0 then
  local s=learnToast:GetEffectiveScale()/UIParent:GetEffectiveScale()
  db.learnX=M.fraction((x*s-(UIParent:GetLeft() or 0))/w)
  db.learnY=M.fraction((y*s-(UIParent:GetBottom() or 0))/h)
 end
 placeLearnToast()
end
local function stopLearnPosition(hide)
 if not learnPositioning then return end
 stopLearnDrag();learnPositioning=false
 learnToast:EnableMouse(false);learnToast:SetMovable(false)
 if learnPositionButton then learnPositionButton:SetText("Position verschieben") end
 if hide then learnToast:SetScript("OnUpdate",nil);learnToast:Hide() end
end
local function ensureLearnToast()
 if learnToast then return end
 local w,h=440,96
 local f=CreateFrame("Frame","BegleiterGuideLearnToast",UIParent)
 f:SetSize(w,h);f:SetFrameStrata("TOOLTIP");f:SetFrameLevel(50)
 f:EnableMouse(false);f:SetClampedToScreen(true);f:SetMovable(false)
 learnAnchor=CreateFrame("Frame",nil,UIParent);learnAnchor:SetSize(1,1)
 T.box(f,0,0,w,h,9,C.panel,C.greenBorder,1)
 T.box(f,14,20,56,56,8,C.green,C.greenBorder,1)
 T.paw(f,27,33,30,C.greenText)
 learnHeading=label(f,"",84,13,342)
 setGuideFont(learnHeading,T.bold,12);learnHeading:SetTextColor(unpack(C.greenText))
 learnTitle=label(f,"",84,33,342)
 learnTitle:SetTextColor(unpack(C.gold))
 local sub=label(f,"Jetzt in der Wildtierausbildung verfügbar.",84,65,342)
 setGuideFont(sub,T.regular,12);sub:SetTextColor(unpack(C.text))
 f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart",function(self)
  if learnPositioning and not InCombatLockdown() then learnDragging=true;self:StartMoving() end
 end)
 f:SetScript("OnDragStop",stopLearnDrag)
 f:SetScript("OnHide",function() stopLearnPosition(false) end)
 f:Hide();learnToast=f
end
local function setLearnText(heading,title)
 learnHeading:SetText(heading)
 learnTitle:SetText(title);setGuideFont(learnTitle,T.bold,23)
 local measure=learnTitle.GetUnboundedStringWidth or learnTitle.GetStringWidth
 local measured=measure and measure(learnTitle)
 if type(measured)=="number" and measured>342 then
  setGuideFont(learnTitle,T.bold,math.max(9,23*342/measured))
 end
end
local function playLearnSound()
 local sound=SOUNDKIT and SOUNDKIT.IG_QUEST_LIST_COMPLETE
 if not sound or db.learnVolume<=0 then return end
 -- Official Forever API, also used by Blizzard's Combat Audio Alerts:
 -- override only this sound's volume on a 0..1 scale, never a global CVar.
 if C_Sound and C_Sound.PlaySoundWithOptions then
  local ok=pcall(C_Sound.PlaySoundWithOptions,{soundKitID=sound,volumeOverride=db.learnVolume/100,forceNoDuplicates=true})
  if ok then return end
 end
 -- Do not play a louder sound than requested on older clients.
 if db.learnVolume==100 and PlaySound then pcall(PlaySound,sound) end
end
local function presentLearnToast(title,example)
 ensureLearnToast();stopLearnPosition(false);placeLearnToast()
 learnReal=not example
 if learnPositionButton then learnPositionButton:SetEnabled(not learnReal) end
 if learnTestButton then learnTestButton:SetEnabled(not learnReal) end
 setLearnText(example and "TESTMELDUNG · TIERFÄHIGKEIT" or "NEUE TIERFÄHIGKEIT GELERNT",title)
 learnToast.remaining=db.learnDuration
 learnToast:SetScript("OnUpdate",function(self,elapsed)
  self.remaining=self.remaining-elapsed
  if self.remaining<=0 then
   self:SetScript("OnUpdate",nil)
   local nextTitle=learnReal and table.remove(learnQueue,1)
   learnReal=false
   if nextTitle then presentLearnToast(nextTitle,false) else
    if learnPositionButton then learnPositionButton:SetEnabled(true) end
    if learnTestButton then learnTestButton:SetEnabled(true) end
    self:Hide()
   end
  end
 end)
 learnToast:Show();playLearnSound()
end
local function showLearnToast(title,example)
 -- Keep simultaneous learning messages from replacing each other before
 -- they can be read. A real alert always takes precedence over a demo.
 if learnReal and learnToast and learnToast:IsShown() then
  if not example then learnQueue[#learnQueue+1]=title end
  return
 end
 presentLearnToast(title,example)
end
local function toggleLearnPosition()
 if learnPositioning then stopLearnPosition(true);return end
 if InCombatLockdown() or (learnReal and learnToast and learnToast:IsShown()) then return end
 ensureLearnToast();placeLearnToast()
 learnPositioning=true
 learnToast:SetScript("OnUpdate",nil)
 setLearnText("POSITION · MIT DER MAUS ZIEHEN","Kralle · Rang 3")
 learnToast:SetMovable(true);learnToast:EnableMouse(true);learnToast:Show()
 if learnPositionButton then learnPositionButton:SetText("Position speichern") end
end
local function learnOptions()
 local box=CreateFrame("Frame")
 label(box,"Lernmeldung",16,16,450,"GameFontNormalHuge")
 label(box,"Nur bei eindeutig erlernten Tierfähigkeiten.",16,49,550)
 local b=CreateFrame("CheckButton",nil,box,"UICheckButtonTemplate")
 b:SetPoint("TOPLEFT",12,-82)
 label(box,"Lernmeldung aktivieren",51,90,430):SetTextColor(1,1,1)
 b:SetChecked(db.learnAlert)
 b:SetScript("OnShow",function(self) self:SetChecked(db.learnAlert) end)
 b:SetScript("OnClick",function(self)
  db.learnAlert=not not self:GetChecked()
  if not db.learnAlert and learnToast then
   stopLearnPosition(true);learnReal=false;learnQueue={};learnToast:SetScript("OnUpdate",nil);learnToast:Hide()
   if learnPositionButton then learnPositionButton:SetEnabled(true) end
   if learnTestButton then learnTestButton:SetEnabled(true) end
  end
 end)
 local updates={}
 local function control(key,title,y,suffix)
  local limits=M.alertLimits[key]
  label(box,title,16,y+7,185,"GameFontNormal")
  local v=label(box,"",239,y+7,76);v:SetJustifyH("CENTER")
  local minus,plus
  local function update()
   v:SetText(db[key]..suffix);minus:SetEnabled(db[key]>limits[1]);plus:SetEnabled(db[key]<limits[2])
  end
  local function move(n)
   db[key]=M.alertValue(key,db[key]+n);update()
   if key=="learnSize" then placeLearnToast() end
  end
  minus=button(box,"−",200,y,34,function() move(-limits[3]) end)
  plus=button(box,"+",319,y,34,function() move(limits[3]) end)
  updates[#updates+1]=update;update()
 end
 control("learnVolume","Lautstärke",132," %")
 control("learnSize","Meldungsgröße",174," %")
 control("learnDuration","Anzeigedauer",216," Sek.")
 label(box,"0 % = lautlos. Die Spieleinstellungen bleiben unverändert.",16,258,550)
 learnTestButton=button(box,"Lernmeldung testen",16,298,190,function() showLearnToast("Kralle · Rang 3",true) end)
 learnPositionButton=button(box,"Position verschieben",215,298,190,toggleLearnPosition)
 label(box,"Vorschau mit linker Maustaste ziehen, dann Position speichern.",16,339,550)
 label(box,"Echte Lernmeldungen haben Vorrang vor der Vorschau.",16,414,550)
 button(box,"Position zurücksetzen",16,375,190,function()
  stopLearnDrag();db.learnX,db.learnY=.5,.86;placeLearnToast()
 end)
 button(box,"Alles zurücksetzen",215,375,190,function()
  stopLearnDrag()
  for key,limits in pairs(M.alertLimits) do db[key]=limits[4] end
  db.learnX,db.learnY=.5,.86;db.learnAlert=true;b:SetChecked(true)
  for _,update in ipairs(updates) do update() end
  placeLearnToast()
 end)
 box:SetScript("OnHide",function() stopLearnPosition(true) end)
 return box
end
-- Small independent HUD: no polling, no secure actions, no guide preview data.
local pointsFrame,pointsAnchor,pointsText,pointsPositionButton
local pointsEditing,pointsDragging=false,false
local pointsEpoch=0
local POINTS_W,POINTS_H=234,36
local function placePoints()
 if not pointsFrame or pointsDragging then return end
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 if w<=0 or h<=0 then return end
 local scale=math.min(db.pointsSize/100,math.max(1,w-12)/POINTS_W,math.max(1,h-12)/POINTS_H)
 local x,y=M.placement(w,h,POINTS_W*scale,POINTS_H*scale,db.pointsX,db.pointsY)
 pointsFrame:SetScale(scale)
 pointsAnchor:ClearAllPoints();pointsAnchor:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,y)
 pointsFrame:ClearAllPoints();pointsFrame:SetPoint("CENTER",pointsAnchor,"CENTER")
end
local function stopPointsDrag()
 if not pointsDragging then return end
 pointsFrame:StopMovingOrSizing();pointsDragging=false
 local x,y=pointsFrame:GetCenter()
 local w,h=UIParent:GetWidth(),UIParent:GetHeight()
 if x and y and w>0 and h>0 then
  local s=pointsFrame:GetEffectiveScale()/UIParent:GetEffectiveScale()
  db.pointsX=M.fraction((x*s-(UIParent:GetLeft() or 0))/w)
  db.pointsY=M.fraction((y*s-(UIParent:GetBottom() or 0))/h)
 end
 placePoints()
end
local function ensurePointsFrame()
 if pointsFrame then return end
 local f=CreateFrame("Frame","BegleiterGuidePointsHUD",UIParent)
 pointsFrame=f
 pointsAnchor=CreateFrame("Frame",nil,UIParent);pointsAnchor:SetSize(1,1)
 f:SetSize(POINTS_W,POINTS_H);f:SetFrameStrata("BACKGROUND")
 f:SetClampedToScreen(true);f:EnableMouse(false);f:SetMovable(false)
 T.box(f,0,0,POINTS_W,POINTS_H,7,C.panel,C.greenBorder,1)
 T.box(f,7,5,26,26,5,C.green,C.greenBorder,1)
 T.paw(f,11,9,18,C.greenText)
 pointsText=label(f,"",41,10,185)
 setGuideFont(pointsText,T.bold,12);pointsText:SetTextColor(unpack(C.greenText))
 f:RegisterForDrag("LeftButton")
 f:SetScript("OnDragStart",function(self)
  if pointsEditing and not pointsDragging and not InCombatLockdown() then
   pointsDragging=true;self:StartMoving()
  end
 end)
 f:SetScript("OnDragStop",stopPointsDrag)
 f:Hide();placePoints()
end
local function refreshPoints()
 if not hunter then return end
 local value
 if not pointsEditing and db.pointsHUD and read("boolean",UnitExists,"pet") then value=Training.points() end
 if not pointsEditing and (not value or value<=0) then
  if pointsFrame then pointsFrame:Hide() end
  return
 end
 ensurePointsFrame()
 local title=pointsEditing and "Vorschau · 55 freie Punkte" or
  (value==1 and "1 freier Ausbildungspunkt" or ("%d freie Ausbildungspunkte"):format(value))
 pointsText:SetText(title)
 setGuideFont(pointsText,T.bold,12)
 local measure=pointsText.GetUnboundedStringWidth or pointsText.GetStringWidth
 local measured=measure and measure(pointsText)
 if type(measured)=="number" and measured>185 then
  setGuideFont(pointsText,T.bold,math.max(7,12*185/measured))
 end
 pointsFrame:Show()
end
local function stopPointsPosition()
 if not pointsEditing then return end
 stopPointsDrag();pointsEditing=false
 pointsFrame:EnableMouse(false);pointsFrame:SetMovable(false);pointsFrame:SetFrameStrata("BACKGROUND")
 if pointsPositionButton then pointsPositionButton:SetText("Position verschieben") end
 refreshPoints()
end
local function togglePointsPosition()
 if pointsEditing then stopPointsPosition();return end
 if InCombatLockdown() then return end
 pointsEditing=true;ensurePointsFrame()
 pointsFrame:SetFrameStrata("TOOLTIP");pointsFrame:SetMovable(true);pointsFrame:EnableMouse(true)
 pointsPositionButton:SetText("Position speichern")
 refreshPoints()
end
local function pointsOptions()
 local box=CreateFrame("Frame")
 label(box,"Punkteanzeige",16,16,450,"GameFontNormalHuge")
 label(box,"Freie Ausbildungspunkte deines aktiven Begleiters im Spiel anzeigen.",16,49,550)
 local b=CreateFrame("CheckButton",nil,box,"UICheckButtonTemplate")
 b:SetPoint("TOPLEFT",12,-82)
 label(box,"Punkteanzeige aktivieren",51,90,430):SetTextColor(1,1,1)
 b:SetChecked(db.pointsHUD)
 b:SetScript("OnShow",function(self) self:SetChecked(db.pointsHUD) end)
 b:SetScript("OnClick",function(self)
  db.pointsHUD=not not self:GetChecked()
  if not db.pointsHUD then stopPointsPosition() end
  refreshPoints()
 end)
 label(box,"Nur sichtbar, wenn freie Punkte sicher erkannt werden.",16,125,550)
 label(box,"Anzeigegröße",16,168,185,"GameFontNormal")
 local v=label(box,"",239,168,76);v:SetJustifyH("CENTER")
 local minus,plus
 local function update()
  v:SetText(db.pointsSize.." %");minus:SetEnabled(db.pointsSize>85);plus:SetEnabled(db.pointsSize<140)
  placePoints()
 end
 local function move(n) db.pointsSize=M.scale(db.pointsSize+n);update() end
 minus=button(box,"−",200,161,34,function() move(-5) end)
 plus=button(box,"+",319,161,34,function() move(5) end)
 update()
 pointsPositionButton=button(box,"Position verschieben",16,207,190,togglePointsPosition)
 button(box,"Position zurücksetzen",215,207,190,function()
  stopPointsDrag();db.pointsX,db.pointsY=.72,.30;placePoints()
 end)
 label(box,"Vorschau mit linker Maustaste ziehen und Position speichern.",16,248,550)
 label(box,"Im normalen Spiel bleibt die Anzeige mausklick-durchlässig.",16,270,550)
 box:SetScript("OnHide",stopPointsPosition)
 return box
end
local function options()
 if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
 local box=CreateFrame("Frame")
 label(box,"Begleiter-Guide",16,16,450,"GameFontNormalHuge")
 label(box,"Allianz · Stufe 1–60 · Kein automatisches Zähmen oder Trainieren",16,49,550)
 local open=button(box,"Guide öffnen",16,78,152,function() show(false) end)
 open:SetEnabled(hunter)
 button(box,"Vorschau testen",178,78,156,function() focus=nil;show(true) end)
 local function toggle(key,title,y,after)
  local b=CreateFrame("CheckButton",nil,box,"UICheckButtonTemplate")
  b:SetPoint("TOPLEFT",12,-y)
  local l=label(box,title,51,y+8,430);l:SetTextColor(1,1,1)
  b:SetChecked(db[key]);b:SetScript("OnShow",function(self) self:SetChecked(db[key]) end)
  b:SetScript("OnClick",function(self) db[key]=not not self:GetChecked();after() end)
 end
 toggle("minimap","Minimap-Knopf anzeigen",127,function() if setMinimapVisible then setMinimapVisible(db.minimap) end end)
 toggle("locked","Fensterposition sperren",164,function()
  if db.locked then stopMove() end
  panel:SetMovable(not db.locked)
 end)
 local lines={}
 syncSizeLabels=function() for _,fn in ipairs(lines) do fn() end end
 local function size(key,title,y)
  label(box,title,16,y+7,185,"GameFontNormal")
  local v=label(box,"",239,y+7,64);v:SetJustifyH("CENTER")
  local minus,plus
  local function update()
   v:SetText(("%d %%"):format(db[key]));minus:SetEnabled(db[key]>85);plus:SetEnabled(db[key]<140)
  end
  local function move(n) db[key]=M.scale(db[key]+n);apply();update() end
  minus=button(box,"−",200,y,34,function() move(-5) end)
  plus=button(box,"+",307,y,34,function() move(5) end)
  lines[#lines+1]=update;update()
 end
 size("window","Fenstergröße",209);size("text","Schriftgröße",248)
 button(box,"Größen zurücksetzen",16,291,190,function()
  db.window,db.text=100,100;apply()
  for _,fn in ipairs(lines) do fn() end
 end)
 button(box,"Fenster zentrieren",215,291,173,function() stopMove();db.x,db.y=.5,.5;place() end)
 toggle("minimapCollector","Minimap-Knopf in OneForAll anzeigen",329,function()
  if setMinimapVisible then setMinimapVisible() end
 end)
 label(box,"DaylightUI + OneForAll: Nur einen Minimap-Sammler nutzen.",16,373,550,"GameFontNormal")
 label(box,"/dui → Minikarte und Infos → Minikarte:",16,395,550)
 label(box,"Schublade für Addon-Buttons deaktivieren, danach /reload.",16,415,550)
 label(box,"Chatbefehle: "..OPTIONS_COMMAND.." oder "..OPTIONS_SHORT_COMMAND,16,452,550,"GameFontNormal")
 label(box,"Öffnen dieses Menü direkt.",16,474,550)
 category=Settings.RegisterCanvasLayoutCategory(box,"Begleiter-Guide");Settings.RegisterAddOnCategory(category)
 if hunter then
  local child=learnOptions()
  local learnCategory
  if Settings.RegisterCanvasLayoutSubcategory then
   learnCategory=Settings.RegisterCanvasLayoutSubcategory(category,child,"Lernmeldung")
  else
   learnCategory=Settings.RegisterCanvasLayoutCategory(child,"Begleiter-Guide: Lernmeldung")
   Settings.RegisterAddOnCategory(learnCategory)
  end
  button(box,"Lernmeldung einstellen",344,78,190,function()
   if Settings.OpenToCategory and learnCategory then Settings.OpenToCategory(learnCategory:GetID()) end
  end)
  local pointsChild=pointsOptions()
  local pointsCategory
  if Settings.RegisterCanvasLayoutSubcategory then
   pointsCategory=Settings.RegisterCanvasLayoutSubcategory(category,pointsChild,"Punkteanzeige")
  else
   pointsCategory=Settings.RegisterCanvasLayoutCategory(pointsChild,"Begleiter-Guide: Punkteanzeige")
   Settings.RegisterAddOnCategory(pointsCategory)
  end
  button(box,"Punkteanzeige einstellen",365,209,169,function()
   if Settings.OpenToCategory and pointsCategory then Settings.OpenToCategory(pointsCategory:GetID()) end
  end)
 end
end
local f=CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent",function(self,event,unit)
 if event=="PLAYER_LOGIN" then
  local _,class=UnitClass("player")
  hunter=readable(class,"string") and class=="HUNTER"
  if type(BegleiterGuideDB)~="table" then BegleiterGuideDB={} end
  db=BegleiterGuideDB
  BegleiterGuideVendorDB=Ammo.load(BegleiterGuideVendorDB)
  if type(db.manual)~="table" then db.manual={} end
  db.hunterRanks=Training.sanitize(db.hunterRanks)
  for k,v in pairs(db.manual) do if not D.abilities[k] or type(v)~="number" or v~=v or not D.abilities[k].levels[v] then db.manual[k]=nil end end
  db.window,db.text=M.scale(db.window),M.scale(db.text)
  db.x,db.y=M.fraction(db.x),M.fraction(db.y)
  db.minimap=db.minimap~=false;db.locked=db.locked==true;db.learnAlert=db.learnAlert~=false
  for key in pairs(M.alertLimits) do db[key]=M.alertValue(key,db[key]) end
  db.learnX=M.fraction(db.learnX)
  db.learnY=M.fraction(type(db.learnY)=="number" and db.learnY==db.learnY and db.learnY or .86)
  db.pointsHUD=db.pointsHUD==true;db.pointsSize=M.scale(db.pointsSize)
  db.pointsX=M.fraction(type(db.pointsX)=="number" and db.pointsX==db.pointsX and math.abs(db.pointsX)<math.huge and db.pointsX or .72)
  db.pointsY=M.fraction(type(db.pointsY)=="number" and db.pointsY==db.pointsY and math.abs(db.pointsY)<math.huge and db.pointsY or .30)
  build();options();refreshPoints()
  if SlashCmdList then
   SLASH_BEGLEITERGUIDEOPTIONS1=OPTIONS_COMMAND
   SLASH_BEGLEITERGUIDEOPTIONS2=OPTIONS_SHORT_COMMAND
   SlashCmdList.BEGLEITERGUIDEOPTIONS=openOptions
  end
  if hunter then
   local _, setVisible=A.createMinimapLauncher("BegleiterGuideLauncher","BG","Begleiter-Guide",
    "Interface/AddOns/BegleiterGuide/Media/MinimapIcon.tga",db,math.pi*1.25,function()
     if panel:IsShown() then panel:Hide() else show(false) end
    end)
   setMinimapVisible=setVisible
  end
  for _,name in ipairs({"PLAYER_LEVEL_UP","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA","PLAYER_EQUIPMENT_CHANGED","UNIT_PET","UNIT_LEVEL",
                          "SPELLS_CHANGED","SPELL_TEXT_UPDATE","MERCHANT_SHOW","MERCHANT_UPDATE","MERCHANT_CLOSED","TRAINER_SHOW","TRAINER_UPDATE","TRAINER_CLOSED","CHAT_MSG_SYSTEM","UNIT_PET_TRAINING_POINTS","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED"}) do self:RegisterEvent(name) end
 elseif event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED" then apply();placeLearnToast();placePoints()
 elseif event=="PLAYER_REGEN_DISABLED" then stopLearnPosition(true);stopPointsPosition();refresh()
 elseif event=="MERCHANT_SHOW" then
  merchantEpoch=merchantEpoch+1;local epoch=merchantEpoch
  Ammo.begin()
  if Ammo.scan() then refresh() end
  -- The merchant frame or its item links may arrive just after the event.
  if C_Timer and C_Timer.After then
   for _,delay in ipairs({.15,.5,1.2}) do C_Timer.After(delay,function()
    if epoch==merchantEpoch and Ammo.scan() then refresh() end
   end) end
  end
 elseif event=="MERCHANT_UPDATE" then
  if Ammo.scan() then refresh() end
 elseif event=="MERCHANT_CLOSED" then
  merchantEpoch=merchantEpoch+1;Ammo.finish()
 elseif event=="TRAINER_SHOW" then
  trainingEpoch=trainingEpoch+1
  local epoch=trainingEpoch
  readTraining();refresh()
  if C_Timer and C_Timer.After then
   for _,delay in ipairs({.2,.8}) do
    C_Timer.After(delay,function()
     if epoch==trainingEpoch then readTraining();refresh() end
    end)
   end
  end
 elseif event=="TRAINER_CLOSED" then
  trainingEpoch=trainingEpoch+1;refresh()
 elseif event=="CHAT_MSG_SYSTEM" then
  if hunter then
   local learned,title,token=Training.learnMessage(unit,db.hunterRanks)
   if learned then
    if title and token and not announced[token] then
     announced[token]=true
     if db.learnAlert then showLearnToast(title,false) end
    end
    refresh()
   end
  end
 elseif event=="PLAYER_REGEN_ENABLED" then
  if markTarget then watchMap();updateMarker() end
  readTraining();refresh()
 elseif event=="TRAINER_UPDATE" or event=="UNIT_PET_TRAINING_POINTS"
  or event=="SPELLS_CHANGED" or event=="SPELL_TEXT_UPDATE" then readTraining();refresh()
 elseif event=="PLAYER_ENTERING_WORLD" then merchantEpoch=merchantEpoch+1;Ammo.finish();Training.clearCosts();ammoOverride=nil;refresh()
 elseif event=="PLAYER_EQUIPMENT_CHANGED" then ammoOverride=nil;refresh()
 elseif event=="UNIT_PET" and readable(unit,"string") and (unit=="player" or unit=="pet") then
  Training.clearCosts();trainingEpoch=trainingEpoch+1;refresh()
 elseif event~="UNIT_PET" and event~="UNIT_LEVEL" or readable(unit,"string") and (unit=="player" or unit=="pet") then
  refresh()
 end
 if event=="UNIT_PET_TRAINING_POINTS" or event=="PLAYER_ENTERING_WORLD" or event=="PLAYER_REGEN_ENABLED"
  or event=="TRAINER_UPDATE" or event=="TRAINER_CLOSED" or event=="SPELLS_CHANGED" or event=="SPELL_TEXT_UPDATE"
  or (event=="UNIT_PET" or event=="UNIT_LEVEL") and readable(unit,"string") and (unit=="player" or unit=="pet") then
  refreshPoints()
  -- Pet/world data can become readable just after the transition. A bounded
  -- retry reads the current pet, never a captured value; no continuous polling.
  if event=="UNIT_PET" or event=="PLAYER_ENTERING_WORLD" then
   pointsEpoch=pointsEpoch+1;local epoch=pointsEpoch
   if hunter and db.pointsHUD and C_Timer and C_Timer.After then
    for _,delay in ipairs({.2,.7}) do
     C_Timer.After(delay,function() if epoch==pointsEpoch then refreshPoints() end end)
    end
   end
  end
 end
end)

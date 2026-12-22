local frames={}
local widget={}
widget.__index=widget
local function new(kind,parent,template)
 local w=setmetatable({kind=kind,parent=parent,template=template,s={},events={},shown=true,enabled=true},widget)
 frames[#frames+1]=w;return w
end
function widget:SetPoint(...) self.point={...} end
function widget:GetParent() return self.parent end
function widget:SetParent(parent) self.parent=parent end
function widget:GetScript(e) return self.s[e] end
function widget:SetAllPoints() end
function widget:SetTexture(texture) self.texture=texture end
function widget:SetNormalTexture(texture) self.texture=texture end
function widget:SetHighlightTexture() end
function widget:RegisterForClicks(...) self.registeredClicks={...} end
function widget:SetPassThroughButtons(...) assert(not InCombatLockdown());self.passThroughButtons={...} end

function widget:ClearAllPoints() self.point=nil end
function widget:SetSize(w,h) self.width,self.height=w,h end
function widget:SetWidth(w) self.width=w end
function widget:GetWidth() return self.width end
function widget:GetHeight() return self.height end
function widget:GetLeft() return self.left or 0 end
function widget:GetTop() return self.top or 0 end
function widget:GetBottom() return 0 end
function widget:GetCenter() return self.x,self.y end
function widget:SetScale(s) self.scale=s end
function widget:GetEffectiveScale() return (self.scale or 1)*(self.parent and self.parent:GetEffectiveScale() or 1) end
function widget:GetFont() return "Fonts/mock.ttf",12,"" end
function widget:SetFont(file,size) assert(size>0);self.fontSize=size;self.fontFile=file;return true end
function widget:GetUnboundedStringWidth() return #(self.text or "") * (self.fontSize or 12)*.48 end
function widget:SetFontString(f) self.fontString=f end
function widget:SetTexCoord(...) self.coords={...} end
function widget:SetVertexColor(...) self.color={...} end
function widget:CopyFontObject() end
function widget:CreateFontString() return new("FontString",self) end
function widget:CreateTexture(_,layer,_,sub) local t=new("Texture",self);t.layer,t.sublevel=layer,sub or 0;return t end
function widget:SetText(t) self.text=t;if self.fontString then self.fontString.text=t end end
function widget:SetScript(e,f) self.s[e]=f end
function widget:HookScript(e,f) self.s[e]=f end
function widget:RegisterEvent(e) self.events[e]=true end
function widget:IsShown() return self.shown end
function widget:SetShown(x) if x then self:Show() else self:Hide() end end
function widget:Show() if not self.shown then self.shown=true;if self.s.OnShow then self.s.OnShow(self) end end end
function widget:Hide() if self.shown then self.shown=false;if self.s.OnHide then self.s.OnHide(self) end end end
function widget:IsEnabled() return self.enabled end
function widget:SetEnabled(v) local old=self.enabled;self.enabled=v;if old~=v then local f=self.s[v and "OnEnable" or "OnDisable"];if f then f(self) end end end
function widget:SetChecked(v) self.checked=v end
function widget:GetChecked() return self.checked end
function widget:SetMovable(v) self.movable=v end
function widget:StartMoving() assert(self.movable);self.moving=true end
function widget:StopMovingOrSizing() self.moving=false end
function widget:GetFrameLevel() return 1 end
for _,name in ipairs({"SetFrameLevel","SetNormalFontObject","SetHighlightFontObject","SetDisabledFontObject","SetJustifyH",
 "SetWordWrap","SetMaxLines","SetFrameStrata","SetClampedToScreen","EnableMouse",
 "SetBackdrop","SetBackdropColor","SetBackdropBorderColor","RegisterForDrag","Raise"}) do widget[name]=function() end end

function widget:EnableMouse(v) self.mouseEnabled=v end
function widget:SetFrameStrata(v) self.strata=v end
function widget:SetColorTexture(...) self.color={...} end
function widget:SetTextColor(...) self.color={...} end
UIParent=new("Frame");UIParent:SetSize(1920,1080)
Minimap=new("Frame",UIParent);Minimap:SetSize(160,160)
GameFontNormal,GameFontHighlight,GameFontDisable={},{},{}
function CreateFrame(kind,name,parent,template) local f=new(kind,parent,template);f.name=name;return f end
function CreateFont() return new("Font") end
local class,pet,level="HUNTER",true,10
function UnitClass() return "Jäger",class end
function UnitRace() return "Zwerg","Dwarf" end
function UnitLevel(w) return w=="pet" and 10 or level end
function UnitExists(w) return w=="pet" and pet end
function UnitName() return "Knut" end
function UnitFactionGroup() return "Alliance" end
function UnitCreatureFamily() return "Bär" end
local mapID,opened
function InCombatLockdown() return false end
WorldMapFrame={SetMapID=function(_,id) mapID=id end}
function ShowUIPanel() opened=true end
C_Map={GetBestMapForUnit=function()return 37 end,GetMapInfo=function(id)return {name=id==37 and "Wald von Elwynn" or "Sturmwind"} end}
Enum={SpellBookSpellBank={Pet=1}}
C_SpellBook={HasPetSpells=function() return 1 end,GetSpellBookItemInfo=function(i,b)
 assert(i==1 and b==1);return {name="Kralle",subName="Rang 2"}
end}
local opts,openedCategory,learnOpts,pointsOpts
SlashCmdList={}
Settings={RegisterCanvasLayoutCategory=function(box) opts=box;return {GetID=function()return 1 end} end,
 RegisterCanvasLayoutSubcategory=function(category,box,name)
  assert(category:GetID()==1)
  if name=="Lernmeldung" then learnOpts=box;return {GetID=function()return 2 end} end
  assert(name=="Punkteanzeige");pointsOpts=box;return {GetID=function()return 3 end}
 end,
 RegisterAddOnCategory=function() end,OpenToCategory=function(id)assert(id==1 or id==2 or id==3);openedCategory=id end}

local function load(db)
 frames={};BegleiterGuideDB=db
 local a={}
 for _,file in ipairs({"Data","Model","AmmoData","Ammo","Training","CornerResize","MinimapLauncher","Theme","UI"}) do assert(loadfile(""..file..".lua"))("BegleiterGuide",a) end
 local f=frames[1];f.s.OnEvent(f,"PLAYER_LOGIN");return f
end
local function find(kind,ss,parent)
 for _,w in ipairs(frames) do
  if w.kind==kind and (not ss or (w.text==ss or w.launcherLabel==ss)) and (not parent or w.parent==parent) and w.shown then return w end
 end
end
local function click(b) assert(b and b.enabled and b.shown,debug.traceback(b and tostring(b.text) or "missing button"));b.s.OnClick(b) end
local f=load({manual={fake=1,claw=99}})
assert(f.events.UNIT_LEVEL and not BegleiterGuideDB.manual.fake and not BegleiterGuideDB.manual.claw)
assert(SLASH_BEGLEITERGUIDEOPTIONS1=="/begleiter" and SLASH_BEGLEITERGUIDEOPTIONS2=="/bgopt")
assert(type(SlashCmdList.BEGLEITERGUIDEOPTIONS)=="function")
assert(find("FontString","Chatbefehle: /begleiter oder /bgopt",opts))
assert(find("FontString","Öffnen dieses Menü direkt.",opts))
assert(find("FontString","DaylightUI + OneForAll: Nur einen Minimap-Sammler nutzen.",opts))
assert(find("FontString","Schublade für Addon-Buttons deaktivieren, danach /reload.",opts))
SlashCmdList.BEGLEITERGUIDEOPTIONS("")
assert(openedCategory==1)
openedCategory=nil
local mini=find("Button","BG",UIParent);assert(mini)
click(mini)
local panel=find("Frame",nil,UIParent);assert(panel and panel.template=="BackdropTemplate")
assert(find("FontString","Knut · Stufe 10",panel))
click(find("Button","Tierfähigkeiten",panel))
assert(not find("FontString","Kralle · Rang 2",panel) and find("FontString","Kralle · Rang 3",panel))
click(find("Button","Aktuelle Ränge anzeigen",panel))
assert(find("FontString","Ab Tierstufe 8 · Lerntier · Tier hat Rang · Jäger-Lernstand offen",panel))
local ownPetNote=find("Button","Jäger gelernt markieren",panel);assert(ownPetNote)
click(ownPetNote);assert(BegleiterGuideDB.manual.claw==2)
click(find("Button","Zurücksetzen",panel));assert(BegleiterGuideDB.manual.claw==nil)
local mark=find("Button","Als gelernt markieren",panel);click(mark)
assert(BegleiterGuideDB.manual.bite==2)
click(find("Button","Zurücksetzen",panel))
assert(BegleiterGuideDB.manual.bite==nil)
click(find("Button","Vorschau testen",opts))
assert(find("FontString","VORSCHAU · Jäger · Stufe 10 · Wald von Elwynn",panel))
click(find("Button","Fundgebiet zeigen",panel))
assert(not find("Button","Gebietskarte öffnen",panel).enabled)
assert(not mapID and not opened and next(BegleiterGuideDB.manual)==nil)
click(find("Button","Fundorte",panel))
local previewMapButtons=0
for _,w in ipairs(frames) do
 if w.text=="Karte" and w.shown and w.parent==panel then
  assert(not w.enabled);previewMapButtons=previewMapButtons+1
 end
end
assert(previewMapButtons>=2 and not find("Button","Gebietskarte öffnen",panel))
click(mini);assert(not panel.shown)
click(mini);assert(find("FontString","Knut · Stufe 10",panel))
click(find("Button","Trainer finden",panel));click(find("Button","Gebietskarte öffnen",panel))
assert(opened and mapID==1453)
local plus={}
for _,b in ipairs(frames) do if b.parent==opts and b.text=="+" then plus[#plus+1]=b end end
click(plus[1]);assert(panel.scale==1.05 and BegleiterGuideDB.window==105)
click(plus[2]);assert(BegleiterGuideDB.text==105 and panel.scale==1.05)
local grip
for _,w in ipairs(frames) do if w.parent==panel and w.s.OnDragStart and not w.isCornerResize then grip=w end end
grip.s.OnDragStart();assert(panel.moving)
panel.x,panel.y=1200/1.05,620/1.05
grip.s.OnDragStop()
assert(math.abs(BegleiterGuideDB.x-1200/1920)<1e-8)
local saved=BegleiterGuideDB;saved.locked=true;saved.minimap=false
load(saved)
assert(not find("Button","BG",UIParent))
click(find("Button","Guide öffnen",opts))
panel=find("Frame",nil,UIParent);assert(not panel.movable)
SlashCmdList.BEGLEITERGUIDEOPTIONS("")
assert(openedCategory==1,"Optionen müssen auch ohne Minimap-Knopf erreichbar sein")
openedCategory=nil
click(find("Button","Einstellungen",panel));assert(openedCategory==1)
print("Chatbefehle und Einstellungen: gleiche Addon-Kategorie, auch ohne Minimap: OK")
assert(math.abs(panel.point[2].point[4]-1200)<1e-8)
class="WARRIOR"
load({})
assert(not find("Button","BG",UIParent) and not find("Button","Guide öffnen",opts).enabled)
click(find("Button","Vorschau testen",opts))
assert(find("FontString","Bär · Stufe 10"))
class,level,pet="HUNTER",9,false
f=load({})
click(find("Button","BG",UIParent))
panel=find("Frame",nil,UIParent)
assert(find("FontString","Dein erstes Tier kannst du ab Stufe 10 zähmen.",panel))
assert(find("FontString","Grif Wildheart · Kharanos, Dun Morogh",panel))
level=10;f.s.OnEvent(f,"PLAYER_LEVEL_UP")
assert(find("FontString","Jägerquest zum Zähmen",panel))
level=60;f.s.OnEvent(f,"PLAYER_LEVEL_UP")
assert(find("FontString","Knurren · Rang 7",panel))
-- Marcel's live case: hunter in Stormwind, cat level 21, Westfall source on a different map ID.
class,level,pet="HUNTER",22,true
function UnitLevel(w) return w=="pet" and 21 or level end
function UnitCreatureFamily() return "Katze" end
function GetRealZoneText() return "Sturmwind" end
local canvas=new("Frame",UIParent);canvas:SetSize(1000,600)
function hooksecurefunc(obj,k,fn)
 local old=obj[k]
 obj[k]=function(...) old(...);fn(...) end
end
local canvasReady=true
function WorldMapFrame.GetCanvas() if canvasReady then return canvas end end
function WorldMapFrame.GetMapID() return mapID end
function WorldMapFrame.OnMapChanged() end
function WorldMapFrame:SetMapID(id) mapID=id;self:OnMapChanged() end
function C_Map.GetBestMapForUnit() return 1453 end
function C_Map.GetMapInfo(id)
 local maps={[1453]={name="Sturmwind",parentMapID=1415},[1436]={name="Westfall",parentMapID=1415},[1432]={name="Loch Modan",parentMapID=1415}}
 return maps[id]
end
local skipNextMap=false
function OpenWorldMap(id) opened=true;if not skipNextMap then WorldMapFrame:SetMapID(id) end end
C_SpellBook.GetSpellBookItemInfo=function() return {name="Knurren",subName="",spellID=14917} end
f=load({})
click(find("Button","BG",UIParent));panel=find("Frame",nil,UIParent)
assert(find("FontString","Kralle · Rang 3",panel))
assert(find("FontString","Küstenkriecher · Stufe 17–18",panel))
click(find("Button","Tierfähigkeiten",panel))
assert(not find("FontString","Knurren · Rang 3",panel) and find("FontString","Knurren · Rang 4",panel))
click(find("Button","Aktuelle Ränge anzeigen",panel))
assert(find("FontString","Ab Tierstufe 20 · Trainer · Im Tierzauberbuch bestätigt",panel))
click(find("Button","Nur offene Ränge",panel))
click(find("Button","Für dich",panel))
opened,mapID=nil,nil
local delayedMap
C_Timer={After=function(_,fn) delayedMap=fn end}
canvasReady=false
click(find("Button","Fundgebiet zeigen",panel))
assert(opened and mapID==1436, "Westfall mit 1436 muss sich direkt öffnen")
assert(not find("Button",nil,canvas) and delayedMap)
canvasReady=true
function InCombatLockdown() return true end
delayedMap()
assert(not find("Button",nil,canvas),"Markererstellung im Kampf muss warten")
function InCombatLockdown() return false end
f.s.OnEvent(f,"PLAYER_REGEN_ENABLED")
C_Timer=nil

local pin=find("Button",nil,canvas)
assert(pin.isGuideMapMarker and pin.point[4]==320 and math.abs(pin.point[5]+486)<1e-8)
assert(pin.caption.text=="Südwestküste" and pin.icon.texture=="Interface/AddOns/BegleiterGuide/Media/MinimapIcon.tga")
canvas:SetSize(500,400);canvas.s.OnSizeChanged(canvas)
assert(pin.point[4]==160 and math.abs(pin.point[5]+324)<1e-8)
WorldMapFrame:SetMapID(1453);assert(not pin.shown)
WorldMapFrame:SetMapID(1436);assert(pin.shown)
click(find("Button","Für dich",panel));skipNextMap=true
click(find("Button","Trainer finden",panel));skipNextMap=false
assert(mapID==1453 and pin.shown and pin.caption.text=="Karrina Mekenda" and pin.icon.texture=="Interface/AddOns/BegleiterGuide/Media/TrainerIcon.tga")
assert(math.abs(pin.point[4]-337)<1e-8 and math.abs(pin.point[5]+147.2)<1e-8)
assert(pin.registeredClicks[1]=="RightButtonUp" and #pin.registeredClicks==1)
assert(pin.passThroughButtons[1]=="LeftButton")
local tip={lines={}}
function tip:SetOwner(o) self.owner=o end
function tip:IsOwned(o) return self.owner==o end
function tip:SetText(t) self.text=t;self.lines={} end
function tip:AddLine(t) self.lines[#self.lines+1]=t end
function tip:Show() self.shown=true end
function tip:Hide() self.shown=false;self.owner=nil end
GameTooltip=tip
pin.s.OnEnter(pin)
assert(tip.shown and tip.text=="Karrina Mekenda" and tip.lines[2]=="Rechtsklick: Markierung entfernen" and tip.lines[1]=="Sturmwind · 67,4 / 36,8")
pin.s.OnClick(pin,"LeftButton");assert(pin.shown and tip.shown)
pin.s.OnLeave(pin);assert(not tip.shown)
GameTooltip=nil

assert(find("Button","Markierung entfernen",panel))
click(find("Button","×",panel));assert(not panel.shown and pin.shown,"Kartenmarker muss nach Schließen des Guides bleiben")
WorldMapFrame:SetMapID(1436);assert(not pin.shown)
WorldMapFrame:SetMapID(1453);assert(pin.shown,"Kartenmarker muss beim Zurückwechseln wieder erscheinen")
GameTooltip=tip
pin.s.OnEnter(pin);assert(tip.shown)
pin.s.OnClick(pin,"RightButton");assert(not pin.shown and not tip.shown and not panel.shown)
WorldMapFrame:SetMapID(1436);WorldMapFrame:SetMapID(1453);assert(not pin.shown)
GameTooltip=nil
click(find("Button","BG",UIParent))
click(find("Button","Trainer finden",panel));assert(pin.shown)
click(find("Button","×",panel));assert(pin.shown)

click(find("Button","BG",UIParent));click(find("Button","Fundorte",panel))
click(find("Button","Markierung entfernen",panel));assert(not pin.shown)
assert(not find("Button","Markierung entfernen",panel))
WorldMapFrame:SetMapID(1436);WorldMapFrame:SetMapID(1453);assert(not pin.shown,"Entfernter Marker darf nicht wiederkehren")

-- OpenMap composes Stormwind over an Elwynn host map; structured city info may
-- not be readable at all. The public OpenMap projection must still set a pin.
local vanillaInfo=C_Map.GetMapInfo
C_Map.GetMapInfo=function(id)
 if id==1453 then return nil end
 return vanillaInfo(id)
end
local glided,events,stitched=nil,{},true
OpenMapAPI={
 IsStitched=function() return stitched end,
 WorldFromMap=function(id,x,y)
  if id==1453 then return .1+x/10,.2+y/10 end
 end,
 MapFromWorld=function(id,u,v)
  if id==1429 then return u*2,v*2 end
  if id==1415 then return u,v end
 end,
 ArtTopLevel=function()return 200 end,
 ShowWorld=function(u,v) glided={u,v};return true end,
 RegisterCallback=function(owner,event,callback)
  assert(type(owner)=="table");events[event]=callback
 end,
}
click(find("Button","Für dich",panel))
mapID=1429;skipNextMap=true
click(find("Button","Trainer finden",panel));skipNextMap=false
assert(mapID==1429 and pin.shown and glided)
assert(math.abs(glided[1]-.1674)<1e-8 and math.abs(glided[2]-.2368)<1e-8)
assert(math.abs(pin.point[4]-167.4)<1e-8 and math.abs(pin.point[5]+189.44)<1e-8)
click(find("Button","×",panel));assert(not panel.shown and pin.shown)
mapID=1415;events.OpenMap_ViewChanged();assert(pin.shown and math.abs(pin.point[4]-83.7)<1e-8)
pin.s.OnClick(pin,"RightButton")
assert(not pin.shown)
events.OpenMap_ViewChanged();assert(not pin.shown)
click(find("Button","BG",UIParent));click(find("Button","Trainer finden",panel));assert(pin.shown)
mapID=1415;events.OpenMap_ViewChanged();assert(pin.shown)
click(find("Button","×",panel))

click(find("Button","Vorschau testen",opts))
click(find("Button","Fundorte",panel))
assert(not find("Button","Markierung entfernen",panel) and pin.shown,"Vorschau darf echten Marker nicht entfernen")
click(find("Button","×",panel));assert(pin.shown)
click(find("Button","BG",UIParent))

stitched=false;events.OpenMap_StitchedChanged();assert(not pin.shown)
OpenMapAPI=nil;C_Map.GetMapInfo=vanillaInfo
-- The live hunter-with-cat case previously duplicated the same bear and only
-- opened the trainer. The two rows now have independent zone actions.
C_Map.GetMapInfo=function(id)
 if id==1439 then return {name="Dunkelküste",parentMapID=1414} end
 return vanillaInfo(id)
end
click(find("Button","Fundorte",panel))
assert(find("FontString","Robuster Begleiter",panel))
assert(find("FontString","Black Bear Patriarch · Stufe 16–17 · Loch Modan",panel))
assert(find("FontString","Alternative",panel))
assert(find("FontString","Ghost Saber · Stufe 19–20 · Besonderer Spawn · Dunkelküste",panel))
local locationMaps={}
for _,w in ipairs(frames) do
 if w.text=="Karte" and w.shown and w.parent==panel then locationMaps[#locationMaps+1]=w end
end
assert(#locationMaps==3 and not find("Button","Gebietskarte öffnen",panel))
click(locationMaps[1]);assert(mapID==1432 and pin.shown)
assert(pin.caption.text=="Black Bear Patriarch" and math.abs(pin.point[4]-353)<1e-8 and math.abs(pin.point[5]+148)<1e-8)
assert(find("FontString","Suchgebiet: Black Bear Patriarch · 70,6 / 37,0",panel))
GameTooltip=tip
pin.s.OnEnter(pin)
assert(tip.shown and tip.lines[1]=="Loch Modan · 70,6 / 37,0" and tip.lines[2]=="Ungefähres Suchgebiet, kein Live-Spawnpunkt.")
pin.s.OnClick(pin,"RightButton");assert(not pin.shown and not tip.shown and mapID==1432)
assert(not find("Button","Markierung entfernen",panel))
click(locationMaps[1]);assert(pin.shown)
pin.s.OnEnter(pin);assert(tip.shown)

click(locationMaps[2]);assert(mapID==1439 and pin.shown and not tip.shown)
GameTooltip=nil
assert(pin.caption.text=="Ghost Saber · Katzenfigurinen" and math.abs(pin.point[4]-306)<1e-8 and math.abs(pin.point[5]+86.4)<1e-8)
assert(find("FontString","Suchgebiet: Ghost Saber · Katzenfigurinen · 61,2 / 21,6",panel))
pin.s.OnClick(pin,"RightButton");assert(not pin.shown and not find("Button","Markierung entfernen",panel))

C_Timer={After=function(_,fn) delayedMap=fn end}
click(locationMaps[3]);assert(mapID==1453 and pin.shown)
click(find("Button","Vorschau testen",opts))
click(find("Button","Fundorte",panel))
delayedMap()
assert(find("FontString","Vorschaudaten · Kartenaktion ist im Beispiel deaktiviert.",panel))
pin.s.OnClick(pin,"RightButton");assert(not pin.shown)
delayedMap();assert(not pin.shown)
click(find("Button","×",panel));click(find("Button","BG",UIParent))
click(find("Button","Fundorte",panel));click(locationMaps[3]);assert(pin.shown)
C_Timer=nil

assert(find("FontString","Tiertrainer",panel) and find("FontString","Kartenmarker: Karrina Mekenda · 67,4 / 36,8",panel))
function InCombatLockdown() return true end
click(locationMaps[2]);assert(mapID==1453)
function InCombatLockdown() return false end
print("Fundorte: eigene Kartenknöpfe, Marker bleibt beim Schließen, Kartenwechsel, Vorschau, Entfernen, Kampfsperre: OK")


click(find("Button","Für dich",panel))
click(find("Button","Gelernt markieren",panel))
assert(BegleiterGuideDB.manual.claw==3,"Kralle muss auf der Übersicht manuell markierbar sein")
click(find("Button","Tierfähigkeiten",panel))
assert(find("FontString","Ab Tierstufe 16 · Lerntier · Von dir als gelernt markiert",panel))
click(find("Button","Aktuelle Ränge anzeigen",panel))

-- Once the pet actually knows the rank, the pet spell ID wins over empty rank text.
C_SpellBook.GetSpellBookItemInfo=function() return {name="Kralle",subName="",spellID=16829} end
assert(f.events.SPELL_TEXT_UPDATE)
f.s.OnEvent(f,"SPELL_TEXT_UPDATE")
assert(find("FontString","Ab Tierstufe 16 · Lerntier · Tier hat Rang · Jäger-Lernstand notiert",panel))

-- Check exact Bite rank with no rank string and no slot ID.
C_SpellBook.GetSpellBookItemInfo=function() return {name="Beißen",subName=""} end
C_SpellBook.GetSpellBookItemType=function() return 1,42,17256 end
f.s.OnEvent(f,"SPELLS_CHANGED")
assert(find("FontString","Ab Tierstufe 16 · Lerntier · Tier hat Rang · Jäger-Lernstand offen",panel))
C_SpellBook.GetSpellBookItemType=nil
C_SpellBook.IsSpellInSpellBook=function(id,bank,overrides)
 assert(bank==1 and overrides==false);return id==17256
end
f.s.OnEvent(f,"SPELLS_CHANGED")
assert(find("FontString","Ab Tierstufe 16 · Lerntier · Tier hat Rang · Jäger-Lernstand offen",panel))
C_SpellBook.IsSpellInSpellBook=nil
local locations={}
for _,w in ipairs(frames) do if w.text=="Karte" and w.shown and w.parent==panel then locations[#locations+1]=w end end
assert(#locations==5)
-- Read no ability as confirmed when client supplies no data.
C_SpellBook.GetSpellBookItemInfo=function() return nil end
BegleiterGuideDB.manual.claw=nil;f.s.OnEvent(f,"SPELLS_CHANGED")
assert(find("FontString","Ab Tierstufe 16 · Lerntier · Tierzauberbuch nicht auslesbar",panel))
print("Weltkartenmarker: Zonenwechsel, falsche Ausgangskarte, Canvas-Größe; Beißen-ID und fehlende Daten: OK")

-- A different client map layout: search public map children, then open a regular map on failure.
function C_Map.GetMapInfo(id)
 if id==1453 then return {name="Sturmwind",parentMapID=1415} end
 if id==52 then return {name="Falsches Gebiet"} end
end
function C_Map.GetMapChildrenInfo(root,_,desc)
 assert(desc==true)
 return root==1415 and {{name="Westfall",mapID=2500}} or {}
end
C_SpellBook.GetSpellBookItemInfo=function() return {name="Knurren",spellID=14917} end
BegleiterGuideDB.manual.claw=nil
click(find("Button","Für dich",panel));opened,mapID=nil,nil
click(find("Button","Fundgebiet zeigen",panel))
assert(opened and mapID==2500)
C_Map.GetMapChildrenInfo=nil
click(find("Button","Für dich",panel));opened,mapID=nil,nil
click(find("Button","Fundgebiet zeigen",panel))
assert(opened and mapID==nil)
assert(find("FontString","Karte geöffnet. Fundgebiet: Westfall (keine direkte Zuordnung).",panel))

-- End-to-end resize from the actual bottom-right grip; title size is independent.
UIParent:SetSize(1920,1080)
UIParent:SetScale(.8)
local cx,cy=1000,400
function GetCursorPosition() return cx,cy end
class="HUNTER";level=22;pet=true
local f=load({locked=true,text=125})
local menu=opts
local stored=BegleiterGuideDB

click(find("Button","Guide öffnen",menu))
local frame=find("Frame",nil,UIParent)
local grip
for _,w in ipairs(frames) do if w.isCornerResize and w.parent==frame then grip=w end end
assert(grip and grip.point[1]=="BOTTOMRIGHT" and not frame.movable)
frame.left=400;frame.top=850
local title=find("FontString","Begleiter-Guide",frame)
assert(title)
local sizeBefore=title.fontSize * frame.scale
grip.s.OnDragStart()
assert(grip.s.OnUpdate)
cx=cx+790*.25*.8;cy=cy-510*.25*.8
grip.s.OnUpdate()
assert(stored.window==125 and frame.scale==1.25)
assert(stored.text==125 and math.abs(title.fontSize*frame.scale-sizeBefore)<1e-8)
assert(math.abs(frame.point[2].point[4]-(400+790*1.25/2))<1e-8)
assert(math.abs(frame.point[2].point[5]-(850-510*1.25/2))<1e-8)
assert(find("FontString","125 %",menu))
cx=cx+1000;cy=cy-1000;grip.s.OnUpdate()
assert(stored.window==140)
cx=cx-2000;cy=cy+2000;grip.s.OnUpdate()
assert(stored.window==85)
grip.s.OnDragStop()
assert(not grip.s.OnUpdate)
grip.s.OnDragStart()
frame:Hide()
assert(not grip.s.OnUpdate)
print("Griff: Skalierung, fester Ausgangspunkt, Grenzen und Abbruch: OK")

-- The independent launcher is anchored to Minimap, but parented outside the collector's scan roots.
class="HUNTER";level=22;pet=true;load({})
local stored=BegleiterGuideDB

Minimap.x,Minimap.y=100,100
local btn=find("Button","BG",UIParent)
assert(btn and btn.name=="BegleiterGuideLauncher" and btn.width==28 and btn.height==28 and btn.texture)
assert(not btn.name:match("^Minimap") and not btn.name:match("^OneForAll"))
local guide
for _,f in ipairs(frames) do if f.parent==UIParent and f.template=="BackdropTemplate" then guide=f end end
assert(guide and not guide.shown)
local sx,sy
function GetCursorPosition() return sx,sy end
function GetMinimapShape() return "SQUARE" end
local factor=Minimap:GetEffectiveScale()
sx,sy=150*factor,150*factor
btn.s.OnMouseDown(btn)
btn.s.OnDragStart(btn)
assert(btn.s.OnUpdate)
btn.s.OnUpdate(btn)
assert(math.abs(stored.minimapAngle-math.pi/4)<1e-8)
assert(math.abs(btn.point[4]-84)<1e-8 and math.abs(btn.point[5]-84)<1e-8)
btn.s.OnDragStop(btn)
btn.s.OnClick(btn)
assert(not guide.shown and not btn.s.OnUpdate)
btn.s.OnMouseDown(btn);btn.s.OnClick(btn)
assert(guide.shown)
btn.s.OnMouseDown(btn);btn.s.OnClick(btn)
load(stored)
btn=find("Button","BG",UIParent)
assert(math.abs(btn.point[4]-84)<1e-8 and math.abs(btn.point[5]-84)<1e-8)
-- Simulate the collector moving the actual button into its bar.
local bar=new("Frame",UIParent)
btn:SetParent(bar)
btn:SetPoint("LEFT",bar,"LEFT",10,0)
btn.s.OnDragStart(btn)
assert(not btn.s.OnUpdate)
Minimap.s.OnSizeChanged(Minimap)
assert(btn:GetParent()==bar and btn.point[2]==bar)
guide=nil
for _,f in ipairs(frames) do if f.parent==UIParent and f.template=="BackdropTemplate" then guide=f end end
btn.s.OnMouseDown(btn);btn.s.OnClick(btn)
assert(guide and guide.shown)
print("Benannter Minimap-Knopf, Ziehen, Speichern und Sammler-Übergabe: OK")

print("Login, Minimap, Lernstatus, Karten-ID-Fallback, Skalierung und Vorschau: OK")

local registered, state
local lib = {
 Register=function(_, name, data, config)
  assert(name=="BegleiterGuideLauncher" and data.type=="launcher" and data.icon=="Interface/AddOns/BegleiterGuide/Media/MinimapIcon.tga")
  registered=CreateFrame("Button","LibDBIcon10_"..name,Minimap)
  state=config
  registered:SetShown(not state.hide)
  registered:SetScript("OnClick",data.OnClick)
 end,
 GetMinimapButton=function() return registered end,
}
LibStub={GetLibrary=function(_, name, silent)
 assert(silent)
 if name=="LibDBIcon-1.0" then return lib end
 if name=="LibDataBroker-1.1" then return {NewDataObject=function(_, _, data) return data end} end
end}
class="WARRIOR";load({});assert(not registered)
class="HUNTER";load({minimapAngle=math.pi/2,minimapCollector=true, minimap=false})
assert(registered.name=="LibDBIcon10_BegleiterGuideLauncher" and not registered.shown)
assert(state.hide and math.abs(state.minimapPos-90)<1e-8)
local check, guide
for _,w in ipairs(frames) do
 if w.name=="BegleiterGuideLauncher" then assert(not w.shown) end
 if w.kind=="CheckButton" and w.point[3]==-127 then check=w end
 if w.parent==UIParent and w.template=="BackdropTemplate" then guide=w end
end
assert(check and guide and not guide.shown)
local bar=new("Frame",UIParent)
registered:SetParent(bar)
OneForAllMinimapCollectorBar=bar
local strata, level, strataFixed, levelFixed = "LOW", 8, true, true
bar.GetFrameStrata=function() return "MEDIUM" end
bar.GetFrameLevel=function() return 5 end
registered.SetFixedFrameStrata=function(_, fixed) strataFixed=fixed end
registered.SetFixedFrameLevel=function(_, fixed) levelFixed=fixed end
registered.GetFrameLevel=function() return level end
registered.SetFrameLevel=function(_, value) assert(not levelFixed);level=value end
registered.SetFrameStrata=function(_, value) assert(not strataFixed);strata=value end
registered:SetPoint("CENTER",bar,"LEFT",10,0)
check:SetChecked(true);click(check)
assert(registered.shown and not state.hide and registered.point[2]==bar)
assert(strata=="MEDIUM" and level==10)
registered.s.OnClick(registered,"RightButton");assert(not guide.shown)
registered.s.OnClick(registered,"LeftButton");assert(guide.shown)
check:SetChecked(false);click(check);assert(state.hide and not registered.shown)
local savedRegistration=lib.Register
lib.Register=function() error("Register unavailable") end
load({minimapCollector=true,minimap=true});assert(find("Button","BG",UIParent))
lib.Register=savedRegistration
print("LibDBIcon: nur Jäger, Registrierung, Klick, Sammler und eigener Ersatzknopf: OK")

-- With the broker available, the default still creates only an independent visible button.
registered=nil
local events=load({minimap=true})
local separate=find("Button","BG",UIParent)
assert(separate and separate.shown and separate.point[2]==Minimap and not registered)

local useCollector
for _,w in ipairs(frames) do
 if w.kind=="CheckButton" and w.point[3]==-329 then useCollector=w end
end
assert(useCollector)
useCollector:SetChecked(true);click(useCollector)
assert(registered and registered.shown and not separate.shown)
local firstBroker=registered
useCollector:SetChecked(false);click(useCollector)
assert(not firstBroker.shown and separate.shown)
useCollector:SetChecked(true);click(useCollector)
assert(registered==firstBroker and registered.shown and not separate.shown)
LibStub=nil
print("Separater Knopf ist Standard; Menüwechsel ohne doppelte Symbole: OK")

-- Direct player-clicked opening, not automatic teaching or combat actions.
do
 local combat,known=false,true
 class,level,pet="HUNTER",22,true
 InCombatLockdown=function() return combat end
 Enum.SpellBookSpellBank.Player=0
 C_SpellBook.IsSpellKnown=function(spell,bank) return spell==5149 and bank==0 and known end
 local drivers={}
 function widget:SetAttribute(key,value)
  assert(not combat);self.attrs=self.attrs or {};self.attrs[key]=value
 end
 function RegisterStateDriver(w,state,expr)
  assert(not combat and state=="visibility" and expr=="[combat] hide; show")
  drivers[w]=expr;w:Show()
 end
 function UnregisterStateDriver(w,state)
  assert(not combat and state=="visibility");drivers[w]=nil
 end
 local function setCombat(v,events)
  combat=v
  for w in pairs(drivers) do w:SetShown(not v) end
  events.s.OnEvent(events,v and "PLAYER_REGEN_DISABLED" or "PLAYER_REGEN_ENABLED")
 end
 local events=load({})
 local launcher=find("Button","BG",UIParent)
 click(launcher)
 local guide=find("Frame",nil,UIParent)
 local secure
 for _,w in ipairs(frames) do
  if w.template=="SecureActionButtonTemplate" then secure=w end
 end
 assert(secure and secure.parent==UIParent and not secure.shown)
 assert(secure.attrs.type1=="spell" and secure.attrs.spell==5149 and not secure.s.OnClick)
 click(find("Button","Tierfähigkeiten",guide))
 assert(secure.shown and drivers[secure] and secure.point[2]==UIParent)
 assert(find("Button","Tiertraining öffnen",guide).enabled)
 local before=secure.width
 local bigger
 for _,w in ipairs(frames) do if w.parent==opts and w.text=="+" then bigger=w;break end end
 click(bigger);assert(secure.width>before)
 known=false;events.s.OnEvent(events,"SPELLS_CHANGED")
 assert(not secure.shown and not find("Button","Wildtierausbildung zuerst lernen",guide).enabled)
 known=true;pet=false;events.s.OnEvent(events,"UNIT_PET","player")
 assert(not secure.shown and not find("Button","Zuerst Begleiter rufen",guide).enabled)
 pet=true;events.s.OnEvent(events,"UNIT_PET","player");assert(secure.shown)
 setCombat(true,events)
 assert(not secure.shown and not find("Button","Tiertraining (nach dem Kampf)",guide).enabled)
 click(launcher);assert(not guide.shown)
 setCombat(false,events);assert(not secure.shown and not drivers[secure])
 click(launcher);click(find("Button","Tierfähigkeiten",guide));assert(secure.shown)
 click(find("Button","Für dich",guide));assert(not secure.shown)
 click(find("Button","Vorschau testen",opts))
 click(find("Button","Tierfähigkeiten",guide))
 assert(not secure.shown and not find("Button","Tiertraining öffnen (Vorschau)",guide).enabled)
end
print("Wildtierausbildung: sicherer Klick, Tab, Skalierung, Vorschau, Zauber, Tier und Kampf: OK")

-- Design: custom standalone buttons, no Blizzard red template, selected tabs,
-- hover, disabled colors, preserved unchanged actions and UIParent secure button.
do
 class,level,pet="HUNTER",22,true
 local f=load({})
 click(find("Button","BG",UIParent))
 local guide=find("Frame",nil,UIParent)
 local main=find("Button","Für dich",guide)
 local skills=find("Button","Tierfähigkeiten",guide)
 local locations=find("Button","Fundorte",guide)
 assert(main.guideSelected and not skills.guideSelected and not locations.guideSelected)
 assert(main.template==nil and skills.template==nil and main.guideStyle and main.guideFill~=skills.guideFill)
 assert(main.guideLabel.color[1]>skills.guideLabel.color[1])
 local title=find("FontString","Begleiter-Guide",guide)
 assert(title.fontFile:find("GuideSans%-Bold.ttf") and title.fontSize>0)
 local idle=skills.guideFill;skills.s.OnEnter(skills);assert(skills.guideFill~=idle)
 skills.s.OnLeave(skills);assert(skills.guideFill==idle)
 click(skills);assert(skills.guideSelected and not main.guideSelected)
 local skillBtn=find("Button","Tiertraining öffnen",guide);assert(skillBtn and skillBtn.guideStyle)
 click(locations);assert(locations.guideSelected and not skills.guideSelected)
 click(main);assert(find("FontString","DEINE NÄCHSTEN LERNSCHRITTE",guide))
 click(find("Button","×",guide));assert(not guide.shown)
end
print("Design: eigene Farben, Schrift, aktive Tabs, Hover, Bedienelemente und Schließen: OK")

assert(separate and separate.texture=="Interface/AddOns/BegleiterGuide/Media/MinimapIcon.tga")
print("Eigenes Minimap-Icon in Standalone und OneForAll: OK")

-- Actual game API read-only integration. Positive known ranks only, real
-- remaining points, no expense inference after switching pets or spell ranks.
do
 class,level,pet="HUNTER",22,true
 local petLevel,petName=21,"Gringer"
 function UnitLevel(w) return w=="pet" and petLevel or level end
 function UnitName() return petName end
 function UnitCreatureFamily() return "Katze" end
 InCombatLockdown=function()return false end
 C_SpellBook.HasPetSpells=function()return 1 end
 C_SpellBook.GetSpellBookItemInfo=function()return {name="Knurren",subName="Rang 3",spellID=14917} end
 local total,used=30,25
 C_PetInfo={GetPetTrainingPoints=function()return total,used end}
 local trainerType,visible=1,true
 Enum.TrainerType={Pet=2,Class=1}
 C_Trainer={GetTrainerType=function()return trainerType end}
 ClassTrainerFrame={IsShown=function()return visible end}
 local entries={{"Kralle","available",nil,16,"Rang 3",12},{"Knurren","used",nil,20,"Rang 3",0},
  {"Beißen","unavailable",nil,24,"Rang 4",20},{"Große Ausdauer","available",nil,18,"Rang 3",3},
  {"Natürliche Rüstung","available",nil,18,"",5}}
 function GetNumTrainerServices()return #entries end
 function GetTrainerServiceInfo(i)local r=entries[i];return r[1],r[2],r[3],r[4],r[5] end
 function GetTrainerServiceCost(i)return entries[i][6] end
 -- Any attempt to change Blizzard's filters or buy training must fail tests.
 function SetTrainerServiceTypeFilter()error("Never mutate the trainer's filters") end
 function BuyTrainerService()error("Never train pets automatically") end
 C_Timer=nil
 local events=load({})
 local launcher=find("Button","BG",UIParent)
 click(launcher)
 local guide=find("Frame",nil,UIParent)
 assert(find("FontString","Ausbildungspunkte: 5 frei",guide))
 assert(find("FontString","Ab Tierstufe 24: Kralle Rang 4 · Lerntier ab Jägerstufe 25 · +3 weitere",guide))
 -- Wrong NPC type must never be treated as Beast Training.
 events.s.OnEvent(events,"TRAINER_SHOW")
 assert(next(BegleiterGuideDB.hunterRanks)==nil)
 trainerType=2
 events.s.OnEvent(events,"TRAINER_SHOW")
 assert(BegleiterGuideDB.hunterRanks.claw[3] and BegleiterGuideDB.hunterRanks.growl[3] and BegleiterGuideDB.hunterRanks.bite[4])
 assert(not BegleiterGuideDB.hunterRanks.bite[3] and not BegleiterGuideDB.hunterRanks.armor)
 assert(find("FontString","Jäger kennt Rang · 7 Punkte fehlen",guide))
 assert(find("FontString","Dein Jäger kennt diesen Rang.",guide))
 local open=find("Button","Zum Tiertraining",guide);click(open)
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · 7 Punkte fehlen",guide))
 assert(find("FontString","Ab Tierstufe 18 · Trainer · Jetzt trainierbar · 3 Punkte",guide))
 -- Temporary loss of all trainer rows must discard the prior quoted price.
 local savedRows=entries;entries={}
 events.s.OnEvent(events,"TRAINER_UPDATE")
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · Tiertraining prüfen",guide))
 entries=savedRows;events.s.OnEvent(events,"TRAINER_UPDATE")
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · 7 Punkte fehlen",guide))
 -- Hidden rows retain positive exact rank knowledge but no rank guessing.
 entries={{"Knurren","used",nil,20,"Rang 3",0}}
 events.s.OnEvent(events,"TRAINER_UPDATE")
 assert(BegleiterGuideDB.hunterRanks.claw[3])
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · Tiertraining prüfen",guide))
 visible=false;events.s.OnEvent(events,"TRAINER_CLOSED")
 used=30;events.s.OnEvent(events,"UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","Ausbildungspunkte: 0 frei",guide))
 total=30.5;events.s.OnEvent(events,"UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","Ausbildungspunkte nicht lesbar",guide))
 total=nil;events.s.OnEvent(events,"UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","Ausbildungspunkte nicht lesbar",guide))
 total=40;used=20;entries={{"Kralle","available",nil,16,"Rang 3",12}}
 visible=true;events.s.OnEvent(events,"TRAINER_SHOW")
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jetzt trainierbar · 12 Punkte",guide))
 -- A readable cost does not make an unavailable service trainable.
 entries={{"Kralle","unavailable",nil,16,"Rang 3",12}}
 events.s.OnEvent(events,"TRAINER_UPDATE")
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · Voraussetzungen prüfen",guide))
 entries={{"Kralle","available",nil,16,"Rang 3",12}}
 events.s.OnEvent(events,"TRAINER_UPDATE")
 visible=false;events.s.OnEvent(events,"TRAINER_CLOSED");petName="Neuer Begleiter"
 events.s.OnEvent(events,"UNIT_PET","player")
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Jäger kennt Rang · Tiertraining prüfen",guide))
 ERR_LEARN_SPELL_S="Ihr habt einen neuen Zauber erlernt: %s."
 events.s.OnEvent(events,"CHAT_MSG_SYSTEM","Ihr habt einen neuen Zauber erlernt: Beißen (Rang 3).")
 assert(BegleiterGuideDB.hunterRanks.bite[3])
 -- Learned status changes without reopening the guide; active spellbook wins.
 C_SpellBook.GetSpellBookItemInfo=function()return {name="Kralle",subName="Rang 3",spellID=16829} end
 events.s.OnEvent(events,"SPELLS_CHANGED")
 assert(not find("FontString","Kralle · Rang 3",guide) and find("FontString","Kralle · Rang 4",guide))
 click(find("Button","Aktuelle Ränge anzeigen",guide))
 assert(find("FontString","Ab Tierstufe 16 · Lerntier · Tier und Jäger kennen Rang",guide))
 local saved=BegleiterGuideDB;events=load(saved)
 assert(BegleiterGuideDB.hunterRanks.claw[3] and BegleiterGuideDB.hunterRanks.bite[3])
 click(find("Button","BG",UIParent));guide=find("Frame",nil,UIParent)
 petLevel=24;events.s.OnEvent(events,"UNIT_LEVEL","pet")
 assert(find("FontString","Ab Tierstufe 30: Knurren Rang 4 · +2 weitere",guide))
end
print("QoL: echte Trainingspunkte, exakte Lernstatus, filter-sicher, Live-Aktualisierung, Tierwechsel, gespeicherte Ränge und nächster Rang: OK")

-- The new action is part of Für dich, no new tab. Actual map interaction
-- reuses the same marker lifecycle, including OpenMap and right-click.
do
 local ammoSub=3
 function UnitLevel(w) return w=="pet" and 21 or 22 end
 function GetInventoryItemID(_,slot) assert(slot==18);return 42 end
 function GetInventorySlotInfo() return 18 end
 C_Item={
  GetItemInfoInstant=function()return 42,"Weapon","Gun","",1,2,ammoSub end,
  GetItemNameByID=function(id)return id==2519 and "Schweres Geschoss" or "Scharfer Pfeil" end,
 }
 function IsInInstance()return false end
 local function vec(x,y)return {GetXY=function()return x,y end}end
 CreateVector2D=vec
 C_Map.GetPlayerMapPosition=function(id,unit)assert(id==1453 and unit=="player");return vec(.32,.41) end
 C_Map.GetBestMapForUnit=function()return 1453 end
 C_Map.GetMapInfo=function(id)if id==1453 then return {name="Sturmwind"} end end
 C_Map.GetWorldPosFromMapPos=function(id,p)if id==1453 then local x,y=p:GetXY();return 0,vec(x*1000,y*1000) end end
 C_Map.GetMapWorldSize=function()return 1000,1000 end
 function GetRealZoneText()return "Sturmwind" end
 function BuyMerchantItem() error("Never buy ammunition automatically") end
 local mapCanvas=new("Frame",UIParent);mapCanvas:SetSize(1000,600)
 local active
 OpenMapAPI=nil;GameTooltip=nil;C_Timer=nil
 WorldMapFrame={GetCanvas=function()return mapCanvas end,GetMapID=function()return active end,OnMapChanged=function()end}
 function WorldMapFrame:SetMapID(id) active=id;self:OnMapChanged() end
 OpenWorldMap=function(id)WorldMapFrame:SetMapID(id)end
 BegleiterGuideVendorDB=nil
 local ev=load({})
 click(find("Button","BG",UIParent))
 local guide=find("Frame",nil,UIParent)
 click(find("Button","Munition kaufen",guide))
 assert(find("FontString","Nächster bekannter Händler · Kugeln",guide))
 assert(not find("Button","Eigene Position vergessen",guide))
 assert(#BegleiterGuideVendorDB==0)
 local visible=true
 MerchantFrame={IsShown=function()return visible end}
 local oldUnitName=UnitName
 function UnitName(unit)if unit=="npc" then return "Testhändler" end return oldUnitName(unit) end
 function UnitGUID(unit)if unit=="npc" then return "Creature-0-1-2-3-999001-00001" end end
 function UnitIsPlayer()return false end
 function GetMerchantNumItems()return 2 end
 function GetMerchantItemID(i)return ({2519,2515})[i] end
 ev.s.OnEvent(ev,"MERCHANT_UPDATE");assert(#BegleiterGuideVendorDB==0)
 ev.s.OnEvent(ev,"MERCHANT_SHOW")
 assert(#BegleiterGuideVendorDB==1)
 ev.s.OnEvent(ev,"MERCHANT_CLOSED");visible=false
 assert(find("FontString","Nächster bekannter Händler · Kugeln",guide))
 assert(find("FontString","Testhändler · Sturmwind",guide))
 assert(find("FontString","Schweres Geschoss · ab Jägerstufe 10 · Selbst erfasst",guide))
 click(find("Button","Karte",guide))
 local pin=find("Button",nil,mapCanvas)
 assert(pin and pin.shown and pin.icon.texture=="Interface/AddOns/BegleiterGuide/Media/AmmoIcon.tga")
 assert(pin.caption.text=="Testhändler")
 click(find("Button","×",guide));assert(pin.shown)
 pin.s.OnClick(pin,"RightButton");assert(not pin.shown)
 click(find("Button","BG",UIParent));click(find("Button","Munition kaufen",guide))
 local callbacks,glide={}
 OpenMapAPI={
  IsStitched=function()return true end,
  WorldFromMap=function(id,x,y)if id==1453 then return .1+x/10,.2+y/10 end end,
  MapFromWorld=function(id,x,y)if id==1415 then return x,y end end,
  ShowWorld=function(x,y)glide={x,y} end,
  RegisterCallback=function(_,event,fn)callbacks[event]=fn end,
  ArtTopLevel=function()return 200 end,
 }
 OpenWorldMap=function()active=1415 end
 click(find("Button","Karte",guide));assert(pin.shown and glide and math.abs(pin.point[4]-132)<1e-8)
 pin.s.OnClick(pin,"RightButton");callbacks.OpenMap_ViewChanged();assert(not pin.shown)
 OpenMapAPI=nil;OpenWorldMap=function(id)WorldMapFrame:SetMapID(id)end
 ammoSub=2;ev.s.OnEvent(ev,"PLAYER_EQUIPMENT_CHANGED")
 assert(find("FontString","Nächster bekannter Händler · Pfeile",guide))
 ammoSub=16;ev.s.OnEvent(ev,"PLAYER_EQUIPMENT_CHANGED")
 assert(find("Button","Pfeile",guide) and find("Button","Kugeln",guide))
 click(find("Button","Kugeln",guide))
 assert(find("FontString","Nächster bekannter Händler · Kugeln",guide))
 C_Map.GetPlayerMapPosition=function()return nil end
 click(find("Button","Neu suchen",guide))
 assert(find("FontString","Position nicht lesbar. Suche außerhalb der Instanz versuchen.",guide))
 assert(not find("Button","Karte",guide))
 C_Map.GetPlayerMapPosition=function()return vec(.32,.41) end
 click(find("Button","Neu suchen",guide));click(find("Button","Karte",guide))
 click(find("Button","Eigene Position vergessen",guide));assert(#BegleiterGuideVendorDB==0 and not pin.shown)
 visible=true;ev.s.OnEvent(ev,"MERCHANT_SHOW");ev.s.OnEvent(ev,"MERCHANT_CLOSED")
 assert(#BegleiterGuideVendorDB==1)
 local observations=BegleiterGuideVendorDB
 ev=load({});assert(#BegleiterGuideVendorDB==1 and BegleiterGuideVendorDB[1].name==observations[1].name)
 click(find("Button","BG",UIParent));guide=find("Frame",nil,UIParent)
 click(find("Button","Vorschau testen",opts))
 assert(not find("Button","Munition kaufen",guide).enabled)
 -- Collection also works when playing a non-hunter and there is no guide
 -- launcher. Only a genuine opened vendor is recorded, not stale callbacks.
 class="WARRIOR";BegleiterGuideVendorDB=nil
 local delayed={}
 C_Timer={After=function(_,fn)delayed[#delayed+1]=fn end}
 visible=false;ev=load({})
 ev.s.OnEvent(ev,"MERCHANT_SHOW");ev.s.OnEvent(ev,"MERCHANT_CLOSED")
 visible=true;for _,fn in ipairs(delayed) do fn() end
 assert(#BegleiterGuideVendorDB==0)
 ev.s.OnEvent(ev,"MERCHANT_SHOW");assert(#BegleiterGuideVendorDB==1)
 ev.s.OnEvent(ev,"MERCHANT_CLOSED")
 assert(not find("Button","BG",UIParent))
 class="HUNTER";C_Timer=nil
 UnitName=oldUnitName;MerchantFrame=nil
end
print("Munition-UI: Händler, Waffenwechsel, manuelle Wahl, Kartenmarker, Entfernen, Positionsverlust, Vorschau: OK")

-- The notification must work with a closed guide, even in combat. No event
-- from tame/swap/manual notes/scan alone triggers it; duplicate chat is quiet.
do
 class="HUNTER"
 local sounds,volume=0,nil
 SOUNDKIT={IG_QUEST_LIST_COMPLETE=878}
 function PlaySound()error("Do not bypass per-alert volume") end
 C_Sound={PlaySoundWithOptions=function(p)assert(p.soundKitID==878 and p.forceNoDuplicates);sounds=sounds+1;volume=p.volumeOverride;return true end}
 function SetCVar()error("Never change global sound settings")end
 ERR_LEARN_SPELL_S="Ihr habt einen neuen Zauber erlernt: %s."
 local events=load({})
 local function event(name,arg)events.s.OnEvent(events,name,arg)end
 local function message(str)event("CHAT_MSG_SYSTEM",str)end
 local function toast()
  for _,w in ipairs(frames) do if w.name=="BegleiterGuideLearnToast" then return w end end
 end
 assert(BegleiterGuideDB.learnAlert and not toast())
 event("UNIT_PET","player");event("SPELLS_CHANGED");event("PLAYER_ENTERING_WORLD")
 assert(not toast() and sounds==0)
 message("Euer Begleiter hat Kralle (Rang 3) erlernt.")
 message("Ihr habt einen neuen Zauber erlernt: Arkaner Schuss (Rang 3).")
 assert(not toast() and sounds==0)
 function InCombatLockdown()return true end
 message("Ihr habt einen neuen Zauber erlernt: Kralle (Rang 3).")
 local popup=toast();assert(popup and popup.shown and popup.parent==UIParent and not popup.mouseEnabled)
 assert(find("FontString","NEUE TIERFÄHIGKEIT GELERNT",popup))
 assert(find("FontString","Kralle · Rang 3",popup))
 assert(sounds==1 and volume==1 and BegleiterGuideDB.hunterRanks.claw[3])
 message("Ihr habt einen neuen Zauber erlernt: Kralle (Rang 3).")
 assert(sounds==1)
 popup.s.OnUpdate(popup,7);assert(not popup.shown and not popup.s.OnUpdate)
 function InCombatLockdown()return false end
 local toggle
 for _,w in ipairs(frames) do
  if w.kind=="CheckButton" and w.parent==learnOpts then toggle=w end
 end
 assert(toggle);toggle:SetChecked(false);toggle.s.OnClick(toggle)
 message("Ihr habt einen neuen Zauber erlernt: Beißen (Rang 3).")
 assert(not popup.shown and sounds==1 and BegleiterGuideDB.hunterRanks.bite[3])
 click(find("Button","Lernmeldung einstellen",opts));assert(openedCategory==2)
 click(find("Button","Lernmeldung testen",learnOpts))
 assert(popup.shown and sounds==2 and find("FontString","TESTMELDUNG · TIERFÄHIGKEIT",popup))
 popup.s.OnUpdate(popup,7)
 toggle:SetChecked(true);toggle.s.OnClick(toggle)
 -- A genuine event is still processed while an unrelated UI preview is open.
 click(find("Button","Vorschau testen",opts))
 message("Ihr habt einen neuen Zauber erlernt: Kralle (Rang 4).")
 assert(popup.shown and sounds==3 and BegleiterGuideDB.hunterRanks.claw[4])
 popup.s.OnUpdate(popup,7);assert(not popup.shown)
 -- The three value controls are independent of normal window/font scaling.
 local function controlAt(text,y)
  for _,w in ipairs(frames) do
   if w.parent==learnOpts and w.text==text and w.point and w.point[3]==-y then return w end
  end
 end
 local db=BegleiterGuideDB
 click(controlAt("−",132));click(controlAt("−",132));assert(db.learnVolume==80)
 click(controlAt("+",174));click(controlAt("+",174));assert(db.learnSize==120 and popup.scale==1.2)
 click(controlAt("+",216));click(controlAt("+",216));assert(db.learnDuration==9)
 assert(db.window==100 and db.text==100)
 click(find("Button","Lernmeldung testen",learnOpts));assert(sounds==4 and volume==.8 and popup.remaining==9)
 popup.s.OnUpdate(popup,7);assert(popup.shown);popup.s.OnUpdate(popup,2);assert(not popup.shown)
 for i=1,8 do click(controlAt("−",132)) end
 assert(db.learnVolume==0 and not controlAt("−",132).enabled)
 click(find("Button","Lernmeldung testen",learnOpts));assert(sounds==4 and popup.shown)
 -- A persistent, draggable test is not a real announcement.
 click(find("Button","Position verschieben",learnOpts));assert(popup.movable and popup.mouseEnabled and not popup.s.OnUpdate)
 popup.s.OnDragStart(popup);assert(popup.moving)
 popup.x,popup.y=1400/1.2,400/1.2
 popup.s.OnDragStop(popup);assert(not popup.moving and math.abs(db.learnX-1400/1920)<1e-8 and math.abs(db.learnY-400/1080)<1e-8)
 click(find("Button","Position speichern",learnOpts));assert(not popup.shown and not popup.movable and not popup.mouseEnabled)
 local x,y=db.learnX,db.learnY
 events=load(db);assert(BegleiterGuideDB.learnVolume==0 and BegleiterGuideDB.learnSize==120 and BegleiterGuideDB.learnDuration==9)
 assert(BegleiterGuideDB.learnX==x and BegleiterGuideDB.learnY==y)
 click(find("Button","Position verschieben",learnOpts));popup=toast();assert(popup.shown and popup.scale==1.2)
 local anchor=popup.point[2];assert(math.abs(anchor.point[4]-1400)<1e-8 and math.abs(anchor.point[5]-400)<1e-8)
 -- Resolution changes clamp the whole notification to the screen.
 UIParent:SetSize(400,200);event("DISPLAY_SIZE_CHANGED")
 assert(popup.scale<1 and anchor.point[4]+440*popup.scale/2<=400+1e-6 and anchor.point[5]-96*popup.scale/2>=-1e-6)
 UIParent:SetSize(1920,1080);event("DISPLAY_SIZE_CHANGED")
 event("PLAYER_REGEN_DISABLED");assert(not popup.shown and not popup.movable and not popup.mouseEnabled)
 click(find("Button","Position verschieben",learnOpts));assert(popup.shown)
 learnOpts:Hide();assert(not popup.shown and not popup.movable and not popup.mouseEnabled)
 learnOpts:Show();click(find("Button","Alles zurücksetzen",learnOpts))
 assert(db.learnVolume==100 and db.learnSize==100 and db.learnDuration==7 and db.learnX==.5 and db.learnY==.86)
 -- Two successive learns each receive their full interval and the test
 -- button cannot erase a genuine notification.
 message("Ihr habt einen neuen Zauber erlernt: Kralle (Rang 5).")
 assert(sounds==5 and find("FontString","Kralle · Rang 5",popup))
 message("Ihr habt einen neuen Zauber erlernt: Beißen (Rang 5).")
 assert(not find("Button","Lernmeldung testen",learnOpts).enabled)
 -- Also exercise the race guard if a stale click arrives.
 local testButton=find("Button","Lernmeldung testen",learnOpts);testButton.s.OnClick(testButton)
 assert(sounds==5 and find("FontString","Kralle · Rang 5",popup) and not popup.mouseEnabled)
 assert(not find("Button","Position verschieben",learnOpts).enabled)
 popup.s.OnUpdate(popup,7)
 assert(popup.shown and sounds==6 and popup.remaining==7 and find("FontString","Beißen · Rang 5",popup))
 popup.s.OnUpdate(popup,7);assert(not popup.shown and find("Button","Position verschieben",learnOpts).enabled)
 -- Non-hunters don't receive the configuration link or alert.
 class="WARRIOR";events=load({});event("CHAT_MSG_SYSTEM","Ihr habt einen neuen Zauber erlernt: Kralle (Rang 3).")
 assert(not toast() and sounds==6 and not find("Button","Lernmeldung einstellen",opts))
end
print("Lernmeldung: Kampf, Ton, Einstellungen, gespeicherte Position, Vorschau, Warteschlange, Deaktivierung und Duplikate: OK")

-- The optional points HUD reads only the real active pet and is independent
-- from the guide, even in combat or while a fictional guide preview is open.
do
 class,pet,level="HUNTER",true,22
 local total,used=60,5
 C_PetInfo={GetPetTrainingPoints=function()return total,used end}
 InCombatLockdown=function()return false end
 local events=load({})
 local function event(name,arg)events.s.OnEvent(events,name,arg)end
 local function hud()
  for _,w in ipairs(frames) do if w.name=="BegleiterGuidePointsHUD" then return w end end
 end
 local function checkbox()
  for _,w in ipairs(frames) do if w.kind=="CheckButton" and w.parent==pointsOpts then return w end end
 end
 assert(not BegleiterGuideDB.pointsHUD and not hud())
 event("UNIT_PET_TRAINING_POINTS");assert(not hud())
 click(find("Button","Punkteanzeige einstellen",opts));assert(openedCategory==3)
 local check=checkbox();assert(check and not check.checked)
 check:SetChecked(true);click(check)
 local h=hud();assert(h and h.shown and h.parent==UIParent and not h.mouseEnabled and not h.s.OnUpdate and h.strata=="BACKGROUND")
 assert(find("FontString","55 freie Ausbildungspunkte",h))
 used=59;event("UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","1 freier Ausbildungspunkt",h))
 used=60;event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 used=61;event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 total=nil;event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 total=65.5;event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 total=65;used=5;event("UNIT_PET_TRAINING_POINTS");assert(h.shown)
 local secretCheck=issecretvalue
 issecretvalue=function(v)return v==65 end
 event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 issecretvalue=secretCheck
 event("UNIT_PET_TRAINING_POINTS");assert(h.shown)
 local api=C_PetInfo.GetPetTrainingPoints
 C_PetInfo.GetPetTrainingPoints=function()error("not available")end
 event("UNIT_PET_TRAINING_POINTS");assert(not h.shown)
 C_PetInfo.GetPetTrainingPoints=api
 event("PLAYER_REGEN_ENABLED");assert(find("FontString","60 freie Ausbildungspunkte",h))
 pet=false;event("UNIT_PET","player");assert(not h.shown)
 local retries={}
 C_Timer={After=function(_,fn)retries[#retries+1]=fn end}
 pet=true;total=nil;used=4;event("UNIT_PET","player");assert(not h.shown and #retries==2)
 total=10;retries[1]();assert(find("FontString","6 freie Ausbildungspunkte",h))
 pet=false;event("UNIT_PET","player");assert(not h.shown)
 retries[2]();assert(not h.shown)
 pet=true;event("UNIT_PET","player");assert(find("FontString","6 freie Ausbildungspunkte",h))
 C_Timer=nil
 total=20;event("UNIT_LEVEL","pet");assert(find("FontString","16 freie Ausbildungspunkte",h))
 click(find("Button","Vorschau testen",opts))
 assert(find("FontString","16 freie Ausbildungspunkte",h))
 click(find("Button","BG",UIParent));assert(h.shown and not h.mouseEnabled)
 InCombatLockdown=function()return true end
 used=19;event("UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","1 freier Ausbildungspunkt",h))
 click(find("Button","Position verschieben",pointsOpts));assert(not h.movable)
 InCombatLockdown=function()return false end
 click(find("Button","Position verschieben",pointsOpts))
 assert(h.shown and h.mouseEnabled and h.movable and h.strata=="TOOLTIP" and find("FontString","Vorschau · 55 freie Punkte",h))
 h.s.OnDragStart(h);assert(h.moving)
 h.x,h.y=1530,180
 h.s.OnDragStop(h);assert(not h.moving)
 local db=BegleiterGuideDB
 assert(math.abs(db.pointsX-1530/1920)<1e-8 and math.abs(db.pointsY-180/1080)<1e-8)
 click(find("Button","+",pointsOpts));assert(db.pointsSize==105 and h.scale==1.05 and db.window==100 and db.text==100)
 click(find("Button","Position speichern",pointsOpts))
 assert(h.shown and not h.mouseEnabled and not h.movable and h.strata=="BACKGROUND" and find("FontString","1 freier Ausbildungspunkt",h))
 local x,y=db.pointsX,db.pointsY
 events=load(db);h=hud()
 assert(h.shown and h.scale==1.05 and math.abs(db.pointsX-x)<1e-8 and math.abs(db.pointsY-y)<1e-8)
 local anchor=h.point[2]
 assert(math.abs(anchor.point[4]-1530)<1e-8 and math.abs(anchor.point[5]-180)<1e-8)
 UIParent:SetSize(150,90);event("DISPLAY_SIZE_CHANGED")
 assert(h.scale<1 and anchor.point[4]+234*h.scale/2<=150+1e-6 and anchor.point[5]-36*h.scale/2>=-1e-6)
 UIParent:SetSize(1920,1080);event("UI_SCALE_CHANGED")
 assert(h.scale==1.05)
 click(find("Button","Position verschieben",pointsOpts))
 InCombatLockdown=function()return true end
 event("PLAYER_REGEN_DISABLED")
 assert(h.shown and not h.mouseEnabled and not h.movable)
 InCombatLockdown=function()return false end
 check=checkbox();check:SetChecked(false);click(check);assert(not h.shown)
 pet=false
 click(find("Button","Position verschieben",pointsOpts))
 assert(h.shown and find("FontString","Vorschau · 55 freie Punkte",h))
 pointsOpts:Hide();assert(not h.shown and not h.mouseEnabled and not h.movable and not db.pointsHUD)
 pointsOpts:Show();click(find("Button","Position zurücksetzen",pointsOpts))
 assert(db.pointsX==.72 and db.pointsY==.30)
 class="WARRIOR";pet=true
 events=load({pointsHUD=true});event("UNIT_PET_TRAINING_POINTS")
 assert(not hud() and not find("Button","Punkteanzeige einstellen",opts))
 class="HUNTER";events=load({pointsHUD=true,pointsX=0/0,pointsY=math.huge,pointsSize="bad"})
 assert(BegleiterGuideDB.pointsX==.72 and BegleiterGuideDB.pointsY==.30 and BegleiterGuideDB.pointsSize==100)
end
print("Punkte-HUD: Opt-in, echte Werte, Null, API-Ausfall, Tierwechsel, Vorschau, Skalierung, Position, Kampf und gespeicherte Einstellungen: OK")

-- Samir's live-reported level 36 hunter with the level 33 pet Carnage.
do
 class,pet,level="HUNTER",true,36
 local family="Raptor"
 function UnitCreatureFamily()return family end
 function UnitLevel(unit)return unit=="pet" and 33 or level end
 function UnitName(unit)return "Carnage" end
 C_SpellBook.HasPetSpells=function()return 0 end
 C_PetInfo={GetPetTrainingPoints=function()return 30,26 end}
 C_Map={GetBestMapForUnit=function()return 1453 end,GetMapInfo=function()return {name="Sturmwind"}end}
 InCombatLockdown=function()return false end
 local events=load({})
 click(find("Button","BG",UIParent))
 local guide=find("Frame",nil,UIParent)
 assert(find("FontString","Carnage · Stufe 33",guide))
 assert(find("FontString","Familie: Raptor · Ein Wechsel ist für neue Ränge nicht nötig.",guide))
 assert(find("FontString","Ausbildungspunkte: 4 frei",guide))
 assert(find("FontString","Begleiter-Guide",guide))
 click(find("Button","Tierfähigkeiten",guide))
 assert(find("FontString","Kralle · Rang 5",guide) and find("FontString","Beißen · Rang 5",guide))
 assert(find("FontString","Knurren · Rang 4",guide))
 family="Fledermaus";events.s.OnEvent(events,"UNIT_PET","player")
 assert(find("FontString","Familie: Fledermaus · Ein Wechsel ist für neue Ränge nicht nötig.",guide))
 assert(not find("FontString","Kralle · Rang 5",guide) and find("FontString","Beißen · Rang 5",guide))
 family="Owl";events.s.OnEvent(events,"UNIT_PET","player")
 assert(find("FontString","Familie: Raubvogel · Ein Wechsel ist für neue Ränge nicht nötig.",guide))
 assert(find("FontString","Kralle · Rang 5",guide) and not find("FontString","Beißen · Rang 5",guide))
 family="Neue Tierfamilie";events.s.OnEvent(events,"UNIT_PET","player")
 assert(find("FontString","Familie: Neue Tierfamilie · Nur allgemeine Fähigkeiten hinterlegt.",guide))
 assert(not find("FontString","Kralle · Rang 5",guide) and not find("FontString","Beißen · Rang 5",guide))
 family=nil;events.s.OnEvent(events,"UNIT_PET","player")
 assert(find("FontString","Tierfamilie nicht erkannt. Es erscheinen nur allgemeine Fähigkeiten.",guide))
end
print("Familien-UI: Carnage, Raptor, Familienwechsel, bekannte Aliase und sichere unbekannte Familien: OK")

-- Samir's second report: both hunter and pet know Claw/Bite 5. All five
-- current skills are confirmed, but each future rank should remain visible.
do
 class,pet,level="HUNTER",true,36
 local petLevel=33
 function UnitLevel(unit)return unit=="pet" and petLevel or level end
 function UnitCreatureFamily()return "Raptor" end
 function UnitName()return "Carnage" end
 local book={{name="Kralle",subName="Rang 5"},{name="Beißen",subName="Rang 5"},{name="Knurren",subName="Rang 4"},{name="Natürliche Rüstung",subName="Rang 5"},{name="Große Ausdauer",subName="Rang 5"}}
 C_SpellBook.HasPetSpells=function()return #book end
 C_SpellBook.GetSpellBookItemInfo=function(i)return book[i] end
 C_PetInfo={GetPetTrainingPoints=function()return 30,26 end}
 InCombatLockdown=function()return false end
 local events=load({hunterRanks={claw={[5]=true,[6]=true},bite={[5]=true}}})
 click(find("Button","BG",UIParent));local guide=find("Frame",nil,UIParent)
 assert(not find("FontString","Kralle · Rang 5",guide) and not find("FontString","Beißen · Rang 5",guide))
 assert(find("FontString","Kralle · Rang 6",guide))
 assert(find("FontString","NÄCHSTER RANG · AB TIERSTUFE 40",guide))
 click(find("Button","Tierfähigkeiten",guide))
 for _,title in ipairs({"Kralle · Rang 6","Beißen · Rang 6","Knurren · Rang 5","Natürliche Rüstung · Rang 6","Große Ausdauer · Rang 6"}) do
  assert(find("FontString",title,guide),title)
 end
 assert(not find("FontString","Kralle · Rang 5",guide) and not find("Button","Jäger gelernt markieren",guide))
 assert(find("FontString","Ab Tierstufe 40 · Lerntier · Jäger kennt Rang · noch nicht trainierbar",guide))
 click(find("Button","Aktuelle Ränge anzeigen",guide))
 assert(find("FontString","Kralle · Rang 5",guide) and find("FontString","Beißen · Rang 5",guide))
 assert(find("FontString","Ab Tierstufe 32 · Lerntier · Tier und Jäger kennen Rang",guide))
 click(find("Button","Nur offene Ränge",guide))
 -- The future rank becomes currently eligible at the correct pet level,
 -- even if the hunter already learned it with a different pet.
 petLevel=40;level=40;events.s.OnEvent(events,"UNIT_LEVEL","pet")
 assert(find("FontString","Kralle · Rang 6",guide))
 assert(find("FontString","Ab Tierstufe 40 · Lerntier · Jäger kennt Rang · Tiertraining prüfen",guide))
 -- A lower rank is actually affordable: the training window confirms both
 -- rank and cost. When more points are available, prefer the highest tier.
 book[1].subName="Rang 3";events.s.OnEvent(events,"SPELLS_CHANGED")
 Enum.TrainerType={Pet=2};C_Trainer={GetTrainerType=function()return 2 end}
 ClassTrainerFrame={IsShown=function()return true end}
 local state="unavailable"
 function GetNumTrainerServices()return 2 end
 function GetTrainerServiceInfo(i)
  if i==1 then return "Kralle","available",nil,24,"Rang 4" end
  return "Kralle",state,nil,40,"Rang 6"
 end
 function GetTrainerServiceCost(i)return i==1 and 4 or 17 end
 events.s.OnEvent(events,"TRAINER_SHOW")
 assert(find("FontString","Kralle · Rang 4",guide))
 assert(find("FontString","Ab Tierstufe 24 · Lerntier · Jetzt trainierbar · 4 Punkte · Rang 6 später",guide))
 C_PetInfo.GetPetTrainingPoints=function()return 50,26 end;state="available"
 events.s.OnEvent(events,"UNIT_PET_TRAINING_POINTS")
 assert(find("FontString","Kralle · Rang 6",guide))
 assert(find("FontString","Ab Tierstufe 40 · Lerntier · Jetzt trainierbar · 17 Punkte",guide))
 -- At cap, once all curated ranks are confirmed, a clean empty state replaces
 -- old recommendations rather than showing disabled or misleading cards.
 petLevel,level=60,60
 for i,r in ipairs({8,8,7,10,10}) do book[i].subName="Rang "..r end
 events.s.OnEvent(events,"UNIT_LEVEL","pet")
 assert(find("FontString","Keine offenen Standardränge",guide))
 click(find("Button","Für dich",guide))
 assert(find("FontString","Keine offenen Ränge",guide))
 assert(not find("Button","Fundgebiet zeigen",guide))
end
print("Gefilterte Lernansicht: Carnage, nächste Ränge, manuelle Historie, Stufenwechsel und vollständiges Tier: OK")

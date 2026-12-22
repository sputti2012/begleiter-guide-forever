local _, A = ...
local TAU=2*math.pi

local function direction(y,x)
    if x>0 then return math.atan(y/x) end
    if x<0 then return math.atan(y/x)+(y>=0 and math.pi or -math.pi) end
    return y>=0 and math.pi/2 or -math.pi/2
end

-- Prefer a real LibDBIcon registration if the libraries are already loaded.
local function createBrokerLauncher(name, title, icon, db, defaultAngle, toggle)
    if not LibStub or not LibStub.GetLibrary then return end
    local broker = LibStub:GetLibrary("LibDataBroker-1.1", true)
    local icons = LibStub:GetLibrary("LibDBIcon-1.0", true)
    if not (broker and broker.NewDataObject and icons and icons.Register and icons.GetMinimapButton) then return end
    local state = db.minimapBroker
    if type(state) ~= "table" then state = {}; db.minimapBroker = state end
    if type(state.minimapPos) ~= "number" or state.minimapPos ~= state.minimapPos
        or math.abs(state.minimapPos) == math.huge then
        local angle = db.minimapAngle
        if type(angle) ~= "number" or angle ~= angle or math.abs(angle) == math.huge then angle = defaultAngle end
        state.minimapPos = math.deg(angle % TAU)
    end
    state.hide = not db.minimap
    local ok, button = pcall(function()
        local object = broker:NewDataObject(name, {
            type = "launcher", label = title, icon = icon,
            OnClick = function(_, mouse) if mouse == "LeftButton" then toggle() end end,
            OnTooltipShow = function(tip) tip:AddLine(title) end,
        })
        if not object then return end
        icons:Register(name, object, state)
        return icons:GetMinimapButton(name)
    end)
    if not ok or not button then return end
    local function raiseInOneForAll(self)
        local bar = self:GetParent()
        if not bar or bar ~= OneForAllMinimapCollectorBar then return end
        if self.SetFixedFrameStrata then self:SetFixedFrameStrata(false) end
        if self.SetFixedFrameLevel then self:SetFixedFrameLevel(false) end
        self:SetFrameStrata(bar:GetFrameStrata())
        self:SetFrameLevel(math.max(self:GetFrameLevel(), bar:GetFrameLevel() + 5))
    end
    button:HookScript("OnShow", raiseInOneForAll)
    raiseInOneForAll(button)
    return button, function(shown)
        state.hide = not shown
        button:SetShown(shown) -- Leave position alone after a collector adopts it.
    end
end

local function createStandaloneLauncher(name, label, title, icon, db, defaultAngle, toggle)
    local map=Minimap
    local parent=UIParent -- Outside the scan roots: Minimap, MinimapBackdrop, MinimapCluster.
    local button=CreateFrame("Button",name,parent)
    button.launcherLabel=label
    button:SetSize(28,28)
    button:SetFrameStrata("HIGH")
    button:SetFrameLevel(parent:GetFrameLevel()+5)
    button:SetClampedToScreen(true)
    button:SetNormalTexture(icon)
    button:SetHighlightTexture("Interface/Buttons/ButtonHilight-Square","ADD")
    button:RegisterForClicks("LeftButtonUp")
    button:RegisterForDrag("LeftButton")
    -- An original bundled icon is readable by itself; keep the initials as a fallback only.
    if not icon then
        local text=button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        text:SetPoint("BOTTOM",button,"BOTTOM",0,1);text:SetText(label)
    end

    if type(db.minimapAngle)~="number" or db.minimapAngle~=db.minimapAngle
       or math.abs(db.minimapAngle)==math.huge then db.minimapAngle=defaultAngle end
    local function onMap() return button:GetParent()==parent end
    local function place()
        if not onMap() then return end -- A collector owns the placement after reparenting.
        local angle=db.minimapAngle%TAU
        local x,y=math.cos(angle),math.sin(angle)
        local square=GetMinimapShape and GetMinimapShape()=="SQUARE"
        local edge=square and math.max(math.abs(x),math.abs(y)) or 1
        local rx,ry=(map:GetWidth() or 0)/2+4,(map:GetHeight() or 0)/2+4
        if rx<=4 or ry<=4 then return end
        local scale=map:GetEffectiveScale()/button:GetEffectiveScale()
        button:ClearAllPoints()
        button:SetPoint("CENTER",map,"CENTER",x*rx*scale/edge,y*ry*scale/edge)
    end
    local function followCursor()
        if not onMap() then button:SetScript("OnUpdate",nil);return end
        if InCombatLockdown and InCombatLockdown() then return end
        local x,y=map:GetCenter()
        local cx,cy=GetCursorPosition()
        local scale=map:GetEffectiveScale()
        if not x or not y or not cx or not cy or not scale or scale<=0 then return end
        local dx,dy=cx/scale-x,cy/scale-y
        if dx*dx+dy*dy<1 then return end
        db.minimapAngle=direction(dy,dx)
        place()
    end
    local suppressClick=false
    button:SetScript("OnMouseDown",function() suppressClick=false end)
    button:SetScript("OnClick",function() if not suppressClick then toggle() end end)
    button:SetScript("OnDragStart",function(self)
        if not onMap() or (InCombatLockdown and InCombatLockdown()) then return end
        suppressClick=true
        if GameTooltip then GameTooltip:Hide() end
        self:SetScript("OnUpdate",followCursor)
    end)
    button:SetScript("OnDragStop",function(self)
        if self:GetScript("OnUpdate") then followCursor() end
        self:SetScript("OnUpdate",nil)
    end)
    button:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
    button:SetScript("OnShow",place)
    button:SetScript("OnEnter",function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText(title)
        if onMap() then GameTooltip:AddLine("Ziehen: Position am Kartenrand ändern",.82,.77,.69) end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    local wanted=false
    local function syncVisibility()
        local mapVisible=not map.IsVisible or map:IsVisible()
        button:SetShown(wanted and mapVisible)
        if wanted and mapVisible then place() end
    end
    map:HookScript("OnSizeChanged",place)
    map:HookScript("OnShow",syncVisibility)
    map:HookScript("OnHide",function() button:Hide() end)
    button:Hide()
    return button,function(shown) wanted=shown;syncVisibility() end
end

function A.createMinimapLauncher(name, label, title, icon, db, defaultAngle, toggle)
    if not Minimap or not UIParent then return end
    local standalone, standaloneVisibility = createStandaloneLauncher(name, label, title, icon, db, defaultAngle, toggle)
    local brokerVisibility, tried
    local function update()
        local wanted = db.minimap == true
        local useCollector = db.minimapCollector == true
        if useCollector and not tried then
            tried=true
            local _, visibility = createBrokerLauncher(name, title, icon, db, defaultAngle, toggle)
            brokerVisibility=visibility
        end
        local useBroker = useCollector and brokerVisibility ~= nil
        if brokerVisibility then brokerVisibility(wanted and useBroker) end
        standaloneVisibility(wanted and not useBroker)
    end
    update()
    return standalone,update
end

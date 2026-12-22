local _, A = ...
local function relativeCursor()
    local x,y=GetCursorPosition()
    local s=UIParent:GetEffectiveScale()
    if not x or not y or not s or s<=0 then return end
    return x/s,y/s
end

-- Map mouse motion onto the window's diagonal (fixed aspect ratio).
function A.installCornerResize(panel, width, height, round, apply, sync)
    local grip=CreateFrame("Frame",nil,panel)
    grip.isCornerResize=true
    grip:SetPoint("BOTTOMRIGHT",panel,"BOTTOMRIGHT",-1,1)
    grip:SetSize(18,18)
    grip:SetFrameLevel(panel:GetFrameLevel()+4)
    grip:EnableMouse(true)
    grip:RegisterForDrag("LeftButton")
    for row=1,3 do
        for col=1,4-row do
            local dot=grip:CreateTexture(nil,"OVERLAY")
            dot:SetSize(2,2)
            dot:SetPoint("BOTTOMRIGHT",grip,"BOTTOMRIGHT",-3-(col-1)*4,3+(row-1)*4)
            dot:SetColorTexture(.83,.68,.48,1)
        end
    end
    local active
    local function step()
        if not active then return end
        local x,y=relativeCursor()
        if not x then return end
        local dx,dy=x-active.x,active.y-y
        if not active.last and math.abs(dx)+math.abs(dy)<2 then return end
        local nextSize=round(100*(active.scale+(dx*width+dy*height)/(width*width+height*height)))
        if nextSize==active.last then return end
        active.last=nextSize
        apply(nextSize,active.left,active.top)
        if sync then sync() end
    end
    local function stop(update)
        if active and update then step() end
        active=nil
        grip:SetScript("OnUpdate",nil)
    end
    grip:SetScript("OnDragStart",function()
        local x,y=relativeCursor()
        local left,top=panel:GetLeft(),panel:GetTop()
        local s=panel:GetEffectiveScale()/UIParent:GetEffectiveScale()
        if not x or not left or not top or s<=0 then return end
        active={x=x,y=y,scale=s,left=left*s-(UIParent:GetLeft() or 0),top=top*s-(UIParent:GetBottom() or 0)}
        grip:SetScript("OnUpdate",step)
    end)
    grip:SetScript("OnDragStop",function() stop(true) end)
    grip:SetScript("OnHide",function() stop(false) end)
    grip:SetScript("OnEnter",function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self,"ANCHOR_LEFT")
            GameTooltip:SetText("Ziehen: Fenstergröße ändern")
            GameTooltip:Show()
        end
    end)
    grip:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    return function() stop(false) end
end

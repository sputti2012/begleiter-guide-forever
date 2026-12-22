local _, A = ...
local unpack=unpack or table.unpack
local T={}
A.theme=T
local root="Interface/AddOns/BegleiterGuide/Media/"
T.regular=root.."GuideSans-Regular.ttf"
T.bold=root.."GuideSans-Bold.ttf"
T.color={
 panel={.090,.078,.066,1}, border={.59,.41,.25,1},
 card={.155,.137,.116,1}, cardBorder={.32,.26,.20,1},
 text={.93,.89,.82,1}, muted={.77,.72,.64,1},
 gold={.96,.79,.53,1}, line={.33,.27,.21,1},
 green={.15,.23,.15,1}, greenBorder={.35,.49,.28,1}, greenText={.72,.84,.59,1},
 brown={.29,.21,.14,1}, brownBorder={.65,.45,.26,1},
 idle={.17,.145,.12,1}, idleBorder={.34,.27,.20,1},
 hover={.36,.26,.17,1}, hoverBorder={.79,.57,.33,1},
 disabled={.13,.12,.105,1}, disabledBorder={.27,.23,.19,1}
}
local C=T.color
local function area(parent,x,y,w,h,layer,sub)
 local tex=parent:CreateTexture(nil,layer or "BACKGROUND",nil,sub or 0)
 tex:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y);tex:SetSize(w,h)
 return tex
end
function T.rule(parent,x,y,w,h,color,sub)
 local tex=area(parent,x,y,w,h,"BACKGROUND",sub or 4)
 tex:SetColorTexture(unpack(color));return tex
end
-- Pixel-size corners are independent of frame dimensions. The small alpha texture
-- is generated for this addon; no Blizzard skin textures are modified.
local function rounded(parent,x,y,w,h,r,sub,color)
 local pieces={}
 local function solid(px,py,pw,ph)
  local t=area(parent,px,py,pw,ph,"BACKGROUND",sub)
  pieces[#pieces+1]={t,false}
 end
 solid(x+r,y,w-2*r,h)
 solid(x,y+r,r,h-2*r)
 solid(x+w-r,y+r,r,h-2*r)
 for _,p in ipairs({
  {x,y,0,.5,0,.5},{x+w-r,y,.5,1,0,.5},
  {x,y+h-r,0,.5,.5,1},{x+w-r,y+h-r,.5,1,.5,1}
 }) do
  local t=area(parent,p[1],p[2],r,r,"BACKGROUND",sub)
  t:SetTexture(root.."Round.tga");t:SetTexCoord(p[3],p[4],p[5],p[6])
  pieces[#pieces+1]={t,true}
 end
 local shape={}
 function shape:Tint(c)
  for _,p in ipairs(pieces) do
   if p[2] then p[1]:SetVertexColor(unpack(c)) else p[1]:SetColorTexture(unpack(c)) end
  end
 end
 function shape:SetShown(v) for _,p in ipairs(pieces) do p[1]:SetShown(v) end end
 shape:Tint(color)
 return shape
end
function T.box(parent,x,y,w,h,r,fill,border,sub)
 sub=sub or 1
 local out=rounded(parent,x,y,w,h,r,sub,border)
 local inside=rounded(parent,x+1,y+1,w-2,h-2,r-1,sub+1,fill)
 local box={}
 function box:SetShown(v) out:SetShown(v);inside:SetShown(v) end
 function box:Tint(f,b) out:Tint(b);inside:Tint(f) end
 return box
end
function T.paw(parent,x,y,size,color)
 local t=area(parent,x,y,size,size,"ARTWORK",0)
 t:SetTexture(root.."Paw.tga");t:SetVertexColor(unpack(color));return t
end
function T.styleButton(b,w,h,idle)
 local box=T.box(b,0,0,w,h,math.min(6,w/4),idle and C.idle or C.brown,idle and C.idleBorder or C.brownBorder,0)
 b.guideStyle=box
 b.guideIdle=idle
 local function draw()
  local f,border=C.brown,C.brownBorder
  if not b:IsEnabled() then f,border=C.disabled,C.disabledBorder
  elseif b.guidePressed then f,border=C.brown,C.hoverBorder
  elseif b.guideHover then f,border=C.hover,C.hoverBorder
  elseif b.guideIdle and not b.guideSelected then f,border=C.idle,C.idleBorder end
  box:Tint(f,border)
  if b.guideLabel then
   local c=(not b:IsEnabled() or (b.guideIdle and not b.guideSelected and not b.guideHover)) and C.muted or C.gold
   b.guideLabel:SetTextColor(unpack(c))
  end
  b.guideFill=f;b.guideBorder=border
 end
 function b:SelectTab(v) self.guideSelected=v;draw() end
 b:HookScript("OnEnter",function(self) self.guideHover=true;draw() end)
 b:HookScript("OnLeave",function(self) self.guideHover=false;self.guidePressed=false;draw() end)
 b:HookScript("OnMouseDown",function(self) self.guidePressed=true;draw() end)
 b:HookScript("OnMouseUp",function(self) self.guidePressed=false;draw() end)
 b:HookScript("OnEnable",draw);b:HookScript("OnDisable",draw)
 draw()
end

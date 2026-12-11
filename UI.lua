local _, N = ...
local U={}; N.U=U
local gold={0.90,0.73,0.44}; local muted={0.74,0.70,0.63}
local function text(parent,size)
  local f=parent:CreateFontString(nil,"OVERLAY",size or "GameFontHighlight"); f:SetJustifyH("LEFT"); return f
end
local function solid(frame,r,g,b,a)
  local t=frame:CreateTexture(nil,"BACKGROUND"); t:SetAllPoints(); t:SetColorTexture(r,g,b,a or 1); return t
end
local f=CreateFrame("Frame",nil,UIParent,"BackdropTemplate"); f:SetSize(660,530); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing); f:Hide()
f:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=16,insets={left=5,right=5,top=5,bottom=5}}); f:SetBackdropColor(.085,.073,.055,.98); f:SetBackdropBorderColor(.65,.47,.23,1)
local title=text(f,"GameFontNormalLarge"); title:SetPoint("TOPLEFT",20,-17); title:SetTextColor(unpack(gold)); title:SetText(N.title)
local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-4,-4)
local sub=text(f,"GameFontHighlightSmall"); sub:SetPoint("TOPLEFT",20,-45); sub:SetTextColor(unpack(muted)); sub:SetText(N.tagline or "MasterRed")
local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",18,-112); scroll:SetPoint("BOTTOMRIGHT",-37,57)
local content=CreateFrame("Frame",nil,scroll); content:SetSize(600,1); scroll:SetScrollChild(content)
local rows, tabs, buttons, tiles={}, {}, {}, {}; local y=0
function U.clear()
  y=0; content:SetHeight(1); for _,r in ipairs(rows) do r:Hide() end; for _,r in ipairs(tiles) do r:Hide() end; for _,b in ipairs(buttons) do b:Hide() end; U.used=0; U.bused=0; scroll:SetVerticalScroll(0)
end
function U.line(head,body,tint)
  U.used=U.used+1; local r=rows[U.used]
  if not r then
    r=CreateFrame("Frame",nil,content); r:SetWidth(600); solid(r,.16,.135,.10,.85)
    r.head=text(r,"GameFontNormalLarge"); r.head:SetPoint("TOPLEFT",12,-9); r.head:SetWidth(576)
    r.body=text(r,"GameFontHighlight"); r.body:SetPoint("TOPLEFT",r.head,"BOTTOMLEFT",0,-5); r.body:SetWidth(576); r.body:SetWordWrap(true); rows[U.used]=r
  end
  r:ClearAllPoints(); r:SetPoint("TOPLEFT",0,-y); r.head:SetText(head); r.head:SetTextColor(unpack(tint or gold)); r.body:SetText(body or ""); r.body:SetTextColor(.86,.83,.77); r:Show()
  local h=math.max(52,32+(r.head:GetStringHeight() or 16)+(r.body:GetStringHeight() or 14)); r:SetHeight(h); y=y+h+6; content:SetHeight(math.max(y,1))
end
local function newTile()
  local r=CreateFrame("Frame",nil,content,"BackdropTemplate"); r:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=12,insets={left=4,right=4,top=4,bottom=4}}); r:SetBackdropColor(.15,.12,.09,1); r:SetBackdropBorderColor(.6,.45,.24,1)
  r.icon=r:CreateTexture(nil,"ARTWORK"); r.icon:SetSize(34,34); r.icon:SetPoint("TOPLEFT",12,-12)
  r.head=text(r,"GameFontNormalLarge"); r.head:SetPoint("TOPLEFT",r.icon,"TOPRIGHT",8,0); r.head:SetJustifyH("LEFT"); r.head:SetWordWrap(true)
  r.name=text(r,"GameFontHighlight"); r.name:SetPoint("TOPLEFT",r.head,"BOTTOMLEFT",0,-4)
  r.body=text(r,"GameFontHighlightSmall"); r.body:SetPoint("TOPLEFT",12,-60); r.body:SetWordWrap(true)
  return r
end
function U.tiles(cards)
  local start=y; local offset=0; local rowHeight=0; local first=true
  for i,a in ipairs(cards) do
    local hero=i==1; local w=hero and 600 or 297; local r=tiles[i] or newTile(); tiles[i]=r
    local col=hero and 0 or (i-2)%2
    if not hero and col==0 and not first then offset=offset+rowHeight+6; rowHeight=0 end
    if i==2 then first=false end
    r:ClearAllPoints(); r:SetPoint("TOPLEFT",col*303,-(start+offset)); r:SetWidth(w); r.head:SetWidth(w-70); r.name:SetWidth(w-70); r.body:SetWidth(w-24); r.icon:SetTexture(a.icon or "Interface/Icons/INV_Misc_Coin_01"); r.head:SetText(a.title); r.head:SetTextColor(unpack(a.color or gold)); r.name:SetText(a.name or ""); r.name:SetTextColor(unpack(a.nameColor or {.90,.85,.77})); r.body:ClearAllPoints(); r.body:SetPoint("TOPLEFT",12,-math.max(60,24+(r.head:GetStringHeight() or 16)+(r.name:GetStringHeight() or 14))); r.body:SetText(a.body or ""); r.body:SetTextColor(.83,.80,.74); r:Show()
    local h=math.max(hero and 100 or 116, math.max(60,24+(r.head:GetStringHeight() or 16)+(r.name:GetStringHeight() or 14))+(r.body:GetStringHeight() or 14)+16); r:SetHeight(h)
    if hero then offset=offset+h+6 else rowHeight=math.max(rowHeight,h) end
  end
  y=start+offset+rowHeight+6; content:SetHeight(math.max(y,1))
end
function U.action(label,fn)
  U.bused=U.bused+1; local i=U.bused; local b=buttons[i]
  if not b then b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(145,28); buttons[i]=b end
  b:ClearAllPoints(); b:SetPoint("BOTTOMLEFT",18+(i-1)*154,17); b:SetText(label); b:SetScript("OnClick",fn); b:Show()
end
function U.select(page) U.page=page; U.refresh() end
function U.setup(pages,render)
  U.page=pages[1]; U.render=render
  for i,p in ipairs(pages) do
    local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(122,27); b:SetPoint("TOPLEFT",18+(i-1)*125,-73); b:SetText(p); b:SetScript("OnClick",function() U.select(p) end); tabs[i]=b
  end
end
function U.refresh() if not f:IsShown() then return end; U.clear(); if U.render then U.render(U.page) end end
function U.show(page) if page then U.page=page end; f:Show(); U.refresh() end
function U.toggle() if f:IsShown() then f:Hide() else U.show() end end

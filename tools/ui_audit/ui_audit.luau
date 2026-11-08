--!nocheck
-- Midnight Food Court UI consistency audit (QA tool, not shipped in the game).
--
-- Run in Studio Play on the Client datamodel (Studio MCP execute_luau, or paste the
-- whole file into the client command bar). It returns one JSON string (as a ModuleScript
-- it returns the audit function instead, see the end of the file):
--   { platform = {...}, issues = {...}, elements = {...} }
-- or, with run("compact") / require(QA_UiAudit)("compact"), a short header + TSV form.
-- Save each run (desktop, phone emulator) as JSON and compare them with
--   python tools/ui_audit/compare_ui_audit.py desktop.json phone.json
-- See docs/TESTING.md "UI consistency audit" for the workflow.
--
-- Rules checked on the current screen (only what is actually visible right now):
--   offscreen      visible element extends past the physical screen
--   safe-area      active button outside the device safe area (notch / home indicator)
--   text-clipped   TextFits=false on non-scaled text (truncated or overflowing)
--   text-small     rendered text below 11 px (desktop) or 12 px (touch)
--   touch-target   active button below 44 px (touch) or 24 px (desktop) on its short side
--   font           UI text not in the Builder Sans family (purchased themes excepted)
--   button-role    button fill outside the documented roles (primary/secondary/warning/...)
--   overlap        two visible top-level HUD cards intersect by more than 4 px both ways
--   touch-zone     an active HUD button sits inside the jump button / thumbstick zone
local function run(format)
local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local Http=game:GetService("HttpService")
local player=Players.LocalPlayer
local gui=player:WaitForChild("PlayerGui")
local cam=workspace.CurrentCamera
local viewport=cam.ViewportSize
local inset=GuiService:GetGuiInset()
local touch=UIS.TouchEnabled
local function rgb(c) return string.format("%d,%d,%d",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5)) end

-- Documented button fills (MidnightManagement BUTTON_ROLE, HUD/Gameplay/StyleShop palettes).
local ROLE_COLORS={
 ["102,232,196"]="primary",["58,62,96"]="secondary",["36,40,68"]="panel",["0,0,0"]="backdrop",["255,203,92"]="gold",
 ["50,54,82"]="disabled",["70,74,104"]="disabled",["155,119,229"]="premium",["190,166,249"]="premium",
 -- navigation tabs (Kitchen/SHOP rails): idle, selected, SHOP and GET GEMS accents
 ["38,92,96"]="tab",["104,76,30"]="tab",["77,51,121"]="tab",
 ["255,110,130"]="danger",["22,24,44"]="bg",
}
-- MidnightManagement marks warning buttons with a gold "RoleEdge" outline on a panel fill.
local function roleOf(o)
 if o:FindFirstChild("RoleEdge") then return "warning" end
 return ROLE_COLORS[rgb(o.BackgroundColor3)] or "?"
end
local ALLOWED_FONTS={BuilderSans=true,BuilderSansBold=true,BuilderSansMedium=true,BuilderSansExtraBold=true}
-- Purchased menu themes restyle these HUD cards on purpose.
local THEMED={MidnightHUD=true}
local OWN_GUIS={MidnightHUD=true,MidnightGameplay=true,MidnightManagement=true,MidnightStyleShop=true}

local function visibleChain(o)
 local p=o
 while p and p~=gui do
  if p:IsA("ScreenGui") then return p.Enabled end
  if p:IsA("GuiObject") and not p.Visible then return false end
  p=p.Parent
 end
 return false
end
-- Rects stay in Roblox's AbsolutePosition space (origin = top-left of the safe area, below
-- the top bar). Two probe ScreenGuis give the real device screen (ScreenInsets.None; on a
-- notched phone it starts at negative X) and the device safe area, so "offscreen" means
-- off the physical screen and "safe-area" means a button under the notch/home indicator.
local function probeRect(insets)
 local sg=Instance.new("ScreenGui");sg.Name="QA_UiAuditProbe";sg.IgnoreGuiInset=true;sg.ScreenInsets=insets;sg.Parent=gui
 local f=Instance.new("Frame");f.Size=UDim2.fromScale(1,1);f.BackgroundTransparency=1;f.Parent=sg
 task.wait()
 local p,sz=f.AbsolutePosition,f.AbsoluteSize
 sg:Destroy()
 return {p.X,p.Y,p.X+sz.X,p.Y+sz.Y}
end
local device=probeRect(Enum.ScreenInsets.None)
local safe=probeRect(Enum.ScreenInsets.DeviceSafeInsets)
local function rect(o)
 local p=o.AbsolutePosition;local s=o.AbsoluteSize
 return p.X,p.Y,p.X+s.X,p.Y+s.Y
end
-- Path with a #n suffix when siblings share a name, so runs can be matched element by element.
local function path(o)
 local parts={};local p=o
 while p and p~=gui do
  local name=p.Name
  if p.Parent then
   local n,mine=0,0
   for _,c in p.Parent:GetChildren() do if c.Name==name then n+=1;if c==p then mine=n end end end
   if n>1 then name=name.."#"..mine end
  end
  table.insert(parts,1,name);p=p.Parent
 end
 return table.concat(parts,"/")
end
-- Rendered scale from UIScale ancestors (TextSize is in unscaled units).
local function scaleOf(o)
 local s=1;local p=o
 while p and p~=gui do
  local u=p:FindFirstChildOfClass("UIScale");if u then s*=u.Scale end
  p=p.Parent
 end
 return s
end

local issues,elements={},{}
local function issue(rule,o,detail) table.insert(issues,{rule=rule,path=path(o),detail=detail}) end

local cards,buttons={},{}
for _,sg in gui:GetChildren() do
 if sg:IsA("ScreenGui") and sg.Enabled and OWN_GUIS[sg.Name] then
  for _,o in sg:GetDescendants() do
   if o:IsA("GuiObject") and visibleChain(o) and o.AbsoluteSize.X>1 and o.AbsoluteSize.Y>1 then
    local x0,y0,x1,y1=rect(o)
    local isText=o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
    local text=isText and o.Text or ""
    local isButton=o:IsA("GuiButton")
    -- offscreen (ignore scrolling children: they are clipped by design)
    if not o:FindFirstAncestorWhichIsA("ScrollingFrame") then
     local margin=2
     if x0<device[1]-margin or y0<device[2]-margin or x1>device[3]+margin or y1>device[4]+margin then
      issue("offscreen",o,string.format("rect %d,%d-%d,%d screen %d,%d-%d,%d",x0,y0,x1,y1,device[1],device[2],device[3],device[4]))
     elseif isButton and o.Active and (x0<safe[1]-margin or x1>safe[3]+margin or y1>safe[4]+margin) then
      issue("safe-area",o,string.format("button %d,%d-%d,%d outside safe %d,%d-%d,%d",x0,y0,x1,y1,safe[1],safe[2],safe[3],safe[4]))
     end
    end
    if isText and text~="" and o.TextTransparency<1 then
     local effective=o.TextScaled and o.TextBounds.Y or o.TextSize*scaleOf(o)
     local minSize=touch and 12 or 11
     -- TextFits is also false for TextScaled text held above its fitting size by a
     -- UITextSizeConstraint minimum, which Roblox then cuts off without an ellipsis.
     if not o.TextFits then issue("text-clipped",o,(o.TextScaled and "scaled, at min size: " or o.TextWrapped and "wrapped overflow: " or "")..text:sub(1,40)) end
     if effective<minSize and effective>0 then issue("text-small",o,string.format("%.1f px '%s'",effective,text:sub(1,30))) end
     local fontName=o.Font.Name
     if not ALLOWED_FONTS[fontName] and not THEMED[sg.Name] then issue("font",o,fontName.." '"..text:sub(1,24).."'") end
    end
    if isButton and o.Active and o.BackgroundTransparency<.9 then
     local short=math.min(o.AbsoluteSize.X,o.AbsoluteSize.Y)
     local need=touch and 44 or 24
     if short<need then issue("touch-target",o,string.format("%dx%d (need %d)",o.AbsoluteSize.X,o.AbsoluteSize.Y,need)) end
     local role=roleOf(o)
     if role=="?" and not THEMED[sg.Name] then issue("button-role",o,"fill "..rgb(o.BackgroundColor3).." '"..text:sub(1,24).."'") end
     if sg.Name~="MidnightManagement" and sg.Name~="MidnightStyleShop" then table.insert(buttons,{o=o,r={x0,y0,x1,y1}}) end
    end
    -- top-level cards: direct children of the ScreenGui or of its single root frame
    local parent=o.Parent
    local topLevel=parent==sg or (parent and parent.Parent==sg and parent:IsA("Frame") and parent.BackgroundTransparency>=1)
    if topLevel and o:IsA("Frame") and o.BackgroundTransparency<.95 and o.AbsoluteSize.X>40 and o.AbsoluteSize.Y>24 then
     table.insert(cards,{o=o,r={x0,y0,x1,y1},z=o.ZIndex,sg=sg.Name})
    end
    if text~="" or isButton then
     table.insert(elements,{path=path(o),class=o.ClassName,text=text,font=isText and o.Font.Name or "",
      fill=o.BackgroundTransparency<.9 and rgb(o.BackgroundColor3) or "",role=isButton and roleOf(o) or "",
      w=math.floor(o.AbsoluteSize.X),h=math.floor(o.AbsoluteSize.Y)})
    end
   end
  end
 end
end

-- Roblox touch controls are obstacles on phones.
-- Touch controls: a HUD *button* inside the jump button or the thumbstick start zone
-- steals touches meant for movement (passive cards do not, Frames don't sink input).
local touchGui=gui:FindFirstChild("TouchGui")
if touchGui and touchGui.Enabled then
 local zones={}
 for _,o in touchGui:GetDescendants() do
  if o:IsA("GuiObject") and visibleChain(o) and (o.Name=="ThumbstickFrame" or o.Name=="DynamicThumbstickFrame" or o.Name=="JumpButton") then
   local x0,y0,x1,y1=rect(o);table.insert(zones,{o=o,r={x0,y0,x1,y1}})
  end
 end
 for _,e in buttons do
  for _,z in zones do
   local w=math.min(e.r[3],z.r[3])-math.max(e.r[1],z.r[1]);local h=math.min(e.r[4],z.r[4])-math.max(e.r[2],z.r[2])
   if w>4 and h>4 then issue("touch-zone",e.o,string.format("%dx%d px inside %s",w,h,z.o.Name)) end
  end
 end
end
-- The dimmed full-screen backdrop and full windows legitimately cover the HUD.
local function isBackdrop(c) local r=c.r;return (r[3]-r[1])>=viewport.X*.9 and (r[4]-r[2])>=viewport.Y*.9 end
local function isWindow(c) return c.sg=="MidnightManagement" or c.sg=="MidnightStyleShop" end
for i=1,#cards do
 for j=i+1,#cards do
  local a,b=cards[i],cards[j]
  if not isBackdrop(a) and not isBackdrop(b) and not (isWindow(a) or isWindow(b)) and not a.o:IsDescendantOf(b.o) and not b.o:IsDescendantOf(a.o) then
   local w=math.min(a.r[3],b.r[3])-math.max(a.r[1],b.r[1]);local h=math.min(a.r[4],b.r[4])-math.max(a.r[2],b.r[2])
   if w>4 and h>4 then
    table.insert(issues,{rule="overlap",path=path(a.o).." <> "..path(b.o),detail=string.format("%dx%d px",w,h)})
   end
  end
 end
end

local counts={}
for _,v in issues do counts[v.rule]=(counts[v.rule] or 0)+1 end
local platform={touch=touch,viewport={math.floor(viewport.X),math.floor(viewport.Y)},inset=math.floor(inset.Y),
  screen={math.floor(device[3]-device[1]),math.floor(device[4]-device[2])},
  phase=(player:FindFirstChild("MidnightState") and player.MidnightState:GetAttribute("Phase")) or "",
  step=(player:FindFirstChild("MidnightState") and player.MidnightState:GetAttribute("TutorialStep")) or 0}
if format=="compact" then
 -- First line JSON header (platform, issues), then one tab-separated row per element:
 -- path, text, font, button role, width, height. compare_ui_audit.py reads both formats.
 local rows={Http:JSONEncode({platform=platform,issues=issues})}
 for _,e in elements do rows[#rows+1]=table.concat({e.path,(e.text:gsub("\n","\\n")),e.font,e.role,e.w,e.h},"\t") end
 return table.concat(rows,"\n")
end
return Http:JSONEncode({platform=platform,counts=counts,issues=issues,elements=elements})
end
-- As a ModuleScript (e.g. created once per Play session as ReplicatedStorage.QA_UiAudit on the
-- client) it returns the function, so require(...)() re-runs it; pasted as code it runs at once.
if typeof(script)=="Instance" and script:IsA("ModuleScript") then return run end
return run()

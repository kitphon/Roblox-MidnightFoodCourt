local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Marketplace=game:GetService("MarketplaceService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local PromptService=game:GetService("ProximityPromptService")
local ChatService=game:GetService("TextChatService")
local player=Players.LocalPlayer
local network=RS:WaitForChild("MidnightNetwork")
local shared=RS:WaitForChild("MidnightStyle")
local Catalog=require(shared.StyleCatalog)
local Config=require(shared.MonetizationConfig)
local Renderer=require(shared.StyleRenderer)
local gui=Instance.new("ScreenGui");gui.Name="MidnightStyleShop";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.DisplayOrder=30;gui.Parent=player:WaitForChild("PlayerGui")
local C={bg=Color3.fromRGB(22,24,44),panel=Color3.fromRGB(36,40,68),white=Color3.fromRGB(245,246,255),mint=Color3.fromRGB(102,232,196),gold=Color3.fromRGB(255,203,92),muted=Color3.fromRGB(166,172,204)}
local function round(p) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,14);c.Parent=p end
local function text(p,s,x,y,w,h,size,color)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=UDim2.fromOffset(x,y);l.Size=UDim2.fromOffset(w,h);l.Text=s;l.TextSize=size or 15;l.TextColor3=color or C.white;l.Font=Enum.Font.BuilderSansBold;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=p;return l
end
local cardWidth=364
local isCompact=false
-- Phone landscape: two short cards per row (see resize).
local isPhone=false
local PHONE_CARD,PHONE_THUMB,PHONE_BUTTON_Y=196,70,148
local function fit(l,maxSize)
 l.TextScaled=true;local c=Instance.new("UITextSizeConstraint");c.MaxTextSize=maxSize;c.MinTextSize=9;c.Parent=l;return l
end
local function button(p,s,x,y,w,h,fn,color,enabled)
 local phoneCard=p:GetAttribute("StyleCard") and isPhone
 if phoneCard then h=40;y=PHONE_BUTTON_Y elseif p:GetAttribute("StyleCard") and isCompact then h=56;y=244 end
 local b=Instance.new("TextButton");b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,UIS.TouchEnabled and not phoneCard and math.max(h,48) or h);b.BackgroundColor3=enabled==false and C.panel or color or C.mint;b.TextColor3=enabled==false and C.muted or C.bg;b.BorderSizePixel=0;b.Font=Enum.Font.BuilderSansBold;b.TextSize=14;b.Text=s;b.Active=enabled~=false;b.AutoButtonColor=b.Active;b.Parent=p;round(b);if s=="Preview" then b.BackgroundColor3=Color3.fromRGB(58,64,102);b.TextColor3=C.white end;b.Activated:Connect(function() if b.Active then fn() end end)
 if phoneCard then fit(b,14) end
 return b
end
local dim=Instance.new("TextButton");dim.Name="StyleBackdrop";dim.Size=UDim2.fromScale(1,1);dim.BackgroundColor3=Color3.new();dim.BackgroundTransparency=.25;dim.Text="";dim.AutoButtonColor=false;dim.Active=true;dim.Visible=false;dim.Parent=gui
local panel=Instance.new("Frame");panel.Name="StylePanel";panel.Active=true;panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromOffset(980,650);panel.BackgroundColor3=C.bg;panel.BorderSizePixel=0;panel.Visible=false;panel.Parent=gui;round(panel)
do local s=Instance.new("UIStroke");s.Color=C.white;s.Transparency=.86;s.Thickness=1.5;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=panel end
local scale=Instance.new("UIScale");scale.Parent=panel
-- Layout mirrors the Kitchen menu (MidnightManagement): title + tagline, one 44-tall header row
-- (back button, symbol wallets, close), icon side tabs, then a section heading above the cards.
local shopTitle=text(panel,"SHOP",22,16,230,30,24)
local tagline=text(panel,"Style your look and your kitchen.",22,48,230,20,13,C.muted)
local heading=text(panel,"My Look",210,111,640,30,23)
local hint=text(panel,"",210,145,730,25,13,C.muted)
local wallets={}
for _,spec in ipairs({{"Coins","★",C.mint},{"Gems","◆",Color3.fromRGB(190,166,249)}}) do
 local f=Instance.new("Frame");f.Name="Wallet"..spec[1];f.Size=UDim2.fromOffset(150,44);f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=panel;round(f)
 local row=Instance.new("UIListLayout");row.FillDirection=Enum.FillDirection.Horizontal;row.HorizontalAlignment=Enum.HorizontalAlignment.Center;row.VerticalAlignment=Enum.VerticalAlignment.Center;row.Padding=UDim.new(0,8);row.SortOrder=Enum.SortOrder.LayoutOrder;row.Parent=f
 local badge=Instance.new("TextLabel");badge.Name="Symbol";badge.LayoutOrder=1;badge.Size=UDim2.fromOffset(28,28);badge.BackgroundColor3=spec[3];badge.BorderSizePixel=0;badge.Text=spec[2];badge.TextColor3=C.bg;badge.Font=Enum.Font.BuilderSansExtraBold;badge.TextSize=18;badge.Parent=f
 local circle=Instance.new("UICorner");circle.CornerRadius=UDim.new(1,0);circle.Parent=badge
 local value=text(f,"—",0,0,0,32,22,spec[3]);value.Name="Amount";value.LayoutOrder=2;value.AutomaticSize=Enum.AutomaticSize.X;value.TextWrapped=false
 wallets[spec[1]]={frame=f,value=value,badge=badge}
end
-- Visible wallets pack from the left of the header row, matching the Kitchen menu's wallet slots.
local function placeWallets(firstX,step,y,w,h,badgeSize,badgeText,valueText)
 local i=0
 for _,key in ipairs({"Coins","Gems"}) do local entry=wallets[key]
  if entry.frame.Visible then
   entry.frame.Position=UDim2.fromOffset(firstX+i*step,y);entry.frame.Size=UDim2.fromOffset(w,h)
   entry.badge.Size=UDim2.fromOffset(badgeSize,badgeSize);entry.badge.TextSize=badgeText;entry.value.TextSize=valueText
   i+=1
  end
 end
end
local walletLayout=function() end
local tabsFrame=Instance.new("ScrollingFrame");tabsFrame.Name="Categories";tabsFrame.BackgroundTransparency=1;tabsFrame.BorderSizePixel=0;tabsFrame.ScrollBarThickness=3;tabsFrame.ScrollingDirection=Enum.ScrollingDirection.Y;tabsFrame.AutomaticCanvasSize=Enum.AutomaticSize.Y;tabsFrame.CanvasSize=UDim2.new();tabsFrame.Parent=panel
local tabLayout=Instance.new("UIListLayout");tabLayout.SortOrder=Enum.SortOrder.LayoutOrder;tabLayout.FillDirection=Enum.FillDirection.Vertical;tabLayout.Padding=UDim.new(0,8);tabLayout.Parent=tabsFrame
local padding=Instance.new("UIPadding");padding.PaddingTop=UDim.new(0,4);padding.PaddingLeft=UDim.new(0,4);padding.PaddingBottom=UDim.new(0,4);padding.PaddingRight=UDim.new(0,4);padding.Parent=tabsFrame
local content=Instance.new("ScrollingFrame");content.Name="Collection";content.BackgroundTransparency=1;content.BorderSizePixel=0;content.ScrollBarThickness=5;content.ScrollBarImageColor3=C.mint;content.AutomaticCanvasSize=Enum.AutomaticSize.Y;content.CanvasSize=UDim2.new();content.Parent=panel
local grid=Instance.new("UIGridLayout");grid.CellPadding=UDim2.fromOffset(14,14);grid.SortOrder=Enum.SortOrder.LayoutOrder;grid.Parent=content
local message=text(panel,"",20,607,930,28,13,C.gold)
local previewBar=Instance.new("Frame");previewBar.Name="PreviewControls";previewBar.AnchorPoint=Vector2.new(.5,1);previewBar.Position=UDim2.new(.5,0,1,-18);previewBar.Size=UDim2.fromOffset(640,112);previewBar.BackgroundColor3=C.bg;previewBar.BorderSizePixel=0;previewBar.Visible=false;previewBar.Parent=gui;round(previewBar)
local previewScale=Instance.new("UIScale");previewScale.Parent=previewBar
local previewTitle=text(previewBar,"PREVIEW",16,8,608,25,17,C.gold)
local previewHint=text(previewBar,"Preview only. No purchase made.",16,34,608,20,12,C.muted)
local snapshot,currentTab,busy=nil,"Themes",false
local categoryUnlockAt=0
local render,refresh,open,close,preview,restore,beginCameraControls,endCameraControls
local tabButtons={}
local categories={"MyLook","Packs","Gems","Themes","Outfits","Effects","Decor"}
local showMoreStyles=false
local secondaryCategories={}
local categoryLabels={MyLook="My Look",Packs="Packs",Gems="GET GEMS",Themes="Themes",Outfits="Staff & Crew",Effects="Effects",Decor="Decor"}
local categoryIcons={MyLook="👕",Packs="🎁",Gems="💎",Themes="🎨",Outfits="👔",Effects="✨",Decor="🏮"}
local categoryInfo={MyLook="Outfits, hats and emotes for your character. Paid with Style Coins.",Packs="Bundles that restyle your whole kitchen at once.",Gems="Optional Premium Gems for special styles.",
 Themes="Change your kitchen's colors and menu look.",Outfits="Uniforms for your staff and crew.",Effects="Special effects when you serve meals.",Decor="Place decorations around your shop."}
local categoryAliases={Staff="Outfits",Crew="Outfits",Festivals="Themes",Classic="Themes",Look="MyLook"}
-- Classic catalog kinds worn by the player's own character (bought with Style Coins) live in My Look.
local lookKinds={Uniform=true,Hat=true,Glasses=true,Back=true,Effect=true,Emote=true}
local kindTab={Theme="Themes",StaffStyle="Outfits",ShopEffect="Effects",Decoration="Decor",TeamStyle="Outfits"}
local previewState
local prices={}
local function thumbnail(parent,item,width)
 local v=Instance.new("ViewportFrame");v.Size=UDim2.fromOffset(width,isPhone and PHONE_THUMB or 112);v.Position=UDim2.fromOffset(12,isPhone and 10 or 12);v.BackgroundColor3=Color3.fromRGB(16,18,34);v.BorderSizePixel=0;v.Ambient=Color3.fromRGB(185,185,185);v.LightColor=Color3.fromRGB(255,231,207);v.LightDirection=Vector3.new(-1,-1,-1);v.Parent=parent;round(v)
 local world=Instance.new("WorldModel");world.Parent=v
 local model=Instance.new("Model");model.Parent=world
 local function p(name,size,pos,color)
  local a=Instance.new("Part");a.Name=name;a.Size=size;a.Position=pos;a.Color=color;a.Anchored=true;a.Parent=model;return a
 end
 local theme=item.Items and nil or item
 local slots={}
 if item.Items then for _,id in item.Items do local entry=Catalog.Find(id);if entry.Kind=="Theme" then theme=entry elseif entry.Kind=="Decoration" then slots[entry.Slot]=id end end end
 if item.Kind=="Decoration" then slots[item.Slot]=item.Id end
 if item.Kind=="PlayerLook" then
  -- Close-up mannequin wearing the item (front view; back items from behind).
  local skin,pants=Color3.fromRGB(220,181,144),Color3.fromRGB(38,44,60)
  local uniform=item.Slot=="Uniform";local onBack=item.Slot=="Back"
  p("Plinth",Vector3.new(4,.4,4),Vector3.new(0,-.2,0),Color3.fromRGB(28,46,54))
  p("Legs",Vector3.new(1.8,1.8,.9),Vector3.new(0,.9,0),pants)
  p("Torso",Vector3.new(2,1.6,1),Vector3.new(0,2.6,0),uniform and Color3.fromRGB(unpack(item.Color)) or Color3.fromRGB(46,64,88))
  if uniform then p("Apron",Vector3.new(1.6,1.5,.1),Vector3.new(0,2.5,-.55),Color3.fromRGB(unpack(item.Color)):Lerp(Color3.new(1,1,1),.35)) end
  local head=p("Head",Vector3.new(1.2,1.2,1.2),Vector3.new(0,4,0),skin);head.Shape=Enum.PartType.Ball
  local target,from=Vector3.new(0,2.6,0),Vector3.new(2.6,3.6,-6.4)
  for _,w in Renderer.Wearable(model,item,onBack and CFrame.new(0,2.6,0) or CFrame.new(0,4,0),1) do
   -- Frame the item itself (plus a little of the head/back) at a distance that fits its size.
   w.Anchored=true;local size=math.max(w.Size.X,w.Size.Y,w.Size.Z)
   target=w.Position-Vector3.new(0,onBack and .1 or .3,0)
   from=target+(onBack and Vector3.new(1.6,.8,4) or Vector3.new(1.1,.7,-3.4)).Unit*(size*1.8+1.6)
  end
  local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(from,target);camera.FieldOfView=uniform and 36 or 30;camera.Parent=v;v.CurrentCamera=camera
  return
 end
 p("ShopFloor",Vector3.new(32,1,20),Vector3.zero,Color3.fromRGB(115,98,77))
 p("BackWall",Vector3.new(32,12,.5),Vector3.new(0,6,10),Color3.fromRGB(28,48,51))
 p("LeftWall",Vector3.new(.5,12,20),Vector3.new(-16,6,0),Color3.fromRGB(28,48,51))
 p("CounterTop",Vector3.new(24,1,3),Vector3.new(0,3,-9),Color3.fromRGB(164,130,88))
 for i,name in ipairs({"NoodleStation","RiceStation","TeaStation"}) do p(name,Vector3.new(6,2,3),Vector3.new((i-2)*9,2,4),Color3.fromRGB(65,75,82)) end
 if theme and theme.Kind=="Theme" then Renderer.Paint(model,theme) end
 Renderer.Build(model,theme and theme.Id,slots)
 local target=Vector3.new(0,3,0);local from=Vector3.new(32,25,-35)
 if item.Kind=="StaffStyle" or item.Kind=="TeamStyle" then
  local crewShown=false
  -- Hide the counter and its finish (stone top, front panel, LED) so the figures stay in full view.
  for _,d in model:GetDescendants() do if d:IsA("BasePart") and d.Name:sub(1,7)=="Counter" then d.Transparency=1 end end
  if item.Kind=="TeamStyle" then
   -- The player's own avatar wearing the real crew apron (same builder as in game).
   local char=player.Character;local hrp=char and char:FindFirstChild("HumanoidRootPart")
   if hrp then
    local was=char.Archivable;char.Archivable=true;local copy=char:Clone();char.Archivable=was
    if copy then
     for _,d in copy:GetDescendants() do
      if d:IsA("Script") or d:IsA("LocalScript") or d.Name=="StyleCrewApron" or d:IsA("Tool") or d:IsA("Model") and d.Name=="MidnightHeldDish" then d:Destroy()
      elseif d:IsA("BasePart") then d.Anchored=true end
     end
     local hum=copy:FindFirstChildOfClass("Humanoid")
     if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
     local lift=hum and hum.RigType==Enum.HumanoidRigType.R6 and 3 or (hum and hum.HipHeight or 2)+hrp.Size.Y/2
     copy:PivotTo(CFrame.new(0,.5+lift,-3));copy.Parent=model
     Renderer.CrewApron(copy,item)
     target=Vector3.new(0,.5+lift+.1,-3);from=target+Vector3.new(1.7,.6,-6.2)
     crewShown=true
    end
   end
  end
  if not crewShown then
   -- Chef, Waiter and Technician as they appear in the shop, in the outfit (crew cards fall back to these).
   local outfit=item.Kind=="StaffStyle" and item or nil
   for i,kind in {"Chef","Waiter","Technician"} do
    local m=Instance.new("Model");m.Name=kind
    local root=Instance.new("Part");root.Name="WorkerRoot";root.Size=Vector3.new(.05,.05,.05);root.Transparency=1;root.Anchored=true;root.CFrame=CFrame.new((i-2)*3,.5,-3);root.Parent=m;m.PrimaryPart=root
    Renderer.WorkerFigure(m,root,kind)
    Renderer.StaffColors(m,outfit)
    if outfit then Renderer.StaffGear(m,root.CFrame,outfit) end
    m.Parent=model
   end
   target=Vector3.new(0,3.4,-3);from=Vector3.new(1.8,4.4,-11.2)
  end
 elseif item.Kind=="Decoration" then
  target=item.Slot=="Front" and Vector3.new(0,15,-11.3) or item.Slot=="Patio" and Vector3.new(30,2,1) or item.Slot=="Entrance" and Vector3.new(-19,1,-7) or Vector3.new(8,7,9)
  from=target+Vector3.new(8,6,-11)
  if item.Slot=="Front" then target=Vector3.new(0,16.6,-11.3);from=target+Vector3.new(2.6,.9,-7.2) end -- close on the mascot above the sign
 elseif item.Kind=="ShopEffect" then
  local icon=text(parent,item.Id=="serve_hearts" and "♥" or item.Id=="serve_gold" and "✦" or "★",12,15,width,100,60,Color3.fromRGB(unpack(item.Color)));icon.TextXAlignment=Enum.TextXAlignment.Center;v.Visible=false
 end
 local camera=Instance.new("Camera");camera.CFrame=CFrame.lookAt(from,target);camera.FieldOfView=48;camera.Parent=v;v.CurrentCamera=camera
end
local function classicItem(id)
 if not snapshot then return nil end
 for _,list in {snapshot.Items or {},snapshot.Premium or {}} do for _,item in list do if item.Id==id then
  local copy=table.clone(item);copy.Color=copy.Color or {255,200,102};copy.Accent=copy.Color;return copy
 end end end
 return nil
end
local function getShop(id)
 return workspace.MidnightShops:FindFirstChild("Shop"..tostring(id or player:GetAttribute("ShopId") or 1)) or workspace.MidnightShops:FindFirstChild("Shop1")
end
local function isNpcLabel(instance)
 if not instance:IsA("BillboardGui") then return false end
 local node=instance.Parent
 while node and node~=workspace do
  if node:IsA("Model") and (node.Name=="Customer" or node:GetAttribute("CustomerId")~=nil or (node.Parent and (node.Parent.Name=="Employees" or node.Parent.Name=="Citizens"))) then return true end
  node=node.Parent
 end
 return false
end
local function hideNpcLabel(state,instance)
 if not isNpcLabel(instance) or state.npcLabels[instance]~=nil then return end
 state.npcLabels[instance]=instance.Enabled
 instance.Enabled=false
 local connection=instance:GetPropertyChangedSignal("Enabled"):Connect(function()
  if previewState==state and instance.Enabled then state.npcLabels[instance]=true;instance.Enabled=false end
 end)
 table.insert(state.connections,connection)
end
local function hideHud(state)
 for _,g in player.PlayerGui:GetChildren() do if g:IsA("ScreenGui") and g~=gui and state.hidden[g]==nil then state.hidden[g]=g.Enabled;g.Enabled=false end end
end
restore=function()
 local state=previewState;if not state then return end
 if endCameraControls then endCameraControls() end
 for _,connection in state.connections do connection:Disconnect() end
 for label,enabled in pairs(state.npcLabels) do if label.Parent then label.Enabled=enabled end end
 if state.bubbleConfig and state.bubbleConfig.Parent then state.bubbleConfig.Enabled=state.bubbleEnabled end
 PromptService.Enabled=state.promptsEnabled
 if state.scene then state.scene:Destroy() end
 if state.shop:GetAttribute("AppliedStyleRevision")==state.revision then
  for p,color in pairs(state.colors) do if p.Parent then p.Color=color end end
 else
  for p in pairs(state.colors) do if p.Parent and p.Parent==state.shop and p:GetAttribute("StyleBaseColor") then p.Color=p:GetAttribute("StyleBaseColor") end end
  Renderer.Paint(state.shop,Catalog.Find(state.shop:GetAttribute("AppliedStyleTheme")))
  Renderer.PaintStorefront(state.shop,state.shop:GetAttribute("AppliedStyleTheme") or "")
 end
 for p,value in pairs(state.localAlpha) do if p.Parent then p.LocalTransparencyModifier=value end end
 for g,enabled in pairs(state.hidden) do if g.Parent then g.Enabled=enabled end end
 workspace.CurrentCamera.CameraType=state.cameraType
 workspace.CurrentCamera.CameraSubject=state.cameraSubject
 workspace.CurrentCamera.CFrame=state.camera
 previewState=nil;previewBar.Visible=false
end
local cameraKeys={}
local function clampFocus(s)
 local delta=s.focus-s.homeFocus
 s.focus=s.homeFocus+Vector3.new(math.clamp(delta.X,-50,50),math.clamp(delta.Y,-3,30),math.clamp(delta.Z,-50,50))
end
local function cameraAngle()
 local s=previewState;if not s then return end
 s.distance=math.clamp(s.distance,8,90);s.pitch=math.clamp(s.pitch,-10,80);clampFocus(s)
 local yaw,pitch=math.rad(s.angle),math.rad(s.pitch)
 local offset=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch))*s.distance
 workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable
 workspace.CurrentCamera.CFrame=CFrame.lookAt(s.focus+offset,s.focus)
 gui:SetAttribute("PhotoDistance",s.distance);gui:SetAttribute("PhotoPitch",s.pitch);gui:SetAttribute("PhotoFocus",s.focus)
end
local function resetCamera()
 local s=previewState;if not s then return end
 s.angle=30;s.pitch=23;s.distance=38;s.focus=s.homeFocus;cameraAngle()
end
local function orbit(dx,dy)
 local s=previewState;if not s then return end
 s.angle-=dx*.3;s.pitch+=dy*.25;cameraAngle()
end
local function pan(dx,dy)
 local s=previewState;if not s then return end
 local cf=workspace.CurrentCamera.CFrame
 s.focus+=(-cf.RightVector*dx+cf.UpVector*dy)*(s.distance*.002)
 cameraAngle()
end
beginCameraControls=function()
 cameraKeys={}
 CAS:BindActionAtPriority("MidnightPhotoCamera",function(_,inputState,input)
  if not previewState then return Enum.ContextActionResult.Pass end
  cameraKeys[input.KeyCode]=inputState==Enum.UserInputState.Begin or inputState==Enum.UserInputState.Change
  if input.KeyCode==Enum.KeyCode.R and inputState==Enum.UserInputState.Begin then resetCamera() end
  return Enum.ContextActionResult.Sink
 end,false,3000,Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Q,Enum.KeyCode.E,Enum.KeyCode.Left,Enum.KeyCode.Right,Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.R)
end
endCameraControls=function()
 CAS:UnbindAction("MidnightPhotoCamera");cameraKeys={}
end
UIS.InputBegan:Connect(function(input,processed)
 local s=previewState;if not s or processed then return end
 local kind=input.UserInputType
 if kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.MouseButton2 or kind==Enum.UserInputType.MouseButton3 then
  s.dragMode=(kind==Enum.UserInputType.MouseButton3 or UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)) and "Pan" or "Orbit"
 elseif kind==Enum.UserInputType.Touch then
  s.touches[input]=Vector2.new(input.Position.X,input.Position.Y)
 end
end)
UIS.InputEnded:Connect(function(input)
 local s=previewState;if not s then return end
 if input.UserInputType==Enum.UserInputType.Touch then s.touches[input]=nil
 elseif input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.MouseButton2 or input.UserInputType==Enum.UserInputType.MouseButton3 then s.dragMode=nil end
end)
UIS.InputChanged:Connect(function(input,processed)
 local s=previewState;if not s then return end
 if input.UserInputType==Enum.UserInputType.MouseWheel and not processed then
  s.distance*=math.exp(-input.Position.Z*.12);cameraAngle()
 elseif input.UserInputType==Enum.UserInputType.MouseMovement and s.dragMode then
  if s.dragMode=="Pan" then pan(input.Delta.X,input.Delta.Y) else orbit(input.Delta.X,input.Delta.Y) end
 elseif input.UserInputType==Enum.UserInputType.Touch and s.touches[input] then
  local count=0;for _ in s.touches do count+=1 end
  local nextPos=Vector2.new(input.Position.X,input.Position.Y);local old=s.touches[input];s.touches[input]=nextPos
  if count==1 then local delta=nextPos-old;orbit(delta.X,delta.Y) end
 end
end)
UIS.TouchPinch:Connect(function(positions,scaleValue,_,inputState,processed)
 local s=previewState;if not s or processed or #positions<2 then return end
 local center=(positions[1]+positions[2])/2
 if inputState==Enum.UserInputState.Begin then s.pinchDistance=s.distance;s.pinchCenter=center
 elseif inputState==Enum.UserInputState.Change and s.pinchDistance then
  s.distance=s.pinchDistance/math.max(.1,scaleValue)
  local delta=center-(s.pinchCenter or center);s.pinchCenter=center;pan(delta.X,delta.Y)
 else s.pinchDistance=nil;s.pinchCenter=nil end
end)
UIS.WindowFocusReleased:Connect(function() if previewState then previewState.dragMode=nil;previewState.touches={} end;cameraKeys={} end)
Run.RenderStepped:Connect(function(dt)
 local s=previewState;if not s then return end
 local cf=workspace.CurrentCamera.CFrame
 local forward=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z)
 if forward.Magnitude>.01 then forward=forward.Unit end
 local side=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z).Unit
 local move=Vector3.zero
 if cameraKeys[Enum.KeyCode.W] then move+=forward end
 if cameraKeys[Enum.KeyCode.S] then move-=forward end
 if cameraKeys[Enum.KeyCode.D] then move+=side end
 if cameraKeys[Enum.KeyCode.A] then move-=side end
 if cameraKeys[Enum.KeyCode.E] then move+=Vector3.yAxis end
 if cameraKeys[Enum.KeyCode.Q] then move-=Vector3.yAxis end
 if move.Magnitude>0 then s.focus+=move.Unit*math.min(dt,.1)*math.max(6,s.distance*.35) end
 if cameraKeys[Enum.KeyCode.Left] then s.angle-=dt*50 end
 if cameraKeys[Enum.KeyCode.Right] then s.angle+=dt*50 end
 if cameraKeys[Enum.KeyCode.Up] then s.pitch+=dt*35 end
 if cameraKeys[Enum.KeyCode.Down] then s.pitch-=dt*35 end
 cameraAngle()
end)
preview=function(item,photoId)
 restore()
 local shop=getShop(photoId)
 if not shop then return end
 local camera=workspace.CurrentCamera
 local s={shop=shop,colors={},localAlpha={},hidden={},cameraType=camera.CameraType,cameraSubject=camera.CameraSubject,camera=camera.CFrame,angle=30,pitch=23,distance=38,homeFocus=shop.ShopFloor.Position+Vector3.new(0,4,0),focus=shop.ShopFloor.Position+Vector3.new(0,4,0),npcLabels={},connections={},touches={},promptsEnabled=PromptService.Enabled,revision=shop:GetAttribute("AppliedStyleRevision")}
 previewState=s
 beginCameraControls()
 PromptService.Enabled=false
 if not item then
  for _,instance in workspace:GetDescendants() do if instance:IsA("BillboardGui") then hideNpcLabel(s,instance) end end
  table.insert(s.connections,workspace.DescendantAdded:Connect(function(instance)
   if instance:IsA("BillboardGui") then task.defer(function() if previewState==s and instance.Parent then hideNpcLabel(s,instance) end end) end
  end))
  local bubbles=ChatService:FindFirstChildOfClass("BubbleChatConfiguration")
  if bubbles then s.bubbleConfig=bubbles;s.bubbleEnabled=bubbles.Enabled;bubbles.Enabled=false end
 end
 hideHud(s)
 local themeId=snapshot and snapshot.Equipped.Theme or ""
 local slots={}
 if snapshot then for key,value in pairs(snapshot.Style.DecorSlots or {}) do slots[key]=value end end
 local staff
 local crews={}
 local previewTheme
 if item then
  local entries=item.Items or {item.Id}
  for _,id in entries do local entry=Catalog.Find(id) or classicItem(id)
   if not entry then continue end
   if entry.Kind=="Theme" then themeId=id;previewTheme=entry elseif entry.Kind=="Decoration" then slots[entry.Slot]=id elseif entry.Kind=="StaffStyle" then staff=entry elseif entry.Kind=="TeamStyle" then table.insert(crews,entry) end
  end
  for _,p in shop:GetChildren() do if p:IsA("BasePart") then s.colors[p]=p.Color end end
  local storefront=shop:FindFirstChild("Storefront")
  if storefront then for _,p in storefront:GetChildren() do if p:IsA("BasePart") then s.colors[p]=p.Color end end end
  Renderer.PaintStorefront(shop,themeId)
  local old=shop:FindFirstChild("ShopStyle")
  if old then for _,p in old:GetDescendants() do if p:IsA("BasePart") then s.localAlpha[p]=p.LocalTransparencyModifier;p.LocalTransparencyModifier=1 end end end
  for _,stationName in {"NoodleStation","RiceStation","TeaStation"} do
   local legacy=shop:FindFirstChild("StationIcon_"..stationName)
   if legacy then for _,p in legacy:GetDescendants() do if p:IsA("BasePart") then s.localAlpha[p]=p.LocalTransparencyModifier;p.LocalTransparencyModifier=1 end end end
  end
  Renderer.Paint(shop,previewTheme or Catalog.Find(themeId))
  s.scene=Renderer.Build(shop,themeId,slots,shop,"LocalStylePreview")
  local employees=shop:FindFirstChild("Employees")
  if staff and employees then for _,p in employees:GetDescendants() do if p:IsA("BasePart") and (p.Name=="Body" or p.Name:find("Apron") or p.Name:find("Arm")) then s.colors[p]=p.Color;p.Color=Color3.fromRGB(unpack(staff.Color)) end end end
  if staff then
   for i=-1,1 do
    local dummy=Instance.new("Part");dummy.Name="PreviewUniform";dummy.Anchored=true;dummy.CanCollide=false;dummy.CanQuery=false;dummy.Size=Vector3.new(1.8,2.4,.9);dummy.Position=shop.ShopFloor.Position+Vector3.new(i*3,2.9,-2);dummy.Color=Color3.fromRGB(unpack(staff.Color));dummy.Parent=s.scene
    local head=Instance.new("Part");head.Shape=Enum.PartType.Ball;head.Size=Vector3.new(1.3,1.3,1.3);head.Anchored=true;head.CanCollide=false;head.CanQuery=false;head.Position=dummy.Position+Vector3.new(0,1.9,0);head.Color=Color3.fromRGB(220,183,146);head.Parent=s.scene
    Renderer.StaffGear(nil,CFrame.new(dummy.Position-Vector3.new(0,2.3,0)),staff,s.scene) -- same gear the employees wear
   end
  end
  -- Crew outfits: copies of the player's own avatar wearing the real apron (local only, removed with the scene).
  local char=player.Character
  if #crews>0 and char and char:FindFirstChild("HumanoidRootPart") then
   local floor=shop.ShopFloor
   for i,crew in crews do
    local was=char.Archivable;char.Archivable=true;local copy=char:Clone();char.Archivable=was
    if copy then
     copy.Name="PreviewCrew"
     for _,v in copy:GetDescendants() do
      if v:IsA("Script") or v:IsA("LocalScript") or v.Name=="StyleCrewApron" or v:IsA("Tool") or v:IsA("Model") and v.Name=="MidnightHeldDish" then v:Destroy()
      elseif v:IsA("BasePart") then v.Anchored=true;v.CanCollide=false;v.CanQuery=false end
     end
     local hum=copy:FindFirstChildOfClass("Humanoid");local hrp=copy:FindFirstChild("HumanoidRootPart")
     if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
     local lift=hum and hum.RigType==Enum.HumanoidRigType.R6 and 3 or (hum and hum.HipHeight or 2)+(hrp and hrp.Size.Y/2 or 1)
     copy:PivotTo(CFrame.new(floor.Position+Vector3.new((i-(#crews+1)/2)*3.2,floor.Size.Y/2+lift,-2)))
     Renderer.CrewApron(copy,crew)
     copy.Parent=s.scene
    end
   end
  end
  if item.Kind=="ShopEffect" then
   -- Replay the real service celebration locally while the preview is open.
   local scene,counter=s.scene,shop.CounterTop
   task.spawn(function()
    while scene.Parent do Renderer.ServiceBurst(scene,counter.Position+Vector3.new(0,counter.Size.Y/2,0),item);task.wait(2.4) end
   end)
  end
 end
 previewTitle.Text=item and ("PREVIEW · "..item.Name) or "PHOTO MODE"
 previewHint.Text=item and "Only you see this preview. Nothing has been purchased." or "Drag orbit · Shift+drag pan · Wheel zoom · WASD/QE move · R reset"
 panel.Visible=false;dim.Visible=false;previewBar.Visible=true
 cameraAngle()
end
local cameraButtons={}
local function cameraButton(name,label,fn)
 local b=button(previewBar,label,0,0,116,36,fn);b.Name=name;table.insert(cameraButtons,b);return b
end
cameraButton("OrbitLeft","Orbit left",function() if previewState then previewState.angle-=15;cameraAngle() end end)
cameraButton("OrbitRight","Orbit right",function() if previewState then previewState.angle+=15;cameraAngle() end end)
cameraButton("TiltUp","Tilt up",function() if previewState then previewState.pitch+=8;cameraAngle() end end)
cameraButton("TiltDown","Tilt down",function() if previewState then previewState.pitch-=8;cameraAngle() end end)
cameraButton("ZoomIn","Zoom in",function() if previewState then previewState.distance*=.85;cameraAngle() end end)
cameraButton("ZoomOut","Zoom out",function() if previewState then previewState.distance/=.85;cameraAngle() end end)
cameraButton("PanLeft","Pan left",function() pan(65,0) end)
cameraButton("PanRight","Pan right",function() pan(-65,0) end)
cameraButton("RaiseFocus","Move up",function() if previewState then previewState.focus+=Vector3.new(0,2,0);cameraAngle() end end)
cameraButton("LowerFocus","Move down",function() if previewState then previewState.focus-=Vector3.new(0,2,0);cameraAngle() end end)
cameraButton("ResetCamera","Reset",resetCamera)
cameraButton("Back","Back",function() restore();open(currentTab) end)
local hideUi=button(previewBar,"Hide UI (5s)",608,10,160,34,function()
 local state=previewState;previewBar.Visible=false
 task.delay(5,function() if previewState==state and state then previewBar.Visible=true end end)
end,C.gold);hideUi.Name="HideUI"
close=function() restore();panel.Visible=false;dim.Visible=false end
local function command(action,id)
 if busy then return end;busy=true;message.Text="Working…"
 local ok,result=pcall(function() return network.Command:InvokeServer(action,id) end)
 message.Text=ok and result.Message or "Connection interrupted. Try again."
 task.wait(.2);busy=false;refresh()
end
local function itemState(frame,action,owned,equipped,cost,currency)
 local badge=Instance.new("TextLabel");badge.Name="OwnershipBadge";badge.Size=UDim2.fromOffset(isPhone and 92 or 112,isPhone and 22 or 26);badge.Position=UDim2.fromOffset(cardWidth-(isPhone and 102 or 124),isPhone and 14 or 14)
 badge.Font=Enum.Font.BuilderSansBold;badge.TextSize=isPhone and 10 or 11;badge.BorderSizePixel=0
 badge.BackgroundColor3=equipped and Color3.fromRGB(29,105,76) or owned and Color3.fromRGB(38,64,85) or Color3.fromRGB(82,61,27)
 badge.TextColor3=C.white;badge.Text=equipped and "✓ EQUIPPED" or owned and "OWNED" or cost and (tostring(cost).." "..(currency or "GEMS")) or "PREMIUM PACK";badge.Parent=frame;round(badge)
 if action then
  action:SetAttribute("ItemState",equipped and "Equipped" or owned and "Owned" or "Unowned")
  if action.Active then
   action.BackgroundColor3=equipped and Color3.fromRGB(147,58,66) or owned and C.mint or C.gold
   action.TextColor3=equipped and C.white or C.bg
  end
 end
end
local function priceButton(parent,item,x,y,w,pack)
 local id=pack and item.PassId or item.ProductId
 local configured=snapshot and not snapshot.Sandbox and id and id>0
 local owned=pack and snapshot.Style.PacksOwned[item.Id]
 local testing=Run:IsStudio() and Config.EnableStudioTesting and snapshot.Sandbox
 local label=owned and "Owned" or testing and "Test unlock (free)" or configured and (prices[item.Id] and "Buy · "..prices[item.Id] or "Loading price…") or "Coming soon"
 local b=button(parent,label,x,y,w,40,function() command(testing and (pack and "StyleTestPack" or "StyleTestGems") or (pack and "StylePack" or "Topup"),item.Id) end,C.gold,(configured or testing) and not owned)
 if configured and not prices[item.Id] then
  task.spawn(function()
   local ok,info=pcall(function() return Marketplace:GetProductInfoAsync(id,pack and Enum.InfoType.GamePass or Enum.InfoType.Product) end)
   if ok and info.IsForSale and info.PriceInRobux then prices[item.Id]=tostring(info.PriceInRobux).." Robux";if b.Parent then b.Text="Buy · "..prices[item.Id] end
   elseif b.Parent then b.Text="Unavailable";b.Active=false end
  end)
 end
end
local function card(item)
 local f=Instance.new("Frame");f.Name=item.Id;f:SetAttribute("StyleCard",true);f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=content;round(f)
 thumbnail(f,item,cardWidth-24)
 local prefix=item.CharacterItem and "Your character · " or item.Kind=="StaffStyle" and "NPC staff · " or item.Kind=="TeamStyle" and "Player crew · " or item.Season and "Festival theme · " or ""
 if isPhone then
  fit(text(f,item.Name,12,PHONE_THUMB+16,cardWidth-24,20,15),15)
  fit(text(f,prefix..(item.Description or ""),12,PHONE_THUMB+38,cardWidth-24,PHONE_BUTTON_Y-PHONE_THUMB-42,12,C.muted),12).TextYAlignment=Enum.TextYAlignment.Top
  return f
 end
 text(f,item.Name,12,134,cardWidth-24,28,18)
 text(f,prefix..(item.Description or ""),12,165,cardWidth-24,62,isCompact and 16 or 14,C.muted)
 return f
end
local function renderClassicItems()
  local items={}
  for _,item in snapshot.Items or {} do table.insert(items,item) end
  for _,item in snapshot.Premium or {} do if true then table.insert(items,item) end end
  for _,item in items do
   local group=item.Kind=="Theme" and "Themes" or lookKinds[item.Kind] and "MyLook" or "Effects"
   if currentTab~="Classic" and group~=currentTab then continue end
   local thumb=table.clone(item);thumb.CharacterItem=item.Kind=="Uniform" or item.Kind=="Effect" or item.Kind=="Emote"
   thumb.Color=thumb.Color or {255,200,102};thumb.Accent=thumb.Color
   thumb.Kind=item.Kind=="Uniform" and "PlayerLook" or (item.Kind=="Effect" or item.Kind=="Emote") and "ShopEffect" or (item.Kind=="Hat" or item.Kind=="Glasses" or item.Kind=="Back") and "PlayerLook" or item.Kind
   thumb.CharacterItem=thumb.CharacterItem or thumb.Kind=="PlayerLook";thumb.Slot=item.Kind
   local f=card(thumb)
   local owned=snapshot.Owned[item.Id]
   local equipped=snapshot.Equipped[item.Kind]==item.Id
   local isTheme=item.Kind=="Theme"
   local half=(cardWidth-36)/2
   if isTheme then button(f,"Preview",12,238,half,40,function() preview(classicItem(item.Id)) end) end
   local price=item.Gems or item.Price or 0
   local currency=item.Gems and "Gems" or "Coins"
   local currencyLabel=item.Gems and "Premium Gems" or "Style Coins"
   local canAfford=(snapshot[currency] or 0)>=price
   local canEquip=not isTheme or snapshot.Owner
   local enabled=owned and canEquip or not owned and (canAfford or item.Gems~=nil)
   local label=owned and (equipped and "Unequip" or "Equip") or "Buy · "..tostring(price).." "..currencyLabel
   if owned and not canEquip then label="Owner only" elseif not owned and not canAfford then label=item.Gems and "Get Gems" or "Need "..price.." "..currencyLabel end
   local b=button(f,label,isTheme and 24+half or 12,238,isTheme and half or cardWidth-24,40,function() if not owned and item.Gems and not canAfford then currentTab="Gems";content.CanvasPosition=Vector2.zero;render() else command(owned and "Equip" or "Buy",item.Id) end end,C.gold,enabled==true)
   b.Name="ClassicAction";itemState(f,b,owned,equipped,price,currencyLabel:upper())
   if not owned and item.Gems and not canAfford then b.BackgroundColor3=Color3.fromRGB(155,119,229) end
  end

end
render=function()
 if not snapshot or not snapshot.Style then return end
 local scroll=content.CanvasPosition
 for _,f in content:GetChildren() do if f:IsA("GuiObject") then f:Destroy() end end
 heading.Text=(isPhone and "Shop · " or "")..(categoryLabels[currentTab] or "Shop")
 hint.Text=(categoryInfo[currentTab] or "Preview freely. Your collection stays with your account.")..(snapshot.Sandbox and "  •  Studio test: no Robux charged." or "")
 wallets.Coins.value.Text=tostring(snapshot.Coins);wallets.Gems.value.Text=tostring(snapshot.Gems)
 wallets.Coins.frame.Visible=currentTab~="Gems";wallets.Gems.frame.Visible=currentTab~="MyLook"
 walletLayout()
 for name,b in pairs(tabButtons) do
  local selected=name==currentTab
  b.Visible=not secondaryCategories[name] or showMoreStyles or selected
  b.NavigationLabel.Text=categoryLabels[name] or name
  if name=="More" then b.NavigationLabel.Text=showMoreStyles and "Fewer styles" or "More styles" end
  -- Same tab colors as the Kitchen menu (selected teal, Packs = SHOP gold-brown, GET GEMS purple).
  b:SetAttribute("Selected",selected);b.BackgroundColor3=selected and Color3.fromRGB(38,92,96) or name=="Gems" and Color3.fromRGB(77,51,121) or name=="Packs" and Color3.fromRGB(104,76,30) or C.panel
  b.NavigationLabel.TextColor3=selected and C.gold or C.white;b.NavigationIcon.BackgroundColor3=selected and C.gold or C.mint
  b.SelectionBar.Visible=selected;b.SelectionOutline.Transparency=selected and .15 or 1
 end
 local own=snapshot.Style.Owned;local eq=snapshot.Style.Equipped
 if currentTab=="Classic" then
  renderClassicItems()
 elseif currentTab=="Packs" then
  for _,pack in Catalog.Packs do
   local worth,back,have=0,0,0
   for _,id in pack.Items do local entry=Catalog.Find(id);local gems=entry and entry.Gems or 0
    worth+=gems;if own[id] then back+=gems;have+=1 end end
   local note="Worth "..worth.." Gems."
   if not snapshot.Style.PacksOwned[pack.Id] and back>0 then note..=" You own "..have.."/"..#pack.Items..": +"..back.." Gems back." end
   local shown=table.clone(pack);shown.Description=pack.Description.." "..note
   local f=card(shown)
   button(f,"Preview",12,238,(cardWidth-36)/2,40,function() preview(pack) end)
   if snapshot.Style.PacksOwned[pack.Id] then
    local active=true
    for _,id in pack.Items do local entry=Catalog.Find(id)
     if entry.Kind=="Decoration" then if snapshot.Style.DecorSlots[entry.Slot]~=id then active=false end
     elseif eq[entry.Kind]~=id then active=false end
    end
    local b=button(f,active and "✓ Equipped" or "Apply pack",24+(cardWidth-36)/2,238,(cardWidth-36)/2,40,function() command("StyleApplyPack",pack.Id) end,C.mint,snapshot.Owner and not active)
    itemState(f,b,true,active)
   else priceButton(f,pack,24+(cardWidth-36)/2,238,(cardWidth-36)/2,true);itemState(f,nil,false,false) end
  end
 elseif currentTab=="Gems" then
  for _,product in snapshot.Products do
   local f=card({Id=product.Id,Name=product.Name,Kind="ShopEffect",Color={184,160,246},Description="Optional Premium Gems buy special cosmetic items."})
   priceButton(f,product,12,238,cardWidth-24,false)
  end
 elseif currentTab=="Visit" then
  for _,shop in snapshot.Shops do if shop.Owner~="" then
   local f=card({Id="visit_"..shop.Id,Name=shop.Owner.."'s Kitchen",Description="Visit without joining or leaving your crew.",Kind="Theme",Color={39,72,85},Accent={112,232,197}})
   button(f,"Visit",12,238,(cardWidth-36)/2,40,function() command("StyleVisit",shop.Id);close() end)
   button(f,"Photo mode",24+(cardWidth-36)/2,238,(cardWidth-36)/2,40,function() preview(nil,shop.Id) end,C.gold)
  end end
 else
  for _,item in Catalog.Items do
   local category=kindTab[item.Kind]
   if category~=currentTab then continue end
   local f=card(item)
   local equipped=item.Kind=="Decoration" and snapshot.Style.DecorSlots[item.Slot]==item.Id or eq[item.Kind]==item.Id
   button(f,"Preview",12,238,(cardWidth-36)/2,40,function() preview(item) end)
   local currency=item.Coins~=nil and "Coins" or "Gems";local currencyLabel=currency=="Coins" and "Style Coins" or "Premium Gems"
   local price=item[currency];local affordable=(snapshot[currency] or 0)>=price
   local label=own[item.Id] and (equipped and (item.Kind=="Decoration" and "Remove" or "Unequip") or item.Kind=="Decoration" and "Place · "..item.Slot or "Equip") or not affordable and (currency=="Gems" and "Get Gems" or "Need "..price.." Style Coins") or "Buy · "..price.." "..currencyLabel
   local enabled=(own[item.Id] and snapshot.Owner or not own[item.Id] and (affordable or currency=="Gems"))==true
   local b=button(f,label,24+(cardWidth-36)/2,238,(cardWidth-36)/2,40,function()
    if not own[item.Id] and not affordable and currency=="Gems" then currentTab="Gems";content.CanvasPosition=Vector2.zero;render()
    elseif not own[item.Id] then command("StyleBuy",item.Id)
    elseif item.Kind=="Decoration" and equipped then command("StylePlace",item.Slot..":")
    else command("StyleEquip",item.Id) end
   end,C.gold,enabled)
   itemState(f,b,own[item.Id],equipped,price,currencyLabel:upper())
   b.Name="ItemAction_"..item.Id
   if own[item.Id] and not snapshot.Owner then b.Text="Owned · owner only"
   elseif not own[item.Id] and not affordable and currency=="Gems" then b.BackgroundColor3=Color3.fromRGB(155,119,229);b.TextColor3=C.bg end
  end
  if currentTab=="Outfits" then
   local f=card({Id="crew_option",Name="Your crew outfit",Description="Choose whether to wear the shop owner's team uniform.",Kind="ShopEffect",Color={112,232,197}})
   button(f,snapshot.Style.UseTeamStyle and "Team outfit: ON" or "Team outfit: OFF",12,238,cardWidth-24,40,function() command("StyleTeamOpt") end)
  end
  renderClassicItems()
 end
 content.CanvasPosition=scroll
end
local styleCache,styleCacheAt=nil,0
refresh=function(attempt)
 -- Static style catalog is cached; request it on first load and once a minute.
 local wantFull=styleCache==nil or os.clock()-styleCacheAt>60
 local ok,result=pcall(function() return network.Snapshot:InvokeServer(wantFull) end)
 if ok and result.Ready then
  local topKeys={"Items","Premium","Products","UpgradeCatalog","WorkerCatalog"}
  if result.Full and result.Style then
   styleCache={Style={Items=result.Style.Items,Packs=result.Style.Packs,Slots=result.Style.Slots},Top={}};styleCacheAt=os.clock()
   for _,k in topKeys do styleCache.Top[k]=result[k] end
  elseif styleCache and result.Style then
   for k,v in styleCache.Style do result.Style[k]=v end
   for k,v in styleCache.Top do result[k]=v end
  end
  snapshot=result;render();return
 end
 -- Server rate-limited this request: try again shortly instead of leaving the panel on "Loading".
 attempt=attempt or 0
 if ok and result.Retry and attempt<8 then task.delay(.25,function() if panel.Visible then refresh(attempt+1) end end);return end
 message.Text="Loading your collection…"
end
open=function(tab)
 local manage=player.PlayerGui:FindFirstChild("MidnightManagement")
 if manage then
  local root=manage:FindFirstChild("KitchenPanel");if root then root.Visible=false end
  local backdrop=manage:FindFirstChild("ManagementBackdrop");if backdrop then backdrop.Visible=false end
 end
 categoryUnlockAt=os.clock()+.3
 restore();tab=categoryAliases[tab] or tab;currentTab=table.find(categories,tab) and tab or "MyLook";content.CanvasPosition=Vector2.zero
 panel.Visible=true;dim.Visible=true;refresh()
end
for i,name in ipairs(categories) do
 local category=name
 local b=button(tabsFrame,categoryLabels[name] or name,0,0,100,44,function()
 if os.clock()<categoryUnlockAt then return end
 if category=="More" then showMoreStyles=not showMoreStyles;render();return end
 currentTab=category;content.CanvasPosition=Vector2.zero;message.Text="";render()
 end,C.panel)
 b.Name="Category_"..category;b.LayoutOrder=i;b.Text=""
 local badge=Instance.new("Frame");badge.Name="NavigationIcon";badge.Position=UDim2.fromOffset(10,5);badge.Size=UDim2.fromOffset(42,42);badge.BackgroundColor3=C.mint;badge.BackgroundTransparency=.78;badge.BorderSizePixel=0;badge.Parent=b;round(badge)
 local iconScale=Instance.new("UIScale");iconScale.Scale=.8;iconScale.Parent=badge
 local glyph=text(badge,categoryIcons[name] or "",0,0,42,42,26);glyph.Name="Glyph";glyph.TextXAlignment=Enum.TextXAlignment.Center;glyph.TextWrapped=false
 local navLabel=text(b,categoryLabels[name] or name,52,0,112,44,14,C.white);navLabel.Name="NavigationLabel"
 local bar=Instance.new("Frame");bar.Name="SelectionBar";bar.AnchorPoint=Vector2.new(0,.5);bar.Position=UDim2.new(0,1,.5,0);bar.Size=UDim2.fromOffset(4,28);bar.BackgroundColor3=C.gold;bar.BorderSizePixel=0;bar.Visible=false;bar.Parent=b;round(bar)
 local outline=Instance.new("UIStroke");outline.Name="SelectionOutline";outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;outline.Color=C.gold;outline.Thickness=1.5;outline.Transparency=1;outline.Parent=b
 tabButtons[name]=b
end
local closeButton=button(panel,"×",918,24,44,44,close,C.panel);closeButton.TextColor3=C.white;closeButton.TextSize=24
local backManageButton=button(panel,"‹  Kitchen",260,24,150,44,function()
 close()
 local event=player.PlayerGui:FindFirstChild("OpenMidnightManagement")
 if event then event:Fire("Overview") end
end,C.panel)
backManageButton.Name="BackToManage";backManageButton.TextColor3=C.white
local photoButton=button(panel,"Photo mode",790,598,170,40,function() preview(nil) end)
photoButton.Visible=false
local function resize()
 local size=workspace.CurrentCamera.ViewportSize
 local touchLandscape=UIS.TouchEnabled and size.X>size.Y and size.Y<600
 if touchLandscape then
  -- One top bar (title, Back, balance, close) leaves the rest for two-column cards.
  isCompact=true;isPhone=true
  local w,h=size.X-24,size.Y-24;panel.Size=UDim2.fromOffset(w,h);scale.Scale=1
  -- Roblox's own top-left buttons can overlap the panel on phones; start the header after them.
  local topbar=game:GetService("GuiService").TopbarInset
  local x=topbar.Height>0 and topbar.Min.X>0 and topbar.Min.X<size.X/2 and math.max(20,topbar.Min.X-12+8) or 20
  -- Same phone top bar as the Kitchen menu: tab heading, back, wallets, close.
  shopTitle.Visible=false;tagline.Visible=false;hint.Visible=false;heading.Visible=true
  heading.Position=UDim2.fromOffset(x,10);heading.Size=UDim2.fromOffset(math.max(120,w-444-x),36);heading.TextScaled=true
  local headingFit=heading:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint");headingFit.MaxTextSize=20;headingFit.MinTextSize=12;headingFit.Parent=heading
  backManageButton.Position=UDim2.fromOffset(w-438,6);backManageButton.Size=UDim2.fromOffset(110,44)
  photoButton.Position=UDim2.fromOffset(w-556,6);photoButton.Size=UDim2.fromOffset(110,44)
  walletLayout=function() placeWallets(w-320,88,6,82,44,22,15,18) end;walletLayout()
  tabsFrame.Position=UDim2.fromOffset(10,60);tabsFrame.Size=UDim2.fromOffset(118,h-66);tabLayout.Padding=UDim.new(0,5)
  for _,b in pairs(tabButtons) do b.Size=UDim2.fromOffset(108,40);b.NavigationIcon.Visible=false
   b.NavigationLabel.Position=UDim2.fromOffset(10,0);b.NavigationLabel.Size=UDim2.fromOffset(96,40)
  end
  local available=w-148
  local columns=available>=420 and 2 or 1
  content.Position=UDim2.fromOffset(138,60);content.Size=UDim2.fromOffset(available,h-86)
  grid.CellPadding=UDim2.fromOffset(8,8)
  cardWidth=math.floor((available-10-(columns-1)*8)/columns);grid.CellSize=UDim2.fromOffset(cardWidth,PHONE_CARD)
  closeButton.Position=UDim2.fromOffset(w-50,6);closeButton.Size=UDim2.fromOffset(44,44)
  message.Position=UDim2.fromOffset(138,h-26);message.Size=UDim2.fromOffset(available,22)
  if snapshot then render() end
  return
 end
 isPhone=false
 shopTitle.Visible=true;heading.TextScaled=false;heading.TextSize=23
 local headingFit=heading:FindFirstChildOfClass("UITextSizeConstraint");if headingFit then headingFit:Destroy() end
 shopTitle.Position=UDim2.fromOffset(22,16);tabLayout.Padding=UDim.new(0,7);grid.CellPadding=UDim2.fromOffset(12,12)
 local compact=size.X<720
 isCompact=compact
 local w=compact and 450 or 980;local h=compact and math.clamp(450*size.Y/math.max(size.X,1)-24,650,900) or 650
 panel.Size=UDim2.fromOffset(w,h);scale.Scale=math.min(1,(size.X-24)/w,(size.Y-24)/h)
 walletLayout=compact and function() placeWallets(16,142,64,134,44,28,18,22) end or function() placeWallets(418,158,24,150,44,28,18,22) end;walletLayout()
 tagline.Visible=not compact;heading.Visible=not compact;hint.Visible=not compact
 heading.Position=UDim2.fromOffset(210,111);heading.Size=UDim2.fromOffset(640,30);hint.Position=UDim2.fromOffset(210,145);hint.Size=UDim2.fromOffset(730,25)
 tabsFrame.Position=compact and UDim2.fromOffset(12,124) or UDim2.fromOffset(16,116);tabsFrame.Size=compact and UDim2.fromOffset(112,h-188) or UDim2.fromOffset(182,470)
 content.Position=compact and UDim2.fromOffset(136,124) or UDim2.fromOffset(210,185);content.Size=compact and UDim2.fromOffset(298,h-188) or UDim2.fromOffset(752,h-243)
 cardWidth=compact and 286 or 364;grid.CellSize=UDim2.fromOffset(cardWidth,compact and 314 or 292)
 for _,b in pairs(tabButtons) do
  b.Size=UDim2.fromOffset(compact and 104 or 170,compact and 56 or 44);b.NavigationIcon.Visible=not compact
  b.NavigationLabel.Position=UDim2.fromOffset(compact and 12 or 52,0);b.NavigationLabel.Size=UDim2.fromOffset(compact and 92 or 112,compact and 56 or 44)
 end
 closeButton.Position=UDim2.fromOffset(w-(compact and 70 or 62),compact and 8 or 24)
 closeButton.Size=UDim2.fromOffset(compact and 54 or 44,compact and 54 or 44)
 message.Position=compact and UDim2.fromOffset(136,h-58) or UDim2.fromOffset(22,h-44)
 message.Size=UDim2.fromOffset(compact and 298 or 740,compact and 34 or 32)
 backManageButton.Position=compact and UDim2.fromOffset(w-230,8) or UDim2.fromOffset(260,24)
 backManageButton.Size=UDim2.fromOffset(150,44)
 photoButton.Position=UDim2.fromOffset(w-(compact and 222 or 190),h-(compact and 68 or 52))
 photoButton.Size=UDim2.fromOffset(compact and 206 or 170,compact and 56 or 40)
 previewBar.Size=UDim2.fromOffset(compact and 450 or 780,compact and 344 or 168)
 previewScale.Scale=math.min(1,(size.X-24)/(compact and 450 or 780))
 previewTitle.Size=UDim2.fromOffset(compact and 260 or 570,25)
 previewHint.Size=UDim2.fromOffset(compact and 418 or 748,compact and 38 or 28)
 previewHint.TextSize=compact and 14 or 12
 hideUi.Position=UDim2.fromOffset(compact and 286 or 608,8)
 hideUi.Size=UDim2.fromOffset(compact and 148 or 160,compact and 32 or 34)
 local columns=compact and 3 or 6
 local gap=8;local bw=((compact and 450 or 780)-24-(columns-1)*gap)/columns
 for i,b in ipairs(cameraButtons) do
  b.Position=UDim2.fromOffset(12+((i-1)%columns)*(bw+gap),(compact and 84 or 76)+math.floor((i-1)/columns)*(compact and 64 or 44))
  b.Size=UDim2.fromOffset(bw,compact and 56 or 36)
 end
 if snapshot then render() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize);resize()
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(resize)
-- Backdrop clicks intentionally keep the menu open.
UIS.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then if previewState then restore();open(currentTab) else close() end end end)
local event=Instance.new("BindableEvent");event.Name="OpenStyleShop";event.Parent=player.PlayerGui;event.Event:Connect(open)
local closeEvent=Instance.new("BindableEvent");closeEvent.Name="CloseStyleShop";closeEvent.Parent=player.PlayerGui;closeEvent.Event:Connect(close)
local photoEvent=Instance.new("BindableEvent");photoEvent.Name="OpenKitchenPhoto";photoEvent.Parent=player.PlayerGui;photoEvent.Event:Connect(function(id) preview(nil,id) end)
player:GetAttributeChangedSignal("ShopId"):Connect(function() if previewState then restore() end end)
player.CharacterAdded:Connect(restore)
network.Notice.OnClientEvent:Connect(function(value) if panel.Visible then message.Text=value;task.delay(.3,refresh) end end)
local ding=game:GetService("SoundService"):WaitForChild("MK_Ding"):Clone();ding.Name="LocalStyleBell";ding.Volume=.22;ding.Parent=game:GetService("SoundService")
-- Decor animations described by the server (aquarium, speakers, mascots, signs) run on this client only.
task.spawn(function() Renderer.StartClientAnimations(workspace:WaitForChild("MidnightShops")) end)
RS.MidnightFeedback.OnClientEvent:Connect(function(cue,details)
 if cue=="StyleBurst" and type(details)=="table" then
  -- Serve celebration for any nearby shop, drawn locally.
  local shop=details.Shop;local item=Catalog.Find(details.Item)
  local counter=shop and shop.Parent and shop:FindFirstChild("CounterTop")
  local cam=workspace.CurrentCamera
  if item and counter and cam and (cam.CFrame.Position-counter.Position).Magnitude<160 then
   Renderer.ServiceBurst(shop,counter.Position+Vector3.new(0,counter.Size.Y/2,0),item)
  end
  return
 end
 if type(cue)=="string" and cue:sub(1,6)=="Style:" then
  local muted=false;local hud=player.PlayerGui:FindFirstChild("MidnightCityHUD")
  if hud then for _,b in hud:GetDescendants() do if b:IsA("TextButton") and b.Text:find("OFF",1,true) then muted=true end end end
  if not muted then ding.PlaybackSpeed=cue=="Style:serve_gold" and .9 or cue=="Style:serve_hearts" and 1.3 or 1.6;ding:Play() end
 end
end)

local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer
local network=RS:WaitForChild("MidnightNetwork")
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local gui=Instance.new("ScreenGui");gui.Name="MidnightManagement";gui.ResetOnSpawn=false;gui.DisplayOrder=20;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=player:WaitForChild("PlayerGui")
local C={bg=Color3.fromRGB(22,24,44),panel=Color3.fromRGB(36,40,68),mint=Color3.fromRGB(102,232,196),gold=Color3.fromRGB(255,203,92),white=Color3.fromRGB(245,246,255),muted=Color3.fromRGB(166,172,204),disabled=Color3.fromRGB(50,54,82)}
local tileWidth=364
local isCompact=false
-- Phone landscape: short two-column cards so several fit on screen at once.
local isPhone=false
-- Phone card buttons are 44 px tall, the minimum comfortable touch target.
local PHONE_TILE,PHONE_BUTTON_Y,PHONE_BUTTON_H=154,104,44
local function phoneView()
 local size=workspace.CurrentCamera.ViewportSize
 return UIS.TouchEnabled and size.X>size.Y and size.Y<600
end
local function corner(a) local v=Instance.new("UICorner");v.CornerRadius=UDim.new(0,14);v.Parent=a end
-- Soft light edge used on every window so panels read as clean floating cards.
local function outline(a) local s=Instance.new("UIStroke");s.Color=C.white;s.Transparency=.86;s.Thickness=1.5;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=a end
local function label(parent,str,x,y,w,h,size,color)
 local a=Instance.new("TextLabel");a.Position=UDim2.fromOffset(x,y);a.Size=UDim2.fromOffset(w,h);a.BackgroundTransparency=1;a.Text=str;a.TextSize=size or 17;a.Font=Enum.Font.BuilderSansBold;a.TextColor3=color or C.white;a.TextWrapped=true;a.TextXAlignment=Enum.TextXAlignment.Left;a.Parent=parent;return a
end
-- Shrinks long text to fit its box instead of overflowing small phone cards.
local function fit(a,maxSize,minSize)
 a.TextScaled=true
 local limit=a:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
 limit.MaxTextSize=maxSize;limit.MinTextSize=minSize or 9;limit.Parent=a
 return a
end
-- Button hierarchy (one look per role across the Kitchen, Upgrade and Mall windows):
--  primary   mint fill, dark text   - the main thing to do on a card
--  secondary indigo fill, white text - navigation, toggles, optional extras
--  warning   dark fill, gold outline - interrupts the shift, overwrites or removes something
-- Callers can still pass an explicit colour (close buttons, tabs); otherwise the label decides.
C.secondary=Color3.fromRGB(58,62,96)
local BUTTON_ROLE={
 ["Find a crew"]="secondary",["Visit"]="secondary",["Save / Load design"]="secondary",["Back to overview"]="secondary",
 ["Go to city spawn"]="secondary",["City spawn"]="secondary",["View quests"]="secondary",["Auto-load: ON"]="secondary",["Auto-load: OFF"]="secondary",
 ["Load saved design"]="secondary",["Test unlock (Studio)"]="secondary",["Restore theme menu"]="secondary",["Remove special"]="secondary",
 ["Replay training"]="secondary",["Restart training"]="secondary",["Toggle crew lock"]="secondary",["Unequip"]="secondary",
 ["Cancel delivery"]="warning",["Kick"]="warning",["Leave kitchen"]="warning",["Overwrite saved design"]="warning",
 ["Confirm overwrite"]="warning",["Confirm load design"]="warning",["Close shop"]="warning",["Tap again to close"]="warning",
}
local function applyButtonRole(a,role)
 if role=="secondary" then a.BackgroundColor3=C.secondary;a.TextColor3=C.white
 elseif role=="warning" then
  a.BackgroundColor3=C.panel;a.TextColor3=C.white
  local edge=a:FindFirstChild("RoleEdge") or Instance.new("UIStroke");edge.Name="RoleEdge";edge.Color=C.gold;edge.Thickness=1.5;edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;edge.Parent=a
 end
end
local function button(parent,str,x,y,w,h,fn,color)
 if parent:GetAttribute("ManagementTile") then
  local rowY,rowH=isPhone and PHONE_BUTTON_Y or isCompact and 150 or 144,isPhone and PHONE_BUTTON_H or isCompact and 56 or h
  if w==234 then w=tileWidth-24;y=rowY;h=rowH end
  if w==76 then local i=math.floor((x-10)/82);w=math.floor((tileWidth-40)/3);x=12+i*(w+8);y=rowY;h=isPhone and rowH or isCompact and 52 or h end
 end
 local a=Instance.new("TextButton");a.Position=UDim2.fromOffset(x,y);a.Size=UDim2.fromOffset(w,h);a.BorderSizePixel=0;a.BackgroundColor3=color or C.mint;a.TextColor3=C.bg;a.Text=str;a.Font=Enum.Font.BuilderSansBold;a.TextSize=14;a.AutoButtonColor=false;a.Parent=parent;corner(a)
 local role=BUTTON_ROLE[str];if role and color~=C.panel then applyButtonRole(a,role) end
 local base=a.BackgroundColor3
 a:SetAttribute("RestColor",base)
 local function restColor() return a:GetAttribute("RestColor") or base end
 a.MouseEnter:Connect(function() if a.Active then Tween:Create(a,TweenInfo.new(.12),{BackgroundColor3=restColor():Lerp(Color3.new(1,1,1),.12)}):Play() end end)
 a.MouseLeave:Connect(function() if a.Active then Tween:Create(a,TweenInfo.new(.12),{BackgroundColor3=restColor()}):Play() end end)
 a.Activated:Connect(function() if a.Active then fn() end end)
 if isPhone and parent:GetAttribute("ManagementTile") then fit(a,14) end
 return a
end
local function disabled(b,reason)
 b.Active=false;b.Selectable=false;b.BackgroundColor3=C.disabled;b.TextColor3=C.muted
 local edge=b:FindFirstChild("RoleEdge");if edge then edge:Destroy() end
 if reason then b.Text=reason end
end
local openButton=button(gui,"KITCHEN  [M]",16,0,158,46,function() end)
openButton.AnchorPoint=Vector2.new(0,1);openButton.Position=UDim2.new(0,16,1,-24)
openButton.Name="KitchenButton"
-- The Kitchen window now opens from the HUD ≡ menu (or the M key); this button stays as a hidden
-- anchor for older lookups and never shows.
openButton.Visible=false
local dim=Instance.new("TextButton");dim.Name="ManagementBackdrop";dim.Size=UDim2.fromScale(1,1);dim.BackgroundColor3=Color3.new();dim.BackgroundTransparency=.25;dim.Text="";dim.AutoButtonColor=false;dim.Active=true;dim.Visible=false;dim.Parent=gui
local panel=Instance.new("Frame");panel.Name="KitchenPanel";panel.Active=true;panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.fromOffset(980,650);panel.BackgroundColor3=C.bg;panel.BorderSizePixel=0;panel.Visible=false;panel.Parent=gui;corner(panel);outline(panel)
local scale=Instance.new("UIScale");scale.Parent=panel
local title=label(panel,"YOUR KITCHEN",22,16,310,30,24,C.white)
local tagline=label(panel,"Keep your kitchen running.",22,48,320,20,13,C.muted)
local wallets={}
-- Each balance is a centered symbol badge + amount (no caption), so it stays balanced at every size.
for i,spec in ipairs({{"Bank","$",C.gold,"Cash"},{"Coins","★",C.mint,"Style Coins"},{"Gems","◆",Color3.fromRGB(190,166,249),"Premium Gems"}}) do
 local f=Instance.new("Frame");f.Name="Wallet"..spec[1];f.Size=UDim2.fromOffset(150,65);f.Position=UDim2.fromOffset(426+(i-1)*164,17);f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=panel;corner(f)
 f:SetAttribute("Currency",spec[4])
 local row=Instance.new("UIListLayout");row.FillDirection=Enum.FillDirection.Horizontal;row.HorizontalAlignment=Enum.HorizontalAlignment.Center;row.VerticalAlignment=Enum.VerticalAlignment.Center;row.Padding=UDim.new(0,8);row.SortOrder=Enum.SortOrder.LayoutOrder;row.Parent=f
 local badge=Instance.new("TextLabel");badge.Name="Symbol";badge.Size=UDim2.fromOffset(30,30);badge.BackgroundColor3=spec[3];badge.BorderSizePixel=0;badge.Text=spec[2];badge.TextColor3=C.bg;badge.Font=Enum.Font.BuilderSansExtraBold;badge.TextSize=20;badge.LayoutOrder=1;badge.Parent=f
 local round=Instance.new("UICorner");round.CornerRadius=UDim.new(1,0);round.Parent=badge
 local value=label(f,"—",0,0,0,32,24,spec[3]);value.Name="Amount";value.LayoutOrder=2;value.AutomaticSize=Enum.AutomaticSize.X;value.TextWrapped=false
 wallets[spec[1]]={frame=f,value=value,badge=badge}
end
local nav=Instance.new("ScrollingFrame");nav.Name="Navigation";nav.BackgroundTransparency=1;nav.BorderSizePixel=0;nav.ScrollBarThickness=3;nav.AutomaticCanvasSize=Enum.AutomaticSize.Y;nav.CanvasSize=UDim2.new();nav.Parent=panel
local navLayout=Instance.new("UIListLayout");navLayout.Padding=UDim.new(0,7);navLayout.SortOrder=Enum.SortOrder.LayoutOrder;navLayout.Parent=nav
local navPadding=Instance.new("UIPadding");navPadding.PaddingTop=UDim.new(0,4);navPadding.PaddingBottom=UDim.new(0,4);navPadding.PaddingLeft=UDim.new(0,4);navPadding.PaddingRight=UDim.new(0,4);navPadding.Parent=nav
local heading=label(panel,"Kitchen overview",210,111,570,30,23,C.white)
local subtitle=label(panel,"Your next step, all in one place.",210,145,730,25,13,C.muted)
local message=label(panel,"",22,604,910,28,13,C.gold);message.Name="Feedback"
local content=Instance.new("ScrollingFrame");content.Name="Content";content.Position=UDim2.fromOffset(210,185);content.Size=UDim2.fromOffset(752,407);content.CanvasSize=UDim2.new();content.AutomaticCanvasSize=Enum.AutomaticSize.Y;content.BackgroundTransparency=1;content.BorderSizePixel=0;content.ScrollBarThickness=5;content.ScrollBarImageColor3=C.mint;content.Parent=panel
local layout=Instance.new("UIGridLayout");layout.CellSize=UDim2.fromOffset(364,190);layout.CellPadding=UDim2.fromOffset(12,12);layout.SortOrder=Enum.SortOrder.LayoutOrder;layout.Parent=content
local snapshot,currentTab,busy=nil,"Overview",false
local confirmSaveAction,confirmSaveUntil="",0
local confirmCloseUntil=0 -- second tap within 4 s closes a running shift (survives the 5 s refresh)
local tabs={}
local showMore=false
local showMyShop=false
local secondaryTabs={Travel=true,Journey=true}
local render,refresh,command,resize,renderUpgrade,refreshEmoteButton
local refreshQueued=false
local upgradeGui=Instance.new("ScreenGui");upgradeGui.Name="MidnightUpgrade";upgradeGui.ResetOnSpawn=false;upgradeGui.DisplayOrder=21;upgradeGui.IgnoreGuiInset=true;upgradeGui.Parent=player.PlayerGui
local upgradeDim=Instance.new("Frame");upgradeDim.Name="UpgradeBackdrop";upgradeDim.Size=UDim2.fromScale(1,1);upgradeDim.BackgroundColor3=Color3.new();upgradeDim.BackgroundTransparency=.25;upgradeDim.Visible=false;upgradeDim.Parent=upgradeGui
local upgradePanel=Instance.new("Frame");upgradePanel.Name="UpgradePanel";upgradePanel.AnchorPoint=Vector2.new(.5,.5);upgradePanel.Position=UDim2.fromScale(.5,.5);upgradePanel.BackgroundColor3=C.bg;upgradePanel.Visible=false;upgradePanel.Parent=upgradeGui;corner(upgradePanel);outline(upgradePanel)
local upgradeTitle=label(upgradePanel,"UPGRADE DESK",20,16,260,32,24,C.gold)
local upgradeFunds=label(upgradePanel,"",20,54,650,28,14,C.mint)
local upgradeMessage=label(upgradePanel,"",20,0,650,32,13,C.gold)
local upgradeContent=Instance.new("ScrollingFrame");upgradeContent.Name="Upgrades";upgradeContent.BackgroundTransparency=1;upgradeContent.BorderSizePixel=0;upgradeContent.ScrollBarThickness=5;upgradeContent.AutomaticCanvasSize=Enum.AutomaticSize.Y;upgradeContent.CanvasSize=UDim2.new();upgradeContent.Parent=upgradePanel
local upgradeLayout=Instance.new("UIGridLayout");upgradeLayout.CellPadding=UDim2.fromOffset(12,12);upgradeLayout.SortOrder=Enum.SortOrder.LayoutOrder;upgradeLayout.Parent=upgradeContent
local function closeUpgrade() upgradePanel.Visible=false;upgradeDim.Visible=false end
local upgradeClose=button(upgradePanel,"×",0,12,44,44,closeUpgrade,C.panel);upgradeClose.Name="CloseUpgrade"
upgradeClose.TextColor3=C.white;upgradeClose.TextSize=24
upgradePanel.Active=true;upgradeDim.Active=true
-- Mall supply counter: its own window, separate from the Kitchen menu.
local mallGui=Instance.new("ScreenGui");mallGui.Name="MidnightMall";mallGui.ResetOnSpawn=false;mallGui.DisplayOrder=21;mallGui.IgnoreGuiInset=true;mallGui.Parent=player.PlayerGui
local mallDim=Instance.new("Frame");mallDim.Name="MallBackdrop";mallDim.Size=UDim2.fromScale(1,1);mallDim.BackgroundColor3=Color3.new();mallDim.BackgroundTransparency=.25;mallDim.Active=true;mallDim.Visible=false;mallDim.Parent=mallGui
local mallPanel=Instance.new("Frame");mallPanel.Name="MallPanel";mallPanel.Active=true;mallPanel.AnchorPoint=Vector2.new(.5,.5);mallPanel.Position=UDim2.fromScale(.5,.5);mallPanel.BackgroundColor3=C.bg;mallPanel.Visible=false;mallPanel.Parent=mallGui;corner(mallPanel);outline(mallPanel)
local mallTitle=label(mallPanel,"MIDNIGHT MALL • SUPPLIES",20,16,520,32,24,C.gold)
local mallFunds=label(mallPanel,"",20,52,650,22,14,C.mint)
local mallHint=label(mallPanel,"",20,76,650,36,13,C.muted)
local mallMessage=label(mallPanel,"",20,0,650,32,13,C.gold);mallMessage.Name="Feedback"
local mallContent=Instance.new("ScrollingFrame");mallContent.Name="Crates";mallContent.BackgroundTransparency=1;mallContent.BorderSizePixel=0;mallContent.ScrollBarThickness=5;mallContent.ScrollBarImageColor3=C.mint;mallContent.AutomaticCanvasSize=Enum.AutomaticSize.Y;mallContent.CanvasSize=UDim2.new();mallContent.Parent=mallPanel
local mallLayout=Instance.new("UIGridLayout");mallLayout.CellPadding=UDim2.fromOffset(12,12);mallLayout.SortOrder=Enum.SortOrder.LayoutOrder;mallLayout.Parent=mallContent
local mallQty={}
local function closeStyleWindowEarly() local event=player.PlayerGui:FindFirstChild("CloseStyleShop");if event then event:Fire() end end
local renderMall
local function closeMall() mallPanel.Visible=false;mallDim.Visible=false end
local mallClose=button(mallPanel,"×",0,12,44,44,closeMall,C.panel);mallClose.Name="CloseMall"
mallClose.TextColor3=C.white;mallClose.TextSize=24
-- Left offset for a centred window's title so Roblox's own top-left buttons do not cover it on phones.
local function titleX(width,height,y)
 local view=workspace.CurrentCamera.ViewportSize
 local topbar=game:GetService("GuiService").TopbarInset
 local left,top=(view.X-width)/2,(view.Y-height)/2
 if topbar.Height>0 and topbar.Min.X>0 and topbar.Min.X<view.X/2 and top+y<topbar.Max.Y then return math.max(20,math.floor(topbar.Min.X-left+8)) end
 return 20
end
local function resizeMall()
 local view=workspace.CurrentCamera.ViewportSize
 local width,height=math.min(940,view.X-24),math.min(600,view.Y-24)
 local narrow=width<650
 local phone=phoneView()
 mallPanel.Size=UDim2.fromOffset(width,height);mallClose.Position=UDim2.fromOffset(width-(phone and 50 or 56),phone and 6 or 12)
 local tx=titleX(width,height,phone and 8 or 16)
 mallTitle.Position=UDim2.fromOffset(tx,phone and 8 or 16);mallTitle.Size=UDim2.fromOffset(width-70-tx,phone and 26 or 32);mallTitle.TextScaled=narrow or phone
 mallFunds.Position=UDim2.fromOffset(20,phone and 36 or 52);mallFunds.Size=UDim2.fromOffset(width-90,phone and 18 or 22);mallFunds.TextSize=phone and 13 or 14
 mallHint.Position=UDim2.fromOffset(20,phone and 56 or 76);mallHint.Size=UDim2.fromOffset(width-40,phone and 28 or 36);mallHint.TextSize=phone and 12 or 13
 mallMessage.Position=UDim2.fromOffset(20,height-(phone and 28 or 42));mallMessage.Size=UDim2.fromOffset(width-40,phone and 24 or 32)
 mallContent.Position=UDim2.fromOffset(20,phone and 88 or 118);mallContent.Size=UDim2.fromOffset(width-40,height-(phone and 118 or 166))
 mallLayout.CellPadding=UDim2.fromOffset(phone and 8 or 12,phone and 8 or 12)
 mallLayout.CellSize=UDim2.fromOffset(narrow and not phone and width-52 or math.floor((width-(phone and 62 or 64))/3),phone and 186 or 236)
 if renderMall and mallPanel.Visible then renderMall() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeMall);resizeMall()
local function resizeUpgrade()
 local view=workspace.CurrentCamera.ViewportSize
 local width,height=math.min(900,view.X-24),math.min(680,view.Y-24)
 local phone=phoneView()
 upgradePanel.Size=UDim2.fromOffset(width,height);upgradeClose.Position=UDim2.fromOffset(width-(phone and 50 or 56),phone and 6 or 12)
 upgradeTitle.Position=UDim2.fromOffset(titleX(width,height,phone and 8 or 16),phone and 8 or 16);upgradeTitle.TextSize=phone and 20 or 24
 upgradeFunds.Position=UDim2.fromOffset(20,phone and 38 or 54);upgradeFunds.Size=UDim2.fromOffset(width-(phone and 90 or 40),phone and 20 or 32);upgradeFunds.TextSize=phone and 13 or 14
 upgradeMessage.Position=UDim2.fromOffset(20,height-(phone and 28 or 42));upgradeMessage.Size=UDim2.fromOffset(width-40,phone and 24 or 32)
 upgradeContent.Position=UDim2.fromOffset(20,phone and 64 or 98);upgradeContent.Size=UDim2.fromOffset(width-40,height-(phone and 94 or 154))
 upgradeLayout.CellPadding=UDim2.fromOffset(phone and 8 or 12,phone and 8 or 12)
 upgradeLayout.CellSize=UDim2.fromOffset(width<650 and not phone and width-52 or math.floor((width-(phone and 58 or 64))/2),phone and 148 or 202)
 if renderUpgrade and upgradePanel.Visible then renderUpgrade() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resizeUpgrade);resizeUpgrade()
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(function() resizeMall();resizeUpgrade() end)
-- Re-render plan buttons when a shift opens or ends while the Upgrade window stays open.
task.spawn(function()
 local live=player:WaitForChild("MidnightState")
 live:GetAttributeChangedSignal("Phase"):Connect(function() if renderUpgrade and upgradePanel.Visible then renderUpgrade() end end)
end)
renderUpgrade=function()
 if not snapshot then return end
 local scroll=upgradeContent.CanvasPosition
 for _,v in upgradeContent:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end
 upgradeFunds.Text="$"..snapshot.Bank.."    •    Used only to run and upgrade this kitchen"
 local function card(titleText,description,actionText,callback,reason)
  local f=Instance.new("Frame");f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=upgradeContent;corner(f)
  local cell=upgradeLayout.CellSize
  local phone=cell.Y.Offset<200
  label(f,titleText,phone and 12 or 14,phone and 8 or 12,cell.X.Offset-28,phone and 24 or 30,phone and 16 or 19,C.white)
  local text=label(f,description,phone and 12 or 14,phone and 34 or 48,cell.X.Offset-28,phone and 58 or 76,13,C.muted)
  if phone then fit(text,13);text.TextYAlignment=Enum.TextYAlignment.Top end
  local b=button(f,actionText,phone and 12 or 14,phone and cell.Y.Offset-48 or 144,cell.X.Offset-(phone and 24 or 28),phone and 38 or 42,callback,C.mint)
  if reason then b.Active=false;b.Text=reason;b.BackgroundColor3=C.disabled;b.TextColor3=C.muted end
 end
 for _,item in ipairs(snapshot.UpgradeCatalog or {}) do
  local level=snapshot.Upgrades[item.Id] or 0;local cost=item.Price*(level+1)
  local reason=level>=item.Max and "Fully upgraded" or not snapshot.Owner and "Owner only" or snapshot.Bank<cost and ("Need $"..cost) or nil
  card(item.Name.."  •  Tier "..level.." of "..item.Max,item.Description,"$"..cost.." • Upgrade",function() command("Upgrade",item.Id) end,reason)
 end
 local journey=snapshot.Journey
 if journey then
  -- Mirrors the server rule (no plan change while Playing/Closed) so options look disabled before a click.
  local live=player:FindFirstChild("MidnightState");local phase=live and live:GetAttribute("Phase")
  local midShift=phase=="Playing" or phase=="Closed"
  for _,plan in ipairs(journey.Plans or {}) do
   local selected=journey.KitchenPlan==plan.Id
   local reason=selected and "SELECTED" or not snapshot.Owner and "Owner only" or midShift and "Change after this shift" or nil
   card(plan.Icon.."  "..plan.Name,plan.Description,selected and "Selected" or "Choose for next shift",function() command("KitchenPlan",plan.Id) end,reason)
  end
 end
 upgradeContent.CanvasPosition=scroll
end
-- Icons are centered emoji on a soft tinted badge: symmetric at every size and easy to read.
local iconEmoji={Save="💾",["♙"]="🤝",["✓"]="✅",["✦"]="⭐",["↑"]="📈",["☀"]="🌆",["▦"]="🛍️",["♪"]="🎵",["♦"]="💎",["⌂"]="🏪",["…"]="⋯",
 Home="🏠",Bus="🚌",Chef="🍳",Waiter="🍽️",Technician="🔧",Food="🥡",FoodNoodles="🍜",FoodRice="🍛",FoodTea="🧋"}
local function icon(parent,symbol,color)
 local badge=Instance.new("Frame");badge.Size=UDim2.fromOffset(42,42);badge.BackgroundColor3=color or C.mint;badge.BackgroundTransparency=.78;badge.BorderSizePixel=0;badge.Parent=parent;corner(badge)
 local emoji=iconEmoji[symbol] or (type(symbol)=="string" and symbol:match("^Food") and "🥡")
 local glyph=label(badge,emoji or symbol,0,0,42,42,emoji and 26 or 18,color or C.mint);glyph.Name="Glyph"
 glyph.TextXAlignment=Enum.TextXAlignment.Center;glyph.TextYAlignment=Enum.TextYAlignment.Center;glyph.TextWrapped=false
 return badge
end
local function tile(titleText,description,symbol,color)
 local f=Instance.new("Frame");f.Name=titleText;f:SetAttribute("ManagementTile",true);f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=content;corner(f)
 local badge=icon(f,symbol,color);badge.Position=UDim2.fromOffset(14,14)
 if isPhone then
  badge.Position=UDim2.fromOffset(10,10);local s=Instance.new("UIScale");s.Scale=.76;s.Parent=badge
  fit(label(f,titleText,52,8,tileWidth-62,36,16,C.white),16,11)
  fit(label(f,description,12,48,tileWidth-24,52,13,C.muted),13).TextYAlignment=Enum.TextYAlignment.Top
  return f
 end
 label(f,titleText,70,12,tileWidth-84,46,18,C.white)
 label(f,description,14,68,tileWidth-28,64,isCompact and 16 or 14,C.muted)
 return f
end
local function describeReward(r)
 local parts={};if r and r.Coins then table.insert(parts,r.Coins.." Style Coins") end;if r and r.Gems then table.insert(parts,r.Gems.." Premium Gems") end
 return #parts>0 and table.concat(parts," + ") or "—"
end
local function duration(seconds)
 seconds=math.max(0,math.floor(seconds))
 if seconds>=86400 then return string.format("%dd %dh",seconds//86400,(seconds%86400)//3600) end
 return string.format("%dh %02dm",seconds//3600,(seconds%3600)//60)
end
local function questsReady(q)
 if not q then return 0 end
 local n=q.LoginClaimed and 0 or 1
 for _,row in q.Daily do if not row.Claimed and row.Progress>=row.Goal then n+=1 end end
 for _,row in q.Weekly do if not row.Claimed and row.Progress>=row.Goal then n+=1 end end
 return n
end
-- Courier card for city visitors (players without a kitchen).
local function courierTile()
 local job=snapshot.Courier
 if not job or not job.Eligible then return end
 local f=tile(job.Active and ("Courier • "..job.Food) or "City courier",job.Active and ("Carry this crate to "..job.Owner.."'s backroom bin (Kitchen "..job.ShopId.."). Reward: "..job.Reward.." Style Coins.") or ("Free crates at the mall supply counter. Deliver one to a kitchen that needs it and earn "..job.Reward.." Style Coins."),"Bus",C.gold)
 if job.Active then button(f,"Cancel delivery",12,130,234,34,function() command("CourierCancel") end)
 else
  local b=button(f,"Take a courier crate",12,130,234,34,function() command("CourierTake") end)
  if not job.NearMall then disabled(b,"Go to the mall supply counter") end
 end
end
local selectTab
-- New players should see co-op right away: invite friends from Roblox or browse open crews.
local function friendsTile(showBrowse)
 local mine;for _,shop in ipairs(snapshot.Shops or {}) do if shop.Id==snapshot.ShopId then mine=shop end end
 local open=0;for _,shop in ipairs(snapshot.Shops or {}) do if shop.Owner~="" and shop.Id~=snapshot.ShopId and not shop.Locked and shop.Count<4 then open+=1 end end
 local f=tile("Play with friends",(mine and ("Your crew: "..mine.Count.."/4. ") or "")..
  "Up to 4 players run one kitchen and everyone earns Style Coins. "..(open>0 and (open..(open==1 and " kitchen is" or " kitchens are").." hiring now.") or "Invite a friend to join you."),"♙",C.mint)
 f.Name="PlayWithFriends"
 local function invite()
  task.spawn(function()
   local Social=game:GetService("SocialService")
   local ok,can=pcall(function() return Social:CanSendGameInviteAsync(player) end)
   if ok and can then pcall(function() Social:PromptGameInvite(player) end) else message.Text="Invites are not available right now." end
  end)
 end
 if not showBrowse then button(f,"Invite friends",12,130,234,34,invite).Name="InviteFriends";return f end
 local half=(tileWidth-36)/2
 local rowY,rowH=isPhone and PHONE_BUTTON_Y or isCompact and 150 or 144,isPhone and PHONE_BUTTON_H or isCompact and 56 or 34
 local b=button(f,"Invite friends",12,rowY,half,rowH,invite);b.Name="InviteFriends"
 local crews=button(f,"Find a crew",24+half,rowY,half,rowH,function() selectTab("Co-op") end);crews.Name="FindCrew"
 return f
end
renderMall=function()
 if not snapshot then return end
 local scroll=mallContent.CanvasPosition
 for _,v in mallContent:GetChildren() do if v:IsA("GuiObject") then v:Destroy() end end
 local stock=snapshot.Supplies
 local cell=mallLayout.CellSize.X.Offset
 -- Phone cards are 186 tall: rows shift up and the icon shrinks.
 local phone=mallLayout.CellSize.Y.Offset<200
 local textX,bodyY,qtyY,buyY,rowH=phone and 50 or 68,phone and 46 or 64,phone and 96 or 132,phone and 138 or 182,phone and 36 or 38
 local function card(titleText,symbol,color)
  local f=Instance.new("Frame");f.Name=titleText;f.BackgroundColor3=C.panel;f.BorderSizePixel=0;f.Parent=mallContent;corner(f)
  local badge=icon(f,symbol,color);badge.Position=UDim2.fromOffset(phone and 10 or 14,phone and 10 or 14)
  if phone then local s=Instance.new("UIScale");s.Scale=.76;s.Parent=badge end
  local name=label(f,titleText,textX,phone and 8 or 12,cell-textX-14,phone and 20 or 24,phone and 15 or 18,C.white)
  if phone then fit(name,15,10) end
  return f
 end
 if not stock or snapshot.ShopId==0 then
  mallFunds.Text="Style Coins: "..snapshot.Coins
  mallHint.Text="Join or open a kitchen to buy supplies with Cash."
  local job=snapshot.Courier
  if job and job.Eligible then
   local f=card(job.Active and ("Courier • "..job.Food) or "City courier","Bus",C.gold)
   local about=label(f,job.Active and ("Carry this crate to "..job.Owner.."'s backroom (Kitchen "..job.ShopId..").") or ("Take a free crate to a kitchen that needs it and earn "..job.Reward.." Style Coins."),14,bodyY,cell-28,buyY-bodyY-8,14,C.muted);about.TextYAlignment=Enum.TextYAlignment.Top
   if phone then fit(about,13) end
   local b=button(f,job.Active and "Cancel delivery" or "Take a courier crate",14,buyY,cell-28,phone and rowH or 40,function() command(job.Active and "CourierCancel" or "CourierTake") end)
   if not job.Active and not job.NearMall then disabled(b,"Go to the supply counter") end
  end
  mallContent.CanvasPosition=scroll;return
 end
 local carry=stock.Carry
 local delivering=carry and carry.Mode=="Delivery"
 local carried=delivering and (carry.Crates or 1) or 0
 local limit=stock.TripLimit or 1
 local room=math.max(0,limit-carried)
 mallFunds.Text="$"..snapshot.Bank.."    •    Carrying "..carried.." of "..limit.." crates"
 mallHint.Text="1 crate = "..stock.Quantity.." refills • $"..stock.Price.." each. Every dish has separate stock; deliver purchases to any backroom shelf."
 for i,food in ipairs(stock.Foods) do
  local family=({"Noodles","Rice","Tea"})[(food.Index-1)%3+1]
  local f=card(food.Name,"Food"..family,Color3.fromRGB(unpack(food.Color)));f.LayoutOrder=i
  local levels=label(f,food.Unlocked and ("Backroom "..tostring(stock.Back[food.Id] or 0).." • Ready "..tostring(stock.Front[food.Id] or 0).." of "..stock.Capacity) or ("Unlocks at Lv. "..food.UnlockLevel),textX,phone and 28 or 36,cell-textX-14,phone and 16 or 18,12,C.muted)
  if phone then fit(levels,12) end
  local lines={}
  for _,dish in (stock.Dishes and stock.Dishes[food.Id]) or {} do
   table.insert(lines,dish.Unlocked and (dish.Name.." has its own stock") or ("Lv. "..dish.Level.." • "..dish.Name))
  end
  local used=label(f,"For: "..(#lines>0 and table.concat(lines,"\n       ") or "—"),14,bodyY,cell-28,qtyY-bodyY-6,13,C.white);used.TextYAlignment=Enum.TextYAlignment.Top
  if phone then fit(used,12) end
  local qty=math.clamp(mallQty[food.Id] or 1,1,math.max(1,room));mallQty[food.Id]=qty
  local minus=button(f,"−",14,qtyY,44,rowH,function() mallQty[food.Id]=math.max(1,qty-1);renderMall() end,C.disabled);minus.TextColor3=C.white;minus.TextSize=22
  local count=label(f,qty.." crate"..(qty>1 and "s" or ""),64,qtyY,cell-128,rowH,phone and 14 or 16,C.white);count.TextXAlignment=Enum.TextXAlignment.Center
  local plus=button(f,"+",cell-58,qtyY,44,rowH,function() mallQty[food.Id]=math.min(math.max(1,room),qty+1);renderMall() end,C.disabled);plus.TextColor3=C.white;plus.TextSize=22
  local total=qty*stock.Price
  local free=stock.Emergency and qty==1 and food.Unlocked
  local buy=button(f,free and "Free emergency crate" or ("Buy "..qty.." • $"..total),14,buyY,cell-28,phone and rowH or 40,function() command("BuySupplies",food.Id..":"..qty) end,free and C.gold or nil)
  if not food.Unlocked then disabled(buy,"Unlock at Lv. "..food.UnlockLevel)
  elseif not snapshot.Owner then disabled(buy,"Owner only")
  elseif not stock.NearMall then disabled(buy,"Go to the supply counter")
  elseif carry and not delivering then disabled(buy,"Refill your station crate first")
  elseif room<=0 then disabled(buy,"Hands full • deliver first")
  elseif snapshot.Bank<total and not free then disabled(buy,stock.Emergency and "Need $"..total.." • pick 1 crate for free" or "Need $"..total) end
 end
 if delivering then
  local items={}
  for _,food in ipairs(stock.Foods) do local n=carry.Items and carry.Items[food.Id] or (carry.Food==food.Id and carry.Quantity) or 0;if n>0 then table.insert(items,food.Name.." ×"..n) end end
  local f=card("Your delivery","▦",C.gold);f.LayoutOrder=10
  local list=label(f,table.concat(items,"\n").."\n\nTake the BUS back and drop everything at any backroom shelf.",14,bodyY,cell-28,mallLayout.CellSize.Y.Offset-bodyY-12,13,C.muted);list.TextYAlignment=Enum.TextYAlignment.Top
  if phone then fit(list,13) end
 end
 mallContent.CanvasPosition=scroll
end
local function openMall()
 closeUpgrade();closeStyleWindowEarly()
 panel.Visible=false;dim.Visible=false
 mallPanel.Visible=true;mallDim.Visible=true;mallMessage.Text="";mallContent.CanvasPosition=Vector2.zero
 refresh()
end
local function clear()
 for _,v in ipairs(content:GetChildren()) do if v:IsA("GuiObject") then v:Destroy() end end
end
local tabInfo={
 Journey={"Journey","↑","Your restaurant journey","Reputation, shift goals, house specials and training."},
 Quests={"Quests","✓","Daily quests & rewards","Login streak, daily and weekly goals. Resets at 00:00 UTC."},
 Ranks={"Ranks","✦","Leaderboards","Compare lifetime progress, best shifts and time attacks."},
 Saves={"Saves","Save","Your saved kitchen","One permanent design slot. Your progress always saves automatically."},
 Overview={"Overview","Home","Kitchen overview","A quick look at your shop and what to do next."},
 Staff={"Staff","Chef","Your team","Hire help with Cash. Choose jobs for your player crew."},
 ["Co-op"]={"Friends","♙","Play together","Join a kitchen or invite up to 3 friends to yours."},
 Travel={"Travel","Bus","Choose a destination","This menu is available only while you are standing at a BUS stop."},
 Store={"SHOP","▦","Make it yours","Themes, outfits and effects. Paid with Style Coins."},
 Robux={"GET GEMS","♦","Gem shop","Special styles use optional Premium Gems."},
 City={"City","☀","Around the city","City events, emotes and a quick trip home."},
 More={"More","…","More options","Rewards and restaurant progress."}
}
local function destination(name)
 if name=="Saves" then showMyShop=true;return "Overview" end
 if name=="Ranks" then return "Journey" end
 if name=="City" then return "Travel" end
 if name=="Stock" then return "Overview" end
 return name
end
function selectTab(name)
 closeUpgrade();closeMall()
 if name=="Overview" then showMyShop=false end
 name=destination(name)
 if name=="More" then showMore=not showMore;if snapshot then render() end;return end
 if name=="Store" or name=="Robux" then
  local event=player.PlayerGui:FindFirstChild("OpenStyleShop")
  if event then panel.Visible=false;dim.Visible=false;event:Fire(name=="Robux" and "Gems" or "MyLook");return end
 end
 if not tabInfo[name] then name="Overview" end
 confirmSaveAction="";confirmSaveUntil=0
 currentTab=name;content.CanvasPosition=Vector2.zero;message.Text=""
 if snapshot then render() else refresh() end
end
command=function(action,id)
 if busy then return end
 busy=true;local status=mallPanel.Visible and mallMessage or upgradePanel.Visible and upgradeMessage or message;status.Text="Working…"
 for _,root in {content,upgradeContent,mallContent} do for _,b in root:GetDescendants() do if b:IsA("TextButton") then b.Active=false end end end
 local ok,result=pcall(function() return network.Command:InvokeServer(action,id) end)
 status.Text=ok and result.Message or "Connection interrupted. Please try again."
 status.TextColor3=ok and result.Ok and C.mint or C.gold
 task.wait(.2);busy=false
 refresh()
end
local catalogKeys={"Items","Premium","Products","UpgradeCatalog","WorkerCatalog"}
local catalogCache,catalogAt=nil,0
refresh=function()
 -- Ask for the static catalogs only on first load and once a minute (prices can change remotely).
 local wantFull=catalogCache==nil or os.clock()-catalogAt>60
 local ok,result=pcall(function() return network.Snapshot:InvokeServer(wantFull) end)
 if ok and result.Ready then
  if result.Full then catalogCache={};catalogAt=os.clock();for _,k in catalogKeys do catalogCache[k]=result[k] end
  elseif catalogCache then for _,k in catalogKeys do result[k]=catalogCache[k] end end
 end
 if not ok or not result.Ready then
  if not snapshot then message.Text="Loading your kitchen…" end
  if ok and result.Retry and not refreshQueued then refreshQueued=true;task.delay(.25,function() refreshQueued=false;if panel.Visible then refresh() end end) end
  return
 end
 if message.Text=="Loading your kitchen…" then message.Text="" end
 snapshot=result;render();if upgradePanel.Visible then renderUpgrade() end;if mallPanel.Visible then renderMall() end
end
local function renderShopSaves()

  local save=snapshot.Saves
  if not save then tile("Loading saves","Please reopen this menu in a moment.","Save",C.gold)
  else
   local function confirm(action)
    if confirmSaveAction==action and os.clock()<confirmSaveUntil then
     confirmSaveAction="";confirmSaveUntil=0;command(action)
    else confirmSaveAction=action;confirmSaveUntil=os.clock()+12;render() end
   end
   local access=tile("Design Slot",save.Owned and "Owned forever. Save your shop's look and load it back anytime." or "Save your theme, decorations and equipped styles, then load them back anytime.","Save",C.gold)
   local buy=button(access,save.Owned and "PERMANENTLY OWNED" or "Unlock • "..save.GemPrice.." Premium Gems",12,130,234,34,function() command("SaveBuyGems") end)
   buy.Name="BuySaveSlot"
   if save.Owned then disabled(buy,"PERMANENTLY OWNED") elseif save.Gems<save.GemPrice then disabled(buy,"Need "..save.GemPrice.." Premium Gems") end
   local date=save.HasSave and os.date("!%d %b %Y • %H:%M UTC",save.SavedAt) or "Empty slot"
   local slot=tile(save.HasSave and save.ThemeName.." design" or "Your design slot",save.HasSave and date.."\nTheme, decorations and equipped styles." or "Save your current theme, decorations and equipped styles here.","Save",C.mint)
   local saveButton=button(slot,confirmSaveAction=="SaveDesign" and os.clock()<confirmSaveUntil and "Confirm overwrite" or save.HasSave and "Overwrite saved design" or "Save current design",12,130,234,34,function()
    if save.HasSave then confirm("SaveDesign") else command("SaveDesign") end
   end)
   saveButton.Name="SaveCurrentDesign"
   if not save.Owned then disabled(saveButton,"Unlock Design Slot first") elseif not snapshot.Owner then disabled(saveButton,"Your kitchen only") end
   local load=tile("Load your saved design","Close your shop first. Loading changes its look; money, stock, upgrades and employees keep their latest values.","Home",C.mint)
   local loadButton=button(load,confirmSaveAction=="LoadDesign" and os.clock()<confirmSaveUntil and "Confirm load design" or "Load saved design",12,130,234,34,function() confirm("LoadDesign") end)
   loadButton.Name="LoadSavedDesign"
   if not save.Owned then disabled(loadButton,"Unlock Design Slot first") elseif not save.HasSave then disabled(loadButton,"Save a design first") elseif not snapshot.Owner then disabled(loadButton,"Your kitchen only") elseif snapshot.Supplies and snapshot.Supplies.IsOpen then disabled(loadButton,"Close shop before loading") end
   local resume=tile("Next visit",save.AutoResume and "Your saved design loads automatically when you return." or "Return with your latest design. Your saved slot stays available.","Home",C.gold)
   local auto=button(resume,save.AutoResume and "Auto-load: ON" or "Auto-load: OFF",12,130,234,34,function() command("SaveAutoResume") end);auto.Name="ToggleSaveAutoResume"
   if not save.Owned or not save.HasSave or not snapshot.Owner then disabled(auto,"Save your design first") end
   tile("Progress stays safe","Cash, Style Coins, stock, upgrades, employees and level save automatically for every player. Loading a design never changes currency or supplies.","✓",C.mint)
   if save.TestEnabled then
    local test=tile("Studio test","No Robux charged. Saves last only until Stop; cloud saving needs a published game.","Save",C.gold)
    local testButton=button(test,"Test unlock (Studio)",12,130,234,34,function() command("SaveTestUnlock") end);testButton.Name="TestUnlockSaveSlot"
    if save.Owned then disabled(testButton,"Test access active") end
   end
  end

end
local function renderRanks()

  local r=snapshot.Ranks
  if not r then tile("Loading leaderboards","Please wait a moment.","✦",C.gold) else
   local function timeText(seconds)
    seconds=math.max(0,math.floor(seconds or 0));return seconds==0 and "No time yet" or string.format("%d:%02d",math.floor(seconds/60),seconds%60)
   end
   local fastest=timeText(r.MyFastestFive)
   tile("Your records",r.MyWeek.." served this week • "..r.MyAll.." all time\nBest shift: "..r.MyBestShift.." • Fastest 5 orders: "..fastest,"♙",C.mint)
   local function boardCard(title,rows,formatter,color)
    local f=tile(title,"","✦",color or C.gold)
    local lines={}
    for i,row in rows or {} do if i>7 then break end;table.insert(lines,(i<=3 and "★ " or "   ")..i..".  "..row.Name.."  •  "..formatter(row.Value)) end
    local list=label(f,#lines>0 and table.concat(lines,"\n") or "No meals served yet. Be the first!",14,isPhone and 46 or 64,tileWidth-28,isPhone and PHONE_TILE-54 or 118,13,C.white)
    if isPhone then fit(list,13) end
    list.TextYAlignment=Enum.TextYAlignment.Top
   end
   local number=function(value) return tostring(value) end
   boardCard("Global • this week",r.Weekly,number,C.gold)
   boardCard("Global • all time",r.AllTime,number,C.gold)
   boardCard("Global • best shift",r.BestShift,number,C.mint)
   boardCard("Global • fastest 5 orders",r.FastestFive,timeText,C.mint)
   local friends=r.Friends or {}
   if friends.Loading then tile("Friends records","Loading friend scores… Reopen or refresh this page in a moment.","♙",C.gold) end
   boardCard("Friends • best shift",friends.BestShift,number,C.mint)
   boardCard("Friends • fastest 5 orders",friends.FastestFive,timeText,C.mint)
   if friends.Limited then tile("Friends board","Shows up to 20 friends per refresh to keep DataStore requests safe.","♙",C.muted) end
  end

end
render=function()
 if not snapshot then return end
 local scroll=content.CanvasPosition
 clear()
 for key,w in pairs(wallets) do w.value.Text=tostring(snapshot[key] or 0) end
 if refreshEmoteButton then refreshEmoteButton() end
 local showWallet={Bank=currentTab~="Travel" and currentTab~="Quests",Coins=currentTab=="Travel" or currentTab=="Quests",Gems=currentTab=="Quests" or (currentTab=="Overview" and showMyShop)}
 for key,w in pairs(wallets) do w.frame.Visible=showWallet[key]==true end
 local info=tabInfo[currentTab] or tabInfo.Overview;heading.Text=info[3];subtitle.Text=info[4]
 for name,b in pairs(tabs) do
  local selected=name==currentTab
  b.Visible=name=="Travel" and selected or (name~="Travel" and (not secondaryTabs[name] or showMore or selected))
  if name=="More" then b.NavigationLabel.Text=showMore and "Less options" or "More options" end
  local color=name=="Store" and Color3.fromRGB(104,76,30) or name=="Robux" and Color3.fromRGB(77,51,121) or selected and Color3.fromRGB(38,92,96) or C.panel
  b:SetAttribute("Selected",selected);b:SetAttribute("RestColor",color);b.BackgroundColor3=color
  b.SelectionBar.Visible=selected
  b.SelectionOutline.Transparency=selected and .15 or 1
  b.NavigationLabel.TextColor3=(selected or name=="Store") and C.gold or C.white
  b.NavigationIcon.BackgroundColor3=selected and C.gold or C.mint
 end
 if currentTab=="Overview" then
  if showMyShop then
   heading.Text="My shop";subtitle.Text="Save and load your shop design."
   local back=tile("My shop","Your progress saves automatically. This slot stores your shop design.","Save",C.gold)
   button(back,"Back to overview",12,130,234,34,function() showMyShop=false;render() end)
   renderShopSaves()
  else
  local supplies=snapshot.Supplies
  local inShop=snapshot.ShopId>0
  local isOpen=supplies and supplies.IsOpen
  local f=tile(inShop and (isOpen and "Open for business" or "Ready when you are") or "Start your own kitchen",inShop and (isOpen and "Your shift is running. Close temporarily to restock." or "Check ingredients, then open for customers.") or "Choose what you want to do next.","Home",C.mint)
  -- Closing a running shift is a secondary, two-tap action; opening stays the primary mint button.
  local closing=inShop and isOpen
  local armed=closing and os.clock()<confirmCloseUntil
  local b=button(f,closing and (armed and "Tap again to close" or "Close shop") or inShop and "Open shop" or "Open my kitchen",12,130,234,34,function()
   if closing and os.clock()>=confirmCloseUntil then
    confirmCloseUntil=os.clock()+4;render()
    task.delay(4.1,function() if snapshot and panel.Visible and confirmCloseUntil>0 and os.clock()>=confirmCloseUntil then confirmCloseUntil=0;render() end end)
    return
   end
   confirmCloseUntil=0
   command(inShop and "ToggleShop" or "Home")
  end)
  if inShop and not snapshot.Owner then disabled(b,"Only the owner can open / close") end
  friendsTile(true)
  if not inShop then
   local crew=tile("Join another crew","Walk to the green NOW HIRING sign beside any restaurant. You can join a different crew immediately.","♙",C.gold)
   button(crew,"Go to city spawn",12,130,234,34,function() command("Teleport") end)
  end
  local empty=0;local low=0
  if supplies then for _,food in ipairs(supplies.Foods) do if food.Unlocked then local n=supplies.Front[food.Id] or 0;if n==0 then empty+=1 elseif n<=2 then low+=1 end end end end
  local f2=tile("Check your supplies",(not inShop and "Join a kitchen to view ingredients." or empty>0 and (empty..(empty==1 and " dish is" or " dishes are").." out of ingredients. Refill before cooking.") or low>0 and (low..(low==1 and " dish is" or " dishes are").." running low.") or "All cooking stations have ingredients.")..(inShop and " Need more? Take the BUS to the MALL." or ""),"FoodNoodles",empty>0 and C.gold or C.mint)
  if inShop and supplies then
   local parts={};for _,food in ipairs(supplies.Foods) do if food.Unlocked then table.insert(parts,food.Name..": "..tostring(supplies.Front[food.Id] or 0).." ready, "..tostring(supplies.Back[food.Id] or 0).." in back") end end
   local levels=label(f2,table.concat(parts,"  •  "),12,isPhone and 100 or 138,tileWidth-24,isPhone and 44 or 42,12,C.white)
   if isPhone then fit(levels,12) end
  end
  local myShop=tile("My shop","Save or load your favorite shop design. Your money and progress stay current.","Save",C.gold)
  button(myShop,"Save / Load design",12,130,234,34,function() showMyShop=true;content.CanvasPosition=Vector2.zero;render() end)
  local ready=questsReady(snapshot.Quests)
  local f5=tile("Daily quests",ready>0 and (ready..(ready==1 and " reward" or " rewards").." ready to claim!") or ("Login streak day "..tostring(snapshot.Quests and snapshot.Quests.Streak or 1).."/7. Check today's goals."),"✓",ready>0 and C.gold or C.mint)
  button(f5,ready>0 and "Claim rewards" or "View quests",12,130,234,34,function() selectTab("Quests") end)
  if not inShop then courierTile() end
  end
 elseif currentTab=="Journey" then
  local j=snapshot.Journey
  if j then
   tile("★ "..j.Rank,tostring(j.Served).." lifetime orders • "..j.Perfect.." Perfect meals\nNext rank: "..j.Next.." orders. Higher ranks increase meal earnings.","↑",C.gold)
   local activePlan="Balanced";for _,plan in ipairs(j.Plans or {}) do if plan.Id==j.KitchenPlan then activePlan=plan.Name end end
   tile("Kitchen plan • "..activePlan,"Change between shifts at the backroom Upgrade Desk. Every plan has a real benefit and trade-off.","Chef",C.mint)
   local passport=j.Passport
   if passport then
    tile("Night Market Passport • "..passport.Count.." / "..passport.Total,"Collect stamps from skill, streaks, special guests and completed shifts. Every new stamp awards Style Coins.","✦",C.gold)
    for _,stamp in ipairs(passport.Stamps or {}) do
     tile((stamp.Owned and "✓ " or "🔒 ")..stamp.Icon.."  "..stamp.Name,stamp.Description.." • "..(stamp.Owned and "COLLECTED" or ("Reward: "..stamp.Coins.." Style Coins")),stamp.Owned and "✓" or "✦",stamp.Owned and C.mint or C.muted)
    end
   end
   tile("Menu • "..#j.Foods.." / 6 recipes","Start with 3 dishes. Unlock another at Lv. 2, 3 and 4. Set meals unlock at Lv. 2 after training: deliver food + a drink before the customer pays.","FoodNoodles",C.mint)
   local tierNames={"Corner Kitchen","Neighborhood Favorite","City Hotspot","Midnight Landmark","Kitchen Legend"}
   local needs={0,8,25,60,125}
   for i,name in tierNames do
    local reward=i==1 and "Your first kitchen." or i==2 and "House special selection. Buy Dining Area for seating." or i==3 and "Signature Chicken Rice + equipment trim." or i==4 and "Better meal earnings." or "Legend status + maximum rank earnings."
    tile((j.Level>=i and "✓ " or "")..name,needs[i].." served orders • "..reward,"↑",j.Level>=i and C.mint or C.gold)
   end
   local goals=j.Goals or {}
   for _,goal in {{"Manual","Serve meals yourself",3},{"Perfect","Cook Perfect meals",2},{"Refills","Refill front stock",2}} do
    tile(goal[2],math.min(goals[goal[1]] or 0,goal[3]).." of "..goal[3].." done this shift • +$60 once per goal.","✓",C.mint)
   end
   tile("Food reviews",j.Reviews>0 and string.format("%.1f / 5 stars • %d reviews",j.Rating,j.Reviews) or "Food reviewers visit after training. Timing and quick service matter.","✦",C.gold)
   local signature=tile("Signature Chicken Rice","Unlock at City Hotspot. Replace the middle menu dish with your signature grilled chicken rice.","FoodRice",C.gold)
   local special=button(signature,j.SignatureEnabled and "Restore theme menu" or "Add signature recipe",12,130,234,34,function() command("SignatureMenu") end)
   if not snapshot.Owner then disabled(special,"Owner only") elseif j.Level<3 then disabled(special,"Unlock at rank 3") end
   tile("Popularity "..tostring(j.Popularity or 0).."/100","Based on food reviews. Up to +10% meal value; a strong review starts a 60-second rush with faster arrivals and more parties.","✦",C.gold)
   local friendLevel=j.RegularLevel or 1;local count=j.RegularServed or 0
   local nextFriend=({3,8,15,15})[friendLevel]
   tile("Riley • Friendship ♥"..friendLevel,count.." meals served • "..(friendLevel>=4 and "MAX FRIENDSHIP" or "Next level at "..nextFriend).." • Regular bonus +"..(15+(friendLevel-1)*5).."%","♙",C.mint)
   if j.LastReview then tile("Last review • "..j.LastReview.Stars.."/5",j.LastReview.Reason,"✦",C.gold) end
   for i,id in (j.Menu or j.Foods) do
    local recipe=Recipes.Get(id)
    local card=tile(recipe.Name,j.FeatureSlot==i and "CURRENT HOUSE SPECIAL • +15% meal value." or ("Unlock at Lv. "..(recipe.UnlockLevel or 1).." • Feature for +15% value."),"Food"..({"Noodles","Rice","Tea"})[recipe.Slot],C.mint)
    local b=button(card,j.FeatureSlot==i and "Remove special" or "Feature this dish",12,130,234,34,function() command("FeatureDish",j.FeatureSlot==i and "0" or tostring(i)) end)
    if j.Level<(recipe.UnlockLevel or 1) then disabled(b,"Unlock at Lv. "..recipe.UnlockLevel) elseif not snapshot.Owner then disabled(b,"Owner only") elseif j.Level<2 then disabled(b,"Unlock at rank 2") end
   end
   if j.Level>=5 then
    local maxed=(j.NextStar or 0)==0
    tile("Legend Stars ★"..(j.Stars or 0).."/"..(j.MaxStars or 20),maxed and "All Legend Stars earned! Meals earn +"..((j.Stars or 0)*2).."%." or ("Next star at "..j.NextStar.." orders ("..j.Served.." now). Each star: +2% meal value, +$150 and 40 Style Coins."),"✦",C.gold)
   else
    tile("Legend Stars","Reach Kitchen Legend (125 orders) to start earning Legend Stars: +2% meal value each, up to 20.","✦",C.muted)
   end
   local lesson=tile("First shift training","Open > Cook > Timing > Serve > Upgrade. First completion awards 50 Style Coins.","Home",C.gold)
   button(lesson,j.TutorialStep>5 and "Replay training" or "Restart training",12,130,234,34,function() command("TutorialReplay") end)
  end
  renderRanks()
 elseif currentTab=="Saves" then
  renderShopSaves()
 elseif currentTab=="Store" or currentTab=="Robux" then
  local list=currentTab=="Store" and snapshot.Items or snapshot.Premium
  if currentTab=="Robux" then
   for _,item in ipairs(snapshot.Products) do
    local configured=not snapshot.Sandbox and item.ProductId>0
    local testing=game:GetService("RunService"):IsStudio() and snapshot.Sandbox and require(RS.MidnightStyle.MonetizationConfig).EnableStudioTesting
    local f=tile(item.Name,testing and "Free simulation. Resets after Stop; no Robux charged." or configured and "Complete payment in the Roblox prompt" or "Gem packs are coming soon.","♦",C.gold)
    button(f,testing and "Test buy (free)" or configured and "Buy with Robux" or "Coming soon",12,130,234,34,function() if testing then command("StyleTestGems",item.Id) elseif configured then command("Topup",item.Id) end end)
    if not configured and not testing then for _,b in f:GetChildren() do if b:IsA("TextButton") then disabled(b,"Coming soon") end end end
    if configured then
     task.spawn(function()
      local ok,info=pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(item.ProductId,Enum.InfoType.Product) end)
      if ok and f.Parent then local buttons=f:GetChildren();for _,b in ipairs(buttons) do if b:IsA("TextButton") then b.Text=tostring(info.PriceInRobux).." Robux" end end end
     end)
    end
   end
  end
  for _,item in ipairs(list) do
   local owned=snapshot.Owned[item.Id];local eq=snapshot.Equipped[item.Kind]==item.Id
   local currency=item.Gems and " Premium Gems" or " Style Coins"
   local f=tile(item.Name,item.Description,item.Kind=="Theme" and "▦" or item.Kind=="Uniform" and "♙" or item.Kind=="Effect" and "✦" or "♪",item.Color and Color3.fromRGB(unpack(item.Color)) or C.gold)
   local buyButton=button(f,owned and (eq and "Unequip" or "Equip") or tostring(item.Gems or item.Price)..currency,12,130,234,34,function() command(owned and "Equip" or "Buy",item.Id) end)
   if not owned and (item.Gems and snapshot.Gems or snapshot.Coins)<(item.Gems or item.Price) then disabled(buyButton,"Need "..tostring(item.Gems or item.Price)..currency) end
  end
 
elseif currentTab=="Travel" then
  local travel=snapshot.Travel
  if travel then
   local shopsById={}
   for _,shop in ipairs(snapshot.Shops or {}) do shopsById[shop.Id]=shop end
   local function stopDetails(stop)
    if stop.Id=="Mall" then return "MIDNIGHT MALL • SUPPLIES","Buy ingredient crates for your kitchen.",C.mint end
    local id=tonumber(stop.Id:match("^Shop(%d+)$"))
    local kitchen="Kitchen "..tostring(id or "")
    local shop=id and shopsById[id]
    if id==snapshot.ShopId then return "YOUR KITCHEN • "..kitchen,"This is your crew's kitchen.",C.mint end
    if shop and shop.Owner~="" then return shop.Owner.."'s Kitchen • "..kitchen,"Owned by "..shop.Owner.." • shared shuttles carry up to 4 riders.",C.gold end
    return "VACANT KITCHEN • "..kitchen,"No owner yet • you can open this kitchen from its hiring sign.",C.muted
   end
   local orderedStops={}
   for _,stop in ipairs(travel.Stops) do if stop.Id=="Mall" then table.insert(orderedStops,stop) end end
   for _,stop in ipairs(travel.Stops) do if stop.Id=="Shop"..tostring(snapshot.ShopId) then table.insert(orderedStops,stop) end end
   for _,stop in ipairs(travel.Stops) do if stop.Id~="Mall" and stop.Id~="Shop"..tostring(snapshot.ShopId) then table.insert(orderedStops,stop) end end
   local currentName
   for _,stop in ipairs(orderedStops) do if travel.Nearest==stop.Id and travel.AtStop then currentName=select(1,stopDetails(stop));break end end
   local shuttleText=travel.Riding and "You are riding. Ingredients can travel with you."
    or currentName and ("YOU ARE AT • "..currentName.."\nChoose below • "..travel.Fare.." Style Coins per rider")
    or "Stand at a BUS sign to choose a destination."
   tile("CITY SHUTTLE",shuttleText,"Bus",C.mint)
   for _,stop in ipairs(orderedStops) do
    local here=travel.Nearest==stop.Id and travel.AtStop
    local title,description,color=stopDetails(stop)
    local f=tile(title,here and "You are at this stop." or description,"Bus",color)
    local rideButton=button(f,here and "CURRENT STOP" or "Ride • "..travel.Fare.." Style Coins",12,130,234,34,function() if not here then command("Travel",stop.Id) end end)
    if here then disabled(rideButton,"You are here") elseif travel.Riding then disabled(rideButton,"On the way…") elseif not travel.AtStop then disabled(rideButton,"Go to a bus stop") elseif snapshot.Coins<travel.Fare then disabled(rideButton,"Need "..travel.Fare.." Style Coins") end
   end
  end
 elseif currentTab=="Staff" then
  for _,item in ipairs(snapshot.WorkerCatalog) do
   local hired=snapshot.Workers[item.Id]
   local descriptions={Chef="Cooks customer orders. Pick up the meal or let your waiter serve.",Waiter="Serves chef meals and offers alternatives for unavailable menus.",Technician="Fixes power, radio and shadow disturbances.",Stocker="Moves ingredients from backroom storage to the station with the lowest stock."}
   local f=tile(item.Name,descriptions[item.Id] or item.Description,item.Id,C.mint)
   local hireButton=button(f,hired and "EMPLOYED" or "Hire • $"..item.Price,12,130,234,34,function() if not hired then command("Hire",item.Id) end end)
   if hired then disabled(hireButton,"On your team") elseif not snapshot.Owner then disabled(hireButton,"Owner only") elseif snapshot.Bank<item.Price then disabled(hireButton,"Need $"..item.Price) end
  end
  for _,shop in ipairs(snapshot.Shops) do if shop.Id==snapshot.ShopId then
   for _,member in ipairs(shop.Members) do if member.Role~="Owner" then
    local roleInfo={Chef="Cooks 20% faster",Waiter="+10% on meals they serve",Technician="+$15 per repair"}
    local memberCard=tile(member.Name,member.Role.." • "..(roleInfo[member.Role] or "Earns Style Coins per successful order"),"♙",C.mint)
    -- Four buttons per row: three roles plus Kick (two taps to confirm).
    local gap=6;local bw=math.floor((tileWidth-24-gap*3)/4);local by=isPhone and PHONE_BUTTON_Y or isCompact and 150 or 144;local bh=isPhone and PHONE_BUTTON_H or isCompact and 52 or 34
    for i,spec in ipairs({{"Cook","Chef"},{"Serve","Waiter"},{"Repair","Technician"}}) do
     button(memberCard,spec[1],12+(i-1)*(bw+gap),by,bw,bh,function() command("Role",member.Id..":"..spec[2]) end)
    end
    local confirmUntil=0
    local kick
    kick=button(memberCard,"Kick",12+3*(bw+gap),by,bw,bh,function()
     if os.clock()>confirmUntil then
      confirmUntil=os.clock()+3;kick.Text="Sure?"
      task.delay(3,function() if kick.Parent and os.clock()>=confirmUntil then kick.Text="Kick" end end)
      return
     end
     confirmUntil=0;command("Kick",tostring(member.Id))
    end,Color3.fromRGB(236,124,106))
    kick.Name="KickMember"
    if not snapshot.Owner then disabled(kick,"Kick") end
   end end
  end end
  local f=tile("Player crew","New crew members apply at the green circle outside your restaurant. Every member earns Style Coins on successful orders.","2–4",C.gold)
  button(f,"Return to kitchen",12,130,234,34,function() command("Teleport") end)
 elseif currentTab=="Co-op" then
  friendsTile(false)
  if snapshot.ShopId==0 then local f=tile("Choose a crew","You are visiting the city. Join a kitchen below to start working.","2–4",C.gold) end
  for _,shop in ipairs(snapshot.Shops) do
   local members={};for _,p in ipairs(shop.Members) do table.insert(members,p.Name.." ("..p.Role..")") end
   local current=shop.Id==snapshot.ShopId
   local title=shop.Owner~="" and (shop.Owner.."'s kitchen") or "Vacant kitchen"
   local details="Kitchen "..shop.Id.." • "..shop.Count.."/4"
   if #members>0 then details=details.."\n"..table.concat(members,", ") end
   local f=tile(title,details,current and "✓" or "♙",C.mint)
   local joinButton=button(f,current and "Your crew" or shop.Locked and "Locked" or "Join crew",12,130,234,34,function() if not current then command("Join",shop.Id) end end)
   local half=(tileWidth-36)/2
   local rowY,rowH=isPhone and PHONE_BUTTON_Y or isCompact and 150 or 144,isPhone and PHONE_BUTTON_H or isCompact and 56 or 34
   joinButton.Size=UDim2.fromOffset(half,rowH);joinButton.Position=UDim2.fromOffset(12,rowY)
   local visit=button(f,"Visit",24+half,rowY,half,rowH,function() command("StyleVisit",shop.Id) end)
   if shop.Owner=="" then disabled(visit,"Vacant") end
   if current then disabled(joinButton,"Your kitchen") elseif shop.Owner=="" then disabled(joinButton,"No owner yet") elseif shop.Locked then disabled(joinButton,"Private crew") elseif shop.Count>=4 then disabled(joinButton,"Crew is full") end
  end
  if snapshot.ShopId>0 and not snapshot.Owner then
   local leave=tile("Leave crew","Return to the city without joining another shop.","2–4",C.gold)
   button(leave,"Leave kitchen",12,130,234,34,function() command("Leave") end)
  end
  local f=tile("Kitchen access",snapshot.Owner and "Lock your kitchen to keep the current crew." or "Return to your own kitchen when a plot is free.","⌂",C.gold)
  button(f,snapshot.Owner and "Toggle crew lock" or "Open my own kitchen",12,130,234,34,function() command(snapshot.Owner and "Lock" or "Home") end)
 elseif currentTab=="Quests" then
  local q=snapshot.Quests
  if not q then tile("Loading quests","Please wait a moment.","✓",C.gold) else
   local day=q.Streak or 1
   local login=tile("Login streak • Day "..day.." of 7","Today: "..describeReward(q.Login[day])..(day<7 and (" • Day 7: "..describeReward(q.Login[7])) or "").."\nMiss a day and the streak restarts.","✦",C.gold)
   local lb=button(login,q.LoginClaimed and "Claimed" or "Claim day "..day,12,130,234,34,function() command("LoginClaim") end)
   if q.LoginClaimed then disabled(lb,"Next reward in "..duration(q.DailyReset)) end
   for _,row in q.Daily do
    local f=tile(row.Text,"Done "..math.min(row.Progress,row.Goal).." of "..row.Goal.." • Reward: "..describeReward(row).."\nDaily • new quests in "..duration(q.DailyReset),"✓",C.mint)
    local b=button(f,"Claim reward",12,130,234,34,function() command("QuestClaim",tostring(row.Index)) end)
    if row.Claimed then disabled(b,"Claimed") elseif row.Progress<row.Goal then disabled(b,"In progress") end
   end
   for _,row in q.Weekly do
    local f=tile(row.Text,"Done "..math.min(row.Progress,row.Goal).." of "..row.Goal.." • Reward: "..describeReward(row).."\nWeekly • resets in "..duration(q.WeeklyReset),"✦",C.gold)
    local b=button(f,"Claim reward",12,130,234,34,function() command("QuestClaim",row.Id) end)
    if row.Claimed then disabled(b,"Claimed") elseif row.Progress<row.Goal then disabled(b,"In progress") end
   end
  end
 elseif currentTab=="Ranks" then
  renderRanks()
 elseif currentTab=="City" then
  local city=workspace:FindFirstChild("MidnightCity")
  local hour=city and city:GetAttribute("Hour") or 23
  local event=city and city:GetAttribute("Event") or "Quiet Night"
  local f=tile("City life",string.format("%02d:%02d • %s",math.floor(hour),math.floor((hour%1)*60),event),"☀",C.gold)
  button(f,snapshot.ShopId>0 and "Return to kitchen" or "City spawn",12,130,234,34,function() command("Teleport") end)
  tile("Population","Residents travel between homes, work, the market, clinic and park.","♙",C.mint)
  tile("City events","Lunch Rush adds 20% shop income. Bus arrivals bring visitors. Weather and time change.","✦",C.gold)
  local f2=tile("Emotes","Equip an emote from the store, then perform it here.","♪",C.mint)
  button(f2,"Perform emote",12,130,234,34,function() command("Emote") end)
  courierTile()

 end
 content.CanvasPosition=scroll
end
for i,name in ipairs({"Overview","Co-op","Staff","Quests","Store","Robux","More","Journey","Travel"}) do
 local info=tabInfo[name]
 local destination=name
 local b=button(nav,"",0,0,170,44,function() selectTab(destination) end,C.panel);b.Name="Nav_"..destination;b:SetAttribute("Destination",destination);b.LayoutOrder=i
 local badge=icon(b,info[2],C.mint);badge.Name="NavigationIcon";badge.Position=UDim2.fromOffset(10,5)
 local iconScale=Instance.new("UIScale");iconScale.Scale=.8;iconScale.Parent=badge
 local navLabel=label(b,info[1],52,0,112,44,14,C.white);navLabel.Name="NavigationLabel"
 local bar=Instance.new("Frame");bar.Name="SelectionBar";bar.AnchorPoint=Vector2.new(0,.5);bar.Position=UDim2.new(0,1,.5,0);bar.Size=UDim2.fromOffset(4,28);bar.BackgroundColor3=C.gold;bar.BorderSizePixel=0;bar.Visible=false;bar.Parent=b;corner(bar)
 local outline=Instance.new("UIStroke");outline.Name="SelectionOutline";outline.Color=C.gold;outline.Thickness=1.5;outline.Transparency=1;outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;outline.Parent=b
 tabs[name]=b
end
local function closeStyleWindow()
 local event=player.PlayerGui:FindFirstChild("CloseStyleShop");if event then event:Fire() end
end
local function toggle()
 closeUpgrade();closeMall()
 if not panel.Visible then closeStyleWindow() end
 panel.Visible=not panel.Visible;dim.Visible=panel.Visible
 if panel.Visible then refresh() end
end
local close=button(panel,"×",918,24,44,44,toggle,C.panel);close.TextColor3=C.white;close.TextSize=24
local reload=button(panel,"Refresh",856,119,104,34,refresh,C.panel);reload.TextColor3=C.muted
-- Emote shortcut: names the equipped emote and closes the menu first so the player can watch it.
-- With nothing equipped it opens My Look, where emotes are bought and equipped.
local emoteNames={emote_wave="Wave",emote_dance="Dance"}
local function equippedEmote() return snapshot and snapshot.Equipped and snapshot.Equipped.Emote or "" end
local characterAction=button(panel,"♪  Get emote",310,20,80,44,function()
 local emote=equippedEmote()
 if emote=="" then selectTab("Store");return end
 if panel.Visible then toggle() end
 command("Emote")
end,C.panel)
characterAction.Name="CharacterEmote";characterAction.TextColor3=C.white
refreshEmoteButton=function()
 local emote=equippedEmote()
 characterAction.Text=emote=="" and "♪  Get emote" or ("▶  "..(emoteNames[emote] or "Emote"))
 characterAction.TextColor3=emote=="" and C.mint or C.white
end
resize=function()
 local size=workspace.CurrentCamera.ViewportSize
 if phoneView() then
  -- The tab heading replaces the title in one top bar; cards use two short columns.
  isCompact=true;isPhone=true
  local width,height=size.X-24,size.Y-24;panel.Size=UDim2.fromOffset(width,height);scale.Scale=1
  title.Visible=false;tagline.Visible=false;subtitle.Visible=false
  close.Position=UDim2.fromOffset(width-50,6);close.Size=UDim2.fromOffset(44,44)
  for i,key in ipairs({"Bank","Coins","Gems"}) do local f=wallets[key].frame
   f.Position=UDim2.fromOffset(width-320+(i-1)*88,6);f.Size=UDim2.fromOffset(82,44)
   wallets[key].badge.Size=UDim2.fromOffset(22,22);wallets[key].badge.TextSize=15;wallets[key].value.TextSize=18
  end
  characterAction.Position=UDim2.fromOffset(width-438,6);characterAction.Size=UDim2.fromOffset(110,44)
  -- Roblox's own top-left buttons can overlap the panel on phones; start the heading after them.
  local topbar=game:GetService("GuiService").TopbarInset
  local headingX=topbar.Height>0 and topbar.Min.X>0 and topbar.Min.X<size.X/2 and math.max(16,topbar.Min.X-12+8) or 16
  heading.Position=UDim2.fromOffset(headingX,10);heading.Size=UDim2.fromOffset(math.max(120,width-444-headingX),36);fit(heading,20,12)
  nav.Position=UDim2.fromOffset(10,60);nav.Size=UDim2.fromOffset(118,height-66)
  nav.AutomaticCanvasSize=Enum.AutomaticSize.Y;nav.ScrollingDirection=Enum.ScrollingDirection.Y;navLayout.FillDirection=Enum.FillDirection.Vertical
  navLayout.Padding=UDim.new(0,5)
  for _,b in pairs(tabs) do b.Size=UDim2.fromOffset(108,44);b.NavigationIcon.Visible=false
   b.NavigationLabel.Position=UDim2.fromOffset(10,0);b.NavigationLabel.Size=UDim2.fromOffset(96,44)
  end
  local available=width-148
  local columns=available>=420 and 2 or 1
  tileWidth=math.floor((available-10-(columns-1)*8)/columns)
  layout.CellPadding=UDim2.fromOffset(8,8);layout.CellSize=UDim2.fromOffset(tileWidth,PHONE_TILE)
  content.Position=UDim2.fromOffset(138,60);content.Size=UDim2.fromOffset(available,height-86)
  message.Position=UDim2.fromOffset(138,height-26);message.Size=UDim2.fromOffset(available,22);reload.Visible=false
  if snapshot then render() end
  return
 end
 isPhone=false
 title.Visible=true;subtitle.Visible=true;heading.TextScaled=false;heading.TextSize=23
 local headingLimit=heading:FindFirstChildOfClass("UITextSizeConstraint");if headingLimit then headingLimit:Destroy() end
 characterAction.Size=UDim2.fromOffset(150,44);navLayout.Padding=UDim.new(0,7);layout.CellPadding=UDim2.fromOffset(12,12)
 title.Size=UDim2.fromOffset(380,32)
 local compact=size.X<720
 isCompact=compact
 local width=compact and 450 or 980
 local height=compact and math.clamp(450*size.Y/math.max(size.X,1)-24,620,900) or 650
 panel.Size=UDim2.fromOffset(width,height)
 scale.Scale=math.min(1,(size.X-24)/width,(size.Y-24)/height)
 -- Desktop: same row and height as the wallet boxes beside it.
 characterAction.Position=compact and UDim2.fromOffset(width-230,8) or UDim2.fromOffset(260,24)
 title.Position=UDim2.fromOffset(22,compact and 10 or 16)
 tagline.Visible=not compact
 close.Position=UDim2.fromOffset(width-(compact and 70 or 62),compact and 8 or 24)
 close.Size=UDim2.fromOffset(compact and 54 or 44,compact and 54 or 44)
 for i,key in ipairs({"Bank","Coins","Gems"}) do local f=wallets[key].frame
  -- Same 44-unit height and 8-unit gaps as the Emote and close buttons in the header row.
  f.Position=compact and UDim2.fromOffset(16+(i-1)*142,64) or UDim2.fromOffset(418+(i-1)*158,24)
  f.Size=UDim2.fromOffset(compact and 134 or 150,compact and 57 or 44)
  wallets[key].badge.Size=UDim2.fromOffset(28,28);wallets[key].badge.TextSize=18;wallets[key].value.TextSize=22
 end
 nav.Position=compact and UDim2.fromOffset(12,134) or UDim2.fromOffset(16,116)
 nav.Size=compact and UDim2.fromOffset(112,height-188) or UDim2.fromOffset(182,470)
 nav.AutomaticCanvasSize=Enum.AutomaticSize.Y
 nav.ScrollingDirection=Enum.ScrollingDirection.Y
 navLayout.FillDirection=Enum.FillDirection.Vertical
 for _,b in pairs(tabs) do
  b.Size=UDim2.fromOffset(compact and 104 or 170,compact and 56 or 44)
  b.NavigationIcon.Visible=not compact
  b.NavigationLabel.Position=UDim2.fromOffset(compact and 12 or 52,0)
  b.NavigationLabel.Size=UDim2.fromOffset(compact and 92 or 112,compact and 56 or 44)
 end
 heading.Position=compact and UDim2.fromOffset(136,134) or UDim2.fromOffset(210,111)
 heading.Size=UDim2.fromOffset(compact and 298 or 570,30)
 subtitle.Position=compact and UDim2.fromOffset(136,169) or UDim2.fromOffset(210,145)
 subtitle.Size=UDim2.fromOffset(compact and 298 or 730,38)
 tileWidth=compact and 286 or 364
 layout.CellSize=UDim2.fromOffset(tileWidth,compact and 214 or 190)
 content.Position=compact and UDim2.fromOffset(136,220) or UDim2.fromOffset(210,185)
 content.Size=compact and UDim2.fromOffset(298,height-274) or UDim2.fromOffset(752,407)
 message.Position=UDim2.fromOffset(22,height-44);message.Size=UDim2.fromOffset(width-44,32)
 reload.Visible=not compact
 if snapshot then render() end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize);resize()
openButton.Activated:Connect(toggle)
local function escapeWindows()
 if mallPanel.Visible then closeMall() elseif upgradePanel.Visible then closeUpgrade() elseif panel.Visible then toggle() end
end
UIS.InputBegan:Connect(function(input,processed)
 -- Roblox marks Escape as processed because it also opens the system menu.
 if input.KeyCode==Enum.KeyCode.Escape then escapeWindows();return end
 if processed then return end
 if input.KeyCode==Enum.KeyCode.M then toggle() end
end)
game:GetService("GuiService").MenuOpened:Connect(function() closeUpgrade();closeMall() end)
game:GetService("GuiService"):GetPropertyChangedSignal("TopbarInset"):Connect(function() resize() end)
network.Notice.OnClientEvent:Connect(function(text)
 if panel.Visible then message.Text=text end
 if upgradePanel.Visible then upgradeMessage.Text=text end
 if mallPanel.Visible then mallMessage.Text=text end
end)
player:GetAttributeChangedSignal("ShopId"):Connect(function() closeUpgrade();if mallPanel.Visible then refresh() end;if panel.Visible then task.wait(.3);refresh() end end)
local openEvent=Instance.new("BindableEvent");openEvent.Name="OpenMidnightManagement";openEvent.Parent=player.PlayerGui
openEvent.Event:Connect(function(tab)
 -- "Toggle" behaves like the M key (the HUD ≡ menu's KITCHEN item): keep the last tab.
 if tab=="Toggle" then if mallPanel.Visible or upgradePanel.Visible then escapeWindows() else toggle() end;return end
 closeUpgrade();closeMall();closeStyleWindow()
 if tab=="Upgrade" then tab="Overview" end
 currentTab=tab=="Classic" and "Store" or destination(tabInfo[tab] and tab or "Overview");content.CanvasPosition=Vector2.zero
 if not panel.Visible then toggle() else refresh() end
end)
task.spawn(function()
 while player:GetAttribute("ShopId")==nil do task.wait(.1) end
 if player:GetAttribute("ShopId")==0 then currentTab="Overview";if not panel.Visible then toggle() end end
end)
network:WaitForChild("OpenPanel").OnClientEvent:Connect(function(tab)
 if tab=="Upgrade" then
  closeStyleWindow();panel.Visible=false;dim.Visible=false
  upgradePanel.Visible=true;upgradeDim.Visible=true;upgradeMessage.Text="";upgradeContent.CanvasPosition=Vector2.zero
  refresh();return
 end
 if tab=="Mall" or tab=="Stock" then openMall();return end
 closeUpgrade();closeMall()
 if type(tab)=="string" and tab:sub(1,6)=="Photo:" then
  local event=player.PlayerGui:FindFirstChild("OpenKitchenPhoto");if event then panel.Visible=false;dim.Visible=false;event:Fire(tonumber(tab:sub(7))) end
  return
 end
 if tab=="Store" or tab=="Robux" then selectTab(tab);return end
 currentTab=destination(tabInfo[tab] and tab or "Overview");content.CanvasPosition=Vector2.zero
 if not panel.Visible then toggle() else refresh() end
end)
task.spawn(function()
 while gui.Parent do
  task.wait(mallPanel.Visible and 1 or 5)
  if (panel.Visible or upgradePanel.Visible or mallPanel.Visible) and not busy then refresh() end
  -- Walking away from the supply counter closes the mall window.
  if mallPanel.Visible and snapshot and not busy and not (snapshot.Supplies and snapshot.Supplies.NearMall) and not (snapshot.Courier and snapshot.Courier.NearMall) then closeMall() end
  if panel.Visible and currentTab=="Travel" and snapshot and snapshot.Travel and not snapshot.Travel.AtStop and not snapshot.Travel.Riding then panel.Visible=false;dim.Visible=false;currentTab="Overview" end
 end
end)
-- Walking away from the backroom Upgrade Desk closes its window.
local UpgradeDeskRange=14
task.spawn(function()
 while gui.Parent do
  task.wait(.3)
  if upgradePanel.Visible then
   local shops=workspace:FindFirstChild("MidnightShops")
   local shop=shops and shops:FindFirstChild("Shop"..tostring(player:GetAttribute("ShopId")))
   local desk=shop and shop:FindFirstChild("WorldActions") and shop.WorldActions:FindFirstChild("Upgrade")
   local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   if desk and root and (desk:GetPivot().Position-root.Position).Magnitude>UpgradeDeskRange then closeUpgrade() end
  end
 end
end)

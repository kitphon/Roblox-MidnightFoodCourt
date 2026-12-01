
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local SoundService=game:GetService("SoundService")
local CAS=game:GetService("ContextActionService")
local player=Players.LocalPlayer
-- Phones always play in landscape (either side); the HUD has no portrait layout.
-- Spawning copies StarterGui's Sensor value back, so re-apply whenever it changes.
do
 local gui=player:WaitForChild("PlayerGui")
 local function landscape() if gui.ScreenOrientation~=Enum.ScreenOrientation.LandscapeSensor then gui.ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor end end
 gui:GetPropertyChangedSignal("ScreenOrientation"):Connect(landscape);landscape()
end
local state=player:WaitForChild("MidnightState")
local icons=game.ReplicatedStorage:WaitForChild("MidnightIcons")
local Recipes=require(game.ReplicatedStorage:WaitForChild("MidnightStyle"):WaitForChild("RecipeCatalog"))
local StyleCatalog=require(game.ReplicatedStorage:WaitForChild("MidnightStyle"):WaitForChild("StyleCatalog"))
local shops=workspace:WaitForChild("MidnightShops")
repeat task.wait() until player:GetAttribute("ShopId")
local function selectedShop()
 local id=player:GetAttribute("ShopId")
 if id and id>0 then return shops:WaitForChild("Shop"..id) end
 return nil
end
local shop=selectedShop()
for _,name in ipairs({"NoodleStation","RiceStation","TeaStation","StartShift","Serve","FuseBox","Radio","Ward"}) do if shop then shop:WaitForChild(name) end end
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false);game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,game.CreatorType==Enum.CreatorType.User and player.UserId==game.CreatorId) end) -- chat stays hidden except for the owner, who uses /admin
local gui=Instance.new("ScreenGui");gui.Name="MidnightHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.Parent=player:WaitForChild("PlayerGui")
-- The HUD draws full-screen (no notch clipping) so the left cards can use part of the side margin;
-- this empty probe measures the device safe area, and the canvas stays centred inside it.
gui.ScreenInsets=Enum.ScreenInsets.None
local safeArea=Instance.new("ScreenGui");safeArea.Name="MidnightSafeAreaProbe";safeArea.ResetOnSpawn=false;safeArea.IgnoreGuiInset=true;safeArea.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets;safeArea.Parent=player.PlayerGui
local canvas=Instance.new("Frame");canvas.Size=UDim2.fromOffset(960,640);canvas.AnchorPoint=Vector2.new(.5,.5);canvas.Position=UDim2.fromScale(.5,.5);canvas.BackgroundTransparency=1;canvas.Parent=gui
local scale=Instance.new("UIScale");scale.Parent=canvas
-- Shared modern night palette (keep in sync with the other Midnight client scripts).
local C={bg=Color3.fromRGB(22,24,44),gold=Color3.fromRGB(255,203,92),mint=Color3.fromRGB(102,232,196),red=Color3.fromRGB(255,110,130),white=Color3.fromRGB(245,246,255),muted=Color3.fromRGB(166,172,204)}
local function rounded(o,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 18);c.Parent=o end
local function card(x,y,w,h)
 local f=Instance.new("Frame");f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.BackgroundColor3=C.bg;f.BackgroundTransparency=.12;f.BorderSizePixel=0;f.Parent=canvas;rounded(f)
 local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(255,255,255);stroke.Transparency=.86;stroke.Thickness=1.5;stroke.Parent=f;return f
end
local function text(parent,str,x,y,w,h,size,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h);t.Text=str;t.Font=Enum.Font.BuilderSansBold;t.TextColor3=color or C.white;t.TextSize=size or 18;t.Parent=parent;return t
end

local function icon(parent,key,x,y,w,h,foodZoom,nonFoodScale)
 local holder=Instance.new("Frame");holder.Position=UDim2.fromOffset(x,y);holder.Size=UDim2.fromOffset(w,h);holder.BackgroundTransparency=1;holder.Parent=parent
 local drawing=Instance.new("Frame");drawing.Size=UDim2.fromOffset(100,100);drawing.AnchorPoint=Vector2.new(.5,.5);drawing.Position=UDim2.fromScale(.5,.5);drawing.BackgroundTransparency=1;drawing.Parent=holder
 local s=Instance.new("UIScale");s.Scale=math.min(w,h)/100;s.Parent=drawing
 local last
 local function shape(px,py,sx,sy,color,r,rotation)
  local f=Instance.new("Frame");f.Position=UDim2.fromOffset(px,py);f.Size=UDim2.fromOffset(sx,sy);f.BackgroundColor3=color;f.BorderSizePixel=0;f.Rotation=rotation or 0;f.Parent=drawing;if r then rounded(f,r) end;return f
 end
 local cream=Color3.fromRGB(247,236,209)
 local orange=Color3.fromRGB(238,151,64)
 local dark=Color3.fromRGB(35,59,65)
 local function change(k)
  if last==k then return end;last=k
  for _,a in ipairs(drawing:GetChildren()) do if a:IsA("GuiObject") then a:Destroy() end end
  local recipe=Recipes.Get(k)
  s.Scale=math.min(w,h)/100*((not recipe and nonFoodScale) or 1)
  if recipe or (type(k)=="string" and k:match("^KIT_%d$")) then
   local template=icons:FindFirstChild(k)
   if template then
    local viewport=Instance.new("ViewportFrame");viewport.Name="RecipePreview";viewport.Size=UDim2.fromScale(1,1);viewport.BackgroundTransparency=1;viewport.Ambient=Color3.fromRGB(210,210,210);viewport.LightColor=Color3.fromRGB(255,237,213);viewport.Parent=drawing
    local world=Instance.new("WorldModel");world.Parent=viewport
    local model=template:Clone();model.Parent=world
    local cf,size=model:GetBoundingBox();local distance=math.max(size.X,size.Y,size.Z)*1.6/(foodZoom or 1)
    local camera=Instance.new("Camera");camera.FieldOfView=42;camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(1,.7,-1)*distance,cf.Position);camera.Parent=viewport;viewport.CurrentCamera=camera
   end
  elseif k=="BELL" then
   shape(23,24,54,56,C.gold,28);shape(17,59,66,15,C.gold,6);shape(12,77,76,8,dark,4);shape(43,14,14,13,cream,6)
   shape(7,27,4,17,C.gold,2,-25);shape(88,27,4,17,C.gold,2,25)
  elseif k=="FUSE" then
   shape(20,12,60,78,C.gold,12);shape(30,23,40,52,dark,7);shape(43,30,14,35,C.white,4,-15)
   shape(43,79,14,4,C.mint,2)
  elseif k=="RADIO" then
   shape(69,3,4,33,C.white,2,20);shape(12,29,76,58,Color3.fromRGB(71,144,154),12)
   shape(20,40,35,35,dark,18);shape(27,47,21,21,Color3.fromRGB(96,179,182),12)
   shape(65,40,12,12,C.gold,6);shape(62,62,18,4,C.white,2);shape(62,71,18,4,C.white,2)
  elseif k=="WARD" then
   shape(27,9,46,81,C.mint,7);shape(35,32,30,30,C.gold,4,45);shape(45,42,10,10,dark,3,45);shape(40,75,20,4,cream,2)
  elseif k=="COIN" then
   shape(16,14,68,73,Color3.fromRGB(213,141,40),36);shape(16,10,68,69,C.gold,35)
   shape(27,22,46,45,Color3.fromRGB(244,172,43),24);text(drawing,"$",25,19,50,52,36,cream)
  end
 end
 change(key);return change,holder
end
local function bar(parent,x,y,w,color)
 local back=Instance.new("Frame");back.Position=UDim2.fromOffset(x,y);back.Size=UDim2.fromOffset(w,8);back.BackgroundColor3=Color3.fromRGB(58,62,96);back.BorderSizePixel=0;back.Parent=parent;rounded(back,4)
 local fill=Instance.new("Frame");fill.Size=UDim2.fromScale(1,1);fill.BackgroundColor3=color;fill.BorderSizePixel=0;fill.Parent=back;rounded(fill,4);return fill
end
text(canvas,"MIDNIGHT",20,17,150,25,20,C.gold);text(canvas,"K I T C H E N",20,43,150,18,11,C.white)
-- Compact one-row top bar: time | cash | lives | level. The values are self-explanatory (clock,
-- coin, hearts), so the old captions are gone; MidnightGameplay fills the level column.
local STATS_W,STATS_H=490,54
local stats=card(235,16,STATS_W,STATS_H);stats.Name="TopStats"
local statsScale=Instance.new("UIScale");statsScale.Name="MobileReadabilityScale";statsScale.Parent=stats
local STAT_COLUMNS={{"Time",10,108},{"Cash",120,122},{"Lives",244,122},{"Level",368,112}}
local statColumns={}
for index,info in STAT_COLUMNS do
 local column=Instance.new("Frame");column.Name="Stat"..info[1];column.Position=UDim2.fromOffset(info[2],0);column.Size=UDim2.fromOffset(info[3],STATS_H);column.BackgroundTransparency=1;column.Parent=stats
 if index>1 then local line=Instance.new("Frame");line.Name="Divider";line.Position=UDim2.fromOffset(info[2]-2,12);line.Size=UDim2.fromOffset(1,STATS_H-24);line.BackgroundColor3=C.white;line.BackgroundTransparency=.85;line.BorderSizePixel=0;line.Parent=stats end
 statColumns[info[1]]=column
end
local STAT_VALUE=game:GetService("UserInputService").TouchEnabled and 30 or 26
local clock=text(statColumns.Time,"05:00",0,0,108,STATS_H,STAT_VALUE,C.gold);clock.Name="Clock"
local cashRow=Instance.new("Frame");cashRow.Size=UDim2.fromOffset(122,STATS_H);cashRow.BackgroundTransparency=1;cashRow.Parent=statColumns.Cash
local cashLayout=Instance.new("UIListLayout");cashLayout.FillDirection=Enum.FillDirection.Horizontal;cashLayout.HorizontalAlignment=Enum.HorizontalAlignment.Center;cashLayout.VerticalAlignment=Enum.VerticalAlignment.Center;cashLayout.Padding=UDim.new(0,4);cashLayout.Parent=cashRow
local _,coinHolder=icon(cashRow,"COIN",0,0,28,28);coinHolder.LayoutOrder=1
local cash=text(cashRow,"0",0,0,0,32,STAT_VALUE,C.gold);cash.Name="Cash";cash.LayoutOrder=2;cash.AutomaticSize=Enum.AutomaticSize.X
local hearts=text(statColumns.Lives,"♥♥♥♥♥",0,0,122,STATS_H,STAT_VALUE-4,C.red);hearts.Name="Lives"
local orderCard=card(18,118,148,190);orderCard.Name="OrderCard"
local orderScale=Instance.new("UIScale");orderScale.Name="SideCardScale";orderScale.Parent=orderCard
local orderTitle=text(orderCard,"ORDER",8,8,132,23,16,C.mint)
local changeOrder,orderIconHolder=icon(orderCard,"",2,33,144,104,1.1)
local changeSetFood,setFoodHolder=icon(orderCard,"",4,38,68,82,1.1)
local changeSetDrink,setDrinkHolder=icon(orderCard,"",76,38,68,82,1.1)
setFoodHolder.Name="SetMealFood";setDrinkHolder.Name="SetMealDrink"
setFoodHolder.Visible=false;setDrinkHolder.Visible=false
local orderDish=text(orderCard,"",6,140,136,19,12,C.white);orderDish.Name="DishName"
local patience=bar(orderCard,15,163,118,C.mint)
local customerBadge=text(orderCard,"",6,175,136,13,10,C.gold);customerBadge.Name="CustomerBadge"
-- Phones render the side cards at ~.76: touch text sizes keep the dish/badge lines at 12 px or more.
local SIDE_TEXT=game:GetService("UserInputService").TouchEnabled and 16 or 12
if SIDE_TEXT>12 then orderDish.TextSize=SIDE_TEXT;customerBadge.TextSize=SIDE_TEXT;customerBadge.Position=UDim2.fromOffset(6,171);customerBadge.Size=UDim2.fromOffset(136,18) end
local heldCard=card(794,118,148,190);heldCard.Name="CarryingCard"
local heldScale=Instance.new("UIScale");heldScale.Name="SideCardScale";heldScale.Parent=heldCard
local carryingTitle=text(heldCard,"CARRYING",8,8,132,23,16,C.gold)
local changeHeld,heldIconHolder=icon(heldCard,"",2,33,144,104)
local heldDish=text(heldCard,"",6,140,136,19,12,C.white);heldDish.Name="DishName"
local heldLabel=text(heldCard,"—",10,158,128,22,14,C.gold)
if SIDE_TEXT>12 then heldDish.TextSize=SIDE_TEXT;heldLabel.TextSize=SIDE_TEXT end
-- Throw away a wrong dish. Two taps (the first arms it) so a stray touch never wastes a good meal.
local discard=Instance.new("TextButton");discard.Name="DiscardHeld";discard.Position=UDim2.fromOffset(102,96);discard.Size=UDim2.fromOffset(42,42);discard.BackgroundColor3=Color3.fromRGB(70,40,58);discard.Text="🗑";discard.TextSize=22;discard.TextColor3=C.white;discard.Font=Enum.Font.BuilderSansBold;discard.AutoButtonColor=true;discard.Visible=false;discard.ZIndex=3;discard.Parent=heldCard;rounded(discard,21)
local discardStroke=Instance.new("UIStroke");discardStroke.Color=C.red;discardStroke.Thickness=1.5;discardStroke.Transparency=.35;discardStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;discardStroke.Parent=discard
local discardArmed=0
-- 58 canvas px on touch = 44 screen px at the phone side-card scale.
local DISCARD=SIDE_TEXT>12 and 58 or 42
local function resetDiscard() discardArmed=0;discard.Size=UDim2.fromOffset(DISCARD,DISCARD);discard.Position=UDim2.fromOffset(144-DISCARD,138-DISCARD);discard.Text="🗑";discard.TextSize=SIDE_TEXT>12 and 28 or 22 end
resetDiscard()
discard.Activated:Connect(function()
 if os.clock()-discardArmed>2.5 then
  discardArmed=os.clock();discard.Position=UDim2.fromOffset(6,138-DISCARD);discard.Size=UDim2.fromOffset(138,DISCARD);discard.Text="🗑 Tap again to discard";discard.TextSize=SIDE_TEXT>12 and 16 or 13
  local armedAt=discardArmed;task.delay(2.5,function() if discardArmed==armedAt then resetDiscard() end end)
  return
 end
 resetDiscard()
 task.spawn(function() pcall(function() game.ReplicatedStorage.MidnightNetwork.Command:InvokeServer("DiscardHeld") end) end)
end)
local taskCard=card(300,520,360,98);taskCard.Name="TaskCard"
local changeTask,taskIcon=icon(taskCard,"BELL",0,0,100,94,1.1,.85)
local taskLabel=text(taskCard,"START SHIFT",95,12,250,30,22,C.white)
local keyLabel=text(taskCard,"Go to the golden bell",95,46,250,42,14,C.gold);keyLabel.TextWrapped=true;keyLabel.TextYAlignment=Enum.TextYAlignment.Top
if game.UserInputService.TouchEnabled then keyLabel.TextSize=17 end
local action=Instance.new("TextButton");action.Size=UDim2.fromScale(1,1);action.Text="";action.BackgroundTransparency=1;action.Parent=taskCard
-- One bottom card: the training/lesson guide (logic in MidnightGameplay, published as GuideOn /
-- GuideTitle / GuideText / GuideSkippable attributes) renders here as a header line, and its
-- instruction replaces the hint line until the player is next to the target.
local TOUCH=game.UserInputService.TouchEnabled
local TASK_HEADER=TOUCH and 34 or 26
keyLabel.TextScaled=true
local keyFit=Instance.new("UITextSizeConstraint");keyFit.MaxTextSize=TOUCH and 17 or 14;keyFit.MinTextSize=TOUCH and 13 or 11;keyFit.Parent=keyLabel
local guideHeader=text(taskCard,"",14,6,332,TASK_HEADER-6,TOUCH and 17 or 14,C.gold);guideHeader.Name="GuideStep"
guideHeader.TextXAlignment=Enum.TextXAlignment.Left;guideHeader.Visible=false;guideHeader.TextScaled=true
local headerFit=Instance.new("UITextSizeConstraint");headerFit.MaxTextSize=TOUCH and 17 or 14;headerFit.MinTextSize=11;headerFit.Parent=guideHeader
-- Skip is a secondary two-tap action on a tab above the card's right corner, so a stray tap on
-- the card cannot throw away training; touch keeps a 44 px target after the phone scaling.
local SKIP_W,SKIP_H=TOUCH and 130 or 76,TOUCH and 62 or 26
local skipTraining=Instance.new("TextButton");skipTraining.Name="SkipTraining";skipTraining.Size=UDim2.fromOffset(SKIP_W,SKIP_H)
skipTraining.Position=UDim2.new(1,-SKIP_W,0,-SKIP_H-6);skipTraining.BackgroundColor3=Color3.fromRGB(58,62,96);skipTraining.TextColor3=C.white
skipTraining.Text="Skip";skipTraining.TextSize=TOUCH and 20 or 13;skipTraining.Font=Enum.Font.BuilderSansBold;skipTraining.BorderSizePixel=0;skipTraining.Visible=false;skipTraining.Parent=taskCard;rounded(skipTraining,10)
local skipArmed=0
skipTraining.Activated:Connect(function()
 local now=os.clock()
 if now-skipArmed<3 then
  skipArmed=0;skipTraining.Text="Skip"
  task.spawn(function() pcall(function() game.ReplicatedStorage.MidnightNetwork.Command:InvokeServer("TutorialSkip") end) end)
  return
 end
 skipArmed=now;skipTraining.Text="Sure? Tap again"
 task.delay(3,function() if skipArmed==now then skipArmed=0;skipTraining.Text="Skip" end end)
end)
local taskHeight=98
local cookingCard=card(300,435,360,65);cookingCard.Visible=false
local changeCooking=icon(cookingCard,"",0,0,72,62,1.1)
local cookingTitle=text(cookingCard,"COOKING",75,5,265,22,16,C.white)
local cookbar=bar(cookingCard,85,40,250,C.gold)
local eventCard=card(332,125,296,90);eventCard.Name="EventCard";eventCard.Visible=false
eventCard.AnchorPoint=Vector2.new(.5,0);eventCard.Position=UDim2.fromOffset(480,125)
local eventScale=Instance.new("UIScale");eventScale.Name="ReadabilityScale";eventScale.Parent=eventCard
local changeEvent=icon(eventCard,"FUSE",0,0,90,82)
local eventText=text(eventCard,"",85,10,205,36,21,C.red)
local eventbar=bar(eventCard,99,64,178,C.red)
local result=card(260,210,440,244);result.Name="ShiftResult";result.Visible=false
-- Centre anchor so the landscape-phone readability scale grows the panel around the screen middle.
result.AnchorPoint=Vector2.new(.5,.5);result.Position=UDim2.fromOffset(480,332)
local resultScale=Instance.new("UIScale");resultScale.Name="ReadabilityScale";resultScale.Parent=result
local resultDismissed=false
-- Centred between equal side insets so it never runs under the × close button (x 390); long titles shrink to fit.
local resultTitle=text(result,"",54,10,332,50,32,C.gold);resultTitle.Name="ResultTitle"
resultTitle.TextScaled=true;local resultTitleFit=Instance.new("UITextSizeConstraint");resultTitleFit.MaxTextSize=32;resultTitleFit.MinTextSize=20;resultTitleFit.Parent=resultTitle
local resultCash=text(result,"",20,62,400,40,26,C.mint)
local resultRecord=text(result,"",20,101,400,20,14,C.white);resultRecord.Name="ShiftRecord"
local resultGoal=text(result,"",20,124,400,24,16,C.gold);resultGoal.Name="NextGoal"
local resultNext=text(result,"Ring the bell to start a new shift",20,150,400,22,15,C.white);resultNext.Name="NextAction"
resultNext.TextScaled=true;local resultNextFit=Instance.new("UITextSizeConstraint");resultNextFit.MaxTextSize=15;resultNextFit.MinTextSize=11;resultNextFit.Parent=resultNext
local acknowledge=Instance.new("TextButton");acknowledge.Name="Acknowledge";acknowledge.Position=UDim2.fromOffset(120,180);acknowledge.Size=UDim2.fromOffset(200,42);acknowledge.BackgroundColor3=C.mint;acknowledge.TextColor3=C.bg;acknowledge.Text="PLAY ANOTHER SHIFT";acknowledge.TextSize=16;acknowledge.Font=Enum.Font.BuilderSansBold;acknowledge.BorderSizePixel=0;acknowledge.Parent=result;rounded(acknowledge,10)
-- Close button: the summary is informational, so players can dismiss it and start the next
-- shift later from the golden bell. 44 canvas px keeps a usable touch target after phone scaling.
local closeResult=Instance.new("TextButton");closeResult.Name="CloseResult";closeResult.Position=UDim2.fromOffset(390,6);closeResult.Size=UDim2.fromOffset(44,44);closeResult.BackgroundColor3=Color3.fromRGB(70,40,58);closeResult.TextColor3=C.white;closeResult.Text="×";closeResult.TextSize=24;closeResult.Font=Enum.Font.BuilderSansBold;closeResult.BorderSizePixel=0;closeResult.ZIndex=3;closeResult.Parent=result;rounded(closeResult,22)
local RESULT_AUTO_HIDE=15
local resultToken,resultWasVisible=0,false
local startingNext=false
closeResult.Activated:Connect(function() resultToken+=1;resultDismissed=true;result.Visible=false end)
-- Training step 5 with an affordable upgrade: the primary action closes the result so the
-- owner can follow the highlighted Upgrade Desk instead of starting another shift.
local function upgradeStepReady()
 return (state:GetAttribute("TutorialStep") or 1)==5 and state:GetAttribute("UpgradeAffordable")==true
  and player:GetAttribute("Role")=="Owner" and state:GetAttribute("ShiftOutcome")~="NoService"
end
acknowledge.Activated:Connect(function()
 if upgradeStepReady() then resultDismissed=true;result.Visible=false;return end
 if startingNext then return end;startingNext=true;acknowledge.Active=false;acknowledge.Text="STARTING…"
 task.spawn(function()
  local ok,response=pcall(function() return game.ReplicatedStorage.MidnightNetwork.Command:InvokeServer("ToggleShop") end)
  if not ok or not response or not response.Ok then
   resultNext.Text=ok and response and response.Message or "Could not start. Please try again."
   startingNext=false;acknowledge.Active=true
  end
 end)
end)
local muted=false
-- ≡ menu (top right): Kitchen, Music and Stock live here instead of three separate buttons.
-- Sizes are canvas px; the phone canvas renders at ~.6, so touch sizes keep 44 px+ targets.
local MENU_BUTTON=TOUCH and Vector2.new(78,74) or Vector2.new(54,48)
local MENU_ITEM_W,MENU_ITEM_H=TOUCH and 260 or 200,TOUCH and 76 or 44
local menuButton=Instance.new("TextButton");menuButton.Name="MenuButton";menuButton.Size=UDim2.fromOffset(MENU_BUTTON.X,MENU_BUTTON.Y)
menuButton.Position=UDim2.fromOffset(960-16-MENU_BUTTON.X,16);menuButton.BackgroundColor3=C.bg;menuButton.BackgroundTransparency=.12;menuButton.BorderSizePixel=0
menuButton.Text="≡";menuButton.TextColor3=C.white;menuButton.TextSize=TOUCH and 44 or 32;menuButton.Font=Enum.Font.BuilderSansBold;menuButton.AutoButtonColor=true;menuButton.ZIndex=5;menuButton.Parent=canvas;rounded(menuButton,14)
local menuButtonStroke=Instance.new("UIStroke");menuButtonStroke.Color=C.white;menuButtonStroke.Transparency=.86;menuButtonStroke.Thickness=1.5;menuButtonStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;menuButtonStroke.Parent=menuButton
-- Small dot on ≡ while stock is LOW (gold) or EMPTY (red), so the warning is not hidden in the menu.
local menuAlert=Instance.new("Frame");menuAlert.Name="StockAlert";menuAlert.AnchorPoint=Vector2.new(.5,.5);menuAlert.Position=UDim2.new(1,-6,0,6);menuAlert.Size=UDim2.fromOffset(TOUCH and 20 or 14,TOUCH and 20 or 14);menuAlert.BorderSizePixel=0;menuAlert.Visible=false;menuAlert.ZIndex=6;menuAlert.Parent=menuButton;rounded(menuAlert,10)
local menuAlertStroke=Instance.new("UIStroke");menuAlertStroke.Color=C.bg;menuAlertStroke.Thickness=2;menuAlertStroke.Parent=menuAlert
-- A transparent backdrop under the HUD canvas closes the open menu when the player taps empty screen.
local menuBackdrop=Instance.new("TextButton");menuBackdrop.Name="MenuBackdrop";menuBackdrop.Size=UDim2.fromScale(1,1);menuBackdrop.BackgroundTransparency=1;menuBackdrop.Text="";menuBackdrop.AutoButtonColor=false;menuBackdrop.Visible=false;menuBackdrop.ZIndex=0;menuBackdrop.Parent=gui
local menuPanel=Instance.new("Frame");menuPanel.Name="MenuPanel";menuPanel.AnchorPoint=Vector2.new(1,0);menuPanel.Size=UDim2.fromOffset(MENU_ITEM_W+16,8);menuPanel.BackgroundColor3=C.bg;menuPanel.BackgroundTransparency=.06;menuPanel.BorderSizePixel=0;menuPanel.Visible=false;menuPanel.ZIndex=5;menuPanel.Parent=canvas;rounded(menuPanel,16)
local menuPanelStroke=Instance.new("UIStroke");menuPanelStroke.Color=C.white;menuPanelStroke.Transparency=.8;menuPanelStroke.Thickness=1.5;menuPanelStroke.Parent=menuPanel
local menuPanelScale=Instance.new("UIScale");menuPanelScale.Name="MobileReadabilityScale";menuPanelScale.Parent=menuPanel
local menuButtonScale=Instance.new("UIScale");menuButtonScale.Name="MobileReadabilityScale";menuButtonScale.Parent=menuButton
local function menuItem(name,order)
 local b=Instance.new("TextButton");b.Name=name;b.LayoutOrder=order;b.Size=UDim2.fromOffset(MENU_ITEM_W,MENU_ITEM_H);b.BackgroundColor3=Color3.fromRGB(58,62,96);b.BorderSizePixel=0
 b.TextColor3=C.white;b.TextSize=TOUCH and 24 or 16;b.Font=Enum.Font.BuilderSansBold;b.TextXAlignment=Enum.TextXAlignment.Left;b.AutoButtonColor=true;b.ZIndex=6;b.Parent=menuPanel;rounded(b,10)
 local pad=Instance.new("UIPadding");pad.PaddingLeft=UDim.new(0,TOUCH and 18 or 14);pad.Parent=b
 return b
end
local menuList=Instance.new("UIListLayout");menuList.SortOrder=Enum.SortOrder.LayoutOrder;menuList.Padding=UDim.new(0,6);menuList.HorizontalAlignment=Enum.HorizontalAlignment.Center;menuList.Parent=menuPanel
local menuPad=Instance.new("UIPadding");menuPad.PaddingTop=UDim.new(0,8);menuPad.PaddingBottom=UDim.new(0,8);menuPad.Parent=menuPanel
local kitchenItem=menuItem("KitchenItem",1);kitchenItem.Text=TOUCH and "⌂  KITCHEN" or "⌂  KITCHEN   [M]"
local musicItem=menuItem("MusicItem",2);musicItem.Text="♫  MUSIC: ON";musicItem.TextColor3=C.gold
local stockItem=menuItem("StockItem",3);stockItem.Text="▤  STOCK • OK";stockItem.TextColor3=C.mint
local function setMenuOpen(open)
 menuPanel.Visible=open;menuBackdrop.Visible=open
 menuButton.Text=open and "×" or "≡";menuButton.TextSize=open and (TOUCH and 48 or 34) or (TOUCH and 44 or 32)
end
menuButton.Activated:Connect(function() setMenuOpen(not menuPanel.Visible) end)
menuBackdrop.Activated:Connect(function() setMenuOpen(false) end)
kitchenItem.Activated:Connect(function()
 setMenuOpen(false)
 local event=player.PlayerGui:FindFirstChild("OpenMidnightManagement");if event then event:Fire("Toggle") end
end)
local sounds={}
-- Base volume per sound; the Music menu item restores these. All sources live in SoundService as MK_<name>.
local baseVolume={Music=.17,Sizzle=.42,Ding=.4,Cash=.45,Blackout=.5,Static=.45,Shadow=.5,DoorBell=.35,LevelUp=.5,Rain=.35,CityNight=.18,Pour=.45}
for name,volume in baseVolume do
 local source=SoundService:WaitForChild("MK_"..name,10)
 if source then local s=source:Clone();s.Name="Local_"..name;s.Volume=volume;s.Parent=SoundService;sounds[name]=s end
end
sounds.Music.Looped=true;sounds.Music:Play()
sounds.Sizzle.Looped=true
if sounds.Rain then sounds.Rain.Looped=true end
if sounds.CityNight then sounds.CityNight.Looped=true;sounds.CityNight:Play() end
local musicVolume,cityVolume=.13,.18
local function volumeFor(name) if name=="Music" then return musicVolume elseif name=="CityNight" then return cityVolume end;return baseVolume[name] end
musicItem.Activated:Connect(function()
 muted=not muted;musicItem.Text=muted and "♫  MUSIC: OFF" or "♫  MUSIC: ON";musicItem.TextColor3=muted and C.muted or C.gold
 for name,s in pairs(sounds) do s.Volume=muted and 0 or volumeFor(name) end
end)
local function play(name,speed) local s=sounds[name];if s then s.PlaybackSpeed=speed or 1;s.TimePosition=0;s:Play() end end
local lastMusicMood
local function soundscape(phase,event,timeLeft,comboCount)
 local mood=event~="" and "EVENT" or phase=="Playing" and timeLeft<=45 and "FINALE" or phase=="Playing" and comboCount>=3 and "STREAK" or phase=="Playing" and "SHIFT" or "CITY"
 if mood==lastMusicMood then return end;lastMusicMood=mood
 local speed=({EVENT=.96,FINALE=1.1,STREAK=1.05,SHIFT=1,CITY=.92})[mood]
 musicVolume=({EVENT=.04,FINALE=.22,STREAK=.2,SHIFT=.17,CITY=.13})[mood]
 cityVolume=phase=="Playing" and .1 or .18
 if not muted then
  Tween:Create(sounds.Music,TweenInfo.new(.7),{Volume=musicVolume,PlaybackSpeed=speed}):Play()
  if sounds.CityNight then Tween:Create(sounds.CityNight,TweenInfo.new(.7),{Volume=cityVolume}):Play() end
 end
end
-- World-space order bubble: a small label above the ordering guest's 3D order icon with the dish,
-- guest type and patience. While it is on screen the ORDER card hides; it returns when the guest
-- is off camera, so the order is always visible somewhere.
local orderBubble=Instance.new("BillboardGui");orderBubble.Name="OrderBubble";orderBubble.ResetOnSpawn=false
orderBubble.Size=UDim2.fromOffset(170,46);orderBubble.SizeOffset=Vector2.new(0,.5);orderBubble.StudsOffset=Vector3.new(0,2.1,0)
orderBubble.AlwaysOnTop=true;orderBubble.MaxDistance=90;orderBubble.Enabled=false;orderBubble.Parent=workspace
local bubbleCard=Instance.new("Frame");bubbleCard.Size=UDim2.fromScale(1,1);bubbleCard.BackgroundColor3=C.bg;bubbleCard.BackgroundTransparency=.12;bubbleCard.BorderSizePixel=0;bubbleCard.Parent=orderBubble;rounded(bubbleCard,10)
local bubbleBadge=Instance.new("TextLabel");bubbleBadge.Name="Badge";bubbleBadge.BackgroundTransparency=1;bubbleBadge.Position=UDim2.fromOffset(6,2);bubbleBadge.Size=UDim2.new(1,-12,0,13);bubbleBadge.Font=Enum.Font.BuilderSansBold;bubbleBadge.TextSize=12;bubbleBadge.TextColor3=C.gold;bubbleBadge.Parent=bubbleCard
local bubbleDish=Instance.new("TextLabel");bubbleDish.Name="Dish";bubbleDish.BackgroundTransparency=1;bubbleDish.Position=UDim2.fromOffset(6,14);bubbleDish.Size=UDim2.new(1,-12,0,20);bubbleDish.Font=Enum.Font.BuilderSansBold;bubbleDish.TextSize=17;bubbleDish.TextColor3=C.white;bubbleDish.TextScaled=true;bubbleDish.Parent=bubbleCard
local bubbleFit=Instance.new("UITextSizeConstraint");bubbleFit.MaxTextSize=17;bubbleFit.MinTextSize=12;bubbleFit.Parent=bubbleDish
local bubbleTrack=Instance.new("Frame");bubbleTrack.Position=UDim2.new(0,12,1,-9);bubbleTrack.Size=UDim2.new(1,-24,0,5);bubbleTrack.BackgroundColor3=Color3.fromRGB(58,62,96);bubbleTrack.BorderSizePixel=0;bubbleTrack.Parent=bubbleCard;rounded(bubbleTrack,3)
local bubblePatience=Instance.new("Frame");bubblePatience.Size=UDim2.fromScale(1,1);bubblePatience.BackgroundColor3=C.mint;bubblePatience.BorderSizePixel=0;bubblePatience.Parent=bubbleTrack;rounded(bubblePatience,3)
local orderInView=false
-- "+$N" rises from the guest (or the serving counter) after a sale, next to where it happened.
local function floatCash(amount)
 local anchor=shop and (shop:FindFirstChild("Customer") and shop.Customer:FindFirstChild("Head") or shop:FindFirstChild("Serve"))
 if not anchor or not gui.Enabled then return end
 local b=Instance.new("BillboardGui");b.Name="CashFloat";b.ResetOnSpawn=false;b.Adornee=anchor;b.Size=UDim2.fromOffset(160,48);b.StudsOffset=Vector3.new(0,1.5,0);b.AlwaysOnTop=true;b.MaxDistance=90;b.Parent=workspace
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Font=Enum.Font.BuilderSansBold;t.TextSize=34;t.TextColor3=C.mint;t.Text="+$"..tostring(amount);t.Parent=b
 local stroke=Instance.new("UIStroke");stroke.Color=C.bg;stroke.Thickness=2.5;stroke.Parent=t
 Tween:Create(b,TweenInfo.new(1.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffset=Vector3.new(0,4,0)}):Play()
 task.delay(.7,function() Tween:Create(t,TweenInfo.new(.7),{TextTransparency=1}):Play();Tween:Create(stroke,TweenInfo.new(.7),{Transparency=1}):Play() end)
 game.Debris:AddItem(b,1.6)
end
game.ReplicatedStorage:WaitForChild("MidnightFeedback").OnClientEvent:Connect(function(cue,details)
 if cue=="SaleBreakdown" and type(details)=="table" and tonumber(details.Total) then floatCash(details.Total) end
 if cue=="Order" then play("DoorBell")
 elseif cue=="LevelUp" then play("LevelUp")
 elseif cue=="Start" then play("Ding",.85)
 elseif cue=="Ready" then sounds.Sizzle:Stop();play("Ding",1.4)
 elseif cue=="Serve" then play("Cash")
 elseif cue=="Repair" then play("Ding",1.6)
 elseif cue=="Mistake" then play("Ding",.5)
 elseif cue=="Danger" then play("Ding",.35)
 elseif cue=="Win" then play("Cash");sounds.Sizzle:Stop()
 elseif cue=="NoService" then play("Ding",.65);sounds.Sizzle:Stop()
 elseif cue=="Lose" then play("Ding",.45);sounds.Sizzle:Stop()
 elseif cue=="PassportStamp" then play("LevelUp",1.15) end
end)
local stockCard=card(18,320,238,232);stockCard.Name="StockCard"
local sideCardFactor=.9
for _,panel in {orderCard,stockCard,heldCard} do
 local cardScale=Instance.new("UIScale");cardScale.Name="SideCardScale";cardScale.Scale=sideCardFactor;cardScale.Parent=panel
end
-- Large, two-column stock list: READY = servings at the station, STORED = backroom refills.
-- Only unlocked dishes get a full row; the next locked dish is one dim line.
local stockWidth=200
local stockTitle=text(stockCard,"STOCK",8,4,100,24,18,C.mint);stockTitle.TextXAlignment=Enum.TextXAlignment.Left
local stockReadyHead=text(stockCard,"READY",112,8,44,20,13,C.mint);stockReadyHead.Name="StockReadyHeader"
local stockBackHead=text(stockCard,"STORED",153,8,44,20,13,C.muted);stockBackHead.Name="StockStoredHeader"
-- The phone drawer renders at ~.9 effective; 14 px headers keep them at 12 px or more.
if SIDE_TEXT>12 then stockReadyHead.TextSize=14;stockBackHead.TextSize=14 end
local stockReadyHead2=text(stockCard,"READY",302,8,44,20,13,C.mint);stockReadyHead2.Name="StockReadyHeader2";stockReadyHead2.Visible=false
local stockBackHead2=text(stockCard,"STORED",343,8,44,20,13,C.muted);stockBackHead2.Name="StockStoredHeader2";stockBackHead2.Visible=false
local stockRows={}
local stockRowHeight=34
for i=1,6 do
 local row=Instance.new("Frame");row.Name="StockRow"..i;row.Size=UDim2.fromOffset(stockWidth-8,stockRowHeight-4);row.BackgroundColor3=C.red;row.BackgroundTransparency=1;row.BorderSizePixel=0;row.Parent=stockCard;rounded(row,8)
 local change,holder=icon(row,"",1,3,24,24)
 -- One fixed size for every name; long names wrap to a second line instead of shrinking.
 local dish=text(row,"",28,0,82,30,14,C.white);dish.Name="StockDish"..i;dish.TextXAlignment=Enum.TextXAlignment.Left;dish.TextWrapped=true;dish.LineHeight=.9
 local count=text(row,"",108,0,40,30,22,C.gold);count.Name="StockCount"..i
 local back=text(row,"",149,0,40,30,17,C.muted);back.Name="StockStored"..i
 stockRows[i]={Frame=row,Change=change,Holder=holder,Dish=dish,Count=count,Back=back}
end
-- The ≡ menu's STOCK item shows/hides the stock card. Phones start hidden (the drawer then
-- takes the left Order lane, clear of the centred top stats); desktop starts shown.
local stockExpanded=false
local stockHiddenDesktop=false
local function stockShown(landscapeTouch) if landscapeTouch then return stockExpanded end;return not stockHiddenDesktop end
local currentOrder,currentHeld,currentEvent,currentCooking="","","",""
local lastTier
local highlight=Instance.new("Highlight");highlight.Name="NextAction";highlight.Enabled=false;highlight.FillColor=C.mint;highlight.FillTransparency=.78;highlight.OutlineColor=C.white;highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;highlight.Parent=workspace
local nearbyCookHighlight=Instance.new("Highlight");nearbyCookHighlight.Name="NearbyCookingStation";nearbyCookHighlight.Enabled=false;nearbyCookHighlight.FillColor=C.mint;nearbyCookHighlight.FillTransparency=.72;nearbyCookHighlight.OutlineColor=C.white;nearbyCookHighlight.OutlineTransparency=.05;nearbyCookHighlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;nearbyCookHighlight.Parent=workspace
local guideBillboard=Instance.new("BillboardGui");guideBillboard.Name="DelayedTargetGuide";guideBillboard.Size=UDim2.fromOffset(210,64);guideBillboard.StudsOffset=Vector3.new(0,4.5,0);guideBillboard.AlwaysOnTop=true;guideBillboard.Enabled=false;guideBillboard.Parent=workspace
local guideBillboardText=Instance.new("TextLabel");guideBillboardText.Size=UDim2.fromScale(1,1);guideBillboardText.BackgroundColor3=C.bg;guideBillboardText.BackgroundTransparency=.15;guideBillboardText.TextColor3=C.gold;guideBillboardText.TextStrokeTransparency=.55;guideBillboardText.TextWrapped=true;guideBillboardText.Font=Enum.Font.BuilderSansBold;guideBillboardText.TextSize=17;guideBillboardText.Parent=guideBillboard;rounded(guideBillboardText,12)
local lastGuideTarget,guideTargetSince=nil,0
local target,nearPrompt,nearCookSlot
local cookActionBound=false
local function invokeCook(slot)
 if not slot then return end
 task.spawn(function() pcall(function() game.ReplicatedStorage.MidnightNetwork.Command:InvokeServer("InteractCook",slot) end) end)
end
local function setCookKey(slot)
 nearCookSlot=slot
 if slot and not cookActionBound then
  cookActionBound=true
  CAS:BindActionAtPriority("MidnightCookInteract",function(_,inputState)
   if inputState==Enum.UserInputState.Begin and nearCookSlot then invokeCook(nearCookSlot) end
   return Enum.ContextActionResult.Sink
  end,false,3000,Enum.KeyCode.E,Enum.KeyCode.ButtonY)
 elseif not slot and cookActionBound then
  cookActionBound=false;CAS:UnbindAction("MidnightCookInteract")
 end
end
local function promptPosition(prompt)
 local parent=prompt and prompt.Parent
 if parent and parent:IsA("Attachment") then return parent.WorldPosition end
 if parent and parent:IsA("BasePart") then return parent.Position end
 if parent and parent:IsA("Model") then return parent:GetPivot().Position end
 return nil
end
local function hasClearCookingPath(root,station)
 local char=player.Character;if not char or not root then return false end
 local head=char:FindFirstChild("Head");local origin=head and head.Position or (root.Position+Vector3.new(0,1.5,0))
 local destination=station.Position+Vector3.new(0,math.min(station.Size.Y*.25,1),0)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={char};params.RespectCanCollide=true
 local hit=workspace:Raycast(origin,destination-origin,params)
 return not hit or hit.Instance==station or hit.Instance:GetAttribute("CookingStation")==station.Name
end
local function refreshNearbyCookHighlight()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local best,bestDistance,bestSlot
 if root and shop then
  for slot,name in ipairs(Recipes.Stations) do
   local station=shop:FindFirstChild(name)
   local prompt=station and station:FindFirstChild("Cook")
   local position=prompt and promptPosition(prompt)
   if prompt and prompt:IsA("ProximityPrompt") then
    -- Only expose the station that can advance this player's current task. This keeps
    -- native E/touch prompt icons off idle unlocked stations without weakening server validation.
    -- Carrying backroom ingredients makes the matching station the refill target, open or closed.
    local refilling=(state:GetAttribute("SupplyFood") or "")~="" and state:GetAttribute("SupplyMode")=="Backroom"
    local actionable=target==station and (refilling or state:GetAttribute("Phase")=="Playing"
     and state:GetAttribute("CustomerStage")=="Ordering"
     and (state:GetAttribute("Held") or "")=="" and (state:GetAttribute("Cooking") or "")==""
     and (state:GetAttribute("SupplyFood") or "")=="")
    prompt.Enabled=actionable and hasClearCookingPath(root,station)
   end
   if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled and position then
    local distance=(root.Position-position).Magnitude
    if distance<=prompt.MaxActivationDistance and (not bestDistance or distance<bestDistance) then
     best,bestDistance,bestSlot=station,distance,slot
    end
   end
  end
 end
 nearbyCookHighlight.Adornee=best
 nearbyCookHighlight.Enabled=best~=nil
 setCookKey(bestSlot)
end
local targets={BLACKOUT="FuseBox",WHISPER="Radio",SHADOW="Ward"};for _,recipe in Recipes.All do targets[recipe.Id]=recipe.Station end
local eventIcons={BLACKOUT="FUSE",WHISPER="RADIO",SHADOW="WARD"}
local eventLabels={BLACKOUT="RESTORE POWER",WHISPER="SILENCE RADIO",SHADOW="BANISH SHADOW"}
local function configurePrompt(p)
 if not p:IsA("ProximityPrompt") then return end
 local native={Cook=true,Toggle=true,TakeStock=true,UpgradePrompt=true,CrewJoinPrompt=true}
 -- Every cooking station uses Roblox's native prompt so E/gamepad/touch all expose the same action.
 p.Style=(native[p.Name] or game.UserInputService.TouchEnabled) and Enum.ProximityPromptStyle.Default or Enum.ProximityPromptStyle.Custom
end
for _,p in ipairs(shop and shop:GetDescendants() or {}) do configurePrompt(p) end
shops.DescendantAdded:Connect(configurePrompt)
local foodTheme=""
local menuPalette=StyleCatalog.Menu("")
local foodIndex={};for _,recipe in Recipes.All do foodIndex[recipe.Id]=recipe.Slot end
local function menuColor(rgb) return Color3.fromRGB(unpack(rgb)) end
local function foodName(food) local recipe=Recipes.Get(food);return recipe and recipe.Name or "" end
local function stockIndex(food)
 local recipe=Recipes.Get(food)
 return recipe and recipe.CookingSlot or tonumber(tostring(food):match("^STATION_(%d)$"))
end
local function stockBin(food) local index=stockIndex(food);return index and ("StockStation"..index) or nil end
local function applyFoodMenuStyle()
 local themeId=shop and shop:GetAttribute("AppliedStyleTheme") or ""
 if foodTheme==themeId and orderCard:GetAttribute("MenuStyled") then return end
 foodTheme=themeId;menuPalette=StyleCatalog.Menu(themeId)
 local bg,ink,accent=menuColor(menuPalette.Background),menuColor(menuPalette.Text),menuColor(menuPalette.Accent)
 -- The unthemed shop follows the shared HUD palette; purchased themes keep their own look.
 if themeId=="" then bg,ink,accent=C.bg,C.white,C.mint end
 local font=menuPalette.Font=="GothamBold" and Enum.Font.BuilderSansBold or Enum.Font[menuPalette.Font] or Enum.Font.BuilderSansBold
 for _,frame in {orderCard,heldCard,cookingCard,taskCard,stockCard} do
  frame.BackgroundColor3=bg;frame.BackgroundTransparency=.08
  local stroke=frame:FindFirstChildOfClass("UIStroke");if stroke then stroke.Color=accent;stroke.Transparency=.55 end
  local corner=frame:FindFirstChildOfClass("UICorner");if corner then corner.CornerRadius=UDim.new(0,math.max(menuPalette.Radius,themeId=="" and 18 or 0)) end
  frame:SetAttribute("ThemeId",themeId)
 end
 for _,label in {orderTitle,carryingTitle,cookingTitle,stockTitle,orderDish,heldDish,heldLabel,taskLabel,keyLabel} do label.Font=font;label.TextColor3=ink end
 for _,label in {orderTitle,carryingTitle,stockTitle,keyLabel} do label.TextColor3=accent end
 for _,holder in {orderIconHolder,heldIconHolder} do holder.BackgroundColor3=bg:Lerp(accent,.15);holder.BackgroundTransparency=.15 end
 cookbar.BackgroundColor3=accent
 orderCard:SetAttribute("MenuStyled",true)
end
local function update()
 applyFoodMenuStyle()
 local phase=state:GetAttribute("Phase")
 if phase~="Won" and phase~="Lost" then resultDismissed=false;startingNext=false;acknowledge.Active=true end
 local supply=state:GetAttribute("SupplyFood") or ""
 local supplyRecipe=state:GetAttribute("SupplyRecipe") or ""
 local supplyMode=state:GetAttribute("SupplyMode") or ""
 local o,h,e,c=state:GetAttribute("Order") or "",state:GetAttribute("Held") or "",state:GetAttribute("Event") or "",state:GetAttribute("Cooking") or ""
 local tutorialStep=state:GetAttribute("TutorialStep") or 1
 -- Keep the same information hierarchy on desktop and mobile. The layout pass scales and
 -- repositions this card around touch controls instead of changing it into a different grid.
 local fullMenu=shop and Recipes.FullMenuForModel(shop,shop:GetAttribute("AppliedStyleTheme") or "") or {}
 local menuLevel=shop and (shop:GetAttribute("MenuLevel") or 1) or 1
 local stockY,shownLocked,visibleRows,emptyRows,lowRows=36,false,0,0,0
 for i,row in stockRows do
  local id=fullMenu[i];local recipe=Recipes.Get(id);local unlocked=recipe and (recipe.UnlockLevel or 1)<=menuLevel
  local front=state:GetAttribute("FrontStation"..i) or 0;local back=state:GetAttribute("BackStation"..i) or 0
  local showLocked=recipe and not unlocked and not shownLocked
  row.Frame.Visible=unlocked or showLocked or false
  if unlocked then
   row.Change(id)
   row.Dish.Text=recipe.Name;row.Dish.TextColor3=C.white
   row.Count.Text=tostring(front);row.Count.TextColor3=front==0 and C.red or C.gold
   row.Back.Text=tostring(back);row.Back.TextColor3=back==0 and C.red or C.white
   row.Frame.BackgroundTransparency=front==0 and .78 or 1
   row.Dish.Size=UDim2.fromOffset(82,30)
   if front==0 then emptyRows+=1 elseif front<=1 then lowRows+=1 end
  elseif showLocked then
   shownLocked=true
   row.Dish.Text="🔒 "..recipe.Name.."  •  Lv. "..tostring(recipe.UnlockLevel or "?");row.Dish.TextColor3=C.muted
   row.Count.Text="";row.Back.Text="";row.Frame.BackgroundTransparency=1
   row.Dish.Size=UDim2.fromOffset(stockWidth-14,30)
  end
  row.Holder.Visible=unlocked or false
  row.Dish.Position=UDim2.fromOffset(unlocked and 28 or 6,0)
  if row.Frame.Visible then
   visibleRows+=1
   row.Frame.Position=UDim2.fromOffset(4,stockY);row.Frame.Size=UDim2.fromOffset(stockWidth-8,stockRowHeight-4)
   row.Count.Position=UDim2.fromOffset(108,0);row.Count.Size=UDim2.fromOffset(40,30)
   row.Back.Position=UDim2.fromOffset(149,0);row.Back.Size=UDim2.fromOffset(40,30)
   stockY+=stockRowHeight
  end
 end
 stockReadyHead2.Visible=false;stockBackHead2.Visible=false
 stockCard.Size=UDim2.fromOffset(stockWidth,stockY+4)
 local viewport=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(960,640)
 local landscapeTouch=game.UserInputService.TouchEnabled and viewport.X>=viewport.Y
 local shown=stockShown(landscapeTouch)
 stockCard.Visible=shop~=nil and shown
 stockItem.Visible=shop~=nil
 local status,statusColor="OK",C.mint
 if emptyRows>0 then status,statusColor="EMPTY "..emptyRows,C.red elseif lowRows>0 then status,statusColor="LOW "..lowRows,C.gold end
 stockItem.Text="▤  STOCK • "..status..(shown and "   ▲" or "   ▼");stockItem.TextColor3=statusColor
 menuAlert.Visible=shop~=nil and status~="OK" and not shown;menuAlert.BackgroundColor3=statusColor

 local kind=state:GetAttribute("CustomerKind") or "Guest"
 local bonus=state:GetAttribute("CustomerBonusPct") or 0
 local customerType=kind=="Reviewer" and "REVIEWER" or kind=="Party" and ("PARTY "..tostring(state:GetAttribute("PartyIndex") or 1).." OF "..tostring(state:GetAttribute("PartySize") or 1)) or kind=="Regular" and ("RILEY ♥"..tostring(state:GetAttribute("RegularLevel") or 1)) or "GUEST"
 customerBadge.Text=customerType..(bonus>0 and (" • +"..bonus.."%") or "")
 local bundle=state:GetAttribute("BundleItems") or ""
 local items=string.split(bundle,"|");local isSet=bundle~="" and phase=="Playing"
 orderIconHolder.Visible=not isSet;setFoodHolder.Visible=isSet;setDrinkHolder.Visible=isSet
 orderTitle.Text=isSet and ("SET "..tostring(state:GetAttribute("BundleDone") or 0).." OF 2") or "ORDER"
 if isSet then
  changeSetFood(items[1]);changeSetDrink(items[2])
  local delivered="|"..(state:GetAttribute("BundleDelivered") or "").."|"
  local function itemName(id) return (delivered:find("|"..id.."|",1,true) and "✓ " or "")..foodName(id) end
  orderDish.Position=UDim2.fromOffset(6,122);orderDish.Size=UDim2.fromOffset(136,38)
  orderDish.Text=itemName(items[1]).."\n"..itemName(items[2])
 else orderDish.Position=UDim2.fromOffset(6,140);orderDish.Size=UDim2.fromOffset(136,19);orderDish.Text=foodName(o) end
 heldDish.Text=foodName(h)
 if o~=currentOrder then currentOrder=o;changeOrder(o) end
 if h~=currentHeld then
  currentHeld=h;changeHeld(h)
 end
 if c~=currentCooking then
  currentCooking=c;changeCooking(c)
  local recipe=Recipes.Get(c)
  local drink=recipe and (recipe.Shape=="Cup" or recipe.Shape=="Mug" or recipe.Shape=="Soda")
  if c~="" and drink then sounds.Sizzle:Stop();play("Pour")
  elseif c~="" then sounds.Sizzle:Play() else sounds.Sizzle:Stop() end
 end
 local tier=(state:GetAttribute("RestaurantTier") or 1)
 if lastTier and tier>lastTier and shop then play("LevelUp") end
 lastTier=tier
 if supply~="" then
  changeHeld(Recipes.Get(supplyRecipe) and supplyRecipe or "KIT_"..(Recipes.Slot(supplyRecipe) or 1))
  heldDish.Text=supplyMode=="Delivery" and "Mall supplies" or foodName(supplyRecipe)
  heldLabel.Text=supplyMode=="Delivery" and ("CRATES ×"..tostring(state:GetAttribute("SupplyCrates") or 1)) or ("INGREDIENTS ×"..tostring(state:GetAttribute("SupplyQuantity") or 0))
 else changeHeld(h);heldLabel.Text=h~="" and "READY" or "—" end
 -- Shelves take a wrong pick back; the label is local so each player sees their own action.
 for i=1,6 do
  local bin="StockStation"..i
  local prompt=shop and shop:FindFirstChild(bin) and shop[bin]:FindFirstChild("TakeStock")
  if prompt then
   prompt.ActionText=supplyMode~="Backroom" and "Take / deliver stock" or supply=="STATION_"..i and "Return ingredients" or "Swap ingredients"
  end
 end
 discard.Visible=h~="" and supply==""
 if not discard.Visible then resetDiscard() end
 stats.Visible=shop~=nil
 orderCard.Visible=phase=="Playing" and not (landscapeTouch and stockExpanded) and not orderInView;heldCard.Visible=h~="" or supply~=""
 -- While cooking, the MidnightGameplay minigame card (with its cook timer) is the bottom card.
 cookingCard.Visible=false
 taskCard.Visible=c==""
 if e~=currentEvent then currentEvent=e;changeEvent(eventIcons[e] or "");eventText.Text=eventLabels[e] or ""
  -- Each disturbance has its own sound; the radio static loops until it is silenced.
  if sounds.Static then sounds.Static.Looped=e=="WHISPER";if e~="WHISPER" then sounds.Static:Stop() end end
  local danger=state:GetAttribute("EventLevel") or 1
  eventText.Text=(eventLabels[e] or "")..(e~="" and ("\nDANGER "..danger) or "")
  if e=="BLACKOUT" then play("Blackout",.92+danger*.035) elseif e=="WHISPER" then play("Static",.9+danger*.045) elseif e=="SHADOW" then play("Shadow",.88+danger*.05) end
 end
 local t=state:GetAttribute("Time") or 0
 local strikes=math.clamp(state:GetAttribute("Strikes") or 0,0,5)
 -- Once the shift summary is gone, the old clock/hearts no longer mean anything: show a fresh,
 -- dimmed bar until the next shift starts. A paused (closed mid-shift) clock is dimmed too.
 local shiftOver=(phase=="Won" or phase=="Lost") and resultDismissed
 if shiftOver then
  clock.Text="--:--";strikes=0
 else clock.Text=string.format("%02d:%02d",math.floor(t/60),t%60) end
 local idle=phase~="Playing"
 clock.TextTransparency=idle and .45 or 0;hearts.TextTransparency=idle and .45 or 0
 cash.Text=tostring(state:GetAttribute("Bank") or 0)
 local lives={};for i=1,5 do lives[i]=i<=5-strikes and "♥" or "♡" end;hearts.Text=table.concat(lives,"")
 -- Combo, stamps and repair/mistake feedback are shown by the MidnightGameplay notice lane.
 local n=state:GetAttribute("Combo") or 0
 soundscape(phase,e,t,n)
 local patienceValue=state:GetAttribute("Patience") or 1;patience.Size=UDim2.fromScale(patienceValue,1);patience.BackgroundColor3=patienceValue<.3 and C.red or menuColor(menuPalette.Accent)
 eventbar.Size=UDim2.fromScale(state:GetAttribute("EventLeft") or 1,1)
 local served=state:GetAttribute("Served") or 0
 local noService=state:GetAttribute("ShiftOutcome")=="NoService"
 result.Visible=(phase=="Won" or phase=="Lost") and not resultDismissed
 -- Auto-hide the summary after a while so it never blocks the screen indefinitely.
 if result.Visible and not resultWasVisible then
  resultToken+=1;local token=resultToken
  task.delay(RESULT_AUTO_HIDE,function()
   if resultToken==token and result.Visible and not startingNext then resultDismissed=true;result.Visible=false end
  end)
 elseif not result.Visible then resultToken+=1 end
 resultWasVisible=result.Visible
 resultTitle.Text=noService and "SHIFT ENDED" or phase=="Won" and "SHIFT COMPLETE 🌙" or "SHIFT FAILED"
 resultCash.Text=noService and "No orders served" or ("$"..tostring(state:GetAttribute("Cash") or 0).."  •  "..tostring(served).." served")
 local upgradeNext=upgradeStepReady()
 if not startingNext then
  acknowledge.Text=upgradeNext and "GO TO UPGRADE DESK" or noService and ((state:GetAttribute("TutorialStep") or 1)<=5 and "RETRY TRAINING" or "TRY ANOTHER SHIFT") or "PLAY ANOTHER SHIFT"
 end
 resultNext.Text=noService and "Follow the highlighted steps: Cook, pick up, then Serve."
  or upgradeNext and "Friendly Wave unlocked • Buy your first upgrade at the backroom desk."
  or tutorialStep==5 and "Earn more Cash next shift, then buy your first upgrade."
  or "Start the next shift and work toward your next unlock."
 local fastest=state:GetAttribute("FastestFive") or 0
 resultRecord.Text=noService and "This attempt was not recorded as a completed shift." or ("BEST SHIFT  "..tostring(state:GetAttribute("BestShift") or 0).."  •  FASTEST 5  "..(fastest>0 and string.format("%d:%02d",math.floor(fastest/60),fastest%60) or "—"))
 local level=state:GetAttribute("RestaurantTier") or 1
 local left=math.max(0,(state:GetAttribute("NextRankAt") or 0)-(state:GetAttribute("CareerServed") or 0))
 if noService then
  resultGoal.Text="NEXT • Start with the highlighted cooking station"
 elseif left>0 then
  local unlock
  if level<5 then for _,id in Recipes.Theme(shop and shop:GetAttribute("AppliedStyleTheme") or "") do local r=Recipes.Get(id);if r and r.UnlockLevel==level+1 then unlock=r.Name;break end end end
  resultGoal.Text=left.." more order"..(left==1 and "" or "s").." to "..(level<5 and ("Lv. "..(level+1)) or "the next ★")..(unlock and (" • unlocks "..unlock) or "")
 else resultGoal.Text="" end
 local key,label
 local courierShop=(player:GetAttribute("CourierShop") or 0)>0 and shops:FindFirstChild("Shop"..player:GetAttribute("CourierShop"))
 if not shop and courierShop then
  -- Visitor carrying a courier crate: guide them to the destination kitchen's backroom bin.
  local food=player:GetAttribute("CourierFood") or ""
  target=courierShop:FindFirstChild(stockBin(food) or "");key="KIT_"..(((stockIndex(food) or 1)-1)%3+1);label="COURIER DELIVERY"
 elseif not shop then target=nil;key="";label="CHOOSE YOUR NEXT STEP"
 elseif supply~="" then
  target=shop[supplyMode=="Delivery" and stockBin(supply) or targets[supplyRecipe] or targets[supply]];key=Recipes.Get(supplyRecipe) and supplyRecipe or "KIT_"..(Recipes.Slot(supplyRecipe) or 1);label=supplyMode=="Delivery" and "STORE DELIVERY" or "REFILL STATION"
 elseif phase=="Closed" then
  if state:GetAttribute("CloseReason")=="OUT OF STOCK" then
   local stops=workspace.MidnightCity:FindFirstChild("BusStops")
   target=stops and stops:FindFirstChild("Shop"..tostring(player:GetAttribute("ShopId")));key="";label="BUY SUPPLIES"
  else target=shop.OpenClose;key="BELL";label="SHOP CLOSED" end
 elseif phase~="Playing" and upgradeStepReady() and shop:FindFirstChild("WorldActions") and shop.WorldActions:FindFirstChild("Upgrade") then
  -- Matches the step-5 guide: buy the first upgrade before ringing the bell again.
  target=shop.WorldActions.Upgrade:FindFirstChild("DeskTop");key="";label="BUY AN UPGRADE"
 elseif phase~="Playing" then target=shop.StartShift;key="BELL";label="OPEN SHOP"
 elseif e~="" then target=shop[targets[e]];key=eventIcons[e];label=eventLabels[e]
 elseif c~="" then target=nil;key=c;label="COOKING…"
 elseif (state:GetAttribute("CustomerStage") or "")~="Ordering" then target=nil;key="";label="NEXT CUSTOMER"
 elseif state:GetAttribute("OrderUnavailable") then
  -- Prefer the backroom refill while that kit still has stock; only an empty kit asks the customer to change.
  local slot=Recipes.CookingSlot(o) or 1
  if (state:GetAttribute("BackStation"..slot) or 0)>0 then target=shop["StockStation"..slot];key=o;label="REFILL FROM BACKROOM"
  else target=shop.Serve;key=o;label="MENU UNAVAILABLE" end
 elseif h~="" then target=shop.Serve;key=h;label="SERVE"
 elseif (state:GetAttribute("Prepared") or "")~="" then key=state:GetAttribute("Prepared");target=shop[targets[key]];label="PICK UP MEAL"
 else
  local slot=Recipes.CookingSlot(o) or 1
  if (state:GetAttribute("FrontStation"..slot) or 0)<=0 then
   target=shop["StockStation"..slot];key=o;label="GET INGREDIENTS"
  else target=shop[targets[o] or "NoodleStation"];key=o;label="COOK" end
 end
 changeTask(key);taskLabel.Text=label
 local highlightTarget=target and (shop and shop:FindFirstChild("StationIcon_"..target.Name) or target)
 highlight.Enabled=false
 highlight.Adornee=highlightTarget
 highlight.Enabled=highlightTarget~=nil
end
stockItem.Activated:Connect(function()
 setMenuOpen(false)
 local viewport=workspace.CurrentCamera.ViewportSize
 if game.UserInputService.TouchEnabled and viewport.X>=viewport.Y then stockExpanded=not stockExpanded else stockHiddenDesktop=not stockHiddenDesktop end
 update()
end)
state.AttributeChanged:Connect(update)
-- Closing or auto-hiding the shift summary resets the top bar.
result:GetPropertyChangedSignal("Visible"):Connect(function() if not result.Visible then update() end end)
player:GetAttributeChangedSignal("ShopId"):Connect(function()
 shop=selectedShop();foodTheme=""
 refreshNearbyCookHighlight()
 for _,prompt in ipairs(shop and shop:GetDescendants() or {}) do configurePrompt(prompt) end
 update()
end)
update()
-- Rain ambience follows the city's Rain Shower event.
local cityWorld=workspace:WaitForChild("MidnightCity")
local function weather() if sounds.Rain then if cityWorld:GetAttribute("Event")=="Rain Shower" then if not sounds.Rain.IsPlaying then sounds.Rain:Play() end else sounds.Rain:Stop() end end end
cityWorld:GetAttributeChangedSignal("Event"):Connect(weather);weather()
player:GetAttributeChangedSignal("CourierShop"):Connect(update)
local menuThemeConnection
local function bindMenuTheme()
 if menuThemeConnection then menuThemeConnection:Disconnect();menuThemeConnection=nil end
 if shop then menuThemeConnection=shop.AttributeChanged:Connect(function(name) if name=="AppliedStyleTheme" or name=="MenuLevel" or name=="SignatureMenu" then update() end end) end
 foodTheme="";orderCard:SetAttribute("MenuStyled",false);update()
end
bindMenuTheme()
local pulse=0
Run.RenderStepped:Connect(function(dt)
 local viewport=workspace.CurrentCamera.ViewportSize;scale.Scale=math.min(viewport.X/960,viewport.Y/640)
 -- Keep side cards 16 screen pixels from the actual viewport edge, including wide screens.
 local sideScale=math.max(scale.Scale,.01)
 -- The desktop canvas becomes too small to read on a landscape phone. Enlarge only
 -- the compact top summary and recenter it; desktop keeps its original geometry.
 local landscapeTouch=game.UserInputService.TouchEnabled and viewport.X>=viewport.Y
 -- Orientation can change without a state attribute changing, so keep drawer visibility
 -- responsive here as well as in update(). Portrait/desktop retain the full Stock card.
 stockCard.Visible=shop~=nil and stockShown(landscapeTouch)
 -- Order bubble above the ordering guest; the ORDER card hides while the bubble is well inside
 -- the screen (hysteresis: in at 8% margins, out at 2%) so it does not flicker at the edge.
 local guest=shop and state:GetAttribute("Phase")=="Playing" and state:GetAttribute("CustomerStage")=="Ordering"
  and (state:GetAttribute("Order") or "")~="" and shop:FindFirstChild("Customer")
 local head=guest and guest:FindFirstChild("Head") or nil
 -- A short guest reply (server CustomerReply, ~4 s) sits in the same spot; let it speak alone.
 orderBubble.Adornee=head;orderBubble.Enabled=head~=nil and gui.Enabled and not guest:FindFirstChild("CustomerReply")
 if head then
  local point,front=workspace.CurrentCamera:WorldToViewportPoint(head.Position+Vector3.new(0,2.5,0))
  local margin=orderInView and .02 or .08
  orderInView=front and point.X>viewport.X*margin and point.X<viewport.X*(1-margin) and point.Y>viewport.Y*margin and point.Y<viewport.Y*(1-margin)
  local items=string.split(state:GetAttribute("BundleItems") or "","|")
  local isSet=(state:GetAttribute("BundleItems") or "")~=""
  if isSet then
   local delivered="|"..(state:GetAttribute("BundleDelivered") or "").."|"
   local function itemName(id) return (delivered:find("|"..id.."|",1,true) and "✓ " or "")..foodName(id) end
   bubbleDish.Text=itemName(items[1]).." + "..itemName(items[2] or "")
  else bubbleDish.Text=foodName(state:GetAttribute("Order") or "") end
  local badge=customerBadge.Text;local plain=badge=="GUEST"
  bubbleBadge.Text=plain and "" or badge;bubbleBadge.Visible=not plain
  bubbleDish.Position=UDim2.fromOffset(6,plain and 6 or 14)
  local patienceValue=state:GetAttribute("Patience") or 1
  bubblePatience.Size=UDim2.fromScale(math.clamp(patienceValue,0,1),1);bubblePatience.BackgroundColor3=patienceValue<.3 and C.red or C.mint
 else orderInView=false end
 orderCard.Visible=state:GetAttribute("Phase")=="Playing" and (not landscapeTouch or not stockExpanded) and not orderInView
 if landscapeTouch then
  statsScale.Scale=math.clamp(.78/sideScale,1,1.35)
  stats.Position=UDim2.fromOffset(480-STATS_W/2*statsScale.Scale,16)
 else
  statsScale.Scale=1
  stats.Position=UDim2.fromOffset(480-STATS_W/2,16)
 end
 local safeOffset=safeArea.AbsolutePosition-gui.AbsolutePosition;local safeSize=safeArea.AbsoluteSize
 canvas.Position=UDim2.fromOffset(safeOffset.X+safeSize.X/2,safeOffset.Y+safeSize.Y/2)
 -- On notched phones the left cards use half of the side safe margin, nearer the edge but not touching it.
 local rightEdge=(960-safeSize.X/sideScale)/2+6/sideScale
 local leftEdge=rightEdge-math.max(0,safeOffset.X)*.5/sideScale
 local sideReadability=landscapeTouch and math.clamp(.76/sideScale,1,1.35) or 1
 orderScale.Scale=sideReadability;heldScale.Scale=sideReadability
 orderCard.Position=UDim2.fromOffset(leftEdge,118)
 -- The phone stock drawer replaces the Order lane while open; its compact toggle sits below
 -- whichever left-lane card is visible. This keeps both forms out of the centred top stats.
 local stockLeft=leftEdge
 stockCard.Position=UDim2.fromOffset(stockLeft,landscapeTouch and 118 or 320)
 -- ≡ sits in the top-right corner at the same safe-edge margin as the Carrying card; its
 -- dropdown opens right-aligned beneath it.
 menuButtonScale.Scale=landscapeTouch and sideReadability or 1;menuPanelScale.Scale=menuButtonScale.Scale
 menuButton.Position=UDim2.fromOffset(960-rightEdge-MENU_BUTTON.X*menuButtonScale.Scale,16)
 menuPanel.Size=UDim2.fromOffset(MENU_ITEM_W+16,menuList.AbsoluteContentSize.Y/math.max(sideScale*menuPanelScale.Scale,.01)+16)
 menuPanel.Position=UDim2.fromOffset(960-rightEdge,16+MENU_BUTTON.Y*menuButtonScale.Scale+8)
 -- Fit 244 canvas px of result panel inside the 640 canvas height with margin.
 resultScale.Scale=landscapeTouch and math.clamp(.8/sideScale,1,1.35) or 1
 -- Keep the summary's close button at least 44 screen px on phones (the canvas shrinks it to ~35),
 -- and give the title matching side insets so it never runs under the bigger button.
 local closeSize=math.max(44,44/math.max(sideScale*resultScale.Scale,.01))
 closeResult.Size=UDim2.fromOffset(closeSize,closeSize);closeResult.Position=UDim2.fromOffset(434-closeSize,6)
 local closeCorner=closeResult:FindFirstChildOfClass("UICorner");if closeCorner then closeCorner.CornerRadius=UDim.new(.5,0) end
 local titleInset=440-(434-closeSize)+4
 resultTitle.Position=UDim2.fromOffset(titleInset,10);resultTitle.Size=UDim2.fromOffset(440-2*titleInset,50)
 -- The event card shares the MidnightGameplay notice lane spot and phone scale; a transient
 -- notice (sale, level up…) covers it briefly, then the disturbance shows again.
 eventScale.Scale=landscapeTouch and math.clamp(.75/sideScale,1,1.35) or 1
 eventCard.Position=UDim2.fromOffset(480,16+STATS_H*statsScale.Scale+10)
 local gameplayGui=player.PlayerGui:FindFirstChild("MidnightGameplay")
 eventCard.Visible=(state:GetAttribute("Event") or "")~="" and not (gameplayGui and gameplayGui:GetAttribute("NoticeActive"))
 local stockScale=stockCard:FindFirstChild("SideCardScale")
 heldCard.Position=UDim2.fromOffset(960-rightEdge-148*sideReadability,118)
 -- Portrait uses readable screen-space cards instead of shrinking the desktop canvas.
 local portrait=game.UserInputService.TouchEnabled and viewport.X<viewport.Y
 local function placeMobile(frame,position,factor)
  local saved=frame:FindFirstChild("MobileLayoutScale")
  if not saved then
   saved=Instance.new("UIScale");saved.Name="MobileLayoutScale";saved.Parent=frame
   frame:SetAttribute("DesktopPosition",frame.Position)
  end
  if portrait then frame.Parent=gui;frame.Position=position;saved.Scale=factor
  else frame.Parent=canvas;saved.Scale=1;frame.Position=frame:GetAttribute("DesktopPosition") end
 end
 placeMobile(stats,UDim2.fromOffset((viewport.X-(viewport.X-32))/2,16),(viewport.X-32)/490)
 placeMobile(orderCard,UDim2.fromOffset(6,100),.9)
 placeMobile(heldCard,UDim2.fromOffset(viewport.X-16-148*.9,100),.9)
 placeMobile(stockCard,UDim2.fromOffset(6,278),.9)
 placeMobile(taskCard,UDim2.fromOffset((viewport.X-288)/2,math.max(500,viewport.Y*.62)),.8)
 if not portrait then
  orderCard.Position=UDim2.fromOffset(leftEdge,118)
  stockCard.Position=UDim2.fromOffset(stockLeft,landscapeTouch and 118 or 320)
  heldCard.Position=UDim2.fromOffset(960-rightEdge-148*sideReadability,118)
 end
 -- Landscape phones: enlarge the task card (~.71 effective scale). It moves right only while
 -- the tutorial/refill guide is visible, then returns to the bottom center.
 -- Landscape phones: enlarge the stock card toward ~.85 effective scale, capped so it stays on screen.
 if stockScale then
  local fitScale=(500-118)/math.max(stockCard.Size.Y.Offset,1)
  -- ~.9 effective on landscape phones (13-14 px rows/headers then render at 12 px or more).
  stockScale.Scale=landscapeTouch and math.clamp(.9/sideScale,sideCardFactor,math.max(sideCardFactor,math.min(1.6,fitScale))) or sideCardFactor
 end
 if game.UserInputService.TouchEnabled and not portrait then
  local f=math.clamp(.71/sideScale,1,1.35);taskCard.MobileLayoutScale.Scale=f
  local gameplayGui=player.PlayerGui:FindFirstChild("MidnightGameplay")
  local tutorialGuide=gameplayGui and gameplayGui:FindFirstChild("FirstShiftGuide",true)
  -- While the guide shows, start 12 px right of its actual edge (both canvases share safe-area
  -- coordinates), but never past the right safe edge.
  local taskLeft=480-180*f
  if tutorialGuide and tutorialGuide.Visible then
   local guideScale=tutorialGuide:FindFirstChild("MobileGuideScale")
   local guideRight=tutorialGuide.Position.X.Offset+tutorialGuide.Size.X.Offset*(guideScale and guideScale.Scale or 1)
   taskLeft=math.min(math.max(taskLeft,guideRight+12/sideScale),960-rightEdge-360*f)
  end
  taskCard.Position=UDim2.fromOffset(taskLeft,618-taskHeight*f)
 end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 refreshNearbyCookHighlight()
 pulse+=dt

 if target and root then
  local distance=(root.Position-target.Position).Magnitude;nearPrompt=distance<=6 and target:FindFirstChildOfClass("ProximityPrompt") or nil
  if target~=lastGuideTarget then lastGuideTarget=target;guideTargetSince=workspace:GetServerTimeNow() end
  local delayed=distance>10 and workspace:GetServerTimeNow()-guideTargetSince>=8
  guideBillboard.Adornee=target;guideBillboard.Enabled=delayed
  guideBillboardText.Text="▼  GO HERE\n"..taskLabel.Text
  local destinations={
 StartShift="Go to the golden bell",
 NoodleStation="Go to the highlighted cooking station",
 RiceStation="Go to the highlighted cooking station",
 TeaStation="Go to the highlighted cooking station",
 CookingStationD="Go to the highlighted cooking station",CookingStationE="Go to the highlighted cooking station",CookingStationF="Go to the highlighted cooking station",
 Serve="Go to the serving counter",
 FuseBox="Go to the fuse box",
 Radio="Go to the radio",
 Ward="Go behind the radio",
 OpenClose="Go to the OPEN / CLOSED sign",
 DeskTop="Go to the Upgrade Desk in the backroom",
 StockStation1="Go to the highlighted ingredient shelf",StockStation2="Go to the highlighted ingredient shelf",StockStation3="Go to the highlighted ingredient shelf",
 StockStation4="Go to the highlighted ingredient shelf",StockStation5="Go to the highlighted ingredient shelf",StockStation6="Go to the highlighted ingredient shelf"
}
keyLabel.Text=nearPrompt and (game.UserInputService.TouchEnabled and "Tap here or the button" or "Hold "..nearPrompt.KeyboardKeyCode.Name.." / Tap") or (target.Parent and target.Parent.Name=="BusStops" and "Go to the BUS stop, then buy supplies at the MALL" or destinations[target.Name] or "Move closer")

 else
  nearPrompt=nil
  lastGuideTarget=nil;guideBillboard.Enabled=false
  if not shop then keyLabel.Text="Tap for options, or find a green NOW HIRING sign"
  elseif state:GetAttribute("Phase")=="Playing" then
   keyLabel.Text=state:GetAttribute("CustomerStage")=="Leaving" and "Customer is leaving" or "Customer is walking over"
  else keyLabel.Text="" end
 end
 highlight.OutlineTransparency=.15+.25*(math.sin(pulse*4)+1)/2
 -- Bottom card modes: guide (header + instruction), waiting (slim line) or the normal task.
 local gameplayGui=player.PlayerGui:FindFirstChild("MidnightGameplay")
 local guideOn=gameplayGui and gameplayGui:GetAttribute("GuideOn")==true
 local waiting=not guideOn and taskLabel.Text=="NEXT CUSTOMER"
 local top=guideOn and TASK_HEADER or 0
 guideHeader.Visible=guideOn;skipTraining.Visible=guideOn and gameplayGui:GetAttribute("GuideSkippable")==true
 if guideOn then
  guideHeader.Text=gameplayGui:GetAttribute("GuideTitle") or ""
  if not nearPrompt then keyLabel.Text=gameplayGui:GetAttribute("GuideText") or keyLabel.Text end
 end
 taskIcon.Visible=not waiting;taskLabel.Visible=not waiting
 if waiting then
  taskHeight=44
  keyLabel.Position=UDim2.fromOffset(16,0);keyLabel.Size=UDim2.fromOffset(328,44)
  keyLabel.TextYAlignment=Enum.TextYAlignment.Center;keyLabel.TextTransparency=.25
 else
  taskHeight=98+top
  taskIcon.Position=UDim2.fromOffset(0,top);taskLabel.Position=UDim2.fromOffset(95,12+top)
  keyLabel.Position=UDim2.fromOffset(95,46+top);keyLabel.Size=UDim2.fromOffset(250,guideOn and 56 or 42)
  keyLabel.TextYAlignment=Enum.TextYAlignment.Top;keyLabel.TextTransparency=0
 end
 taskCard.Size=UDim2.fromOffset(360,taskHeight)
 -- Keep the card's bottom edge fixed (desktop; landscape touch is placed above with its scale).
 if not game.UserInputService.TouchEnabled then taskCard.Position=UDim2.fromOffset(300,618-taskHeight) end
 local cookEnd=state:GetAttribute("CookEnd") or 0
 cookbar.Size=UDim2.fromScale(math.clamp(1-(cookEnd-workspace:GetServerTimeNow())/math.max(.1,state:GetAttribute("CookDuration") or 3),0,1),1)
 for _,a in ipairs(shop and shop:GetChildren() or {}) do if a.Name=="Cooktop" then
  local emitter=a:FindFirstChild("Steam",true)
  if emitter then local station=shop and shop:FindFirstChild(Recipes.Station(currentCooking) or "");emitter.Rate=station and a:GetAttribute("CookingStation")==station.Name and 15 or 0 end
 end end
end)
local activating=false
action.Activated:Connect(function()
 if not shop and not nearPrompt then
  local event=player.PlayerGui:FindFirstChild("OpenMidnightManagement");if event then event:Fire("Overview") end
  return
 end
 if nearCookSlot then invokeCook(nearCookSlot);return end
 if activating or not nearPrompt then return end
 activating=true;local p=nearPrompt;p:InputHoldBegin();task.wait(.25);p:InputHoldEnd();activating=false
end)

player:GetAttributeChangedSignal("ShopId"):Connect(function()
 resultDismissed=false
 shop=selectedShop()
 bindMenuTheme()
 for _,p in ipairs(shop and shop:GetDescendants() or {}) do configurePrompt(p) end
 update()
end)
if shop then
 local center=shop.ShopFloor.Position
 workspace.CurrentCamera.CFrame=CFrame.lookAt(center+Vector3.new(0,8,8),shop.CounterTop.Position)
end

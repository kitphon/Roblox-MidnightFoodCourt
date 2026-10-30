local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer
-- Keep obstacle collisions deliberate on touch controls: players may still use
-- the jump button, but walking into counters or cooking stations must stop them.
player.AutoJumpEnabled=false
local state=player:WaitForChild("MidnightState")
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local network=RS.MidnightNetwork
local gui=Instance.new("ScreenGui");gui.Name="MidnightGameplay";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=12;gui.Parent=player.PlayerGui
local root=Instance.new("Frame");root.Size=UDim2.fromOffset(960,640);root.AnchorPoint=Vector2.new(.5,.5);root.Position=UDim2.fromScale(.5,.5);root.BackgroundTransparency=1;root.Parent=gui
local scale=Instance.new("UIScale");scale.Parent=root
local C={bg=Color3.fromRGB(19,35,42),mint=Color3.fromRGB(111,231,193),gold=Color3.fromRGB(255,199,101),white=Color3.fromRGB(237,241,230)}
local function corner(o) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,12);c.Parent=o end
local function box(name,x,y,w,h)
 local f=Instance.new("Frame");f.Name=name;f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.BackgroundColor3=C.bg;f.BorderSizePixel=0;f.Parent=root;corner(f);return f
end
local function text(p,name,value,x,y,w,h,size,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Text=value;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h);t.BackgroundTransparency=1;t.TextColor3=color or C.white;t.Font=Enum.Font.GothamBold;t.TextSize=size or 15;t.TextWrapped=true;t.Parent=p;return t
end
local networkError
local busy=false
local function send(action,id)
 if busy then return end;busy=true
 task.spawn(function() local ok,r=pcall(function() return network.Command:InvokeServer(action,id) end);busy=false;if ok and r and (not r.Ok or action=="PassMeal") then networkError=r.Message elseif not ok then networkError="Could not connect. Please try again." end end)
end
local function button(p,name,value,x,y,w,h,fn)
 local b=Instance.new("TextButton");b.Name=name;b.Text=value;b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h);b.BackgroundColor3=C.mint;b.TextColor3=C.bg;b.TextSize=13;b.Font=Enum.Font.GothamBold;b.BorderSizePixel=0;b.Parent=p;corner(b);b.Activated:Connect(fn);return b
end
local rankCard=box("RestaurantProgress",8,58,474,32)
local hud=player.PlayerGui:WaitForChild("MidnightHUD")
local topStats=hud:FindFirstChild("TopStats",true)
while not topStats do task.wait();topStats=hud:FindFirstChild("TopStats",true) end
rankCard.Parent=topStats
rankCard.BackgroundTransparency=1
local levelText=text(rankCard,"Level","Lv. 1",4,0,49,25,18,C.gold)
local rankText=text(rankCard,"Rank","Corner Kitchen",58,0,252,19,13,C.white)
local progressText=text(rankCard,"Orders","0 / 8 orders  ›",310,0,154,19,11,C.mint)
local progressBack=Instance.new("Frame");progressBack.Name="ProgressTrack";progressBack.Position=UDim2.fromOffset(8,26);progressBack.Size=UDim2.fromOffset(458,4);progressBack.BackgroundColor3=Color3.fromRGB(54,76,80);progressBack.BorderSizePixel=0;progressBack.Parent=rankCard;corner(progressBack)
local progressFill=Instance.new("Frame");progressFill.Name="ProgressFill";progressFill.Size=UDim2.fromScale(0,1);progressFill.BackgroundColor3=C.mint;progressFill.BorderSizePixel=0;progressFill.Parent=progressBack;corner(progressFill)
local rankOpen=Instance.new("TextButton");rankOpen.Name="OpenJourney";rankOpen.Size=UDim2.fromScale(1,1);rankOpen.BackgroundTransparency=1;rankOpen.Text="";rankOpen.Parent=rankCard
rankOpen.Activated:Connect(function() local event=player.PlayerGui:FindFirstChild("OpenMidnightManagement");if event then event:Fire("Journey") end end)
local promotion=box("LevelUpNotice",300,220,360,62);promotion.Visible=false
local promotionTitle=text(promotion,"Title","LEVEL UP!",8,4,344,25,22,C.gold)
local promotionRank=text(promotion,"Rank","",8,31,344,24,15,C.white)
local promotionUntil=0
local lastShop,lastLevel,lastServed,lastNext,lastStars
local cooking=box("CookingSkill",300,348,360,78);cooking.Visible=false
local cookTitle=text(cooking,"Action","PRESS F / TAP IN THE GOLD ZONE",8,3,344,22,14,C.gold)
local track=Instance.new("Frame");track.Name="TimingTrack";track.Position=UDim2.fromOffset(12,33);track.Size=UDim2.fromOffset(220,20);track.BackgroundColor3=Color3.fromRGB(52,78,79);track.BorderSizePixel=0;track.ClipsDescendants=true;track.Parent=cooking;corner(track)
local zone=Instance.new("Frame");zone.Name="PerfectZone";zone.Size=UDim2.fromScale(.15,1);zone.BackgroundColor3=C.gold;zone.BorderSizePixel=0;zone.Parent=track
local marker=Instance.new("Frame");marker.Name="TimingMarker";marker.Size=UDim2.fromOffset(4,24);marker.BackgroundColor3=C.white;marker.BorderSizePixel=0;marker.Parent=track
local visibleCookingPhase=0
local lastTimingInput=0
local function timingAction()
 if state:GetAttribute("Cooking")=="" or state:GetAttribute("Phase")~="Playing" then return end
 local now=workspace:GetServerTimeNow();if now-lastTimingInput<.12 then return end;lastTimingInput=now
 send("CookSkill",string.format("%.4f",visibleCookingPhase))
end
local hit=button(cooking,"TimingAction","TOSS [F]",242,30,108,36,timingAction)
local result=text(cooking,"Quality","Hit the gold zone!",8,56,220,18,12,C.mint)
local customer=box("CustomerType",300,115,360,28)
local customerText=text(customer,"Title","",6,2,348,26,13,C.mint)
local guide=box("FirstShiftGuide",18,463,258,124)
local guideTitle=text(guide,"Step","",9,4,240,24,16,C.gold)
local guideText=text(guide,"Instruction","",10,28,238,62,13,C.white)
-- Long steps shrink to fit instead of clipping their last line.
guideText.TextScaled=true;guideText.TextYAlignment=Enum.TextYAlignment.Top
local guideFit=Instance.new("UITextSizeConstraint");guideFit.MaxTextSize=13;guideFit.MinTextSize=9;guideFit.Parent=guideText
button(guide,"SkipTraining","Skip",174,94,72,24,function() send("TutorialSkip") end)
local steps={
 {"1 / 5 • OPEN YOUR SHOP","Walk to the golden bell and open your shop.","StartShift"},
 {"2 / 5 • COOK AN ORDER","Follow the dish icon to its cooking station and interact.",""},
 {"3 / 5 • PRESS F IN GOLD","Press F or tap the action button when the white marker is in the gold zone. Practice only: you cannot fail.",""},
 {"4 / 5 • SERVE YOUR GUEST","Carry your finished dish to the serving counter.","Serve"},
 {"5 / 5 • YOUR FIRST UPGRADE","Buy an upgrade at the backroom Upgrade Desk. Your next guest waits for you.",""}
}
-- Local prompts target a specific teammate; the server validates every transfer.
local dishPrompts={}
local function removeDishPrompt(other)
 local entry=dishPrompts[other];if entry then entry.Prompt:Destroy();dishPrompts[other]=nil end
end
Players.PlayerRemoving:Connect(removeDishPrompt)
local function updateDishPrompts(enabled)
 local mine=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local shopId=player:GetAttribute("ShopId") or 0
 for _,other in Players:GetPlayers() do if other~=player then
  local part=other.Character and other.Character:FindFirstChild("HumanoidRootPart")
  local entry=dishPrompts[other]
  if entry and entry.Part~=part then removeDishPrompt(other);entry=nil end
  if part and not entry then
   local prompt=Instance.new("ProximityPrompt");prompt.Name="GiveDishPrompt"
   prompt.ActionText="Give dish";prompt.ObjectText=other.DisplayName
   prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.GamepadKeyCode=Enum.KeyCode.ButtonY
   prompt.MaxActivationDistance=7;prompt.HoldDuration=.25;prompt.RequiresLineOfSight=true
   prompt.Exclusivity=Enum.ProximityPromptExclusivity.OneGlobally;prompt.Enabled=false;prompt.Parent=part
   prompt.Triggered:Connect(function(who) if who==player then send("PassMeal",tostring(other.UserId)) end end)
   entry={Prompt=prompt,Part=part};dishPrompts[other]=entry
  end
  if entry then
   local otherState=other:FindFirstChild("MidnightState")
   entry.Prompt.Enabled=enabled and mine~=nil and shopId>0 and other:GetAttribute("ShopId")==shopId
    and otherState~=nil and (otherState:GetAttribute("Held") or "")==""
    and (otherState:GetAttribute("Cooking") or "")==""
    and (mine.Position-entry.Part.Position).Magnitude<=7
  end
 end end
end
-- Touch controls use screen pixels, independent of the desktop canvas scale.
local function layoutTouch(size)
 local width=math.min(420,size.X-32)
 cooking.Parent=gui;cooking.AnchorPoint=Vector2.new(.5,1)
 cooking.Position=UDim2.new(.5,0,1,-16);cooking.Size=UDim2.fromOffset(width,96)
 cookTitle.Size=UDim2.fromOffset(width-16,22)
 track.Size=UDim2.fromOffset(width-156,20);track.Position=UDim2.fromOffset(12,36)
 hit.Position=UDim2.fromOffset(width-132,29);hit.Size=UDim2.fromOffset(120,48)
 result.Position=UDim2.fromOffset(8,73);result.Size=UDim2.fromOffset(width-16,20)

end
local ping=box("CrewSignal",270,182,420,42);ping.Visible=false
local pingText=text(ping,"Message","",6,3,408,36,14,C.gold)
local feedback=box("ActionFeedback",300,288,360,38);feedback.Visible=false
local feedbackText=text(feedback,"Message","",5,3,350,32,20,C.gold)
local feedbackUntil=0
local sale=box("SaleBreakdown",300,292,360,49);sale.Visible=false
local saleParts=text(sale,"Parts","",6,2,348,21,13,C.white)
local saleTotal=text(sale,"Total","",6,24,348,21,17,C.mint)
local saleUntil=0
local review=box("ReviewSummary",300,149,360,132);review.Visible=false
local reviewTitle=text(review,"Stars","",8,4,298,26,20,C.gold)
local reviewReason=text(review,"Reason","",10,33,340,47,12,C.white)
local reviewImpact=text(review,"Impact","",10,84,340,40,12,C.mint)
local reviewUntil=0
button(review,"DismissReview","OK",309,5,41,25,function() reviewUntil=0 end)
local rush=box("PopularityRush",300,149,360,26);rush.Visible=false
local rushText=text(rush,"Message","",5,2,350,22,12,C.gold)

local highlight=Instance.new("Highlight");highlight.Name="TrainingTarget";highlight.FillTransparency=.85;highlight.FillColor=C.mint;highlight.OutlineColor=C.mint;highlight.Enabled=false;highlight.Parent=workspace
local pingHighlight=highlight:Clone();pingHighlight.Name="CrewSignalTarget";pingHighlight.FillColor=C.gold;pingHighlight.OutlineColor=C.gold;pingHighlight.Parent=workspace
local pulse
local function sound(cue)
 local source=game.SoundService:FindFirstChild(cue=="Perfect" and "MK_Cash" or "MK_Ding")
 if source then local s=source:Clone();s.Volume=.35;s.PlaybackSpeed=cue=="Perfect" and 1.45 or 1.12;s.Parent=game.SoundService;s:Play();game.Debris:AddItem(s,3) end
end
RS.MidnightFeedback.OnClientEvent:Connect(function(cue,score)
 if cue=="Perfect" or cue=="Good" or cue=="Fair" or cue=="Poor" then
  feedbackText.Text=string.upper(cue).." • "..tostring(score or 0).."/100";feedbackUntil=workspace:GetServerTimeNow()+1.8
  feedback.BackgroundColor3=cue=="Perfect" and Color3.fromRGB(83,62,29) or C.bg;sound(cue)
 elseif cue=="TrainingGrace" then
  feedbackText.Text="PRACTICE COMPLETE • GOOD 70/100";feedbackUntil=workspace:GetServerTimeNow()+3
  feedback.BackgroundColor3=Color3.fromRGB(31,82,70);sound("Good")
 elseif cue=="SaleBreakdown" and type(score)=="table" then
  local label=score.Kind=="Reviewer" and "Reviewer" or score.Kind=="Regular" and "Regular" or score.Kind=="Party" and "Party" or "Customer"
  saleParts.Text="Food $"..score.FoodValue.." + "..label.." bonus $"..score.Bonus
  saleTotal.Text="TOTAL +$"..score.Total..(score.FriendLevel and (" • RILEY Lv."..score.FriendLevel) or "");saleUntil=workspace:GetServerTimeNow()+4
 elseif cue=="ReviewResult" and type(score)=="table" then
  reviewTitle.Text=string.rep("★",score.Stars)..string.rep("☆",5-score.Stars).."  "..score.Stars.."/5"
  reviewReason.Text=score.Reason
  reviewImpact.Text="POPULARITY "..score.Popularity.."/100"..(score.Rush and "\nRUSH HOUR! More party visits for 60s" or "\nHigher popularity improves meal earnings")
  reviewUntil=workspace:GetServerTimeNow()+12;sound("Perfect")
 elseif cue=="CrewSignal" then sound(cue) end
end)
CAS:BindActionAtPriority("KitchenTiming",function(_,phase)
 if state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing" then
  if phase==Enum.UserInputState.Begin then timingAction() end
  return Enum.ContextActionResult.Sink
 end
 return Enum.ContextActionResult.Pass
end,false,2500,Enum.KeyCode.F,Enum.KeyCode.ButtonX)
-- Some keyboard layouts/controllers can have a higher-priority action consume ContextActionService.
-- InputBegan provides a debounced fallback; timingAction prevents a duplicate request in the same frame.
UIS.InputBegan:Connect(function(input)
 if input.KeyCode==Enum.KeyCode.F then timingAction() end
end)
local lastMotion
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow();local size=workspace.CurrentCamera.ViewportSize;scale.Scale=math.min(size.X/960,size.Y/640)
 local sideScale=math.max(scale.Scale,.01)
 if UIS.TouchEnabled then layoutTouch(size) end
 local management=player.PlayerGui:FindFirstChild("MidnightManagement")
 local kitchenButton=management and management:FindFirstChild("KitchenButton")
 -- Touch keeps the guide's bottom at the old bottom-left button height; the button itself moved above jump.
 local buttonTop=kitchenButton and not UIS.TouchEnabled and kitchenButton.AbsolutePosition.Y or size.Y-70
 -- Phones in landscape shrink the canvas to ~.5; enlarge the guide so its text stays readable (~.71 effective).
 local guideScale=UIS.TouchEnabled and size.X>=size.Y and math.clamp(.71/sideScale,1,1.35) or 1
 local leftEdge=(960-size.X/sideScale)/2+16/sideScale
 -- On touch the KITCHEN button sits bottom-right, so the guide keeps the left edge instead of following it.
 local guideX=kitchenButton and not UIS.TouchEnabled and (kitchenButton.AbsolutePosition.X-root.AbsolutePosition.X)/sideScale or leftEdge
 local guideY=(buttonTop-16-root.AbsolutePosition.Y)/sideScale-guide.Size.Y.Offset*guideScale
 guide.Position=UDim2.fromOffset(guideX,guideY)
 -- Short landscape screens (phones): if the guide would cover the FRONT / BACK stock card, sit beside it instead.
 -- Uses the 960x640 canvas both HUD layers share (MidnightCityHUD: StockCard at leftEdge,325, 148x134 scaled .9),
 -- because AbsolutePosition across ScreenGuis is unreliable under device emulation.
 local hud=player.PlayerGui:FindFirstChild("MidnightHUD");local stockCard=hud and hud:FindFirstChild("StockCard",true)
 if stockCard and stockCard.Visible and guideY<325+134*.9+8/sideScale then
  guide.Position=UDim2.fromOffset(leftEdge+148*.9+12/sideScale,guideY)
 end
 if UIS.TouchEnabled then
  local portrait=size.X<size.Y
  local gs=guide:FindFirstChild("MobileGuideScale") or Instance.new("UIScale",guide);gs.Name="MobileGuideScale"
  if portrait then
   guide.Parent=gui;gs.Scale=.9;guide.Position=UDim2.fromOffset(16,math.max(16,size.Y-((state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing") and 124 or 24)-(kitchenButton and kitchenButton.AbsoluteSize.Y or 46)-16-guide.Size.Y.Offset*.9))
  else guide.Parent=root;gs.Scale=guideScale end
  if kitchenButton then
   local active=state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing"
   -- Idle: bottom-right just above the jump button (left 40% is Roblox's thumbstick zone; the bottom row
   -- is left for the task card). Jump is 70px at (1,-95,1,-90) on small screens, 120px at (1,-170,1,-210)
   -- otherwise. Cooking keeps the old spots.
   local small=math.min(size.X,size.Y)<=500
   if active then
    kitchenButton.AnchorPoint=portrait and Vector2.new(0,1) or Vector2.new(0,0)
    kitchenButton.Position=portrait and UDim2.new(0,16,1,-124) or UDim2.fromOffset(16,16)
   else
    kitchenButton.AnchorPoint=Vector2.new(1,1)
    kitchenButton.Position=UDim2.new(1,-16,1,small and -102 or -222)
   end
  end
 end
 local pg=player.PlayerGui;local manage=pg:FindFirstChild("MidnightManagement");local style=pg:FindFirstChild("MidnightStyleShop")
 local modal=(manage and manage:FindFirstChild("KitchenPanel") and manage.KitchenPanel.Visible) or (style and style:FindFirstChild("StylePanel") and style.StylePanel.Visible)
 local photo=pg:FindFirstChild("MidnightHUD") and not pg.MidnightHUD.Enabled
 gui.Enabled=not modal and not photo
 local id=player:GetAttribute("ShopId") or 0;local shop=id>0 and workspace.MidnightShops:FindFirstChild("Shop"..id) or nil
 rankCard.Visible=shop~=nil
 local level=state:GetAttribute("RestaurantTier") or 1
 local served=state:GetAttribute("CareerServed") or 0
 local nextAt=state:GetAttribute("NextRankAt") or 8
 local stars=state:GetAttribute("LegendStars") or 0
 if lastShop~=id then lastShop=id;lastLevel=level;lastStars=stars;lastServed=nil;promotionUntil=0 end
 if shop and lastStars and stars>lastStars then
  promotionTitle.Text="LEGEND STAR ★"..stars
  promotionRank.Text="Meals now earn +"..(stars*2).."%"
  promotionUntil=now+4;sound("Perfect")
 end
 lastStars=stars
 if shop and lastLevel and level>lastLevel then
  promotionTitle.Text="LEVEL UP!  Lv. "..level
  promotionRank.Text=state:GetAttribute("RestaurantRank") or ""
  promotionUntil=now+4
  sound("Perfect")
 end
 lastLevel=level
 levelText.Text="Lv. "..level
 rankText.Text=state:GetAttribute("RestaurantRank") or "Corner Kitchen"
 -- After Kitchen Legend the bar tracks progress to the next Legend Star (every 50 orders from 125).
 local starsMaxed=level>=5 and nextAt<=served
 progressText.Text=level<5 and (served.." / "..nextAt.." orders  •  Journey ›")
  or starsMaxed and ("★"..stars.." MAX • "..served.." orders")
  or ("★"..stars.." • "..served.." / "..nextAt.." next star")
 if served~=lastServed or nextAt~=lastNext then
  lastServed=served;lastNext=nextAt
  local fill
  if level<5 then fill=math.clamp(served/math.max(nextAt,1),0,1)
  elseif starsMaxed then fill=1
  else local from=nextAt-50;fill=math.clamp((served-from)/50,0,1) end
  Tween:Create(progressFill,TweenInfo.new(.35),{Size=UDim2.fromScale(fill,1)}):Play()
 end
 promotion.Visible=shop~=nil and now<promotionUntil and state:GetAttribute("Phase")~="Won" and state:GetAttribute("Phase")~="Lost"
 local food=state:GetAttribute("Cooking") or "";local recipe=Recipes.Get(food)
 cooking.Visible=food~="" and state:GetAttribute("Phase")=="Playing"
 if cooking.Visible then
  local duration=state:GetAttribute("CookDuration") or 4;local ending=state:GetAttribute("CookEnd") or now
  local fraction=math.clamp(1-(ending-now)/duration,0,1)
  visibleCookingPhase=fraction
  marker.Position=UDim2.fromScale(fraction,0);zone.Position=UDim2.fromScale((state:GetAttribute("SkillTarget") or .65)-.075,0)
  local action=recipe and (recipe.Shape=="Cup" or recipe.Shape=="Mug" or recipe.Shape=="Soda") and "POUR" or recipe and recipe.Shape=="Burger" and "FLIP" or "TOSS"
  local target=state:GetAttribute("SkillTarget") or .65
  local inGold=math.abs(fraction-target)<=.075
  local training=(state:GetAttribute("TutorialStep") or 1)==3
  cookTitle.Text=training and "PRESS F / TAP WHEN WHITE REACHES GOLD" or (action.." • HIT THE GOLD ZONE")
  hit.Text=UIS.TouchEnabled and (inGold and "TAP NOW!" or ("TAP "..action)) or (inGold and "PRESS F NOW!" or (action.." [F]"));hit.Active=not state:GetAttribute("SkillHit")
  hit.BackgroundColor3=hit.Active and (inGold and C.gold or C.mint) or Color3.fromRGB(75,91,90)
  hit.Size=inGold and UDim2.fromOffset(112,40) or UDim2.fromOffset(108,36)
  result.Text=state:GetAttribute("SkillHit") and (string.upper(state:GetAttribute("CookQuality") or "Poor").." • "..tostring(state:GetAttribute("CookScore") or 0).."/100") or training and "Practice try • No penalty if you miss" or "Closer to gold = higher score"
  -- Local wrist movement gives cooking feedback without needing uploaded animations.
  local char=player.Character;local arm=char and (char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Torso"))
  local joint=arm and (arm:FindFirstChild("RightShoulder") or arm:FindFirstChild("Right Shoulder"))
  if joint and joint:IsA("Motor6D") then joint.Transform=CFrame.Angles(-.45+math.sin(now*10)*.2,0,.2);lastMotion=joint end
 elseif lastMotion and lastMotion.Parent then lastMotion.Transform=CFrame.identity;lastMotion=nil end
 local phase=state:GetAttribute("Phase");local step=state:GetAttribute("TutorialStep") or 1
 -- One-time refill lesson: shown the first time the active order's front stock is empty while the backroom has more.
 local order=state:GetAttribute("Order") or "";local kitSlot=Recipes.Slot(order)
 local carryingRefill=(state:GetAttribute("SupplyFood") or "")~="" and state:GetAttribute("SupplyMode")~="Delivery"
 local refillLesson=shop~=nil and phase=="Playing" and kitSlot~=nil and not state:GetAttribute("RefillTaught") and (state:GetAttribute("Event") or "")==""
  and (carryingRefill or (state:GetAttribute("OrderUnavailable") and (state:GetAttribute("Back"..({"Noodles","Rice","Tea"})[kitSlot]) or 0)>0))
 guide.Visible=shop~=nil and (refillLesson or step<=5) and phase~="Won" and phase~="Lost"
 guide.SkipTraining.Visible=not refillLesson
 local target=""
 if refillLesson then
  local letter=string.char(64+(Recipes.CookingSlot(order) or kitSlot))
  if carryingRefill then
   guideTitle.Text="NEW • REFILL 2 / 2";guideText.Text="Carry the crate to STATION "..letter.." and interact to refill. Your guest waits while you refill."
   target=Recipes.Station(order) or ""
  else
   guideTitle.Text="NEW • REFILL 1 / 2";guideText.Text="Front stock is empty! Take a crate from the glowing shelf in the backroom. Your guest waits while you refill."
   target=({"StockNoodles","StockRice","StockTea"})[kitSlot]
  end
 elseif guide.Visible then
  guideTitle.Text=steps[step][1];guideText.Text=steps[step][2];target=steps[step][3]
  if step==2 and recipe==nil then target=Recipes.Station(order) or "" end
 end
 highlight.Adornee=shop and shop:FindFirstChild(target);highlight.Enabled=gui.Enabled and highlight.Adornee~=nil
 updateDishPrompts(gui.Enabled and shop~=nil and (state:GetAttribute("Held") or "")~="" and (state:GetAttribute("Cooking") or "")=="")
 customer.Visible=shop~=nil and phase=="Playing" and state:GetAttribute("Event")=="" and (state:GetAttribute("CustomerStage")=="Ordering" or state:GetAttribute("CustomerStage")=="Arriving")
 customerText.Text=(state:GetAttribute("CustomerTitle") or "Guest")..((state:GetAttribute("CustomerKind")=="Reviewer") and " • BONUS REVIEW" or "")
 local msg=state:GetAttribute("TeamPing") or "";ping.Visible=msg~="" and shop~=nil;pingText.Text=msg
 pingHighlight.Adornee=shop and shop:FindFirstChild(state:GetAttribute("PingStation") or "");pingHighlight.Enabled=gui.Enabled and ping.Visible and pingHighlight.Adornee~=nil
 if networkError then feedbackText.Text=networkError;feedbackUntil=now+2;networkError=nil end
 sale.Visible=saleUntil>now
 review.Visible=reviewUntil>now
 local rushSeconds=math.max(0,math.ceil((state:GetAttribute("RushUntil") or 0)-now))
 rush.Visible=shop~=nil and state:GetAttribute("Phase")=="Playing" and rushSeconds>0 and not review.Visible
 rushText.Text="RUSH "..rushSeconds.."s • POPULARITY "..tostring(state:GetAttribute("Popularity") or 0).."/100"
 feedback.Visible=feedbackUntil>now and not sale.Visible
 if not gui.Enabled then highlight.Enabled=false;pingHighlight.Enabled=false end
end)
-- Storefront chase bulbs animate locally: owned shops chase, vacant shops glow warm, blackout turns the front dark.
task.spawn(function()
 local palette={Color3.fromRGB(255,92,170),Color3.fromRGB(255,214,92),Color3.fromRGB(92,232,255)}
 local warm,off=Color3.fromRGB(255,196,120),Color3.fromRGB(70,62,52)
 local shops=workspace:WaitForChild("MidnightShops")
 local step=0
 while true do
  step+=1
  local camera=workspace.CurrentCamera.CFrame.Position
  for _,model in shops:GetChildren() do
   local front=model:FindFirstChild("Storefront")
   -- Only animate shops near the camera; far fronts keep their last colours (cheaper on phones).
   local near=front and (model:GetPivot().Position-camera).Magnitude<220
   if near then
    local power=model:GetAttribute("StorefrontPower")~=false;local live=model:GetAttribute("StorefrontLive")==true
    local center,size=front:GetAttribute("AwningCenter"),front:GetAttribute("AwningSize")
    local offset=center and size and workspace.CurrentCamera.CFrame.Position-center
    local under=offset and math.abs(offset.X)<size.X/2 and math.abs(offset.Y)<size.Y/2 and math.abs(offset.Z)<size.Z/2
    -- From inside the shop the valance hangs across the counter and hides the guests, so fade it there too.
    local floor=model:FindFirstChild("ShopFloor")
    local inside=floor and math.abs(camera.X-floor.Position.X)<floor.Size.X/2+2 and math.abs(camera.Z-floor.Position.Z)<floor.Size.Z/2
     and camera.Y<floor.Position.Y+16
    under=under or inside
    for _,p in front:GetChildren() do
     local i=p:GetAttribute("ChaseIndex")
     local material=power and Enum.Material.Neon or Enum.Material.SmoothPlastic
     if p.Name=="AwningSlat" or p.Name=="AwningValance" then
      local fade=under and .85 or 0;if p.LocalTransparencyModifier~=fade then p.LocalTransparencyModifier=fade end
     elseif i then
      local color=not power and off or live and palette[(i+step)%#palette+1] or warm
      if p.Material~=material then p.Material=material end
      if p.Color~=color then p.Color=color end
     elseif p.Name=="NeonFrame" and p.Material~=material then p.Material=material end
    end
   end
  end
  task.wait(.15)
 end
end)
-- Ambient citizens: the server owns routes while each client smooths the replicated
-- root and poses nearby actors every rendered frame. This avoids visible 20 Hz steps.
task.spawn(function()
 local citizens=workspace:WaitForChild("MidnightCity"):WaitForChild("Citizens")
 local tracked={}
 local function track(model)
  if not model:IsA("Model") or tracked[model] then return end
  local record={parts={},connections={},seed=model:GetAttribute("CitizenSeed") or 1,phase=0,blend=0,speed=0}
  tracked[model]=record
  local function add(p)
   if p:IsA("BasePart") and p:GetAttribute("CitizenRest") then record.parts[p]={rest=p:GetAttribute("CitizenRest"),group=p:GetAttribute("CitizenGroup")} end
  end
  for _,p in model:GetChildren() do add(p) end
  table.insert(record.connections,model.ChildAdded:Connect(add))
  table.insert(record.connections,model.ChildRemoved:Connect(function(p)record.parts[p]=nil end))
 end
 for _,m in citizens:GetChildren() do track(m) end
 citizens.ChildAdded:Connect(track)
 citizens.ChildRemoved:Connect(function(m)
  local r=tracked[m];if r then for _,c in r.connections do c:Disconnect() end;tracked[m]=nil end
 end)
 game:GetService("RunService").RenderStepped:Connect(function(dt)
  local camera=workspace.CurrentCamera;if not camera then return end
  local now=os.clock()
  for model,r in tracked do
   local root=model.PrimaryPart
   if not root then continue end
   local targetCf=root.CFrame;local targetPos=targetCf.Position
   local nearby=(camera.CFrame.Position-targetPos).Magnitude<110
   if not nearby then
    r.farElapsed=(r.farElapsed or 0)+dt
    if r.active or r.farElapsed>=.1 then
     for p,v in r.parts do if p.Parent then p.CFrame=targetCf*v.rest end end
     r.farCf=targetCf;r.farElapsed=0
    end
    r.active=false;r.visualCf=nil;r.lastVisualPos=nil;r.speed=0;r.blend=0;continue
   end
   -- Exponential damping is framerate-independent. It absorbs uneven network
   -- replication without changing the authoritative Root or the citizen's route.
   local follow=1-math.exp(-18*dt)
   local previousCf=r.visualCf or r.farCf or targetCf
   r.visualCf=previousCf:Lerp(targetCf,follow);r.farCf=nil;r.farElapsed=0
   local cf=r.visualCf;local pos=cf.Position
   local measured=r.lastVisualPos and (pos-r.lastVisualPos).Magnitude/math.max(dt,.001) or 0
   r.lastVisualPos=pos
   r.speed+=(math.min(measured,10)-r.speed)*(1-math.exp(-10*dt))
   r.active=true;r.phase+=r.speed*dt*1.35
   r.blend+=(math.clamp(r.speed/5,0,1)-r.blend)*(1-math.exp(-9*dt))
   local stride=math.sin(r.phase)*.48*r.blend
   local idle=1-r.blend;local breath=math.sin(now*1.8+r.seed)*.035*idle
   local look=math.sin(now*.55+r.seed*1.7)*.22*idle
   local bob=math.abs(math.sin(r.phase))*.045*r.blend
   local function joint(pivot,rotation) return CFrame.new(pivot)*rotation*CFrame.new(-pivot) end
   local transforms={
    LeftArm=joint(Vector3.new(-1.02,3.35,0),CFrame.Angles(-stride+math.sin(now+r.seed)*.04*idle,0,-.025*idle)),
    RightArm=joint(Vector3.new(1.02,3.35,0),CFrame.Angles(stride-math.sin(now+r.seed)*.04*idle,0,.025*idle)),
    LeftLeg=joint(Vector3.new(-.4,1.5,0),CFrame.Angles(stride,0,0)),
    RightLeg=joint(Vector3.new(.4,1.5,0),CFrame.Angles(-stride,0,0)),
    Head=joint(Vector3.new(0,3.4,0),CFrame.Angles(0,look,0)),Body=CFrame.identity,
   }
   for p,v in r.parts do if p.Parent then
    local lift=(v.group=="LeftLeg" or v.group=="RightLeg") and 0 or breath+bob
    p.CFrame=cf*CFrame.new(0,lift,0)*(transforms[v.group] or CFrame.identity)*v.rest
   end end
  end
 end)
end)

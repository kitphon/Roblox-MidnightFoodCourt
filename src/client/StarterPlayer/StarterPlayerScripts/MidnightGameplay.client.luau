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
-- Player.AutoJumpEnabled is only copied on spawn, and the counter/countertop ledges can still read
-- as climbable. Apply both locks to every character; the map has no ladders or trusses.
local function lockCharacterMovement(char)
 local humanoid=char:WaitForChild("Humanoid",10);if not humanoid then return end
 humanoid.AutoJumpEnabled=false
 humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing,false)
end
if player.Character then task.spawn(lockCharacterMovement,player.Character) end
player.CharacterAdded:Connect(lockCharacterMovement)
-- Inside the kitchens the default occlusion camera stops exactly on a wall's surface,
-- so wall-mounted decor (tiled backsplash, shelves; not queryable on purpose) ends up
-- behind the near plane and the bottom of the screen turns into a flat white band.
-- After the default camera runs, keep a small gap in front of shop walls.
local CAMERA_WALL_GAP=.9
local cameraRay=RaycastParams.new();cameraRay.FilterType=Enum.RaycastFilterType.Include
Run:BindToRenderStep("MidnightCameraWallGap",Enum.RenderPriority.Camera.Value+1,function()
 local cam=workspace.CurrentCamera;local shops=workspace:FindFirstChild("MidnightShops")
 if not cam or not shops or cam.CameraType~=Enum.CameraType.Custom then return end
 local focus=cam.Focus.Position;local offset=cam.CFrame.Position-focus;local dist=offset.Magnitude
 if dist<1 then return end -- first person
 cameraRay.FilterDescendantsInstances={shops}
 local dir=offset.Unit;local from=focus;local travelled=0
 for _=1,4 do
  local hit=workspace:Raycast(from,dir*(dist+CAMERA_WALL_GAP-travelled),cameraRay)
  if not hit then return end
  local part=hit.Instance;local model=part:FindFirstAncestorOfClass("Model")
  -- see-through or people (guests, staff): look past them, as the default camera does
  if part.Transparency>.6 or (model and model:FindFirstChildOfClass("Humanoid")) then
   travelled+=(hit.Position-from).Magnitude+.05;from=hit.Position+dir*.05
  else
   local allowed=math.max(.5,travelled+(hit.Position-from).Magnitude-CAMERA_WALL_GAP)
   if allowed<dist then cam.CFrame=cam.CFrame-dir*(dist-allowed) end
   return
  end
 end
end)
local state=player:WaitForChild("MidnightState")
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local network=RS.MidnightNetwork
local gui=Instance.new("ScreenGui");gui.Name="MidnightGameplay";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=12;gui.Parent=player.PlayerGui
local root=Instance.new("Frame");root.Size=UDim2.fromOffset(960,640);root.AnchorPoint=Vector2.new(.5,.5);root.Position=UDim2.fromScale(.5,.5);root.BackgroundTransparency=1;root.Parent=gui
local scale=Instance.new("UIScale");scale.Parent=root
local C={bg=Color3.fromRGB(22,24,44),mint=Color3.fromRGB(102,232,196),gold=Color3.fromRGB(255,203,92),white=Color3.fromRGB(245,246,255)}
local function corner(o) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,16);c.Parent=o end
local function box(name,x,y,w,h)
 local f=Instance.new("Frame");f.Name=name;f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.BackgroundColor3=C.bg;f.BackgroundTransparency=.06;f.BorderSizePixel=0;f.Parent=root;corner(f)
 local s=Instance.new("UIStroke");s.Color=C.white;s.Transparency=.86;s.Thickness=1.5;s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;s.Parent=f;return f
end
local function text(p,name,value,x,y,w,h,size,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Text=value;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h);t.BackgroundTransparency=1;t.TextColor3=color or C.white;t.Font=Enum.Font.BuilderSansBold;t.TextSize=size or 15;t.TextWrapped=true;t.Parent=p;return t
end
local networkError
local busy=false
local function send(action,id)
 if busy then return end;busy=true
 task.spawn(function() local ok,r=pcall(function() return network.Command:InvokeServer(action,id) end);busy=false;if ok and r and (not r.Ok or action=="PassMeal") then networkError=r.Message elseif not ok then networkError="Could not connect. Please try again." end end)
end
local function button(p,name,value,x,y,w,h,fn)
 local b=Instance.new("TextButton");b.Name=name;b.Text=value;b.Position=UDim2.fromOffset(x,y);b.Size=UDim2.fromOffset(w,h);b.BackgroundColor3=C.mint;b.TextColor3=C.bg;b.TextSize=13;b.Font=Enum.Font.BuilderSansBold;b.BorderSizePixel=0;b.Parent=p;corner(b);b.Activated:Connect(fn);return b
end
local rankCard=box("RestaurantProgress",14,60,462,28)
local hud=player.PlayerGui:WaitForChild("MidnightHUD")
local topStats=hud:FindFirstChild("TopStats",true)
while not topStats do task.wait();topStats=hud:FindFirstChild("TopStats",true) end
rankCard.Parent=topStats
rankCard.BackgroundTransparency=1;rankCard:FindFirstChildOfClass("UIStroke"):Destroy()
-- Keep the always-visible header glanceable on a phone. Rank names belong in
-- Journey, where their meaning and rewards have room to be explained.
local levelText=text(rankCard,"Level","Lv. 1",0,0,120,18,15,C.gold)
levelText.TextXAlignment=Enum.TextXAlignment.Left
-- Spell out what the counter means ("6 more orders to Lv. 2") instead of a bare "0 / 6".
local progressText=text(rankCard,"Orders","6 more orders to Lv. 2  ›",120,0,342,18,14,C.mint)
progressText.TextXAlignment=Enum.TextXAlignment.Right
-- Phones render the top card at ~.6; larger rank text keeps it at 12 px or more there.
if UIS.TouchEnabled then
 levelText.Size=UDim2.fromOffset(120,26);levelText.TextSize=20
 progressText.Size=UDim2.fromOffset(342,26);progressText.TextSize=19
end
local progressBack=Instance.new("Frame");progressBack.Name="ProgressTrack";progressBack.Position=UDim2.fromOffset(0,21);progressBack.Size=UDim2.fromOffset(462,6);progressBack.BackgroundColor3=Color3.fromRGB(58,62,96);progressBack.BorderSizePixel=0;progressBack.Parent=rankCard;corner(progressBack)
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
local track=Instance.new("Frame");track.Name="TimingTrack";track.Position=UDim2.fromOffset(12,33);track.Size=UDim2.fromOffset(220,20);track.BackgroundColor3=Color3.fromRGB(58,62,96);track.BorderSizePixel=0;track.ClipsDescendants=true;track.Parent=cooking;corner(track)
local zone=Instance.new("Frame");zone.Name="PerfectZone";zone.Size=UDim2.fromScale(.15,1);zone.BackgroundColor3=C.gold;zone.BorderSizePixel=0;zone.Parent=track
local marker=Instance.new("Frame");marker.Name="TimingMarker";marker.Size=UDim2.fromOffset(4,24);marker.BackgroundColor3=C.white;marker.BorderSizePixel=0;marker.Parent=track
-- Per-dish minigame pieces (Recipes.Minigame); only the active kind's pieces are visible.
local zone2=zone:Clone();zone2.Name="PerfectZone2";zone2.Parent=track
local searGradient=Instance.new("UIGradient");searGradient.Name="SearGradient";searGradient.Enabled=false;searGradient.Parent=track
searGradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(236,150,140)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(224,160,64)),ColorSequenceKeypoint.new(.78,Color3.fromRGB(150,86,34)),ColorSequenceKeypoint.new(1,Color3.fromRGB(46,30,24))})
local pourFill=Instance.new("Frame");pourFill.Name="PourFill";pourFill.Size=UDim2.fromScale(0,1);pourFill.BorderSizePixel=0;pourFill.ZIndex=2;pourFill.Parent=track
local pourLine=Instance.new("Frame");pourLine.Name="PourLine";pourLine.Size=UDim2.new(0,3,1,0);pourLine.AnchorPoint=Vector2.new(.5,0);pourLine.BackgroundColor3=C.white;pourLine.BorderSizePixel=0;pourLine.ZIndex=3;pourLine.Parent=track
-- TOSS beats sit in an unclipped row over the track so their approach rings can grow past it.
local beatRow=Instance.new("Frame");beatRow.Name="BeatRow";beatRow.BackgroundTransparency=1;beatRow.Parent=cooking
local beats={}
for i=1,3 do
 local dot=Instance.new("Frame");dot.Name="Beat"..i;dot.AnchorPoint=Vector2.new(.5,.5);dot.Size=UDim2.fromOffset(18,18);dot.BackgroundColor3=C.gold;dot.BorderSizePixel=0;dot.Parent=beatRow
 local round=Instance.new("UICorner");round.CornerRadius=UDim.new(1,0);round.Parent=dot
 local ring=Instance.new("Frame");ring.Name="Ring";ring.AnchorPoint=Vector2.new(.5,.5);ring.Position=UDim2.fromScale(.5,.5);ring.BackgroundTransparency=1;ring.Parent=dot
 local ringRound=round:Clone();ringRound.Parent=ring
 local stroke=Instance.new("UIStroke");stroke.Color=C.white;stroke.Thickness=2;stroke.Parent=ring
 beats[i]={Dot=dot,Ring=ring,Stroke=stroke}
end
local visibleCookingPhase=0
local lastTimingInput=0
local pourHolding,pourHoldStart,visiblePourFill=false,0,0
-- Minigame inputs bypass the shared busy guard so a quick release or beat is never dropped.
local function sendSkill(report)
 task.spawn(function() pcall(function() network.Command:InvokeServer("CookSkill",report) end) end)
end
local function cookingActive() return (state:GetAttribute("Cooking") or "")~="" and state:GetAttribute("Phase")=="Playing" and not state:GetAttribute("SkillHit") end
local function timingAction()
 if not cookingActive() or state:GetAttribute("SkillKind")=="POUR" then return end
 local now=workspace:GetServerTimeNow();if now-lastTimingInput<.12 then return end;lastTimingInput=now
 sendSkill(string.format("%.4f",visibleCookingPhase))
end
local function pourPress()
 if not cookingActive() or state:GetAttribute("SkillKind")~="POUR" or pourHolding or (state:GetAttribute("SkillHoldStart") or 0)>0 then return end
 pourHolding=true;pourHoldStart=workspace:GetServerTimeNow();visiblePourFill=0
 sendSkill("down")
 return true
end
local function pourRelease()
 if not pourHolding then return end
 pourHolding=false
 sendSkill(string.format("up:%.4f",visiblePourFill))
end
local hit=button(cooking,"TimingAction","TOSS [F]",242,30,108,36,timingAction)
-- Track the exact touch/mouse input that started the pour: lifting the thumbstick finger
-- must not end it, while the pouring finger sliding off the button still does.
local pourInput
hit.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
  if pourPress() then pourInput=input end
 end
end)
UIS.InputEnded:Connect(function(input)
 if pourHolding and (input==pourInput or input.KeyCode==Enum.KeyCode.F or input.KeyCode==Enum.KeyCode.ButtonX) then pourInput=nil;pourRelease() end
end)
local result=text(cooking,"Quality","Hit the gold zone!",8,56,220,18,12,C.mint)
local guide=box("FirstShiftGuide",18,463,258,124)
local guideTitle=text(guide,"Step","",9,4,240,24,16,C.gold)
local guideText=text(guide,"Instruction","",10,28,238,62,13,C.white)
-- Long steps shrink to fit instead of clipping their last line.
guideText.TextScaled=true;guideText.TextYAlignment=Enum.TextYAlignment.Top
local guideFit=Instance.new("UITextSizeConstraint");guideFit.MaxTextSize=13;guideFit.MinTextSize=9;guideFit.Parent=guideText
-- Skip is a secondary action and needs a second tap, so a stray tap on the guide
-- cannot throw away the whole first-shift training.
local skipArmed=0
local skipButton
skipButton=button(guide,"SkipTraining","Skip",150,90,96,28,function()
 local now=os.clock()
 if now-skipArmed<3 then skipArmed=0;skipButton.Text="Skip";send("TutorialSkip");return end
 skipArmed=now;skipButton.Text="Sure? Tap again"
 task.delay(3,function() if skipArmed==now then skipArmed=0;skipButton.Text="Skip" end end)
end)
skipButton.BackgroundColor3=Color3.fromRGB(58,62,96);skipButton.TextColor3=C.white
-- Touch: the guide renders at ~.7, so it gets a taller bottom row for a 44 px Skip target
-- and a larger step title (both measured by tools/ui_audit).
if UIS.TouchEnabled then
 guide.Size=UDim2.fromOffset(258,190)
 skipButton.Position=UDim2.fromOffset(118,124);skipButton.Size=UDim2.fromOffset(130,62);skipButton.TextSize=20
 -- The step title may take two lines at phone size instead of shrinking or clipping.
 guideTitle.Size=UDim2.fromOffset(240,44);guideTitle.TextSize=17;guideTitle.TextWrapped=true
 guideTitle.TextYAlignment=Enum.TextYAlignment.Top
 guideText.Position=UDim2.fromOffset(10,50);guideText.Size=UDim2.fromOffset(238,70)
 guideFit.MaxTextSize=18;guideFit.MinTextSize=13
end
local steps={
 {"STEP 1 OF 5 • OPEN YOUR SHOP","Walk to the golden bell and open your shop.","StartShift"},
 {"STEP 2 OF 5 • COOK AN ORDER","Follow the dish icon to its cooking station and interact.",""},
 {"STEP 3 OF 5 • PRESS F IN GOLD","Press F or tap the action button when the white marker is in the gold zone. Practice only: you cannot fail.",""},
 {"STEP 4 OF 5 • SERVE YOUR GUEST","Carry your finished dish to the serving counter.","Serve"},
 {"STEP 5 OF 5 • FIRST UPGRADE","Buy an upgrade at the backroom Upgrade Desk to finish training.",""}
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
-- minLeft (screen px) keeps the timing card right of a visible training guide instead of covering it.
local function layoutTouch(size,minLeft)
 local width=math.min(420,size.X-32)
 local left=(size.X-width)/2
 if minLeft and left<minLeft then left=minLeft;width=math.max(260,math.min(width,size.X-16-left)) end
 cooking.Parent=gui;cooking.AnchorPoint=Vector2.new(0,1)
 cooking.Position=UDim2.new(0,left,1,-16);cooking.Size=UDim2.fromOffset(width,96)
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
-- Centre anchors let the phone readability scale grow both banners around the same middle point.
for _,frame in {feedback,sale} do
 frame.AnchorPoint=Vector2.new(.5,.5);frame.Position=UDim2.fromOffset(frame.Position.X.Offset+frame.Size.X.Offset/2,frame.Position.Y.Offset+frame.Size.Y.Offset/2)
end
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
 elseif cue=="FirstOrderReward" and type(score)=="table" then
  feedbackText.Text="FIRST ORDER!  +"..tostring(score.Coins or 0).." COINS  •  "..string.upper(score.Item or "REWARD").." UNLOCKED"
  feedbackUntil=workspace:GetServerTimeNow()+7;feedback.BackgroundColor3=Color3.fromRGB(83,62,29);sound("Perfect")
 elseif cue=="SaleBreakdown" and type(score)=="table" then
  local label=score.Kind=="Reviewer" and "Reviewer" or score.Kind=="Regular" and "Regular" or score.Kind=="Party" and "Party" or "Customer"
  local grade=string.upper(score.Quality or "Normal")..(tonumber(score.Score) and (" "..tostring(score.Score).."/100") or "")
  saleParts.Text=grade.."  •  Food $"..score.FoodValue..((tonumber(score.Bonus) or 0)>0 and (" + "..label.." bonus $"..score.Bonus) or "")
  saleTotal.Text="TOTAL +$"..score.Total..((score.Combo or 0)>=2 and (" • COMBO ×"..score.Combo) or (score.ComboLost or 0)>=2 and (" • COMBO ×"..score.ComboLost.." LOST") or "")..(score.FriendLevel and (" • RILEY ♥"..score.FriendLevel) or "");saleUntil=workspace:GetServerTimeNow()+4
 elseif cue=="ReviewResult" and type(score)=="table" then
  reviewTitle.Text=string.rep("★",score.Stars)..string.rep("☆",5-score.Stars).."  "..score.Stars.."/5"
  reviewReason.Text=score.Reason
  reviewImpact.Text="POPULARITY "..score.Popularity.."/100"..(score.Rush and "\nRUSH HOUR! More party visits for 60s" or "\nHigher popularity improves meal earnings")
  reviewUntil=workspace:GetServerTimeNow()+12;sound("Perfect")
 elseif cue=="CrewSignal" then sound(cue) end
end)
CAS:BindActionAtPriority("KitchenTiming",function(_,phase)
 if state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing" then
  if phase==Enum.UserInputState.Begin then timingAction();pourPress() elseif phase==Enum.UserInputState.End then pourRelease() end
  return Enum.ContextActionResult.Sink
 end
 return Enum.ContextActionResult.Pass
end,false,2500,Enum.KeyCode.F,Enum.KeyCode.ButtonX)
-- Some keyboard layouts/controllers can have a higher-priority action consume ContextActionService.
-- InputBegan provides a debounced fallback; timingAction prevents a duplicate request in the same frame.
UIS.InputBegan:Connect(function(input)
 if input.KeyCode==Enum.KeyCode.F then timingAction();pourPress() end
end)
local lastMotion
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow();local size=workspace.CurrentCamera.ViewportSize;scale.Scale=math.min(size.X/960,size.Y/640)
 local sideScale=math.max(scale.Scale,.01)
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
 -- Landscape touch: share the HUD task card's bottom line (canvas y 618) so both have the same bottom margin.
 if UIS.TouchEnabled and size.X>=size.Y then guideY=618-guide.Size.Y.Offset*guideScale end
 guide.Position=UDim2.fromOffset(guideX,guideY)
 -- Short landscape screens (phones): if the guide would cover the READY / IN BACK stock card, sit beside it instead.
 -- Uses the 960x640 canvas both HUD layers share (StockCard Position/Size x its SideCardScale),
 -- because AbsolutePosition across ScreenGuis is unreliable under device emulation.
  local stockCard=hud and hud:FindFirstChild("StockCard",true)
 if stockCard and stockCard.Visible then
  local cardScale=stockCard:FindFirstChild("SideCardScale");local f=cardScale and cardScale.Scale or .9
  if guideY<stockCard.Position.Y.Offset+stockCard.Size.Y.Offset*f+8/sideScale then
   guide.Position=UDim2.fromOffset(stockCard.Position.X.Offset+stockCard.Size.X.Offset*f+12/sideScale,guideY)
  end
 end
 if UIS.TouchEnabled then
  local portrait=size.X<size.Y
  local gs=guide:FindFirstChild("MobileGuideScale") or Instance.new("UIScale",guide);gs.Name="MobileGuideScale"
  if portrait then
   guide.Parent=gui;gs.Scale=.9;guide.Position=UDim2.fromOffset(16,math.max(16,size.Y-((state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing") and 124 or 24)-(kitchenButton and kitchenButton.AbsoluteSize.Y or 46)-16-guide.Size.Y.Offset*.9))
  else guide.Parent=root;gs.Scale=guideScale end
  if kitchenButton then
    -- Match the HUD canvas transform directly. AbsolutePosition across separate ScreenGuis is
    -- inconsistent in Studio's device emulator and previously put this button over the card.
    local carryingX,carryingY,carryingWidth,carryingHeight
    -- Looked up at this scope: the visibility rule below must see the card in both orientations.
    local carrying=hud and hud:FindFirstChild("CarryingCard",true)
    if portrait then
     carryingX=size.X-16-148*.9
     carryingY=100
     carryingWidth=148*.9*.9
     carryingHeight=190*.9*.9
    else
     -- Read the CarryingCard's own canvas Position/Size so the button follows any HUD margin change.
     local cardScale=carrying and carrying:FindFirstChild("SideCardScale");local f=cardScale and cardScale.Scale or .9
     local area=management.AbsoluteSize
     local canvasX=(area.X-960*sideScale)/2
     local canvasY=(area.Y-640*sideScale)/2
     carryingX=canvasX+(carrying and carrying.Position.X.Offset or 960-leftEdge-148*f)*sideScale
     carryingY=canvasY+(carrying and carrying.Position.Y.Offset or 118)*sideScale
     carryingWidth=(carrying and carrying.Size.X.Offset or 148)*f*sideScale
     carryingHeight=(carrying and carrying.Size.Y.Offset or 190)*f*sideScale
    end
    kitchenButton.AnchorPoint=Vector2.zero
    -- Reserve the same upper-right lane as the desktop Carrying card. On touch the
    -- management button occupies that lane only while the card is empty, avoiding a
    -- second stack beside the jump control when the larger readable card is visible.
    kitchenButton.Visible=not (carrying and carrying.Visible)
    -- 44 px is the minimum comfortable touch target (UI audit touch-target rule).
    kitchenButton.Position=UDim2.fromOffset(carryingX,carryingY+math.min(64,math.max(0,(carryingHeight-44)/2)))
    kitchenButton.Size=UDim2.fromOffset(carryingWidth,44)
  end
  -- Landscape: the guide and the bottom timing card share the bottom edge, so start the card
  -- beside the guide while both show. Both live in this ScreenGui, so AbsolutePosition agrees.
  local besideGuide=not portrait and guide.Visible and guide.Parent==root and guide.AbsolutePosition.X+guide.AbsoluteSize.X+12 or nil
  layoutTouch(size,besideGuide)
 end
 -- Phones shrink the canvas to ~.6: enlarge the sale receipt and quality banner toward ~.75 effective.
 local receiptScale=UIS.TouchEnabled and size.X>=size.Y and math.clamp(.75/sideScale,1,1.35) or 1
 for _,frame in {sale,feedback} do
  local s=frame:FindFirstChild("ReadabilityScale") or Instance.new("UIScale");s.Name="ReadabilityScale";s.Scale=receiptScale;s.Parent=frame
 end
 local pg=player.PlayerGui;local manage=pg:FindFirstChild("MidnightManagement");local style=pg:FindFirstChild("MidnightStyleShop")
 local modal=(manage and manage:FindFirstChild("KitchenPanel") and manage.KitchenPanel.Visible) or (style and style:FindFirstChild("StylePanel") and style.StylePanel.Visible)
 local photo=pg:FindFirstChild("MidnightHUD") and not pg.MidnightHUD.Enabled
 gui.Enabled=not modal and not photo
 local id=player:GetAttribute("ShopId") or 0;local shop=id>0 and workspace.MidnightShops:FindFirstChild("Shop"..id) or nil
 rankCard.Visible=shop~=nil
 local level=state:GetAttribute("RestaurantTier") or 1
 local served=state:GetAttribute("CareerServed") or 0
 local nextAt=state:GetAttribute("NextRankAt") or 6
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
 levelText.Text="Lv. "..level..(level>=5 and stars>0 and ("  ★"..stars) or "")
 -- After Kitchen Legend the bar tracks progress to the next Legend Star (every 50 orders from 125).
 local starsMaxed=level>=5 and nextAt<=served
 local left=math.max(0,nextAt-served)
 local orders=left.." more order"..(left==1 and "" or "s")
 progressText.Text=(level<5 and (orders.." to Lv. "..(level+1))
  or starsMaxed and "All Legend Stars earned"
  or (orders.." to the next ★")).."  ›"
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
  local progress=math.clamp(1-(ending-now)/duration,0,1)
  local kind=state:GetAttribute("SkillKind") or "TAP"
  local targets={};for v in string.gmatch(state:GetAttribute("SkillTargets") or "","[^,]+") do table.insert(targets,tonumber(v)) end
  if #targets==0 then targets={state:GetAttribute("SkillTarget") or .65} end
  local hitMask=state:GetAttribute("SkillHitMask") or ""
  local done=state:GetAttribute("SkillHit")==true
  -- Perfect half-window on the track: the same shared tuning the server grades with,
  -- widened for short cooks (RecipeCatalog.SkillScale).
  local half=Recipes.SkillPerfectHalf(kind,duration)
  -- TAP: one out-and-back sweep gives time to read the target instead of losing the only
  -- attempt while the card appears. SEAR/FOLD/TOSS sweep once, left to right.
  local fraction=kind=="TAP" and 1-math.abs(1-2*progress) or progress
  visibleCookingPhase=fraction
  if not done and (state:GetAttribute("SkillHoldStart") or 0)<=0 and not pourHolding then visiblePourFill=0 end
  if pourHolding then visiblePourFill=math.min(1.25,(now-pourHoldStart)/math.max(.1,duration*Recipes.SkillTuning.PourFillShare)) end
  if kind~="POUR" or done then pourHolding=false end
  local markerOn=kind=="TAP" or kind=="SEAR" or kind=="FOLD"
  marker.Visible=markerOn;marker.Position=UDim2.fromScale(fraction,0)
  marker.BackgroundColor3=kind=="SEAR" and C.bg or C.white
  zone.Visible=kind~="TOSS";zone2.Visible=kind=="FOLD"
  zone.Size=UDim2.fromScale(half*2,1);zone2.Size=zone.Size
  zone.Position=UDim2.fromScale(targets[1]-half,0)
  if kind=="FOLD" then zone2.Position=UDim2.fromScale((targets[2] or .7)-half,0) end
  zone.BackgroundTransparency=(kind=="FOLD" and hitMask:sub(1,1)=="1") and .7 or (kind=="SEAR" and .35 or 0)
  zone2.BackgroundTransparency=hitMask:sub(2,2)=="1" and .7 or 0
  searGradient.Enabled=kind=="SEAR"
  track.BackgroundColor3=kind=="SEAR" and C.white or Color3.fromRGB(58,62,96)
  pourFill.Visible=kind=="POUR";pourLine.Visible=kind=="POUR"
  if kind=="POUR" then
   local c=recipe and recipe.Color;pourFill.BackgroundColor3=c and Color3.fromRGB(c[1],c[2],c[3]) or C.mint
   pourFill.Size=UDim2.fromScale(math.min(1,visiblePourFill),1);pourLine.Position=UDim2.fromScale(targets[1],0)
   if visiblePourFill>1 then pourFill.BackgroundColor3=Color3.fromRGB(226,92,92) end
  end
  beatRow.Visible=kind=="TOSS";beatRow.Position=track.Position;beatRow.Size=track.Size
  local nearBeat=false
  for i,b in beats do
   local t=targets[i];b.Dot.Visible=kind=="TOSS" and t~=nil
   if b.Dot.Visible then
    local hitBeat=hitMask:sub(i,i)=="1";local ahead=t-progress
    b.Dot.Position=UDim2.fromScale(t,.5)
    b.Dot.BackgroundColor3=hitBeat and Color3.fromRGB(70,74,104) or (math.abs(ahead)<=half and C.gold or Color3.fromRGB(150,120,60))
    -- Approach ring shrinks onto its beat; tap as it closes.
    local ringOn=not hitBeat and ahead>-half and ahead<.3
    b.Ring.Visible=ringOn;b.Ring.Size=UDim2.fromOffset(18+math.max(0,ahead)*100,18+math.max(0,ahead)*100)
    if ringOn and math.abs(ahead)<=half then nearBeat=true end
   end
  end
  local inGold=false
  if kind=="TAP" or kind=="SEAR" then inGold=math.abs(fraction-targets[1])<=half
  elseif kind=="FOLD" then local i=#hitMask:gsub("0","")+1;inGold=targets[i]~=nil and math.abs(fraction-targets[i])<=half
  elseif kind=="TOSS" then inGold=nearBeat
  else inGold=pourHolding and math.abs(visiblePourFill-targets[1])<=half end
  local training=(state:GetAttribute("TutorialStep") or 1)==3
  local touch=UIS.TouchEnabled
  local titles={TAP="TAP • HIT THE GOLD ZONE",SEAR="SEAR • TAP WHEN IT TURNS GOLDEN",TOSS="TOSS • TAP ON EVERY BEAT",FOLD="FOLD • TAP BOTH GOLD MARKS",POUR=touch and "POUR • HOLD, RELEASE AT THE LINE" or "POUR • HOLD F, RELEASE AT THE LINE"}
  cookTitle.Text=training and "PRESS F / TAP WHEN WHITE REACHES GOLD" or titles[kind] or titles.TAP
  -- The classic TAP sweep keeps its dish verb (training shows "TAP TOSS", not "TAP TAP").
  local shapeVerb=recipe and (recipe.Shape=="Cup" or recipe.Shape=="Mug" or recipe.Shape=="Soda") and "POUR" or recipe and recipe.Shape=="Burger" and "FLIP" or "TOSS"
  local verb=kind=="TAP" and shapeVerb or kind
  if kind=="POUR" then hit.Text=pourHolding and (inGold and "RELEASE NOW!" or "POURING…") or (touch and "HOLD TO POUR" or "HOLD [F]")
  else hit.Text=touch and (inGold and "TAP NOW!" or ("TAP "..verb)) or (inGold and "PRESS F NOW!" or (verb.." [F]")) end
  hit.Active=not done
  hit.BackgroundColor3=hit.Active and (inGold and C.gold or C.mint) or Color3.fromRGB(70,74,104)
  hit.Size=inGold and UDim2.fromOffset(112,40) or UDim2.fromOffset(108,36)
  local progressText=(kind=="TOSS" or kind=="FOLD") and (#hitMask:gsub("0","").."/"..#targets.." • ") or ""
  result.Text=done and (string.upper(state:GetAttribute("CookQuality") or "Poor").." • "..tostring(state:GetAttribute("CookScore") or 0).."/100")
   or (training or state:GetAttribute("SkillPractice")) and (progressText.."Practice try • No penalty if you miss")
   or (progressText..(kind=="POUR" and "Closer to the line = higher score" or "Closer to gold = higher score"))
  -- Local wrist movement gives cooking feedback without needing uploaded animations.
  local char=player.Character;local arm=char and (char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Torso"))
  local joint=arm and (arm:FindFirstChild("RightShoulder") or arm:FindFirstChild("Right Shoulder"))
  if joint and joint:IsA("Motor6D") then joint.Transform=CFrame.Angles(-.45+math.sin(now*10)*.2,0,.2);lastMotion=joint end
 elseif lastMotion and lastMotion.Parent then lastMotion.Transform=CFrame.identity;lastMotion=nil end
 local phase=state:GetAttribute("Phase");local step=state:GetAttribute("TutorialStep") or 1
 -- One-time refill lesson: shown the first time the active order's front stock is empty while the backroom has more.
 local order=state:GetAttribute("Order") or "";local stockSlot=Recipes.CookingSlot(order)
 local carryingRefill=(state:GetAttribute("SupplyFood") or "")~="" and state:GetAttribute("SupplyMode")~="Delivery"
 -- Do not open a new two-step lesson in the last 30 s of a shift; the task card still says
 -- REFILL FROM BACKROOM, and the lesson waits for a shift with time to finish it. A crate already
 -- in hand keeps its 2/2 step to the end.
 local refillLesson=shop~=nil and phase=="Playing" and stockSlot~=nil and not state:GetAttribute("RefillTaught") and (state:GetAttribute("Event") or "")==""
  and (carryingRefill or ((state:GetAttribute("Time") or 0)>=30 and state:GetAttribute("OrderUnavailable") and (state:GetAttribute("BackStation"..stockSlot) or 0)>0))
 -- One-time restock lesson for the owner: shown when a kit has no front or backroom stock left, until the first mall delivery.
 local emptyKit
 local supplyMode=state:GetAttribute("SupplyMode") or ""
 local carriedKit=supplyMode=="Backroom" and tonumber((state:GetAttribute("SupplyFood") or ""):match("^STATION_(%d)$")) or nil
 local unlockedMenu=shop and Recipes.MenuForModel(shop,shop:GetAttribute("AppliedStyleTheme") or "") or {}
 for slot in unlockedMenu do
  if slot~=carriedKit and (state:GetAttribute("FrontStation"..slot) or 0)+(state:GetAttribute("BackStation"..slot) or 0)<=0 then emptyKit=slot;break end
 end
 local restockLesson=shop~=nil and not refillLesson and player:GetAttribute("Role")=="Owner" and not state:GetAttribute("RestockTaught")
  and (state:GetAttribute("Event") or "")=="" and (emptyKit~=nil or supplyMode=="Delivery")
 guide.Visible=shop~=nil and (refillLesson or restockLesson or step<=5) and phase~="Won" and phase~="Lost"
 guide.SkipTraining.Visible=not refillLesson and not restockLesson
 local target="";local worldTarget
 if restockLesson then
  local menu=shop and Recipes.FullMenuForModel(shop,shop:GetAttribute("AppliedStyleTheme") or "") or {}
  local emptyRecipe=Recipes.Get(menu[emptyKit or 1]);local kitName=(emptyRecipe and emptyRecipe.Name or "dish").." ingredients"
  local checkout=workspace:FindFirstChild("MidnightCity") and workspace.MidnightCity:FindFirstChild("SuppliesCheckout",true)
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local atMall=checkout and root and (root.Position-checkout.Position).Magnitude<40
  if supplyMode=="Delivery" then
   guideTitle.Text="NEW • BUY SUPPLIES 3 / 3";guideText.Text="Take the BUS back to your kitchen, then interact with any glowing backroom shelf to store the crates."
   target="StockStation"..(emptyKit or 1)
  elseif atMall then
   guideTitle.Text="NEW • BUY SUPPLIES 2 / 3";guideText.Text="Interact with the glowing supply counter and buy "..kitName.." with your Cash."
   worldTarget=checkout
  else
   guideTitle.Text="NEW • BUY SUPPLIES 1 / 3";guideText.Text=kitName.." ran out! Ingredients come from the MALL. Take the BUS at the glowing stop by your kitchen."
   local stops=workspace:FindFirstChild("MidnightCity") and workspace.MidnightCity:FindFirstChild("BusStops")
   worldTarget=stops and stops:FindFirstChild("Shop"..tostring(player:GetAttribute("ShopId")))
  end
 elseif refillLesson then
  if carryingRefill then
   guideTitle.Text="NEW • REFILL 2 / 2";guideText.Text="Carry the crate to the "..((Recipes.Get(order) and Recipes.Get(order).Name) or "matching").." cooking station and interact to refill. Your guest waits while you refill."
   target=Recipes.Station(order) or ""
  else
   guideTitle.Text="NEW • REFILL 1 / 2";guideText.Text="Front stock is empty! Take a crate from the glowing shelf in the backroom. Your guest waits while you refill."
   target="StockStation"..stockSlot
  end
 elseif guide.Visible then
  guideTitle.Text=steps[step][1];guideText.Text=steps[step][2];target=steps[step][3]
  if step==2 and recipe==nil then target=Recipes.Station(order) or "" end
  -- Step 5 must agree with the task card: keep serving during a shift, and only point at the
  -- desk (which the task card then also targets) once the shift is over and Cash covers an upgrade.
  if step==5 then
   local actions=shop and shop:FindFirstChild("WorldActions");local desk=actions and actions:FindFirstChild("Upgrade")
   if phase=="Playing" or phase=="Closed" then
    guideText.Text="Keep serving guests to earn Cash. After this shift, buy an upgrade at the backroom Upgrade Desk."
   elseif state:GetAttribute("UpgradeAffordable") and player:GetAttribute("Role")=="Owner" then
    guideText.Text="Walk to the glowing Upgrade Desk in the backroom and buy any upgrade to finish training."
    worldTarget=desk
   else
    guideText.Text="Earn more Cash this shift, then buy an upgrade at the backroom Upgrade Desk. Ring the bell to start."
    target="StartShift"
   end
  end
 end
 highlight.Adornee=worldTarget or shop and shop:FindFirstChild(target);highlight.Enabled=gui.Enabled and highlight.Adornee~=nil
 updateDishPrompts(gui.Enabled and shop~=nil and (state:GetAttribute("Held") or "")~="" and (state:GetAttribute("Cooking") or "")=="")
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
     if p.Name=="AwningSlat" or p.Name=="AwningValance" or p.Name=="AwningFrame" then
      local fade=under and .85 or 0;if p.LocalTransparencyModifier~=fade then p.LocalTransparencyModifier=fade end
     elseif i then
      local color=not power and off or live and palette[(i+step)%#palette+1] or warm
      if p.Material~=material then p.Material=material end
      if p.Color~=color then p.Color=color end
     elseif p.Name=="NeonFrame" and p.Material~=material then p.Material=material end
    end
    -- Theme lamps/LEDs (StyleRenderer PowerGlow) go dark with the shop lights; only re-walk on a change.
    for _,name in {"ShopStyle","LocalStylePreview"} do
     local style=model:FindFirstChild(name)
     if style and style:GetAttribute("GlowPower")~=power then
      style:SetAttribute("GlowPower",power)
      for _,p in style:GetDescendants() do if p:GetAttribute("PowerGlow") then p.Material=power and Enum.Material.Neon or Enum.Material.SmoothPlastic end end
     end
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
-- Shop employees use an invisible authoritative root like town citizens. Smooth
-- their visible parts locally so the quarter-second shop simulation tick is not visible.
task.spawn(function()
 local shops=workspace:WaitForChild("MidnightShops")
 local tracked={}
 local function track(model)
  if not model:IsA("Model") or tracked[model] or not model.Parent or model.Parent.Name~="Employees" then return end
  tracked[model]={visualCf=nil,parts={}}
 end
 for _,v in shops:GetDescendants() do if v:IsA("Model") and v.Parent and v.Parent.Name=="Employees" then track(v) end end
 shops.DescendantAdded:Connect(track)
 shops.DescendantRemoving:Connect(function(v) tracked[v]=nil end)
 Run.RenderStepped:Connect(function(dt)
  local camera=workspace.CurrentCamera;if not camera then return end
  local follow=1-math.exp(-16*dt)
  for model,r in tracked do
   local root=model.PrimaryPart
   if not model.Parent or not root then continue end
   local target=root.CFrame
   if (camera.CFrame.Position-target.Position).Magnitude>100 then r.visualCf=target else r.visualCf=(r.visualCf or target):Lerp(target,follow) end
   table.clear(r.parts)
   for _,p in model:GetDescendants() do
    local rest=p:IsA("BasePart") and p:GetAttribute("WorkerRest")
    if rest then r.parts[p]={rest=rest,group=p:GetAttribute("WorkerGroup")} end
   end
   local moving=model:GetAttribute("Activity")=="Walking"
   local swing=moving and math.sin(os.clock()*12)*.45 or 0
   for p,v in r.parts do if p.Parent then
    local angle=v.group=="LeftLeg" and -swing or v.group=="RightLeg" and swing or v.group=="LeftArm" and swing or v.group=="RightArm" and -swing or 0
    local pivot=CFrame.new(v.rest.Position)
    p.CFrame=r.visualCf*pivot*(angle~=0 and CFrame.Angles(angle,0,0) or CFrame.identity)*pivot:Inverse()*v.rest
   end end
  end
 end)
end)
-- Street traffic: the server moves only each car's root. Smooth it here, place the body from CarRest offsets
-- and roll the wheels by the distance travelled.
task.spawn(function()
 local traffic=workspace:WaitForChild("MidnightCity"):WaitForChild("Traffic")
 local tracked={}
 local function track(model)
  if not model:IsA("Model") or tracked[model] then return end
  local record={parts={},roll=0}
  tracked[model]=record
  local function add(p) if p:IsA("BasePart") and p:GetAttribute("CarRest") then record.parts[p]={rest=p:GetAttribute("CarRest"),wheel=p:GetAttribute("CarWheel")==true} end end
  for _,p in model:GetChildren() do add(p) end
  record.connection=model.ChildAdded:Connect(add)
  -- Local solid box that follows the drawn car, so the player's own (client-simulated) character bumps into it.
  local size=model:GetAttribute("HitboxSize")
  if typeof(size)=="Vector3" then
   local box=Instance.new("Part");box.Name="CarHitbox";box.Size=size;box.Transparency=1;box.Anchored=true
   box.CanCollide=true;box.CanTouch=false;box.CanQuery=false;box.CastShadow=false
   box.CFrame=(model.PrimaryPart and model.PrimaryPart.CFrame or CFrame.new())*CFrame.new(0,model:GetAttribute("HitboxY") or size.Y/2,0)
   box.Parent=workspace
   record.parts[box]={rest=CFrame.new(0,model:GetAttribute("HitboxY") or size.Y/2,0)}
   record.box=box
  end
 end
 for _,m in traffic:GetChildren() do track(m) end
 traffic.ChildAdded:Connect(track)
 traffic.ChildRemoved:Connect(function(m) local r=tracked[m];if r then r.connection:Disconnect();if r.box then r.box:Destroy() end;tracked[m]=nil end end)
 Run.RenderStepped:Connect(function(dt)
  local camera=workspace.CurrentCamera;if not camera then return end
  for model,r in tracked do
   local root=model.PrimaryPart
   if not root then continue end
   local target=root.CFrame
   local previous=r.cf or target
   -- A turnaround far out of town swaps lanes in one step; jump instead of sliding across.
   if (target.Position-previous.Position).Magnitude>25 then previous=target end
   local near=(camera.CFrame.Position-target.Position).Magnitude<300
   local cf=near and previous:Lerp(target,1-math.exp(-14*dt)) or target
   r.roll+=(cf.Position-previous.Position).Magnitude;r.cf=cf
   if not near then
    r.far=(r.far or 0)+dt
    if r.far<.15 then continue end
    r.far=0
   end
   local spin=CFrame.Angles(r.roll,0,0)
   for p,v in r.parts do if p.Parent then p.CFrame=cf*v.rest*(v.wheel and spin or CFrame.identity) end end
  end
 end)
end)

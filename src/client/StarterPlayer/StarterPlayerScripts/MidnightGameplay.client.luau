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
-- The compact top bar's last column (HUD StatLevel): "Lv. N", a short "6 to Lv. 2" line and a
-- thin progress bar. Rank names and the full wording live in Journey (tap the column).
local levelColumn=topStats:WaitForChild("StatLevel")
local LEVEL_W,LEVEL_H=levelColumn.Size.X.Offset,levelColumn.Size.Y.Offset
rankCard.Parent=levelColumn;rankCard.Position=UDim2.fromOffset(0,0);rankCard.Size=UDim2.fromScale(1,1)
rankCard.BackgroundTransparency=1;rankCard:FindFirstChildOfClass("UIStroke"):Destroy()
-- Phones render the top bar at ~.78 effective; touch sizes keep the small line at 12 px or more.
local levelText=text(rankCard,"Level","Lv. 1",0,4,LEVEL_W,UIS.TouchEnabled and 26 or 22,UIS.TouchEnabled and 22 or 18,C.gold)
local progressText=text(rankCard,"Orders","6 to Lv. 2 ›",0,UIS.TouchEnabled and 28 or 25,LEVEL_W,UIS.TouchEnabled and 16 or 15,UIS.TouchEnabled and 16 or 13,C.mint)
progressText.TextWrapped=false;progressText.TextScaled=true
local progressFit=Instance.new("UITextSizeConstraint");progressFit.MaxTextSize=progressText.TextSize;progressFit.MinTextSize=11;progressFit.Parent=progressText
local progressBack=Instance.new("Frame");progressBack.Name="ProgressTrack";progressBack.Position=UDim2.fromOffset(10,LEVEL_H-9);progressBack.Size=UDim2.fromOffset(LEVEL_W-20,4);progressBack.BackgroundColor3=Color3.fromRGB(58,62,96);progressBack.BorderSizePixel=0;progressBack.Parent=rankCard;corner(progressBack)
local progressFill=Instance.new("Frame");progressFill.Name="ProgressFill";progressFill.Size=UDim2.fromScale(0,1);progressFill.BackgroundColor3=C.mint;progressFill.BorderSizePixel=0;progressFill.Parent=progressBack;corner(progressFill)
local rankOpen=Instance.new("TextButton");rankOpen.Name="OpenJourney";rankOpen.Size=UDim2.fromScale(1,1);rankOpen.BackgroundTransparency=1;rankOpen.Text="";rankOpen.Parent=rankCard
rankOpen.Activated:Connect(function() local event=player.PlayerGui:FindFirstChild("OpenMidnightManagement");if event then event:Fire("Journey") end end)
local lastShop,lastLevel,lastServed,lastNext,lastStars
-- The minigame card takes the bottom task-card spot while cooking (the HUD hides its task and
-- COOKING cards meanwhile), so the bottom of the screen always holds one action card.
local cooking=box("CookingSkill",300,532,360,86);cooking.Visible=false
-- Thin cook-timer bar along the card's bottom edge (replaces the separate COOKING card).
local cookTimer=Instance.new("Frame");cookTimer.Name="CookTimer";cookTimer.Position=UDim2.new(0,14,1,-7);cookTimer.Size=UDim2.new(1,-28,0,3);cookTimer.BackgroundColor3=Color3.fromRGB(58,62,96);cookTimer.BorderSizePixel=0;cookTimer.Parent=cooking
local cookTimerFill=Instance.new("Frame");cookTimerFill.Name="Fill";cookTimerFill.Size=UDim2.fromScale(0,1);cookTimerFill.BackgroundColor3=C.gold;cookTimerFill.BorderSizePixel=0;cookTimerFill.Parent=cookTimer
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
 {"STEP 1 OF 5 • OPEN YOUR SHOP","Ring the golden bell to open.","StartShift"},
 {"STEP 2 OF 5 • COOK AN ORDER","Cook the dish at its glowing station.",""},
 {"STEP 3 OF 5 • PRESS F IN GOLD","Tap or press F when white hits gold. Practice only!",""},
 {"STEP 4 OF 5 • SERVE YOUR GUEST","Take the dish to the serving counter.","Serve"},
 {"STEP 5 OF 5 • FIRST UPGRADE","Buy an upgrade at the backroom desk.",""}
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
 cooking.Position=UDim2.new(0,left,1,-16);cooking.Size=UDim2.fromOffset(width,102)
 cookTitle.Size=UDim2.fromOffset(width-16,22)
 track.Size=UDim2.fromOffset(width-156,20);track.Position=UDim2.fromOffset(12,36)
 hit.Position=UDim2.fromOffset(width-132,29);hit.Size=UDim2.fromOffset(120,48)
 result.Position=UDim2.fromOffset(8,73);result.Size=UDim2.fromOffset(width-16,20)

end
-- One notice lane replaces the separate centre-screen banners (quality, sale receipt, level up,
-- review, rush, crew signal, combo/stamp/repair pops). Only one notice shows at a time, high on the
-- screen so the play area stays clear; the rest wait in a short queue. Tap a notice to skip it.
-- A disturbance keeps the HUD event card in this same spot; transient notices briefly cover it
-- (MidnightCityHUD reads the NoticeActive attribute on this ScreenGui).
local NOTICE_TOP=125
local notice=box("NoticeLane",290,NOTICE_TOP,380,60);notice.Visible=false
notice.AnchorPoint=Vector2.new(.5,0);notice.Position=UDim2.fromOffset(480,NOTICE_TOP)
local noticeTitle=text(notice,"Title","",10,5,360,28,22,C.gold)
local noticeDetail=text(notice,"Detail","",10,33,360,22,14,C.white)
-- Touch renders the canvas at ~.6 x ~1.26 readability; 16 keeps the detail line at 12 px or more.
noticeDetail.TextSize=UIS.TouchEnabled and 16 or 14
-- The detail line grows with its wrapped text and the notice grows around it.
noticeDetail.Size=UDim2.fromOffset(360,0);noticeDetail.AutomaticSize=Enum.AutomaticSize.Y;noticeDetail.TextYAlignment=Enum.TextYAlignment.Top
notice.Size=UDim2.fromOffset(380,40);notice.AutomaticSize=Enum.AutomaticSize.Y
local noticePad=Instance.new("UIPadding");noticePad.PaddingBottom=UDim.new(0,8);noticePad.Parent=notice
noticeTitle.TextScaled=true;local titleFit=Instance.new("UITextSizeConstraint");titleFit.MaxTextSize=22;titleFit.MinTextSize=14;titleFit.Parent=noticeTitle
local noticeScale=Instance.new("UIScale");noticeScale.Name="ReadabilityScale";noticeScale.Parent=notice
local noticeSkip=Instance.new("TextButton");noticeSkip.Name="Skip";noticeSkip.Size=UDim2.fromScale(1,1);noticeSkip.BackgroundTransparency=1;noticeSkip.Text="";noticeSkip.Parent=notice
local noticeQueue,currentNotice,noticeUntil,noticeShownAt={},nil,0,0
-- n = {Kind, Title, Detail, Color, Bg, Duration, Replace (same kind replaces), Yield (cut short when others wait)}
local function notify(n)
 n.Duration=n.Duration or 2.5
 if n.Replace then
  if currentNotice and currentNotice.Kind==n.Kind then noticeUntil=0 end
  for i=#noticeQueue,1,-1 do if noticeQueue[i].Kind==n.Kind then table.remove(noticeQueue,i) end end
 end
 if #noticeQueue>=4 then table.remove(noticeQueue,1) end
 table.insert(noticeQueue,n)
end
noticeSkip.Activated:Connect(function() if currentNotice then noticeUntil=0 end end)
local function drawNotice(title,detail,color,bg)
 noticeTitle.Text=title;noticeTitle.TextColor3=color or C.gold
 noticeDetail.Text=detail or "";noticeDetail.Visible=noticeDetail.Text~=""
 notice.BackgroundColor3=bg or C.bg
end

local highlight=Instance.new("Highlight");highlight.Name="TrainingTarget";highlight.FillTransparency=.85;highlight.FillColor=C.mint;highlight.OutlineColor=C.mint;highlight.Enabled=false;highlight.Parent=workspace
local pingHighlight=highlight:Clone();pingHighlight.Name="CrewSignalTarget";pingHighlight.FillColor=C.gold;pingHighlight.OutlineColor=C.gold;pingHighlight.Parent=workspace
local pulse
local function sound(cue)
 local source=game.SoundService:FindFirstChild(cue=="Perfect" and "MK_Cash" or "MK_Ding")
 if source then local s=source:Clone();s.Volume=.35;s.PlaybackSpeed=cue=="Perfect" and 1.45 or 1.12;s.Parent=game.SoundService;s:Play();game.Debris:AddItem(s,3) end
end
local GOLD_BG,MINT_BG,RED_BG=Color3.fromRGB(83,62,29),Color3.fromRGB(31,82,70),Color3.fromRGB(80,26,40)
-- Owner /admin replies appear in the chat window; a support gift shows in the notice lane.
RS.MidnightFeedback.OnClientEvent:Connect(function(cue,data)
 if type(data)~="table" or type(data.Text)~="string" then return end
 if cue=="AdminReply" then
  local ok=pcall(function() game:GetService("TextChatService"):WaitForChild("TextChannels"):WaitForChild("RBXGeneral"):DisplaySystemMessage("[Admin] "..data.Text) end)
  if not ok then notify({Kind="Admin",Title="ADMIN",Detail=data.Text,Color=C.mint,Bg=MINT_BG,Duration=5}) end
 elseif cue=="SupportGift" then
  notify({Kind="Gift",Title=string.upper(data.Text),Color=C.gold,Bg=GOLD_BG,Duration=4});sound("Perfect")
 end
end)
RS.MidnightFeedback.OnClientEvent:Connect(function(cue,score)
 if cue=="Perfect" or cue=="Good" or cue=="Fair" or cue=="Poor" then
  notify({Kind="Quality",Title=string.upper(cue).."  •  "..tostring(score or 0).."/100",Bg=cue=="Perfect" and GOLD_BG or nil,Duration=1.6,Replace=true,Yield=true})
  sound(cue)
 elseif cue=="TrainingGrace" then
  notify({Kind="Quality",Title="PRACTICE COMPLETE",Detail="GOOD 70/100",Color=C.mint,Bg=MINT_BG,Duration=2.5,Replace=true});sound("Good")
 elseif cue=="FirstOrderReward" and type(score)=="table" then
  notify({Kind="FirstOrder",Title="FIRST ORDER!  +"..tostring(score.Coins or 0).." COINS",Detail=string.upper(score.Item or "REWARD").." UNLOCKED",Bg=GOLD_BG,Duration=4});sound("Perfect")
 elseif cue=="SaleBreakdown" and type(score)=="table" then
  -- The cook's quality notice and this sale describe one dish, so the sale replaces it.
  local label=score.Kind=="Reviewer" and "Reviewer" or score.Kind=="Regular" and "Regular" or score.Kind=="Party" and "Party" or "Customer"
  local combo=(score.Combo or 0)>=2 and ("   🔥 ×"..score.Combo) or ""
  local detail=(tonumber(score.Score) and (tostring(score.Score).."/100  •  ") or "").."Food $"..score.FoodValue
   ..((tonumber(score.Bonus) or 0)>0 and (" + "..label.." bonus $"..score.Bonus) or "")
   ..((score.ComboLost or 0)>=2 and ("  •  COMBO ×"..score.ComboLost.." LOST") or "")
   ..(score.FriendLevel and ("  •  RILEY ♥"..score.FriendLevel) or "")
  if currentNotice and currentNotice.Kind=="Quality" then noticeUntil=0 end
  for i=#noticeQueue,1,-1 do if noticeQueue[i].Kind=="Quality" then table.remove(noticeQueue,i) end end
  notify({Kind="Sale",Title=string.upper(score.Quality or "Normal").."   +$"..score.Total..combo,Detail=detail,Color=C.gold,Bg=(score.Combo or 0)>=2 and GOLD_BG or nil,Duration=2.6})
 elseif cue=="ReviewResult" and type(score)=="table" then
  notify({Kind="Review",Title=string.rep("★",score.Stars)..string.rep("☆",5-score.Stars).."  "..score.Stars.."/5",
   Detail=tostring(score.Reason or "").."\nPOPULARITY "..score.Popularity.."/100"..(score.Rush and "  •  RUSH HOUR! More parties for 60s" or ""),Duration=5})
  sound("Perfect")
 elseif cue=="PassportStamp" and type(score)=="table" then
  notify({Kind="Stamp",Title=(score.Icon or "⭐").." STAMP COLLECTED",Detail=(score.Name or "")..((score.Coins or 0)>0 and ("  •  +"..score.Coins.." Coins") or ""),Bg=GOLD_BG,Duration=2.5})
 elseif cue=="Repair" then
  notify({Kind="Repair",Title="✓  FIXED",Color=C.mint,Bg=MINT_BG,Duration=1.2,Replace=true,Yield=true})
 elseif cue=="Mistake" then
  notify({Kind="Mistake",Title="✕  −1 ♥",Color=Color3.fromRGB(255,110,130),Bg=RED_BG,Duration=1.4,Replace=true,Yield=true})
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
 -- The KITCHEN button now lives in the HUD ≡ menu; the (hidden, data-only) guide keeps the old bottom-left spot.
 local buttonTop=size.Y-70
 -- Phones in landscape shrink the canvas to ~.5; enlarge the guide so its text stays readable (~.71 effective).
 local guideScale=UIS.TouchEnabled and size.X>=size.Y and math.clamp(.71/sideScale,1,1.35) or 1
 local leftEdge=(960-size.X/sideScale)/2+16/sideScale
 local guideX=leftEdge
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
   guide.Parent=gui;gs.Scale=.9;guide.Position=UDim2.fromOffset(16,math.max(16,size.Y-((state:GetAttribute("Cooking")~="" and state:GetAttribute("Phase")=="Playing") and 124 or 24)-46-16-guide.Size.Y.Offset*.9))
  else guide.Parent=root;gs.Scale=guideScale end
  -- Landscape: the guide and the bottom timing card share the bottom edge, so start the card
  -- beside the guide while both show. Both live in this ScreenGui, so AbsolutePosition agrees.
  local besideGuide=not portrait and guide.Visible and guide.Parent==root and guide.AbsolutePosition.X+guide.AbsoluteSize.X+12 or nil
  layoutTouch(size,besideGuide)
 end
 -- Phones shrink the canvas to ~.6: enlarge the notice lane toward ~.75 effective.
 noticeScale.Scale=UIS.TouchEnabled and size.X>=size.Y and math.clamp(.75/sideScale,1,1.35) or 1
 -- Sit 10 canvas px under the top stats card, which grows on phones.
 local statsBottom=(topStats.AbsolutePosition.Y+topStats.AbsoluteSize.Y-root.AbsolutePosition.Y)/sideScale
 notice.Position=UDim2.fromOffset(480,math.max(NOTICE_TOP,statsBottom+10))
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
 if lastShop~=id then lastShop=id;lastLevel=level;lastStars=stars;lastServed=nil end
 if shop and lastStars and stars>lastStars then
  notify({Kind="Promotion",Title="LEGEND STAR ★"..stars,Detail="Meals now earn +"..(stars*2).."%",Bg=GOLD_BG,Duration=3});sound("Perfect")
 end
 lastStars=stars
 if shop and lastLevel and level>lastLevel then
  notify({Kind="Promotion",Title="LEVEL UP!  Lv. "..level,Detail=state:GetAttribute("RestaurantRank") or "",Bg=GOLD_BG,Duration=3})
  sound("Perfect")
 end
 lastLevel=level
 levelText.Text="Lv. "..level..(level>=5 and stars>0 and ("  ★"..stars) or "")
 -- After Kitchen Legend the bar tracks progress to the next Legend Star (every 50 orders from 125).
 local starsMaxed=level>=5 and nextAt<=served
 local left=math.max(0,nextAt-served)
 progressText.Text=(level<5 and (left.." to Lv. "..(level+1))
  or starsMaxed and "All ★ earned"
  or (left.." to next ★")).." ›"
 if served~=lastServed or nextAt~=lastNext then
  lastServed=served;lastNext=nextAt
  local fill
  if level<5 then fill=math.clamp(served/math.max(nextAt,1),0,1)
  elseif starsMaxed then fill=1
  else local from=nextAt-50;fill=math.clamp((served-from)/50,0,1) end
  Tween:Create(progressFill,TweenInfo.new(.35),{Size=UDim2.fromScale(fill,1)}):Play()
 end
 local food=state:GetAttribute("Cooking") or "";local recipe=Recipes.Get(food)
 cooking.Visible=food~="" and state:GetAttribute("Phase")=="Playing"
 if cooking.Visible then
  local duration=state:GetAttribute("CookDuration") or 4;local ending=state:GetAttribute("CookEnd") or now
  local progress=math.clamp(1-(ending-now)/duration,0,1)
  cookTimerFill.Size=UDim2.fromScale(progress,1)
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
  -- Touch keeps layoutTouch's 44 px+ target (this per-frame resize used to undo it on phones).
  if touch then hit.Size=inGold and UDim2.fromOffset(124,52) or UDim2.fromOffset(120,48)
  else hit.Size=inGold and UDim2.fromOffset(112,40) or UDim2.fromOffset(108,36) end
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
   guideTitle.Text="NEW • BUY SUPPLIES 3 / 3";guideText.Text="Ride the BUS home, then store the crates on a glowing backroom shelf."
   target="StockStation"..(emptyKit or 1)
  elseif atMall then
   guideTitle.Text="NEW • BUY SUPPLIES 2 / 3";guideText.Text="Buy "..kitName.." at the glowing supply counter."
   worldTarget=checkout
  else
   guideTitle.Text="NEW • BUY SUPPLIES 1 / 3";guideText.Text=kitName.." ran out! Take the BUS to the MALL."
   local stops=workspace:FindFirstChild("MidnightCity") and workspace.MidnightCity:FindFirstChild("BusStops")
   worldTarget=stops and stops:FindFirstChild("Shop"..tostring(player:GetAttribute("ShopId")))
  end
 elseif refillLesson then
  if carryingRefill then
   guideTitle.Text="NEW • REFILL 2 / 2";guideText.Text="Take the crate to the "..((Recipes.Get(order) and Recipes.Get(order).Name) or "matching").." station. Your guest will wait."
   target=Recipes.Station(order) or ""
  else
   guideTitle.Text="NEW • REFILL 1 / 2";guideText.Text="Out of stock! Get a crate from the backroom. Your guest will wait."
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
    guideText.Text="Serve guests for Cash. After the shift, buy an upgrade."
   elseif state:GetAttribute("UpgradeAffordable") and player:GetAttribute("Role")=="Owner" then
    guideText.Text="Buy any upgrade at the glowing backroom desk."
    worldTarget=desk
   else
    guideText.Text="Ring the bell and earn more Cash for an upgrade."
    target="StartShift"
   end
  end
 end
 highlight.Adornee=worldTarget or shop and shop:FindFirstChild(target);highlight.Enabled=gui.Enabled and highlight.Adornee~=nil
 updateDishPrompts(gui.Enabled and shop~=nil and (state:GetAttribute("Held") or "")~="" and (state:GetAttribute("Cooking") or "")=="")
 local msg=state:GetAttribute("TeamPing") or ""
 pingHighlight.Adornee=shop and shop:FindFirstChild(state:GetAttribute("PingStation") or "");pingHighlight.Enabled=gui.Enabled and msg~="" and shop~=nil and pingHighlight.Adornee~=nil
 if networkError then notify({Kind="Error",Title=networkError,Color=Color3.fromRGB(255,110,130),Duration=2,Replace=true});networkError=nil end
 -- Notice lane: advance the queue (a yielding notice gives way once it has been seen briefly).
 local phase=state:GetAttribute("Phase")
 if currentNotice and (now>=noticeUntil or (currentNotice.Yield and #noticeQueue>0 and now-noticeShownAt>=.8)) then currentNotice=nil end
 if not currentNotice and #noticeQueue>0 then
  currentNotice=table.remove(noticeQueue,1);noticeShownAt=now;noticeUntil=now+currentNotice.Duration
  drawNotice(currentNotice.Title,currentNotice.Detail,currentNotice.Color,currentNotice.Bg)
 end
 -- The shift summary panel owns the centre at shift end; notices stay hidden meanwhile.
 local summary=phase=="Won" or phase=="Lost"
 local rushSeconds=math.max(0,math.ceil((state:GetAttribute("RushUntil") or 0)-now))
 local eventActive=(state:GetAttribute("Event") or "")~=""
 if currentNotice then
  notice.Visible=shop~=nil and not summary
 elseif shop and not summary and not eventActive and msg~="" then
  drawNotice(msg,nil,C.gold);notice.Visible=true
 elseif shop and phase=="Playing" and not eventActive and rushSeconds>0 then
  drawNotice("RUSH HOUR  "..rushSeconds.."s","POPULARITY "..tostring(state:GetAttribute("Popularity") or 0).."/100",C.gold);notice.Visible=true
 else notice.Visible=false end
 gui:SetAttribute("NoticeActive",currentNotice~=nil and notice.Visible)
 if not gui.Enabled then highlight.Enabled=false;pingHighlight.Enabled=false end
 -- The guide's step/lesson now renders inside the HUD task card (one bottom card). Publish its
 -- content and keep this frame hidden; the logic above still decides what the step says.
 gui:SetAttribute("GuideOn",guide.Visible and gui.Enabled)
 gui:SetAttribute("GuideTitle",guideTitle.Text);gui:SetAttribute("GuideText",guideText.Text)
 gui:SetAttribute("GuideSkippable",skipButton.Visible)
 guide.Visible=false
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
      for _,p in style:GetDescendants() do
       if p:GetAttribute("PowerGlow") then p.Material=power and Enum.Material.Neon or Enum.Material.SmoothPlastic
       elseif p:IsA("Light") and p:GetAttribute("PowerLight") then p.Enabled=power
       -- Self-lit signs/grids stay unlit by the world (street lights would keep them readable) and drop to a faint glow.
       elseif p:IsA("SurfaceGui") and p:GetAttribute("PowerGui") then p.Brightness=power and 1 or .12 end
      end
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
-- Limb joints match WorkerVisuals.JOINTS (root/foot space).
local WORKER_JOINTS={LeftArm=Vector3.new(-1.0,3.3,0),RightArm=Vector3.new(1.0,3.3,0),LeftLeg=Vector3.new(-.42,1.55,0),RightLeg=Vector3.new(.42,1.55,0)}
local WORKER_BUSY={Cooking=true,Serving=true,["Notifying customer"]=true,Repairing=true,Restocking=true}
task.spawn(function()
 local shops=workspace:WaitForChild("MidnightShops")
 local tracked={}
 local function track(model)
  if not model:IsA("Model") or tracked[model] or not model.Parent or model.Parent.Name~="Employees" then return end
  tracked[model]={visualCf=nil,parts={},seed=math.random()*6}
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
   local activity=model:GetAttribute("Activity")
   local moving=activity=="Walking"
   local t=os.clock()
   local swing=moving and math.sin(t*12)*.45 or 0
   -- Same poses as WorkerVisuals.Step: carrying holds both arms out, working at a station moves them.
   local carrying=(model:GetAttribute("Carrying") or "")~=""
   local work=not moving and WORKER_BUSY[activity] and (.6+math.sin(t*10)*.25)
   local arm=carrying and 1.1 or work -- positive swings the hands forward
   local angles={LeftLeg=-swing,RightLeg=swing,LeftArm=arm or swing,RightArm=arm or -swing}
   local breathe=CFrame.new(0,moving and math.abs(math.sin(t*12))*.06 or math.sin(t*2+r.seed)*.02,0)
   for p,v in r.parts do if p.Parent then
    local joint=WORKER_JOINTS[v.group]
    if joint then
     p.CFrame=r.visualCf*CFrame.new(joint)*CFrame.Angles(angles[v.group],0,0)*CFrame.new(-joint)*v.rest
    else
     p.CFrame=r.visualCf*breathe*v.rest
    end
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
   -- One bulk move per car instead of a property write per part.
   local parts,frames=r.list or {},r.frames or {};table.clear(parts);table.clear(frames);r.list,r.frames=parts,frames
   for p,v in r.parts do if p.Parent then table.insert(parts,p);table.insert(frames,cf*v.rest*(v.wheel and spin or CFrame.identity)) end end
   if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
  end
 end)
end)

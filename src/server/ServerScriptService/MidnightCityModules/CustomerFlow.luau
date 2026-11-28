
local Tween=game:GetService("TweenService")
local RS=game:GetService("ReplicatedStorage")
local Catalog=require(script.Parent.Catalog)
local City=require(script.Parent.City)
local Flow={}
-- Guests are townsfolk borrowed from City: they walk over from wherever their routine had them and, once the
-- visit is over, are handed back to carry on with it. Nobody is created or removed at the counter.
local activeTweens=setmetatable({},{__mode="k"})
local exits=setmetatable({},{__mode="k"}) -- dine-in guest -> walkway back out to the street
local sequence=0
local function letGo(m,lead)
 if activeTweens[m] then activeTweens[m]:Cancel();activeTweens[m]=nil end
 lead=lead or exits[m];exits[m]=nil
 City.Release(m,lead)
end
local function clearCompanions(shop)
 for _,name in {"PartyCompanions","PartyServed"} do
  local group=shop.Model:FindFirstChild(name)
  if group then for _,guest in group:GetChildren() do if guest:IsA("Model") then letGo(guest) end end;group:Destroy() end
 end
end
local function frameAt(shop)
 local counter,floor=shop.Model.CounterTop,shop.Model.ShopFloor
 local outward=counter.Position-floor.Position;outward=Vector3.new(outward.X,0,outward.Z).Unit
 local half=math.abs(outward:Dot(counter.CFrame.RightVector))*counter.Size.X/2+math.abs(outward:Dot(counter.CFrame.LookVector))*counter.Size.Z/2
 local point=counter.Position+outward*(half+1.8)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={shop.Model.Pavement,workspace.MidnightCity}
 local hit=workspace:Raycast(Vector3.new(point.X,counter.Position.Y+6,point.Z),Vector3.new(0,-30,0),params)
 local y=hit and hit.Position.Y or shop.Model.Pavement.Position.Y+shop.Model.Pavement.Size.Y/2
 local foot=Vector3.new(point.X,y,point.Z)
 return CFrame.lookAt(foot,Vector3.new(counter.Position.X,y,counter.Position.Z)),outward
end
local function walk(m,point)
 if not m.Parent then return false end
 if activeTweens[m] then activeTweens[m]:Cancel();activeTweens[m]=nil end
 local from=m:GetPivot().Position;local delta=point-from
 if delta.Magnitude<.05 then return true end
 if City.CrossesRoad(from,point) then
  -- Wait at the curb for a clear zebra crossing; a newer walk or a hand-back cancels the wait.
  local waiter={Cancel=function(self) self.Cancelled=true end}
  activeTweens[m]=waiter
  local ok=City.WaitToCross(point.X,function() return not waiter.Cancelled and m.Parent~=nil end)
  if activeTweens[m]==waiter then activeTweens[m]=nil end
  if not ok then return false end
 end
 local start=CFrame.lookAt(from,point);m:PivotTo(start)
 local value=Instance.new("CFrameValue");value.Value=start
 local began=os.clock()
 local legL,legR=m:FindFirstChild("LeftLeg"),m:FindFirstChild("RightLeg")
 local armL,armR=m:FindFirstChild("LeftArm"),m:FindFirstChild("RightArm")
 local handL,handR=m:FindFirstChild("LeftHand"),m:FindFirstChild("RightHand")
 local shoeL,shoeR=m:FindFirstChild("LeftShoe"),m:FindFirstChild("RightShoe")
 local tween
 local connection=value.Changed:Connect(function(cf)
  -- Changed is deferred: ignore a step queued before a newer walk or hand-back cancelled this one.
  if not m.Parent or tween.PlaybackState==Enum.PlaybackState.Cancelled then return end
  m:PivotTo(cf)
  local swing=math.sin((os.clock()-began)*12)*.28
  local legLCf=cf*CFrame.new(-.45,.75,0)*CFrame.Angles(swing,0,0)
  local legRCf=cf*CFrame.new(.45,.75,0)*CFrame.Angles(-swing,0,0)
  local armLCf=cf*CFrame.new(-1.05,2.62,0)*CFrame.Angles(-swing,0,0)
  local armRCf=cf*CFrame.new(1.05,2.62,0)*CFrame.Angles(swing,0,0)
  if legL then legL.CFrame=legLCf end
  if legR then legR.CFrame=legRCf end
  if shoeL then shoeL.CFrame=legLCf*CFrame.new(0,-.72,-.12) end
  if shoeR then shoeR.CFrame=legRCf*CFrame.new(0,-.72,-.12) end
  if armL then armL.CFrame=armLCf end
  if armR then armR.CFrame=armRCf end
  if handL then handL.CFrame=armLCf*CFrame.new(0,-.72,0) end
  if handR then handR.CFrame=armRCf*CFrame.new(0,-.72,0) end
 end)
 local speed=math.max(1,Catalog.Get("CustomerWalkSpeed",7))*(m:GetAttribute("VisitSpeed") or 1)*(m:GetAttribute("Hurry") or 1)
 tween=Tween:Create(value,TweenInfo.new(delta.Magnitude/speed,Enum.EasingStyle.Linear),{Value=CFrame.lookAt(point,point+delta.Unit)})
 local removed=m.Destroying:Connect(function() tween:Cancel() end)
 activeTweens[m]=tween
 tween:Play();local status=tween.Completed:Wait()
 if activeTweens[m]==tween then activeTweens[m]=nil end
 removed:Disconnect();connection:Disconnect();value:Destroy()
 if status~=Enum.PlaybackState.Completed or not m.Parent then return false end
 local cf=m:GetPivot()
 if legL then legL.CFrame=cf*CFrame.new(-.45,.75,0) end
 if legR then legR.CFrame=cf*CFrame.new(.45,.75,0) end
 if shoeL then shoeL.CFrame=cf*CFrame.new(-.45,.03,-.12) end
 if shoeR then shoeR.CFrame=cf*CFrame.new(.45,.03,-.12) end
 if armL then armL.CFrame=cf*CFrame.new(-1.05,2.62,0) end
 if armR then armR.CFrame=cf*CFrame.new(1.05,2.62,0) end
 if handL then handL.CFrame=cf*CFrame.new(-1.05,1.9,0) end
 if handR then handR.CFrame=cf*CFrame.new(1.05,1.9,0) end
 return true
end
-- Walk the sidewalk route from wherever the citizen is (out of a building first) to a point by the shop.
-- maxSeconds (optional): a guest the shop is waiting for walks faster on a long route, up to MAX_HURRY,
-- so a far-away pick (nearby citizens on their revisit cooldown) does not leave the kitchen idle.
local MAX_HURRY,ARRIVE_SECONDS=2.2,8
local function walkOver(m,point,maxSeconds)
 local path=City.PathFor(m,point)
 local hurry=1.25
 if maxSeconds then
  local from,length=m:GetPivot().Position,0
  for _,p in path do length+=(p-from).Magnitude;from=p end
  local pace=math.max(1,Catalog.Get("CustomerWalkSpeed",7))*(m:GetAttribute("VisitSpeed") or 1)
  hurry=math.clamp(length/(pace*maxSeconds),1.25,MAX_HURRY)
 end
 m:SetAttribute("Hurry",hurry)
 for _,p in path do
  if not walk(m,p) then return false end
 end
 m:SetAttribute("Hurry",nil)
 return true
end
local function icon(m,food)
 local old=m:FindFirstChild("OrderIcon");if old then old:Destroy() end
 local template=RS.MidnightIcons:FindFirstChild(food)
 if template then local clone=template:Clone();clone.Name="OrderIcon";clone:ScaleTo(.6);clone.Parent=m;clone:PivotTo(m:GetPivot()*CFrame.new(0,5.3,0)) end
end
local function clearVisit(shop)
 clearCompanions(shop)
 local shadow=shop.Model:FindFirstChild("BanishShadow");if shadow then shadow:Destroy() end
 if shop.Customer then local m=shop.Customer;shop.Customer=nil;letGo(m) end
 shop.CustomerStage="Idle";shop.CustomerName=""
end
-- The guest waiting to be next goes back to their evening (shop closed or shift over).
function Flow.ReleaseLine(shop)
 local line=shop.Model:FindFirstChild("WaitingLine")
 if line then for _,guest in line:GetChildren() do if guest:IsA("Model") then letGo(guest) end end;line:Destroy() end
end
function Flow.Clear(shop)
 clearVisit(shop)
 Flow.ReleaseLine(shop)
end
-- While a guest orders, the next citizen walks over and waits a few steps to the side of the counter.
local function reserve(shop)
 if shop.Phase~="Playing" then return end
 local line=shop.Model:FindFirstChild("WaitingLine")
 if line and #line:GetChildren()>0 then return end
 local stand,outward=frameAt(shop)
 local m=City.Recruit(stand.Position);if not m then return end
 if not line then line=Instance.new("Folder");line.Name="WaitingLine";line.Parent=shop.Model end
 m.Name="NextGuest";m.Parent=line;m:SetAttribute("Activity","WalkingToShop")
 local spot=stand.Position+outward*4.5-stand.RightVector*11
 task.spawn(function()
  if not walkOver(m,spot) or m.Parent~=line then return end
  m:PivotTo(CFrame.lookAt(spot,Vector3.new(stand.Position.X,spot.Y,stand.Position.Z)));m:SetAttribute("Activity","WaitingInLine")
 end)
end
function Flow.Shadow(shop,enabled)
 local old=shop.Model:FindFirstChild("BanishShadow");if old then old:Destroy() end
 if not enabled or not shop.Customer then return end
 -- A separate apparition leaves the actual guest and their order untouched.
 local m=shop.Customer:Clone();m.Name="BanishShadow";m:SetAttribute("Activity","Shadow");m:SetAttribute("Shadow",true)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BillboardGui") or p.Name=="OrderIcon" then p:Destroy()
  elseif p:IsA("BasePart") then
   p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
   p.Color=p.Name=="Eye" and Color3.fromRGB(255,65,81) or Color3.fromRGB(16,17,24)
  end
 end
 local ward,radio=shop.Model.Ward,shop.Model.Radio
 local foot=ward.Position+Vector3.new(0,ward.Size.Y/2,0)
 m:PivotTo(CFrame.lookAt(foot,Vector3.new(radio.Position.X,foot.Y,radio.Position.Z)))
 m.Parent=shop.Model
end
-- Riley comes in person when free; otherwise the guest borrows Riley's look for this one visit.
local function takeGuest(shop,stand)
 if shop.CustomerKind=="Regular" then
  local m=City.Recruit(stand.Position,"Riley")
  if m and m:GetAttribute("RegularId")~="riley" then City.RileyLook(m,true) end
  return m
 end
 local line=shop.Model:FindFirstChild("WaitingLine")
 local queued=line and line:FindFirstChildOfClass("Model")
 if queued then return queued end
 return City.Recruit(stand.Position)
end
function Flow.Spawn(shop,food,onArrive)
 -- Keep the actual waiting party guests and promote each one to the counter.
 local queue=shop.Model:FindFirstChild("PartyCompanions")
 if shop.CustomerKind=="Party" and (shop.PartyIndex or 1)>1 and queue and #queue:GetChildren()>0 then
  local guests=queue:GetChildren()
  table.sort(guests,function(a,b) return (a:GetAttribute("PartyMember") or 0)<(b:GetAttribute("PartyMember") or 0) end)
  local m=guests[1];m.Parent=shop.Model;m.Name="Customer";sequence+=1
  m:SetAttribute("CustomerId",sequence);m:SetAttribute("Activity","Arriving");m:SetAttribute("OrderCount",1)
  shop.Customer=m;shop.CustomerStage="Arriving";shop.CustomerName="Party Guest "..shop.PartyIndex
  m:SetAttribute("CustomerName",shop.CustomerName);m:SetAttribute("CustomerKind","Party")
  local stand,outward=frameAt(shop)
  local function arrive()
   if shop.Customer~=m or not m.Parent or shop.CustomerStage~="Arriving" then return false end
   m:PivotTo(stand);m:SetAttribute("Activity","Ordering");shop.CustomerStage="Ordering";icon(m,food);onArrive(m)
   return true
  end
  shop.ArriveNow=arrive
  task.spawn(function()
   -- A walk that gets cancelled must never leave the visit hanging: the guest steps up to the counter anyway.
   local _=walkOver(m,stand.Position+outward*3) and walk(m,stand.Position)
   arrive()
  end)
  return m
 end
 clearVisit(shop)
 local stand,outward=frameAt(shop)
 local side=stand.RightVector
 local m=takeGuest(shop,stand)
 if not m then
  -- Every citizen is busy at a counter right now: try again shortly.
  task.delay(1,function() if shop.Phase=="Playing" and not shop.Customer then Flow.Spawn(shop,food,onArrive) end end)
  return nil
 end
 sequence+=1
 m.Name="Customer";m.Parent=shop.Model
 m:SetAttribute("CustomerId",sequence);m:SetAttribute("OrderCount",1);m:SetAttribute("Activity","Arriving")
 shop.Customer=m;shop.CustomerStage="Arriving";shop.CustomerName=m:GetAttribute("CitizenName") or "Guest"
 m:SetAttribute("CustomerName",shop.CustomerName)
 m:SetAttribute("VisitSpeed",shop.RushUntil and shop.RushUntil>workspace:GetServerTimeNow() and 1.3 or 1)
 if shop.CustomerKind=="Reviewer" then City.Part(m,"ReviewerBadge",Vector3.new(.35,.4,.06),Vector3.new(.4,2.7,-.54),Color3.fromRGB(255,198,72)):SetAttribute("VisitLook",true) end
 if shop.CustomerKind=="Party" and shop.PartyIndex==1 and (shop.PartyRemaining or 0)>0 then
  -- Friends meet at the shop: each one walks over from their own part of town and waits beside the counter.
  local group=Instance.new("Folder");group.Name="PartyCompanions";group.Parent=shop.Model
  for i=1,shop.PartyRemaining do
   local guest=City.Recruit(stand.Position)
   if guest then
    guest.Name="WaitingPartyGuest";guest:SetAttribute("Activity","WaitingForFriend");guest:SetAttribute("PartyMember",i+1)
    guest.Parent=group
    local waitAt=stand.Position+outward*3.5+side*(i*2.8)
    task.spawn(function()
     if walkOver(guest,waitAt) and guest.Parent==group then guest:PivotTo(CFrame.lookAt(waitAt,Vector3.new(stand.Position.X,waitAt.Y,stand.Position.Z))) end
    end)
   end
  end
 end
 local function arrive()
  if shop.Customer~=m or not m.Parent or shop.CustomerStage~="Arriving" then return false end
  m:PivotTo(stand);m:SetAttribute("Activity","Ordering");shop.CustomerStage="Ordering";icon(m,food);onArrive(m)
  reserve(shop)
  return true
 end
 shop.ArriveNow=arrive
 task.spawn(function()
  -- A cancelled walk still ends at the counter, so the order (and its patience timer) always starts.
  local _=walkOver(m,stand.Position+outward*4,ARRIVE_SECONDS) and walk(m,stand.Position)
  arrive()
 end)
 return m
end
-- Watchdog hook (ShopService): bring a guest who never reached the counter straight to it.
function Flow.ForceArrive(shop)
 local arrive=shop.ArriveNow
 return arrive~=nil and arrive()==true
end
-- Dine-in guests live outside shop.Customer so the next guest can order while they eat.
function Flow.ClearDiners(shop)
 local group=shop.Model:FindFirstChild("DiningGuests")
 if group then for _,guest in group:GetChildren() do if guest:IsA("Model") then letGo(guest) end end;group:Destroy() end
end
local function freeSeats(shop)
 local expansion=shop.Model:FindFirstChild("DiningExpansion");if not expansion then return {} end
 local taken={}
 local group=shop.Model:FindFirstChild("DiningGuests")
 if group then for _,guest in group:GetChildren() do local key=guest:GetAttribute("SeatKey");if key then taken[key]=true end end end
 local seats={}
 for _,seat in expansion:GetChildren() do
  local key=string.format("%d,%d",math.round(seat.Position.X),math.round(seat.Position.Z))
  if seat.Name=="DiningSeat" and not taken[key] then table.insert(seats,{Part=seat,Key=key}) end
 end
 return seats
end
-- Fill whole tables first so a party shares one table (a third guest takes the next table).
local function groupSeats(shop,count)
 local tables={}
 for _,seat in freeSeats(shop) do
  local x=math.round(seat.Part.Position.X)
  tables[x]=tables[x] or {X=x,Seats={},Roll=math.random()}
  table.insert(tables[x].Seats,seat)
 end
 local list={};for _,t in tables do table.insert(list,t) end
 table.sort(list,function(a,b) if #a.Seats~=#b.Seats then return #a.Seats>#b.Seats end return a.Roll<b.Roll end)
 local chosen={}
 for _,t in list do for _,seat in t.Seats do if #chosen<count then table.insert(chosen,seat) end end end
 return #chosen==count and chosen or nil
end
local function sitPose(m,cf)
 m:PivotTo(cf)
 for _,side in {{"LeftLeg","LeftShoe",-.45},{"RightLeg","RightShoe",.45}} do
  local leg,shoe=m:FindFirstChild(side[1]),m:FindFirstChild(side[2])
  -- Thighs point forward under the table from the hip (1.5 studs above the root).
  local legCf=cf*CFrame.new(side[3],1.5,0)*CFrame.Angles(math.pi/2,0,0)*CFrame.new(0,-.75,0)
  if leg then leg.CFrame=legCf end
  if shoe then shoe.CFrame=legCf*CFrame.new(0,-.72,.12) end
 end
end
local function seatGuest(shop,m,food,seat,stand,outward,delay)
 local group=shop.Model:FindFirstChild("DiningGuests")
 if not group then group=Instance.new("Folder");group.Name="DiningGuests";group.Parent=shop.Model end
 for _,name in {"OrderIcon","Takeaway"} do local old=m:FindFirstChild(name);if old then old:Destroy() end end
 m:SetAttribute("HasTakeaway",nil)
 m.Parent=group;m.Name="DiningGuest";m:SetAttribute("SeatKey",seat.Key);m:SetAttribute("Activity","WalkingToTable")
 local seatPart=seat.Part
 local floor=shop.Model.ShopFloor
 local floorTop=floor.Position.Y+floor.Size.Y/2
 local tableAt=Vector3.new(seatPart.Position.X,floorTop,floor.Position.Z)
 local seatPos=Vector3.new(seatPart.Position.X,floorTop,seatPart.Position.Z)
 local away=(seatPos-tableAt).Unit
 -- Walk in from the street in front of the counter, then go around the table to reach the back seats.
 local lane=stand.Position+outward*2
 local frontAisle=Vector3.new(seatPos.X+2.6,floorTop,floor.Position.Z-floor.Size.Z/2+2.5)
 local besideSeat=Vector3.new(seatPos.X+2.6,floorTop,seatPos.Z+away.Z*1.3)
 local aisle=seatPos+away*1.3
 local street=stand.Position+outward*4
 -- Also used when the shop closes mid-meal, so the guest leaves around the tables instead of through them.
 exits[m]={besideSeat,frontAisle,Vector3.new(frontAisle.X,street.Y,street.Z)}
 task.spawn(function()
  if delay>0 then task.wait(delay) end
  for _,point in {lane,Vector3.new(frontAisle.X,lane.Y,lane.Z),frontAisle,besideSeat,aisle} do
   if m.Parent~=group or not walk(m,point) then return end
  end
  if m.Parent~=group then return end
  local seatTop=seatPart.Position.Y+seatPart.Size.Y/2
  local sitCf=CFrame.lookAt(Vector3.new(seatPos.X,seatTop-1.5,seatPos.Z),Vector3.new(tableAt.X,seatTop-1.5,tableAt.Z))
  sitPose(m,sitCf);m:SetAttribute("Activity","Eating")
  local plate
  local template=food and RS.MidnightIcons:FindFirstChild(food)
  if template then
   plate=template:Clone();plate.Name="TableMeal";plate:ScaleTo(.55)
   for _,p in plate:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false end end
   plate.Parent=m
   local _,size=plate:GetBoundingBox()
   local top=seatPart.Position.Y+(2.2-1)+.15
   plate:PivotTo(CFrame.new(Vector3.new(seatPos.X,top+size.Y/2,tableAt.Z+away.Z*.75)))
  end
  local armR,handR=m:FindFirstChild("RightArm"),m:FindFirstChild("RightHand")
  local began=os.clock();local duration=math.random(10,16)
  while m.Parent==group and os.clock()-began<duration do
   -- A party guest whose order was unavailable just keeps friends company.
   local lift=plate and (math.sin((os.clock()-began)*4)*.5+.5)*1.2 or 0
   local armCf=sitCf*CFrame.new(1.05,3.22,0)*CFrame.Angles(lift,0,0)*CFrame.new(0,-.6,0)
   if armR then armR.CFrame=armCf end
   if handR then handR.CFrame=armCf*CFrame.new(0,-.72,0) end
   task.wait(.1)
  end
  if m.Parent~=group then return end
  if plate then plate:Destroy() end
  m:SetAttribute("Activity","Leaving")
  m:PivotTo(CFrame.lookAt(aisle,aisle+away))
  for _,point in {aisle,besideSeat,frontAisle,Vector3.new(frontAisle.X,street.Y,street.Z)} do
   if m.Parent~=group or not walk(m,point) then return end
  end
  -- Fed and back on the sidewalk: the citizen carries on with their evening.
  if m.Parent==group then exits[m]=nil;letGo(m) end
 end)
end
local function dineIn(shop,m,food,stand,outward,onExit)
 if not food or shop.CustomerKind=="Party" or shop.Phase~="Playing" then return false end
 if math.random()>=math.clamp(Catalog.Get("DineInChance",.4),0,1) then return false end
 local seats=freeSeats(shop);if #seats==0 then return false end
 shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName=""
 seatGuest(shop,m,food,seats[math.random(1,#seats)],stand,outward,0)
 task.delay(Catalog.Get("CustomerSpacingSeconds",.5),onExit)
 return true
end
-- The last party member was just served: the whole party may sit down together instead of leaving.
local function partyDineIn(shop,m,food,stand,outward,onExit)
 if not m or shop.CustomerKind~="Party" or shop.Phase~="Playing" or (shop.PartyRemaining or 0)>0 then return false end
 local companions=shop.Model:FindFirstChild("PartyCompanions")
 if companions and #companions:GetChildren()>0 then return false end
 local guests={}
 local served=shop.Model:FindFirstChild("PartyServed")
 if served then for _,guest in served:GetChildren() do table.insert(guests,guest) end end
 table.sort(guests,function(a,b) return (a:GetAttribute("PartyMember") or 0)<(b:GetAttribute("PartyMember") or 0) end)
 table.insert(guests,m)
 local meals={}
 for i,guest in guests do meals[i]=guest==m and food or guest:GetAttribute("MealFood") end
 local hasMeal=false;for i=1,#guests do if meals[i] then hasMeal=true end end
 if not hasMeal or math.random()>=math.clamp(Catalog.Get("PartyDineInChance",.5),0,1) then return false end
 local seats=groupSeats(shop,#guests);if not seats then return false end
 shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName=""
 for i,guest in guests do seatGuest(shop,guest,meals[i],seats[i],stand,outward,(i-1)*.6) end
 clearCompanions(shop)
 task.delay(Catalog.Get("CustomerSpacingSeconds",.5),onExit)
 return true
end
function Flow.Say(shop,message)
 local m=shop.Customer;if not m then return end
 local old=m:FindFirstChild("CustomerReply");if old then old:Destroy() end
 local head=m:FindFirstChild("Head");if not head then return end
 local g=Instance.new("BillboardGui");g.Name="CustomerReply";g.Adornee=head;g.Size=UDim2.fromOffset(180,32);g.StudsOffset=Vector3.new(0,3,0);g.AlwaysOnTop=true;g.Parent=m
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(22,39,46);label.BackgroundTransparency=.1;label.TextColor3=Color3.fromRGB(244,226,181);label.Font=Enum.Font.GothamBold;label.TextSize=15;label.Text=message;label.Parent=g
 task.delay(4,function() if g.Parent then g:Destroy() end end)
end
function Flow.ChangeOrder(shop,food)
 local m=shop.Customer;if not m or shop.CustomerStage~="Ordering" then return end
 m:SetAttribute("OrderRevision",(m:GetAttribute("OrderRevision") or 0)+1)
 icon(m,food)
 Flow.Say(shop,"Another menu, please!")
end
function Flow.Depart(shop,food,onExit)
 shop.DepartureSerial=(shop.DepartureSerial or 0)+1
 local ticket=shop.DepartureSerial
 local m=shop.Customer
 local stand,outward=frameAt(shop);local side=stand.RightVector
 local function addTakeaway(model)
  local orderIcon=model:FindFirstChild("OrderIcon");if orderIcon then orderIcon:Destroy() end
  if food and not model:FindFirstChild("Takeaway") then
   local template=RS.MidnightIcons:FindFirstChild(food)
   if template then local bag=template:Clone();bag.Name="Takeaway";bag:ScaleTo(.45);bag.Parent=model;bag:PivotTo(model:GetPivot()*CFrame.new(0,2,-1.1)) end
   model:SetAttribute("HasTakeaway",true)
   model:SetAttribute("MealFood",food)
  end
 end
 if m and not shop.Model:FindFirstChild("PartyCompanions") and not shop.Model:FindFirstChild("PartyServed") and dineIn(shop,m,food,stand,outward,onExit) then return end
 if partyDineIn(shop,m,food,stand,outward,onExit) then return end
 if m then addTakeaway(m) end
 if m and shop.CustomerKind=="Party" and shop.Phase=="Playing" and (shop.PartyRemaining or 0)>0 then
  local served=shop.Model:FindFirstChild("PartyServed")
  if not served then served=Instance.new("Folder");served.Name="PartyServed";served.Parent=shop.Model end
  m.Parent=served;m:SetAttribute("Activity","WaitingForParty")
  local member=shop.PartyIndex or 1
  m:SetAttribute("PartyMember",member)
  local label=m:FindFirstChild("CustomerPersona",true)
  if label then local text=label:FindFirstChildOfClass("TextLabel");if text then text.Text=food and "Meal received • Waiting for friends" or "Waiting for friends" end end
  shop.CustomerStage="PartyWaiting"
  local waitAt=stand.Position+outward*3.5-side*(member*2.8)
  task.spawn(function()
   -- Even if the step aside is cancelled, the next party member is still called.
   local _=walk(m,stand.Position+outward*2) and walk(m,waitAt)
   if shop.DepartureSerial~=ticket or shop.Customer~=m then return end
   if m.Parent then m:PivotTo(CFrame.lookAt(waitAt,stand.Position));m:SetAttribute("Activity","WaitingForParty") end
   shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName=""
   onExit()
  end)
  return
 end
 local companions=shop.Model:FindFirstChild("PartyCompanions")
 local served=shop.Model:FindFirstChild("PartyServed")
 if companions or served then
  -- Last member (or explicit closure): the entire party leaves as one group.
  local guests={};local seen={}
  local function include(model)
   if model and model.Parent and not seen[model] then seen[model]=true;table.insert(guests,model) end
  end
  if served then for _,guest in served:GetChildren() do include(guest) end end
  if companions then for _,guest in companions:GetChildren() do include(guest) end end
  include(m)
  shop.CustomerStage="Leaving"
  local remaining=#guests
  if remaining==0 then
   clearCompanions(shop);shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName="";onExit();return
  end
  for i,guest in guests do
   guest:SetAttribute("Activity","LeavingTogether")
   local persona=guest:FindFirstChild("CustomerPersona",true)
   if persona then local text=persona:FindFirstChildOfClass("TextLabel");if text then text.Text="Heading home together" end end
   task.spawn(function()
    local lane=(i-1)*1.9
    -- Step straight away from the counter, then resume the citizen's own city route.
    -- The old extra +side leg sent every party left of the shop before City.Release
    -- routed them back to the right, which made the whole group visibly loop around.
    walk(guest,stand.Position+outward*(4+lane))
    if shop.DepartureSerial~=ticket then return end
    if guest.Parent and guest:IsDescendantOf(shop.Model) then
     if shop.Customer==guest then shop.Customer=nil end
     letGo(guest)
    end
    remaining-=1
    if remaining==0 then
     clearCompanions(shop);shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName=""
     task.wait(Catalog.Get("CustomerSpacingSeconds",.5))
     if shop.DepartureSerial==ticket then onExit() end
    end
   end)
  end
  return
 end
 if not m then onExit();return end
 shop.CustomerStage="Leaving";m:SetAttribute("Activity","Leaving")
 task.spawn(function()
  -- A cancelled walk still hands the guest back and calls the next one.
  walk(m,stand.Position+outward*4)
  if shop.DepartureSerial~=ticket or shop.Customer~=m then return end
  -- The guest carries the meal off into their own evening; City keeps them from being recruited again soon.
  shop.Customer=nil;shop.CustomerStage="Idle";shop.CustomerName=""
  letGo(m)
  task.wait(Catalog.Get("CustomerSpacingSeconds",.5)*(shop.RushUntil and shop.RushUntil>workspace:GetServerTimeNow() and .5 or 1))
  if shop.DepartureSerial==ticket then onExit() end
 end)
end

return Flow

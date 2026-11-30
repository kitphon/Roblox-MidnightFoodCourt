
local Players=game:GetService("Players")
local Profiles=require(script.Parent.Profiles)
local Catalog=require(script.Parent.Catalog)
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local City=require(script.Parent.City)
local Transit={Trips={},Stops={},Serial=0}
local cars={}
local EAST_LANE,WEST_LANE,ROAD_Y=-40.5,-29.5,1.16
local SHUTTLE_ACCEL,SHUTTLE_BRAKE,SHUTTLE_CLEARANCE=14,22,10
-- Return the bumper-to-bumper gap to the nearest car in the shuttle's lane. Ambient cars already
-- yield to shuttles behind them; this lets a shuttle smoothly match a slower car instead of repeatedly
-- pausing and resuming its tween.
local function carGapAhead(pos,dir)
 local gap=math.huge
 for _,car in cars do
  local rel=car.Root.Position-pos;rel=Vector3.new(rel.X,0,rel.Z)
  local ahead=rel:Dot(dir)
  if ahead>0 and (rel-dir*ahead).Magnitude<5.5 then
   gap=math.min(gap,ahead-6-car.Length/2)
  end
 end
 return gap
end
local function closest(player)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart");if not root then return end
 local best,dist
 for _,s in pairs(Transit.Stops) do local d=(root.Position-s.Pad.Position).Magnitude;if not dist or d<dist then best=s;dist=d end end
 return best,dist
end
function Transit.Snapshot(player)
 local current,distance=closest(player);local list={}
 for _,id in ipairs({"Mall","Shop1","Shop2","Shop3","Shop4"}) do local s=Transit.Stops[id];if s then table.insert(list,{Id=id,Name=s.Name}) end end
 return {Stops=list,Nearest=current and current.Id or "",AtStop=distance and distance<=13 or false,Fare=Catalog.Get("BusFare",5),Riding=player:GetAttribute("InTransit")==true}
end
-- Bus stops get a shelter behind the pad (for shop stops the street is -Z): pedestrians still wait on the pad facing the road,
-- and the Ride prompt stays on the pad. The scene's plain post and sign are hidden at runtime, not deleted.
-- backDir is the world direction of the glass back wall (default +Z, away from the shop-street road).
local function dressStop(pad,stopName,backDir)
 backDir=backDir or Vector3.zAxis
 local old=pad:FindFirstChild("StopShelter");if old then old:Destroy() end
 for _,name in {"StopPost","StopSign"} do local p=pad:FindFirstChild(name);if p then p.Transparency=1;p.CanCollide=false;for _,g in p:GetChildren() do if g:IsA("SurfaceGui") then g.Enabled=false end end end end
 local model=Instance.new("Model");model.Name="StopShelter";model.Parent=pad
 local groundPos=Vector3.new(pad.Position.X,pad.Position.Y+pad.Size.Y/2,pad.Position.Z)
 -- Local frame on the pad: +Z points at the back wall, so the open side faces -Z.
 local base=CFrame.lookAt(groundPos,groundPos-backDir)
 local back=math.abs(backDir.X)*pad.Size.X/2+math.abs(backDir.Z)*pad.Size.Z/2+.75
 local function part(name,size,pos,color,material,collide)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=base*CFrame.new(pos);p.Color=color
  p.Material=material or Enum.Material.Metal;p.Anchored=true;p.CanCollide=collide==true;p.CanTouch=false;p.CanQuery=false;p.Parent=model;return p
 end
 local frame,roofCol,teal=Color3.fromRGB(38,58,68),Color3.fromRGB(30,40,48),Color3.fromRGB(110,235,205)
 for _,x in {-3.2,3.2} do part("ShelterPost",Vector3.new(.3,7.2,.3),Vector3.new(x,3.6,back),frame,nil,true) end
 local glass=part("ShelterGlass",Vector3.new(6.1,4.6,.1),Vector3.new(0,3.2,back),Color3.fromRGB(150,200,215),Enum.Material.Glass,true);glass.Transparency=.6
 for _,y in {.85,5.55} do part("GlassRail",Vector3.new(6.4,.14,.16),Vector3.new(0,y,back),frame) end
 local roof=part("ShelterRoof",Vector3.new(8.2,.3,4.8),Vector3.new(0,7.35,back-2.1),roofCol)
 for _,x in {-3.2,3.2} do part("RoofBeam",Vector3.new(.22,.22,4.4),Vector3.new(x,7.1,back-2),frame) end
 local fascia=part("RoofFascia",Vector3.new(8.2,.6,.14),Vector3.new(0,7.25,back-4.5),roofCol)
 part("RoofStrip",Vector3.new(8.2,.1,.16),Vector3.new(0,6.92,back-4.5),teal,Enum.Material.Neon)
 for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
  local g=Instance.new("SurfaceGui");g.Face=face;g.CanvasSize=Vector2.new(820,60);g.LightInfluence=0;g.Parent=fascia
  local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text="BUS STOP  •  "..string.upper(stopName or "");t.TextColor3=teal;t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.Parent=g
 end
 local glow=Instance.new("PointLight");glow.Name="ShelterGlow";glow.Color=Color3.fromRGB(255,226,180);glow.Brightness=1.3;glow.Range=14;glow.Parent=roof
 -- Bench against the glass, seat at a comfortable height.
 part("BenchSeat",Vector3.new(5.2,.22,1.1),Vector3.new(0,1.55,back-.75),Color3.fromRGB(150,104,62),Enum.Material.Wood,true)
 for _,x in {-2.2,2.2} do part("BenchLeg",Vector3.new(.2,1.45,.9),Vector3.new(x,.72,back-.75),frame) end
 -- Lit route panel on the right end, readable from the road and the shop.
 local panel=part("RoutePanel",Vector3.new(.25,3.6,1.9),Vector3.new(3.55,3.4,back-1.15),frame,nil,true)
 for _,face in {Enum.NormalId.Right,Enum.NormalId.Left} do
  local g=Instance.new("SurfaceGui");g.Face=face;g.CanvasSize=Vector2.new(190,360);g.LightInfluence=0;g.Parent=panel
  local bg=Instance.new("Frame");bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(24,42,54);bg.BorderSizePixel=0;bg.Parent=g
  local icon=Instance.new("TextLabel");icon.Size=UDim2.fromScale(1,.4);icon.BackgroundTransparency=1;icon.Text="BUS";icon.TextColor3=Color3.fromRGB(255,214,110);icon.TextScaled=true;icon.Font=Enum.Font.GothamBlack;icon.Parent=bg
  local route=Instance.new("TextLabel");route.Position=UDim2.fromScale(.05,.45);route.Size=UDim2.fromScale(.9,.5);route.BackgroundTransparency=1;route.Text="MALL\nSUPPLIES\n& SHOPS";route.TextColor3=teal;route.TextScaled=true;route.Font=Enum.Font.GothamBold;route.Parent=bg
 end
 -- Small bin outside the left post.
 local bin=part("StopBin",Vector3.new(1.5,.9,.9),Vector3.new(-4.2,.75,back-.4),Color3.fromRGB(60,92,80),nil,true);bin.Shape=Enum.PartType.Cylinder
 bin.CFrame=bin.CFrame*CFrame.Angles(0,0,math.pi/2)
 part("BinLid",Vector3.new(1,.12,1),Vector3.new(-4.2,1.55,back-.4),frame)
end
local function makeBus(origin,id)
 local m=Instance.new("Model");m.Name="Shuttle_"..id
 local cf=CFrame.lookAt(origin,origin+Vector3.xAxis)
 local function p(n,size,offset,col,shape)
  local a=Instance.new("Part");a.Name=n;a.Size=size;a.CFrame=cf*CFrame.new(offset);a.Color=col;if n=="Window" or n=="Windshield" then a.Transparency=.45 end;a.Anchored=true;a.CanCollide=false;if shape then a.Shape=shape end;a.Parent=m;return a
 end
 local root=p("Root",Vector3.new(.02,.02,.02),Vector3.zero,Color3.new());root.Transparency=1;root.CanQuery=false;m.PrimaryPart=root
 local source=game:GetService("SoundService"):FindFirstChild("MK_BusHorn")
 if source then local horn=source:Clone();horn.Name="Horn";horn.RollOffMaxDistance=120;horn.Parent=root end
 
 -- Everything is welded to the anchored root, so the bus moves as one assembly. Local -Z is the front.
 local function body(n,size,x,y,z,col,mat,shape)
  local a=p(n,size,Vector3.new(x,y,z),col,shape);a.Anchored=false;a.CanTouch=false;a.CanQuery=false
  a.Material=mat or Enum.Material.SmoothPlastic
  local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=a;weld.Parent=a
  return a
 end
 local paint,stripe,roofCol=Color3.fromRGB(46,122,118),Color3.fromRGB(120,235,200),Color3.fromRGB(214,220,222)
 local trim,tyre,chrome=Color3.fromRGB(32,36,42),Color3.fromRGB(24,26,30),Color3.fromRGB(176,184,190)
 local glass=Color3.fromRGB(110,160,182)
 local function pane(n,size,x,y,z) local g=body(n,size,x,y,z,glass,Enum.Material.Glass);g.Transparency=.55;return g end
 -- Chassis, floor and wheels.
 body("Undercarriage",Vector3.new(6,.5,13),0,1,0,trim)
 body("Floor",Vector3.new(6,.3,13.4),0,1.45,0,Color3.fromRGB(92,96,104))
 for _,x in ipairs({-1,1}) do
  for _,z in ipairs({-4.6,4.6}) do
   body("Wheel",Vector3.new(.7,2.2,2.2),x*2.95,1.1,z,tyre,nil,Enum.PartType.Cylinder)
   body("Hubcap",Vector3.new(.08,1.2,1.2),x*3.32,1.1,z,chrome,Enum.Material.Metal,Enum.PartType.Cylinder)
   body("ArchTrim",Vector3.new(.26,.25,2.7),x*3.12,2.32,z,trim)
  end
  -- Side skirts sit between and around the wheels; the upper body runs the full length.
  body("SideSkirt",Vector3.new(.2,1.3,6.8),x*3.1,1.6,0,paint)
  for _,z in ipairs({-6.4,6.4}) do body("SideSkirt",Vector3.new(.2,1.3,1.2),x*3.1,1.6,z,paint) end
  body("SidePanel",Vector3.new(.2,1.15,14),x*3.1,2.825,0,paint)
  body("Stripe",Vector3.new(.22,.16,14),x*3.11,3.42,0,stripe,Enum.Material.Neon)
  -- Window band: pillars with glass panes between them.
  local posts={-6.9,-3.3,-.1,3.1,6.9}
  for _,z in ipairs(posts) do body("Pillar",Vector3.new(.24,3.9,.3),x*3.1,5.4,z,trim) end
  for i=1,#posts-1 do
   local a,b=posts[i]+.15,posts[i+1]-.15
   pane("Window",Vector3.new(.08,3.6,b-a),x*3.12,5.35,(a+b)/2)
  end
  body("Mirror",Vector3.new(.25,.7,.12),x*3.55,4.7,-6.75,trim)
  body("MirrorArm",Vector3.new(.45,.08,.08),x*3.32,4.95,-6.75,trim)
 end
 -- Front: bumper, grille, headlights, big windshield and a lit destination sign.
 body("FrontPanel",Vector3.new(6.4,2,.25),0,2.4,-7,paint)
 body("FrontBumper",Vector3.new(6.6,.5,.4),0,1.25,-7.15,trim)
 body("Grille",Vector3.new(2.6,.5,.08),0,2.05,-7.15,trim)
 for _,x in ipairs({-2.2,2.2}) do
  local lamp=body("Headlight",Vector3.new(1,.45,.1),x,2.05,-7.16,Color3.fromRGB(255,244,214),Enum.Material.Neon)
  local beam=Instance.new("SpotLight");beam.Face=Enum.NormalId.Front;beam.Range=26;beam.Angle=50;beam.Brightness=2.2;beam.Color=Color3.fromRGB(255,236,200);beam.Parent=lamp
 end
 pane("Windshield",Vector3.new(6,3.4,.1),0,5.15,-7)
 body("Wiper",Vector3.new(1.8,.06,.06),-.9,3.55,-7.08,trim)
 local sign=body("Destination",Vector3.new(5,.55,.1),0,7.05,-7.05,Color3.fromRGB(18,22,26))
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(500,55);gui.LightInfluence=0;gui.Parent=sign
 local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text="MIDNIGHT SHUTTLE";label.TextColor3=Color3.fromRGB(255,176,72);label.TextScaled=true;label.Font=Enum.Font.Arcade;label.Parent=gui
 -- Rear: panel, window and tail lights.
 body("RearPanel",Vector3.new(6.4,2,.25),0,2.4,7,paint)
 body("RearBumper",Vector3.new(6.6,.5,.4),0,1.25,7.15,trim)
 pane("RearWindow",Vector3.new(5.6,3.4,.1),0,5.1,7)
 body("RearCap",Vector3.new(6.4,.55,.25),0,7.05,7,paint)
 for _,x in ipairs({-2.5,2.5}) do body("TailLight",Vector3.new(.8,.6,.1),x,2.4,7.16,Color3.fromRGB(220,40,48),Enum.Material.Neon) end
 -- Curb-side door (right side) with a glass panel and a handle.
 local door=body("Door",Vector3.new(.08,5.3,1.7),3.22,4.3,-5.05,Color3.fromRGB(70,100,110),Enum.Material.Glass);door.Transparency=.35
 body("DoorSeam",Vector3.new(.1,5.3,.06),3.24,4.3,-5.05,trim)
 -- Roof with an air-con unit and a warm interior strip light for the night city.
 body("Roof",Vector3.new(6.4,.35,14.2),0,7.5,0,roofCol)
 body("RoofTrim",Vector3.new(6.5,.12,14.3),0,7.3,0,trim)
 body("AirCon",Vector3.new(2.6,.5,3),0,7.9,1.5,Color3.fromRGB(176,182,186))
 local strip=body("CeilingLight",Vector3.new(.3,.06,10),0,7.28,0,Color3.fromRGB(255,226,180),Enum.Material.Neon)
 local glow=Instance.new("PointLight");glow.Range=10;glow.Brightness=.8;glow.Color=Color3.fromRGB(255,220,170);glow.Parent=strip
 for _,z in ipairs({-4.2,4.2}) do body("Pole",Vector3.new(.12,5.7,.12),0,4.4,z,chrome,Enum.Material.Metal) end
 -- Forward-facing seats: two columns, three rows. Riders use the first four.
 local seats={}
 for _,z in ipairs({-2.2,.6,3.4}) do
  for _,x in ipairs({-1.55,1.55}) do
   local seat=Instance.new("Seat");seat.Name="RiderSeat";seat.Size=Vector3.new(2,.3,1.7);seat.CFrame=cf*CFrame.new(x,2.3,z)
   seat.Color=Color3.fromRGB(128,50,60);seat.Material=Enum.Material.Fabric;seat.CanCollide=false;seat.CanTouch=false;seat.CanQuery=false;seat.Parent=m
   local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=seat;weld.Parent=seat
   body("SeatBack",Vector3.new(2,1.9,.3),x,3.25,z+.85,Color3.fromRGB(128,50,60),Enum.Material.Fabric)
   body("SeatLeg",Vector3.new(.3,.7,.3),x,1.8,z,trim)
   table.insert(seats,seat)
  end
 end
 m.Parent=workspace.MidnightCity
 return m,seats
end
-- Riders sit in a real Seat (sitting pose, about a stud of headroom for hats and hair). If a rider jumps off mid-trip, put them back.
local function seat(passenger)
 local hum,s=passenger.Humanoid,passenger.Seat
 if not s or not s.Parent or not hum.Parent or hum.Health<=0 then return end
 if hum.SeatPart==s then return end
 passenger.Character:PivotTo(s.CFrame*CFrame.new(0,2.5,0))
 s:Sit(hum)
end
local function release(passenger,stop)
 local p,char,root,hum=passenger.Player,passenger.Character,passenger.Root,passenger.Humanoid
 p:SetAttribute("InTransit",false)
 if passenger.SitWatch then passenger.SitWatch:Disconnect();passenger.SitWatch=nil end
 local s=passenger.Seat
 if s and s.Parent then local w=s:FindFirstChild("SeatWeld");if w then w:Destroy() end end
 if hum.Parent then hum.Sit=false;hum.JumpPower=passenger.JumpPower;hum.JumpHeight=passenger.JumpHeight end
 if root.Parent then root.Anchored=passenger.Anchored end
 local target=stop.Pad.CFrame*CFrame.new((passenger.Index-2)*1.2,3,0)
 local seatSpot=s and s.Parent and s.Position or root.Position
 local function valid() return p.Character==char and char.Parent~=nil and hum.Health>0 and not p:GetAttribute("InTransit") end
 if valid() then char:PivotTo(target) end
 -- Only riders still at their bus seat are moved again; someone already walking away is left alone.
 local function place() if valid() and (root.Position-seatSpot).Magnitude<5 then char:PivotTo(target) end end
 -- The client owns the character and can still report its seated spot for a moment after the weld is gone,
 -- which overwrote the move and left riders on the road. Re-place once it has dismounted.
 for _,delay in {.3,.8} do task.delay(delay,place) end
end
local function drive(trip,point,stopAtEnd)
 local from=trip.Model:GetPivot().Position;local delta=point-from;if delta.Magnitude<.05 then return end
 local direction=delta.Unit
 local flat=Vector3.new(direction.X,0,direction.Z)
 if flat.Magnitude>.01 then flat=flat.Unit else flat=direction end
 local travelled=0
 local speed=trip.Speed or 10
 local cruise=math.max(10,Catalog.Get("BusSpeed",45))
 trip.Model:PivotTo(CFrame.lookAt(from,from+direction))
 while trip.Model.Parent and travelled<delta.Magnitude do
  local dt=Run.Heartbeat:Wait()
  local remaining=delta.Magnitude-travelled
  local trafficGap=carGapAhead(from+direction*travelled,flat)
  local desired=cruise
  if trafficGap<math.huge then
   desired=math.min(desired,math.sqrt(2*SHUTTLE_BRAKE*math.max(0,trafficGap-SHUTTLE_CLEARANCE)))
  end
  if stopAtEnd then desired=math.min(desired,math.sqrt(2*SHUTTLE_BRAKE*remaining)) end
  if speed>desired then speed=math.max(desired,speed-SHUTTLE_BRAKE*dt) else speed=math.min(desired,speed+SHUTTLE_ACCEL*dt) end
  travelled=math.min(delta.Magnitude,travelled+speed*dt)
  local pos=from+direction*travelled
  local cf=CFrame.lookAt(pos,pos+direction)
  trip.Model.PrimaryPart.CFrame=cf
 end
 trip.Speed=stopAtEnd and 0 or speed
end
local function run(trip)
 task.wait(2.5);trip.Boarding=false
 local horn=trip.Model.PrimaryPart and trip.Model.PrimaryPart:FindFirstChild("Horn");if horn then horn:Play() end
 local ok,problem=pcall(function()
  local from,to=trip.From,trip.To
  if from.Id=="Mall" then
   drive(trip,Vector3.new(397,1.18,-70));drive(trip,Vector3.new(397,1.18,-27))
  end
  -- Eastbound trips change into the eastbound lane and pull back to the curb at the destination stop.
  local x=trip.Model:GetPivot().Position.X
  if to.Id=="Mall" then
   drive(trip,Vector3.new(x+12,1.18,EAST_LANE));drive(trip,Vector3.new(397,1.18,EAST_LANE));drive(trip,Vector3.new(397,1.18,-70))
  elseif to.Road.X>x+20 then
   drive(trip,Vector3.new(x+12,1.18,EAST_LANE));drive(trip,Vector3.new(to.Road.X-12,1.18,EAST_LANE))
  end
  drive(trip,to.Road,true)
 end)
 for _,passenger in ipairs(trip.Passengers) do
  release(passenger,ok and trip.To or trip.From)
  if not ok and Profiles.Get(passenger.Player) then Profiles.Mutate(passenger.Player,function(d) d.Coins+=trip.Fare;return true end) end
  if passenger.Player.Parent==Players then RS.MidnightNetwork.Notice:FireClient(passenger.Player,ok and ("Arrived at "..trip.To.Name) or "Trip cancelled; fare refunded") end
 end
 if not ok then warn("Shuttle trip interrupted",problem) end
 if trip.Model.Parent then trip.Model:Destroy() end
 Transit.Trips[trip.Id]=nil
end
function Transit.Travel(player,id)
 local to=Transit.Stops[id];if not to then return false,"Unknown destination" end
 if player:GetAttribute("InTransit") then return false,"Already riding" end
 local from,distance=closest(player)
 if not from or distance>13 then return false,"Go to a bus stop first" end
 if from.Id==to.Id then return false,"You are already at this stop" end
 local char=player.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 then return false,"Character not ready" end
 local fare=Catalog.Get("BusFare",5)
 local paid,msg=Profiles.Mutate(player,function(d) if player:GetAttribute("InTransit") then return false,"Already riding" end;if d.Coins<fare then return false,"Need "..fare.." Coins for the bus" end;d.Coins-=fare;return true end)
 if not paid then return false,msg end
 local trip
 for _,t in pairs(Transit.Trips) do if t.Boarding and t.From==from and t.To==to and #t.Passengers<4 then trip=t;break end end
 if not trip then
  Transit.Serial+=1;trip={Id=Transit.Serial,From=from,To=to,Fare=fare,Boarding=true,Passengers={}}
  trip.Model,trip.Seats=makeBus(from.Road,trip.Id);Transit.Trips[trip.Id]=trip
  task.spawn(run,trip)
 end
 local passenger={Player=player,Character=char,Root=root,Humanoid=hum,Anchored=root.Anchored,JumpPower=hum.JumpPower,JumpHeight=hum.JumpHeight,Index=#trip.Passengers+1}
 passenger.Seat=trip.Seats[passenger.Index]
 table.insert(trip.Passengers,passenger)
 player:SetAttribute("InTransit",true)
 root.Anchored=false;hum.JumpPower=0;hum.JumpHeight=0
 seat(passenger)
 passenger.SitWatch=hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
  if player:GetAttribute("InTransit") and hum.SeatPart==nil then task.defer(seat,passenger) end
 end)
 return true,"Boarding shuttle to "..to.Name
end
-- Ambient traffic: cars loop along MainStreet and its outskirts, turning around far out in the haze. The server
-- moves only each car's invisible root; MidnightGameplay smooths it and poses the body from CarRest offsets.
local TRAFFIC_MIN,TRAFFIC_MAX=-650,850
local CAR_HALF_WIDTH,ACCEL,BRAKE=2.6,10,30
local function laneZ(dir,x) return dir>0 and EAST_LANE or WEST_LANE end
local STYLES={
 {Kind="Sedan",Colors={{176,42,52},{40,72,128},{205,205,210},{28,30,36},{92,98,108}},Length=10,Cabin=Vector3.new(4.5,1.4,5),CabinZ=.6},
 {Kind="Hatchback",Colors={{226,120,40},{60,130,110},{150,40,90},{230,230,226}},Length=8.4,Cabin=Vector3.new(4.5,1.5,4.6),CabinZ=1},
 {Kind="Taxi",Colors={{246,190,40}},Length=10,Cabin=Vector3.new(4.5,1.4,5),CabinZ=.6,Sign=true},
 {Kind="Van",Colors={{226,226,222},{66,110,90},{70,84,120}},Length=11,Van=true},
}
local trafficFolder
local function vehicle(name,x,dir)
 local m=Instance.new("Model");m.Name=name;m.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 local root=Instance.new("Part");root.Name="Root";root.Size=Vector3.new(.2,.2,.2);root.Transparency=1;root.Anchored=true
 root.CanCollide=false;root.CanTouch=false;root.CanQuery=false
 root.CFrame=CFrame.lookAt(Vector3.new(x,ROAD_Y,laneZ(dir,x)),Vector3.new(x+dir,ROAD_Y,laneZ(dir,x)));root.Parent=m;m.PrimaryPart=root
 local function part(n,size,offset,color,material,shape)
  local a=Instance.new("Part");a.Name=n;a.Size=size;a.CFrame=root.CFrame*CFrame.new(offset);a.Color=color;a.Material=material or Enum.Material.SmoothPlastic
  a.Anchored=true;a.CanCollide=false;a.CanTouch=false;a.CanQuery=false;a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth
  if shape then a.Shape=shape end
  a:SetAttribute("CarRest",CFrame.new(offset));a.Parent=m;return a
 end
 return m,part
end
local function lights(part,length,y,width)
 for _,x in {-width/2+.7,width/2-.7} do
  local head=part("Headlight",Vector3.new(.9,.45,.12),Vector3.new(x,y,-length/2-.04),Color3.fromRGB(255,236,190),Enum.Material.Neon)
  part("Taillight",Vector3.new(.9,.35,.12),Vector3.new(x,y,length/2+.04),Color3.fromRGB(230,30,40),Enum.Material.Neon)
  if x<0 then local beam=Instance.new("SpotLight");beam.Face=Enum.NormalId.Front;beam.Angle=70;beam.Range=36;beam.Brightness=2.2;beam.Color=Color3.fromRGB(255,232,190);beam.Parent=head end
 end
end
local function wheels(part,length,radius)
 for _,x in {-CAR_HALF_WIDTH+.25,CAR_HALF_WIDTH-.25} do for _,z in {-length/2+1.9,length/2-1.9} do
  part("Wheel",Vector3.new(.7,radius*2,radius*2),Vector3.new(x,radius,z),Color3.fromRGB(24,26,30),nil,Enum.PartType.Cylinder):SetAttribute("CarWheel",true)
 end end
end
local function makeCar(i,x,dir)
 local style=STYLES[(i-1)%#STYLES+1]
 local list=style.Colors;local c=list[math.random(1,#list)];local paint=Color3.fromRGB(c[1],c[2],c[3])
 local m,part=vehicle("Car_"..i,x,dir)
 local L=style.Length;local glass=Color3.fromRGB(92,128,152);local trim=Color3.fromRGB(34,36,42)
 if style.Van then
  part("Body",Vector3.new(5.2,3.4,L),Vector3.new(0,2.65,0),paint)
  part("Windshield",Vector3.new(4.6,1.3,.12),Vector3.new(0,3.55,-L/2-.03),glass,Enum.Material.Glass)
  for _,side in {-1,1} do part("SideWindow",Vector3.new(.12,1.1,L*.55),Vector3.new(side*2.63,3.55,-L*.12),glass,Enum.Material.Glass) end
  part("Stripe",Vector3.new(5.25,.35,L*.9),Vector3.new(0,2.2,0),paint:Lerp(Color3.new(),.35))
 else
  part("Body",Vector3.new(5.2,1.5,L),Vector3.new(0,1.65,0),paint)
  -- Painted cabin with inset glass, so the pillars read as a car rather than one dark block.
  local cab,cz=style.Cabin,style.CabinZ
  part("Cabin",cab,Vector3.new(0,3.1,cz),paint)
  for _,end_ in {-1,1} do part(end_<0 and "Windshield" or "RearWindow",Vector3.new(cab.X-.5,cab.Y-.3,.1),Vector3.new(0,3.08,cz+end_*(cab.Z/2+.03)),glass,Enum.Material.Glass) end
  for _,side in {-1,1} do for _,half in {-1,1} do
   part("SideWindow",Vector3.new(.1,cab.Y-.38,cab.Z*.4),Vector3.new(side*(cab.X/2+.03),3.1,cz+half*cab.Z*.23),glass,Enum.Material.Glass).Reflectance=.12
  end end
  part("Roof",Vector3.new(cab.X+.15,.25,cab.Z-.6),Vector3.new(0,3.1+cab.Y/2,cz),paint)
  if style.Sign then part("TaxiSign",Vector3.new(1.6,.5,.7),Vector3.new(0,4.25,style.CabinZ),Color3.fromRGB(255,214,90),Enum.Material.Neon) end
 end
 part("Bumper",Vector3.new(5.3,.45,.4),Vector3.new(0,1.05,-L/2-.1),trim)
 part("Bumper",Vector3.new(5.3,.45,.4),Vector3.new(0,1.05,L/2+.1),trim)
 lights(part,L,style.Van and 1.75 or 1.95,5.2)
 wheels(part,L,.95)
 local lampY=style.Van and 1.75 or 1.95
 part("Grille",Vector3.new(2.4,.5,.1),Vector3.new(0,lampY,-L/2-.06),trim)
 part("Plate",Vector3.new(1.1,.38,.06),Vector3.new(0,lampY-.05,L/2+.06),Color3.fromRGB(236,232,214))
 for _,x in {-CAR_HALF_WIDTH+.25,CAR_HALF_WIDTH-.25} do for _,z in {-L/2+1.9,L/2-1.9} do
  part("Hubcap",Vector3.new(.08,.95,.95),Vector3.new(x+(x<0 and -.38 or .38),.95,z),Color3.fromRGB(176,182,188),Enum.Material.Metal,Enum.PartType.Cylinder)
 end end
 m:SetAttribute("CarKind",style.Kind)
 -- Solid box the clients move with the visible body so players cannot walk through the car.
 m:SetAttribute("HitboxSize",Vector3.new(5.4,style.Van and 4.4 or 3.6,L+.6));m:SetAttribute("HitboxY",style.Van and 2.35 or 2)
 return {Model=m,Root=m.PrimaryPart,X=x,Dir=dir,Speed=0,Cruise=22+math.random()*8,Length=L+.8}
end
-- The terminal bus of the "Bus Arrival" city event drives in, waits at the terminal and drives on out of town.
local function makeCityBus()
 local m,part=vehicle("CityBus",-420,1)
 local L=14
 part("Body",Vector3.new(6,4.8,L),Vector3.new(0,3.5,0),Color3.fromRGB(203,157,66))
 part("Windshield",Vector3.new(5.3,2,.12),Vector3.new(0,4.3,-L/2-.03),Color3.fromRGB(71,119,135),Enum.Material.Glass)
 for _,x in {-3.03,3.03} do for _,z in {-4.5,-1.5,1.5,4.5} do part("Window",Vector3.new(.12,1.9,2.2),Vector3.new(x,4.4,z),Color3.fromRGB(75,121,135),Enum.Material.Glass) end end
 lights(part,L,2.2,6)
 wheels(part,L,1.1)
 local source=game:GetService("SoundService"):FindFirstChild("MK_BusHorn")
 local horn=source and source:Clone();if horn then horn.Name="Horn";horn.RollOffMaxDistance=150;horn.Parent=m.PrimaryPart end
 m:SetAttribute("HitboxSize",Vector3.new(6.2,5.6,L+.6));m:SetAttribute("HitboxY",3.1)
 return {Model=m,Root=m.PrimaryPart,X=-420,Dir=1,Speed=0,Cruise=24,Length=L+.8,StopX=330,Horn=horn,Bus=true}
end
-- A zebra crossing at x is clear when no car is on it and every car heading for it can still stop before it.
City.CrossingClear=function(x)
 for _,car in cars do
  local ahead=(x-car.X)*car.Dir
  if math.abs(x-car.X)<car.Length/2+3.5 then return false end
  if ahead>0 and ahead<car.Speed*car.Speed/(2*BRAKE)+car.Length/2+6 then return false end
 end
 return true
end
local function obstacles()
 local list={}
 for _,c in City.People do
  local r=c.Model.Parent and c.Model.PrimaryPart
  -- People on the carriageway count across a wider band: someone stepping off the zebra into the lane gets right of way.
  if r and r.Position.Z>-49 and r.Position.Z<-21 then table.insert(list,{Pos=r.Position,Radius=.9,Margin=6}) end
 end
 for _,p in Players:GetPlayers() do
  local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if r and r.Position.Z>-49 and r.Position.Z<-21 then table.insert(list,{Pos=r.Position,Radius=1.6,Margin=2}) end
 end
 for _,trip in Transit.Trips do if trip.Model and trip.Model.Parent then table.insert(list,{Pos=trip.Model:GetPivot().Position,Radius=6.5}) end end
 return list
end
local function step(dt)
 local list=obstacles()
 for i=#cars,1,-1 do
  local car=cars[i]
  if not car.Model.Parent then table.remove(cars,i);continue end
  local z=laneZ(car.Dir,car.X)
  -- Free road ahead: distance from the front bumper to the nearest person, shuttle or car in this lane.
  local gap=math.huge
  for _,o in list do
   if math.abs(o.Pos.Z-z)<CAR_HALF_WIDTH+o.Radius+(o.Margin or 0) then
    local d=(o.Pos.X-car.X)*car.Dir-car.Length/2-o.Radius
    if d>-car.Length*.5 and d<gap then gap=d end
   end
  end
  for _,other in cars do if other~=car and other.Dir==car.Dir and (other.X-car.X)*car.Dir>0 then
   local d=(other.X-car.X)*car.Dir-(car.Length+other.Length)/2
   if d<gap then gap=d end
  end end
  local limit=math.sqrt(2*BRAKE*math.max(0,gap-2.5))
  if car.StopX and not car.Served then
   local d=(car.StopX-car.X)*car.Dir
   if d<1 and car.Speed<1 then
    car.Served=true;car.Model:SetAttribute("Activity","Boarding")
    task.spawn(function()
     if car.Horn then car.Horn:Play() end
     car.Hold=true;task.wait(8);car.Hold=false
     if car.Horn then car.Horn:Play() end
     car.Model:SetAttribute("Activity",nil)
    end)
   else limit=math.min(limit,math.sqrt(2*BRAKE*math.max(0,d))) end
  end
  local desired=car.Hold and 0 or math.min(car.Cruise,limit)
  if car.Speed>desired then car.Speed=math.max(desired,car.Speed-BRAKE*1.5*dt) else car.Speed=math.min(desired,car.Speed+ACCEL*dt) end
  car.X+=car.Speed*dt*car.Dir
  if car.X>TRAFFIC_MAX or car.X<TRAFFIC_MIN then
   if car.Bus then car.Model:Destroy();table.remove(cars,i);continue end
   -- Far out of sight: turn around into the other lane.
   car.X=math.clamp(car.X,TRAFFIC_MIN,TRAFFIC_MAX);car.Dir=-car.Dir
  end
  local nz=laneZ(car.Dir,car.X+car.Dir*2);z=laneZ(car.Dir,car.X)
  local pos=Vector3.new(car.X,ROAD_Y,z)
  car.Root.CFrame=CFrame.lookAt(pos,Vector3.new(car.X+car.Dir*2,ROAD_Y,nz))
 end
end
local function startTraffic()
 local world=workspace:WaitForChild("MidnightCity")
 if world:FindFirstChild("Traffic") then return end
 trafficFolder=Instance.new("Folder");trafficFolder.Name="Traffic";trafficFolder.Parent=world
 local count=math.max(0,Catalog.Get("TrafficCars",12))
 for i=1,count do
  local dir=i%2==0 and 1 or -1
  local car=makeCar(i,TRAFFIC_MIN+(TRAFFIC_MAX-TRAFFIC_MIN)*(i-.5)/count,dir)
  car.Model.Parent=trafficFolder;table.insert(cars,car)
 end
 world:GetAttributeChangedSignal("Event"):Connect(function()
  if world:GetAttribute("Event")~="Bus Arrival" or trafficFolder:FindFirstChild("CityBus") then return end
  local bus=makeCityBus();bus.Model.Parent=trafficFolder;table.insert(cars,bus)
 end)
 Run.Heartbeat:Connect(step)
end
-- Shop stops sit beside the plot, left of the storefront (the Dining Area grows to the right), so the shelter
-- never hides the shop front. Runs before City.Start, which reads the pads for pedestrian waiting spots.
-- The pad, its prompt and the shuttle's RoadPosition move together; the Edit scene is unchanged.
local SHOP_STOP_OFFSET=-19
function Transit.Prepare()
 for _,pad in ipairs(workspace.MidnightCity.BusStops:GetChildren()) do
  local road=pad:GetAttribute("RoadPosition")
  if pad:IsA("BasePart") and pad.Name:find("^Shop") and typeof(road)=="Vector3" and not pad:GetAttribute("StopMoved") then
   local delta=Vector3.new(road.X+SHOP_STOP_OFFSET-pad.Position.X,0,0)
   pad.CFrame+=delta
   for _,child in pad:GetDescendants() do if child:IsA("BasePart") then child.CFrame+=delta end end
   pad:SetAttribute("RoadPosition",Vector3.new(road.X+SHOP_STOP_OFFSET,road.Y,road.Z))
   pad:SetAttribute("StopMoved",true)
  end
 end
end
function Transit.Start()
 Transit.Prepare()
 startTraffic()
 for _,pad in ipairs(workspace.MidnightCity.BusStops:GetChildren()) do
  local stop={Id=pad.Name,Name=pad:GetAttribute("StopName"),Pad=pad,Road=pad:GetAttribute("RoadPosition")}
  Transit.Stops[stop.Id]=stop
  -- The Mall stop gets the same shelter, parallel to the mall front with its glass back to the mall (-Z),
  -- opening outward like the shop stops; the bus bay stays beside it.
  if stop.Id=="Mall" then local lamp=pad:FindFirstChild("MallStopLight");if lamp then lamp:Destroy() end;dressStop(pad,stop.Name,-Vector3.zAxis)
  elseif stop.Id:find("^Shop") then dressStop(pad,stop.Name) end
  pad.Ride.Triggered:Connect(function(player)
   local current,d=closest(player)
   if current==stop and d<=13 then RS.MidnightNetwork.OpenPanel:FireClient(player,"Travel") end
  end)
 end
 Players.PlayerRemoving:Connect(function(p)
  for _,trip in pairs(Transit.Trips) do for _,passenger in ipairs(trip.Passengers) do if passenger.Player==p then if passenger.SitWatch then passenger.SitWatch:Disconnect();passenger.SitWatch=nil end;if passenger.Root.Parent then passenger.Root.Anchored=passenger.Anchored end end end end
 end)
end
return Transit

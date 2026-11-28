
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
local function dressMallStop(pad)
 local old=pad:FindFirstChild("MallStopLight");if old then old:Destroy() end
 local model=Instance.new("Model");model.Name="MallStopLight";model.Parent=pad
 local base=pad.Position+Vector3.new(5,0,0)
 local function part(name,size,pos,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material or Enum.Material.Metal;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=model;return p
 end
 part("Base",Vector3.new(1.4,.25,1.4),base+Vector3.new(0,.15,0),Color3.fromRGB(35,47,58))
 part("Post",Vector3.new(.3,8,.3),base+Vector3.new(0,4.2,0),Color3.fromRGB(42,61,72))
 local lamp=part("Lamp",Vector3.new(2.6,.45,1.2),base+Vector3.new(-.9,8.15,0),Color3.fromRGB(255,220,151),Enum.Material.Neon)
 local light=Instance.new("PointLight");light.Name="BusStopGlow";light.Color=Color3.fromRGB(255,220,165);light.Brightness=2.4;light.Range=20;light.Shadows=true;light.Parent=lamp
 local sign=part("Sign",Vector3.new(.18,2.2,4),base+Vector3.new(0,5.9,0),Color3.fromRGB(43,70,82))
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Right;gui.CanvasSize=Vector2.new(420,220);gui.LightInfluence=0;gui.Parent=sign
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundColor3=Color3.fromRGB(28,45,57);text.BackgroundTransparency=.08;text.Text="BUS • MALL\nSUPPLIES";text.TextColor3=Color3.fromRGB(166,242,208);text.TextScaled=true;text.Font=Enum.Font.BuilderSansBold;text.Parent=gui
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
 
 local function body(n,size,rest,col,shape)
  local a=p(n,size,rest.Position,col,shape);a.Anchored=false
  local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=a;weld.Parent=a
  return a
 end
 body("Floor",Vector3.new(6,.5,12),CFrame.new(0,1,0),Color3.fromRGB(57,134,128))
 body("Roof",Vector3.new(6,.25,12),CFrame.new(0,6.6,0),Color3.fromRGB(37,87,86))
 for _,x in ipairs({-2.9,2.9}) do
  body("SidePanel",Vector3.new(.2,2,12),CFrame.new(x,2.25,0),Color3.fromRGB(57,134,128))
  for _,z in ipairs({-5.9,5.9}) do body("Pillar",Vector3.new(.2,5.2,.2),CFrame.new(x,3.9,z),Color3.fromRGB(57,134,128)) end
 end
 body("Windshield",Vector3.new(5.4,1.7,.1),CFrame.new(0,4.6,-6.05),Color3.fromRGB(151,207,219))
 for _,x in ipairs({-3.05,3.05}) do for _,z in ipairs({-3.8,-.9,2,4}) do body("Window",Vector3.new(.1,1.7,1.8),CFrame.new(x,4.6,z),Color3.fromRGB(151,207,219)) end end
 for _,x in ipairs({-3.05,3.05}) do for _,z in ipairs({-3.7,3.7}) do body("Wheel",Vector3.new(.55,2.1,2.1),CFrame.new(x,1.05,z),Color3.fromRGB(28,32,37),Enum.PartType.Cylinder) end end
 body("Destination",Vector3.new(4.6,.65,.1),CFrame.new(0,5.75,-6.06),Color3.fromRGB(21,35,42))
 m.Parent=workspace.MidnightCity
 return m
end
local function offset(i) return CFrame.new((i%2==0 and 1 or -1)*1.25,4.3,((math.ceil(i/2)-1)*2)-.5) end
local function release(passenger,stop)
 local p,char,root,hum=passenger.Player,passenger.Character,passenger.Root,passenger.Humanoid
 p:SetAttribute("InTransit",false)
 if passenger.Weld then passenger.Weld:Destroy();passenger.Weld=nil end
 if root.Parent then root.Anchored=passenger.Anchored end
 if hum.Parent then hum.PlatformStand=passenger.PlatformStand end
 if p.Character==char and char.Parent and hum.Health>0 then char:PivotTo(stop.Pad.CFrame*CFrame.new((passenger.Index-2)*1.2,3,0)) end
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
  trip.Model=makeBus(from.Road,trip.Id);Transit.Trips[trip.Id]=trip
  task.spawn(run,trip)
 end
 local passenger={Player=player,Character=char,Root=root,Humanoid=hum,Anchored=root.Anchored,PlatformStand=hum.PlatformStand,Index=#trip.Passengers+1}
 table.insert(trip.Passengers,passenger)
 player:SetAttribute("InTransit",true)
 hum.PlatformStand=true;root.Anchored=false;char:PivotTo(trip.Model:GetPivot()*offset(passenger.Index))
 local weld=Instance.new("WeldConstraint");weld.Name="TransitWeld";weld.Part0=trip.Model.PrimaryPart;weld.Part1=root;weld.Parent=root;passenger.Weld=weld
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
 local L=style.Length;local glass=Color3.fromRGB(38,56,74);local trim=Color3.fromRGB(34,36,42)
 if style.Van then
  part("Body",Vector3.new(5.2,3.4,L),Vector3.new(0,2.65,0),paint)
  part("Windshield",Vector3.new(4.6,1.3,.12),Vector3.new(0,3.55,-L/2-.03),glass,Enum.Material.Glass)
  for _,side in {-1,1} do part("SideWindow",Vector3.new(.12,1.1,L*.55),Vector3.new(side*2.63,3.55,-L*.12),glass,Enum.Material.Glass) end
  part("Stripe",Vector3.new(5.25,.35,L*.9),Vector3.new(0,2.2,0),paint:Lerp(Color3.new(),.35))
 else
  part("Body",Vector3.new(5.2,1.5,L),Vector3.new(0,1.65,0),paint)
  part("Cabin",style.Cabin,Vector3.new(0,3.1,style.CabinZ),glass,Enum.Material.Glass)
  part("Roof",Vector3.new(style.Cabin.X+.15,.25,style.Cabin.Z-.6),Vector3.new(0,3.1+style.Cabin.Y/2,style.CabinZ),paint)
  if style.Sign then part("TaxiSign",Vector3.new(1.6,.5,.7),Vector3.new(0,4.25,style.CabinZ),Color3.fromRGB(255,214,90),Enum.Material.Neon) end
 end
 part("Bumper",Vector3.new(5.3,.45,.4),Vector3.new(0,1.05,-L/2-.1),trim)
 part("Bumper",Vector3.new(5.3,.45,.4),Vector3.new(0,1.05,L/2+.1),trim)
 lights(part,L,style.Van and 1.75 or 1.95,5.2)
 wheels(part,L,.95)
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
function Transit.Start()
 startTraffic()
 for _,pad in ipairs(workspace.MidnightCity.BusStops:GetChildren()) do
  local stop={Id=pad.Name,Name=pad:GetAttribute("StopName"),Pad=pad,Road=pad:GetAttribute("RoadPosition")}
  Transit.Stops[stop.Id]=stop
  if stop.Id=="Mall" then dressMallStop(pad) end
  pad.Ride.Triggered:Connect(function(player)
   local current,d=closest(player)
   if current==stop and d<=13 then RS.MidnightNetwork.OpenPanel:FireClient(player,"Travel") end
  end)
 end
 Players.PlayerRemoving:Connect(function(p)
  for _,trip in pairs(Transit.Trips) do for _,passenger in ipairs(trip.Passengers) do if passenger.Player==p then if passenger.Weld then passenger.Weld:Destroy() end;if passenger.Root.Parent then passenger.Root.Anchored=passenger.Anchored end end end end
 end)
end
return Transit

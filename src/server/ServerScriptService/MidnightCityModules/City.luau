
local Tween=game:GetService("TweenService")
local Catalog=require(script.Parent.Catalog)
local City={}
local world=workspace:WaitForChild("MidnightCity")
local citizens=Instance.new("Folder");citizens.Name="Citizens";citizens.Parent=world
-- Townsfolk: one body shared by street citizens and shop customers. Every part keeps CitizenRest (offset from the
-- foot root) and CitizenGroup, so MidnightGameplay poses walkers from the replicated root alone, while CustomerFlow
-- poses the same named limbs on the server during a shop visit.
local shirts={{65,120,128},{161,83,79},{88,104,153},{139,111,68},{110,139,91},{142,94,137},{72,130,162},{169,119,76}}
local skins={{219,178,141},{171,124,88},{237,199,167},{126,88,66},{241,204,170},{150,103,72}}
local hairs={{77,52,35},{30,36,45},{118,74,42},{214,170,92},{150,62,48}}
local pants={{30,36,45},{39,48,57},{58,74,108},{70,60,52}}
local groups={LeftLeg="LeftLeg",LeftShoe="LeftLeg",RightLeg="RightLeg",RightShoe="RightLeg",LeftArm="LeftArm",LeftHand="LeftArm",RightArm="RightArm",RightHand="RightArm",
 Body="Body",Collar="Body",ChestStripe="Body",Pocket="Body",RileyScarf="Body",ReviewerBadge="Body",TakeawayPart="RightArm"}
local function rgb(list,i) return Color3.fromRGB(unpack(list[(i-1)%#list+1])) end
-- Adds a part posed at an offset from the model's root (also used for visit accessories such as badges).
function City.Part(m,name,size,offset,color,shape)
 local a=Instance.new("Part");a.Name=name;a.Size=size;a.CFrame=m.PrimaryPart.CFrame*CFrame.new(offset);a.Color=color
 a.Anchored=true;a.CanCollide=false;a.CanTouch=false;a.CanQuery=false;a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth
 if shape then a.Shape=shape end
 a:SetAttribute("CitizenRest",CFrame.new(offset));a:SetAttribute("CitizenGroup",groups[name] or "Head");a.Parent=m;return a
end
-- Riley's glasses and scarf; tagged VisitLook when lent to another citizen for one visit.
function City.RileyLook(m,tag)
 local frame,lens=Color3.fromRGB(37,44,51),Color3.fromRGB(165,215,214)
 local added={}
 for _,x in {-.3,.3} do
  table.insert(added,City.Part(m,"RileyGlasses",Vector3.new(.47,.28,.055),Vector3.new(x,4.23,-.72),frame))
  table.insert(added,City.Part(m,"RileyLens",Vector3.new(.33,.17,.06),Vector3.new(x,4.23,-.76),lens))
 end
 table.insert(added,City.Part(m,"GlassesBridge",Vector3.new(.16,.055,.06),Vector3.new(0,4.23,-.76),frame))
 table.insert(added,City.Part(m,"RileyScarf",Vector3.new(1.05,.16,1.08),Vector3.new(0,3.35,0),Color3.fromRGB(221,165,87)))
 if tag then for _,p in added do p:SetAttribute("VisitLook",true) end end
end
local function build(name,seed,cf,regular)
 local m=Instance.new("Model");m.Name=name;m:SetAttribute("CitizenName",name);m:SetAttribute("CitizenSeed",seed)
 local root=Instance.new("Part");root.Name="Root";root.Size=Vector3.new(.05,.05,.05);root.Transparency=1;root.Anchored=true
 root.CanCollide=false;root.CanTouch=false;root.CanQuery=false;root.CFrame=cf;root.Parent=m;m.PrimaryPart=root
 local function part(n,size,pos,col,shape) return City.Part(m,n,size,pos,col,shape) end
 local shirt,skin,hair=rgb(shirts,seed),rgb(skins,seed),rgb(hairs,seed)
 if regular then shirt=Color3.fromRGB(57,133,119);skin=Color3.fromRGB(219,178,141);hair=Color3.fromRGB(70,45,32);m:SetAttribute("RegularId","riley") end
 local dark=Color3.fromRGB(30,36,45)
 local leg=rgb(pants,seed+1)
 local accent=rgb(shirts,seed+2)
 local shoe=seed%3==0 and Color3.fromRGB(132,92,64) or seed%5==0 and Color3.fromRGB(232,232,226) or Color3.fromRGB(23,28,36)
 part("LeftLeg",Vector3.new(.6,1.5,.7),Vector3.new(-.45,.75,0),leg)
 part("RightLeg",Vector3.new(.6,1.5,.7),Vector3.new(.45,.75,0),leg)
 part("LeftShoe",Vector3.new(.68,.32,.95),Vector3.new(-.45,.03,-.12),shoe)
 part("RightShoe",Vector3.new(.68,.32,.95),Vector3.new(.45,.03,-.12),shoe)
 part("Body",Vector3.new(1.8,1.9,1),Vector3.new(0,2.45,0),shirt)
 part("LeftArm",Vector3.new(.46,1.2,.56),Vector3.new(-1.05,2.62,0),shirt)
 part("RightArm",Vector3.new(.46,1.2,.56),Vector3.new(1.05,2.62,0),shirt)
 part("LeftHand",Vector3.new(.48,.38,.58),Vector3.new(-1.05,1.9,0),skin,Enum.PartType.Ball)
 part("RightHand",Vector3.new(.48,.38,.58),Vector3.new(1.05,1.9,0),skin,Enum.PartType.Ball)
 part("Head",Vector3.new(1.4,1.4,1.4),Vector3.new(0,4.1,0),skin,Enum.PartType.Ball)
 part("Hair",Vector3.new(1.44,.4,1.42),Vector3.new(0,4.65,.03),hair)
 local hairStyle=seed%4
 if hairStyle==0 then
  part("HairBack",Vector3.new(1.4,1.05,.32),Vector3.new(0,4.28,.58),hair)
  part("HairSide",Vector3.new(.25,.75,.75),Vector3.new(-.67,4.32,.18),hair)
 elseif hairStyle==1 then
  part("HairSweep",Vector3.new(.75,.25,1.43),Vector3.new(-.32,4.73,-.02),hair)
 elseif hairStyle==2 then
  part("HairSide",Vector3.new(.26,.82,.8),Vector3.new(.66,4.3,.18),hair)
  part("HairSide",Vector3.new(.26,.82,.8),Vector3.new(-.66,4.3,.18),hair)
 else
  part("HairBun",Vector3.new(.62,.62,.62),Vector3.new(0,4.95,.32),hair,Enum.PartType.Ball)
 end
 for _,x in ipairs({-.28,.28}) do
  local e=part("Eye",Vector3.new(.14,.17,.06),Vector3.new(x,4.22,-.67),dark);e.Material=Enum.Material.Neon
  local shine=part("EyeShine",Vector3.new(.045,.055,.025),Vector3.new(x-.025,4.26,-.715),Color3.fromRGB(235,248,245));shine.Material=Enum.Material.Neon
  part("Brow",Vector3.new(.3,.055,.055),Vector3.new(x,4.43,-.66),hair)
 end
 part("Nose",Vector3.new(.1,.13,.07),Vector3.new(0,4.07,-.7),skin:Lerp(Color3.fromRGB(112,72,66),.18),Enum.PartType.Ball)
 part("Smile",Vector3.new(.34,.055,.055),Vector3.new(0,3.89,-.68),skin:Lerp(Color3.fromRGB(92,40,53),.7))
 local blush=skin:Lerp(Color3.fromRGB(235,102,118),.38)
 part("LeftBlush",Vector3.new(.18,.07,.035),Vector3.new(-.43,4.01,-.66),blush)
 part("RightBlush",Vector3.new(.18,.07,.035),Vector3.new(.43,4.01,-.66),blush)
 part("Collar",Vector3.new(1.1,.16,1.04),Vector3.new(0,3.34,0),accent)
 if regular then City.RileyLook(m,false)
 elseif seed%3==0 then
  part("Cap",Vector3.new(1.55,.2,1.7),Vector3.new(0,4.92,-.1),shirt)
  part("CapBrim",Vector3.new(.9,.09,.4),Vector3.new(0,4.84,-.78),shirt)
 elseif seed%3==1 then
  part("ChestStripe",Vector3.new(1.82,.22,1.02),Vector3.new(0,2.55,0),accent)
 else
  part("Pocket",Vector3.new(.42,.38,.07),Vector3.new(.48,2.55,-.53),accent)
 end
 return m
end
-- Street walking moves only the invisible root (clients pose the body), so the server copies of the body parts
-- lag behind. Snap brings them back to the root at each stop and before CustomerFlow takes over the limbs.
local function snap(m)
 local root=m.PrimaryPart;if not root then return end
 for _,p in m:GetChildren() do local rest=p:IsA("BasePart") and p:GetAttribute("CitizenRest");if rest then p.CFrame=root.CFrame*rest end end
end
-- Pedestrians wait at the curb until no car is on the crossing and every approaching car can still stop.
-- Transit installs City.CrossingClear(x); once someone is on the road, cars yield to them.
local ROAD_NORTH,ROAD_SOUTH=-22.5,-47.5
local function onRoad(z) return z<ROAD_NORTH and z>ROAD_SOUTH end
function City.CrossesRoad(from,to) return not onRoad(from.Z) and (onRoad(to.Z) or (from.Z>-35)~=(to.Z>-35)) end
function City.WaitToCross(x,still)
 while still() and City.CrossingClear and not City.CrossingClear(x) do task.wait(.2) end
 return still()
end
local moving=setmetatable({},{__mode="k"})
local function move(m,point,speed)
 local root=m.PrimaryPart;if not root or not m.Parent then return false end
 local origin=root.Position;local delta=point-origin
 if delta.Magnitude<.1 then return true end
 if City.CrossesRoad(origin,point) then
  -- Recruit/Release cancel through moving[m] while the citizen waits at the curb.
  local waiter={Cancel=function(self) self.Cancelled=true end}
  moving[m]=waiter
  local ok=City.WaitToCross(point.X,function() return not waiter.Cancelled and m.Parent~=nil end)
  if moving[m]==waiter then moving[m]=nil end
  if not ok then return false end
 end
 local flat=Vector3.new(delta.X,0,delta.Z)
 local cf=flat.Magnitude>.05 and CFrame.lookAt(origin,origin+flat) or root.CFrame
 root.CFrame=cf
 local value=Instance.new("CFrameValue");value.Value=cf
 local tween=Tween:Create(value,TweenInfo.new(delta.Magnitude/(speed or 7),Enum.EasingStyle.Linear),{Value=cf.Rotation+point})
 -- Changed is deferred: a step queued before Recruit cancels must not turn the root after CustomerFlow has
 -- turned the whole body, or the head/torso keep the old heading for the whole visit.
 local connection=value.Changed:Connect(function(v) if root.Parent and tween.PlaybackState~=Enum.PlaybackState.Cancelled then root.CFrame=v end end)
 moving[m]=tween;tween:Play();local status=tween.Completed:Wait()
 if moving[m]==tween then moving[m]=nil end
 connection:Disconnect();value:Destroy()
 return status==Enum.PlaybackState.Completed and m.Parent~=nil
end
-- Walk along the sidewalk on the current side of MainStreet and cross only at a zebra crossing.
local NORTH_WALK,SOUTH_WALK,WALK_Y=-20,-53,1.35
local CROSSINGS={53,163,273,383}
local jogLoop,parkEntries={},{}
local function sideOf(z) return z< -35 and SOUTH_WALK or NORTH_WALK end
local function nearestLoopIndex(point)
 local best,cost
 for i,p in jogLoop do local d=(Vector2.new(p.X,p.Z)-Vector2.new(point.X,point.Z)).Magnitude;if not cost or d<cost then best,cost=i,d end end
 return best,cost
end
local function appendLoop(points,fromIndex,toIndex)
 local n=#jogLoop;if n==0 or not fromIndex or not toIndex then return end
 local forward=(toIndex-fromIndex)%n;local backward=(fromIndex-toIndex)%n;local step=forward<=backward and 1 or -1
 local i=fromIndex
 while i~=toIndex do i=(i-1+step)%n+1;table.insert(points,jogLoop[i]) end
end
function City.Route(from,to)
 local points={};local start=from
 -- Citizens are anchored visual rigs, so physics cannot stop them. When one leaves a park routine/customer
 -- handoff, keep it on the verified-clear oval trail and send it through a side entrance before town routing.
 local loopIndex,loopDistance=nearestLoopIndex(from)
 if loopDistance and loopDistance<10 and #parkEntries==2 then
  local exitIndex=to.X<445 and 1 or math.floor(#jogLoop/2)+1
  appendLoop(points,loopIndex,exitIndex)
  local entry=to.X<445 and parkEntries[1] or parkEntries[2]
  table.insert(points,entry);start=entry
 end
 local a,b=sideOf(start.Z),sideOf(to.Z)
 table.insert(points,Vector3.new(start.X,WALK_Y,a))
 if a~=b then
  local best;for _,x in CROSSINGS do if not best or math.abs(start.X-x)+math.abs(to.X-x)<math.abs(start.X-best)+math.abs(to.X-best) then best=x end end
  table.insert(points,Vector3.new(best,WALK_Y,a));table.insert(points,Vector3.new(best,WALK_Y,b))
 end
 table.insert(points,Vector3.new(to.X,WALK_Y,b));table.insert(points,to)
 return points
end
local function routeLength(from,points) local total,last=0,from;for _,p in points do total+=(p-last).Magnitude;last=p end;return total end
-- Runtime town dressing: lit windows, trim, door lighting, rooftop clutter and each landmark's signature silhouette.
local TREE_WALK_CLEARANCE=3.5 -- trunk distance from a road/sidewalk edge: base bushes reach 3.1 studs from the trunk
local TREE_BENCH_CLEARANCE=4 -- trunk distance from a bench seat edge (base bushes included)
local STREET_LIGHT_MIN_GAP=8 -- closest a city lamp may stand to a shop street light along the curb
local accents={APARTMENTS={255,150,80},["CORNER MARKET"]={110,220,120},["CITY CLINIC"]={120,235,200},["LATE SHIFT OFFICE"]={110,160,255},["BUS TERMINAL"]={255,200,70}}
-- Landmark identity: every landmark shares the same 60x27x25 scene box, so each gets its own facade, roof colour,
-- window light and which generic roof items fit around its signature rooftop structure.
local looks={
 APARTMENTS={Body={124,66,52},Material=Enum.Material.Brick,Roof={58,40,36},Awning=true,RoofKit={AC=true}},
 ["CORNER MARKET"]={Body={196,184,158},Material=Enum.Material.Concrete,Roof={34,96,62},RoofKit={AC=true,AC2=true,Antenna=true}},
 ["CITY CLINIC"]={Body={214,222,222},Roof={176,186,188},RoofKit={AC=true},Windows={{150,215,200},{170,200,230},{200,220,215}}},
 ["LATE SHIFT OFFICE"]={Body={44,60,86},Material=Enum.Material.Glass,Roof={28,32,40},Awning=true,RoofKit={AC=true},Windows={{140,180,235},{110,150,215},{190,205,230}}},
 ["BUS TERMINAL"]={Body={178,150,112},Material=Enum.Material.Sandstone,Roof={74,130,112},RoofKit={}},
}
local function dressBuilding(model,index)
 local body,sign=model:FindFirstChild("Building"),model:FindFirstChild("Sign")
 if not body or not sign then return end
 local old=model:FindFirstChild("TownDetail");if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="TownDetail";folder.Parent=model
 local accent=Color3.fromRGB(unpack(accents[model.Name] or {255,190,110}))
 local look=looks[model.Name] or {Awning=true,RoofKit={AC=true,AC2=true,Antenna=true}}
 if look.Body then body.Color=Color3.fromRGB(unpack(look.Body));body.Material=look.Material or Enum.Material.SmoothPlastic end
 local roof=model:FindFirstChild("Roof");if roof and look.Roof then roof.Color=Color3.fromRGB(unpack(look.Roof)) end
 local frameColor,metal=Color3.fromRGB(38,40,46),Color3.fromRGB(96,102,110)
 local half=body.Size/2
 local function at(x,y,z) return body.CFrame*CFrame.new(x,y,z) end
 local function p(name,size,cf,color,material,shape,solid)
  local a=Instance.new("Part");a.Name=name;a.Size=size;a.CFrame=cf;a.Color=color;a.Material=material or Enum.Material.SmoothPlastic
  a.Anchored=true;a.CanCollide=solid==true;a.CanQuery=false;a.CanTouch=false;a.CastShadow=size.Magnitude>=2;if shape then a.Shape=shape end;a.Parent=folder;return a
 end
 local function bench(x,width,color,material)
  p("Bench",Vector3.new(width,.4,1.6),at(x,-half.Y+1.4,half.Z+1.6),color,material,nil,true)
  for _,dx in {-width/2+.5,width/2-.5} do p("BenchLeg",Vector3.new(.3,1.2,1.2),at(x+dx,-half.Y+.6,half.Z+1.6),Color3.fromRGB(38,40,46),Enum.Material.Metal) end
 end
 local function light(parent,color,brightness,range) local l=Instance.new("PointLight");l.Color=color;l.Brightness=brightness;l.Range=range;l.Parent=parent;return l end
 -- Darker-than-final tones: Neon + Bloom brightens them, and pale values blow out to white.
 local lit={Color3.fromRGB(230,160,80),Color3.fromRGB(215,135,70),Color3.fromRGB(240,190,110),Color3.fromRGB(95,140,215)}
 if look.Windows then lit={};for _,c in look.Windows do table.insert(lit,Color3.fromRGB(unpack(c))) end end
 local function label(part,text,color,font,canvas)
  local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.CanvasSize=canvas;gui.LightInfluence=0;gui.Parent=part
  local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=text;t.TextScaled=true;t.Font=font;t.TextColor3=color;t.Parent=gui
 end
 local function windowColor(n)
  local k=(n*7+index*3)%9
  -- A clinic should read as open and safe at night; unlike homes/offices, every patient-facing window stays lit.
  if model.Name=="CITY CLINIC" then return lit[k%#lit+1],true end
  if k==0 then return Color3.fromRGB(34,44,56),false end
  return lit[k%#lit+1],true
 end
 -- Front windows: glow, frame cross and sill. Apartments also get flower boxes.
 local n=0
 for _,w in model:GetChildren() do if w.Name=="Window" and w:IsA("BasePart") then
  n+=1;local color,on=windowColor(n)
  local replacedByMarketStorefront=model.Name=="CORNER MARKET" and w.Position.Y<body.Position.Y
  if replacedByMarketStorefront then
   -- The wide shopfront replaces these four scene windows. Leaving both faces visible caused z-fighting while walking past.
   w.Transparency=1;w.CanCollide=false;w.CanQuery=false
  else
   w.Color=color;w.Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic
   p("WindowMullion",Vector3.new(.25,w.Size.Y,.12),w.CFrame*CFrame.new(0,0,.2),frameColor)
   p("WindowMullion",Vector3.new(w.Size.X,.25,.12),w.CFrame*CFrame.new(0,0,.2),frameColor)
   p("WindowSill",Vector3.new(w.Size.X+.8,.3,.7),w.CFrame*CFrame.new(0,-w.Size.Y/2-.15,.3),Color3.fromRGB(196,190,176))
  end
  if not replacedByMarketStorefront and model.Name=="APARTMENTS" and on then
   p("FlowerBox",Vector3.new(w.Size.X-.6,.5,.5),w.CFrame*CFrame.new(0,-w.Size.Y/2+.1,.55),Color3.fromRGB(120,74,48),Enum.Material.Wood)
   for i=-2,2 do p("Flower",Vector3.new(.45,.45,.45),w.CFrame*CFrame.new(i*1.1,-w.Size.Y/2+.55,.55),i%2==0 and Color3.fromRGB(255,120,160) or Color3.fromRGB(255,220,90),nil,Enum.PartType.Ball) end
  elseif model.Name=="LATE SHIFT OFFICE" and n%3==0 then
   p("WallAC",Vector3.new(2.2,1.4,1.2),w.CFrame*CFrame.new(2.2,-w.Size.Y/2-1.2,.7),metal,Enum.Material.Metal)
  end
 end end
 -- Side windows so the buildings read as occupied from down the street.
 for _,side in {-1,1} do for row,y in {-6.5,4.5} do for col,z in {-7,0,7} do
  n+=1;local color,on=windowColor(n)
  local wcf=at(side*(half.X+.15),y,z)
  p("SideWindow",Vector3.new(.3,4.6,4),wcf,color,on and Enum.Material.Neon or Enum.Material.SmoothPlastic)
  p("WindowSill",Vector3.new(.7,.3,4.6),wcf*CFrame.new(side*.25,-2.45,0),Color3.fromRGB(196,190,176))
 end end end
 -- Trim: plinth, floor band and an accent neon strip under the roof edge.
 p("Plinth",Vector3.new(body.Size.X+.6,1.2,body.Size.Z+.6),at(0,-half.Y+.6,0),body.Color:Lerp(Color3.new(),.35),Enum.Material.Concrete)
 p("FloorBand",Vector3.new(body.Size.X+.5,.6,body.Size.Z+.5),at(0,-1,0),body.Color:Lerp(Color3.new(1,1,1),.25))
 p("RoofStrip",Vector3.new(body.Size.X+.4,.25,.25),at(0,half.Y-.4,half.Z+.2),accent,Enum.Material.Neon)
 -- Sign glow and underline.
 light(sign,Color3.fromRGB(255,220,170),1.4,12)
 p("SignUnderline",Vector3.new(sign.Size.X-4,.25,.25),CFrame.new(sign.Position+Vector3.new(0,-sign.Size.Y/2-.35,.3)),accent,Enum.Material.Neon)
 -- Entrance: warm lobby glow, frame, small awning and a lamp.
 local door=model:FindFirstChild("Door")
 if door then
  door.Color=Color3.fromRGB(255,214,150);door.Material=Enum.Material.Neon
  local dcf=door.CFrame;local dw,dh=door.Size.X,door.Size.Y
  p("DoorFrame",Vector3.new(.5,dh+.5,.4),dcf*CFrame.new(-dw/2-.25,.25,.2),frameColor)
  p("DoorFrame",Vector3.new(.5,dh+.5,.4),dcf*CFrame.new(dw/2+.25,.25,.2),frameColor)
  p("DoorFrame",Vector3.new(dw+1,.5,.4),dcf*CFrame.new(0,dh/2+.25,.2),frameColor)
  p("DoorBars",Vector3.new(.2,dh,.15),dcf*CFrame.new(0,0,.2),frameColor)
  if look.Awning then p("DoorAwning",Vector3.new(dw+3,.35,2.6),dcf*CFrame.new(0,dh/2+1.1,1.3)*CFrame.Angles(math.rad(12),0,0),accent:Lerp(Color3.new(),.2),Enum.Material.Fabric) end
  local lamp=p("DoorLamp",Vector3.new(.6,.6,.6),dcf*CFrame.new(0,dh/2+.6,.6),Color3.fromRGB(255,226,170),Enum.Material.Neon,Enum.PartType.Ball)
  light(lamp,Color3.fromRGB(255,206,150),1.6,14)
  p("DoorStep",Vector3.new(dw+2,.3,2),dcf*CFrame.new(0,-dh/2+.1,1.1),Color3.fromRGB(120,120,118),Enum.Material.Concrete,nil,true)
 end
 -- Rooftop clutter seen from across the street.
 local top=half.Y+1
 local kit=look.RoofKit
 if kit.AC then p("RoofAC",Vector3.new(4,2.4,3),at(-14,top+1.2,-4),metal,Enum.Material.Metal) end
 if kit.AC2 then p("RoofAC",Vector3.new(3,2,3),at(16,top+1,-6),metal,Enum.Material.Metal) end
 if kit.Antenna then
  p("AntennaPole",Vector3.new(.3,8,.3),at(22,top+4,4),metal,Enum.Material.Metal)
  p("AntennaLight",Vector3.new(.6,.6,.6),at(22,top+8.2,4),Color3.fromRGB(255,60,60),Enum.Material.Neon,Enum.PartType.Ball)
 end
 -- Signature props on the sidewalk in front (citizens stand further out, near the street), plus each landmark's
 -- own silhouette: walk-up balconies, a market storefront, a clinic canopy and helipad, an office tower, a vaulted terminal.
 local front=half.Z
 local rad=math.rad
 if model.Name=="APARTMENTS" then
  p("WaterTank",Vector3.new(5,4,4),at(-22,top+2.5,5)*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(150,108,80),Enum.Material.WoodPlanks,Enum.PartType.Cylinder)
  for _,x in {-6,6} do
   p("Planter",Vector3.new(2,1.6,2),at(x,-half.Y+.8,front+1.5),Color3.fromRGB(150,100,70),Enum.Material.Brick,nil,true)
   p("Shrub",Vector3.new(2.6,2.6,2.6),at(x,-half.Y+2.6,front+1.5),Color3.fromRGB(60,128,72),Enum.Material.Grass,Enum.PartType.Ball)
  end
  -- Upper-floor balconies with railings.
  local stone=Color3.fromRGB(176,164,150)
  for _,w in model:GetChildren() do if w.Name=="Window" and w:IsA("BasePart") and w.Position.Y>body.Position.Y then
   local width=w.Size.X+1.6
   p("Balcony",Vector3.new(width,.4,2.6),w.CFrame*CFrame.new(0,-w.Size.Y/2-.6,1.3),stone,Enum.Material.Concrete)
   p("BalconyRail",Vector3.new(width,.2,.2),w.CFrame*CFrame.new(0,-w.Size.Y/2+1.2,2.5),frameColor,Enum.Material.Metal)
   for i=-3,3 do p("BalconyBar",Vector3.new(.15,1.6,.15),w.CFrame*CFrame.new(i*(width-.2)/6,-w.Size.Y/2+.4,2.5),frameColor,Enum.Material.Metal) end
  end end
  -- Zigzag fire escape down the east wall.
  local iron=Color3.fromRGB(44,46,52);local ex=half.X+1.6
  for _,y in {-9.4,1.6} do
   p("FireLanding",Vector3.new(3,.3,18),at(ex,y,0),iron,Enum.Material.Metal)
   p("FireRail",Vector3.new(.2,.2,18),at(ex+1.4,y+1.4,0),iron,Enum.Material.Metal)
   for z=-8,8,4 do p("FireRail",Vector3.new(.15,1.4,.15),at(ex+1.4,y+.7,z),iron,Enum.Material.Metal) end
  end
  local a,b=at(ex,-9.4,-7).Position,at(ex,1.6,7).Position
  p("FireStair",Vector3.new(1.6,.3,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),iron,Enum.Material.Metal)
  p("FireLadder",Vector3.new(.2,12,1.2),at(ex+.4,7.6,-8),iron,Enum.Material.Metal)
  -- Setback penthouse with a rooftop garden and string lights in front of it.
  p("Penthouse",Vector3.new(28,8,14),at(4,top+4,-3),Color3.fromRGB(150,86,66),Enum.Material.Brick)
  p("PenthouseRoof",Vector3.new(30,.6,16),at(4,top+8.3,-3),Color3.fromRGB(58,40,36))
  for i,x in {-5,1,7,13} do
   local on=(i+index)%3~=0
   p("PenthouseWindow",Vector3.new(3.6,3.6,.2),at(x,top+4.4,4.05),on and Color3.fromRGB(235,170,90) or Color3.fromRGB(34,44,56),on and Enum.Material.Neon or Enum.Material.SmoothPlastic)
  end
  for _,x in {-6,4,14} do
   p("RoofPlanter",Vector3.new(6,1.2,2),at(x,top+.6,9),Color3.fromRGB(120,74,48),Enum.Material.WoodPlanks)
   for dx=-2,2,2 do p("RoofShrub",Vector3.new(1.8,1.8,1.8),at(x+dx,top+1.8,9),Color3.fromRGB(62,128,70),Enum.Material.Grass,Enum.PartType.Ball) end
  end
  for _,x in {-10,18} do p("LightPole",Vector3.new(.25,4,.25),at(x,top+2,11),iron,Enum.Material.Metal) end
  for k=1,13 do local t=k/14
   p("StringLight",Vector3.new(.35,.35,.35),at(-10+28*t,top+3.8-math.sin(t*math.pi)*1.2,11),k%2==0 and Color3.fromRGB(255,214,120) or Color3.fromRGB(255,150,90),Enum.Material.Neon,Enum.PartType.Ball)
  end
 elseif model.Name=="CORNER MARKET" then
  local fruit={Color3.fromRGB(240,70,60),Color3.fromRGB(255,170,40),Color3.fromRGB(150,210,70)}
  for i,x in {-11,-7.5,7.5} do
   p("Crate",Vector3.new(3,1.6,2.2),at(x,-half.Y+.8,front+1.8),Color3.fromRGB(176,128,76),Enum.Material.Wood,nil,true)
   for j=-1,1 do p("Fruit",Vector3.new(.8,.8,.8),at(x+j*.9,-half.Y+1.9,front+1.8),fruit[i],nil,Enum.PartType.Ball) end
  end
  local open=p("OpenSign",Vector3.new(5,1.6,.2),at(-10,-3,front+.3),Color3.fromRGB(20,24,28))
  label(open,"OPEN 24H",Color3.fromRGB(255,90,150),Enum.Font.GothamBlack,Vector2.new(300,96))
  -- Wide lit storefront glass with stocked shelves either side of the door.
  local green=Color3.fromRGB(36,104,64)
  local goods={Color3.fromRGB(230,80,70),Color3.fromRGB(250,190,60),Color3.fromRGB(90,170,230),Color3.fromRGB(130,200,90),Color3.fromRGB(240,130,180)}
  for _,side in {-1,1} do
   local cx=side*13.5
   local glass=p("Storefront",Vector3.new(19.5,6.4,.16),at(cx,-7,front+.38),Color3.fromRGB(178,214,194),Enum.Material.Glass)
   glass.Transparency=.18;glass.Reflectance=.08
   local glow=Instance.new("SurfaceLight");glow.Face=Enum.NormalId.Back;glow.Color=Color3.fromRGB(255,226,166);glow.Brightness=1.2;glow.Range=10;glow.Angle=120;glow.Parent=glass
   p("StoreKick",Vector3.new(19.5,1.6,.4),at(cx,-11,front+.3),green)
   for k=0,3 do p("StoreMullion",Vector3.new(.3,6.4,.3),at(cx-9.75+k*6.5,-7,front+.52),green) end
   for r,y in {-9,-6.3} do
    p("StoreShelf",Vector3.new(19,.3,.15),at(cx,y,front+.54),Color3.fromRGB(70,50,36))
    for k=1,8 do p("ShelfGoods",Vector3.new(1.1,1,.15),at(cx-9.5+k*2.1,y+.65,front+.56),goods[(k+r+side)%#goods+1]) end
   end
  end
  -- Green-and-white striped awning across the whole frontage.
  local tilt=rad(20)
  for k=0,23 do
   local x=-23+k*2;local c=k%2==0 and Color3.fromRGB(46,150,84) or Color3.fromRGB(226,226,214)
   p("MarketAwning",Vector3.new(2,.25,4.4),at(x,-1.8,front+2.1)*CFrame.Angles(tilt,0,0),c,Enum.Material.Fabric)
   p("AwningValance",Vector3.new(2,.8,.15),at(x,-1.8-2.2*math.sin(tilt)-.4,front+2.1+2.2*math.cos(tilt)),c,Enum.Material.Fabric)
  end
  -- Rooftop billboard and a giant apple.
  for _,x in {-16,4} do p("BillboardLeg",Vector3.new(.5,3.4,.5),at(x,top+1.7,8),metal,Enum.Material.Metal) end
  local board=p("MarketBillboard",Vector3.new(24,6.4,.4),at(-6,top+6.6,8),Color3.fromRGB(26,60,40))
  label(board,"FRESH • 24/7",Color3.fromRGB(255,224,110),Enum.Font.GothamBlack,Vector2.new(600,160))
  p("BillboardTrim",Vector3.new(24.6,.3,.5),at(-6,top+9.9,8),Color3.fromRGB(110,220,120),Enum.Material.Neon)
  light(board,Color3.fromRGB(255,230,170),1.2,16)
  local apple=p("GiantApple",Vector3.new(6.4,6,6.4),at(11,top+3.2,8),Color3.fromRGB(196,40,40),nil,Enum.PartType.Ball)
  p("AppleStem",Vector3.new(.4,1.4,.4),at(11,top+6.6,8),Color3.fromRGB(90,60,36))
  p("AppleLeaf",Vector3.new(1.8,.25,1),at(11.9,top+6.8,8)*CFrame.Angles(0,0,rad(25)),Color3.fromRGB(90,190,80))
  light(apple,Color3.fromRGB(255,120,110),1,10)
 elseif model.Name=="CITY CLINIC" then
  local green=Color3.fromRGB(70,235,120);local white=Color3.fromRGB(226,232,232);local teal=Color3.fromRGB(40,150,150)
  p("ClinicCross",Vector3.new(1.2,4,.3),at(-27,2,front+.3),green,Enum.Material.Neon)
  p("ClinicCross",Vector3.new(4,1.2,.3),at(-27,2,front+.3),green,Enum.Material.Neon)
  light(folder:FindFirstChild("ClinicCross"),green,1,10)
  bench(9,5,Color3.fromRGB(120,84,56),Enum.Material.Wood)
  p("ClinicBand",Vector3.new(body.Size.X+.3,.8,body.Size.Z+.3),at(0,half.Y-.9,0),teal)
  -- Emergency entrance canopy on two pillars.
  p("ClinicCanopy",Vector3.new(16,.7,8),at(0,-3.2,front+4),white)
  local fascia=p("CanopyFascia",Vector3.new(16.2,1.3,.3),at(0,-3.2,front+8.1),white)
  label(fascia,"EMERGENCY",Color3.fromRGB(220,50,50),Enum.Font.GothamBlack,Vector2.new(500,60))
  p("CanopyGlow",Vector3.new(15,.2,7),at(0,-3.65,front+4),Color3.fromRGB(200,235,230),Enum.Material.Neon)
  for _,side in {-1,1} do p("CanopyPillar",Vector3.new(1,9.6,1),at(side*7,-8.6,front+7.4),white,nil,nil,true) end
  -- Rooftop helipad and a lit green cross.
  local pad=at(12,top,-1)*CFrame.Angles(0,0,rad(90))
  p("Helipad",Vector3.new(.4,18,18),pad*CFrame.new(.2,0,0),Color3.fromRGB(56,60,66),Enum.Material.Concrete,Enum.PartType.Cylinder)
  p("HelipadRing",Vector3.new(.42,16,16),pad*CFrame.new(.21,0,0),Color3.fromRGB(240,200,60),nil,Enum.PartType.Cylinder)
  p("Helipad",Vector3.new(.44,14.6,14.6),pad*CFrame.new(.22,0,0),Color3.fromRGB(56,60,66),Enum.Material.Concrete,Enum.PartType.Cylinder)
  for _,dx in {-2.2,2.2} do p("HelipadH",Vector3.new(1.2,.1,7),at(12+dx,top+.47,-1),white) end
  p("HelipadH",Vector3.new(3.2,.1,1.2),at(12,top+.47,-1),white)
  for k=0,7 do local a=k*math.pi/4
   p("PadLight",Vector3.new(.5,.5,.5),at(12+math.cos(a)*9.4,top+.4,-1+math.sin(a)*9.4),k%2==0 and green or white,Enum.Material.Neon,Enum.PartType.Ball)
  end
  for _,dx in {-3,3} do p("CrossLeg",Vector3.new(.5,2.4,.5),at(-14+dx,top+1.2,6),metal,Enum.Material.Metal) end
  local cross=p("RoofCross",Vector3.new(2.2,8,.8),at(-14,top+6.4,6),green,Enum.Material.Neon)
  p("RoofCross",Vector3.new(8,2.2,.8),at(-14,top+6.4,6),green,Enum.Material.Neon)
  light(cross,green,1.5,18)
  -- Ambulance parked beside the clinic, facing the street.
  local ax,g=half.X+9,-half.Y
  local red=Color3.fromRGB(210,50,50)
  p("AmbulanceBox",Vector3.new(6.4,6,9),at(ax,g+4.2,0),white,nil,nil,true)
  p("AmbulanceCab",Vector3.new(6.2,4.2,3.6),at(ax,g+3.3,6.3),white,nil,nil,true)
  p("AmbulanceGlass",Vector3.new(5.6,1.8,.2),at(ax,g+4.3,8.15),Color3.fromRGB(30,40,52),Enum.Material.Glass)
  p("AmbulanceStripe",Vector3.new(6.5,.8,12.7),at(ax,g+3,1.8),red)
  for _,s in {-1,1} do
   p("AmbulanceCross",Vector3.new(.1,2.4,.7),at(ax+s*3.25,g+5.2,-.5),red)
   p("AmbulanceCross",Vector3.new(.1,.7,2.4),at(ax+s*3.25,g+5.2,-.5),red)
   for _,z in {-3,5.5} do p("AmbulanceWheel",Vector3.new(.8,2.2,2.2),at(ax+s*3.1,g+1.1,z),Color3.fromRGB(24,24,28),nil,Enum.PartType.Cylinder) end
  end
  p("SirenRed",Vector3.new(1.4,.5,.8),at(ax-1.2,g+5.65,6.3),Color3.fromRGB(255,50,50),Enum.Material.Neon)
  p("SirenBlue",Vector3.new(1.4,.5,.8),at(ax+1.2,g+5.65,6.3),Color3.fromRGB(60,120,255),Enum.Material.Neon)
 elseif model.Name=="LATE SHIFT OFFICE" then
  for _,x in {-5,5} do
   p("Planter",Vector3.new(1.6,1.8,1.6),at(x,-half.Y+.9,front+1.2),Color3.fromRGB(60,64,72),Enum.Material.Metal,nil,true)
   p("Shrub",Vector3.new(1.6,3.2,1.6),at(x,-half.Y+3.3,front+1.2),Color3.fromRGB(56,120,80),Enum.Material.Grass,Enum.PartType.Ball)
  end
  body.Reflectance=.12
  -- Curtain-wall fins between the window bays (stopping under the name sign).
  local fin=Color3.fromRGB(150,160,175)
  for _,x in {-30,-20,-10,10,20,30} do p("GlassFin",Vector3.new(.5,22.1,.8),at(x,-2.45,front+.4),fin,Enum.Material.Metal) end
  p("GlassFin",Vector3.new(.5,13,.8),at(0,2,front+.4),fin,Enum.Material.Metal)
  -- Setback glass tower with a lit window grid, logo, crown and spire.
  local tx,tz,th=6,-3,32
  local tower=p("OfficeTower",Vector3.new(26,th,16),at(tx,top+th/2,tz),Color3.fromRGB(38,52,76),Enum.Material.Glass);tower.Reflectance=.15
  local cool={Color3.fromRGB(140,180,235),Color3.fromRGB(110,150,215),Color3.fromRGB(190,205,230)}
  local dim=Color3.fromRGB(30,38,52)
  for row=0,6 do for col,dx in {-9,-3,3,9} do
   local k=(row*5+col*3+index)%7;local on=k~=0 and k~=4
   p("TowerWindow",Vector3.new(4.4,2.6,.2),at(tx+dx,top+3+row*3.8,tz+8.05),on and cool[k%3+1] or dim,on and Enum.Material.Neon or Enum.Material.SmoothPlastic)
  end end
  for row=0,6 do for col,dz in {-4,0,4} do
   local on=(row+col+index)%3~=0
   p("TowerWindow",Vector3.new(.2,2.6,3),at(tx-13.05,top+3+row*3.8,tz+dz),on and cool[(row+col)%3+1] or dim,on and Enum.Material.Neon or Enum.Material.SmoothPlastic)
  end end
  local logo=p("OfficeLogo",Vector3.new(14,2.6,.3),at(tx,top+th-2.4,tz+8.2),Color3.fromRGB(18,22,32))
  label(logo,"LATE SHIFT CO.",Color3.fromRGB(130,180,255),Enum.Font.GothamBlack,Vector2.new(560,100))
  p("TowerCrown",Vector3.new(26.6,.8,16.6),at(tx,top+th+.4,tz),accent,Enum.Material.Neon)
  p("TowerTop",Vector3.new(14,5,10),at(tx,top+th+3.3,tz),Color3.fromRGB(32,42,60),Enum.Material.Glass)
  p("Spire",Vector3.new(.6,14,.6),at(tx,top+th+12.8,tz),metal,Enum.Material.Metal)
  local beacon=p("SpireBeacon",Vector3.new(1,1,1),at(tx,top+th+20.3,tz),Color3.fromRGB(255,60,60),Enum.Material.Neon,Enum.PartType.Ball)
  light(beacon,Color3.fromRGB(255,60,60),1.5,14)
 elseif model.Name=="BUS TERMINAL" then
  local board=p("DepartureBoard",Vector3.new(5,2.4,.3),at(-26.5,-3.5,front+.3),Color3.fromRGB(16,18,22))
  label(board,"NEXT BUS\nMALL",Color3.fromRGB(255,190,60),Enum.Font.Code,Vector2.new(300,144))
  bench(9,6,Color3.fromRGB(70,90,110),Enum.Material.Metal)
  local copper,dark=Color3.fromRGB(74,130,112),Color3.fromRGB(46,70,64)
  -- Barrel-vaulted train-shed roof with ribs, a skylight ridge and glowing arched ends.
  local vx,vz,vlen,vd=5,-1,42,18
  p("TerminalVault",Vector3.new(vlen,vd,vd),at(vx,top-.5,vz),copper,Enum.Material.Metal,Enum.PartType.Cylinder)
  for x=-12,20,8 do p("VaultRib",Vector3.new(.7,vd+.6,vd+.6),at(x,top-.5,vz),dark,Enum.Material.Metal,Enum.PartType.Cylinder) end
  p("VaultSkylight",Vector3.new(vlen-2,.4,3),at(vx,top+8.55,vz),Color3.fromRGB(220,170,90),Enum.Material.Neon)
  for _,s in {-1,1} do p("VaultEndGlow",Vector3.new(.2,vd-3,vd-3),at(vx+s*(vlen/2+.1),top-.5,vz),Color3.fromRGB(230,170,90),Enum.Material.Neon,Enum.PartType.Cylinder) end
  -- Clock tower stopped at midnight, with a stepped copper cap.
  local cx,cz=-23,4
  p("ClockTower",Vector3.new(7,16,7),at(cx,top+8,cz),Color3.fromRGB(196,172,132),Enum.Material.Sandstone)
  p("ClockRim",Vector3.new(.25,6,6),at(cx,top+11,cz+3.55)*CFrame.Angles(0,rad(90),0),dark,Enum.Material.Metal,Enum.PartType.Cylinder)
  local face=p("ClockFace",Vector3.new(.3,5.2,5.2),at(cx,top+11,cz+3.6)*CFrame.Angles(0,rad(90),0),Color3.fromRGB(235,220,180),Enum.Material.Neon,Enum.PartType.Cylinder)
  light(face,Color3.fromRGB(255,225,170),1,10)
  for _,hand in {{1.5,.4,0},{2.3,.25,6}} do
   p("ClockHand",Vector3.new(hand[2],hand[1],.15),at(cx,top+11,cz+3.8)*CFrame.Angles(0,0,rad(hand[3]))*CFrame.new(0,hand[1]/2,0),Color3.fromRGB(30,30,34))
  end
  p("TowerCap",Vector3.new(8,1,8),at(cx,top+16.5,cz),dark,Enum.Material.Metal)
  for k,s in {6,4,2} do p("TowerRoof",Vector3.new(s,2,s),at(cx,top+16+k*2,cz),copper,Enum.Material.Metal) end
  p("TowerFinial",Vector3.new(.4,4,.4),at(cx,top+25,cz),Color3.fromRGB(220,180,80),Enum.Material.Metal)
  p("TowerFinial",Vector3.new(.9,.9,.9),at(cx,top+27.2,cz),Color3.fromRGB(255,210,90),Enum.Material.Neon,Enum.PartType.Ball)
  -- Long bus-bay canopy on posts with hanging bay numbers.
  p("BusCanopy",Vector3.new(52,.6,8),at(0,-1.5,front+4.6),dark,Enum.Material.Metal)
  p("CanopyEdge",Vector3.new(52,.3,.3),at(0,-1.65,front+8.7),accent,Enum.Material.Neon)
  p("CanopyGlow",Vector3.new(50,.2,6),at(0,-1.9,front+4.6),Color3.fromRGB(230,190,120),Enum.Material.Neon)
  for _,x in {-24,-8,8,24} do p("CanopyPost",Vector3.new(.8,11.7,.8),at(x,-7.65,front+8),metal,Enum.Material.Metal,nil,true) end
  for i,x in {-16,0,16} do
   local bay=p("BaySign",Vector3.new(4,1.6,.2),at(x,-3.2,front+8.3),Color3.fromRGB(16,18,22))
   label(bay,"BAY "..i,Color3.fromRGB(255,190,60),Enum.Font.GothamBlack,Vector2.new(200,80))
  end
 end
end
-- Shop street lights stand on the same curb line as the city lamps; a city lamp crowding a shop pole is removed.
function City.AlignStreetLights(model)
 local lamps={};for _,d in world:GetChildren() do if d.Name=="CityLampPole" and d:IsA("BasePart") then table.insert(lamps,d) end end
 if #lamps==0 then return end
 for _,pole in model:GetChildren() do if pole.Name=="StreetPole" and pole:IsA("BasePart") then
  local nearest;for _,l in lamps do if not nearest or math.abs(l.Position.X-pole.Position.X)<math.abs(nearest.Position.X-pole.Position.X) then nearest=l end end
  local shift=Vector3.new(0,0,nearest.Position.Z-pole.Position.Z)
  for _,head in model:GetChildren() do
   if head.Name=="StreetLight" and head:IsA("BasePart") and math.abs(head.Position.X-pole.Position.X)<.5 and math.abs(head.Position.Z-pole.Position.Z)<.5 then head.Position+=shift end
  end
  pole.Position+=shift
  for _,l in lamps do if l.Parent and math.abs(l.Position.X-pole.Position.X)<STREET_LIGHT_MIN_GAP then
   for _,head in world:GetChildren() do if head.Name=="CityLamp" and (Vector2.new(head.Position.X,head.Position.Z)-Vector2.new(l.Position.X,l.Position.Z)).Magnitude<.5 then head:Destroy() end end
   l:Destroy()
  end end
 end end
end
-- Tree variety for any model with trunk/crown pairs (shop rows and the park): size, shape (round, small, pine,
-- cluster, blossom, autumn), bushes at the base and fairy lights strung between neighbours in a row.
-- Extra parts carry TreeRowDecor so ShopService's dining expansion shifts them with the right-hand tree row.
function City.DressTrees(model,trunkName,crownName)
 local trees={}
 local isPark=model==world and trunkName=="ParkTree"
 for _,trunk in model:GetChildren() do if trunk.Name==trunkName and trunk:IsA("BasePart") and not trunk:GetAttribute("TreeVaried") then
  for _,crown in model:GetChildren() do
   if crown.Name==crownName and crown:IsA("BasePart") and (Vector2.new(crown.Position.X,crown.Position.Z)-Vector2.new(trunk.Position.X,trunk.Position.Z)).Magnitude<3 then table.insert(trees,{trunk,crown});break end
  end
 end end
 local function extra(name,size,pos,color,material,shape)
  local a=Instance.new("Part");a.Name=name;a.Size=size;a.Position=pos;a.Color=color;a.Material=material or Enum.Material.Grass
  a.Anchored=true;a.CanCollide=false;a.CanQuery=false;a.CanTouch=false;a.CastShadow=size.Magnitude>=2;a.Shape=shape or Enum.PartType.Ball;a:SetAttribute("TreeRowDecor",true);a.Parent=model;return a
 end
 -- Trees placed on a road or sidewalk (the park's front row sits on MainStreet, shop front rows on the sidewalk edge)
 -- step back off it, then clear of park benches, before bushes are added, so trunks and bushes never grow out of a walkway.
 local blockers={}
 for _,r in world:GetChildren() do if r:IsA("BasePart") then
  if r.Material==Enum.Material.Asphalt or r.Name:find("Sidewalk") or r.Name:find("Walkway") then table.insert(blockers,{r,TREE_WALK_CLEARANCE})
  elseif r.Name=="BenchSeat" then table.insert(blockers,{r,TREE_BENCH_CLEARANCE}) end
 end end
 local function covers(b,pos)
  local lp=b[1].CFrame:PointToObjectSpace(pos);local h=b[1].Size/2
  return math.abs(lp.X)<h.X+b[2] and math.abs(lp.Z)<h.Z+b[2]
 end
 local function blockerAt(pos) for _,b in blockers do if covers(b,pos) then return b end end end
 -- Nearest clear spot: step out through the edges of whatever covers the trunk (road -> sidewalk -> past a bench).
 local function clearSpot(origin)
  if not blockerAt(origin) then return origin end
  local best,frontier=nil,{origin}
  for _=1,3 do
   local nextFrontier={}
   for _,pos in frontier do for _,b in blockers do if covers(b,pos) then
    local cf,h,pad=b[1].CFrame,b[1].Size/2,b[2];local lp=cf:PointToObjectSpace(pos)
    for _,exit in {Vector3.new(h.X+pad,lp.Y,lp.Z),Vector3.new(-h.X-pad,lp.Y,lp.Z),Vector3.new(lp.X,lp.Y,h.Z+pad),Vector3.new(lp.X,lp.Y,-h.Z-pad)} do
     local p=cf:PointToWorldSpace(exit);p=Vector3.new(p.X,origin.Y,p.Z)
     if not blockerAt(p) then if not best or (p-origin).Magnitude<(best-origin).Magnitude then best=p end else table.insert(nextFrontier,p) end
    end
   end end end
   frontier=nextFrontier
  end
  return best or origin
 end
 local rows={}
 for _,tree in trees do
  local trunk=tree[1];local spot=clearSpot(trunk.Position)
  if spot~=trunk.Position then
   local key=math.floor(trunk.Position.Z+.5);rows[key]=rows[key] or {};table.insert(rows[key],{tree,spot})
  end
 end
 -- Trees moved from one row stay one straight row: start at the deepest step any of them needed and keep stepping
 -- the same way until the row is clear for every tree at its original X.
 for key,row in rows do
  local z;for _,m in row do if not z or math.abs(m[2].Z-key)>math.abs(z-key) then z=m[2].Z end end
  local dir=z>key and 1 or -1
  for _=0,12 do
   local ok=true;for _,m in row do local p=m[1][1].Position;if blockerAt(Vector3.new(p.X,p.Y,z)) then ok=false end end
   if ok then for _,m in row do local p=m[1][1].Position;m[2]=Vector3.new(p.X,p.Y,z) end break end
   z+=dir
  end
  for _,m in row do local trunk,crown=m[1][1],m[1][2];local push=m[2]-trunk.Position;trunk.Position+=push;crown.Position+=push end
 end
 local greens={Color3.fromRGB(46,110,72),Color3.fromRGB(64,132,70),Color3.fromRGB(36,94,66),Color3.fromRGB(88,142,62)}
 local info={}
 for i,tree in trees do
  local trunk,crown=tree[1],tree[2];trunk:SetAttribute("TreeVaried",true)
  local x,z=trunk.Position.X,trunk.Position.Z
  local kind=math.abs(math.floor(x*7+z*13+.5))%(isPark and 4 or 6)
  local scale=.8+(math.abs(math.floor(x*3+z*5+.5))%5)*.1
  local ground=trunk.Position.Y-trunk.Size.Y/2
  local height=trunk.Size.Y*scale*(kind==2 and 1.1 or 1)
  local thin=(kind==1 or kind==2) and .75 or 1
  trunk.Size=Vector3.new(trunk.Size.X*thin,height,trunk.Size.Z*thin);trunk.Position=Vector3.new(x,ground+height/2,z)
  local top=ground+height
  local width=math.min(crown.Size.X,crown.Size.Z)*scale*(kind==1 and .75 or 1)
  if isPark then width=math.clamp(width,6.4,8.8) end
  local green=greens[(i+kind)%#greens+1]
  crown.Shape=Enum.PartType.Ball
  if isPark then
   -- Low overlapping leaf masses and visible branches read as maintained city trees instead of giant spheres.
   crown.Size=Vector3.new(width*.82,width*.62,width*.76);crown.Position=Vector3.new(x-.35,top+width*.22,z+.2);crown.Color=green
   local branchStart=Vector3.new(x,top-height*.18,z)
   local lobes={{-.38,.12,-.2},{.34,.02,.24},{.08,.3,-.34}}
   for n,lobe in lobes do
    local offset=Vector3.new(lobe[1]*width,lobe[2]*width,lobe[3]*width)
    local centre=Vector3.new(x,top+width*.18,z)+offset
    extra("ParkLeafMass",Vector3.new(width*(n==3 and .48 or .58),width*(n==3 and .44 or .5),width*(n==3 and .5 or .56)),centre,green:Lerp(Color3.new(1,1,1),n*.025))
    local finish=centre-Vector3.new(0,width*.22,0);local length=(finish-branchStart).Magnitude
    local branch=extra("TreeBranch",Vector3.new(length,.38,.38),(branchStart+finish)/2,Color3.fromRGB(86,58,40),Enum.Material.Wood,Enum.PartType.Cylinder)
    branch.CFrame=CFrame.lookAt((branchStart+finish)/2,finish)*CFrame.Angles(0,math.pi/2,0)
   end
  elseif kind==2 then -- pine: three stacked, shrinking balls
   crown.Size=Vector3.one*width;crown.Position=Vector3.new(x,top+width*.15,z);crown.Color=Color3.fromRGB(30,84,60)
   extra("TreeExtra",Vector3.one*width*.72,Vector3.new(x,top+width*.65,z),Color3.fromRGB(34,92,64))
   extra("TreeExtra",Vector3.one*width*.45,Vector3.new(x,top+width*1.05,z),Color3.fromRGB(40,100,68))
  elseif kind==3 then -- cluster: a main crown with two side puffs
   crown.Size=Vector3.one*width*.85;crown.Position=Vector3.new(x,top+width*.3,z);crown.Color=green
   for _,side in {-1,1} do extra("TreeExtra",Vector3.one*width*.6,Vector3.new(x+side*width*.42,top+width*.05,z+side*width*.2),green:Lerp(Color3.new(1,1,1),.08)) end
  else
   -- A slightly flattened crown with three overlapping clumps (shaded sides, lit top) instead of one round ball.
   local base=kind==4 and Color3.fromRGB(240,150,195) or kind==5 and Color3.fromRGB(222,132,58) or green
   crown.Size=Vector3.new(width*.9,width*.78,width*.9);crown.Position=Vector3.new(x,top+width*.28,z);crown.Color=base
   local turn=(i%4)*math.pi/2
   for _,l in {{-.36,0,.16,.62,base:Lerp(Color3.new(),.14)},{.34,.06,-.18,.58,base:Lerp(Color3.new(),.07)},{.04,.38,.06,.5,base:Lerp(Color3.new(1,1,1),.12)}} do
    local ox,oz=l[1]*math.cos(turn)-l[3]*math.sin(turn),l[1]*math.sin(turn)+l[3]*math.cos(turn)
    extra("TreeLobe",Vector3.one*width*l[4],Vector3.new(x+ox*width,top+width*(.28+l[2]),z+oz*width),l[5])
   end
  end
  for _,part in {trunk,crown} do if part:GetAttribute("DiningTreeBaseCFrame") then part:SetAttribute("DiningTreeBaseCFrame",part.CFrame) end end
  if i%2==0 then
   for b,offset in {Vector3.new(2.3,0,1.2),Vector3.new(-1.8,0,-1.6)} do
    local size=2.2+((i+b)%3)*.4
    local bush=extra("TreeBush",Vector3.one*size,Vector3.new(x,ground+size*.4,z)+offset,greens[(i+b)%#greens+1])
    if (i+b)%2==0 then for f=0,2 do extra("BushFlower",Vector3.one*.35,bush.Position+Vector3.new(math.cos(f*2.1)*size*.32,size*.38,math.sin(f*2.1)*size*.32),f%2==0 and Color3.fromRGB(255,120,170) or Color3.fromRGB(255,224,96),Enum.Material.SmoothPlastic) end end
   end
  end
  info[trunk]={X=x,Z=z,Height=height,Ground=ground}
 end
 -- Fairy lights between neighbouring trees that share a row (same X or same Z).
 local bulbColors=isPark and {Color3.fromRGB(255,224,160),Color3.fromRGB(255,196,118)} or {Color3.fromRGB(255,214,120),Color3.fromRGB(255,130,190),Color3.fromRGB(120,220,255),Color3.fromRGB(255,170,90)}
 local list={};for trunk,v in info do table.insert(list,v) end
 for _,a in list do for _,b in list do
  local sameRow=(math.abs(a.X-b.X)<.5 and b.Z>a.Z) or (math.abs(a.Z-b.Z)<.5 and b.X>a.X)
  local gap=Vector2.new(b.X-a.X,b.Z-a.Z).Magnitude
  if sameRow and gap<=16 then
   local closer=true;for _,c in list do
    local between=(math.abs(c.X-a.X)<.5 and math.abs(c.X-b.X)<.5 and c.Z>a.Z and c.Z<b.Z) or (math.abs(c.Z-a.Z)<.5 and math.abs(c.Z-b.Z)<.5 and c.X>a.X and c.X<b.X)
    if between then closer=false end
   end
   if closer then
    local y=math.min(a.Ground+a.Height*.6,b.Ground+b.Height*.6)
    for k=1,7 do
     local t=k/8
     local pos=Vector3.new(a.X+(b.X-a.X)*t,y-math.sin(t*math.pi)*1.4,a.Z+(b.Z-a.Z)*t)
     extra("FairyLight",Vector3.one*.4,pos,bulbColors[(k+math.floor(a.X+a.Z))%#bulbColors+1],Enum.Material.Neon)
    end
   end
  end
 end end
end
-- Midnight Mall interior: real window openings in the front wall plus grocery aisles, drink fridges,
-- checkout details and hanging section signs. The supply counter/shelves and their prompts are untouched.
local function dressMall(mall)
 local floor=mall:FindFirstChild("Floor");if not floor then return end
 -- Three wide ceiling lights used to overlap at full brightness and bleach packaging.
 for _,fixture in mall:GetChildren() do if fixture.Name=="MallLight" then
  local light=fixture:FindFirstChildOfClass("PointLight")
  if light then light.Brightness=.65;light.Range=29;light.Color=Color3.fromRGB(255,235,213) end
 end end
 local old=mall:FindFirstChild("MallInterior");if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="MallInterior";folder.Parent=mall
 local base=floor.Position.Y+floor.Size.Y/2
 local function p(name,size,cf,color,material,shape,solid)
  local a=Instance.new("Part");a.Name=name;a.Size=size;a.CFrame=cf;a.Color=color;a.Material=material or Enum.Material.SmoothPlastic
  a.Anchored=true;a.CanCollide=solid==true;a.CanQuery=false;a.CanTouch=false;a.CastShadow=size.Magnitude>=2;if shape then a.Shape=shape end;a.Parent=folder;return a
 end
 local function at(x,y,z) return CFrame.new(x,base+y,z) end
 local function sign(name,text,cf,width,color)
  local board=p(name,Vector3.new(width,1.6,.2),cf,Color3.fromRGB(20,26,32))
  for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do
   local gui=Instance.new("SurfaceGui");gui.Face=face;gui.CanvasSize=Vector2.new(width*60,96);gui.LightInfluence=0;gui.Parent=board
   local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=text;t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.TextColor3=color;t.Parent=gui
  end
  for _,x in {-width/2+.6,width/2-.6} do p("SignWire",Vector3.new(.05,3,.05),cf*CFrame.new(x,2.3,0),Color3.fromRGB(30,30,34)) end
  return board
 end
 -- Front wall: replace each solid segment with pieces framing its display window so the glass is see-through.
 local windows={};for _,w in mall:GetChildren() do if w.Name=="DisplayWindow" and w:IsA("BasePart") then table.insert(windows,w) end end
 for _,wall in mall:GetChildren() do if wall.Name=="FrontWall" and wall:IsA("BasePart") then
  local glass;for _,w in windows do if math.abs(w.Position.X-wall.Position.X)<wall.Size.X/2 then glass=w end end
  if glass then
   wall.Transparency=1;wall.CanCollide=false;wall.CanQuery=false
   local wl,wr=wall.Position.X-wall.Size.X/2,wall.Position.X+wall.Size.X/2
   local wb,wt=wall.Position.Y-wall.Size.Y/2,wall.Position.Y+wall.Size.Y/2
   local gl,gr=glass.Position.X-glass.Size.X/2,glass.Position.X+glass.Size.X/2
   local gb,gt=glass.Position.Y-glass.Size.Y/2,glass.Position.Y+glass.Size.Y/2
   local z=wall.Position.Z
   local function piece(x0,x1,y0,y1) if x1-x0>.01 and y1-y0>.01 then p("FrontWallPiece",Vector3.new(x1-x0,y1-y0,wall.Size.Z),CFrame.new((x0+x1)/2,(y0+y1)/2,z),wall.Color,wall.Material,nil,true) end end
   piece(wl,wr,wb,gb);piece(wl,wr,gt,wt);piece(wl,gl,gb,gt);piece(gr,wr,gb,gt)
   glass.Transparency=.75;glass.Color=Color3.fromRGB(170,215,225);glass.Position=Vector3.new(glass.Position.X,glass.Position.Y,z)
   p("WindowFrame",Vector3.new(glass.Size.X+.4,.3,.7),CFrame.new(glass.Position.X,gb,z),Color3.fromRGB(40,44,50),Enum.Material.Metal)
   p("WindowFrame",Vector3.new(glass.Size.X+.4,.3,.7),CFrame.new(glass.Position.X,gt,z),Color3.fromRGB(40,44,50),Enum.Material.Metal)
  end
 end end
 -- Warm interior lighting so the store reads from the street.
 for _,x in {420,445,470} do
  local lamp=p("MallGlow",Vector3.new(.2,.2,.2),at(x,14,-95),Color3.new(1,1,1));lamp.Transparency=1
  local l=Instance.new("PointLight");l.Color=Color3.fromRGB(255,232,196);l.Brightness=.25;l.Range=22;l.Parent=lamp
 end
 -- Wall dressing: teal wainscot on the back/side walls, an accent strip and a promo banner on the back wall.
 local teal,stripe=Color3.fromRGB(64,128,124),Color3.fromRGB(255,199,101)
 local back=mall:FindFirstChild("BackWall")
 if back then
  local z=back.Position.Z+back.Size.Z/2+.06
  p("Wainscot",Vector3.new(back.Size.X-2,3,.1),CFrame.new(back.Position.X,base+1.5,z),teal)
  p("WallStripe",Vector3.new(back.Size.X-2,.3,.12),CFrame.new(back.Position.X,base+3.15,z),stripe,Enum.Material.Neon)
  local banner=p("PromoBanner",Vector3.new(30,5,.15),CFrame.new(back.Position.X,base+11,z+.05),Color3.fromRGB(150,52,58),Enum.Material.Fabric)
  local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.CanvasSize=Vector2.new(900,150);gui.LightInfluence=0;gui.Parent=banner
  local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text="FRESH INGREDIENTS 24/7";t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.TextColor3=Color3.fromRGB(255,236,200);t.Parent=gui
 end
 for _,name in {"LeftWall","RightWall"} do local w=mall:FindFirstChild(name);if w then
  local x=w.Position.X+(name=="LeftWall" and 1 or -1)*(w.Size.X/2+.06)
  p("Wainscot",Vector3.new(.1,3,w.Size.Z-2),CFrame.new(x,base+1.5,w.Position.Z),teal)
  p("WallStripe",Vector3.new(.12,.3,w.Size.Z-2),CFrame.new(x,base+3.15,w.Position.Z),stripe,Enum.Material.Neon)
 end end
 -- Entrance runner and potted plants.
 p("EntranceMat",Vector3.new(8,.06,12),at(445,.03,-84),Color3.fromRGB(150,52,58),Enum.Material.Fabric)
 for _,x in {437,453} do
  p("Planter",Vector3.new(1.8,1.6,1.8),at(x,.8,-80),Color3.fromRGB(210,206,196),Enum.Material.Concrete,nil,true)
  p("Plant",Vector3.new(2.4,3.2,2.4),at(x,2.8,-80),Color3.fromRGB(70,140,82),Enum.Material.Grass,Enum.PartType.Ball)
 end
 -- Left wing: grocery aisles of colourful products, visible through the left window.
 local productColors={{235,80,70},{250,190,60},{80,170,230},{120,200,100},{240,140,190},{250,250,240},{160,110,220},{240,120,50}}
 local function shelf(x,z,seed)
  local frame=Color3.fromRGB(100,124,128)
  p("ShelfBack",Vector3.new(10,6,.3),at(x,3,z),frame,Enum.Material.Metal,nil,true)
  for _,dx in {-5,5} do p("ShelfSide",Vector3.new(.3,6,3),at(x+dx,3,z),frame,Enum.Material.Metal,nil,true) end
  for level=0,2 do
   local y=.6+level*1.9
   p("ShelfBoard",Vector3.new(10,.2,3),at(x,y,z),frame,Enum.Material.Metal,nil,true)
   for side=-1,1,2 do for i=0,6 do
    local c=productColors[(seed+level*3+i+side)%#productColors+1]
    local h=.7+((seed+i+level)%3)*.2
    local cf=at(x-4.2+i*1.4,y+.1+h/2,z+side*.9)
    local tint=Color3.fromRGB(c[1],c[2],c[3])
    if (i+seed)%3==0 then
     p("PantryCan",Vector3.new(h,.72,.72),cf*CFrame.Angles(0,0,math.pi/2),tint,nil,Enum.PartType.Cylinder)
     p("CanLid",Vector3.new(.06,.73,.73),cf*CFrame.new(0,h/2,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(150,161,164),Enum.Material.Metal,Enum.PartType.Cylinder)
    else
     p("Product",Vector3.new(.9,h,.8),cf,tint)
    end
    -- High-contrast package band reads at phone resolution without hundreds of text GUIs.
    p("PackageLabel",Vector3.new(.5,h*.32,.025),cf*CFrame.new(0,0,side*.415),Color3.fromRGB(238,224,189))
   end end
  end
  return p("ShelfTop",Vector3.new(10.2,.3,3.2),at(x,6.1,z),Color3.fromRGB(240,90,80),nil,nil,true)
 end
 shelf(417,-86,1);shelf(417,-97,4);shelf(417,-112,6)
 sign("AisleSign","GROCERY",at(417,11,-92),8,Color3.fromRGB(255,214,92))
 -- Right wing: glowing drink fridges along the right wall and a snack island.
 local wallX=485-.5
 for i=0,4 do
  local z=-84-i*3.4
  -- Open-fronted cabinet (back, base, top, divider) so the bottles show through the glass door.
  local white=Color3.fromRGB(220,224,230)
  p("FridgeBack",Vector3.new(.3,7.5,3.2),at(wallX-.15,3.75,z),white,Enum.Material.Metal,nil,true)
  p("FridgeBase",Vector3.new(2.4,.8,3.2),at(wallX-1.2,.4,z),white,Enum.Material.Metal,nil,true)
  p("FridgeTop",Vector3.new(2.4,.8,3.2),at(wallX-1.2,7.1,z),white,Enum.Material.Metal,nil,true)
  p("FridgeDivider",Vector3.new(2.4,7.5,.15),at(wallX-1.2,3.75,z+1.6),white,Enum.Material.Metal,nil,true)
  if i==4 then p("FridgeDivider",Vector3.new(2.4,7.5,.15),at(wallX-1.2,3.75,z-1.6),white,Enum.Material.Metal,nil,true) end
  for level=0,3 do p("FridgeShelf",Vector3.new(2.1,.08,3),at(wallX-1.2,.82+level*1.5,z),Color3.fromRGB(190,196,204),Enum.Material.Metal) end
  local door=p("FridgeDoor",Vector3.new(.15,5.6,3),at(wallX-2.48,3.75,z),Color3.fromRGB(170,225,255),Enum.Material.Glass,nil,true);door.Transparency=.7
  p("FridgeLight",Vector3.new(.1,6.2,.15),at(wallX-2.3,3.75,z-1.35),Color3.fromRGB(200,240,255),Enum.Material.Neon)
  for level=0,3 do for j=-1,1 do
   local c=productColors[(i+level+j+2)%#productColors+1]
   local cf=at(wallX-1.6,1.3+level*1.5,z+j*.8)
   p("Bottle",Vector3.new(.9,.4,.4),cf*CFrame.Angles(0,0,math.rad(90)),Color3.fromRGB(c[1],c[2],c[3]),Enum.Material.Glass,Enum.PartType.Cylinder)
   p("BottleCap",Vector3.new(.14,.25,.25),cf*CFrame.new(0,.5,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(53,76,82),nil,Enum.PartType.Cylinder)
  end end
 end
 sign("AisleSign","COLD DRINKS",at(478,11,-92),9,Color3.fromRGB(120,220,255))
 local island=p("SnackIsland",Vector3.new(6,2.4,4),at(468,1.2,-100),Color3.fromRGB(176,128,76),Enum.Material.Wood,nil,true)
 for i=0,5 do local c=productColors[i%#productColors+1];p("SnackBag",Vector3.new(.9,1.1,.5),island.CFrame*CFrame.new(-2.3+i*.92,1.75,0)*CFrame.Angles(math.rad(-15),0,0),Color3.fromRGB(c[1],c[2],c[3]),Enum.Material.Foil) end
 -- Dress the three existing central supply displays; leave their interaction paths clear.
 local displays={}
 for _,item in mall:GetChildren() do if item.Name=="SupplyShelf" and item:IsA("BasePart") then table.insert(displays,item) end end
 table.sort(displays,function(a,b)return a.Position.X<b.Position.X end)
 for index,display in displays do
  local top=display.Position.Y+display.Size.Y/2
  local cf=CFrame.new(display.Position.X,top,display.Position.Z)
  display.Color=Color3.fromRGB(62,95,97);display.Material=Enum.Material.SmoothPlastic
  p("DisplayTop",Vector3.new(display.Size.X+.12,.12,display.Size.Z+.12),cf,Color3.fromRGB(133,92,57),Enum.Material.Wood)
  for tray=1,2 do
   local trayCF=cf*CFrame.new((tray==1 and -1 or 1)*2.1,.15,0)
   p("ProduceTray",Vector3.new(3.7,.22,3.1),trayCF,Color3.fromRGB(80,55,37),Enum.Material.Wood)
   for _,z in {-1.5,1.5} do p("CrateLip",Vector3.new(3.7,.4,.13),trayCF*CFrame.new(0,.24,z),Color3.fromRGB(168,119,68),Enum.Material.Wood) end
   for n=1,6 do
    local x=((n-1)%3-1)*1.05;local z=(math.floor((n-1)/3)-.5)*1.25
    local itemCF=trayCF*CFrame.new(x,.6,z)
    if index==1 then
     p("FlourBag",Vector3.new(.85,.95,.85),itemCF,Color3.fromRGB(211,185,139),Enum.Material.Fabric)
     p("BagLabel",Vector3.new(.55,.35,.03),itemCF*CFrame.new(0,0,.44),Color3.fromRGB(72,113,109))
    elseif index==2 then
     local tint=tray==1 and Color3.fromRGB(197,69,45) or Color3.fromRGB(104,152,61)
     p("FreshProduce",Vector3.new(.85,.8,.85),itemCF,tint,nil,Enum.PartType.Ball)
     p("ProduceLeaf",Vector3.new(.35,.08,.25),itemCF*CFrame.new(0,.43,0),Color3.fromRGB(40,93,46))
    else
     p("TeaTin",Vector3.new(.95,.78,.78),itemCF*CFrame.Angles(0,0,math.pi/2),tray==1 and Color3.fromRGB(183,104,43) or Color3.fromRGB(57,118,111),nil,Enum.PartType.Cylinder)
     p("TeaTinLid",Vector3.new(.08,.82,.82),itemCF*CFrame.new(0,.51,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(199,172,106),nil,Enum.PartType.Cylinder)
    end
   end
  end
  local board=p("DisplayLabel",Vector3.new(5,.85,.08),cf*CFrame.new(0,-.65,display.Size.Z/2+.08),Color3.fromRGB(24,54,58))
  local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.CanvasSize=Vector2.new(500,85);gui.LightInfluence=0;gui.Parent=board
  local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBold;label.TextScaled=true
  label.Text=({"PANTRY STAPLES","FRESH PRODUCE","TEA & DRINKS"})[index] or "INGREDIENTS";label.TextColor3=Color3.fromRGB(241,221,176);label.Parent=gui
 end
 -- Checkout details on the existing supply counter, plus carts and baskets by the entrance.
 local counter=mall:FindFirstChild("SuppliesCheckout")
 if counter then
  local top=counter.Position.Y+counter.Size.Y/2
  p("Register",Vector3.new(1.4,.7,1.1),CFrame.new(counter.Position.X+5.2,top+.35,counter.Position.Z),Color3.fromRGB(40,44,52),Enum.Material.Metal)
  p("RegisterScreen",Vector3.new(1.2,.8,.1),CFrame.new(counter.Position.X+5.2,top+1.05,counter.Position.Z+.2)*CFrame.Angles(math.rad(-15),0,0),Color3.fromRGB(110,231,193),Enum.Material.Neon)
  p("Scanner",Vector3.new(1,.1,.8),CFrame.new(counter.Position.X+2.2,top+.05,counter.Position.Z),Color3.fromRGB(240,90,80),Enum.Material.Neon)
  for i=0,3 do p("BasketStack",Vector3.new(1.6,.35,1.1),CFrame.new(counter.Position.X-7.5,base+.2+i*.32,counter.Position.Z+1),Color3.fromRGB(230,70,70)) end
 end
 for i,x in {430,433} do
  local cf=at(x,0,-81)*CFrame.Angles(0,math.rad(20),0)
  p("CartBasket",Vector3.new(2,1.4,3),cf*CFrame.new(0,2,0),Color3.fromRGB(200,206,214),Enum.Material.DiamondPlate,nil,true)
  p("CartHandle",Vector3.new(2,.15,.15),cf*CFrame.new(0,3,1.7),Color3.fromRGB(240,90,80))
  for _,w in {{-.8,-1.2},{.8,-1.2},{-.8,1.2},{.8,1.2}} do p("CartWheel",Vector3.new(.2,.5,.5),cf*CFrame.new(w[1],.25,w[2]),Color3.fromRGB(30,30,34),nil,Enum.PartType.Cylinder) end
  p("CartFrame",Vector3.new(1.8,.15,2.8),cf*CFrame.new(0,.6,0),Color3.fromRGB(160,166,174),Enum.Material.Metal)
 end
 -- Exterior landmark: the bus loop road runs 1.5 studs in front of the wall, so everything sits flat on the facade,
 -- above the wall or on the roof. The scene MallSign only had its text on the inside face.
 local mallSign=mall:FindFirstChild("MallSign")
 if mallSign and not mallSign:FindFirstChild("StreetFace") then
  local gui=mallSign:FindFirstChildOfClass("SurfaceGui")
  if gui then local street=gui:Clone();street.Name="StreetFace";street.Face=Enum.NormalId.Back;street.LightInfluence=0;street.Parent=mallSign end
 end
 local indigo,magenta,teal,amber=Color3.fromRGB(58,44,92),Color3.fromRGB(240,80,170),Color3.fromRGB(70,220,210),Color3.fromRGB(255,190,70)
 local front=-77.25
 local function text(part,value,color,canvas)
  local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Back;gui.CanvasSize=canvas;gui.LightInfluence=0;gui.Parent=part
  local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=value;t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.TextColor3=color;t.Parent=gui
 end
 -- Indigo parapet up to the roof edge behind the sign, matching side cladding, and neon roof edges.
 p("FrontParapet",Vector3.new(82,6.2,.4),CFrame.new(445,18.3,-77.6),indigo,Enum.Material.Concrete)
 for _,side in {-1,1} do
  p("SideCladding",Vector3.new(.3,6.2,46),CFrame.new(445+side*41.1,18.3,-100),indigo,Enum.Material.Concrete)
  p("RoofEdgeGlow",Vector3.new(.3,.3,46),CFrame.new(445+side*41.2,22.5,-100),teal,Enum.Material.Neon)
  p("CladdingStripe",Vector3.new(.32,.3,46),CFrame.new(445+side*41.1,15.6,-100),magenta,Enum.Material.Neon)
 end
 p("RoofEdgeGlow",Vector3.new(82.4,.3,.3),CFrame.new(445,22.5,-76.4),magenta,Enum.Material.Neon)
 p("SignTrim",Vector3.new(70.4,.25,.25),CFrame.new(445,20.15,-76.95),teal,Enum.Material.Neon)
 p("SignTrim",Vector3.new(70.4,.25,.25),CFrame.new(445,15.85,-76.95),magenta,Enum.Material.Neon)
 -- Lit entrance portal around the doorway gap.
 for _,x in {438.4,451.6} do
  p("EntrancePillar",Vector3.new(1.2,14,1),CFrame.new(x,8.4,-76.9),indigo,Enum.Material.Concrete,nil,true)
  p("PillarGlow",Vector3.new(.3,11.3,.1),CFrame.new(x,7.35,-76.35),teal,Enum.Material.Neon)
 end
 local header=p("EntranceHeader",Vector3.new(14.4,2.2,1),CFrame.new(445,14.3,-76.9),Color3.fromRGB(26,22,44))
 text(header,"ENTRANCE • OPEN 24H",amber,Vector2.new(720,110))
 local glow=p("EntranceGlow",Vector3.new(12,.2,.8),CFrame.new(445,13.1,-76.9),Color3.fromRGB(255,214,150),Enum.Material.Neon)
 local l=Instance.new("PointLight");l.Color=Color3.fromRGB(255,214,150);l.Brightness=1.4;l.Range=14;l.Parent=glow
 -- Vertical shop banners beside the display windows.
 for i,b in {{407.2,magenta,"SALE"},{436.6,teal,"FRESH"},{453.6,amber,"SNACK"},{482.8,Color3.fromRGB(130,110,240),"24H"}} do
  p("BannerRod",Vector3.new(3.6,.2,.2),CFrame.new(b[1],13.3,-77),Color3.fromRGB(40,40,46),Enum.Material.Metal)
  local banner=p("Banner",Vector3.new(3,8,.12),CFrame.new(b[1],9.1,-77.05),b[2]:Lerp(Color3.new(),.55),Enum.Material.Neon)
  text(banner,table.concat(string.split(b[3],""),"\n"),Color3.fromRGB(255,248,235),Vector2.new(120,320))
 end
 -- Glass atrium tower over the entrance with the crescent-moon "Midnight" logo.
 local roofTop=22.4
 local atrium=p("AtriumTower",Vector3.new(16,14,8),CFrame.new(445,roofTop+7,-81.5),Color3.fromRGB(90,70,160),Enum.Material.Glass)
 atrium.Transparency=.25
 local inside=Instance.new("PointLight");inside.Color=Color3.fromRGB(200,170,255);inside.Brightness=1.2;inside.Range=16;inside.Parent=atrium
 local panel=p("AtriumFace",Vector3.new(16,14,.2),CFrame.new(445,roofTop+7,-77.4),Color3.fromRGB(34,28,66))
 for _,x in {437,453} do for _,z in {-77.4,-85.5} do p("AtriumEdge",Vector3.new(.4,14,.4),CFrame.new(x,roofTop+7,z),teal,Enum.Material.Neon) end end
 p("AtriumCap",Vector3.new(17,.6,9),CFrame.new(445,roofTop+14.3,-81.5),indigo,Enum.Material.Metal)
 p("AtriumCapGlow",Vector3.new(17.2,.25,.25),CFrame.new(445,roofTop+14,-76.95),magenta,Enum.Material.Neon)
 local face=CFrame.Angles(0,math.rad(90),0)
 local moon=p("MoonLogo",Vector3.new(.3,9,9),CFrame.new(445,roofTop+7.4,-77.15)*face,Color3.fromRGB(255,214,110),Enum.Material.Neon,Enum.PartType.Cylinder)
 p("MoonShadow",Vector3.new(.3,8,8),CFrame.new(447.3,roofTop+8.3,-76.95)*face,panel.Color,nil,Enum.PartType.Cylinder)
 local ml=Instance.new("PointLight");ml.Color=Color3.fromRGB(255,214,140);ml.Brightness=1.2;ml.Range=16;ml.Parent=moon
 for _,s in {{450.4,roofTop+11.5,.7},{451.4,roofTop+4,.5},{439.3,roofTop+12,.45}} do
  p("LogoStar",Vector3.one*s[3],CFrame.new(s[1],s[2],-77.1),Color3.fromRGB(255,240,200),Enum.Material.Neon,Enum.PartType.Ball)
 end
end
-- Fountain plaza. The scene's small park fountain sat in MainStreet's westbound lane in front of the mall; it moves
-- into the open lawn behind the park's tree rows and becomes a lit, three-tier marble fountain: the scene Fountain
-- part is reused as the basin floor (Size.Z still drives the citizens' clearance) and Water as the pool surface.
-- Paved plaza, curbed paths east and west, lantern posts, benches facing the water and a flower ring.
local PLAZA=Vector3.new(445,0,22)
local function dressPark()
 local park,fountain,water=world:FindFirstChild("Park"),world:FindFirstChild("Fountain"),world:FindFirstChild("Water")
 if not (park and fountain and water) or fountain:GetAttribute("PlazaBuilt") then return end
 local old=world:FindFirstChild("FountainPlaza");if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="FountainPlaza";folder.Parent=world
 -- Keep the existing street edge, but extend the lawn to the town's north/east limits so the plaza sits inside
 -- a real neighbourhood park rather than filling a 75x75 square.
 local frontEdge=park.Position.Z-park.Size.Z/2
 local rearEdge=89
 park.Size=Vector3.new(128,park.Size.Y,rearEdge-frontEdge)
 park.Position=Vector3.new(PLAZA.X,park.Position.Y,(frontEdge+rearEdge)/2)
 local g=park.Position.Y+park.Size.Y/2
 local up=CFrame.Angles(0,0,math.pi/2) -- cylinders stand on their X axis
 local function at(x,y,z) return CFrame.new(PLAZA.X+x,g+y,PLAZA.Z+z) end
 local function p(name,size,cf,color,material,shape,solid)
  local a=Instance.new("Part");a.Name=name;a.Size=size;a.CFrame=cf;a.Color=color;a.Material=material or Enum.Material.SmoothPlastic
  a.Anchored=true;a.CanCollide=solid==true;a.CanQuery=solid==true;a.CanTouch=false;a.CastShadow=size.Magnitude>=2;if shape then a.Shape=shape end;a.Parent=folder;return a
 end
 local function collider(size,cf,shape)
  local a=p("ParkObstacleCollider",size,cf,Color3.new(),Enum.Material.SmoothPlastic,shape,true)
  a.Transparency=1;a.CastShadow=false;return a
 end
 local function disc(name,d,h,y,color,material,solid) return p(name,Vector3.new(h,d,d),at(0,y,0)*up,color,material,Enum.PartType.Cylinder,solid) end
 local function glow(part,color,brightness,range) local l=Instance.new("PointLight");l.Color=color;l.Brightness=brightness;l.Range=range;l.Parent=part;return l end
 local marble,cream,gold=Color3.fromRGB(214,206,190),Color3.fromRGB(236,230,218),Color3.fromRGB(212,175,90)
 local pool,spray=Color3.fromRGB(26,100,140),Color3.fromRGB(190,235,250)
 local DROP="rbxasset://textures/particles/smoke_main.dds" -- soft blob reads as spray; sparkles were near invisible
 local function jet(cf,speed,lifetime,rate,size,spread)
  local a=Instance.new("Attachment");a.CFrame=cf;a.Parent=folder.FountainCore
  local e=Instance.new("ParticleEmitter");e.Texture=DROP;e.EmissionDirection=Enum.NormalId.Top;e.Speed=NumberRange.new(speed*.92,speed)
  e.Acceleration=Vector3.new(0,-30,0);e.Lifetime=NumberRange.new(lifetime);e.Rate=rate;e.SpreadAngle=Vector2.new(spread or 3,spread or 3)
  e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*1.8),NumberSequenceKeypoint.new(1,size)});e.Squash=NumberSequence.new(1.4)
  e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.15),NumberSequenceKeypoint.new(.8,.35),NumberSequenceKeypoint.new(1,1)})
  e.Color=ColorSequence.new(spray);e.LightEmission=1;e.Parent=a;return e
 end
 -- Translucent glowing water shapes so the streams read from any angle, with the particles adding sparkle on top.
 local function stream(a,b,width)
  local s=p("WaterStream",Vector3.new((b-a).Magnitude+width*.5,width,width),CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),spray,Enum.Material.Neon,Enum.PartType.Cylinder)
  s.Transparency=.5;s.CastShadow=false;return s
 end
 local function arc(a,b,height,segments,width)
  local last=a
  for k=1,segments do
   local t=k/segments;local point=a:Lerp(b,t)+Vector3.new(0,4*height*t*(1-t),0)
   stream(last,point,width);last=point
  end
 end
 local function curtain(r,top,bottom,count)
  for k=1,count do
   local a=k/count*math.pi*2
   local c=p("WaterCurtain",Vector3.new(.04,top-bottom,2*math.pi*r/count+.05),at(math.cos(a)*r,(top+bottom)/2,math.sin(a)*r)*CFrame.Angles(0,-a,0),Color3.fromRGB(150,215,240),Enum.Material.Neon)
   c.Transparency=.82;c.CastShadow=false
  end
 end
 local core=p("FountainCore",Vector3.one*.2,at(0,0,0),pool);core.Transparency=1 -- unrotated anchor for water attachments
 -- Basin: dark tiled floor, marble wall ring and capstones, glassy pool lit from below, a few coins on the bottom.
 fountain.Size=Vector3.new(.4,16,16);fountain.CFrame=at(0,.2,0)*up;fountain.Color=Color3.fromRGB(26,56,84);fountain.Material=Enum.Material.Slate
 fountain:SetAttribute("PlazaBuilt",true)
 water.Size=Vector3.new(.25,14.8,14.8);water.CFrame=at(0,1.15,0)*up;water.Color=pool;water.Material=Enum.Material.Glass;water.Transparency=.2
 water.CanCollide=false;water.Reflectance=.25
 disc("PlazaBorder",23.2,.1,.05,Color3.fromRGB(58,58,66),Enum.Material.Slate)
 disc("PlazaPaving",22,.14,.07,Color3.fromRGB(104,100,104),Enum.Material.Cobblestone)
 disc("PlazaInlay",18.4,.16,.08,Color3.fromRGB(150,138,118),Enum.Material.Cobblestone)
 local SEG=28
 for i=1,SEG do
  local a=i/SEG*math.pi*2;local rot=CFrame.Angles(0,-a,0)
  p("BasinWall",Vector3.new(.8,1.6,2*math.pi*7.6/SEG+.12),at(math.cos(a)*7.6,.8,math.sin(a)*7.6)*rot,marble,Enum.Material.Marble,nil,true)
  p("BasinCap",Vector3.new(1.3,.28,2*math.pi*7.7/SEG+.16),at(math.cos(a)*7.7,1.74,math.sin(a)*7.7)*rot,cream,Enum.Material.Marble)
 end
 -- Roblox avatars collide mainly above knee height, so the decorative 1.6-stud basin wall alone can be stepped over.
 collider(Vector3.new(5.2,15.2,15.2),at(0,2.6,0)*up,Enum.PartType.Cylinder)
 for i=1,12 do
  local a=i/12*math.pi*2
  p("PoolLight",Vector3.one*.5,at(math.cos(a)*6.6,.6,math.sin(a)*6.6),Color3.fromRGB(90,200,240),Enum.Material.Neon,Enum.PartType.Ball)
 end
 for i=1,10 do
  local a=i*2.4;local r=2.8+(i*1.7)%3.4
  p("Coin",Vector3.new(.05,.35,.35),at(math.cos(a)*r,.43,math.sin(a)*r)*up,gold,Enum.Material.Neon,Enum.PartType.Cylinder)
 end
 -- Three-tier centrepiece: plinth, two bowls spilling over and a gilded crown jet.
 local plinth=disc("Plinth",4.4,1.8,1.3,marble,Enum.Material.Marble,true)
 glow(plinth,Color3.fromRGB(110,220,255),1,16)
 disc("PlinthBand",4.55,.15,1.9,gold,Enum.Material.Metal)
 disc("PlinthCap",4.7,.25,2.2,cream,Enum.Material.Marble)
 disc("Column",1.6,2.6,3.5,cream,Enum.Material.Marble)
 disc("ColumnRing",2,.25,4.1,gold,Enum.Material.Metal)
 disc("BowlBase",5,.5,4.5,marble,Enum.Material.Marble)
 disc("LowerBowl",8,.5,4.95,marble,Enum.Material.Marble)
 disc("LowerBowlLip",8.4,.22,5.25,cream,Enum.Material.Marble)
 local bowlWater=disc("BowlWater",7.5,.1,5.42,pool,Enum.Material.Glass);bowlWater.Transparency=.25
 disc("UpperColumn",1.1,2.4,6.5,cream,Enum.Material.Marble)
 disc("UpperBowlBase",3,.4,7.5,marble,Enum.Material.Marble)
 disc("UpperBowl",4.6,.4,7.85,marble,Enum.Material.Marble)
 disc("UpperBowlLip",4.9,.18,8.1,gold,Enum.Material.Metal)
 local upperWater=disc("BowlWater",4.2,.1,8.24,pool,Enum.Material.Glass);upperWater.Transparency=.25
 disc("CrownColumn",.7,1.4,8.8,cream,Enum.Material.Marble)
 disc("CrownBowl",1.8,.3,9.6,gold,Enum.Material.Metal)
 local finial=p("CrownFinial",Vector3.one*.9,at(0,10.2,0),Color3.fromRGB(255,214,140),Enum.Material.Neon,Enum.PartType.Ball)
 glow(finial,Color3.fromRGB(255,214,150),1.3,16)
 -- Water: crown jet, curtains over both bowl lips, eight arcing jets from the rim and mist over the pool.
 jet(CFrame.new(0,10.6,0),15,1.15,55,.28,6)
 stream(at(0,10.5,0).Position,at(0,13.4,0).Position,.28)
 for k=1,6 do
  local a=k/6*math.pi*2
  arc(at(0,13.3,0).Position,at(math.cos(a)*1.9,8.3,math.sin(a)*1.9).Position,.8,5,.12)
 end
 curtain(2.42,8.2,5.45,16)
 curtain(4.22,5.4,1.3,24)
 for i=1,8 do
  local a=i/8*math.pi*2
  jet(CFrame.new(math.cos(a)*2.45,8.15,math.sin(a)*2.45)*CFrame.Angles(math.pi,0,0),.6,.45,16,.2)
 end
 for i=1,14 do
  local a=i/14*math.pi*2
  jet(CFrame.new(math.cos(a)*4.2,5.3,math.sin(a)*4.2)*CFrame.Angles(math.pi,0,0),.6,.5,14,.22)
 end
 for i=1,8 do
  local a=(i+.5)/8*math.pi*2;local r=7.35
  local pos=at(math.cos(a)*r,1.95,math.sin(a)*r).Position;local inward=(Vector3.new(PLAZA.X,pos.Y,PLAZA.Z)-pos).Unit
  local aim=CFrame.lookAt(pos,pos+inward)*CFrame.Angles(math.rad(-35),0,0) -- +Y tilted 55 degrees up from horizontal
  p("JetNozzle",Vector3.new(.4,.34,.34),CFrame.new(pos)*up,gold,Enum.Material.Metal,Enum.PartType.Cylinder)
  arc(pos+Vector3.new(0,.2,0),at(math.cos(a)*2.6,1.3,math.sin(a)*2.6).Position,3.2,7,.14)
  jet(core.CFrame:ToObjectSpace(aim),12.6,.7,26,.2)
 end
 local mist=Instance.new("ParticleEmitter");mist.Texture="rbxasset://textures/particles/smoke_main.dds";mist.Rate=5
 mist.Lifetime=NumberRange.new(3,4);mist.Speed=NumberRange.new(.3,.8);mist.SpreadAngle=Vector2.new(80,80)
 mist.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,2),NumberSequenceKeypoint.new(1,5)})
 mist.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.3,.86),NumberSequenceKeypoint.new(1,1)})
 mist.Color=ColorSequence.new(Color3.fromRGB(190,230,245));mist.LightEmission=.3;mist.EmissionDirection=Enum.NormalId.Right;mist.Parent=water -- water stands on its X axis
 -- Curbed cobblestone paths from the plaza to the park's east and west edges.
 local half=park.Size.X/2
 for _,s in {-1,1} do
  local x0,x1=11,half-.5;local len=x1-x0;local cx=s*(x0+len/2)
  p("ParkPath",Vector3.new(len,.12,4),at(cx,.06,0),Color3.fromRGB(104,100,104),Enum.Material.Cobblestone)
  for _,z in {-2.15,2.15} do p("PathCurb",Vector3.new(len,.22,.3),at(cx,.11,z),Color3.fromRGB(150,144,134),Enum.Material.Concrete) end
 end
 -- An irregular oval gravel loop replaces the rigid rectangular track. Small radius and colour changes keep
 -- it readable at night without making the neighbourhood park look procedurally tiled.
 local pathColor=Color3.fromRGB(102,94,82)
 local function pathSegment(a,b,name)
  local length=(b-a).Magnitude
  p(name or "ParkLoopPath",Vector3.new(length+.35,.12,4.4),CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),pathColor:Lerp(Color3.fromRGB(126,116,98),math.abs(math.sin(a.X*.17+a.Z*.11))*.2),Enum.Material.Ground)
 end
 local loop={}
 for i=0,31 do
  local a=i/32*math.pi*2
  local radiusWobble=1+math.sin(a*3+1.1)*.035+math.sin(a*5)*.018
  table.insert(loop,at(math.cos(a)*55*radiusWobble,.06,6+math.sin(a)*48*radiusWobble).Position)
 end
 for i=1,#loop do pathSegment(loop[i],loop[i%#loop+1]) end
 local connector={at(0,.07,11).Position,at(3,.07,24).Position,at(-2,.07,39).Position,at(0,.07,53).Position}
 for i=1,#connector-1 do pathSegment(connector[i],connector[i+1],"ParkConnector") end
 -- Worn earth, stones and low understorey break up the perfectly flat lawn while paths stay unobstructed.
 local soil=Color3.fromRGB(70,72,52)
 for i,spot in {{-42,-18,4.8},{-24,33,4.2},{-8,-24,3.8},{16,36,4.8},{38,-14,4.2},{45,31,3.7},{-46,48,4.4},{23,55,3.8},{8,-43,3.4}} do
  local x,z,r=spot[1],spot[2],spot[3]
  local patch=p("GroundPatch",Vector3.new(.08,r*2,r*2),at(x,.025,z)*up,soil:Lerp(Color3.fromRGB(84,76,58),(i%3)*.12),Enum.Material.Ground,Enum.PartType.Cylinder)
  patch.Transparency=.46
 end
 for i,spot in {{-49,8,1.1},{-36,54,.8},{-19,19,.7},{11,48,1},{28,-20,.8},{45,14,1.2},{50,44,.7},{-8,59,.9}} do
  local x,z,s=spot[1],spot[2],spot[3]
  local rock=p("ParkRock",Vector3.new(s*1.5,s,s*1.15),at(x,s*.32,z)*CFrame.Angles(0,i*.63,0),Color3.fromRGB(92+i%3*8,94+i%2*7,88),Enum.Material.Rock,Enum.PartType.Ball,true)
  rock.CastShadow=true
  collider(Vector3.new(math.max(1.4,s*1.5),4,math.max(1.4,s*1.15)),at(x,2,z)*CFrame.Angles(0,i*.63,0))
 end
 local understorey={Color3.fromRGB(52,99,65),Color3.fromRGB(65,111,70),Color3.fromRGB(72,105,65)}
 for i,spot in {{-42,20},{-32,35},{-18,45},{18,35},{32,35},{42,23}} do
  local x,z=spot[1],spot[2];local c=understorey[i%#understorey+1]
  p("WildShrub",Vector3.new(3.2,2.1,3),at(x,1,z),c,Enum.Material.Grass,Enum.PartType.Ball,true)
  p("WildShrub",Vector3.new(2.2,1.7,2.4),at(x+1.7,.8,z-.7),c:Lerp(Color3.new(1,1,1),.06),Enum.Material.Grass,Enum.PartType.Ball,true)
  collider(Vector3.new(4.6,4,4),at(x+.7,2,z-.3))
 end
 -- Lantern posts flanking both paths at the plaza and halfway out.
 local iron,lamp=Color3.fromRGB(30,32,38),Color3.fromRGB(255,214,150)
 local function lantern(x,z)
  p("LanternBase",Vector3.new(.6,1,1),at(x,.4,z)*up,iron,Enum.Material.Metal,Enum.PartType.Cylinder,true)
  p("LanternPost",Vector3.new(6.6,.32,.32),at(x,3.7,z)*up,iron,Enum.Material.Metal,Enum.PartType.Cylinder,true)
  p("LanternCap",Vector3.new(1.1,.2,1.1),at(x,7.75,z),iron,Enum.Material.Metal)
  p("LanternFrame",Vector3.new(.9,1.1,.9),at(x,7.1,z),lamp,Enum.Material.Glass).Transparency=.45
  glow(p("LanternGlow",Vector3.one*.55,at(x,7.1,z),lamp,Enum.Material.Neon,Enum.PartType.Ball),lamp,1.1,18)
  p("LanternFinial",Vector3.one*.3,at(x,8,z),gold,Enum.Material.Metal,Enum.PartType.Ball)
 end
 for _,s in {-1,1} do lantern(s*12.2,-3);lantern(s*12.2,3);lantern(s*24,3) end
 for _,spot in {{-52,54},{0,45},{52,54},{-45,18},{45,18}} do lantern(spot[1],spot[2]) end
 -- A shaded rear grove and two picnic areas fill the new lawn without crowding the fountain sightline.
 local grove={{-46,28,1},{-25,35,2},{-15,42,3},{17,40,4},{33,37,5},{47,52,6},{-45,8,7},{46,8,8}}
 local leaf={Color3.fromRGB(56,112,68),Color3.fromRGB(74,128,72),Color3.fromRGB(96,122,66),Color3.fromRGB(62,108,82)}
 for _,tree in grove do
  local x,z,i=tree[1],tree[2],tree[3];local h=6+(i%3);local c=leaf[i%#leaf+1]
  p("ParkTree",Vector3.new(h,.75,.75),at(x,h/2,z)*up,Color3.fromRGB(92,62,42),Enum.Material.Wood,Enum.PartType.Cylinder,true)
  p("Canopy",Vector3.new(5.5+i%2,5.8+i%3*.4,5.5+i%2),at(x,h+1.2,z),c,Enum.Material.Grass,Enum.PartType.Ball)
  p("Canopy",Vector3.new(4.2,4.5,4.2),at(x+1.8,h+.5,z+.8),c:Lerp(Color3.new(1,1,1),.08),Enum.Material.Grass,Enum.PartType.Ball)
 end
 local function picnic(x,z,angle)
  local cf=at(x,0,z)*CFrame.Angles(0,angle,0);local timber=Color3.fromRGB(126,82,50)
  p("PicnicTable",Vector3.new(7,.4,3),cf*CFrame.new(0,2.5,0),timber,Enum.Material.WoodPlanks,nil,true)
  p("PicnicBench",Vector3.new(7,.35,1),cf*CFrame.new(0,1.45,-2.1),timber,Enum.Material.WoodPlanks,nil,true)
  p("PicnicBench",Vector3.new(7,.35,1),cf*CFrame.new(0,1.45,2.1),timber,Enum.Material.WoodPlanks,nil,true)
  for _,dx in {-2.4,2.4} do
   p("PicnicLeg",Vector3.new(.4,2.5,.4),cf*CFrame.new(dx,1.25,-.8)*CFrame.Angles(math.rad(18),0,0),iron,Enum.Material.Metal,nil,true)
   p("PicnicLeg",Vector3.new(.4,2.5,.4),cf*CFrame.new(dx,1.25,.8)*CFrame.Angles(math.rad(-18),0,0),iron,Enum.Material.Metal,nil,true)
  end
  collider(Vector3.new(7.6,5,5.4),cf*CFrame.new(0,2.5,0))
 end
 picnic(-29,25,math.rad(8));picnic(29,24,math.rad(-10))
 for _,spot in {{-36,19},{36,18},{8,43}} do
  p("TrashBin",Vector3.new(2,1.2,1.2),at(spot[1],1,spot[2])*up,Color3.fromRGB(48,72,66),Enum.Material.Metal,Enum.PartType.Cylinder,true)
  p("TrashRim",Vector3.new(.3,1.35,1.35),at(spot[1],2.05,spot[2])*up,iron,Enum.Material.Metal,Enum.PartType.Cylinder)
  collider(Vector3.new(4,1.35,1.35),at(spot[1],2,spot[2])*up,Enum.PartType.Cylinder)
 end
 -- Benches on the diagonals, facing the water.
 local wood=Color3.fromRGB(128,84,52)
 for i=0,3 do
  local a=math.rad(45+i*90);local r=12.6
  local cf=CFrame.lookAt(at(math.cos(a)*r,0,math.sin(a)*r).Position,Vector3.new(PLAZA.X,g,PLAZA.Z))
  p("BenchSeat",Vector3.new(5,.35,1.6),cf*CFrame.new(0,1.6,0),wood,Enum.Material.WoodPlanks,nil,true)
  p("BenchBack",Vector3.new(5,1.3,.25),cf*CFrame.new(0,2.5,.75)*CFrame.Angles(math.rad(-10),0,0),wood,Enum.Material.WoodPlanks,nil,true)
  for _,x in {-2.1,2.1} do p("BenchLeg",Vector3.new(.25,1.5,1.5),cf*CFrame.new(x,.8,.05),iron,Enum.Material.Metal,nil,true) end
  collider(Vector3.new(5.5,5,2.2),cf*CFrame.new(0,2.5,.2))
 end
 -- The eastern scene bench sat on the new loop. Move its three pieces inward at runtime, then add body-height
 -- envelopes around all original seats so avatars cannot step over their low collision geometry.
 for _,move in {{420,Vector3.new(-12,0,14)},{470,Vector3.new(12,0,14)}} do
  for _,part in world:GetChildren() do if part:IsA("BasePart") and (part.Name=="BenchSeat" or part.Name=="BenchLeg") and math.abs(part.Position.X-move[1])<4 and math.abs(part.Position.Z+11)<2 then part.Position+=move[2] end end
 end
 for _,spot in {{-37,-19},{0,-33},{37,-19}} do collider(Vector3.new(7.4,5,2.4),at(spot[1],2.5,spot[2])) end
 -- Flower ring around the paving, leaving the paths, benches and the nearest park tree clear.
 local flowers={Color3.fromRGB(255,120,160),Color3.fromRGB(255,220,90),Color3.fromRGB(245,245,240),Color3.fromRGB(170,120,255)}
 for i=0,59 do
  local deg=i*6;local a=math.rad(deg)
  local nearPath=deg%180<=16 or deg%180>=164
  local nearConnector=deg>=78 and deg<=102
  local nearBench=math.abs((deg-45)%90-45)>=37
  local nearTree=deg>=250 and deg<=290
  if not (nearPath or nearConnector or nearBench or nearTree) then
   local r=12
   if i%2==0 then
    p("PlazaShrub",Vector3.new(1.4,1.1,1.4),at(math.cos(a)*r,.55,math.sin(a)*r),Color3.fromRGB(52,118,70),Enum.Material.Grass,Enum.PartType.Ball,true)
    collider(Vector3.new(1.4,3.5,1.4),at(math.cos(a)*r,1.75,math.sin(a)*r))
   else p("PlazaFlower",Vector3.one*.5,at(math.cos(a)*r,.35,math.sin(a)*r),flowers[(i//2)%#flowers+1],nil,Enum.PartType.Ball) end
  end
 end
end
-- Night-city backdrop around the playable town (grass X -140..510, Z -160..90) so the map no longer reads as a
-- floating island: matching ground out to the baseplate edge, MainStreet running on to the horizon, a ring of
-- lit mid-rise blocks just past the grass and a hazy tower skyline beyond. Purely decorative: no collisions
-- except the near blocks, no shadows, no queries. Persistent so StreamingEnabled still sends the far skyline.
local PLAY_MIN,PLAY_MAX=Vector2.new(-140,-160),Vector2.new(510,90)
local STREET_Z,STREET_CLEAR=-35,34 -- MainStreet centre and half-width kept free of backdrop buildings
local EDGE=1000 -- stay inside the 2048-stud baseplate
local function buildOutskirts()
 if world:FindFirstChild("Outskirts") then return end
 local model=Instance.new("Model");model.Name="Outskirts";model.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
 local rng=Random.new(1123)
 local function part(n,size,cf,col,material,collide)
  local a=Instance.new("Part");a.Name=n;a.Size=size;a.CFrame=cf;a.Color=col;a.Material=material or Enum.Material.SmoothPlastic
  a.Anchored=true;a.CanCollide=collide or false;a.CanTouch=false;a.CanQuery=collide or false;a.CastShadow=false
  a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth;a.Parent=model;return a
 end
 local center=(PLAY_MIN+PLAY_MAX)/2
 -- Ground at grass height (top Y 1) so the town edge continues instead of stepping down to the grey baseplate.
 local ground=Color3.fromRGB(38,42,50)
 for _,r in ipairs({
  {-EDGE,PLAY_MIN.X,-EDGE,EDGE},{PLAY_MAX.X,EDGE,-EDGE,EDGE},
  {PLAY_MIN.X,PLAY_MAX.X,-EDGE,PLAY_MIN.Y},{PLAY_MIN.X,PLAY_MAX.X,PLAY_MAX.Y,EDGE},
 }) do
  part("Ground",Vector3.new(r[2]-r[1],1,r[4]-r[3]),CFrame.new((r[1]+r[2])/2,.5,(r[3]+r[4])/2),ground,Enum.Material.Concrete,true)
 end
 -- MainStreet, its sidewalks, lane marks and street lamps carry on past both ends of town.
 local lampWarm=Color3.fromRGB(255,214,150)
 for _,side in ipairs({{-EDGE,PLAY_MIN.X},{PLAY_MAX.X,EDGE}}) do
  local x0,x1=side[1],side[2];local length=x1-x0;local mid=(x0+x1)/2
  part("Street",Vector3.new(length,.15,25),CFrame.new(mid,1.08,STREET_Z),Color3.fromRGB(32,34,40),Enum.Material.Asphalt)
  part("Sidewalk",Vector3.new(length,.3,9),CFrame.new(mid,1.2,-18),Color3.fromRGB(70,74,84),Enum.Material.Concrete)
  part("Sidewalk",Vector3.new(length,.3,10),CFrame.new(mid,1.2,-52),Color3.fromRGB(70,74,84),Enum.Material.Concrete)
  local nearEnd=x0<0 and x1 or x0
  for x=x0+15,x1-15,30 do part("LaneMark",Vector3.new(6,.03,.22),CFrame.new(x,1.17,STREET_Z),Color3.fromRGB(214,200,150)) end
  for x=x0+30,x1-10,60 do for _,z in ipairs({-22,-48}) do
   part("LampPole",Vector3.new(.35,13,.35),CFrame.new(x,7.5,z),Color3.fromRGB(46,50,58))
   local head=part("Lamp",Vector3.new(2,.2,1.5),CFrame.new(x,14.1,z),lampWarm,Enum.Material.Neon)
   -- Real light only on the stretch players can see clearly; further lamps just glow through the haze.
   if math.abs(x-nearEnd)<200 then local l=Instance.new("PointLight");l.Color=lampWarm;l.Brightness=1.2;l.Range=26;l.Parent=head end
  end end
 end
 -- Neon blooms toward white, so window colours are kept fairly saturated to stay warm/cool at night.
 local windowColors={Color3.fromRGB(235,160,70),Color3.fromRGB(240,190,110),Color3.fromRGB(90,160,230),Color3.fromRGB(150,120,230)}
 local signColors={Color3.fromRGB(255,92,170),Color3.fromRGB(70,226,230),Color3.fromRGB(170,110,255),Color3.fromRGB(255,170,70)}
 local bodyColors={Color3.fromRGB(30,34,46),Color3.fromRGB(38,40,54),Color3.fromRGB(26,30,40),Color3.fromRGB(44,42,56)}
 -- One building: dark body, lit window rows on the faces turned toward town, roof trim, optional sign/beacon.
 local function building(pos,width,depth,height,opts)
  local cf=CFrame.new(pos.X,1+height/2,pos.Y)
  part("Block",Vector3.new(width,height,depth),cf,bodyColors[rng:NextInteger(1,#bodyColors)],Enum.Material.Concrete,opts.collide)
  part("RoofTrim",Vector3.new(width+.8,.8,depth+.8),cf*CFrame.new(0,height/2+.4,0),Color3.fromRGB(20,22,30))
  local toTown=(center-pos).Unit
  local faces={}
  local xFace={Vector3.new(math.sign(toTown.X),0,0),depth,width};local zFace={Vector3.new(0,0,math.sign(toTown.Y)),width,depth}
  if opts.oneFace then faces={math.abs(toTown.X)>math.abs(toTown.Y) and xFace or zFace}
  else
   if math.abs(toTown.X)>.25 then table.insert(faces,xFace) end
   if math.abs(toTown.Y)>.25 then table.insert(faces,zFace) end
  end
  local floor=opts.floor;local budget=opts.windows
  for _,face in ipairs(faces) do
   local normal,span,thick=face[1],face[2],face[3]
   local along=Vector3.new(math.abs(normal.Z),0,math.abs(normal.X))
   local rows={};for y=floor,height-floor*.6,floor do table.insert(rows,y) end
   for _=1,math.min(budget,#rows) do
    local y=table.remove(rows,rng:NextInteger(1,#rows))
    local length=span*rng:NextNumber(.25,.85);local offset=rng:NextNumber(-1,1)*(span-length)/2*.9
    local center3=cf.Position+normal*(thick/2+.06)+along*offset+Vector3.new(0,y-height/2,0)
    local size=normal.X~=0 and Vector3.new(.12,floor*.42,length) or Vector3.new(length,floor*.42,.12)
    local w=part("Windows",size,CFrame.new(center3),windowColors[rng:NextInteger(1,#windowColors)],Enum.Material.Neon)
    w.Transparency=rng:NextNumber(0,.35)
   end
  end
  if opts.sign and #faces>0 then
   local normal,span,thick=faces[1][1],faces[1][2],faces[1][3]
   local h=math.max(3,floor*.8);local size=normal.X~=0 and Vector3.new(.3,h,span*.6) or Vector3.new(span*.6,h,.3)
   part("Sign",size,CFrame.new(cf.Position+normal*(thick/2+.4)+Vector3.new(0,height/2-h,0)),signColors[rng:NextInteger(1,#signColors)],Enum.Material.Neon)
  end
  if height>110 then
   part("Antenna",Vector3.new(.6,14,.6),cf*CFrame.new(0,height/2+7.8,0),Color3.fromRGB(46,50,58))
   part("Beacon",Vector3.new(1.4,1.4,1.4),cf*CFrame.new(0,height/2+15.5,0),Color3.fromRGB(255,60,60),Enum.Material.Neon).Shape=Enum.PartType.Ball
  end
 end
 local function inStreet(z,halfDepth) return math.abs(z-STREET_Z)<STREET_CLEAR+halfDepth end
 -- Near ring: a street-front row of mid-rise blocks a short walk past the grass, with gaps between them.
 local function row(from,to,fixed,isX,depthRange,heightRange,gapRange,opts)
  local t=from
  while t<to do
   local width=rng:NextNumber(18,34);if t+width>to then break end
   local depth=rng:NextNumber(depthRange[1],depthRange[2]);local height=rng:NextNumber(heightRange[1],heightRange[2])
   local mid=t+width/2;local pos
   if isX then pos=Vector2.new(mid,fixed+math.sign(fixed-center.Y)*depth/2)
   else pos=Vector2.new(fixed+math.sign(fixed-center.X)*depth/2,mid) end
   local blocked=not isX and inStreet(mid,width/2)
   if not blocked then
    if isX then building(pos,width,depth,height,opts) else building(pos,depth,width,height,opts) end
   end
   t+=width+rng:NextNumber(gapRange[1],gapRange[2])
  end
 end
 local near={floor=5,windows=3,collide=true}
 local back={floor=6,windows=3,oneFace=true}
 row(PLAY_MIN.X-40,PLAY_MAX.X+40,PLAY_MAX.Y+18,true,{16,26},{18,40},{4,10},near)
 row(PLAY_MIN.X-40,PLAY_MAX.X+40,PLAY_MIN.Y-18,true,{16,26},{18,40},{4,10},near)
 row(PLAY_MIN.Y-10,PLAY_MAX.Y+10,PLAY_MIN.X-18,false,{16,26},{18,40},{4,10},near)
 row(PLAY_MIN.Y-10,PLAY_MAX.Y+10,PLAY_MAX.X+18,false,{16,26},{18,40},{4,10},near)
 row(PLAY_MIN.X-90,PLAY_MAX.X+90,PLAY_MAX.Y+60,true,{20,30},{38,70},{8,20},back)
 row(PLAY_MIN.X-90,PLAY_MAX.X+90,PLAY_MIN.Y-60,true,{20,30},{38,70},{8,20},back)
 row(PLAY_MIN.Y-50,PLAY_MAX.Y+50,PLAY_MIN.X-60,false,{20,30},{38,70},{8,20},back)
 row(PLAY_MIN.Y-50,PLAY_MAX.Y+50,PLAY_MAX.X+60,false,{20,30},{38,70},{8,20},back)
 -- A few neon signs on the street-front row so the edge of town feels like a busy night district.
 local fronts={}
 for _,b in model:GetChildren() do if b.Name=="Block" and b.CanCollide then table.insert(fronts,b) end end
 -- Far skyline: towers scattered between 170 and ~800 studs past the town, thinning out with distance.
 local placed=0;local tries=0
 while placed<70 and tries<2000 do
  tries+=1
  local p=Vector2.new(rng:NextNumber(-EDGE+40,EDGE-40),rng:NextNumber(-EDGE+40,EDGE-40))
  local dx=math.max(PLAY_MIN.X-p.X,0,p.X-PLAY_MAX.X);local dz=math.max(PLAY_MIN.Y-p.Y,0,p.Y-PLAY_MAX.Y)
  local gap=math.max(dx,dz)
  if gap>170 and rng:NextNumber()<1.15-gap/900 and not (dz==0 and inStreet(p.Y,40)) then
   local width=rng:NextNumber(28,60)
   building(p,width,width*rng:NextNumber(.7,1.3),rng:NextNumber(60,210)*(1-gap/2000),{floor=9,windows=6,oneFace=true,sign=rng:NextNumber()<.12})
   placed+=1
  end
 end
 for i,b in ipairs(fronts) do if i%4==0 then
  local toTown=(center-Vector2.new(b.Position.X,b.Position.Z)).Unit
  local normal=math.abs(toTown.X)>math.abs(toTown.Y) and Vector3.new(math.sign(toTown.X),0,0) or Vector3.new(0,0,math.sign(toTown.Y))
  local span=normal.X~=0 and b.Size.Z or b.Size.X;local thick=normal.X~=0 and b.Size.X or b.Size.Z
  local size=normal.X~=0 and Vector3.new(.3,3,span*.6) or Vector3.new(span*.6,3,.3)
  part("Sign",size,CFrame.new(b.Position+normal*(thick/2+.4)+Vector3.new(0,b.Size.Y/2-3,0)),signColors[(i/4-1)%#signColors+1],Enum.Material.Neon)
 end end
 model.Parent=world
end
-- Daily routines. SimulationHour runs one hour per real minute from 23:00, so a shift sees the late-night blocks.
-- Each block lists the stops a role picks from; buildings are entered through their doors, outdoor stops are spots.
local ROLES={
 {Name="Night Shift Worker",Blocks={{22,3,{"Office"}},{3,4,{"Snack","Snack","Park"}},{4,7,{"Office"}},{7,15,{"Home"}},{15,22,{"Market","Mall","Stroll"}}}},
 {Name="Nurse",Blocks={{20,1,{"Clinic"}},{1,2,{"Snack","BusStop"}},{2,7,{"Clinic"}},{7,16,{"Home"}},{16,20,{"Market","Snack"}}}},
 {Name="Student",Blocks={{18,2,{"Mall","Snack","Park","Stroll","BusStop"}},{2,11,{"Home"}},{11,18,{"Terminal","Mall"}}}},
 {Name="Jogger",Blocks={{21,1,{"Jog","Jog","Park"}},{1,3,{"Snack","Home"}},{3,12,{"Home"}},{12,21,{"Office","Market"}}}},
 {Name="Shop Clerk",Blocks={{21,0,{"Market"}},{0,1,{"Snack"}},{1,5,{"Market"}},{5,13,{"Home"}},{13,21,{"Mall","Stroll","Park"}}}},
 {Name="Commuter",Blocks={{22,2,{"Terminal","BusStop","Snack"}},{2,10,{"Home"}},{10,22,{"Office","Terminal"}}}},
 {Name="Night Owl",Blocks={{19,5,{"Snack","Stroll","Park","Mall","BusStop","Market"}},{5,13,{"Home"}},{13,19,{"Home","Market"}}}},
 {Name="Retiree",Blocks={{20,23,{"Park","Market"}},{23,1,{"Snack","Park"}},{1,9,{"Home"}},{9,20,{"Park","Clinic","Market"}}}},
}
local NAMES={"Mia","Leo","Nora","Kai","Ava","Ben","Luna","Max","Theo","Ivy","Sam","Zoe","Alex","Jade","Omar","Rosa","Finn","Hana","Eli","Tara","Noah","Lila","Ravi","Yuki"}
local VISITOR_NAMES={"Ari","Bea","Cole","Dana","Emi","Gus","Hugo","Iris","Jon","Kim","Lou","Nia"}
local ACTIVITY={Snack="Checking the food stalls",BusStop="Waiting for the bus",Park="Relaxing in the park",Stroll="Taking a walk",Jog="Jogging"}
local VISITOR_RANGE,MAX_VISITORS=70,24 -- farther than this, a new visitor steps out of the nearest building instead
local PREFER_RANGE=100 -- a named regular farther away than this sends a look-alike instead of keeping the shop waiting
local places,spots={},{ }
local people,byModel,visitors={},{},0
City.People=people
local function inBlock(hour,a,b) if a<b then return hour>=a and hour<b end;return hour>=a or hour<b end
local function pick(c)
 local hour=world:GetAttribute("SimulationHour") or 23
 for _,block in c.Role.Blocks do if inBlock(hour,block[1],block[2]) then return block[3][math.random(1,#block[3])] end end
 return "Stroll"
end
local function spotFor(key)
 if key=="Stroll" then
  local north=math.random()<.5
  local x=math.random(-125,395);local z=north and NORTH_WALK+math.random(-1,1) or SOUTH_WALK+math.random(-2,2)
  return Vector3.new(x,WALK_Y,z),Vector3.new(x,WALK_Y,north and -35 or -70)
 end
 local list=spots[key];if not list or #list==0 then return nil end
 local s=list[math.random(1,#list)];return s.Point,s.Look,s.PathIndex
end
local function face(m,look)
 local root=m.PrimaryPart;local pos=root.Position
 if look and (Vector3.new(look.X,pos.Y,look.Z)-pos).Magnitude>.1 then root.CFrame=CFrame.lookAt(pos,Vector3.new(look.X,pos.Y,look.Z)) end
end
-- A takeaway meal stays in hand until the next stop, where it is eaten or taken inside.
local function dropMeal(c)
 for _,p in c.Model:GetChildren() do if p.Name=="TakeawayPart" then p:Destroy() end end
 c.Meal=false
end
local function forget(c)
 byModel[c.Model]=nil;local i=table.find(people,c);if i then table.remove(people,i) end
 if c.Visitor then visitors-=1 end
end
local function live(c,token,lead)
 local m=c.Model
 local function alive() return c.Token==token and not c.Busy and m.Parent==citizens end
 local function pause(t) local stop=os.clock()+t;while alive() and os.clock()<stop do task.wait(.5) end;return alive() end
 local function go(point,speed) return alive() and move(m,point,speed or c.Speed) and alive() end
 local function walk(to,speed) for _,p in City.Route(m.PrimaryPart.Position,to) do if not go(p,speed) then return false end end;return true end
 local function walkPark(index,speed)
  if not index or not jogLoop[index] or #parkEntries~=2 then return false end
  local entryIndex=m.PrimaryPart.Position.X<445 and 1 or math.floor(#jogLoop/2)+1
  local entry=entryIndex==1 and parkEntries[1] or parkEntries[2]
  if not walk(entry,speed) or not go(jogLoop[entryIndex],speed) then return false end
  local points={};appendLoop(points,entryIndex,index)
  for _,point in points do if not go(point,speed) then return false end end
  return true
 end
 if lead then
  m:SetAttribute("Activity","Walking")
  for _,p in lead do if not go(p) then return end end
 end
 while alive() do
  local key=c.Visitor and "Leave" or pick(c)
  -- A guest who just bought food heads away to the park or a building, never back to linger in front of the stalls.
  if c.VisitedAt and os.clock()-c.VisitedAt<Catalog.Get("CustomerRevisitSeconds",240) and (key=="Snack" or key=="BusStop" or key=="Stroll") then
   key=#spots.Park>0 and "Park" or "Home"
  end
  local place=key=="Leave" and c.HomePlace or places[key]
  if c.Inside and c.Inside==place then
   if not pause(math.random(20,40)) then return end
   continue
  end
  if c.Inside then
   m:SetAttribute("Activity","Walking")
   if not go(c.Inside.Front) then return end
   c.Inside=nil
  end
  m:SetAttribute("Activity","Walking")
  if place then
   m:SetAttribute("Destination",place.Activity)
   if not walk(place.Front) or not go(place.Inside) then return end
   c.Inside=place;dropMeal(c);snap(m);m:SetAttribute("Activity",place.Activity)
   if c.Visitor then forget(c);m:Destroy();return end
   if not pause(math.random(25,55)) then return end
  elseif key=="Jog" and #jogLoop>0 then
   m:SetAttribute("Destination",ACTIVITY.Jog)
   if not walkPark(1) then return end
   m:SetAttribute("Activity",ACTIVITY.Jog)
   for _=1,2 do for i=2,#jogLoop+1 do if not go(jogLoop[(i-1)%#jogLoop+1],11) then return end end end
   snap(m)
  else
   local point,look,pathIndex=spotFor(key)
   if not point then key="Stroll";point,look,pathIndex=spotFor(key) end
   m:SetAttribute("Destination",ACTIVITY[key])
   if key=="Park" and pathIndex then if not walkPark(pathIndex) then return end
   elseif not walk(point) then return end
   face(m,look);snap(m)
   m:SetAttribute("Activity",c.Meal and "Eating takeaway" or ACTIVITY[key])
   if not pause(math.random(10,22)) then return end
   if c.Meal then dropMeal(c) end
  end
 end
end
local function addPerson(name,seed,role,cf,regular)
 local m=build(name,seed,cf,regular)
 local c={Model=m,Name=name,Role=role,Speed=5.5+(seed%5)*.4,Token=0,Busy=false}
 table.insert(people,c);byModel[m]=c
 return c
end
local function setupTown()
 for key,info in {Home={"APARTMENTS","Resting at home"},Market={"CORNER MARKET","Shopping"},Clinic={"CITY CLINIC","At the clinic"},Office={"LATE SHIFT OFFICE","Working late"},Terminal={"BUS TERMINAL","Catching a bus"}} do
  local building=world:FindFirstChild(info[1]);local door=building and building:FindFirstChild("Door")
  if door then places[key]={Front=Vector3.new(door.Position.X,WALK_Y,door.Position.Z+1.6),Inside=Vector3.new(door.Position.X,WALK_Y,door.Position.Z-4),Activity=info[2]} end
 end
 local walkway=world:FindFirstChild("MallWalkway")
 if walkway then
  local edge=walkway.Position.Z-walkway.Size.Z/2
  places.Mall={Front=Vector3.new(walkway.Position.X,WALK_Y,edge+3),Inside=Vector3.new(walkway.Position.X,WALK_Y,edge-5),Activity="At the mall"}
 end
 -- Outdoor spots: beside each food stall (not at its counter), at the shop bus stops and around the park.
 spots.Snack={};spots.BusStop={};spots.Park={}
 for _,shop in workspace:WaitForChild("MidnightShops"):GetChildren() do
  local counter=shop:FindFirstChild("CounterTop")
  if counter then for _,dx in {-19,19} do
   local point=Vector3.new(counter.Position.X+dx,WALK_Y,-16.5)
   table.insert(spots.Snack,{Point=point,Look=Vector3.new(counter.Position.X,WALK_Y,counter.Position.Z)})
  end end
 end
 local stops=world:FindFirstChild("BusStops")
 if stops then for _,pad in stops:GetChildren() do if pad:IsA("BasePart") and pad.Name:find("Shop") then
  for _,dx in {-2.5,0,2.5} do table.insert(spots.BusStop,{Point=Vector3.new(pad.Position.X+dx,WALK_Y,pad.Position.Z),Look=Vector3.new(pad.Position.X+dx,WALK_Y,-35)}) end
 end end end
 local park=world:FindFirstChild("Park")
 if park then
  -- Anchored citizen rigs do not react to physics. Both relaxing and jogging NPCs therefore enter through
  -- the clear east/west paths and remain on the obstacle-free oval instead of tweening through park props.
  parkEntries={Vector3.new(park.Position.X-park.Size.X/2,WALK_Y,PLAZA.Z),Vector3.new(park.Position.X+park.Size.X/2,WALK_Y,PLAZA.Z)}
  jogLoop={}
  for i=0,31 do
   local a=math.pi+i/32*math.pi*2
   local radiusWobble=1+math.sin((a-math.pi)*3+1.1)*.035+math.sin((a-math.pi)*5)*.018
   -- The NPC root uses the trail's outer edge, giving its 1.15-stud body clearance from solid furniture/planting.
   table.insert(jogLoop,Vector3.new(park.Position.X+math.cos(a)*57*radiusWobble,WALK_Y,PLAZA.Z+6+math.sin(a)*50*radiusWobble))
  end
  for i,point in jogLoop do if (i-1)%4==0 then table.insert(spots.Park,{Point=point,Look=park.Position,PathIndex=i}) end end
 end
 for i,name in NAMES do
  addPerson(name,i,ROLES[(i-1)%#ROLES+1],CFrame.new(0,WALK_Y,-20))
 end
 local riley=addPerson("Riley",7,ROLES[7],CFrame.new(0,WALK_Y,-20),true)
 -- Everyone starts the night already at a stop from their routine.
 for i,c in people do
  local key=pick(c);local place=places[key];local m=c.Model
  local start
  if place then start=place.Inside;c.Inside=place;m:SetAttribute("Activity",place.Activity)
  else start=spotFor(key=="Jog" and "Park" or key) or Vector3.new(0,WALK_Y,NORTH_WALK);m:SetAttribute("Activity",ACTIVITY[key] or "Walking") end
  start+=Vector3.new(((i%3)-1)*1.5,0,0)
  m:PivotTo(CFrame.new(start));m.Parent=citizens
  task.delay(i*.25+math.random(3,12),live,c,c.Token)
 end
 return riley
end
local function nearestDoor(point)
 local best,cost
 for key,place in places do if key~="Mall" then
  local length=routeLength(place.Front,City.Route(place.Front,point))
  if not cost or length<cost then best,cost=place,length end
 end end
 return best,cost
end
-- A shop asks for its next guest: the free citizen with the shortest walk (Riley first when asked for), who stops
-- their routine until CustomerFlow hands them back. Nobody near: a new visitor steps out of the closest building.
function City.Recruit(near,prefer)
 local best,bestCost
 for i=#people,1,-1 do local c=people[i];if not c.Model.Parent then forget(c) end end
 -- Someone who just bought food carries on with their evening: skip recent guests unless nobody else is free.
 local now,rest=os.clock(),Catalog.Get("CustomerRevisitSeconds",240)
 for pass=1,2 do
  for _,c in people do
   local fresh=pass==2 or not c.VisitedAt or now-c.VisitedAt>=rest or (prefer and c.Name==prefer)
   if fresh and not c.Busy and c.Model.Parent==citizens then
    local from=c.Model.PrimaryPart.Position;local cost=0
    if c.Inside then cost=(c.Inside.Front-from).Magnitude+6;from=c.Inside.Front end
    cost+=routeLength(from,City.Route(from,near))
    if prefer and c.Name==prefer and cost<=PREFER_RANGE then best,bestCost=c,0;break end
    if not bestCost or cost<bestCost then best,bestCost=c,cost end
   end
  end
  if best or (pass==1 and visitors<MAX_VISITORS) then break end
 end
 if (not best or bestCost>VISITOR_RANGE) and visitors<MAX_VISITORS then
  local door,cost=nearestDoor(near)
  if door and (not best or cost+6<bestCost) then
   visitors+=1
   local name=VISITOR_NAMES[math.random(1,#VISITOR_NAMES)]
   best=addPerson(name,math.random(1,40),ROLES[1],CFrame.new(door.Inside))
   local all={};for _,p in places do table.insert(all,p) end
   best.Visitor=true;best.Inside=door;best.HomePlace=all[math.random(1,#all)]
   best.Model.Parent=citizens
  end
 end
 if not best then return nil end
 local m=best.Model
 best.Busy=true;best.Token+=1
 if moving[m] then moving[m]:Cancel();moving[m]=nil end
 best.Exit=best.Inside and best.Inside.Front or nil;best.Inside=nil
 dropMeal(best);snap(m)
 return m
end
-- Waypoints for a recruited citizen to reach a shop point: out of their building first, then along the sidewalks.
function City.PathFor(m,to)
 local c=byModel[m];local from=m.PrimaryPart.Position;local points={}
 if c and c.Exit then table.insert(points,c.Exit);from=c.Exit;c.Exit=nil end
 for _,p in City.Route(from,to) do table.insert(points,p) end
 return points
end
function City.IsCitizen(m) return byModel[m]~=nil end
-- CustomerFlow returns a guest to the street: visit props are dropped (a takeaway stays in hand), then the citizen
-- walks the optional lead-out path and carries on with their own routine.
function City.Release(m,lead)
 local c=byModel[m]
 if not c then if m.Parent then m:Destroy() end;return end
 if not m.PrimaryPart then forget(c);m:Destroy();return end
 local root=m.PrimaryPart
 local meal=m:FindFirstChild("Takeaway")
 -- Shop labels (e.g. the closed notice on the head) stay at the shop.
 for _,gui in m:GetDescendants() do if gui:IsA("BillboardGui") and not (meal and gui:IsDescendantOf(meal)) then gui:Destroy() end end
 for _,child in m:GetChildren() do
  local keep=child==root or child==meal or (child:IsA("BasePart") and child:GetAttribute("CitizenRest")~=nil and not child:GetAttribute("VisitLook"))
  if not keep then child:Destroy() end
 end
 c.Meal=false
 if meal then
  meal:PivotTo(root.CFrame*CFrame.new(1.05,1.55,-.45))
  for _,p in meal:GetDescendants() do if p:IsA("BasePart") then
   p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Name="TakeawayPart"
   p:SetAttribute("CitizenRest",root.CFrame:ToObjectSpace(p.CFrame));p:SetAttribute("CitizenGroup","RightArm");p.Parent=m
  end end
  meal:Destroy();c.Meal=true
 end
 for _,a in {"CustomerId","CustomerName","CustomerKind","OrderCount","OrderRevision","VisitSpeed","SeatKey","PartyMember","MealFood","HasTakeaway","Hurry"} do m:SetAttribute(a,nil) end
 m.Name=c.Name;m.Parent=citizens
 c.Busy=false;c.Token+=1;c.VisitedAt=os.clock()
 task.spawn(live,c,c.Token,lead)
end
function City.Start()
 buildOutskirts()
 local mall=world:FindFirstChild("ShoppingMall");if mall then dressMall(mall) end
 dressPark()
 City.DressTrees(world,"ParkTree","Canopy")
 local index=0
 for _,model in world:GetChildren() do if model:IsA("Model") and model:FindFirstChild("Building") then index+=1;dressBuilding(model,index) end end
 local rain=Instance.new("Part");rain.Name="RainCloud";rain.Size=Vector3.new(620,.1,130);rain.Position=Vector3.new(185,40,-25);rain.Anchored=true;rain.Transparency=1;rain.CanCollide=false;rain.CanQuery=false;rain.Parent=world
 local drops=Instance.new("ParticleEmitter");drops.Name="Rain";drops.Texture="rbxasset://textures/particles/sparkles_main.dds";drops.Rate=0;drops.EmissionDirection=Enum.NormalId.Bottom;drops.Speed=NumberRange.new(38);drops.Lifetime=NumberRange.new(1);drops.Size=NumberSequence.new(.07);drops.Squash=NumberSequence.new(2);drops.Transparency=NumberSequence.new(.45);drops.Color=ColorSequence.new(Color3.fromRGB(161,186,198));drops.Parent=rain

 setupTown()
 task.spawn(function()
  local started=os.clock();local nextEvent=os.clock()+Catalog.Get("CityEventSeconds");local index=0
  while world.Parent do
   local simulationHour=(23+(os.clock()-started)/60)%24
   local nightHour=Catalog.Get("CityNightHour",23)%24
   -- NPC schedules advance independently of the permanent nighttime sky.
   world:SetAttribute("SimulationHour",math.floor(simulationHour*10)/10)
   world:SetAttribute("Hour",nightHour)
   game.Lighting.ClockTime=nightHour
   if os.clock()>=nextEvent then
    index=index%4+1
    world:SetAttribute("Event",({"Lunch Rush","Bus Arrival","Rain Shower","Quiet Night"})[index])
    nextEvent=os.clock()+Catalog.Get("CityEventSeconds")
    drops.Rate=index==3 and 180 or 0
    if index==3 then game.Lighting.FogEnd=150;game.Lighting.FogColor=Color3.fromRGB(66,77,86)
    else game.Lighting.FogEnd=400;game.Lighting.FogColor=Color3.fromRGB(30,42,58) end
   end
   task.wait(1)
  end
 end)
end
return City

local RS=game:GetService("ReplicatedStorage")
local Inventory=require(script.Parent.Inventory)
local Visuals={}
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local stations={};for _,recipe in Recipes.All do stations[recipe.Id]=recipe.Station end
local repairs={BLACKOUT="FuseBox",WHISPER="Radio",SHADOW="Ward"}
-- Shop employees (ShopService spawnWorker makes Body/Head/Cap/Leg; prepare rebuilds the full figure once).
-- Every part keeps WorkerRest (offset from the WorkerRoot foot) and WorkerGroup. Limb groups swing around the
-- shoulder/hip JOINTS here and in the MidnightGameplay client smoothing. StyleService recolors Body/*Arm*/*Apron*/
-- ToolBelt with the staff outfit color and Neckerchief/SafetyStripe/BowTie with its accent; staff gear fits a 1.4
-- head ball at y 4.2 and a body front at z -.5.
Visuals.JOINTS={LeftArm=Vector3.new(-1.0,3.3,0),RightArm=Vector3.new(1.0,3.3,0),LeftLeg=Vector3.new(-.42,1.55,0),RightLeg=Vector3.new(.42,1.55,0)}
local LIMB={LeftLeg="LeftLeg",LeftShoe="LeftLeg",LeftSock="LeftLeg",RightLeg="RightLeg",RightShoe="RightLeg",RightSock="RightLeg",
 LeftArm="LeftArm",LeftArmShoulder="LeftArm",LeftCuff="LeftArm",LeftHand="LeftArm",ServiceTowel="LeftArm",
 RightArm="RightArm",RightArmShoulder="RightArm",RightCuff="RightArm",RightHand="RightArm"}
local LOOK={ -- skin, hair, pants, shoes
 Chef={Color3.fromRGB(224,182,146),Color3.fromRGB(64,42,30),Color3.fromRGB(58,60,66),Color3.fromRGB(24,26,30)},
 Waiter={Color3.fromRGB(176,126,92),Color3.fromRGB(26,28,34),Color3.fromRGB(28,32,42),Color3.fromRGB(16,16,20)},
 Technician={Color3.fromRGB(238,200,168),Color3.fromRGB(150,70,42),Color3.fromRGB(49,103,151),Color3.fromRGB(92,64,44)},
 Stocker={Color3.fromRGB(150,104,76),Color3.fromRGB(214,170,92),Color3.fromRGB(70,66,60),Color3.fromRGB(232,230,222)},
}
local function prepare(m)
 if m.PrimaryPart then return end
 local body=m:FindFirstChild("Body");if not body then return end
 local foot=body.Position-Vector3.new(0,2.5,0)
 local root=Instance.new("Part");root.Name="WorkerRoot";root.Size=Vector3.new(.05,.05,.05);root.Transparency=1;root.Anchored=true;root.CanCollide=false;root.CanQuery=false;root.CFrame=CFrame.new(foot);root.Parent=m;m.PrimaryPart=root
 for _,n in {"Leg","Cap"} do for _,p in m:GetChildren() do if p.Name==n then p:Destroy() end end end
 local kind=m.Name
 local look=LOOK[kind] or LOOK.Stocker
 local skin,hair,pants,shoe=look[1],look[2],look[3],look[4]
 local white=Color3.fromRGB(242,237,221)
 local navy=Color3.fromRGB(35,50,75)
 local blue=Color3.fromRGB(49,103,151)
 local yellow=Color3.fromRGB(247,192,57)
 local dark=Color3.fromRGB(28,32,40)
 local function part(name,size,offset,color,shape,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false
  p.Material=material or Enum.Material.SmoothPlastic;if shape then p.Shape=shape end
  p.CFrame=root.CFrame*(typeof(offset)=="CFrame" and offset or CFrame.new(offset));p.Parent=m;return p
 end
 local function oval(name,size,offset,color,material) local p=part(name,size,offset,color,nil,material);local sm=Instance.new("SpecialMesh");sm.MeshType=Enum.MeshType.Sphere;sm.Parent=p;return p end
 local function upright(name,height,diameter,offset,color,material) return part(name,Vector3.new(height,diameter,diameter),CFrame.new(offset)*CFrame.Angles(0,0,math.pi/2),color,Enum.PartType.Cylinder,material) end
 -- Uniform colors per role (Body and arms are recolored by staff outfits).
 local top=kind=="Chef" and white or kind=="Waiter" and navy or kind=="Technician" and blue or Color3.fromRGB(62,128,86)
 local sleeve=kind=="Waiter" and white or top
 if kind=="Technician" then pants=blue end
 -- Legs and shoes.
 for _,s in {-1,1} do
  local side=s<0 and "Left" or "Right"
  part(side.."Leg",Vector3.new(.56,1.35,.62),Vector3.new(s*.42,.88,0),pants,nil,Enum.Material.Fabric)
  part(side.."Sock",Vector3.new(.5,.12,.56),Vector3.new(s*.42,.27,0),kind=="Chef" and white or dark)
  oval(side.."Shoe",Vector3.new(.64,.34,.98),Vector3.new(s*.42,.12,-.12),shoe)
 end
 part("Hips",Vector3.new(1.62,.42,.94),Vector3.new(0,1.66,0),pants,nil,Enum.Material.Fabric)
 -- Torso (keeps the spawned Body part so its name label stays), neck, head and face.
 body.Size=Vector3.new(1.7,1.75,1);body.CFrame=root.CFrame*CFrame.new(0,2.68,0);body.Color=top;body.Material=Enum.Material.Fabric;body.CanTouch=false
 part("Neck",Vector3.new(.5,.32,.5),Vector3.new(0,3.62,0),skin)
 local head=m:FindFirstChild("Head") or part("Head",Vector3.new(1.4,1.4,1.4),Vector3.new(0,4.2,0),skin,Enum.PartType.Ball)
 head.Size=Vector3.new(1.4,1.4,1.4);head.Color=skin;head.CFrame=root.CFrame*CFrame.new(0,4.2,0);head.CanTouch=false
 for _,s in {-1,1} do oval("Ear",Vector3.new(.16,.3,.24),Vector3.new(s*.69,4.17,.02),skin) end
 for _,s in {-1,1} do
  oval("Eye",Vector3.new(.15,.2,.06),Vector3.new(s*.26,4.27,-.68),Color3.fromRGB(34,30,36)).Material=Enum.Material.Neon
  part("EyeShine",Vector3.new(.05,.06,.025),Vector3.new(s*.26-.03,4.31,-.72),Color3.fromRGB(240,248,250),nil,Enum.Material.Neon)
  part("Brow",Vector3.new(.28,.06,.05),CFrame.new(s*.27,4.49,-.64)*CFrame.Angles(0,0,s*math.rad(-6)),hair)
  oval("Blush",Vector3.new(.2,.08,.03),Vector3.new(s*.42,4.03,-.62),skin:Lerp(Color3.fromRGB(235,102,118),.4))
 end
 oval("Nose",Vector3.new(.12,.14,.08),Vector3.new(0,4.12,-.71),skin:Lerp(Color3.fromRGB(120,76,66),.2))
 local lip=skin:Lerp(Color3.fromRGB(92,40,53),.7)
 part("Smile",Vector3.new(.2,.05,.05),Vector3.new(0,3.9,-.675),lip)
 for _,s in {-1,1} do part("Smile",Vector3.new(.1,.05,.05),CFrame.new(s*.13,3.93,-.665)*CFrame.Angles(0,0,s*math.rad(30)),lip) end
 -- Hair: a cap over the crown plus a back and sideburns; hats sit on top.
 oval("Hair",Vector3.new(1.48,.6,1.46),Vector3.new(0,4.72,.05),hair)
 part("HairBack",Vector3.new(1.32,.9,.3),Vector3.new(0,4.3,.56),hair)
 for _,s in {-1,1} do part("HairSide",Vector3.new(.14,.45,.42),Vector3.new(s*.68,4.4,-.12),hair) end
 if kind=="Waiter" then part("HairPart",Vector3.new(.06,.08,.9),Vector3.new(-.3,4.97,-.05),hair:Lerp(Color3.new(1,1,1),.15)) end
 -- Shoulders, sleeves, cuffs and hands.
 for _,s in {-1,1} do
  local side=s<0 and "Left" or "Right"
  part(side.."ArmShoulder",Vector3.new(.62,.62,.62),Vector3.new(s*.9,3.3,0),sleeve,Enum.PartType.Ball,Enum.Material.Fabric)
  part(side.."Arm",Vector3.new(.46,1.05,.54),Vector3.new(s*1.02,2.82,0),sleeve,nil,Enum.Material.Fabric)
  part(side.."Cuff",Vector3.new(.5,.14,.58),Vector3.new(s*1.02,2.3,0),kind=="Chef" and Color3.fromRGB(214,206,190) or kind=="Waiter" and white or dark)
  oval(side.."Hand",Vector3.new(.44,.46,.5),Vector3.new(s*1.02,2.02,0),kind=="Technician" and Color3.fromRGB(226,168,58) or skin)
 end
 -- Role uniforms.
 if kind=="Chef" then
  part("Collar",Vector3.new(1.0,.2,1.0),Vector3.new(0,3.52,0),white)
  part("Neckerchief",Vector3.new(.8,.22,.14),Vector3.new(0,3.38,-.55),Color3.fromRGB(167,54,50))
  part("CoatFlap",Vector3.new(.62,1.6,.06),Vector3.new(.3,2.72,-.53),Color3.fromRGB(232,226,210))
  for _,y in {2.25,2.7,3.1} do for _,x in {-.12,.46} do part("CoatButton",Vector3.new(.1,.1,.08),Vector3.new(x,y,-.58),navy,Enum.PartType.Ball) end end
  part("ChefApron",Vector3.new(1.5,1.55,.1),Vector3.new(0,1.28,-.55),Color3.fromRGB(218,208,180),nil,Enum.Material.Fabric)
  part("ApronTie",Vector3.new(1.74,.12,1.04),Vector3.new(0,2.02,0),Color3.fromRGB(218,208,180))
  -- Pleated toque: band plus a cloud of puffs.
  upright("ToqueBand",.45,1.45,Vector3.new(0,5.0,0),white,Enum.Material.Fabric)
  oval("ChefToque",Vector3.new(1.35,1.0,1.35),Vector3.new(0,5.6,0),white,Enum.Material.Fabric)
  for i=0,3 do local a=i*math.pi/2+math.pi/4;oval("ChefToque",Vector3.new(.85,.75,.85),Vector3.new(math.cos(a)*.38,5.45,math.sin(a)*.38),white,Enum.Material.Fabric) end
 elseif kind=="Waiter" then
  part("ShirtFront",Vector3.new(.62,1.3,.08),Vector3.new(0,2.88,-.5),white)
  part("Collar",Vector3.new(.9,.18,.95),Vector3.new(0,3.52,0),white)
  for _,x in {-.18,.18} do oval("BowTie",Vector3.new(.34,.24,.12),Vector3.new(x,3.36,-.58),Color3.fromRGB(172,55,56)) end
  oval("BowTie",Vector3.new(.12,.14,.13),Vector3.new(0,3.36,-.6),Color3.fromRGB(140,40,44))
  for _,y in {2.3,2.65,3.0} do part("VestButton",Vector3.new(.09,.09,.06),Vector3.new(.2,y,-.55),Color3.fromRGB(214,180,96),Enum.PartType.Ball) end
  part("VestPocket",Vector3.new(.36,.06,.05),Vector3.new(-.48,2.45,-.52),Color3.fromRGB(214,180,96))
  part("WaiterApron",Vector3.new(1.62,1.25,.08),Vector3.new(0,1.2,-.53),white,nil,Enum.Material.Fabric)
  part("ApronBelt",Vector3.new(1.76,.16,1.06),Vector3.new(0,1.86,0),Color3.fromRGB(24,30,42))
  part("ServiceTowel",Vector3.new(.52,.5,.62),Vector3.new(-1.02,2.45,0),white,nil,Enum.Material.Fabric)
 elseif kind=="Technician" then
  part("Collar",Vector3.new(1.0,.2,1.02),Vector3.new(0,3.52,0),blue:Lerp(Color3.new(0,0,0),.2))
  part("CoverallZip",Vector3.new(.06,1.6,.05),Vector3.new(0,2.72,-.52),Color3.fromRGB(190,196,204),nil,Enum.Material.Metal)
  part("ChestPocket",Vector3.new(.42,.38,.05),Vector3.new(-.45,3.0,-.52),blue:Lerp(Color3.new(0,0,0),.15))
  part("NamePatch",Vector3.new(.42,.16,.05),Vector3.new(.45,3.05,-.52),white)
  part("SafetyStripe",Vector3.new(1.74,.16,1.04),Vector3.new(0,2.6,0),yellow)
  for _,s in {-1,1} do part("SafetyStripe",Vector3.new(.6,.12,.66),Vector3.new(s*.42,.62,0),yellow) end
  part("ToolBelt",Vector3.new(1.78,.26,1.08),Vector3.new(0,1.84,0),Color3.fromRGB(94,65,43))
  part("ToolPouch",Vector3.new(.5,.6,.3),Vector3.new(.62,1.6,-.62),Color3.fromRGB(127,85,49))
  part("WrenchHandle",Vector3.new(.13,.8,.13),Vector3.new(-.62,1.8,-.64),Color3.fromRGB(180,191,198),nil,Enum.Material.Metal)
  part("WrenchHead",Vector3.new(.35,.25,.15),Vector3.new(-.62,2.2,-.64),Color3.fromRGB(180,191,198),nil,Enum.Material.Metal)
  -- Hard hat with brim, ridge and goggles.
  oval("HardHatCrown",Vector3.new(1.56,1.0,1.6),Vector3.new(0,4.86,0),yellow)
  upright("HardHatBrim",.08,1.9,Vector3.new(0,4.75,-.05),yellow)
  part("HardHatRidge",Vector3.new(.16,.12,1.4),Vector3.new(0,5.33,0),yellow:Lerp(Color3.new(1,1,1),.2))
  for _,s in {-1,1} do local g=part("Goggle",Vector3.new(.08,.3,.3),CFrame.new(s*.24,4.98,-.8)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(120,200,220),Enum.PartType.Cylinder,Enum.Material.Glass);g.Transparency=.2 end
 else -- Stocker: green polo, canvas apron, backwards cap
  part("Collar",Vector3.new(1.0,.2,1.02),Vector3.new(0,3.52,0),top:Lerp(Color3.new(1,1,1),.25))
  part("PoloPlacket",Vector3.new(.26,.5,.05),Vector3.new(0,3.2,-.52),top:Lerp(Color3.new(1,1,1),.25))
  part("StockApron",Vector3.new(1.3,2.0,.08),Vector3.new(0,2.2,-.53),Color3.fromRGB(150,112,70),nil,Enum.Material.Fabric)
  part("ApronPocket",Vector3.new(.9,.4,.09),Vector3.new(0,1.95,-.55),Color3.fromRGB(128,94,58),nil,Enum.Material.Fabric)
  part("BoxCutter",Vector3.new(.1,.3,.06),Vector3.new(.25,2.15,-.6),Color3.fromRGB(240,190,40))
  part("NameBadge",Vector3.new(.36,.16,.04),Vector3.new(-.42,3.0,-.58),white)
  oval("CapCrown",Vector3.new(1.5,.7,1.5),Vector3.new(0,4.82,0),Color3.fromRGB(46,98,66))
  part("CapBrim",Vector3.new(.95,.08,.5),Vector3.new(0,4.7,.8),Color3.fromRGB(46,98,66))
 end
 m:SetAttribute("UniformRole",kind)
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CanCollide=false;p.CanQuery=false;p.CastShadow=p.Size.Magnitude>1 end end
 for _,p in m:GetDescendants() do if p:IsA("BasePart") and p~=root then
  p:SetAttribute("WorkerRest",root.CFrame:ToObjectSpace(p.CFrame))
  p:SetAttribute("WorkerGroup",LIMB[p.Name] or "Body")
 end end
end
-- Limb parts per worker (cached) for the server pose.
local limbCache=setmetatable({},{__mode="k"})
local function limbs(m)
 local list=limbCache[m]
 if not list then
  list={}
  for _,p in m:GetChildren() do
   local g=p:IsA("BasePart") and p:GetAttribute("WorkerGroup")
   if g and Visuals.JOINTS[g] then table.insert(list,{part=p,group=g,rest=p:GetAttribute("WorkerRest")}) end
  end
  limbCache[m]=list
 end
 return list
end
local function carrying(m,food)
 if m:GetAttribute("Carrying")==food then return end
 local old=m:FindFirstChild("WorkerMeal");if old then old:Destroy() end
 m:SetAttribute("Carrying",food)
 local template=RS.MidnightIcons:FindFirstChild(food)
 if template then
  local meal=template:Clone();meal.Name="WorkerMeal";meal:ScaleTo(.45)
  for _,p in meal:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true;p.CanCollide=false;p.CanQuery=false end end
  meal:PivotTo(m:GetPivot()*CFrame.new(0,2.2,-1.35));meal.Parent=m
 end
end
function Visuals.Step(shop,now)
 local folder=shop.Model:FindFirstChild("Employees");if not folder then return end
 local floor=shop.Model.ShopFloor
 local y=floor.Position.Y+floor.Size.Y/2
 local dt=math.clamp(now-(shop.WorkerVisualAt or now),0,.5);shop.WorkerVisualAt=now
 for _,m in folder:GetChildren() do
  prepare(m);if not m.PrimaryPart then continue end
  local kind=m.Name
  local index=kind=="Chef" and -1 or kind=="Waiter" and 0 or kind=="Technician" and 1 or 2
  local target=Vector3.new(floor.Position.X+index*4,y,floor.Position.Z-2)
  local face=target+Vector3.new(0,0,-1)
  local status=shop.Phase=="Playing" and "Waiting for order" or "Off duty"
  local active=false;local meal=""
  local mealReady=shop.Prepared~=""
  local teammateCooking=false
  for p in pairs(shop.Members) do
   local state=p:FindFirstChild("MidnightState")
   if state then
    if shop.Order~="" and state:GetAttribute("Held")==shop.Order then mealReady=true end
    if shop.Order~="" and state:GetAttribute("Cooking")==shop.Order then teammateCooking=true end
   end
  end

  if shop.Phase=="Playing" then
   if kind=="Chef" and shop.CustomerStage=="Ordering" and shop.Event=="" then
    local stock=Inventory.Data(shop)
    if mealReady then status="Order ready"
    elseif teammateCooking then status="Waiting for cook"
    elseif shop.Prepared=="" and (not stock or (stock.Front[Recipes.StockId(shop.Order)] or 0)<=0) then status="Needs ingredients"
    elseif shop.Prepared=="" and stations[shop.Order] then
     local station=shop.Model[stations[shop.Order]]
     target=Vector3.new(station.Position.X,y,station.Position.Z-3)
     face=station.Position;status="Cooking";active=true
    else status="Order ready" end
   elseif kind=="Waiter" and not mealReady and not teammateCooking and shop.Order~="" and shop.CustomerStage=="Ordering" and shop.Prepared=="" and (not Inventory.Data(shop) or (Inventory.Data(shop).Front[Recipes.StockId(shop.Order)] or 0)<=0) then
    target=Vector3.new(shop.Model.Serve.Position.X,y,shop.Model.CounterTop.Position.Z+3);face=shop.Model.CounterTop.Position;status="Notifying customer";active=true
   elseif kind=="Waiter" and shop.Prepared~="" then
    target=Vector3.new(shop.Model.Serve.Position.X,y,shop.Model.CounterTop.Position.Z+3)
    face=shop.Model.CounterTop.Position;status="Serving";active=true;meal=shop.Prepared
   elseif kind=="Technician" and repairs[shop.Event] then
    local station=shop.Model[repairs[shop.Event]]
    target=Vector3.new(station.Position.X,y,math.min(station.Position.Z-2,floor.Position.Z+3))
    face=station.Position;status="Repairing";active=true
   elseif kind=="Stocker" and shop.StockerActiveUntil and now<shop.StockerActiveUntil and shop.StockerFood then
    local recipeId=Inventory.RecipeForStock(shop,shop.StockerFood)
    local station=shop.Model:FindFirstChild(Recipes.Station(recipeId) or "")
    if station then target=Vector3.new(station.Position.X,y,station.Position.Z-3);face=station.Position;status="Restocking";active=true end
   elseif kind=="Stocker" then status="Watching stock"
   end
  end
  carrying(m,meal)
  local pos=m:GetPivot().Position
  local delta=target-pos
  local moving=delta.Magnitude>.12
  local nextPos=moving and pos+delta.Unit*math.min(delta.Magnitude,9*dt) or target
  local look=moving and target or Vector3.new(face.X,y,face.Z)
  if (look-nextPos).Magnitude<.01 then look=nextPos+Vector3.new(0,0,-1) end
  local cf=CFrame.lookAt(nextPos,look)
  m:PivotTo(cf)
  local swing=moving and math.sin(now*12)*.45 or 0
  local work=active and not moving and (.6+math.sin(now*10)*.25) -- positive = hands forward
  local angles={LeftLeg=-swing,RightLeg=swing,
   LeftArm=meal~="" and 1.1 or work or swing,RightArm=meal~="" and 1.1 or work or -swing}
  for _,l in limbs(m) do
   local joint=Visuals.JOINTS[l.group]
   l.part.CFrame=cf*CFrame.new(joint)*CFrame.Angles(angles[l.group],0,0)*CFrame.new(-joint)*l.rest
  end
  m:SetAttribute("Activity",moving and "Walking" or status)
  local label=m:FindFirstChildWhichIsA("TextLabel",true)
  if label then label.Text=kind.."\n"..(moving and "Walking" or status);label.TextSize=13;label.Parent.Size=UDim2.fromOffset(155,46) end
 end
end
return Visuals

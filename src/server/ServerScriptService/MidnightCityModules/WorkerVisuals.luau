local RS=game:GetService("ReplicatedStorage")
local Inventory=require(script.Parent.Inventory)
local Visuals={}
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local Renderer=require(RS.MidnightStyle.StyleRenderer)
local stations={};for _,recipe in Recipes.All do stations[recipe.Id]=recipe.Station end
local repairs={BLACKOUT="FuseBox",WHISPER="Radio",SHADOW="Ward"}
-- Shop employees (ShopService spawnWorker makes Body/Head/Cap/Leg; prepare rebuilds the full figure once with
-- StyleRenderer.WorkerFigure, which the Style shop thumbnails also use).
-- Every part keeps WorkerRest (offset from the WorkerRoot foot) and WorkerGroup. Limb groups swing around the
-- shoulder/hip JOINTS here and in the MidnightGameplay client smoothing. StyleService recolors Body/*Arm*/*Apron*/
-- ToolBelt with the staff outfit color and Neckerchief/SafetyStripe/BowTie with its accent; staff gear fits a 1.4
-- head ball at y 4.2 and a body front at z -.5.
Visuals.JOINTS={LeftArm=Vector3.new(-1.0,3.3,0),RightArm=Vector3.new(1.0,3.3,0),LeftLeg=Vector3.new(-.42,1.55,0),RightLeg=Vector3.new(.42,1.55,0)}
local LIMB={LeftLeg="LeftLeg",LeftShoe="LeftLeg",LeftSock="LeftLeg",RightLeg="RightLeg",RightShoe="RightLeg",RightSock="RightLeg",
 LeftArm="LeftArm",LeftArmShoulder="LeftArm",LeftCuff="LeftArm",LeftHand="LeftArm",ServiceTowel="LeftArm",
 RightArm="RightArm",RightArmShoulder="RightArm",RightCuff="RightArm",RightHand="RightArm"}
local function prepare(m)
 if m.PrimaryPart then return end
 local body=m:FindFirstChild("Body");if not body then return end
 local foot=body.Position-Vector3.new(0,2.5,0)
 local root=Instance.new("Part");root.Name="WorkerRoot";root.Size=Vector3.new(.05,.05,.05);root.Transparency=1;root.Anchored=true;root.CanCollide=false;root.CanQuery=false;root.CFrame=CFrame.new(foot);root.Parent=m;m.PrimaryPart=root
 for _,n in {"Leg","Cap"} do for _,p in m:GetChildren() do if p.Name==n then p:Destroy() end end end
 local kind=m.Name
 Renderer.WorkerFigure(m,root,kind)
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

local Catalog=require(script.Parent.StyleCatalog)
local Recipes=require(script.Parent.RecipeCatalog)
local FoodFactory=require(script.Parent.FoodFactory)
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local R={}
local function col(rgb) return Color3.fromRGB(unpack(rgb)) end
-- Endless ambient motion for premium decor. Only animates live shops (not thumbnail/viewport builds).
-- On the server the motion is only described in attributes (AnimTime, AnimTo_<Property>, ...); every client plays it
-- locally (R.StartClientAnimations), so no per-frame property changes are replicated.
local function loop(p,live,time,props,reverses,style,delay)
 if not live then return end
 if Run:IsServer() then
  p:SetAttribute("AnimTime",time);p:SetAttribute("AnimReverses",reverses~=false)
  p:SetAttribute("AnimStyle",(style or Enum.EasingStyle.Sine).Name);p:SetAttribute("AnimDelay",delay or 0)
  for key,value in props do p:SetAttribute("AnimTo_"..key,value) end
  return
 end
 Tween:Create(p,TweenInfo.new(time,style or Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,reverses~=false,delay or 0),props):Play()
end
-- Aquarium fish: swim across, turn, swim back (client only; the server marks the body with SwimA/SwimB).
function R.Swim(body,a,b,i)
 task.spawn(function()
  local toB=i%2==0;task.wait(i*.7)
  while body.Parent do
   local from,to=toB and a or b,toB and b or a
   local bob=Vector3.new(0,(math.random()-.5)*.25,0)
   Tween:Create(body,TweenInfo.new(.45,Enum.EasingStyle.Quad),{CFrame=CFrame.lookAt(body.Position,body.Position+(to-from))}):Play();task.wait(.5)
   Tween:Create(body,TweenInfo.new(3.2+i*.35,Enum.EasingStyle.Sine),{CFrame=CFrame.lookAt(to+bob,to+bob+(to-from))}):Play();task.wait(3.3+i*.35+math.random()*1.2)
   toB=not toB
  end
 end)
end
local animated=setmetatable({},{__mode="k"})
local function playAnim(inst)
 if animated[inst] then return end
 local time=inst:GetAttribute("AnimTime")
 if time then
  animated[inst]=true
  local props={}
  for key,value in inst:GetAttributes() do local prop=key:match("^AnimTo_(.+)$");if prop then props[prop]=value end end
  local style=Enum.EasingStyle[inst:GetAttribute("AnimStyle") or "Sine"] or Enum.EasingStyle.Sine
  Tween:Create(inst,TweenInfo.new(time,style,Enum.EasingDirection.InOut,-1,inst:GetAttribute("AnimReverses")==true,inst:GetAttribute("AnimDelay") or 0),props):Play()
 elseif inst:GetAttribute("SwimA") then
  animated[inst]=true
  R.Swim(inst,inst:GetAttribute("SwimA"),inst:GetAttribute("SwimB"),inst:GetAttribute("SwimIndex") or 1)
 end
end
-- Client: play every described decor animation under `container` now and as shops restyle.
function R.StartClientAnimations(container)
 for _,d in container:GetDescendants() do playAnim(d) end
 container.DescendantAdded:Connect(playAnim)
end
-- Premium neon parts dim during a power cut like the theme lights (PowerGlow), and never cast shadows.
local function glow(p) p.Material=Enum.Material.Neon;p.CastShadow=false;p:SetAttribute("PowerGlow",true);return p end
local function part(parent,name,size,pos,color,material)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=parent;return p
end
local function sign(parent,name,text,pos,size,color)
 local p=part(parent,name,Vector3.new(size.X,size.Y,.12),pos,Color3.fromRGB(19,29,38))
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=40;gui.Parent=p
 local l=Instance.new("TextLabel");l.Size=UDim2.fromScale(1,1);l.BackgroundTransparency=1;l.Text=text;l.TextColor3=color;l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.Parent=gui
 return p
end
local function glowSign(parent,name,text,pos,size,color,font)
 local p=sign(parent,name,text,pos,size,color)
 local gui=p:FindFirstChildOfClass("SurfaceGui");gui.LightInfluence=0;gui:SetAttribute("PowerGui",true)
 gui.TextLabel.Font=font or Enum.Font.GothamBlack
 return p
end
-- Cylinders: Roblox cylinders run along X, so turn them for upright (Y) or depth (Z) use.
local function cylinder(parent,name,length,diameter,cf,color,material)
 local p=part(parent,name,Vector3.new(length,diameter,diameter),cf.Position,color,material);p.Shape=Enum.PartType.Cylinder;p.CFrame=cf;return p
end
local function upright(parent,name,length,diameter,pos,color,material) return cylinder(parent,name,length,diameter,CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),color,material) end
local function ball(parent,name,size,pos,color,material)
 local p=part(parent,name,size,pos,color,material)
 if size.X==size.Y and size.Y==size.Z then p.Shape=Enum.PartType.Ball else local m=Instance.new("SpecialMesh");m.MeshType=Enum.MeshType.Sphere;m.Parent=p end
 return p
end
-- A ring of short bars approximating a torus in the local XY plane of `cf` (faces -Z for CFrame.new(pos)),
-- e.g. clocks, portholes, wreaths. `color` may be a function(segment) for striped rings.
local function ring(parent,name,cf,radius,thickness,color,material,segments)
 segments=segments or 16
 local parts={}
 for i=1,segments do
  local a,b=(i-1)/segments*math.pi*2,i/segments*math.pi*2
  local from,to=cf*Vector3.new(math.cos(a)*radius,math.sin(a)*radius,0),cf*Vector3.new(math.cos(b)*radius,math.sin(b)*radius,0)
  local p=part(parent,name,Vector3.new(thickness,thickness,(to-from).Magnitude+thickness*.5),(from+to)/2,type(color)=="function" and color(i) or color,material)
  p.CFrame=CFrame.lookAt((from+to)/2,to,cf.ZVector);p.CastShadow=false;table.insert(parts,p)
 end
 return parts
end
local function mascotFace(parent,center,width,frontZ)
 for _,x in {-width,width} do part(parent,"MascotEye",Vector3.new(.3,.38,.16),Vector3.new(center.X+x,center.Y+.2,frontZ),Color3.fromRGB(31,39,47)) end
 part(parent,"MascotSmile",Vector3.new(.7,.14,.16),Vector3.new(center.X,center.Y-.38,frontZ),Color3.fromRGB(31,39,47))
end
function R.Paint(model,item)
 if not item or item.Kind~="Theme" then return end
 local wall=col(item.Color);local accent=col(item.Accent)
 for _,p in model:GetChildren() do
  if p:IsA("BasePart") then
   if p.Name:find("Wall") or p.Name=="BackDoorHeader" or p.Name=="BackroomLeft" or p.Name=="BackroomRight" then p.Color=wall
   elseif p.Name=="CounterTop" then p.Color=accent
   elseif p.Name=="ShopFloor" or p.Name=="BackroomFloor" then p.Color=wall:Lerp(Color3.fromRGB(164,142,112),.6) end
  end
 end
end
-- Storefront awning stripes, frame and sign outline follow the equipped theme (ShopService builds the geometry).
function R.PaintStorefront(model,themeId)
 local front=model:FindFirstChild("Storefront");if not front then return end
 local finish=Catalog.Finish(themeId)
 local stripes={col(finish.Awning[1]),col(finish.Awning[2])}
 for _,p in front:GetChildren() do
  if p:IsA("BasePart") then
   local stripe=p:GetAttribute("Stripe")
   if stripe then p.Color=stripes[stripe+1]
   elseif p.Name=="AwningFrame" then p.Color=col(finish.Trim)
   elseif p.Name=="NeonFrame" then p.Color=col(finish.Sign) end
  end
 end
end
function R.MatchSurfaces(model)
 local wall,floor=model:FindFirstChild("LeftWall"),model:FindFirstChild("ShopFloor")
 local function match(target,source)
  if target and source then
   target.Color=source.Color;target.Material=source.Material
   target.MaterialVariant=source.MaterialVariant;target.Reflectance=source.Reflectance
  end
 end
 for _,name in {"BackroomLeft","BackroomRight","BackroomWall","BackDoorHeader"} do match(model:FindFirstChild(name),wall) end
 local layout=model:FindFirstChild("BackroomLayout")
 if layout then for _,name in {"OfficeDivider","OfficeDoorSide","OfficeDoorHeader"} do match(layout:FindFirstChild(name),wall) end end
 match(model:FindFirstChild("BackroomFloor"),floor)
 local dining=model:FindFirstChild("DiningExpansion")
 if dining then match(dining:FindFirstChild("ExpandedFloor"),floor) end
end
-- Continue the visible kitchen floor finish through a purchased Dining Area. The structural
-- ExpandedFloor already matches ShopFloor, but ShopFloor is covered by this theme finish.
-- Themed floor patterns over the base floor finish. `pos(x,z)` returns the world point on the floor surface for
-- local floor coordinates; x runs xa..xb and z runs za..zb. Tiles, mats, boards and grid lines are drawn as frames on
-- one SurfaceGui canvas (one part) rather than as separate parts. Rugs and paths only go on the main floor (`main`).
local function floorPattern(folder,f,pos,xa,xb,za,zb,main)
 local kind=f.FloorPattern;if not kind then return end
 local w,d=xb-xa,zb-za
 local function canvas(name,pps,lightInfluence)
  -- A Top-face SurfaceGui spans the part's Z (width) by X (height); turn the part 90 degrees so GUI x runs along world X.
  local p=part(folder,name,Vector3.new(d,.02,w),pos((xa+xb)/2,(za+zb)/2)+Vector3.new(0,.07,0),Color3.new(),Enum.Material.SmoothPlastic)
  p.CFrame=CFrame.new(p.Position)*CFrame.Angles(0,math.pi/2,0);p.Transparency=1;p.CastShadow=false
  local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Top;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=pps;g.LightInfluence=lightInfluence or 1;g.Parent=p
  if lightInfluence==0 then g:SetAttribute("PowerGui",true) end -- self-lit grid dims in a BLACKOUT
  return g,w*pps,d*pps
 end
 local function rect(g,x,y,rw,rh,color) local fr=Instance.new("Frame");fr.BorderSizePixel=0;fr.BackgroundColor3=color;fr.Position=UDim2.fromOffset(x,y);fr.Size=UDim2.fromOffset(rw,rh);fr.Parent=g;return fr end
 local function grid(g,pw,ph,cell,cellD,gap,fn)
  local nx,nz=math.max(1,math.floor(w/cell+.5)),math.max(1,math.floor(d/cellD+.5));local cw,cd=pw/nx,ph/nz
  for i=0,nx-1 do for j=0,nz-1 do fn(i,j,cw*i+gap/2,cd*j+gap/2,cw-gap,cd-gap) end end
 end
 local function gridLines(g,pw,ph,step,stepD,color,width)
  local nx,nz=math.max(1,math.floor(w/step+.5)),math.max(1,math.floor(d/stepD+.5))
  for i=1,nx-1 do rect(g,pw*i/nx-width/2,0,width,ph,color) end
  for j=1,nz-1 do rect(g,0,ph*j/nz-width/2,pw,width,color) end
 end
 if kind=="Tatami" then
  local g,pw,ph=canvas("TatamiFloor",12)
  rect(g,0,0,pw,ph,Color3.fromRGB(44,50,38))
  grid(g,pw,ph,3.9,1.95,2,function(i,j,x,y,cw,ch) rect(g,x,y,cw,ch,Color3.fromRGB(204,192,134):Lerp(Color3.fromRGB(176,170,112),((i+j)%3)/3)) end)
 elseif kind=="AquaTile" then
  local g,pw,ph=canvas("AquaTileFloor",12)
  rect(g,0,0,pw,ph,Color3.fromRGB(240,246,244))
  grid(g,pw,ph,2.6,2.4,1.5,function(i,j,x,y,cw,ch) rect(g,x,y,cw,ch,(i+j)%2==0 and Color3.fromRGB(86,190,214) or Color3.fromRGB(120,212,226)) end)
 elseif kind=="Deck" or kind=="OldBoards" then
  local base=kind=="Deck" and Color3.fromRGB(196,170,134) or Color3.fromRGB(70,58,66)
  local tint=kind=="Deck" and Color3.fromRGB(226,206,170) or Color3.fromRGB(110,90,104)
  local g,pw,ph=canvas("BoardFloor",12)
  rect(g,0,0,pw,ph,base:Lerp(Color3.new(),.55))
  local n=math.max(1,math.floor(d/.95+.5));local bh=ph/n
  for j=0,n-1 do
   local shade=(j*7)%5/5
   if kind=="OldBoards" and j%6==3 then
    rect(g,0,bh*j+1,pw*.45,bh-2,base:Lerp(Color3.new(),.35))
    rect(g,pw*.5,bh*j+1,pw*.5,bh-2,base:Lerp(tint,shade*.4))
   else
    -- Boards are staggered: each row splits at a different point.
    local split=pw*((j*37)%100/100*.6+.2)
    rect(g,0,bh*j+1,split-1,bh-2,base:Lerp(tint,shade*.5));rect(g,split+1,bh*j+1,pw-split-1,bh-2,base:Lerp(tint,(shade+.3)%1*.5))
   end
  end
 elseif kind=="GridGlow" then
  local g,pw,ph=canvas("GridGlowFloor",10,0)
  gridLines(g,pw,ph,31/8,19.4/6,col(f.Glow),1)
  if main then
   local ring=part(folder,"FloorEmblem",Vector3.new(.04,5.2,5.2),pos((xa+xb)/2,-3)+Vector3.new(0,.07,0),col(f.Glow),Enum.Material.Neon);ring.Shape=Enum.PartType.Cylinder;ring.CFrame=CFrame.new(ring.Position)*CFrame.Angles(0,0,math.pi/2);ring:SetAttribute("PowerGlow",true);ring.CastShadow=false
   local inner=part(folder,"FloorEmblem",Vector3.new(.05,4.8,4.8),ring.Position+Vector3.new(0,.01,0),Color3.fromRGB(30,30,52),Enum.Material.Metal);inner.Shape=Enum.PartType.Cylinder;inner.CFrame=CFrame.new(inner.Position)*CFrame.Angles(0,0,math.pi/2);inner.CastShadow=false
   local planet=part(folder,"FloorEmblem",Vector3.new(.06,2.4,2.4),ring.Position+Vector3.new(0,.02,0),Color3.fromRGB(236,150,96),Enum.Material.SmoothPlastic);planet.Shape=Enum.PartType.Cylinder;planet.CFrame=CFrame.new(planet.Position)*CFrame.Angles(0,0,math.pi/2);planet.CastShadow=false
  end
 elseif kind=="NeonTile" then
  local g,pw,ph=canvas("NeonTileFloor",10)
  gridLines(g,pw,ph,31/12,19.4/8,Color3.fromRGB(30,28,40),1)
  -- Three real neon strips keep their glow (and go dark in a BLACKOUT).
  for _,z in {za+.35,zb-.35,(za+zb)/2} do
   local p=part(folder,"NeonStrip",Vector3.new(w,.04,.08),pos((xa+xb)/2,z)+Vector3.new(0,.08,0),z==(za+zb)/2 and col(f.Glow) or Color3.fromRGB(232,105,255),Enum.Material.Neon);p:SetAttribute("PowerGlow",true);p.CastShadow=false
  end
 elseif kind=="Stone" and main then
  -- Stepping-stone path through the aisle, pebble borders along the side walls.
  for i,o in {{-12,-7},{-9.6,-6.2},{-7,-6.9},{-4.4,-6.1},{-1.8,-6.8},{.8,-6.1},{3.4,-6.8},{6,-6.1},{8.6,-6.9},{11.2,-6.2}} do
   local s=part(folder,"SteppingStone",Vector3.new(1.9-(i%3)*.2,.08,1.4),pos(o[1],o[2])+Vector3.new(0,.07,0),Color3.fromRGB(84,88,82):Lerp(Color3.fromRGB(110,112,104),(i%3)/2),Enum.Material.Slate)
   local sm=Instance.new("SpecialMesh");sm.MeshType=Enum.MeshType.Sphere;sm.Scale=Vector3.new(1,.4,1);sm.Parent=s;s.CastShadow=false
  end
  for _,x in {xa+.45,xb-.45} do local p=part(folder,"PebbleBorder",Vector3.new(.8,.05,d-.4),pos(x,(za+zb)/2)+Vector3.new(0,.055,0),Color3.fromRGB(176,170,156),Enum.Material.Pebble);p.CastShadow=false end
  local moss=part(folder,"MossEdge",Vector3.new(w-1.8,.05,.35),pos((xa+xb)/2,zb-.25)+Vector3.new(0,.055,0),Color3.fromRGB(86,128,70),Enum.Material.Grass);moss.CastShadow=false
 elseif kind=="Rug" and main then
  local rug=part(folder,"RoundRug",Vector3.new(.05,8.4,8.4),pos((xa+xb)/2,-4.2)+Vector3.new(0,.06,0),Color3.fromRGB(176,92,64),Enum.Material.Fabric);rug.Shape=Enum.PartType.Cylinder;rug.CFrame=CFrame.new(rug.Position)*CFrame.Angles(0,0,math.pi/2);rug.CastShadow=false
  for k,colr in {Color3.fromRGB(236,214,170),Color3.fromRGB(150,70,52),Color3.fromRGB(236,214,170)} do
   local ring=part(folder,"RugRing",Vector3.new(.06,8.4-k*1.9,8.4-k*1.9),rug.Position+Vector3.new(0,.005*k,0),colr,Enum.Material.Fabric);ring.Shape=Enum.PartType.Cylinder;ring.CFrame=CFrame.new(ring.Position)*CFrame.Angles(0,0,math.pi/2);ring.CastShadow=false
  end
 elseif kind=="Plaid" and main then
  local rug=part(folder,"PlaidRug",Vector3.new(6,.04,16),pos((xa+xb)/2,-4.6)+Vector3.new(0,.05,0),Color3.fromRGB(170,36,44),Enum.Material.Fabric)
  rug.CFrame=CFrame.new(rug.Position)*CFrame.Angles(0,math.pi/2,0);rug.CastShadow=false -- turned so the GUI is 16 wide (see canvas)
  local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Top;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=12;g.Parent=rug
  local green,cream=Color3.fromRGB(34,92,60),Color3.fromRGB(236,230,214)
  for k=-3,3 do rect(g,0,36+k*9.6-1.7,192,3.4,k%2==0 and green or cream) end
  for k=-7,7 do rect(g,96+k*12.6-1.7,0,3.4,72,k%2==0 and green or cream) end
  rect(g,0,0,192,2,cream);rect(g,0,70,192,2,cream)
 end
end
function R.BuildDiningFloor(model,themeId)
 local dining=model:FindFirstChild("DiningExpansion")
 local floor=model:FindFirstChild("ShopFloor")
 local expanded=dining and dining:FindFirstChild("ExpandedFloor")
 if not dining or not floor or not expanded then return end
 local old=dining:FindFirstChild("DiningFloorFinish");if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="DiningFloorFinish";folder.Parent=dining
 local f=Catalog.Finish(themeId)
 local top=floor.Position.Y+floor.Size.Y/2+.03
 local depth=19.4
 local z0=floor.Position.Z-.25-depth/2
 -- The main finish spans 31 studs and leaves a half-stud structural border. Start at that
 -- visible edge, then retain the same half-stud border at the far side of the expansion.
 local x0=floor.Position.X+15.5
 local x1=x0+expanded.Size.X
 if f.Checker then
  local tileWidth,tileDepth=31/12,depth/8
  local x=x0;local column=12
  while x<x1-.001 do
   local width=math.min(tileWidth,x1-x)
   for row=0,7 do
    part(folder,"DiningFloorTile",Vector3.new(width,.06,tileDepth),Vector3.new(x+width/2,top,z0+tileDepth*(row+.5)),(column+row)%2==0 and col(f.FloorColor) or col(f.Checker),Enum.Material.CeramicTiles)
   end
   x+=width;column+=1
  end
 else
  part(folder,"DiningFloorFinish",Vector3.new(expanded.Size.X,.06,depth),Vector3.new((x0+x1)/2,top,floor.Position.Z-.25),col(f.FloorColor),Enum.Material[f.Floor])
  floorPattern(folder,f,function(x,z) return Vector3.new(x,top-.03,z) end,x0,x1,z0,z0+depth,false)
 end
end
function R.BuildMenu(model,themeId,parent)
 local skin=Catalog.Menu(themeId)
 local floor=model.ShopFloor
 local origin=floor.Position+Vector3.new(0,floor.Size.Y/2,0)
 local board=part(parent,"ThemedFoodMenu",Vector3.new(11.5,3.1,.16),origin+Vector3.new(-1,8.4,9.42),col(skin.Background))
 board:SetAttribute("ThemeId",themeId or "")
 local gui=Instance.new("SurfaceGui");gui.Name="FoodMenu";gui.LightInfluence=0;gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(960,300);gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize;gui.Parent=board
 local font=Enum.Font[skin.Font] or Enum.Font.GothamBold
 local function textLabel(p,name,value,x,y,w,h,color,size)
  local t=Instance.new("TextLabel");t.Name=name;t.BackgroundTransparency=1;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h);t.Text=value;t.TextColor3=color;t.Font=font;t.TextSize=size;t.TextScaled=true;t.Parent=p;return t
 end
 textLabel(gui,"MenuTitle",skin.Title,24,8,912,42,col(skin.Accent),30)
 local foodIds=Recipes.MenuForModel(model,themeId)
 -- Cards mirror the physical station line as seen from the dining side (F E D C B A, Station A on the right).
 -- Stations A-C share one row; once D-F unlock they take the row above so the board reads F..A left to right.
 local function cardCell(i,food)
  local s=Recipes.CookingSlot(food) or i
  return 2-((s-1)%3),(#foodIds>3 and s<=3) and 1 or 0
 end
 for i,food in foodIds do
  local column,row=cardCell(i,food)
  local card=Instance.new("Frame");card.Name=food;card.Position=UDim2.fromOffset(20+column*314,54+row*120);card.Size=UDim2.fromOffset(292,114);card.BackgroundColor3=col(skin.Background):Lerp(col(skin.Text),.08);card.BorderSizePixel=0;card.Parent=gui
  local corners=Instance.new("UICorner");corners.CornerRadius=UDim.new(0,skin.Radius);corners.Parent=card
  -- Display the actual dish geometry in a recessed menu display, rather than a separate drawing.
  local recipe=Recipes.Get(food)
  local miniature=FoodFactory.Build(recipe,board,"MenuDish_"..food)
  miniature:PivotTo(CFrame.Angles(0,math.pi,0)*CFrame.lookAt(Vector3.new(1,.7,-1),Vector3.zero).Rotation:Inverse())
  local bounds,size=miniature:GetBoundingBox()
  miniature:ScaleTo(math.min(.65/size.X,.48/size.Y,.45/size.Z))
  bounds,size=miniature:GetBoundingBox()
  local pixelX=20+column*314+146
  local pixelY=54+row*120+35
  local center=board.CFrame:PointToWorldSpace(Vector3.new((.5-pixelX/960)*board.Size.X,(.5-pixelY/300)*board.Size.Y,-board.Size.Z/2-size.Z/2-.025))
  miniature:PivotTo(CFrame.new(center-bounds.Position)*miniature:GetPivot())
  miniature:SetAttribute("DisplayRecipe",food)
  local lamp=part(board,"MenuDisplayLight_"..i,Vector3.new(.05,.05,.05),center+Vector3.new(0,.35,-1.1),Color3.new(1,1,1));lamp.Transparency=1
  local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,241,222);light.Brightness=2;light.Range=2.3;light.Shadows=false;light.Parent=lamp
  textLabel(card,"DishName",recipe.Name,10,64,272,26,col(skin.Text),25)
  textLabel(card,"BaseDish","$"..Recipes.Price(food).."  •  MADE TO ORDER",10,91,272,16,col(skin.Accent),16)
 end
 return board
end
-- Shop architecture finish for every theme (default and legacy colour themes included): tiled kitchen floor,
-- backsplash and pantry shelf, wainscot, track lights, stone counter with LED, pendants, exterior cladding,
-- fascia, wall lamps and planters, then the theme's own props. Food models are never touched here.
-- Coordinates are relative to the shop floor top: walls at x=±16, open front at z=-10, back wall at z=10,
-- roof underside at y=11, street pavement at y=-1. Everything is decorative (no collision/query).
local function buildFinish(model,themeId,parent,at,wallTaken)
 local f=Catalog.Finish(themeId)
 local folder=Instance.new("Folder");folder.Name="ShopFinish";folder.Parent=parent
 local live=folder:IsDescendantOf(workspace) -- animate only real shops, not shop-card thumbnails
 local trim,glow,light,facade=col(f.Trim),col(f.Glow),col(f.Light),col(f.FacadeColor)
 local metal,neon,wood=Enum.Material.Metal,Enum.Material.Neon,Enum.Material.Wood
 local dark=Color3.fromRGB(30,31,34)
 -- The dining expansion removes the right wall; finish on that wall hides with it (ShopService refreshExpansion).
 local rightWall=model:FindFirstChild("RightWall")
 local expanded=rightWall and rightWall.Transparency>=1
 local function right(p) p:SetAttribute("RightWallFinish",true);if expanded then p.Transparency=1 end;return p end
 local function small(p) p.CastShadow=false;return p end
 -- PowerGlow parts go dark during a BLACKOUT (MidnightGameplay storefront loop).
 local function lit(p) p:SetAttribute("PowerGlow",true);return small(p) end
 local function each(list,fn) for _,p in list do fn(p) end;return list end

 -- Kitchen floor, street-side floor nosing.
 if f.Checker then
  local nx,nz=12,8;local w,d=31/nx,19.4/nz
  for i=0,nx-1 do for j=0,nz-1 do
   part(folder,"FloorTile",Vector3.new(w,.06,d),at(-15.5+w*(i+.5),.03,-9.95+d*(j+.5)),(i+j)%2==0 and col(f.FloorColor) or col(f.Checker),Enum.Material.CeramicTiles)
  end end
 else
  part(folder,"FloorFinish",Vector3.new(31,.06,19.4),at(0,.03,-.25),col(f.FloorColor),Enum.Material[f.Floor])
  floorPattern(folder,f,function(x,z) return at(x,0,z) end,-15.5,15.5,-9.95,9.45,true)
 end
 part(folder,"FloorNosing",Vector3.new(33.1,1.02,.12),at(0,-.49,-10.07),Color3.fromRGB(44,45,48),Enum.Material.Slate)

 -- Back wall: tiled backsplash behind the cooking line and a steel pantry shelf under the menu board.
 part(folder,"BacksplashTile",Vector3.new(26.3,6.4,.05),at(-2.35,3.2,9.47),col(f.Tile),Enum.Material.CeramicTiles)
 part(folder,"WallShelf",Vector3.new(26,.12,.75),at(-2.5,6.56,9.12),trim,metal)
 for _,x in {-14.6,-9.5,5.5,10.3} do small(part(folder,"ShelfBracket",Vector3.new(.1,.45,.6),at(x,6.28,9.17),trim,metal)) end
 -- Shelf props stay clear of the menu board (x -6.75..4.75) and below 7.7.
 for i=0,3 do small(upright(folder,"PlateStack",.07,1.1,at(-14.2,6.66+i*.08,9.1),Color3.fromRGB(242,240,234))) end
 for i,c in {{214,170,90},{170,60,40},{232,220,190}} do
  local x=-12.6+i*.75
  local jar=small(upright(folder,"PantryJar",.9,.55,at(x,7.07,9.1),Color3.fromRGB(220,232,236),Enum.Material.Glass));jar.Transparency=.45
  small(upright(folder,"JarContents",.55,.46,at(x,6.92,9.1),col(c)))
  small(upright(folder,"JarLid",.1,.58,at(x,7.57,9.1),trim,metal))
 end
 small(upright(folder,"CopperPot",.7,1.1,at(-8.6,6.97,9.1),Color3.fromRGB(184,110,70),metal))
 small(upright(folder,"PotLid",.08,1.12,at(-8.6,7.36,9.1),Color3.fromRGB(196,126,86),metal))
 for i=0,2 do small(upright(folder,"BowlStack",.16,.8-i*.06,at(6.2,6.7+i*.16,9.1),Color3.fromRGB(240,238,232))) end
 local board=small(part(folder,"CuttingBoard",Vector3.new(1.3,1.2,.1),at(7.6,7.22,9.36),Color3.fromRGB(176,128,76),wood));board.CFrame*=CFrame.Angles(math.rad(-8),0,0)
 for i,c in {{60,36,24},{200,50,40},{214,180,70}} do
  local x=8.55+i*.45
  small(upright(folder,"SauceBottle",.9,.32,at(x,7.07,9.1),col(c),Enum.Material.Glass))
  small(upright(folder,"BottleCap",.14,.18,at(x,7.59,9.1),Color3.fromRGB(240,240,236)))
 end

 -- Side walls: wainscot, chair rail, skirting and wall sconces.
 for _,side in {-1,1} do
  local pieces={
   part(folder,"Wainscot",Vector3.new(.06,3.4,19.4),at(side*15.47,1.7,-.25),col(f.WainscotColor),Enum.Material[f.Wainscot]),
   part(folder,"ChairRail",Vector3.new(.16,.16,19.4),at(side*15.42,3.44,-.25),trim,metal),
   part(folder,"Skirting",Vector3.new(.1,.3,19.4),at(side*15.44,.2,-.25),dark,metal)}
  for _,z in {-6,6} do
   table.insert(pieces,small(part(folder,"SconcePlate",Vector3.new(.08,.9,.45),at(side*15.45,7.4,z),trim,metal)))
   table.insert(pieces,lit(part(folder,"SconceShade",Vector3.new(.4,.55,.55),at(side*15.22,7.4,z),light,neon)))
  end
  if side==1 then each(pieces,right) end
 end

 -- Ceiling track lights.
 for _,z in {-4.5,3.5} do
  small(part(folder,"TrackRail",Vector3.new(29,.12,.16),at(0,10.88,z),trim,metal))
  for x=-12,12,6 do
   small(part(folder,"TrackStem",Vector3.new(.08,.3,.08),at(x,10.68,z),trim,metal))
   small(upright(folder,"TrackSpot",.7,.42,at(x,10.2,z),trim,metal))
   lit(upright(folder,"SpotLens",.04,.34,at(x,9.84,z),light,neon))
  end
 end

 -- Service counter: stone top with metal edge, clad front, recessed kick plate and LED under the overhang.
 part(folder,"CounterStone",Vector3.new(24.04,.06,3.04),at(0,3.38,-9),col(f.Stone),Enum.Material[f.StoneMaterial])
 part(folder,"CounterEdge",Vector3.new(24.06,.34,.05),at(0,3.2,-10.525),trim,metal)
 part(folder,"CounterFront",Vector3.new(23.02,2.55,.06),at(0,1.73,-10.03),col(f.FrontColor),Enum.Material[f.Front])
 part(folder,"CounterKick",Vector3.new(23.02,.45,.1),at(0,.23,-10.05),Color3.fromRGB(26,27,30),metal)
 lit(part(folder,"CounterLED",Vector3.new(22.6,.06,.06),at(0,2.98,-10.44),glow,neon))
 if f.Slats=="Wood" then
  for i=0,30 do small(part(folder,"CounterBatten",Vector3.new(.2,2.5,.08),at(-11.1+i*.74,1.75,-10.1),col(f.FrontColor):Lerp(Color3.new(),.3),wood)) end
 elseif f.Slats=="Bamboo" then
  for i=0,40 do small(upright(folder,"BambooCane",2.4,.42,at(-11.1+i*.555,1.73,-10.27),Color3.fromRGB(176,150,86):Lerp(Color3.fromRGB(138,120,64),(i%3)/2),wood)) end
 end
 -- Pendant lights over the counter (ShopLight so BLACKOUT/SHADOW control them too).
 for _,x in {-7.5,0,7.5} do
  small(part(folder,"PendantCord",Vector3.new(.05,1.5,.05),at(x,10.25,-8.4),trim))
  small(upright(folder,"PendantShade",.75,1.15,at(x,9.15,-8.4),trim,metal))
  local bulb=lit(ball(folder,"PendantBulb",Vector3.new(.4,.4,.4),at(x,8.7,-8.4),light,neon))
  local l=Instance.new("PointLight");l.Name="ShopLight";l.Color=light;l.Brightness=.75;l.Range=9;l.Shadows=false;l.Parent=bulb
 end

 -- Exterior: side cladding (shop + backroom), plinth, coping, front end caps, wall lamps, corner planters.
 for _,side in {-1,1} do
  for _,seg in {{0,20.1},{23.5,27.05}} do
   local pieces={
    part(folder,"FacadeCladding",Vector3.new(.08,11.1,seg[2]),at(side*16.54,5.35,seg[1]),facade,Enum.Material[f.Facade]),
    part(folder,"FacadePlinth",Vector3.new(.2,.85,seg[2]),at(side*16.6,-.58,seg[1]),Color3.fromRGB(42,43,46),Enum.Material.Slate),
    small(part(folder,"FacadeCap",Vector3.new(.22,.2,seg[2]),at(side*16.61,10.85,seg[1]),trim,metal))}
   if side==1 and seg[1]==0 then each(pieces,right) end
  end
  local cap=part(folder,"FacadeEnd",Vector3.new(1.2,11,.1),at(side*16,5.5,-10.07),facade:Lerp(trim,.3),Enum.Material[f.Facade])
  if side==1 then right(cap) end
  for _,z in {-5,4,17,29} do
   local lamp={small(part(folder,"WallLampPlate",Vector3.new(.1,.8,.4),at(side*16.63,7.6,z),trim,metal)),lit(part(folder,"WallLamp",Vector3.new(.3,.5,.3),at(side*16.82,7.6,z),light,neon))}
   if side==1 and z<10 then each(lamp,right) end
  end
  local px=side*17.45
  local planter={part(folder,"Planter",Vector3.new(1.5,1.3,1.5),at(px,-.35,-9.2),facade:Lerp(dark,.5),Enum.Material.Concrete),
   small(part(folder,"PlanterSoil",Vector3.new(1.3,.08,1.3),at(px,.32,-9.2),Color3.fromRGB(58,42,30),Enum.Material.Ground))}
  for i,o in {Vector3.new(0,.95,0),Vector3.new(-.35,.7,.3),Vector3.new(.35,.75,-.3)} do
   table.insert(planter,small(ball(folder,"PlanterShrub",Vector3.one*(1.15-i*.12),at(px,0,-9.2)+o,Color3.fromRGB(58,112,62),Enum.Material.Grass)))
  end
  if side==1 then each(planter,right) end
 end
 part(folder,"RoofFascia",Vector3.new(35.12,1.1,.08),at(0,11.5,-11.54),trim,metal)
 for _,side in {-1,1} do
  local p=part(folder,"RoofFasciaSide",Vector3.new(.08,1.1,23.1),at(side*17.54,11.5,0),trim,metal)
  if side==1 then right(p) end
 end
 small(part(folder,"Soffit",Vector3.new(35,.05,1.45),at(0,10.97,-10.77),col(f.Soffit),Enum.Material.WoodPlanks))

 -- Theme props. Free zones: back wall x -15.5..-7.2 and 5.2..10.6 above y 7.7 (menu board sits between),
 -- side walls around z=0 above the chair rail, hanging line at z=-6.3, roof fascia, front end caps.
 local accent=glow
 local function hang(x,z,bottom) small(part(folder,"HangingCord",Vector3.new(.04,11-bottom,.04),at(x,(11+bottom)/2,z),dark)) end
 local function sideItem(fn) for _,side in {-1,1} do local made=fn(side);if side==1 and made then each(made,right) end end end
 if themeId=="japan_night" then
  local timber,char=Color3.fromRGB(150,104,62),Color3.fromRGB(34,26,22)
  -- Noren curtain under the awning root, lanterns at the street corners.
  small(part(folder,"NorenRod",Vector3.new(23,.12,.12),at(0,7.5,-10.62),timber,wood))
  for i=0,5 do
   local x=-9.5+i*3.8
   small(part(folder,"Noren",Vector3.new(3.6,1.35,.05),at(x,6.8,-10.64),Color3.fromRGB(30,40,66),Enum.Material.Fabric))
   small(part(folder,"NorenBand",Vector3.new(3.6,.12,.06),at(x,6.3,-10.64),Color3.fromRGB(236,230,214),Enum.Material.Fabric))
  end
  for _,side in {-1,1} do
   local c=at(side*15.9,6.1,-11)
   small(part(folder,"LanternCord",Vector3.new(.05,4.1,.05),c+Vector3.new(0,2.85,0),char))
   lit(ball(folder,"Chochin",Vector3.new(1.1,1.55,1.1),c,Color3.fromRGB(190,40,30),neon))
   for _,y in {-.8,.8} do small(upright(folder,"ChochinCap",.18,.7,c+Vector3.new(0,y,0),char)) end
  end
  for _,x in {-10.5,-3.5,3.5,10.5} do
   hang(x,-6.3,9.85)
   lit(ball(folder,"PaperLantern",Vector3.new(.9,1.2,.9),at(x,9.25,-6.3),Color3.fromRGB(246,232,204),neon))
   for _,y in {-.58,.58} do small(upright(folder,"LanternCap",.12,.5,at(x,9.25+y,-6.3),char)) end
  end
  -- Shoji/kumiko panel and a wooden RAMEN plaque on the back wall.
  -- Left-zone props sit above the reputation plaque (Experience CareerDisplay, x -14..-9, y 8.3..9.3).
  local cx,cy=-11.3,10.15
  part(folder,"ShojiPaper",Vector3.new(6,1.3,.06),at(cx,cy,9.45),Color3.fromRGB(244,232,206))
  for _,dx in {-3,3} do small(part(folder,"KumikoFrame",Vector3.new(.16,1.42,.12),at(cx+dx,cy,9.38),char,wood)) end
  for _,dy in {-.65,.65} do small(part(folder,"KumikoFrame",Vector3.new(6.16,.16,.12),at(cx,cy+dy,9.38),char,wood)) end
  for i=1,5 do small(part(folder,"KumikoBar",Vector3.new(.06,1.3,.08),at(cx-3+i,cy,9.4),timber,wood)) end
  small(part(folder,"KumikoBar",Vector3.new(6,.06,.08),at(cx,cy,9.4),timber,wood))
  local plaque=glowSign(folder,"RamenPlaque","RAMEN",at(8,9.1,9.4),Vector2.new(4.4,1.4),Color3.fromRGB(255,226,170),Enum.Font.Antique)
  plaque.Color=Color3.fromRGB(96,62,38);plaque.Material=wood
  sideItem(function(side)
   return {small(part(folder,"ScrollPaper",Vector3.new(.04,3,1.3),at(side*15.44,6.9,0),Color3.fromRGB(236,226,200))),
    small(part(folder,"ScrollRod",Vector3.new(.1,.1,1.5),at(side*15.4,8.45,0),char,wood)),
    small(part(folder,"ScrollRod",Vector3.new(.1,.1,1.5),at(side*15.4,5.35,0),char,wood)),
    small(part(folder,"ScrollInk",Vector3.new(.05,1.8,.12),at(side*15.42,7,0),char))}
  end)
 elseif themeId=="neon_bangkok" then
  local pink=Color3.fromRGB(232,105,255)
  for side,text in {[-1]="E\nA\nT",[1]="2\n4\nH"} do
   local color=side<0 and accent or pink
   local made={glowSign(folder,"BladeSign",text,at(side*16.3,3.45,-10.3),Vector2.new(1.05,4),color)} -- below the awning, outside the corner column
   for _,bar in {{Vector3.new(1.15,.08,.08),Vector3.new(0,2.05,0)},{Vector3.new(1.15,.08,.08),Vector3.new(0,-2.05,0)},{Vector3.new(.08,4.1,.08),Vector3.new(-.56,0,0)},{Vector3.new(.08,4.1,.08),Vector3.new(.56,0,0)}} do
    table.insert(made,lit(part(folder,"BladeNeon",bar[1],at(side*16.3,3.45,-10.38)+bar[2],color,neon)))
   end
   if side==1 then each(made,right) end
  end
  lit(part(folder,"NeonFascia",Vector3.new(35,.1,.1),at(0,10.98,-11.62),accent,neon))
  lit(part(folder,"NeonFascia",Vector3.new(35,.1,.1),at(0,10.78,-11.62),pink,neon))
  for i=-2,2 do
   for _,dx in {-1.3,1.3} do hang(i*5+dx,-6.3,9.6) end
   lit(part(folder,"NeonTube",Vector3.new(2.8,.14,.14),at(i*5,9.6,-6.3),i%2==0 and accent or pink,neon))
  end
  local left=glowSign(folder,"NeonWallSign","NEON BITES",at(-11.3,10.15,9.4),Vector2.new(6.4,1.3),accent,Enum.Font.SciFi)
  local rightSign=glowSign(folder,"NeonWallSign","BKK",at(7.9,9.3,9.4),Vector2.new(4.4,1.6),pink,Enum.Font.SciFi)
  for _,s in {left,rightSign} do s.Color=Color3.fromRGB(14,12,26) end
  sideItem(function(side) return {lit(part(folder,"RailNeon",Vector3.new(.06,.06,19.2),at(side*15.36,3.56,-.25),side<0 and accent or pink,neon))} end)
 elseif themeId=="cozy_cafe" then
  local oak=Color3.fromRGB(150,104,66)
  small(part(folder,"CafeShelf",Vector3.new(7,.14,.75),at(-11.3,9.55,9.12),oak,wood))
  for _,x in {-14.3,-8.3} do small(part(folder,"CafeShelfBracket",Vector3.new(.08,.35,.5),at(x,9.32,9.2),Color3.fromRGB(30,30,32),metal)) end
  for i,c in {{236,228,214},{86,120,140},{196,98,74}} do
   local x=-14.4+i*.95
   small(upright(folder,"Mug",.55,.5,at(x,9.9,9.1),col(c),Enum.Material.SmoothPlastic))
   small(part(folder,"MugHandle",Vector3.new(.08,.3,.12),at(x+.3,9.9,9.1),col(c)))
  end
  for i,c in {{120,70,50},{60,90,120},{170,140,70},{90,60,90},{70,110,80}} do small(part(folder,"Book",Vector3.new(.25,1-i%2*.15,.6),at(-11.4+i*.3,10.12-i%2*.07,9.1),col(c))) end
  for _,x in {-9.2,-8} do
   small(upright(folder,"PlantPot",.5,.55,at(x,9.87,9.1),Color3.fromRGB(196,120,80)))
   small(ball(folder,"PlantLeaves",Vector3.new(.8,.7,.8),at(x,10.38,9.1),Color3.fromRGB(70,128,72),Enum.Material.Grass))
  end
  local chalk=sign(folder,"Chalkboard","FRESH COFFEE\nHOMEMADE TEA",at(7.9,9.1,9.4),Vector2.new(4.4,2.2),Color3.fromRGB(240,236,226))
  chalk.Color=Color3.fromRGB(38,46,42);chalk:FindFirstChildOfClass("SurfaceGui").TextLabel.Font=Enum.Font.PermanentMarker
  for _,bar in {{Vector3.new(4.6,.15,.12),Vector3.new(0,1.15,0)},{Vector3.new(4.6,.15,.12),Vector3.new(0,-1.15,0)},{Vector3.new(.15,2.4,.12),Vector3.new(-2.25,0,0)},{Vector3.new(.15,2.4,.12),Vector3.new(2.25,0,0)}} do
   small(part(folder,"ChalkFrame",bar[1],at(7.9,9.1,9.36)+bar[2],oak,wood))
  end
  sideItem(function(side)
   local made={}
   for i,z in {-1.5,2.5} do
    table.insert(made,small(part(folder,"PictureFrame",Vector3.new(.08,2.2,1.8),at(side*15.45,6.6,z),Color3.fromRGB(40,34,30),wood)))
    table.insert(made,small(part(folder,"PictureCanvas",Vector3.new(.04,1.9,1.5),at(side*15.4,6.6,z),i==1 and Color3.fromRGB(214,170,110) or Color3.fromRGB(120,150,160))))
   end
   return made
  end)
  for x=-16.6,16.6,1.66 do lit(ball(folder,"CafeBulb",Vector3.new(.32,.32,.32),at(x,10.75-math.abs(math.sin(x/3.3))*.25,-11.66),Color3.fromRGB(255,206,140),neon)) end
 elseif themeId=="halloween" then
  local orange,purple=Color3.fromRGB(232,118,30),Color3.fromRGB(150,70,255)
  for _,side in {-1,1} do
   for n,p in {{side*17.45,-11.1,1.35},{side*18.75,-10.6,1}} do
    local c=at(p[1],-1+p[3]*.4,p[2])
    small(ball(folder,"Pumpkin",Vector3.new(p[3]*1.3,p[3]*.85,p[3]*1.3),c,orange,Enum.Material.SmoothPlastic))
    small(upright(folder,"PumpkinStem",.3*p[3],.18*p[3],c+Vector3.new(0,.5*p[3],0),Color3.fromRGB(86,92,40)))
    if n==1 then
     local face=c+Vector3.new(0,0,-.62*p[3])
     for _,dx in {-.27,.27} do lit(part(folder,"PumpkinEye",Vector3.new(.22,.2,.05),face+Vector3.new(dx,.12,0),Color3.fromRGB(255,214,90),neon)) end
     lit(part(folder,"PumpkinMouth",Vector3.new(.6,.11,.05),face+Vector3.new(0,-.2,.02),Color3.fromRGB(255,214,90),neon))
    end
   end
   for _,seg in {{0,20.1},{23.5,27.05}} do
    local strip=lit(part(folder,"Uplight",Vector3.new(.08,.08,seg[2]),at(side*16.72,-.12,seg[1]),purple,neon))
    if side==1 and seg[1]==0 then right(strip) end
   end
   local web={}
   for i=0,3 do
    local a=math.rad(-90+i*30)
    local p=small(part(folder,"Cobweb",Vector3.new(.03,2.2,.03),at(side*15.4,10.9,9.4)+Vector3.new(-side*math.cos(a)*1.1,math.sin(a)*1.1,0),Color3.fromRGB(226,226,232)))
    p.CFrame=CFrame.new(p.Position)*CFrame.Angles(0,0,side*(math.pi/2-a));table.insert(web,p)
   end
   for _,r in {.7,1.4} do table.insert(web,small(part(folder,"Cobweb",Vector3.new(r*1.3,.03,.03),at(side*15.4-side*r*.45,10.9-r*.6,9.4),Color3.fromRGB(226,226,232)))) end
   if side==1 then each(web,right) end
  end
  for i=-2,2 do
   local y=9.5+(i%2)*.4;local c=at(i*5,y,-6.3)
   hang(i*5,-6.3,y+.2)
   small(ball(folder,"BatBody",Vector3.new(.35,.45,.3),c,Color3.fromRGB(22,20,26)))
   for _,s in {-1,1} do local wing=small(part(folder,"BatWing",Vector3.new(.9,.05,.4),c+Vector3.new(s*.5,.08,0),Color3.fromRGB(28,24,34)));wing.CFrame=CFrame.new(wing.Position)*CFrame.Angles(0,0,math.rad(-s*20)) end
  end
  for _,x in {-13.6,-11.3,-9} do
   local portrait=at(x,10.15,9.42)
   part(folder,"PortraitFrame",Vector3.new(1.9,1.3,.1),portrait,Color3.fromRGB(110,78,36),wood)
   part(folder,"PortraitCanvas",Vector3.new(1.55,.98,.05),portrait+Vector3.new(0,0,-.06),Color3.fromRGB(36,30,44))
   for _,dx in {-.25,.25} do lit(ball(folder,"PortraitEye",Vector3.new(.14,.14,.14),portrait+Vector3.new(dx,.1,-.1),Color3.fromRGB(255,214,90),neon)) end
  end
  for _,x in {6.5,9.3} do
   small(part(folder,"CandleSconce",Vector3.new(.6,.12,.4),at(x,8.5,9.28),Color3.fromRGB(60,56,52),metal))
   small(upright(folder,"Candle",.9,.3,at(x,9.01,9.28),Color3.fromRGB(240,232,214)))
   lit(ball(folder,"CandleFlame",Vector3.new(.16,.3,.16),at(x,9.62,9.28),Color3.fromRGB(255,170,60),neon))
  end
 elseif themeId=="christmas" then
  local colors={Color3.fromRGB(242,70,70),Color3.fromRGB(80,210,110),Color3.fromRGB(255,206,80),Color3.fromRGB(90,160,255)}
  small(part(folder,"LightWire",Vector3.new(34.4,.04,.04),at(0,10.85,-11.66),Color3.fromRGB(30,50,36)))
  for i=0,26 do lit(ball(folder,"FestiveBulb",Vector3.new(.3,.3,.3),at(-16.9+i*1.3,10.68,-11.66),colors[i%4+1],neon)) end
  local green=Color3.fromRGB(38,110,62)
  for _,side in {-1,1} do
   local wreath=ring(folder,"Wreath",CFrame.new(at(side*16,7.2,-10.26)),.5,.34,green,Enum.Material.Grass,10)
   table.insert(wreath,small(part(folder,"WreathBow",Vector3.new(.5,.3,.08),at(side*16,6.7,-10.46),colors[1])))
   if side==1 then each(wreath,right) end
  end
  ring(folder,"Wreath",CFrame.new(at(8,9.1,9.36)),1,.42,green,Enum.Material.Grass,14)
  small(part(folder,"WreathBow",Vector3.new(.8,.45,.1),at(8,8.1,9.1),colors[1]))
  for i=0,6 do lit(ball(folder,"WreathBerry",Vector3.new(.16,.16,.16),at(8+math.cos(i)*1,9.1+math.sin(i)*1,9.08),colors[i%4+1],neon)) end
  small(cylinder(folder,"WallGarland",7.4,.32,CFrame.new(at(-11.3,10.7,9.25)),green,Enum.Material.Grass))
  for i=0,8 do lit(ball(folder,"GarlandBulb",Vector3.new(.18,.18,.18),at(-14.8+i*.88,10.55,9.08),colors[i%4+1],neon)) end
  for i,x in {-13.5,-11.3,-9.1} do
   local c=at(x,10.0,9.32)
   small(part(folder,"StockingLeg",Vector3.new(.55,1.1,.14),c,i==2 and green or colors[1],Enum.Material.Fabric))
   small(part(folder,"StockingFoot",Vector3.new(.85,.4,.14),c+Vector3.new(.15,-.55,0),i==2 and green or colors[1],Enum.Material.Fabric))
   small(part(folder,"StockingCuff",Vector3.new(.62,.28,.16),c+Vector3.new(0,.6,0),Color3.fromRGB(244,242,236),Enum.Material.Fabric))
  end
  small(cylinder(folder,"CounterGarland",23,.32,CFrame.new(at(0,2.72,-10.25)),green,Enum.Material.Grass))
  for _,x in {-9,-3,3,9} do small(part(folder,"GarlandBow",Vector3.new(.55,.35,.1),at(x,2.72,-10.44),colors[1])) end
  local base=at(-19.5,-1,-1)
  small(upright(folder,"TreePot",1,1.3,base+Vector3.new(0,.5,0),Color3.fromRGB(150,40,40)))
  for i=0,5 do small(upright(folder,"TreeTier",.6,3.3-i*.5,base+Vector3.new(0,1.3+i*.55,0),green:Lerp(Color3.fromRGB(60,140,80),i/8),Enum.Material.Grass)) end
  for i=0,11 do
   local tier=i%5;local a=i*2.4;local r=(3.3-tier*.5)/2
   lit(ball(folder,"Ornament",Vector3.new(.24,.24,.24),base+Vector3.new(math.cos(a)*r,1.1+tier*.55,math.sin(a)*r),colors[i%4+1],neon))
  end
  local star=lit(part(folder,"TreeStar",Vector3.new(.45,.45,.12),base+Vector3.new(0,4.85,0),colors[3],neon));star.Rotation=Vector3.new(0,0,45)
 elseif themeId=="retro_diner" then
  local chrome=col(f.Trim)
  local diner=glowSign(folder,"DinerSign","DINER",at(-11.3,10.15,9.4),Vector2.new(6.2,1.2),Color3.fromRGB(255,82,98),Enum.Font.Cartoon)
  diner.Color=Color3.fromRGB(22,22,26)
  for _,bar in {{Vector3.new(6.4,.08,.08),Vector3.new(0,.7,0)},{Vector3.new(6.4,.08,.08),Vector3.new(0,-.7,0)},{Vector3.new(.08,1.4,.08),Vector3.new(-3.2,0,0)},{Vector3.new(.08,1.4,.08),Vector3.new(3.2,0,0)}} do
   lit(part(folder,"DinerNeon",bar[1],at(-11.3,10.15,9.32)+bar[2],Color3.fromRGB(110,236,230),neon))
  end
  local clock=at(8,9.1,9.38)
  small(cylinder(folder,"ClockFace",.1,2,CFrame.new(clock)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(246,244,236)))
  ring(folder,"ClockRim",CFrame.new(clock+Vector3.new(0,0,-.05)),1.02,.16,chrome,metal,16)
  each(ring(folder,"ClockNeon",CFrame.new(clock+Vector3.new(0,0,-.02)),1.22,.08,Color3.fromRGB(255,82,98),neon,16),lit)
  for i=0,3 do local tick=small(part(folder,"ClockTick",Vector3.new(.08,.25,.04),clock+Vector3.new(math.sin(i*math.pi/2)*.8,math.cos(i*math.pi/2)*.8,-.07),Color3.fromRGB(30,30,34)));tick.Rotation=Vector3.new(0,0,-i*90) end
  local hour=small(part(folder,"ClockHand",Vector3.new(.08,.5,.04),clock+Vector3.new(.15,.18,-.09),Color3.fromRGB(30,30,34)));hour.Rotation=Vector3.new(0,0,-40)
  local minute=small(part(folder,"ClockHand",Vector3.new(.06,.75,.04),clock+Vector3.new(-.28,.2,-.1),Color3.fromRGB(30,30,34)));minute.Rotation=Vector3.new(0,0,55)
  for side,text in {[-1]="D\nI\nN\nE\nR",[1]="O\nP\nE\nN"} do
   local s=glowSign(folder,"BladeSign",text,at(side*16.25,3.45,-10.3),Vector2.new(.9,4.0),side<0 and Color3.fromRGB(255,82,98) or Color3.fromRGB(110,236,230),Enum.Font.Cartoon) -- below the awning, outside the corner column
   if side==1 then right(s) end
  end
  sideItem(function(side)
   local made={}
   for _,y in {4.9,5.3} do table.insert(made,small(part(folder,"ChromeBand",Vector3.new(.05,.12,19.4),at(side*15.45,y,-.25),chrome,metal))) end
   for _,z in {-2,2} do
    table.insert(made,small(cylinder(folder,"Record",.05,1.6,CFrame.new(at(side*15.43,7.2,z)),Color3.fromRGB(20,20,22))))
    table.insert(made,small(cylinder(folder,"RecordLabel",.06,.55,CFrame.new(at(side*15.43,7.2,z)),Color3.fromRGB(196,40,56))))
   end
   return made
  end)
 elseif themeId=="ocean_breeze" then
  local brass,deep=Color3.fromRGB(190,160,104),Color3.fromRGB(32,96,140)
  sideItem(function(side)
   local made={}
   for _,z in {-2.5,3} do
    local c=at(side*15.43,7.2,z)
    for _,p in ring(folder,"Porthole",CFrame.new(c)*CFrame.Angles(0,math.pi/2,0),.72,.2,brass,metal,14) do table.insert(made,p) end
    local glass=small(cylinder(folder,"PortholeGlass",.05,1.3,CFrame.new(c),deep,Enum.Material.Glass));glass.Transparency=.15;table.insert(made,glass)
   end
   return made
  end)
  ring(folder,"LifeRing",CFrame.new(at(-16,6.4,-10.3)),.55,.3,function(i) return math.floor((i-1)/3)%2==0 and Color3.fromRGB(226,60,52) or Color3.fromRGB(244,244,240) end,Enum.Material.SmoothPlastic,12)
  local wheel=at(8,9.1,9.3)
  ring(folder,"ShipWheel",CFrame.new(wheel),1,.2,Color3.fromRGB(120,78,44),wood,16)
  for i=0,3 do local spoke=small(part(folder,"WheelSpoke",Vector3.new(.12,2.7,.12),wheel,Color3.fromRGB(120,78,44),wood));spoke.Rotation=Vector3.new(0,0,i*45) end
  small(cylinder(folder,"WheelHub",.2,.5,CFrame.new(wheel+Vector3.new(0,0,-.05))*CFrame.Angles(0,math.pi/2,0),brass,metal))
  for _,s in {-1,1} do
   local oar=small(part(folder,"Oar",Vector3.new(5.6,.14,.12),at(-11.6,10.15,9.36),Color3.fromRGB(196,160,110),wood));oar.Rotation=Vector3.new(0,0,s*7)
   local blade=small(part(folder,"OarBlade",Vector3.new(1.3,.5,.1),at(-11.6,10.15,9.32)+Vector3.new(s*3.1,s*.38,0),Color3.fromRGB(236,232,220),wood));blade.Rotation=Vector3.new(0,0,s*7)
  end
  for i,x in {-10.5,-3.5,3.5,10.5} do
   hang(x,-6.3,9.9)
   local float=small(ball(folder,"GlassFloat",Vector3.new(.85,.85,.85),at(x,9.5,-6.3),({Color3.fromRGB(80,200,190),Color3.fromRGB(110,190,120),Color3.fromRGB(70,140,210)})[i%3+1],Enum.Material.Glass));float.Transparency=.25
  end
  small(cylinder(folder,"CounterRope",23,.2,CFrame.new(at(0,2.8,-10.12)),Color3.fromRGB(206,184,140),Enum.Material.Fabric))
 elseif themeId=="bamboo_garden" then
  local cane,leaf=Color3.fromRGB(176,150,86),Color3.fromRGB(96,160,82)
  for _,side in {-1,1} do
   local made={}
   for i,o in {Vector3.new(-.4,0,-.3),Vector3.new(.35,0,-.2),Vector3.new(0,0,.35),Vector3.new(-.2,0,.1)} do
    local h=3.6+i*.4
    table.insert(made,small(upright(folder,"PlanterBamboo",h,.2,at(side*17.45,.3+h/2,-9.2)+o,cane,wood)))
    table.insert(made,small(ball(folder,"BambooLeaves",Vector3.new(1.1,.5,.8),at(side*17.45,.3+h,-9.2)+o,leaf,Enum.Material.Grass)))
   end
   if side==1 then each(made,right) end
  end
  for _,x in {-10.5,-3.5,3.5,10.5} do
   hang(x,-6.3,9.95)
   lit(ball(folder,"RoundPaperLamp",Vector3.new(1.1,1.1,1.1),at(x,9.4,-6.3),Color3.fromRGB(250,240,214),neon))
  end
  for i=0,10 do small(upright(folder,"ScreenCane",1.35,.42,at(-14+i*.55,10.15,9.3),cane:Lerp(Color3.fromRGB(138,120,64),(i%3)/2),wood)) end
  for _,y in {9.75,10.55} do small(part(folder,"ScreenTie",Vector3.new(6.2,.08,.1),at(-11.25,y,9.06),Color3.fromRGB(70,52,32),Enum.Material.Fabric)) end
  small(upright(folder,"HangingPot",.6,.8,at(8,9.9,9.1),Color3.fromRGB(190,120,80)))
  for i=0,5 do local vine=small(part(folder,"Vine",Vector3.new(.12,1.4+i%3*.4,.12),at(7.6+i*.16,9.1-i%3*.2,9.0),leaf,Enum.Material.Grass));vine.Rotation=Vector3.new(0,0,(i-2.5)*6) end
  -- Bamboo groves in the back corners (beside the stations) reaching the ceiling.
  for _,side in {-1,1} do
   local made={}
   for i,o in {{0,0},{.5,.35},{-.3,.55},{.35,-.3},{.65,.75}} do
    local h=9.6-(i%2)*.8
    local base=at(side*(14.9-o[1]),0,8.6-o[2])
    table.insert(made,small(upright(folder,"GroveBamboo",h,.26,base+Vector3.new(0,h/2,0),cane:Lerp(Color3.fromRGB(120,150,70),(i%3)/3),wood)))
    for k=1,4 do table.insert(made,small(part(folder,"GroveNode",Vector3.new(.3,.06,.3),base+Vector3.new(0,k*2.1,0),cane:Lerp(Color3.new(),.25),wood))) end
    for k=0,2 do local leaf=small(ball(folder,"GroveLeaf",Vector3.new(1.3,.2,.45),base+Vector3.new(-side*.5,h-.6-k*1.3,0),leaf,Enum.Material.Grass));leaf.Rotation=Vector3.new(0,k*50,-side*15);table.insert(made,leaf) end
   end
   small(part(folder,"GrovePebbles",Vector3.new(1.6,.08,1.6),at(side*14.6,.07,8.4),Color3.fromRGB(176,170,156),Enum.Material.Pebble))
   if side==1 then each(made,right) end
  end
  -- Shishi-odoshi: a stone basin fed by a bamboo spout, with a rocking bamboo arm (left wall, front of the aisle).
  do
   local b=at(-14.6,0,-4.2)
   small(part(folder,"BasinStones",Vector3.new(1.8,.3,2.4),b+Vector3.new(0,.15,0),Color3.fromRGB(120,124,118),Enum.Material.Slate))
   small(upright(folder,"WaterBasin",.55,1.3,b+Vector3.new(0,.55,0),Color3.fromRGB(140,140,132),Enum.Material.Slate))
   local water=small(upright(folder,"BasinWater",.04,1.1,b+Vector3.new(0,.83,0),Color3.fromRGB(110,180,200),Enum.Material.Glass));water.Transparency=.25
   for _,dz in {-.7,.7} do small(upright(folder,"SpoutPost",1.6,.18,b+Vector3.new(.2,.8,dz),cane,wood)) end
   local spout=small(cylinder(folder,"BambooSpout",1.6,.24,CFrame.new(b+Vector3.new(.2,1.45,0))*CFrame.Angles(0,math.pi/2,math.rad(-18)),cane,wood))
   if live then loop(spout,true,1.6,{CFrame=spout.CFrame*CFrame.Angles(0,0,math.rad(-26))},true,Enum.EasingStyle.Quad,.6) end
   local drip=small(ball(folder,"WaterDrip",Vector3.new(.12,.18,.12),b+Vector3.new(.2,1.0,-.6),Color3.fromRGB(170,220,240),Enum.Material.Glass))
   if live then loop(drip,true,.7,{Position=b+Vector3.new(.2,.86,-.6),Transparency=1},false,Enum.EasingStyle.Quad) end
   for k,o in {{.75,-1.0},{-.8,.9},{.7,1.05}} do small(ball(folder,"BasinRock",Vector3.new(.5,.36,.45),b+Vector3.new(o[1],.38,o[2]),Color3.fromRGB(96+k*10,100+k*8,96),Enum.Material.Slate)) end
  end
  sideItem(function(side)
   return {small(part(folder,"MossPanel",Vector3.new(.08,2.6,4),at(side*15.44,6.8,0),Color3.fromRGB(70,118,58),Enum.Material.Grass)),
    small(part(folder,"MossFrame",Vector3.new(.1,2.9,.15),at(side*15.42,6.8,-2.05),Color3.fromRGB(80,58,36),wood)),
    small(part(folder,"MossFrame",Vector3.new(.1,2.9,.15),at(side*15.42,6.8,2.05),Color3.fromRGB(80,58,36),wood))}
  end)
 elseif themeId=="space_bistro" then
  sideItem(function(side)
   local made={}
   for _,z in {-2.5,3} do
    local c=at(side*15.43,7.2,z)
    for _,p in ring(folder,"SpacePorthole",CFrame.new(c)*CFrame.Angles(0,math.pi/2,0),.75,.22,Color3.fromRGB(64,68,86),metal,14) do table.insert(made,p) end
    table.insert(made,small(cylinder(folder,"Starfield",.05,1.35,CFrame.new(c),Color3.fromRGB(8,8,20))))
    for i=1,5 do table.insert(made,lit(part(folder,"Star",Vector3.new(.04,.08,.08),c+Vector3.new(-side*.03,math.sin(i*2.1)*.45,math.cos(i*1.7)*.45),Color3.fromRGB(240,240,255),neon))) end
   end
   return made
  end)
  for _,x in {-7,7} do
   for _,dx in {-.9,.9} do hang(x+dx,-6.3,9.6) end
   each(ring(folder,"HaloRing",CFrame.new(at(x,9.6,-6.3))*CFrame.Angles(math.pi/2,0,0),1.15,.12,accent,neon,16),lit)
  end
  hang(0,-6.3,9.9)
  small(ball(folder,"HangingPlanet",Vector3.new(1.3,1.3,1.3),at(0,9.2,-6.3),Color3.fromRGB(214,160,110)))
  ring(folder,"PlanetRing",CFrame.new(at(0,9.2,-6.3))*CFrame.Angles(math.rad(70),0,math.rad(20)),1.05,.08,Color3.fromRGB(226,214,190),Enum.Material.SmoothPlastic,18)
  for i,spec in {{-13.7,1.25,col(f.Glow):Lerp(Color3.fromRGB(40,40,90),.45)},{-11.4,.9,Color3.fromRGB(214,140,96)},{-9.1,1.3,Color3.fromRGB(96,170,214)}} do
   local mural=at(spec[1],10.15,9.42)
   small(cylinder(folder,"PlanetMural",.06,spec[2],CFrame.new(mural)*CFrame.Angles(0,math.pi/2,0),spec[3]))
   small(cylinder(folder,"Crater",.04,spec[2]*.3,CFrame.new(mural+Vector3.new(spec[2]*.18,spec[2]*.12,-.05))*CFrame.Angles(0,math.pi/2,0),spec[3]:Lerp(Color3.new(),.3)))
   if i==3 then ring(folder,"MuralRing",CFrame.new(mural+Vector3.new(0,0,-.06))*CFrame.Angles(0,0,math.rad(15)),.95,.06,Color3.fromRGB(226,214,190),Enum.Material.SmoothPlastic,16) end
  end
  local panel=at(7.9,9.1,9.38)
  small(part(folder,"ControlPanel",Vector3.new(4.2,2.2,.2),panel,Color3.fromRGB(26,28,44),metal))
  for r=0,2 do for c=0,4 do lit(part(folder,"PanelButton",Vector3.new(.35,.3,.06),panel+Vector3.new(-1.5+c*.75,-.6+r*.6,-.12),({col(f.Glow),Color3.fromRGB(110,236,230),Color3.fromRGB(255,120,150)})[(r+c)%3+1],neon)) end end
  local dish=at(12,12,6)
  small(upright(folder,"AntennaMast",1.6,.2,dish+Vector3.new(0,.8,0),col(f.Trim),metal))
  local bowl=small(ball(folder,"SatelliteDish",Vector3.new(1.9,.5,1.9),dish+Vector3.new(0,1.75,0),Color3.fromRGB(214,218,226),metal));bowl.CFrame=CFrame.new(bowl.Position)*CFrame.Angles(math.rad(-35),0,0)
 elseif themeId=="songkran" then
  local flags={Color3.fromRGB(226,60,60),Color3.fromRGB(244,207,72),Color3.fromRGB(60,140,226),Color3.fromRGB(80,190,110),Color3.fromRGB(240,110,170),Color3.fromRGB(246,150,60)}
  -- Front flags hang from the awning valance (ShopService storefront, y 5.6 at z -14.5) so the name sign stays readable.
  for i=0,23 do local p=small(part(folder,"FestivalFlag",Vector3.new(.7,.7,.04),at(-13.8+i*1.2,5.22,-14.5),flags[i%6+1],Enum.Material.Fabric));p.Rotation=Vector3.new(0,0,(i%2==0 and 4 or -4)) end
  small(part(folder,"FlagLine",Vector3.new(28,.04,.04),at(0,10.3,-6.3),Color3.fromRGB(240,236,226)))
  for i=0,21 do small(part(folder,"FestivalFlag",Vector3.new(.7,.85,.04),at(-13.4+i*1.275,9.85,-6.3),flags[(i+3)%6+1],Enum.Material.Fabric)) end
  for _,side in {-1,1} do
   local top=at(side*15,7.4,-10.45)
   for i=0,9 do small(ball(folder,"Jasmine",Vector3.new(.26,.26,.26),top-Vector3.new(0,i*.17,0),i%4==3 and Color3.fromRGB(226,60,60) or Color3.fromRGB(248,246,236))) end
   small(ball(folder,"GarlandRose",Vector3.new(.4,.4,.4),top-Vector3.new(0,1.85,0),Color3.fromRGB(214,40,60)))
   for _,dx in {-.08,.08} do small(part(folder,"GarlandTassel",Vector3.new(.06,.5,.06),top-Vector3.new(dx,2.3,0),Color3.fromRGB(244,207,72))) end
  end
  for _,x in {7,8,9} do
   for i=0,6 do small(ball(folder,"Jasmine",Vector3.new(.24,.24,.24),at(x,10.3-i*.2,9.2),i%3==2 and flags[2] or Color3.fromRGB(248,246,236))) end
  end
  local banner=glowSign(folder,"SongkranSign","HAPPY SONGKRAN",at(-11.3,10.15,9.4),Vector2.new(6.4,1.25),col(f.Glow),Enum.Font.Cartoon)
  banner.Color=Color3.fromRGB(20,68,83)
  local stand=at(-19.5,-1,-1)
  small(part(folder,"WaterStand",Vector3.new(2.8,.9,1.6),stand+Vector3.new(0,.45,0),Color3.fromRGB(120,82,52),wood))
  for i=-1,1 do
   small(ball(folder,"SilverBowl",Vector3.new(.85,.4,.85),stand+Vector3.new(i*.9,1,0),Color3.fromRGB(214,218,224),Enum.Material.Foil))
   local water=small(upright(folder,"BowlWater",.04,.7,stand+Vector3.new(i*.9,1.12,0),Color3.fromRGB(110,204,234),Enum.Material.Glass));water.Transparency=.2
  end
 end

 -- Street-facing theme features on the front end caps (x = +-16, facing the street), so the theme reads from outside.
 local function capSign(side,name,text,color,font)
  local s=glowSign(folder,name,text,at(side*16.25,3.45,-10.3),Vector2.new(.9,4.0),color,font) -- outside the lit corner column, below the awning
  s.Color=Color3.fromRGB(16,16,22)
  return {s,lit(part(folder,name.."Frame",Vector3.new(1.02,4.14,.05),at(side*16.25,3.45,-10.25),color,neon))}
 end
 local function capEach(fn) for _,side in {-1,1} do local made=fn(side) or {};if side==1 then each(made,right) end end end
 if themeId=="japan_night" then
  capEach(function(side)
   local made={}
   for k,y in {8.7,6.6} do
    local c=at(side*16,y,-10.75)
    table.insert(made,small(part(folder,"ChochinCord",Vector3.new(.04,.5,.04),c+Vector3.new(0,1.05,0),Color3.fromRGB(30,24,22))))
    table.insert(made,lit(ball(folder,"Chochin",Vector3.new(1.0,1.45,1.0),c,k==1 and Color3.fromRGB(214,50,44) or Color3.fromRGB(246,232,204),neon)))
    for _,dy in {-.74,.74} do table.insert(made,small(upright(folder,"ChochinCap",.12,.58,c+Vector3.new(0,dy,0),Color3.fromRGB(30,24,22)))) end
    for _,dy in {-.35,0,.35} do table.insert(made,small(upright(folder,"ChochinRib",.03,1.03-math.abs(dy)*.4,c+Vector3.new(0,dy,0),Color3.fromRGB(150,40,36)))) end
   end
   local banner=glowSign(folder,"NoboriBanner",side<0 and "R\nA\nM\nE\nN" or "O\nP\nE\nN",at(side*16,3.1,-10.24),Vector2.new(1.0,3.6),Color3.fromRGB(40,30,26),Enum.Font.Antique)
   banner.Color=Color3.fromRGB(240,226,196);local bannerGui=banner:FindFirstChildOfClass("SurfaceGui");bannerGui.LightInfluence=1;bannerGui:SetAttribute("PowerGui",nil) -- cloth banner, lit by the world
   table.insert(made,banner)
   return made
  end)
 elseif themeId=="bamboo_garden" then
  capEach(function(side)
   local made={}
   -- Stone lantern (toro) in front of each end cap.
   local b=at(side*16.1,-1,-11.3)
   local stone,dark2=Color3.fromRGB(150,150,142),Color3.fromRGB(104,104,98)
   table.insert(made,small(part(folder,"ToroBase",Vector3.new(1.2,.35,1.2),b+Vector3.new(0,.17,0),dark2,Enum.Material.Slate)))
   table.insert(made,small(upright(folder,"ToroPost",1.6,.42,b+Vector3.new(0,1.15,0),stone,Enum.Material.Slate)))
   table.insert(made,small(part(folder,"ToroShelf",Vector3.new(1.05,.22,1.05),b+Vector3.new(0,2.05,0),dark2,Enum.Material.Slate)))
   table.insert(made,small(part(folder,"ToroLightBox",Vector3.new(.8,.75,.8),b+Vector3.new(0,2.55,0),stone,Enum.Material.Slate)))
   table.insert(made,lit(part(folder,"ToroWindow",Vector3.new(.5,.42,.84),b+Vector3.new(0,2.55,0),Color3.fromRGB(255,214,140),neon)))
   local roof=small(part(folder,"ToroRoof",Vector3.new(1.4,.3,1.4),b+Vector3.new(0,3.08,0),dark2,Enum.Material.Slate));table.insert(made,roof)
   table.insert(made,small(ball(folder,"ToroFinial",Vector3.new(.32,.32,.32),b+Vector3.new(0,3.38,0),dark2,Enum.Material.Slate)))
   -- Bamboo canes climbing the end cap with leaf sprays.
   for i,o in {-.35,0,.35} do
    local h=7.6+i*.6
    table.insert(made,small(upright(folder,"CapBamboo",h,.22,at(side*16+o,h/2,-10.3),Color3.fromRGB(176,150,86):Lerp(Color3.fromRGB(120,150,70),i/3),wood)))
    for k=1,3 do table.insert(made,small(ball(folder,"CapBambooLeaf",Vector3.new(.9,.18,.35),at(side*16+o+side*.35,h-k*1.6,-10.35),Color3.fromRGB(96,160,82),Enum.Material.Grass))) end
   end
   return made
  end)
 elseif themeId=="space_bistro" then
  capEach(function(side)
   local made=capSign(side,"SpaceBlade",side<0 and "S\nP\nA\nC\nE" or "B\nI\nS\nT\nR\nO",col(f.Glow),Enum.Font.SciFi)
   -- Little rocket standing in front of the left cap, a satellite dish on the right.
   local b=at(side*16.2,-1,-11.4)
   if side<0 then
    table.insert(made,small(upright(folder,"RocketBody",2.6,.9,b+Vector3.new(0,1.6,0),Color3.fromRGB(236,238,244),metal)))
    table.insert(made,small(ball(folder,"RocketNose",Vector3.new(.9,1.2,.9),b+Vector3.new(0,3.1,0),Color3.fromRGB(226,70,70))))
    table.insert(made,lit(ball(folder,"RocketWindow",Vector3.new(.42,.42,.1),b+Vector3.new(0,2.2,-.44),Color3.fromRGB(120,220,255),neon)))
    for _,a in {0,2.1,4.2} do local fin=small(part(folder,"RocketFin",Vector3.new(.08,.9,.6),b+Vector3.new(math.cos(a)*.5,.6,math.sin(a)*.5),Color3.fromRGB(226,70,70)));fin.CFrame=CFrame.new(fin.Position)*CFrame.Angles(0,-a,0);table.insert(made,fin) end
    table.insert(made,lit(ball(folder,"RocketFlame",Vector3.new(.55,.6,.55),b+Vector3.new(0,.15,0),Color3.fromRGB(255,170,60),neon)))
   else
    table.insert(made,small(upright(folder,"DishPost",1.8,.2,b+Vector3.new(0,.9,0),Color3.fromRGB(180,186,202),metal)))
    local dish=small(ball(folder,"SatelliteDish",Vector3.new(1.6,.35,1.6),b+Vector3.new(0,2.0,0),Color3.fromRGB(220,224,236),metal));dish.CFrame=CFrame.new(dish.Position)*CFrame.Angles(math.rad(-35),0,0);table.insert(made,dish)
    table.insert(made,lit(ball(folder,"DishBeacon",Vector3.new(.25,.25,.25),b+Vector3.new(0,2.45,-.35),col(f.Glow),neon)))
   end
   return made
  end)
 elseif themeId=="cozy_cafe" then
  capEach(function(side)
   if side>0 then return {} end
   -- A-frame chalkboard on the pavement and a small potted olive tree.
   local b=at(side*16.2,-1,-11.6)
   local made={}
   for _,s in {-1,1} do local leg=small(part(folder,"AFrameBoard",Vector3.new(1.5,2.3,.08),b+Vector3.new(0,1.12,s*.32),Color3.fromRGB(36,40,38)));leg.CFrame=CFrame.new(leg.Position)*CFrame.Angles(s*math.rad(-10),0,0);table.insert(made,leg) end
   local chalk=glowSign(folder,"ChalkMenu","COFFEE\n& TEA",b+Vector3.new(0,1.25,-.46),Vector2.new(1.3,1.6),Color3.fromRGB(244,236,214),Enum.Font.Cartoon)
   chalk.Color=Color3.fromRGB(36,40,38);chalk.CFrame=CFrame.new(chalk.Position)*CFrame.Angles(math.rad(10),0,0);table.insert(made,chalk)
   return made
  end)
 elseif themeId=="ocean_breeze" then
  capEach(function(side)
   local made={}
   local c=at(side*16,4.9,-10.3)
   -- Life ring with rope wraps on each end cap, an anchor below.
   for i=0,15 do
    local a0,a1=i/16*math.pi*2,(i+1)/16*math.pi*2
    local p0,p1=c+Vector3.new(math.cos(a0)*.55,math.sin(a0)*.55,0),c+Vector3.new(math.cos(a1)*.55,math.sin(a1)*.55,0)
    local seg=small(part(folder,"LifeRing",Vector3.new(.26,.26,(p1-p0).Magnitude+.1),(p0+p1)/2,math.floor(i/2)%2==0 and Color3.fromRGB(232,72,60) or Color3.fromRGB(244,244,238)));seg.CFrame=CFrame.lookAt((p0+p1)/2,p1,Vector3.new(0,0,-1))
    table.insert(made,seg)
   end
   local a=at(side*16,2.3,-10.3)
   local navy=Color3.fromRGB(40,54,72)
   table.insert(made,small(part(folder,"AnchorShank",Vector3.new(.16,1.8,.1),a,navy,metal)))
   table.insert(made,small(part(folder,"AnchorStock",Vector3.new(.9,.14,.1),a+Vector3.new(0,.7,0),navy,metal)))
   local eye=small(ball(folder,"AnchorEye",Vector3.new(.34,.34,.1),a+Vector3.new(0,1.02,0),navy,metal));table.insert(made,eye)
   for _,s in {-1,1} do local arm=small(part(folder,"AnchorArm",Vector3.new(.7,.14,.1),a+Vector3.new(s*.3,-.78,0),navy,metal));arm.Rotation=Vector3.new(0,0,s*30);table.insert(made,arm) end
   return made
  end)
 elseif themeId=="christmas" then
  capEach(function(side)
   local made={}
   -- Candy-cane stripes up the end cap and a gift pile in front.
   for i=0,10 do
    local s=small(part(folder,"CandyStripe",Vector3.new(1.22,.32,.04),at(side*16,1+i*.85,-10.13),i%2==0 and Color3.fromRGB(226,52,58) or Color3.fromRGB(246,244,238)));s.Rotation=Vector3.new(0,0,side*18);table.insert(made,s)
   end
   local b=at(side*16.3,-1,-11.4)
   for k,g in {{0,0,1.0,{214,50,56}},{.5,.3,.7,{40,120,74}},{-.35,.35,.55,{240,196,72}}} do
    local box=small(part(folder,"GiftBox",Vector3.one*g[3],b+Vector3.new(g[1],g[3]/2+(k==3 and 1.0 or 0),g[2]),col(g[4])));table.insert(made,box)
    table.insert(made,small(part(folder,"GiftRibbon",Vector3.new(g[3]+.02,g[3]+.02,.12),box.Position,Color3.fromRGB(250,232,170))))
   end
   return made
  end)
 elseif themeId=="songkran" then
  capEach(function(side)
   local made={}
   -- Hanging jasmine garlands (phuang malai) and a water jar with a silver bowl.
   for k,x in {-.3,.3} do
    for i=0,8 do table.insert(made,small(ball(folder,"MalaiJasmine",Vector3.new(.24,.24,.24),at(side*16+x,5.8-i*.22,-10.3),i%4==3 and Color3.fromRGB(226,60,60) or Color3.fromRGB(248,246,236)))) end
    table.insert(made,small(ball(folder,"MalaiRose",Vector3.new(.38,.38,.38),at(side*16+x,3.7,-10.3),Color3.fromRGB(214,40,60))))
    table.insert(made,small(part(folder,"MalaiTassel",Vector3.new(.08,.6,.08),at(side*16+x,3.2,-10.3),Color3.fromRGB(244,207,72))))
   end
   local b=at(side*16.2,-1,-11.4)
   table.insert(made,small(ball(folder,"WaterJar",Vector3.new(1.3,1.5,1.3),b+Vector3.new(0,.75,0),Color3.fromRGB(150,86,52),Enum.Material.Slate)))
   local water=small(upright(folder,"JarWater",.05,.9,b+Vector3.new(0,1.48,0),Color3.fromRGB(110,204,234),Enum.Material.Glass));water.Transparency=.2;table.insert(made,water)
   table.insert(made,small(ball(folder,"SilverBowl",Vector3.new(.7,.3,.7),b+Vector3.new(.3,1.6,0),Color3.fromRGB(214,218,224),Enum.Material.Foil)))
   return made
  end)
 end
 -- An equipped Wall decoration (StyleCatalog slot "Wall") takes the back wall's upper-right zone.
 if wallTaken then
  for _,p in folder:GetChildren() do
   local r=p.Position-at(0,0,0)
   if r.X>5 and r.X<11 and r.Y>7.75 and r.Z>8.6 then p:Destroy() end
  end
 end
 return folder
end
function R.Build(model,themeId,slots,parent,name)
 local folder=Instance.new("Folder");folder.Name=name or "ShopStyle";folder.Parent=parent or model
 local floor=model.ShopFloor
 local origin=floor.Position+Vector3.new(0,floor.Size.Y/2,0)
 local function at(x,y,z) return origin+Vector3.new(x,y,z) end
 local live=folder:IsDescendantOf(workspace)
 local function small(p) p.CastShadow=false;return p end
 local item=Catalog.Find(themeId)
 do -- Every theme, including the empty/default and legacy color themes, uses canonical dishes.
  local shownSlots={}
  for _,id in Recipes.MenuForModel(model,themeId) do
   local recipe=Recipes.Get(id);local station=model:FindFirstChild(recipe.Station)
   if station and not shownSlots[recipe.CookingSlot] then
    shownSlots[recipe.CookingSlot]=true
    local dish=FoodFactory.Build(recipe,folder,"StationDish_"..id)
    local _,size=dish:GetBoundingBox()
    -- Plating spot on the front-left; the right side and back hold the station's cooking gear (ShopService StationGear).
    dish:ScaleTo(math.min(dish:GetScale(),1.85/size.X,1.7/size.Z))
    dish:PivotTo(station.CFrame*CFrame.new(-.9,station.Size.Y/2+.12,-.55))
   end
  end
 end
 buildFinish(model,themeId,folder,at,slots and slots.Wall~=nil)
 for slot,id in pairs(slots or {}) do
  local decor=Catalog.Find(id)
  if not decor or decor.Kind~="Decoration" or decor.Slot~=slot then continue end
  local base=slot=="Entrance" and at(-19,0,-7) or slot=="Patio" and at(30,0,1) or at(8,9.2,9.36)
  local c=col(decor.Color)
  if slot=="Front" then
   local position=at(0,13.5,-11.3)
   local title=({front_mint="HAPPY NOODLES",front_sunset="SUNNY FRIED RICE",front_sakura="SAKURA DUMPLINGS",front_cosmic="COSMIC THAI TEA"})[id] or "MIDNIGHT KITCHEN"
   local board=sign(folder,"FrontFeatureSign",title,position,Vector2.new(14,2.2),Color3.fromRGB(250,239,212))
   board.Color=c:Lerp(Color3.new(),.45)
   for _,x in {-7.2,7.2} do part(folder,"FrontFeaturePost",Vector3.new(.22,2.5,.22),position+Vector3.new(x,-.4,.15),c,Enum.Material.Metal) end
   for _,y in {-1.2,1.2} do part(folder,"FrontFeatureTrim",Vector3.new(14.6,.15,.2),position+Vector3.new(0,y,-.1),c,id=="front_cosmic" and Enum.Material.Neon or Enum.Material.SmoothPlastic) end
   local mascotCenter=position+Vector3.new(0,2.35,0)
   if id=="front_mint" then
    part(folder,"NoodleBowlMascot",Vector3.new(4.2,2,1.2),mascotCenter,c)
    part(folder,"BowlRim",Vector3.new(4.1,.28,1.35),mascotCenter+Vector3.new(0,.65,0),Color3.fromRGB(214,248,220))
    for _,x in {-1.05,-.35,.35,1.05} do local noodle=part(folder,"MascotNoodle",Vector3.new(.18,1.1,.18),mascotCenter+Vector3.new(x,1.2,-.05),Color3.fromRGB(255,218,112));noodle.Shape=Enum.PartType.Cylinder end
    for _,x in {-.55,.55} do local stick=part(folder,"MascotChopstick",Vector3.new(.12,2.8,.12),mascotCenter+Vector3.new(x,1.65,.1),Color3.fromRGB(111,65,40),Enum.Material.Wood);stick.Rotation=Vector3.new(0,0,x*18) end
    mascotFace(folder,mascotCenter,.58,mascotCenter.Z-.66)
   elseif id=="front_sunset" then
    part(folder,"RicePlateMascot",Vector3.new(4.3,1.25,1.4),mascotCenter,c)
    part(folder,"FriedRice",Vector3.new(3.3,1.55,1.1),mascotCenter+Vector3.new(0,.55,-.05),Color3.fromRGB(245,192,79))
    part(folder,"MascotEggWhite",Vector3.new(1.7,.75,.35),mascotCenter+Vector3.new(.65,1.15,-.55),Color3.fromRGB(255,248,218))
    local yolk=part(folder,"MascotEggYolk",Vector3.new(.65,.65,.3),mascotCenter+Vector3.new(.65,1.2,-.75),Color3.fromRGB(255,171,43));yolk.Shape=Enum.PartType.Ball
    mascotFace(folder,mascotCenter,.58,mascotCenter.Z-.76)
   elseif id=="front_sakura" or id=="front_cosmic" then
    -- Premium (Gems) mascots: rounded 3D characters with a kawaii face, lights and gentle motion.
    local top=position.Y+1.1 -- top edge of the sign board
    local ink=Color3.fromRGB(38,30,40)
    local function weldTo(root,p) local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=p;w.Parent=p;p.Anchored=false;p.Massless=true;return p end
    -- Face on the front (-Z) of an ellipsoid or cylinder: eyes with shine, blush and an open smile.
    local function face(cx,cy,zAt,s,cheek) -- zAt(dx,dy): surface Z at that offset from (cx,cy)
     for _,sx in {-1,1} do
      small(ball(folder,"MascotEye",Vector3.new(.3,.42,.1)*s,Vector3.new(cx+sx*.55*s,cy+.18*s,zAt(sx*.55*s,.18*s)-.02),ink))
      glow(ball(folder,"MascotEyeShine",Vector3.new(.12,.12,.06)*s,Vector3.new(cx+sx*.55*s-.07*s,cy+.28*s,zAt(sx*.48*s,.28*s)-.07),Color3.fromRGB(255,255,255)))
      small(ball(folder,"MascotBlush",Vector3.new(.46,.22,.06)*s,Vector3.new(cx+sx*1.0*s,cy-.12*s,zAt(sx*1.0*s,-.12*s)+.01),cheek))
     end
     small(ball(folder,"MascotMouth",Vector3.new(.38,.24,.06)*s,Vector3.new(cx,cy-.24*s,zAt(0,-.24*s)-.01),Color3.fromRGB(110,36,52)))
     small(ball(folder,"MascotTongue",Vector3.new(.2,.1,.07)*s,Vector3.new(cx,cy-.3*s,zAt(0,-.3*s)-.03),Color3.fromRGB(255,128,150)))
    end
    local function star(name,pos,size,color)
     local a1=glow(part(folder,name,Vector3.new(size,size*.22,.06),pos,color));local a2=glow(part(folder,name,Vector3.new(size*.22,size,.06),pos,color))
     local d1=glow(part(folder,name,Vector3.new(size*.55,size*.55,.05),pos,color));d1.Rotation=Vector3.new(0,0,45)
     return {a1,a2,d1}
    end
    if id=="front_sakura" then
     local dough=Color3.fromRGB(255,242,230);local blossom=Color3.fromRGB(255,170,205);local deep=Color3.fromRGB(226,96,150)
     -- Bamboo steamer basket on the sign.
     local steamC=Vector3.new(position.X,top+.42,position.Z)
     upright(folder,"Steamer",.84,3.7,steamC,Color3.fromRGB(198,152,94),Enum.Material.Wood)
     for _,y in {-.36,.36} do upright(folder,"SteamerBand",.1,3.78,steamC+Vector3.new(0,y,0),Color3.fromRGB(150,104,58),Enum.Material.Wood) end
     for i=-3,3 do local x=i*.45;small(part(folder,"SteamerSlat",Vector3.new(.06,.62,.05),Vector3.new(steamC.X+x,steamC.Y,steamC.Z-math.sqrt(1.85^2-x^2)-.02),Color3.fromRGB(160,114,66),Enum.Material.Wood)) end
     -- Soft bun with a pink-tipped pleat swirl on top.
     local bunC=Vector3.new(position.X,top+.84+1.12,position.Z)
     local rx,ry,rz=1.75,1.2,1.5
     ball(folder,"DumplingMascot",Vector3.new(rx*2,ry*2,rz*2),bunC,dough)
     for i=0,7 do
      local ang=i*math.pi/4
      local pleat=small(ball(folder,"DumplingPleat",Vector3.new(.75,.34,.38),bunC+Vector3.new(math.cos(ang)*.48,ry-.08,math.sin(ang)*.48),dough:Lerp(blossom,.35)))
      pleat.CFrame=CFrame.new(pleat.Position)*CFrame.Angles(0,-ang,math.rad(18))
     end
     small(ball(folder,"DumplingKnot",Vector3.new(.5,.42,.5),bunC+Vector3.new(0,ry+.12,0),blossom))
     face(bunC.X,bunC.Y-.05,function(dx,dy) return bunC.Z-rz*math.sqrt(math.max(.05,1-(dx/rx)^2-((dy-.05)/ry)^2)) end,1,Color3.fromRGB(255,150,170))
     -- Little arms; the right one waves.
     small(ball(folder,"MascotArm",Vector3.new(.62,.46,.46),bunC+Vector3.new(-rx+.05,-.25,-.35),dough))
     local wave=small(ball(folder,"MascotArm",Vector3.new(.62,.46,.46),bunC+Vector3.new(rx-.1,.25,-.35),dough))
     wave.CFrame=CFrame.new(wave.Position)*CFrame.Angles(0,0,math.rad(35))
     loop(wave,live,.55,{CFrame=CFrame.new(wave.Position+Vector3.new(0,.1,0))*CFrame.Angles(0,0,math.rad(65))})
     -- Cherry-blossom branches over each end of the sign, with fairy lights along the top.
     for _,sx in {-1,1} do
      local stem=Vector3.new(position.X+sx*5.6,top+.6,position.Z+.15)
      local branch=small(part(folder,"BlossomBranch",Vector3.new(.16,2.0,.16),stem+Vector3.new(sx*.3,.6,0),Color3.fromRGB(96,62,48),Enum.Material.Wood));branch.Rotation=Vector3.new(0,0,-sx*22)
      local twig=small(part(folder,"BlossomBranch",Vector3.new(.1,1.2,.1),stem+Vector3.new(sx*.05,1.05,0),Color3.fromRGB(96,62,48),Enum.Material.Wood));twig.Rotation=Vector3.new(0,0,sx*30)
      for k,o in {{sx*.75,1.55,1},{sx*-.3,1.6,.8},{sx*.15,.75,.7},{sx*1.1,.9,.75}} do
       local fc=stem+Vector3.new(o[1],o[2],-.12)
       for j=1,5 do local ang=j*math.pi*2/5;small(ball(folder,"SakuraPetal",Vector3.new(.36,.36,.12)*o[3]*1.3,fc+Vector3.new(math.cos(ang),math.sin(ang),0)*.24*o[3]*1.3,k%2==0 and blossom or Color3.fromRGB(255,214,230))) end
       glow(ball(folder,"BlossomCenter",Vector3.new(.16,.16,.14)*o[3]*1.3,fc+Vector3.new(0,0,-.05),Color3.fromRGB(255,214,110)))
      end
     end
     for i=0,13 do
      local bulb=glow(ball(folder,"FairyLight",Vector3.new(.16,.16,.16),Vector3.new(position.X-6.5+i,top+.1,position.Z-.14),i%2==0 and blossom or Color3.fromRGB(255,246,226)))
      loop(bulb,live,1.1,{Transparency=.6},true,nil,(i%3)*.35)
     end
     local lamp=Instance.new("PointLight");lamp.Color=blossom;lamp.Range=12;lamp.Brightness=1.2;lamp:SetAttribute("PowerLight",true);lamp.Parent=folder:FindFirstChild("BlossomCenter")
     -- Drifting petals.
     local emitter=part(folder,"PetalEmitter",Vector3.new(13,.2,2.5),Vector3.new(position.X,top+3.6,position.Z-.4),blossom);emitter.Transparency=1
     local petals=Instance.new("ParticleEmitter");petals.Texture="rbxasset://textures/particles/smoke_main.dds";petals.Color=ColorSequence.new(blossom,Color3.fromRGB(255,226,238))
     petals.Size=NumberSequence.new(.22,.12);petals.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.2),NumberSequenceKeypoint.new(.8,.3),NumberSequenceKeypoint.new(1,1)})
     petals.Lifetime=NumberRange.new(3,4.5);petals.Rate=4;petals.Speed=NumberRange.new(.3,.8);petals.Acceleration=Vector3.new(.4,-.9,-.2);petals.Rotation=NumberRange.new(0,360);petals.RotSpeed=NumberRange.new(-90,90)
     petals.SpreadAngle=Vector2.new(60,60);petals.EmissionDirection=Enum.NormalId.Bottom;petals.LightInfluence=.4;petals.Enabled=live;petals.Parent=emitter
    else -- front_cosmic
     local tea=Color3.fromRGB(240,138,48);local cream=Color3.fromRGB(255,232,196);local cyan=Color3.fromRGB(118,230,239)
     local cupC=Vector3.new(position.X,top+1.55,position.Z)
     -- Clear cup with Thai tea, a cream swirl, boba pearls and a domed lid.
     upright(folder,"TeaInside",2.5,1.86,cupC+Vector3.new(0,-.2,0),tea)
     upright(folder,"TeaCream",.42,1.87,cupC+Vector3.new(0,1.02,0),cream)
     upright(folder,"TeaSwirl",.16,1.88,cupC+Vector3.new(0,.72,0),tea:Lerp(cream,.5))
     for i=0,6 do local ang=i*math.pi*2/7;small(ball(folder,"BobaPearl",Vector3.new(.34,.34,.34),cupC+Vector3.new(math.cos(ang)*.6,-1.25,math.sin(ang)*.6),Color3.fromRGB(46,28,24))) end
     small(ball(folder,"BobaPearl",Vector3.new(.34,.34,.34),cupC+Vector3.new(0,-1.25,0),Color3.fromRGB(46,28,24)))
     local glass=upright(folder,"ThaiTeaCupMascot",3.0,2.04,cupC,Color3.fromRGB(230,244,255),Enum.Material.Glass);glass.Transparency=.55;glass.CastShadow=false
     upright(folder,"CupSleeve",.75,2.1,cupC+Vector3.new(0,-.75,0),c)
     for _,x in {-.55,0,.55} do star("SleeveStar",Vector3.new(cupC.X+x,cupC.Y-.75,cupC.Z-math.sqrt(1.05^2-x^2)-.03),.2,cream) end
     upright(folder,"LidRim",.12,2.14,cupC+Vector3.new(0,1.52,0),Color3.fromRGB(235,240,250))
     local dome=ball(folder,"LidDome",Vector3.new(2.06,1.1,2.06),cupC+Vector3.new(0,1.55,0),Color3.fromRGB(235,245,255),Enum.Material.Glass);dome.Transparency=.5;dome.CastShadow=false
     local straw=glow(part(folder,"CosmicStraw",Vector3.new(.24,3.0,.24),cupC+Vector3.new(.45,1.6,.1),cyan));straw.Rotation=Vector3.new(0,0,-14)
     loop(straw,live,1.4,{Color=Color3.fromRGB(190,160,255)})
     face(cupC.X,cupC.Y+.2,function(dx) return cupC.Z-math.sqrt(math.max(.05,1.02^2-dx^2))-.03 end,.9,Color3.fromRGB(255,140,120))
     -- Tilted orbit ring with three planets; spinning 120 degrees per loop reads as a continuous orbit.
     local orbitCF=CFrame.new(cupC+Vector3.new(0,.2,0))*CFrame.Angles(math.rad(-14),0,math.rad(12))
     local orbit=part(folder,"OrbitRoot",Vector3.new(.1,.1,.1),cupC,cyan);orbit.CFrame=orbitCF;orbit.Transparency=1
     local n,r=18,2.45
     for i=0,n-1 do
      local a0,a1=i/n*math.pi*2,(i+1)/n*math.pi*2
      local p0,p1=orbitCF*Vector3.new(math.cos(a0)*r,0,math.sin(a0)*r),orbitCF*Vector3.new(math.cos(a1)*r,0,math.sin(a1)*r)
      local seg=glow(part(folder,"PlanetRing",Vector3.new(.1,.1,(p1-p0).Magnitude+.03),(p0+p1)/2,cyan));seg.CFrame=CFrame.lookAt((p0+p1)/2,p1,orbitCF.UpVector)
      if live then weldTo(orbit,seg) end
     end
     for k,colr in {Color3.fromRGB(255,196,90),Color3.fromRGB(190,160,255),Color3.fromRGB(255,140,170)} do
      local ang=(k-1)*math.pi*2/3
      local planet=small(ball(folder,"OrbitPlanet",Vector3.new(.42,.42,.42),orbitCF*Vector3.new(math.cos(ang)*r,0,math.sin(ang)*r),colr))
      planet.Material=Enum.Material.Neon;planet:SetAttribute("PowerGlow",true)
      if live then weldTo(orbit,planet) end
     end
     loop(orbit,live,4,{CFrame=orbitCF*CFrame.Angles(0,math.pi*2/3,0)},false,Enum.EasingStyle.Linear)
     -- Twinkling stars around the cup and on the sign ends.
     for k,o in {{-2.6,1.6},{2.8,2.2},{-3.2,-.2},{3.1,.4},{-1.8,2.9},{1.6,3.2}} do
      for _,sp in star("TwinkleStar",cupC+Vector3.new(o[1],o[2],-.3),.34,Color3.fromRGB(255,236,170)) do loop(sp,live,.9+k*.12,{Transparency=.75},true,nil,k*.2) end
     end
     for _,x in {-5,5} do star("RoofStar",position+Vector3.new(x,2.1,0),.85,Color3.fromRGB(248,213,119)) end
     local lamp=Instance.new("PointLight");lamp.Color=Color3.fromRGB(170,150,255);lamp.Range=12;lamp.Brightness=1.3;lamp:SetAttribute("PowerLight",true);lamp.Parent=straw
    end
   end
  elseif id=="decor_plant" then
   for _,x in {-.9,.9} do
    part(folder,"PlantPot",Vector3.new(1,1,1),base+Vector3.new(x,.5,0),Color3.fromRGB(167,112,75))
    part(folder,"PlantStem",Vector3.new(.15,1.2,.15),base+Vector3.new(x,1.5,0),c)
    local leaf=part(folder,"PlantLeaves",Vector3.new(1.4,1,1.4),base+Vector3.new(x,2,0),c);leaf.Shape=Enum.PartType.Ball
   end
  elseif id=="decor_aquarium" then
   local walnut=Color3.fromRGB(64,45,34);local brass=Color3.fromRGB(188,156,98);local frame=Color3.fromRGB(28,34,40)
   part(folder,"TankStand",Vector3.new(4.2,1.7,1.9),base+Vector3.new(0,.85,0),walnut,Enum.Material.Wood)
   for _,x in {-1.03,1.03} do
    part(folder,"StandDoor",Vector3.new(1.9,1.1,.06),base+Vector3.new(x,.8,-.97),walnut:Lerp(Color3.fromRGB(120,90,66),.25),Enum.Material.Wood)
    part(folder,"StandKnob",Vector3.new(.12,.12,.08),base+Vector3.new(x-math.sign(x)*.78,.9,-1.02),brass,Enum.Material.Metal)
   end
   part(folder,"StandTop",Vector3.new(4.4,.14,2.05),base+Vector3.new(0,1.77,0),brass,Enum.Material.Metal)
   local tank=base+Vector3.new(0,2.84,0) -- inside 3.9 x 1.9 x 1.7
   local water=part(folder,"AquariumWater",Vector3.new(3.9,1.86,1.7),tank,c,Enum.Material.Glass);water.Transparency=.62;water.CastShadow=false
   for _,x in {-1.98,1.98} do for _,z in {-.88,.88} do part(folder,"TankFrame",Vector3.new(.08,2.06,.08),tank+Vector3.new(x,0,z),frame,Enum.Material.Metal) end end
   for _,y in {-1.01,1.01} do for _,z in {-.88,.88} do part(folder,"TankFrame",Vector3.new(4.04,.08,.08),tank+Vector3.new(0,y,z),frame,Enum.Material.Metal) end end
   part(folder,"AquariumSand",Vector3.new(3.88,.26,1.68),tank+Vector3.new(0,-.8,0),Color3.fromRGB(226,204,150),Enum.Material.Sand)
   for i,r in {{-1.35,.42,.2},{-.95,.3,-.35},{1.25,.5,.25},{.7,.26,-.4}} do small(ball(folder,"TankRock",Vector3.new(r[2]*1.4,r[2],r[2]*1.2),tank+Vector3.new(r[1],-.62+r[2]/2,r[3]),Color3.fromRGB(96+i*8,102+i*6,110),Enum.Material.Slate)) end
   for i,x in {-1.6,-.35,.95,1.6} do
    local h=.8+(i%2)*.35
    local weed=small(part(folder,"Seaweed",Vector3.new(.12,h,.08),tank+Vector3.new(x,-.67+h/2,.35-(i%2)*.55),Color3.fromRGB(62,168,96),Enum.Material.Grass))
    loop(weed,live,1.6+i*.3,{Orientation=Vector3.new(0,0,7+i)})
   end
   for i,x in {-.6,1.15} do small(ball(folder,"Coral",Vector3.new(.34,.34,.34),tank+Vector3.new(x,-.55,.5-i*.6),i==1 and Color3.fromRGB(255,120,140) or Color3.fromRGB(255,170,90))) end
   -- Fish: an anchored body with welded fins/eye/stripe; each swims across, turns and swims back.
   for i,spec in {{Color3.fromRGB(255,150,55),.35,-.35},{Color3.fromRGB(255,214,70),.05,.25},{Color3.fromRGB(85,170,255),-.25,-.05},{Color3.fromRGB(255,110,150),.45,.4}} do
    local y,z=spec[2],spec[3]
    local body=small(ball(folder,"Fish",Vector3.new(.2,.32,.52),tank+Vector3.new(-1.3+i*.6,y,z),spec[1]))
    body.CFrame=CFrame.lookAt(body.Position,body.Position+Vector3.new(i%2==0 and 1 or -1,0,0))
    local function fin(name,size,offset,color,angle)
     local p=small(part(folder,name,size,Vector3.zero,color));p.CFrame=body.CFrame*CFrame.new(offset)*CFrame.Angles(angle or 0,0,0)
     local w=Instance.new("WeldConstraint");w.Part0=body;w.Part1=p;w.Parent=p;p.Anchored=false;p.Massless=true;return p
    end
    fin("FishTail",Vector3.new(.05,.3,.22),Vector3.new(0,0,.33),spec[1]:Lerp(Color3.new(1,1,1),.25),math.rad(45))
    fin("FishFin",Vector3.new(.04,.14,.16),Vector3.new(0,.17,.02),spec[1]:Lerp(Color3.new(1,1,1),.25),math.rad(30))
    fin("FishStripe",Vector3.new(.215,.26,.05),Vector3.new(0,0,-.02),Color3.fromRGB(250,248,240))
    for _,s in {-1,1} do fin("FishEye",Vector3.new(.02,.07,.07),Vector3.new(s*.1,.04,-.17),Color3.fromRGB(20,24,30)) end
    if live then
     local a,b=tank+Vector3.new(-1.45,y,z),tank+Vector3.new(1.45,y,z)
     if Run:IsServer() then body:SetAttribute("SwimA",a);body:SetAttribute("SwimB",b);body:SetAttribute("SwimIndex",i) else R.Swim(body,a,b,i) end
    end
   end
   -- Bubbler stone with rising bubbles that restart at the bottom every cycle.
   local stone=tank+Vector3.new(1.62,-.62,-.45)
   small(ball(folder,"Bubbler",Vector3.new(.28,.18,.28),stone,Color3.fromRGB(70,82,92),Enum.Material.Slate))
   for i=1,5 do
    local bubble=small(ball(folder,"Bubble",Vector3.new(.09,.09,.09)*(1+i%3*.35),stone+Vector3.new((i%2-.5)*.08,.1,0),Color3.fromRGB(235,250,255),Enum.Material.Glass));bubble.Transparency=.35
    loop(bubble,live,1.8,{Position=stone+Vector3.new((i%3-1)*.12,1.55,0),Transparency=.8},false,Enum.EasingStyle.Linear,i*.36)
   end
   part(folder,"TankLid",Vector3.new(4.16,.2,1.92),tank+Vector3.new(0,1.13,0),frame,Enum.Material.Metal)
   local strip=glow(part(folder,"TankLight",Vector3.new(3.6,.05,.2),tank+Vector3.new(0,1.0,-.4),c:Lerp(Color3.new(1,1,1),.45)))
   local lamp=Instance.new("PointLight");lamp.Color=c;lamp.Range=9;lamp.Brightness=1.3;lamp:SetAttribute("PowerLight",true);lamp.Parent=strip
   local plate=sign(folder,"AquariumPlate","REEF",base+Vector3.new(0,1.52,-.96),Vector2.new(1.1,.26),Color3.fromRGB(46,34,26));plate.Color=brass;plate.Material=Enum.Material.Metal
  elseif id=="decor_neon" then
   local owner=model:GetAttribute("StyleOwnerName")
   local backer=part(folder,"PersonalSign",Vector3.new(5.6,1.95,.1),base,Color3.fromRGB(14,16,24),Enum.Material.Glass);backer.Transparency=.15
   for _,x in {-2.55,2.55} do for _,y in {-.75,.75} do part(folder,"SignStandoff",Vector3.new(.12,.12,.14),base+Vector3.new(x,y,.08),Color3.fromRGB(190,196,204),Enum.Material.Metal) end end
   local tubes={}
   for _,bar in {{Vector3.new(5.3,.07,.07),Vector3.new(0,.85,-.07)},{Vector3.new(5.3,.07,.07),Vector3.new(0,-.85,-.07)},{Vector3.new(.07,1.7,.07),Vector3.new(-2.65,0,-.07)},{Vector3.new(.07,1.7,.07),Vector3.new(2.65,0,-.07)}} do
    table.insert(tubes,glow(part(folder,"SignTube",bar[1],base+bar[2],c)))
   end
   -- The sign faces -Z, so its left edge (as read) is world +X.
   local moon=glow(ball(folder,"SignMoon",Vector3.new(.62,.62,.06),base+Vector3.new(2.05,.3,-.08),Color3.fromRGB(255,224,130)))
   small(ball(folder,"SignMoonShade",Vector3.new(.52,.52,.06),base+Vector3.new(1.88,.38,-.1),Color3.fromRGB(14,16,24)))
   for i,p in {{1.62,.62},{2.35,-.3},{1.75,-.45}} do glow(ball(folder,"SignStar",Vector3.new(.1,.1,.05),base+Vector3.new(p[1],p[2],-.08),Color3.fromRGB(255,240,200))) end
   local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=50;gui.LightInfluence=0;gui:SetAttribute("PowerGui",true);gui.Parent=backer
   local main=Instance.new("TextLabel");main.BackgroundTransparency=1;main.Position=UDim2.fromScale(.24,.1);main.Size=UDim2.fromScale(.72,owner and .55 or .8);main.Text="OPEN LATE";main.TextColor3=c;main.Font=Enum.Font.GothamBlack;main.TextScaled=true;main.Parent=gui
   local stroke=Instance.new("UIStroke");stroke.Color=c:Lerp(Color3.new(1,1,1),.55);stroke.Thickness=2;stroke.Parent=main
   if owner then
    local name=Instance.new("TextLabel");name.BackgroundTransparency=1;name.Position=UDim2.fromScale(.24,.64);name.Size=UDim2.fromScale(.72,.26);name.Text=(owner:sub(1,18)):upper().."'S";name.TextColor3=Color3.fromRGB(255,236,200);name.Font=Enum.Font.GothamBold;name.TextScaled=true;name.Parent=gui
   end
   local lamp=Instance.new("PointLight");lamp.Color=c;lamp.Range=10;lamp.Brightness=1.1;lamp:SetAttribute("PowerLight",true);lamp.Parent=tubes[1]
   loop(moon,live,2.4,{Color=Color3.fromRGB(255,200,90)})
   loop(stroke,live,1.8,{Transparency=.6})
  elseif id=="decor_speaker" then
   local walnut=Color3.fromRGB(70,48,34);local black=Color3.fromRGB(22,23,28)
   for _,x in {-1.45,1.45} do
    local cab=base+Vector3.new(x,1.25,0)
    part(folder,"Speaker",Vector3.new(1.3,2.5,1.1),cab,walnut,Enum.Material.Wood)
    part(folder,"SpeakerBaffle",Vector3.new(1.12,2.3,.06),cab+Vector3.new(0,0,-.57),black,Enum.Material.Fabric)
    for _,f in {{-.45,.42,.36},{.55,.26,.2}} do
     local center=cab+Vector3.new(0,f[1],-.6)
     small(cylinder(folder,"SpeakerSurround",.06,f[2]*2+.12,CFrame.new(center)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(150,156,166),Enum.Material.Metal))
     local cone=small(cylinder(folder,"SpeakerCone",.08,f[2]*2,CFrame.new(center+Vector3.new(0,0,-.02))*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(40,42,50)))
     local cap=small(ball(folder,"SpeakerCap",Vector3.new(f[3],f[3],.1),center+Vector3.new(0,0,-.06),c))
     loop(cone,live,.23,{CFrame=cone.CFrame*CFrame.new(.04,0,0)})
     loop(cap,live,.23,{Position=cap.Position+Vector3.new(0,0,-.05)})
    end
    glow(part(folder,"SpeakerLED",Vector3.new(.9,.04,.04),cab+Vector3.new(0,-1.12,-.61),c))
   end
   -- Record console: spinning platter (120-degree repeating spin reads as continuous), tonearm, crate of records.
   local desk=base+Vector3.new(0,.6,0)
   part(folder,"RecordDesk",Vector3.new(1.5,1.2,1.3),desk,walnut,Enum.Material.Wood)
   glow(part(folder,"DeskLED",Vector3.new(1.4,.05,.05),desk+Vector3.new(0,-.5,-.66),c))
   part(folder,"Turntable",Vector3.new(1.45,.16,1.2),desk+Vector3.new(0,.68,0),Color3.fromRGB(34,36,42),Enum.Material.Metal)
   local spin=CFrame.new(desk+Vector3.new(-.12,.8,0))*CFrame.Angles(0,0,math.pi/2)
   local record=small(cylinder(folder,"Record",.05,.92,spin,Color3.fromRGB(16,16,20)))
   for k=0,2 do
    local mark=small(part(folder,"RecordShine",Vector3.new(.058,.06,.3),Vector3.zero,Color3.fromRGB(70,72,84)));mark.CFrame=spin*CFrame.Angles(k*math.pi*2/3,0,0)*CFrame.new(0,0,.24)
    local w=Instance.new("WeldConstraint");w.Part0=record;w.Part1=mark;w.Parent=mark;mark.Anchored=false;mark.Massless=true
   end
   local label=small(cylinder(folder,"RecordLabel",.055,.3,spin,c));local w=Instance.new("WeldConstraint");w.Part0=record;w.Part1=label;w.Parent=label;label.Anchored=false;label.Massless=true
   loop(record,live,.65,{CFrame=spin*CFrame.Angles(math.pi*2/3,0,0)},false,Enum.EasingStyle.Linear)
   local arm=small(part(folder,"Tonearm",Vector3.new(.05,.05,.62),desk+Vector3.new(.45,.9,.05),Color3.fromRGB(200,204,212),Enum.Material.Metal));arm.Orientation=Vector3.new(0,-28,0)
   small(upright(folder,"TonearmBase",.12,.16,desk+Vector3.new(.55,.84,.3),Color3.fromRGB(200,204,212),Enum.Material.Metal))
   local crate=base+Vector3.new(0,.3,-1.05)
   part(folder,"RecordCrate",Vector3.new(1.1,.6,.55),crate,Color3.fromRGB(150,108,70),Enum.Material.WoodPlanks)
   for k,tint in {c,Color3.fromRGB(240,200,90),Color3.fromRGB(230,90,90),Color3.fromRGB(90,200,230)} do small(part(folder,"RecordSleeve",Vector3.new(.9,.82,.04),crate+Vector3.new(0,.3,-.18+k*.09),tint)) end
   local notes=Instance.new("ParticleEmitter");notes.Name="MusicGlow";notes.Texture="rbxasset://textures/particles/sparkles_main.dds";notes.Color=ColorSequence.new(c,Color3.fromRGB(255,240,210));notes.LightEmission=1
   notes.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.25),NumberSequenceKeypoint.new(1,0)});notes.Transparency=NumberSequence.new(.2,1);notes.Lifetime=NumberRange.new(1.4,2);notes.Rate=4
   notes.Speed=NumberRange.new(.8,1.4);notes.SpreadAngle=Vector2.new(25,25);notes.EmissionDirection=Enum.NormalId.Top;notes.Enabled=live;notes.Parent=record
  end
 end
 R.BuildMenu(model,themeId,folder)
 return folder
end
-- Player-character wearables (Coins items): one part showing the item's textured mesh around `anchor` (head CFrame
-- for Hat/Glasses, torso CFrame for Back). `s` scales a 1.2-stud R15 head; `lift` raises a hat above avatar hair.
-- Server welds the part, thumbnails anchor it.
function R.Wearable(parent,item,anchor,s,lift)
 local m=item.Mesh;if not m then return {} end
 local k=(m.Scale or 1)*s;local o=m.Offset or {0,0,0}
 local p=Instance.new("Part");p.Name="Wearable";p.Size=Vector3.new(m.Size[1],m.Size[2],m.Size[3])*k
 p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=false
 local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.FileMesh
 mesh.MeshId="rbxassetid://"..m.Id;mesh.TextureId="rbxassetid://"..m.Texture;mesh.Scale=Vector3.one*k;mesh.Parent=p
 p.CFrame=anchor*CFrame.new(o[1]*s,o[2]*s+(lift or 0),o[3]*s)*CFrame.Angles(0,math.rad(m.Turn or 0),0)
 if m.Glow then local light=Instance.new("PointLight");light.Color=col(m.Glow);light.Brightness=1.4;light.Range=7*k;light.Parent=p end
 p.Parent=parent
 return {p}
end
-- Shop employee figure (Chef/Waiter/Technician/Stocker) built around `root` (the foot, facing -Z): face, hair,
-- body, limbs and role uniform. Reuses an existing Body/Head part in `m` (ShopService spawnWorker).
local WORKER_LOOK={ -- skin, hair, pants, shoes
 Chef={Color3.fromRGB(224,182,146),Color3.fromRGB(64,42,30),Color3.fromRGB(58,60,66),Color3.fromRGB(24,26,30)},
 Waiter={Color3.fromRGB(176,126,92),Color3.fromRGB(26,28,34),Color3.fromRGB(28,32,42),Color3.fromRGB(16,16,20)},
 Technician={Color3.fromRGB(238,200,168),Color3.fromRGB(150,70,42),Color3.fromRGB(49,103,151),Color3.fromRGB(92,64,44)},
 Stocker={Color3.fromRGB(150,104,76),Color3.fromRGB(214,170,92),Color3.fromRGB(70,66,60),Color3.fromRGB(232,230,222)},
}
function R.WorkerFigure(m,root,kind)
 local look=WORKER_LOOK[kind] or WORKER_LOOK.Stocker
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
 local body=m:FindFirstChild("Body") or part("Body",Vector3.new(1.7,1.75,1),Vector3.new(0,2.68,0),top)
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
 return m
end
-- Staff outfit colors on an employee figure: uniform parts take the outfit color, trim takes its accent; with no
-- outfit each part returns to its UniformBaseColor.
function R.StaffColors(m,outfit)
 for _,p in m:GetChildren() do if p:IsA("BasePart") then
  if not p:GetAttribute("UniformBaseColor") then p:SetAttribute("UniformBaseColor",p.Color) end
  if p.Name=="Body" or p.Name:find("Arm") or p.Name:find("Apron") or p.Name=="ToolBelt" then p.Color=outfit and col(outfit.Color) or p:GetAttribute("UniformBaseColor")
  elseif p.Name=="Neckerchief" or p.Name=="SafetyStripe" or p.Name=="BowTie" then p.Color=outfit and col(outfit.Accent) or p:GetAttribute("UniformBaseColor") end
 end end
end
-- Employee outfit gear (StaffStyle). Worker NPCs (ShopService spawnWorker): head ball 1.4 at y 4.2 above the
-- WorkerRoot foot, body 1.8x2x1 at y 2.5 (front face z -.5). Parts are anchored and follow the worker's PivotTo.
function R.StaffGear(m,root,outfit,parent)
 local gear=Instance.new("Model");gear.Name="StyleAccessory"
 local main,accent=col(outfit.Color),col(outfit.Accent)
 local function bit(name,size,cf,color,material,shape)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=root*cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
  p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false;if shape then p.Shape=shape end
  p:SetAttribute("WorkerRest",cf);p:SetAttribute("WorkerGroup","Body") -- client smoothing places it with the body
  p.Parent=gear;return p
 end
 -- Curved band around the head: `count` tangent segments from angle `from` to `to` (0 = facing front).
 local function band(name,y,radius,from,to,count,thick,color,material)
  local step=math.rad(to-from)/count
  for i=0,count-1 do
   local a=math.rad(from)+step*(i+.5)
   bit(name,Vector3.new(2*radius*math.sin(step/2)+.03,thick,.1),CFrame.new(math.sin(a)*radius,y,-math.cos(a)*radius)*CFrame.Angles(0,-a,0),color,material)
  end
 end
 if outfit.Id=="staff_sushi" then
  band("Hachimaki",4.45,.7,0,360,14,.2,accent,Enum.Material.Fabric)
  bit("HachimakiSun",Vector3.new(.06,.26,.26),CFrame.new(0,4.45,-.76)*CFrame.Angles(0,math.pi/2,0),Color3.fromRGB(205,40,48),nil,Enum.PartType.Cylinder)
  bit("HachimakiKnot",Vector3.new(.24,.22,.12),CFrame.new(0,4.45,.77),accent,Enum.Material.Fabric)
  for _,s in {-1,1} do
   bit("HachimakiTail",Vector3.new(.1,.5,.05),CFrame.new(s*.12,4.15,.8)*CFrame.Angles(0,0,s*.35),accent,Enum.Material.Fabric)
   bit("HappiCollar",Vector3.new(.2,1.15,.06),CFrame.new(s*.32,2.95,-.54)*CFrame.Angles(0,0,s*math.rad(-22)),accent,Enum.Material.Fabric)
  end
 elseif outfit.Id=="staff_cyber" then
  band("CyberVisor",4.3,.72,-55,55,5,.2,accent,Enum.Material.Neon)
  bit("Earpiece",Vector3.new(.12,.3,.3),CFrame.new(.72,4.2,0),Color3.fromRGB(30,32,42),Enum.Material.Metal,Enum.PartType.Cylinder)
  bit("MicBoom",Vector3.new(.05,.05,.55),CFrame.new(.66,4.0,-.3)*CFrame.Angles(0,math.rad(-25),0),Color3.fromRGB(30,32,42),Enum.Material.Metal)
  bit("MicTip",Vector3.new(.1,.1,.1),CFrame.new(.55,3.98,-.55),accent,Enum.Material.Neon,Enum.PartType.Ball)
  for _,s in {-1,1} do bit("CyberPiping",Vector3.new(.06,1.9,.04),CFrame.new(s*.86,2.5,-.52),accent,Enum.Material.Neon) end
  bit("CyberChest",Vector3.new(1.2,.06,.04),CFrame.new(0,3.25,-.52),accent,Enum.Material.Neon)
 else -- staff_barista (Cafe Team)
  bit("ScarfKnot",Vector3.new(.3,.3,.3),CFrame.new(0,3.38,-.64),accent,Enum.Material.Fabric,Enum.PartType.Ball)
  for _,s in {-1,1} do bit("ScarfEnd",Vector3.new(.18,.45,.05),CFrame.new(s*.1,3.05,-.62)*CFrame.Angles(0,0,s*.25),accent,Enum.Material.Fabric) end
  bit("ChestPocket",Vector3.new(.36,.36,.05),CFrame.new(.6,3.0,-.53),main:Lerp(Color3.new(1,1,1),.2),Enum.Material.Fabric)
  bit("Pen",Vector3.new(.06,.3,.06),CFrame.new(.52,3.2,-.57),Color3.fromRGB(40,40,46))
  bit("NameTag",Vector3.new(.5,.2,.04),CFrame.new(-.6,3.15,-.53),Color3.fromRGB(250,244,228))
  bit("NameTagStripe",Vector3.new(.5,.05,.045),CFrame.new(-.6,3.22,-.535),main)
  bit("BeanPin",Vector3.new(.16,.22,.06),CFrame.new(-.6,2.85,-.54),Color3.fromRGB(96,58,36))
 end
 gear.Parent=parent or m
 return gear
end
-- Player crew apron (TeamStyle) welded to an R15 or R6 character. Tapered bib and flared skirt, stitched
-- edges and an embroidered crew motif (SurfaceGui frames, not extra parts), neck straps with buttons, crossed
-- back straps, waist band with a bow, pocket with a pen and a crew hem (Sakura ruffles / Midnight piping).
-- No armband: a box around the arm sticks out on slim avatar arms.
local function guiOn(p,face)
 local g=Instance.new("SurfaceGui");g.Face=face or Enum.NormalId.Front;g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=80;g.Parent=p;return g
end
local function dot(g,x,y,w,h,color,round,rot)
 local f=Instance.new("Frame");f.AnchorPoint=Vector2.new(.5,.5);f.BorderSizePixel=0;f.BackgroundColor3=color;f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(w,h);f.Rotation=rot or 0
 if round then local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=f end
 f.Parent=g;return f
end
local function stitches(g,w,h,inset,color,skipTop)
 local dash,gap=6,4
 for x=inset+dash/2,w-inset-dash/2,dash+gap do
  if not skipTop then dot(g,x,inset,dash,2,color) end
  dot(g,x,h-inset,dash,2,color)
 end
 for y=inset+dash/2,h-inset-dash/2,dash+gap do dot(g,inset,y,2,dash,color);dot(g,w-inset,y,2,dash,color) end
end
local function blossom(g,x,y,d,petal,center)
 for i=0,4 do local a=i*math.pi*2/5-math.pi/2;dot(g,x+math.cos(a)*d*.3,y+math.sin(a)*d*.3,d*.46,d*.46,petal,true) end
 dot(g,x,y,d*.26,d*.26,center,true)
end
local function sparkle(g,x,y,s,color) dot(g,x,y,s,s*.34,color,true);dot(g,x,y,s*.34,s,color,true) end
local function moon(g,x,y,d,color,bg)
 dot(g,x,y,d,d,color,true);dot(g,x+d*.3,y-d*.16,d*.86,d*.86,bg,true)
end
function R.CrewApron(char,item,parent)
 local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso");if not torso then return nil end
 local lower=char:FindFirstChild("LowerTorso")
 local folder=Instance.new("Folder");folder.Name="StyleCrewApron"
 local main,accent=col(item.Color),col(item.Accent)
 local sakura=item.Id=="team_sakura"
 local cream=Color3.fromRGB(252,246,236)
 local thread=sakura and cream or accent
 local motifA=sakura and Color3.fromRGB(255,190,210) or accent
 local function piece(name,size,cf,color,weldTo,material,class)
  local p=Instance.new(class or "Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.Fabric
  p.Anchored=false;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=false;p.Parent=folder
  local w=Instance.new("WeldConstraint");w.Part0=weldTo;w.Part1=p;w.Parent=p;return p
 end
 local function round(p,shape) local m=Instance.new("SpecialMesh");m.MeshType=shape or Enum.MeshType.Sphere;m.Parent=p;return p end
 -- Panel with optional side wedges that widen it toward the bottom (right angle at the bottom, next to the panel).
 local function panel(name,cf,w,h,taper,color,weldTo)
  local p=piece(name,Vector3.new(w,h,.08),cf,color,weldTo)
  if taper>0 then for _,s in {-1,1} do
   piece(name.."Flare",Vector3.new(.08,h,taper),cf*CFrame.new(s*(w/2+taper/2),0,0)*CFrame.Angles(0,-s*math.pi/2,0),color,weldTo,nil,"WedgePart")
  end end
  return p
 end
 local X,Y,Z=torso.Size.X,torso.Size.Y,torso.Size.Z
 local front=-Z/2-.05
 local waist=lower and -Y/2+.1 or -Y*.1
 local bibTop=Y/2-.14
 local bibH=bibTop-waist
 local bibW=X*.46
 local bibCF=torso.CFrame*CFrame.new(0,(bibTop+waist)/2,front)
 local bib=panel("ApronBib",bibCF,bibW,bibH,X*.06,main,torso)
 piece("ApronBibHem",Vector3.new(bibW,.08,.09),bibCF*CFrame.new(0,bibH/2-.04,-.005),thread,torso)
 do -- bib stitching and the crew motif
  local g=guiOn(bib);local w,h=bibW*80,bibH*80
  stitches(g,w,h,5,thread,true)
  if sakura then
   blossom(g,w*.5,h*.36,math.min(w,h)*.5,motifA,Color3.fromRGB(255,214,120))
   blossom(g,w*.24,h*.62,math.min(w,h)*.22,cream,Color3.fromRGB(255,214,120))
   blossom(g,w*.76,h*.58,math.min(w,h)*.18,motifA,Color3.fromRGB(255,214,120))
  else
   moon(g,w*.48,h*.36,math.min(w,h)*.42,Color3.fromRGB(255,226,140),main)
   sparkle(g,w*.74,h*.22,math.min(w,h)*.16,accent);sparkle(g,w*.26,h*.58,math.min(w,h)*.12,accent);sparkle(g,w*.7,h*.6,math.min(w,h)*.09,cream)
  end
 end
 -- Neck straps with buttons, over the shoulders into crossed back straps.
 for _,s in {-1,1} do
  local corner=Vector3.new(s*bibW*.4,bibTop,front)
  local shoulder=Vector3.new(s*X*.3,Y/2,front+.03)
  local len=(shoulder-corner).Magnitude+.08
  local mid=(shoulder+corner)/2;local d=shoulder-corner
  piece("ApronStrap",Vector3.new(.14,len,.06),torso.CFrame*CFrame.new(mid)*CFrame.Angles(0,0,math.atan2(-d.X,d.Y)),main,torso)
  piece("StrapButton",Vector3.new(.05,.15,.15),torso.CFrame*CFrame.new(corner+Vector3.new(0,-.02,-.05))*CFrame.Angles(0,math.pi/2,0),thread,torso,Enum.Material.SmoothPlastic).Shape=Enum.PartType.Cylinder
  piece("StrapShoulder",Vector3.new(.14,.05,Z+.12),torso.CFrame*CFrame.new(s*X*.3,Y/2+.02,0),main,torso)
  local a,b=Vector3.new(s*X*.3,Y/2,Z/2+.04),Vector3.new(-s*X*.36,waist+.08,Z/2+.04)
  local bd=a-b
  piece("BackStrap",Vector3.new(.13,bd.Magnitude,.05),torso.CFrame*CFrame.new((a+b)/2+Vector3.new(0,0,s*.005))*CFrame.Angles(0,0,math.atan2(-bd.X,bd.Y)),main,torso)
 end
 -- Waist band and a back bow with two loops and tails.
 local band=piece("ApronBand",Vector3.new(X+.06,.14,Z+.06),torso.CFrame*CFrame.new(0,waist,0),thread,torso)
 local back=band.CFrame*CFrame.new(0,0,Z/2+.09)
 round(piece("BowKnot",Vector3.new(.2,.18,.12),back,thread,torso))
 for _,s in {-1,1} do
  round(piece("BowLoop",Vector3.new(.42,.24,.08),back*CFrame.new(s*.22,.04,0)*CFrame.Angles(0,0,s*math.rad(-18)),thread,torso))
  piece("BowTail",Vector3.new(.1,.5,.04),back*CFrame.new(s*.11,-.3,0)*CFrame.Angles(0,0,s*math.rad(14)),thread,torso)
 end
 -- Skirt hangs from the waist with a slight forward flare so walking legs do not poke through.
 local skirtTo=lower or torso
 local skirtH=lower and lower.Size.Y+1.0 or 1.6
 local top=lower and lower.CFrame*CFrame.new(0,lower.Size.Y/2,-lower.Size.Z/2-.06) or torso.CFrame*CFrame.new(0,waist,front)
 local skirtW=X*.72;local flare=X*.09
 local skirtCF=top*CFrame.Angles(math.rad(7),0,0)*CFrame.new(0,-skirtH/2,0)
 local skirt=panel("ApronSkirt",skirtCF,skirtW,skirtH,flare,main,skirtTo)
 do
  local g=guiOn(skirt);local w,h=skirtW*80,skirtH*80
  stitches(g,w,h,6,thread,true)
  if sakura then
   for _,b in {{.18,.2,.15},{.84,.34,.12},{.2,.84,.1},{.78,.8,.13}} do blossom(g,w*b[1],h*b[2],w*b[3]*1.4,b[1]<.5 and motifA or cream,Color3.fromRGB(255,214,120)) end
  else
   for _,b in {{.16,.2,.1},{.85,.3,.08},{.12,.82,.07},{.88,.78,.09},{.5,.9,.06}} do sparkle(g,w*b[1],h*b[2],w*b[3]*1.6,b[3]>.08 and accent or cream) end
  end
 end
 local pocketCF=skirtCF*CFrame.new(0,skirtH*.12,-.05)
 local pocketW,pocketH=skirtW*.62,skirtH*.3
 local pocket=piece("ApronPocket",Vector3.new(pocketW,pocketH,.04),pocketCF,main:Lerp(Color3.new(1,1,1),.14),skirtTo)
 piece("PocketTrim",Vector3.new(pocketW,.06,.05),pocketCF*CFrame.new(0,pocketH/2-.03,0),thread,skirtTo)
 do local g=guiOn(pocket);local w,h=pocketW*80,pocketH*80;stitches(g,w,h,4,thread,true)
  for y=10,h-8,10 do dot(g,w/2,y,2,6,thread) end end
 local pen=piece("PocketPen",Vector3.new(.42,.07,.07),pocketCF*CFrame.new(-pocketW*.3,pocketH*.38,.0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(36,38,46),skirtTo,Enum.Material.SmoothPlastic);pen.Shape=Enum.PartType.Cylinder
 piece("PenCap",Vector3.new(.12,.085,.085),pen.CFrame*CFrame.new(.17,0,0),thread,skirtTo,Enum.Material.SmoothPlastic).Shape=Enum.PartType.Cylinder
 -- Hem: Sakura gets a two-tone ruffle; Midnight a contrast piping band.
 local hemW=skirtW+flare*2
 if sakura then
  local n=11
  for i=0,n-1 do
   local x=-hemW/2+hemW*(i+.5)/n
   round(piece("HemRuffle",Vector3.new(hemW/n+.05,.2,.08),skirtCF*CFrame.new(x,-skirtH/2,-.01),i%2==0 and cream or motifA,skirtTo))
  end
 else
  piece("HemPiping",Vector3.new(hemW,.1,.09),skirtCF*CFrame.new(0,-skirtH/2+.05,-.005),accent,skirtTo)
 end
 folder.Parent=parent or char
 return folder
end
-- Service celebration (ShopEffect) above `top` (counter surface). Server plays it on each served order; the
-- Style shop preview replays it locally. Returns after scheduling; everything cleans itself up.
function R.ServiceBurst(parent,top,item)
 local color=col(item.Color)
 local anchor=Instance.new("Part");anchor.Name="ServiceCelebration";anchor.Size=Vector3.new(.1,.1,.1);anchor.Position=top+Vector3.new(0,.6,0);anchor.Transparency=1;anchor.Anchored=true;anchor.CanCollide=false;anchor.CanQuery=false;anchor.CanTouch=false;anchor.Parent=parent
 -- Short particle burst: the emitter runs briefly (Enabled replicates; Emit() would only show on the server).
 local function burst(rate,speed,spread,size,life,colors,duration)
  local e=Instance.new("ParticleEmitter");e.Texture="rbxasset://textures/particles/sparkles_main.dds";e.LightEmission=1;e.LightInfluence=0
  e.Color=ColorSequence.new(colors[1],colors[2]);e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size),NumberSequenceKeypoint.new(1,0)})
  e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.7,.2),NumberSequenceKeypoint.new(1,1)})
  e.Lifetime=NumberRange.new(life*.7,life);e.Speed=NumberRange.new(speed*.6,speed);e.SpreadAngle=Vector2.new(spread,spread);e.Acceleration=Vector3.new(0,-4,0)
  e.RotSpeed=NumberRange.new(-180,180);e.Rate=rate;e.EmissionDirection=Enum.NormalId.Top;e.Parent=anchor
  task.delay(duration or .25,function() e.Enabled=false end)
 end
 local function glyph(text,size,offset,rise,sway,delay)
  local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(4,4);g.StudsOffset=offset;g.AlwaysOnTop=true;g.LightInfluence=0;g.Parent=anchor
  local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundTransparency=1;label.Text=text;label.TextColor3=color;label.TextScaled=true;label.Font=Enum.Font.GothamBlack;label.Parent=g
  local stroke=Instance.new("UIStroke");stroke.Color=Color3.new(1,1,1);stroke.Thickness=2;stroke.Transparency=.3;stroke.Parent=label
  task.delay(delay,function()
   Tween:Create(g,TweenInfo.new(.25,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(size,size)}):Play()
   Tween:Create(g,TweenInfo.new(1.15,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{StudsOffset=offset+rise}):Play()
   if sway~=0 then Tween:Create(label,TweenInfo.new(.38,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,2,true),{Rotation=sway}):Play() end
   Tween:Create(label,TweenInfo.new(.5,Enum.EasingStyle.Linear,Enum.EasingDirection.In,0,false,.7),{TextTransparency=1}):Play()
   Tween:Create(stroke,TweenInfo.new(.5,Enum.EasingStyle.Linear,Enum.EasingDirection.In,0,false,.7),{Transparency=1}):Play()
  end)
 end
 local life=1.6
 if item.Id=="serve_hearts" then
  -- Heart Service: a soft pink puff, then hearts that float up and sway side to side.
  burst(40,5,30,.45,1,{color,Color3.fromRGB(255,220,232)},.3)
  for i=1,6 do glyph("♥",30+(i%3)*8,Vector3.new((i-3.5)*.55,0,0),Vector3.new((i-3.5)*.25,2.4+(i%2)*.7,0),i%2==0 and 14 or -14,i*.07) end
 elseif item.Id=="serve_gold" then
  -- Golden Service: an expanding gold glow, a light flash and spinning coins that pop up and fall back.
  local gold=Color3.fromRGB(255,196,64)
  burst(70,9,22,.6,1.1,{gold,Color3.fromRGB(255,245,200)},.3)
  local glowBall=Instance.new("Part");glowBall.Name="GoldGlow";glowBall.Shape=Enum.PartType.Ball;glowBall.Size=Vector3.new(.6,.6,.6);glowBall.Position=top+Vector3.new(0,.6,0)
  glowBall.Material=Enum.Material.Neon;glowBall.Color=gold;glowBall.Transparency=.35;glowBall.Anchored=true;glowBall.CanCollide=false;glowBall.CanQuery=false;glowBall.CanTouch=false;glowBall.CastShadow=false;glowBall.Parent=anchor
  Tween:Create(glowBall,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(3.6,3.6,3.6),Transparency=1}):Play()
  local flash=Instance.new("PointLight");flash.Color=gold;flash.Range=14;flash.Brightness=4;flash.Parent=anchor
  Tween:Create(flash,TweenInfo.new(.8,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Brightness=0}):Play()
  for i=1,9 do
   local a=i/9*math.pi*2;local out=Vector3.new(math.cos(a),0,math.sin(a))*(1.1+(i%3)*.4)
   local coin=Instance.new("Part");coin.Name="GoldCoin";coin.Shape=Enum.PartType.Cylinder;coin.Size=Vector3.new(.08,.46,.46);coin.Material=Enum.Material.Foil;coin.Color=gold
   coin.Anchored=true;coin.CanCollide=false;coin.CanQuery=false;coin.CanTouch=false;coin.CastShadow=false;coin.CFrame=CFrame.new(top+Vector3.new(0,.3,0));coin.Parent=anchor
   local peak=top+out*.55+Vector3.new(0,2.2+(i%2)*.6,0)
   Tween:Create(coin,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CFrame=CFrame.new(peak)*CFrame.Angles(0,a,math.pi)}):Play()
   task.delay(.45,function() if coin.Parent then Tween:Create(coin,TweenInfo.new(.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{CFrame=CFrame.new(top+out+Vector3.new(0,.1,0))*CFrame.Angles(0,a*2,math.pi*2),Transparency=1}):Play() end end)
  end
  life=1.8
 else
  -- Star Service: a bright sparkle fountain and stars that pop, fan out and spin.
  burst(55,8,35,.5,.9,{color,Color3.fromRGB(255,255,230)},.25)
  for i=1,5 do glyph("★",34+(i==3 and 14 or 0),Vector3.new(0,.2,0),Vector3.new((i-3)*.9,2.2+math.abs(i-3)*-.25+.6,0),0,0) end
  for _,g in anchor:GetChildren() do if g:IsA("BillboardGui") then local l=g:FindFirstChildOfClass("TextLabel");if l then Tween:Create(l,TweenInfo.new(1.1,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Rotation=200}):Play() end end end
 end
 task.delay(life,function() anchor:Destroy() end)
 return life
end
return R

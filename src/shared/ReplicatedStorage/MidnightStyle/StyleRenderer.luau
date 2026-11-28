local Catalog=require(script.Parent.StyleCatalog)
local Recipes=require(script.Parent.RecipeCatalog)
local FoodFactory=require(script.Parent.FoodFactory)
local R={}
local function col(rgb) return Color3.fromRGB(unpack(rgb)) end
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
 local gui=p:FindFirstChildOfClass("SurfaceGui");gui.LightInfluence=0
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
   local made={glowSign(folder,"BladeSign",text,at(side*16,5.6,-10.2),Vector2.new(1.05,4),color)}
   for _,bar in {{Vector3.new(1.15,.08,.08),Vector3.new(0,2.05,0)},{Vector3.new(1.15,.08,.08),Vector3.new(0,-2.05,0)},{Vector3.new(.08,4.1,.08),Vector3.new(-.56,0,0)},{Vector3.new(.08,4.1,.08),Vector3.new(.56,0,0)}} do
    table.insert(made,lit(part(folder,"BladeNeon",bar[1],at(side*16,5.6,-10.28)+bar[2],color,neon)))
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
   local s=glowSign(folder,"BladeSign",text,at(side*16,5.6,-10.2),Vector2.new(1.05,4.6),side<0 and Color3.fromRGB(255,82,98) or Color3.fromRGB(110,236,230),Enum.Font.Cartoon)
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
   elseif id=="front_sakura" then
    part(folder,"DumplingMascot",Vector3.new(3.8,2.3,1.15),mascotCenter+Vector3.new(0,.25,0),Color3.fromRGB(255,233,210))
    for _,x in {-1.05,-.52,0,.52,1.05} do local pleat=part(folder,"DumplingPleat",Vector3.new(.22,.75,.24),mascotCenter+Vector3.new(x,.95,-.5),c);pleat.Rotation=Vector3.new(0,0,x*18) end
    mascotFace(folder,mascotCenter+Vector3.new(0,.15,0),.58,mascotCenter.Z-.64)
    for _,x in {-6,6} do for i=1,5 do local a=i*math.pi*2/5
     local petal=part(folder,"SakuraPetal",Vector3.new(.85,.85,.3),position+Vector3.new(x+math.cos(a)*.55,2+math.sin(a)*.55,0),c);petal.Shape=Enum.PartType.Ball;petal.CastShadow=false
    end local center=part(folder,"BlossomCenter",Vector3.new(.45,.45,.35),position+Vector3.new(x,2,-.1),Color3.fromRGB(255,215,115));center.Shape=Enum.PartType.Ball end
   elseif id=="front_cosmic" then
    part(folder,"ThaiTeaCupMascot",Vector3.new(2.5,3.1,1.25),mascotCenter,Color3.fromRGB(240,151,57))
    part(folder,"TeaMilkCap",Vector3.new(2.5,.6,1.3),mascotCenter+Vector3.new(0,1.05,0),Color3.fromRGB(255,239,202),Enum.Material.Neon)
    local straw=part(folder,"CosmicStraw",Vector3.new(.2,2.1,.2),mascotCenter+Vector3.new(.65,1.75,.05),Color3.fromRGB(118,230,239),Enum.Material.Neon);straw.Rotation=Vector3.new(0,0,-12)
    mascotFace(folder,mascotCenter,.48,mascotCenter.Z-.7)
    for i=1,16 do local a=i*math.pi*2/16;local b=(i+1)*math.pi*2/16
     local from=mascotCenter+Vector3.new(math.cos(a)*2.1,math.sin(a)*.45,math.sin(a)*.72)
     local to=mascotCenter+Vector3.new(math.cos(b)*2.1,math.sin(b)*.45,math.sin(b)*.72)
     local ring=part(folder,"PlanetRing",Vector3.new(.12,.12,(to-from).Magnitude+.04),(from+to)/2,Color3.fromRGB(130,221,234),Enum.Material.Neon);ring.CFrame=CFrame.lookAt((from+to)/2,to);ring.CastShadow=false
    end
    for _,x in {-5,5} do local star=part(folder,"RoofStar",Vector3.new(.8,.8,.12),position+Vector3.new(x,2.1,0),Color3.fromRGB(248,213,119),Enum.Material.Neon);star.Rotation=Vector3.new(0,0,45) end
   end
  elseif id=="decor_plant" then
   for _,x in {-.9,.9} do
    part(folder,"PlantPot",Vector3.new(1,1,1),base+Vector3.new(x,.5,0),Color3.fromRGB(167,112,75))
    part(folder,"PlantStem",Vector3.new(.15,1.2,.15),base+Vector3.new(x,1.5,0),c)
    local leaf=part(folder,"PlantLeaves",Vector3.new(1.4,1,1.4),base+Vector3.new(x,2,0),c);leaf.Shape=Enum.PartType.Ball
   end
  elseif id=="decor_aquarium" then
   part(folder,"TankStand",Vector3.new(4,1.7,1.8),base+Vector3.new(0,.85,0),Color3.fromRGB(42,54,62))
   local glass=part(folder,"AquariumGlass",Vector3.new(4,2,1.8),base+Vector3.new(0,2.7,0),c,Enum.Material.Glass);glass.Transparency=.45
   for i=-1,1 do local fish=part(folder,"Fish",Vector3.new(.45,.25,.16),base+Vector3.new(i,2.7+i*.3,-.4),Color3.fromRGB(255,184,86));fish.Shape=Enum.PartType.Ball end
   part(folder,"TankLid",Vector3.new(4.2,.2,2),base+Vector3.new(0,3.8,0),Color3.fromRGB(33,48,58))
  elseif id=="decor_neon" then
   sign(folder,"PersonalSign","OPEN LATE",base,Vector2.new(5,1.4),c)
  elseif id=="decor_speaker" then
   for _,x in {-1.3,1.3} do
    part(folder,"Speaker",Vector3.new(1.3,2.4,1.1),base+Vector3.new(x,1.2,0),Color3.fromRGB(32,35,45))
    for _,y in {.65,1.65} do local cone=part(folder,"SpeakerCone",Vector3.new(.8,.8,.13),base+Vector3.new(x,y,-.6),c);cone.Shape=Enum.PartType.Ball end
   end
   part(folder,"RecordDesk",Vector3.new(1.2,1.3,1.4),base+Vector3.new(0,.65,0),c)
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
return R

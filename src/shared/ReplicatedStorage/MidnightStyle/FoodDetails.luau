-- Recognizable food silhouettes shared by menu, HUD, stations and served meals.
local D={}
local supported={SIGNATURE_RICE=true,BG_DUMPLINGS=true,BG_TOFU=true,BG_JASMINE=true,SP_PIZZA=true,SP_BURGER=true,SP_SODA=true,CA_CROISSANT=true,CA_CLUB=true,CA_LATTE=true,JP_RAMEN=true,JP_SUSHI=true,JP_MATCHA=true,BK_PAD_THAI=true,BK_BASIL_RICE=true,BK_THAI_TEA=true,XM_ROAST=true,SK_CHICKEN=true}
function D.Supports(id) return supported[id]==true end
function D.Build(recipe,parent,name,baseBuild,recipes)
 local id=recipe.Id
 local cream=Color3.fromRGB(248,235,207);local gold=Color3.fromRGB(218,153,64)
 local green=Color3.fromRGB(76,139,58);local red=Color3.fromRGB(204,67,43)
 local m
 local bases={SIGNATURE_RICE="FRIED RICE",JP_RAMEN="NOODLES",BG_TOFU="FRIED RICE",BK_BASIL_RICE="FRIED RICE",SP_BURGER="RD_BURGER"}
 if bases[id] then m=baseBuild(recipes.Get(bases[id]),nil,name or id) else m=Instance.new("Model");m.Name=name or id end
 local function p(n,size,pos,color,rotation)
  local a=Instance.new("Part");a.Name=n;a.Size=size;a.CFrame=CFrame.new(pos)*(rotation or CFrame.identity);a.Color=color
  a.Anchored=true;a.CanCollide=false;a.CanTouch=false;a.CanQuery=false;a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth;a.Parent=m;return a
 end
 local function ball(n,size,pos,color)
  local a=p(n,size,pos,color);local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=a;return a
 end
 local function cyl(n,diam,h,pos,color,rot)
  local a=p(n,Vector3.new(h,diam,diam),pos,color,rot or CFrame.Angles(0,0,math.pi/2));a.Shape=Enum.PartType.Cylinder;return a
 end
 local function line(n,a,b,width,color)
  return p(n,Vector3.new(width,width,(b-a).Magnitude+width/2),(a+b)/2,color,CFrame.lookAt(a,b).Rotation)
 end
 local function plate()
  ball("CeramicPlate",Vector3.new(2.35,.15,2),Vector3.new(0,.13,0),cream)
 end
 local function remove(names)
  for _,a in m:GetChildren() do if names[a.Name] then a:Destroy() end end
 end
 if not m.PrimaryPart then local root=p("Root",Vector3.new(.02,.02,.02),Vector3.zero,cream);root.Transparency=1;m.PrimaryPart=root end
 if id=="SIGNATURE_RICE" then
  remove({FriedEggWhite=true,FriedEggYolk=true,CucumberSlice=true,CucumberCenter=true})
  for i=1,4 do
   local x=(i-2.5)*.29
   local meat=ball("GrilledChickenSlice",Vector3.new(.24,.17,.79),Vector3.new(x,.86,0),Color3.fromRGB(178,112,54))
   meat.Rotation=Vector3.new(0,-15,0)
   for j=1,2 do line("GrillMark",Vector3.new(x-.08,.96,-.3+j*.21),Vector3.new(x+.08,.96,-.3+j*.21),.026,Color3.fromRGB(94,59,33)) end
  end
  for i=1,3 do ball("HerbGarnish",Vector3.new(.19,.04,.27),Vector3.new(-.55+i*.14,.99,.37),green) end
 elseif id=="JP_RAMEN" then
  remove({Meatball=true,EggSlice=true,EggYolk=true})
  for i=1,2 do
   ball("ChashuPork",Vector3.new(.46,.1,.39),Vector3.new(-.38+(i-1)*.38,.87,.37),Color3.fromRGB(180,109,74))
   ball("PorkFatCenter",Vector3.new(.29,.025,.23),Vector3.new(-.38+(i-1)*.38,.93,.37),Color3.fromRGB(234,184,142))
  end
  ball("RamenEggWhite",Vector3.new(.46,.1,.35),Vector3.new(-.4,.88,-.38),cream)
  ball("SoftEggYolk",Vector3.new(.24,.06,.21),Vector3.new(-.4,.95,-.38),Color3.fromRGB(249,165,29))
  p("NoriSheet",Vector3.new(.5,.55,.035),Vector3.new(.25,1,-.56),Color3.fromRGB(36,61,40),CFrame.Angles(math.rad(-15),0,math.rad(12)))
 elseif id=="BG_TOFU" or id=="BK_BASIL_RICE" then
  remove({FriedEggWhite=id=="BG_TOFU",FriedEggYolk=id=="BG_TOFU",CucumberSlice=true,CucumberCenter=true,Pea=true,CarrotDice=true})
  if id=="BG_TOFU" then
   for i=1,6 do
    local x=(i%3-1)*.42;local z=(math.floor((i-1)/3)-.5)*.48
    p("GoldenTofuCube",Vector3.new(.32,.27,.31),Vector3.new(x,.82,z),Color3.fromRGB(219,169,85))
    p("TofuSoftTop",Vector3.new(.25,.025,.24),Vector3.new(x,.97,z),cream)
   end
  else
   for i=1,16 do
    local r=math.sqrt(i/17);local a=i*2.4
    ball("MincedPork",Vector3.new(.18,.1,.14),Vector3.new(math.cos(a)*r*.6,.78,math.sin(a)*r*.48),Color3.fromRGB(139,85,49))
   end
   for i=1,5 do p("ChiliSlice",Vector3.new(.08,.04,.16),Vector3.new(math.sin(i)*.5,.86,math.cos(i)*.4),red,CFrame.Angles(0,i,0)) end
  end
  for i=1,7 do ball(id=="BG_TOFU" and "BokChoy" or "BasilLeaf",Vector3.new(.22,.045,.35),Vector3.new(math.sin(i*2)*.6,.84,math.cos(i*2)*.45),green).Rotation=Vector3.new(0,i*37,0) end
 elseif id=="SP_BURGER" then
  for _,a in m:GetChildren() do
   if a.Name=="TopBun" or a.Name=="BottomBun" then a.Color=Color3.fromRGB(71,53,88)
   elseif a.Name=="SesameSeed" then a.Color=Color3.fromRGB(210,222,255) end
  end
  p("StarPickStem",Vector3.new(.035,.5,.035),Vector3.new(0,1.9,0),cream)
  for i=1,5 do local a=i*math.pi*2/5
   line("StarPick",Vector3.new(0,2.2,0),Vector3.new(math.cos(a)*.18,2.2+math.sin(a)*.18,0),.055,Color3.fromRGB(155,207,246))
  end
 elseif id=="BG_DUMPLINGS" then
  plate()
  for i=1,4 do
   local x=(i%2-.5)*.85;local z=(math.floor((i-1)/2)-.5)*.7
   ball("DumplingBody",Vector3.new(.72,.4,.43),Vector3.new(x,.43,z),cream)
   for j=-2,2 do
    local pleat=p("FoldedPleat",Vector3.new(.055,.19,.13),Vector3.new(x+j*.11,.62-math.abs(j)*.025,z),Color3.fromRGB(230,213,175))
    pleat.Rotation=Vector3.new(0,0,j*15)
   end
  end
  ball("SoySauceDish",Vector3.new(.54,.11,.5),Vector3.new(.76,.25,.66),Color3.fromRGB(69,78,66))
  ball("SoySauce",Vector3.new(.42,.025,.38),Vector3.new(.76,.32,.66),Color3.fromRGB(71,42,25))
 elseif id=="JP_SUSHI" then
  local tray=p("SushiTray",Vector3.new(2.2,.12,1.75),Vector3.new(0,.12,0),Color3.fromRGB(55,51,48))
  for i=1,4 do
   local x=(i%2-.5)*.66;local z=(math.floor((i-1)/2)-.5)*.7
   cyl("NoriWrap",.55,.4,Vector3.new(x,.39,z),Color3.fromRGB(32,53,37))
   cyl("SushiRice",.45,.025,Vector3.new(x,.6,z),Color3.fromRGB(253,246,224))
   p("SalmonCenter",Vector3.new(.16,.035,.16),Vector3.new(x-.06,.63,z),Color3.fromRGB(239,132,97))
   p("CucumberCenter",Vector3.new(.09,.035,.14),Vector3.new(x+.1,.63,z),green)
  end
  ball("Wasabi",Vector3.new(.25,.17,.23),Vector3.new(.83,.26,.52),Color3.fromRGB(159,187,91))
  for i=1,3 do ball("PickledGinger",Vector3.new(.27,.045,.22),Vector3.new(.75,.25+i*.035,-.5+i*.04),Color3.fromRGB(243,173,153)) end
 elseif id=="CA_CROISSANT" then
  plate()
  for i=-4,4 do
   local a=i*.27
   local b=ball("LaminatedPastry",Vector3.new(.38-math.abs(i)*.035,.5-math.abs(i)*.052,.78-math.abs(i)*.075),Vector3.new(math.sin(a)*.84,.43-math.abs(i)*.017,math.cos(a)*.55-.3),i%2==0 and Color3.fromRGB(215,142,58) or Color3.fromRGB(235,172,83))
   b.Rotation=Vector3.new(0,-math.deg(a),0)
  end
  for _,x in {-.88,.88} do ball("CurledPastryTip",Vector3.new(.25,.2,.37),Vector3.new(x,.29,-.19),gold) end
 elseif id=="CA_CLUB" then
  plate()
  for _,x in {-.52,.52} do
   for level,layer in {{.26,.12,cream},{.36,.075,green},{.44,.075,red},{.53,.12,Color3.fromRGB(220,174,124)},{.64,.11,cream},{.74,.07,green},{.82,.1,Color3.fromRGB(238,211,151)},{.94,.13,gold}} do
    local a=Instance.new("WedgePart");a.Name=level==8 and "ToastedTriangle" or "SandwichLayer";a.Size=Vector3.new(layer[2],.87,1.25);a.CFrame=CFrame.new(x,layer[1],0)*CFrame.Angles(0,0,math.pi/2);a.Color=layer[3];a.Anchored=true;a.CanCollide=false;a.CanQuery=false;a.CanTouch=false;a.Parent=m
   end
   p("CocktailPick",Vector3.new(.035,.47,.035),Vector3.new(x,1.13,.17),Color3.fromRGB(167,104,58))
  end
 elseif id=="BK_PAD_THAI" then
  plate()
  ball("NoodlePile",Vector3.new(1.65,.28,1.32),Vector3.new(0,.36,0),Color3.fromRGB(179,108,44))
  for strand=1,8 do
   local x=math.sin(strand*2)*.45;local z=math.cos(strand*2)*.35
   for j=1,6 do local a=j*math.pi/3;local b=(j+1)*math.pi/3
    line("FlatRiceNoodle",Vector3.new(x+math.cos(a)*.3,.54,z+math.sin(a)*.17),Vector3.new(x+math.cos(b)*.3,.54,z+math.sin(b)*.17),.055,Color3.fromRGB(223,160,82))
   end
  end
  for i=1,3 do for j=1,5 do local a=j*.9
   ball("CookedShrimp",Vector3.new(.16,.12,.16),Vector3.new((i-2)*.43+math.cos(a)*.14,.62,.26+math.sin(a)*.14),Color3.fromRGB(246,155,115))
  end end
  for i=1,8 do
   line("BeanSprout",Vector3.new(-.72,.55,-.5+i*.09),Vector3.new(-.43,.61,-.53+i*.09),.027,cream)
   p("CrushedPeanut",Vector3.new(.065,.04,.065),Vector3.new(.56,.56,-.5+i*.11),Color3.fromRGB(222,184,119))
  end
  ball("Lime",Vector3.new(.38,.15,.32),Vector3.new(.8,.28,.5),green)
  for i=1,3 do line("GarlicChive",Vector3.new(.5,.56,-.6),Vector3.new(-.3+i*.12,.6,.25),.035,green) end
 elseif id=="SP_PIZZA" then
  plate()
  cyl("BakedCrust",1.96,.18,Vector3.new(0,.31,0),Color3.fromRGB(187,121,59))
  cyl("TomatoSauce",1.77,.045,Vector3.new(0,.42,0),Color3.fromRGB(158,57,43))
  cyl("MeltedCheese",1.68,.04,Vector3.new(0,.46,0),Color3.fromRGB(247,205,113))
  for i=1,7 do local a=i*2.4
   cyl("Pepperoni",.26,.03,Vector3.new(math.cos(a)*.56,.5,math.sin(a)*.56),red)
  end
  for i=1,6 do local a=i*math.pi/3
   line("SliceCut",Vector3.new(0,.49,0),Vector3.new(math.cos(a)*.86,.49,math.sin(a)*.86),.018,Color3.fromRGB(172,117,64))
  end
  for i=1,5 do local a=i*math.pi*2/5
   ball("PurpleOnion",Vector3.new(.17,.04,.07),Vector3.new(math.cos(a)*.39,.53,math.sin(a)*.39),Color3.fromRGB(155,99,177))
  end
 elseif id=="XM_ROAST" then
  -- Holiday roast: a whole golden bird with frilled legs, roast vegetables and gravy on a red-rimmed china plate.
  ball("RedRim",Vector3.new(2.55,.1,2.25),Vector3.new(0,.08,0),Color3.fromRGB(160,32,40))
  ball("ChinaPlate",Vector3.new(2.4,.13,2.1),Vector3.new(0,.13,0),Color3.fromRGB(250,246,236))
  ball("GravyPool",Vector3.new(1.45,.03,1.1),Vector3.new(-.15,.2,0),Color3.fromRGB(112,60,30))
  ball("RoastBird",Vector3.new(1.25,.7,.95),Vector3.new(-.15,.55,0),Color3.fromRGB(176,98,40))
  ball("CrispSkin",Vector3.new(.9,.32,.68),Vector3.new(-.2,.8,0),Color3.fromRGB(201,124,54))
  for _,z in {-.3,.3} do
   ball("RoastLeg",Vector3.new(.44,.32,.36),Vector3.new(.45,.48,z),Color3.fromRGB(160,84,34))
   line("LegBone",Vector3.new(.62,.54,z),Vector3.new(.86,.62,z*1.1),.07,cream)
   ball("PaperFrill",Vector3.new(.14,.14,.14),Vector3.new(.9,.63,z*1.1),Color3.fromRGB(255,255,255))
  end
  for i=1,3 do line("Rosemary",Vector3.new(-.45+i*.12,.98,-.18),Vector3.new(-.3+i*.12,.98,.2),.035,Color3.fromRGB(58,102,52)) end
  for i,pos in {Vector3.new(-.85,.3,-.6),Vector3.new(-.45,.3,-.8),Vector3.new(.05,.3,-.82),Vector3.new(.5,.3,-.68)} do
   local potato=ball("RoastPotato",Vector3.new(.33,.26,.3),pos,i%2==0 and Color3.fromRGB(226,170,80) or Color3.fromRGB(205,146,62));potato.Rotation=Vector3.new(0,i*40,0)
  end
  for i=1,4 do line("RoastCarrot",Vector3.new(-.9+i*.28,.25,.68),Vector3.new(-.7+i*.28,.27,.86),.1,Color3.fromRGB(230,110,32)) end
  for i=1,6 do ball("GreenPea",Vector3.new(.1,.09,.1),Vector3.new(.45+math.cos(i)*.16,.23,.72+math.sin(i)*.1),Color3.fromRGB(86,156,58)) end
  for i=1,3 do ball("Cranberry",Vector3.new(.1,.1,.1),Vector3.new(-.95+i*.08,.24,.15+i*.06),red) end
 elseif id=="SK_CHICKEN" then
  -- Thai street gai yang: charred skewers on a banana leaf with a sticky-rice basket and jaew dip.
  p("BananaLeaf",Vector3.new(2.5,.06,2),Vector3.new(0,.1,0),Color3.fromRGB(58,128,54),CFrame.Angles(0,math.rad(6),0))
  line("LeafRib",Vector3.new(-1.2,.135,-.12),Vector3.new(1.2,.135,.12),.05,Color3.fromRGB(122,172,82))
  for s,z in {-.55,-.08} do
   line("BambooSkewer",Vector3.new(-1.1,.34,z),Vector3.new(.62,.34,z),.05,Color3.fromRGB(206,176,112))
   for i,x in {-.78,-.43,-.08,.27} do
    ball("GrilledChickenChunk",Vector3.new(.34,.28,.3),Vector3.new(x,.35,z),(i+s)%2==0 and Color3.fromRGB(186,104,40) or Color3.fromRGB(158,82,30))
    for _,dx in {-.06,.06} do p("CharMark",Vector3.new(.04,.02,.26),Vector3.new(x+dx,.49,z),Color3.fromRGB(64,36,20)) end
   end
  end
  cyl("StickyRiceBasket",.62,.56,Vector3.new(.86,.38,-.32),Color3.fromRGB(190,150,90))
  for i=1,3 do cyl("BasketWeave",.64,.04,Vector3.new(.86,.17+i*.13,-.32),Color3.fromRGB(140,102,56)) end
  ball("StickyRice",Vector3.new(.52,.22,.52),Vector3.new(.86,.68,-.32),Color3.fromRGB(250,247,236))
  ball("JaewBowl",Vector3.new(.56,.18,.52),Vector3.new(.5,.2,.6),Color3.fromRGB(52,52,56))
  ball("JaewSauce",Vector3.new(.45,.04,.42),Vector3.new(.5,.28,.6),Color3.fromRGB(140,40,26))
  for i=1,5 do p("ChiliFlake",Vector3.new(.05,.02,.05),Vector3.new(.5+math.cos(i*1.3)*.13,.305,.6+math.sin(i*1.3)*.12),Color3.fromRGB(230,70,40)) end
  for i,x in {-.65,-.3} do
   cyl("CucumberSlice",.32,.06,Vector3.new(x,.17,.62+i*.04),Color3.fromRGB(93,155,64))
   cyl("CucumberFlesh",.26,.065,Vector3.new(x,.17,.62+i*.04),Color3.fromRGB(205,226,150))
  end
  for i=1,3 do ball("ThaiBasil",Vector3.new(.16,.04,.28),Vector3.new(-.05+i*.1,.15,.72),green).Rotation=Vector3.new(0,i*40,0) end
 else
  -- Round cups: visible drink surfaces, ice or foam, and a real curved handle.
  local mug=id=="CA_LATTE" or id=="BG_JASMINE"
  local drink= id=="JP_MATCHA" and Color3.fromRGB(122,165,84) or id=="BK_THAI_TEA" and Color3.fromRGB(210,116,40) or id=="CA_LATTE" and Color3.fromRGB(155,102,61) or id=="BG_JASMINE" and Color3.fromRGB(190,150,58) or Color3.fromRGB(104,125,206)
  if mug then
   ball("Saucer",Vector3.new(1.65,.11,1.5),Vector3.new(0,.1,0),cream)
   cyl("CeramicCup",1.04,.92,Vector3.new(0,.61,0),cream)
   cyl("TeaOrCoffee",.89,.025,Vector3.new(0,1.08,0),drink)
   for i=1,10 do local a=-math.pi/2+(i-1)*math.pi/9
    ball("CupHandle",Vector3.new(.12,.14,.14),Vector3.new(.49+math.cos(a)*.35,.64+math.sin(a)*.31,0),cream)
   end
   if id=="CA_LATTE" then
    for i=1,5 do ball("LatteArtLeaf",Vector3.new(.14+(5-i)*.045,.012,.075),Vector3.new(0,1.102,-.21+i*.075),cream) end
    line("LatteArtStem",Vector3.new(0,1.106,-.25),Vector3.new(0,1.106,.24),.022,cream)
   else
    for i=1,5 do ball("JasminePetal",Vector3.new(.06,.015,.14),Vector3.new(math.cos(i*1.256)*.09,1.11,math.sin(i*1.256)*.09),cream).Rotation=Vector3.new(0,-i*72,0) end
   end
  else
   local glass=cyl("ClearGlass",1,1.5,Vector3.new(0,.8,0),Color3.fromRGB(214,237,239));glass.Transparency=.72;glass.CastShadow=false
   cyl("Drink",.87,1.15,Vector3.new(0,.69,0),drink)
   cyl("GlassBase",.99,.07,Vector3.new(0,.08,0),cream).Transparency=.4
   if id=="JP_MATCHA" then cyl("MilkLayer",.88,.32,Vector3.new(0,.26,0),cream)
   elseif id=="BK_THAI_TEA" then cyl("CreamLayer",.88,.17,Vector3.new(0,1.19,0),Color3.fromRGB(243,205,147)) end
   for i=1,5 do local ice=p("IceCube",Vector3.new(.24,.2,.24),Vector3.new(math.sin(i*2)*.23,1.3,math.cos(i*2)*.23),Color3.fromRGB(232,249,247),CFrame.Angles(0,i,0));ice.Transparency=.3 end
   p("PaperStraw",Vector3.new(.075,1.03,.075),Vector3.new(-.24,1.64,.12),id=="SP_SODA" and Color3.fromRGB(218,180,248) or green,CFrame.Angles(0,0,.12))
   if id=="SP_SODA" then
    for i=1,8 do ball("SodaBubble",Vector3.new(.05,.05,.05),Vector3.new(math.sin(i*2)*.3,.3+i*.12,-.34),Color3.fromRGB(207,230,253)) end
    ball("CitrusGarnish",Vector3.new(.07,.47,.47),Vector3.new(.46,1.35,0),Color3.fromRGB(238,199,75))
   end
  end
 end
 m.Name=name or id;m:SetAttribute("RecipeId",id);m.Parent=parent;return m
end

-- Theme variants keep their base dish's recipe contract (price, minigame, stock, station)
-- but each one changes its vessel, colors and garnish so menus never show identical twins.
local rgb=Color3.fromRGB
local dressers={}
local function kit(m)
 local k={}
 function k.p(n,size,pos,color,rotation)
  local a=Instance.new("Part");a.Name=n;a.Size=size;a.CFrame=CFrame.new(pos)*(rotation or CFrame.identity);a.Color=color
  a.Anchored=true;a.CanCollide=false;a.CanTouch=false;a.CanQuery=false;a.TopSurface=Enum.SurfaceType.Smooth;a.BottomSurface=Enum.SurfaceType.Smooth;a.Parent=m;return a
 end
 function k.ball(n,size,pos,color) local a=k.p(n,size,pos,color);local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=a;return a end
 function k.cyl(n,diam,h,pos,color,rot) local a=k.p(n,Vector3.new(h,diam,diam),pos,color,rot or CFrame.Angles(0,0,math.pi/2));a.Shape=Enum.PartType.Cylinder;return a end
 function k.line(n,a,b,width,color) return k.p(n,Vector3.new(width,width,(b-a).Magnitude+width/2),(a+b)/2,color,CFrame.lookAt(a,b).Rotation) end
 function k.each(names,fn) local i=0;for _,a in m:GetDescendants() do if a:IsA("BasePart") and names[a.Name] then i+=1;fn(a,i) end end end
 function k.color(names,color) k.each(names,function(a) a.Color=color end) end
 function k.remove(names) for _,a in m:GetChildren() do if names[a.Name] then a:Destroy() end end end
 function k.star(n,center,radius,color)
  for i=1,5 do local a=i*math.pi*2/5+math.pi/2;k.line(n,center,center+Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius),.045,color) end
 end
 function k.checker(n,cols,rows,cell,y,c1,c2)
  for x=1,cols do for z=1,rows do
   k.p(n,Vector3.new(cell,.02,cell),Vector3.new((x-(cols+1)/2)*cell,y,(z-(rows+1)/2)*cell),(x+z)%2==0 and c1 or c2)
  end end
 end
 return k
end
local DUMPLING={DumplingBody=true};local PLEAT={FoldedPleat=true}
local function dumplingSpots() local out={};for i=1,4 do out[i]=Vector3.new((i%2-.5)*.85,.43,(math.floor((i-1)/2)-.5)*.7) end;return out end
-- Dumplings (8): steamer, crescent gyoza, shumai, ghosts, flowers, harbor shrimp, moon glow.
dressers.MK_DUMPLINGS=function(k)
 k.remove({CeramicPlate=true,SoySauceDish=true,SoySauce=true})
 k.cyl("BambooSteamer",2.25,.32,Vector3.new(0,.16,0),rgb(196,160,98))
 k.cyl("SteamerBand",2.29,.07,Vector3.new(0,.27,0),rgb(150,112,62))
 k.cyl("SteamerPaper",2.02,.02,Vector3.new(0,.33,0),rgb(240,228,190))
 for i=1,9 do k.p("Scallion",Vector3.new(.07,.035,.07),Vector3.new(math.sin(i*3)*.6,.67,math.cos(i*2)*.45),rgb(78,150,60)) end
 for _,z in {-.12,.12} do k.line("Chopstick",Vector3.new(-1.1,.38,z-.85),Vector3.new(.9,.42,z-.6),.06,rgb(116,75,49)) end
end
dressers.JP_GYOZA=function(k)
 k.remove({CeramicPlate=true,DumplingBody=true,FoldedPleat=true})
 k.p("SlatePlate",Vector3.new(2.4,.12,1.2),Vector3.new(0,.1,-.2),rgb(34,34,40))
 for i=1,5 do
  local x=(i-3)*.44
  k.ball("SearedBottom",Vector3.new(.42,.13,.8),Vector3.new(x,.2,-.2),rgb(182,112,44))
  k.ball("GyozaBody",Vector3.new(.4,.32,.78),Vector3.new(x,.32,-.2),rgb(246,233,204))
  k.p("CrimpEdge",Vector3.new(.07,.06,.7),Vector3.new(x,.48,-.2),rgb(226,206,166))
 end
 k.color({SoySauce=true},rgb(110,40,24))
 for i=1,4 do k.p("ChiliOil",Vector3.new(.06,.02,.06),Vector3.new(.76+math.cos(i*1.6)*.1,.335,.66+math.sin(i*1.6)*.09),rgb(214,58,30)) end
 for i=1,6 do k.p("Scallion",Vector3.new(.06,.03,.06),Vector3.new(-.9+i*.3,.5,-.2+math.sin(i)*.12),rgb(78,150,60)) end
end
dressers.BK_DUMPLINGS=function(k)
 k.remove({DumplingBody=true,FoldedPleat=true})
 k.color({CeramicPlate=true},rgb(32,96,108))
 for _,v in dumplingSpots() do
  k.cyl("ShumaiWrapper",.5,.42,Vector3.new(v.X,.42,v.Z),rgb(246,212,92))
  k.cyl("ShrimpFilling",.42,.05,Vector3.new(v.X,.64,v.Z),rgb(240,150,110))
  k.ball("CrabRoe",Vector3.new(.13,.08,.13),Vector3.new(v.X,.68,v.Z),rgb(246,104,36))
 end
 k.color({SoySauce=true},rgb(206,58,40))
end
dressers.HW_DUMPLINGS=function(k)
 k.color(DUMPLING,rgb(238,238,250));k.color(PLEAT,rgb(214,214,232))
 k.color({CeramicPlate=true},rgb(52,32,66));k.color({SoySauceDish=true},rgb(24,22,28));k.color({SoySauce=true},rgb(236,128,36))
 for _,v in dumplingSpots() do
  for _,dx in {-.12,.12} do k.ball("GhostEye",Vector3.new(.08,.11,.04),Vector3.new(v.X+dx,.47,v.Z-.21),rgb(20,18,24)) end
  k.ball("GhostMouth",Vector3.new(.1,.07,.04),Vector3.new(v.X,.38,v.Z-.21),rgb(20,18,24))
 end
end
dressers.SK_DUMPLINGS=function(k)
 k.remove({CeramicPlate=true})
 k.p("BananaLeaf",Vector3.new(2.45,.06,2),Vector3.new(0,.1,0),rgb(64,140,62),CFrame.Angles(0,math.rad(8),0))
 k.line("LeafRib",Vector3.new(-1.15,.135,-.15),Vector3.new(1.15,.135,.15),.05,rgb(124,176,84))
 k.each(DUMPLING,function(a,i) a.Color=i%2==0 and rgb(247,170,196) or rgb(132,154,232) end)
 k.each(PLEAT,function(a,i) a.Color=rgb(250,232,242) end)
 for i=1,5 do local a=i*math.pi*2/5
  k.ball("OrchidPetal",Vector3.new(.16,.04,.1),Vector3.new(-.8+math.cos(a)*.11,.16,.72+math.sin(a)*.11),rgb(170,92,204)).Rotation=Vector3.new(0,-math.deg(a),0)
 end
 k.ball("OrchidCenter",Vector3.new(.08,.05,.08),Vector3.new(-.8,.18,.72),rgb(250,214,70))
end
dressers.OC_DUMPLINGS=function(k)
 k.color({CeramicPlate=true},rgb(58,122,170))
 for _,v in dumplingSpots() do
  local tail=k.p("ShrimpTail",Vector3.new(.2,.08,.15),Vector3.new(v.X+.38,.5,v.Z),rgb(240,120,80));tail.Rotation=Vector3.new(0,0,-35)
 end
 for i=1,10 do k.line("SeaweedSalad",Vector3.new(-.18+math.sin(i)*.1,.62,-.12+i*.025),Vector3.new(.18+math.cos(i)*.1,.66,.12-i*.025),.035,rgb(52,120,58)) end
 k.color({SoySauceDish=true},rgb(232,236,238))
end
dressers.SP_DUMPLINGS=function(k)
 k.color(DUMPLING,rgb(198,180,242))
 k.each(PLEAT,function(a) a.Color=rgb(150,220,255);a.Material=Enum.Material.Neon end)
 k.color({CeramicPlate=true},rgb(28,32,66));k.color({SoySauce=true},rgb(40,30,92))
 local star=Vector3.new(-.82,.24,.68);k.star("StarGarnish",star,.15,rgb(255,224,110))
 k.ball("CrescentMoon",Vector3.new(.28,.06,.28),Vector3.new(.8,.24,-.66),rgb(255,232,150))
 k.ball("MoonShadow",Vector3.new(.22,.07,.22),Vector3.new(.86,.245,-.62),rgb(28,32,66))
end
-- Chicken rice (5 variants of Signature): crispy, teriyaki bowl, khao man gai, festive, orbit.
local RICE={FriedRiceMound=true,RiceGrain=true}
dressers.MK_CHICKEN_RICE=function(k)
 k.remove({GrilledChickenSlice=true,GrillMark=true})
 k.color({PlateRim=true},rgb(176,52,46))
 k.ball("LettuceLeaf",Vector3.new(.9,.06,.7),Vector3.new(.15,.8,.05),rgb(120,180,70))
 for i=1,4 do local a=i*math.pi/2+.4
  local x,z=math.cos(a)*.3,math.sin(a)*.24
  k.ball("CrispyChicken",Vector3.new(.38,.28,.34),Vector3.new(x,.9,z),rgb(204,132,50))
  for j=1,3 do k.p("Crumb",Vector3.new(.07,.05,.07),Vector3.new(x+math.cos(j*2)*.1,1.03,z+math.sin(j*2)*.09),rgb(236,182,92)) end
 end
end
dressers.JP_CHICKEN_RICE=function(k)
 k.remove({PlateRim=true,PlateWell=true,Pea=true,CarrotDice=true,HerbGarnish=true})
 k.cyl("BowlFoot",1.05,.12,Vector3.new(0,.08,0),rgb(40,18,18))
 k.ball("LacquerBowl",Vector3.new(2.15,.72,1.85),Vector3.new(0,.34,0),rgb(124,26,30))
 k.color({FriedRiceMound=true},rgb(244,240,228));k.color({RiceGrain=true},rgb(252,250,240))
 k.color({GrilledChickenSlice=true},rgb(122,62,28));k.color({GrillMark=true},rgb(60,30,14))
 for i=1,12 do k.p("Sesame",Vector3.new(.04,.02,.08),Vector3.new(math.sin(i*2)*.4,.99,math.cos(i*3)*.3),rgb(250,240,210)) end
 for i=1,4 do k.p("NoriStrip",Vector3.new(.04,.02,.32),Vector3.new(-.2+i*.1,1.0,-.42),rgb(30,46,34),CFrame.Angles(0,math.rad(i*12),0)) end
end
dressers.BK_CHICKEN_RICE=function(k)
 k.remove({Pea=true,CarrotDice=true,GrillMark=true,HerbGarnish=true})
 k.color({PlateRim=true},rgb(168,176,182));k.color({PlateWell=true},rgb(70,140,60))
 k.color({FriedRiceMound=true},rgb(238,226,186));k.color({RiceGrain=true},rgb(246,236,200))
 k.color({GrilledChickenSlice=true},rgb(240,218,176))
 for i=1,3 do
  k.cyl("CucumberSlice",.27,.05,Vector3.new(.9,.3,-.4+i*.25),rgb(93,155,64),CFrame.Angles(0,0,math.pi/2)*CFrame.Angles(.3,0,0))
 end
 k.ball("GingerSoyCup",Vector3.new(.42,.2,.42),Vector3.new(-.85,.32,.62),rgb(232,232,226))
 k.ball("GingerSoySauce",Vector3.new(.33,.04,.33),Vector3.new(-.85,.42,.62),rgb(110,64,30))
 for i=1,3 do k.p("BirdChili",Vector3.new(.05,.03,.05),Vector3.new(-.85+i*.05,.445,.62),rgb(220,40,30)) end
 for i=1,3 do k.ball("Cilantro",Vector3.new(.15,.035,.2),Vector3.new(-.2+i*.15,.99,.3),rgb(66,150,58)) end
end
dressers.XM_CHICKEN_RICE=function(k)
 k.remove({Pea=true,CarrotDice=true})
 k.color({PlateRim=true},rgb(150,28,38))
 for i=1,8 do local a=i*2.4;local r=.25+(i%3)*.15
  k.ball("Cranberry",Vector3.new(.11,.1,.11),Vector3.new(math.cos(a)*r,.83+.1*(1-r),math.sin(a)*r*.8),rgb(186,24,40))
 end
 for _,x in {-.95,.95} do
  for j=-1,1,2 do k.ball("HollyLeaf",Vector3.new(.28,.04,.13),Vector3.new(x+j*.1,.24,.75),rgb(36,110,52)).Rotation=Vector3.new(0,j*35,0) end
  k.ball("HollyBerry",Vector3.new(.08,.08,.08),Vector3.new(x,.27,.8),rgb(214,30,40))
 end
 k.line("RosemarySprig",Vector3.new(-.3,1.0,-.35),Vector3.new(.25,1.02,-.3),.04,rgb(58,102,52))
end
dressers.SP_CHICKEN_RICE=function(k)
 k.color({PlateRim=true},rgb(42,36,84));k.color({PlateWell=true},rgb(24,22,46))
 k.color({FriedRiceMound=true},rgb(128,108,208))
 k.each({RiceGrain=true},function(a,i) a.Color=i%3==0 and rgb(176,160,240) or rgb(146,128,224) end)
 k.color({Pea=true},rgb(110,220,240));k.color({CarrotDice=true},rgb(255,190,90))
 for i=1,22 do local a=i*math.pi*2/22
  local orb=k.ball("OrbitRing",Vector3.new(.07,.07,.07),Vector3.new(math.cos(a)*1.0,.62+math.sin(a)*.18,math.sin(a)*.82),rgb(120,230,255));orb.Material=Enum.Material.Neon
 end
 k.ball("TinyPlanet",Vector3.new(.2,.2,.2),Vector3.new(.98,.66,.1),rgb(255,150,70))
end
-- Shakes (3 variants of Strawberry Shake): cafe kraft cup, snow candy cane, nebula glow.
dressers.CA_SHAKE=function(k)
 k.color({CupBase=true},rgb(196,150,104));k.color({Lid=true},rgb(150,104,70));k.color({Straw=true},rgb(240,236,226))
 k.p("CafeSleeve",Vector3.new(.96,.36,.96),Vector3.new(0,.72,0),rgb(110,72,48))
 k.ball("Strawberry",Vector3.new(.28,.33,.28),Vector3.new(-.08,2.02,0),rgb(214,40,52))
 for i=1,4 do local a=i*math.pi/2 k.ball("StrawberryLeaf",Vector3.new(.14,.03,.07),Vector3.new(-.08+math.cos(a)*.08,2.2,math.sin(a)*.08),rgb(70,140,56)).Rotation=Vector3.new(0,-math.deg(a),0) end
end
dressers.XM_SHAKE=function(k)
 k.remove({Straw=true})
 k.color({CupBase=true},rgb(250,250,252));k.color({Drink=true},rgb(250,204,214))
 for _,y in {.38,.76,1.14} do k.p("CandyStripe",Vector3.new(.95,.09,.95),Vector3.new(0,y,0),rgb(206,32,44)) end
 for i=0,5 do k.cyl("CandyCane",.09,.14,Vector3.new(.22,1.82+i*.12,0),i%2==0 and rgb(214,30,44) or rgb(255,255,255),CFrame.identity*CFrame.Angles(0,0,math.pi/2)) end
 k.line("CandyHook",Vector3.new(.22,2.52,0),Vector3.new(.06,2.56,0),.09,rgb(214,30,44))
 for i=1,6 do k.p("Snowflake",Vector3.new(.05,.02,.05),Vector3.new(math.sin(i*2)*.25,1.93,math.cos(i*2)*.25),rgb(220,240,255)) end
end
dressers.SP_SHAKE=function(k)
 k.color({CupBase=true},rgb(30,28,62));k.color({Drink=true},rgb(150,90,220));k.color({Lid=true},rgb(110,200,240))
 k.color({Cream=true},rgb(222,204,255))
 k.each({Straw=true},function(a) a.Color=rgb(120,230,255);a.Material=Enum.Material.Neon end)
 k.p("NebulaBand",Vector3.new(.95,.22,.95),Vector3.new(0,.42,0),rgb(70,140,230))
 for i=1,7 do k.ball("StarSprinkle",Vector3.new(.06,.06,.06),Vector3.new(math.sin(i*2)*.26,1.86,math.cos(i*2)*.26),rgb(255,228,110)) end
end
-- Pizzas (2 variants of Galaxy Pizza): spooky slate and diner checkered paper.
dressers.HW_PIZZA=function(k)
 k.remove({CeramicPlate=true,Pepperoni=true,PurpleOnion=true})
 k.cyl("SlateBoard",2.25,.1,Vector3.new(0,.14,0),rgb(34,30,40))
 k.color({BakedCrust=true},rgb(62,44,40));k.color({MeltedCheese=true},rgb(240,150,50));k.color({TomatoSauce=true},rgb(110,30,40))
 for i=1,5 do local a=i*math.pi*2/5;local c=Vector3.new(math.cos(a)*.5,.52,math.sin(a)*.5)
  k.ball("SpiderOlive",Vector3.new(.16,.08,.16),c,rgb(20,18,22))
  for l=1,4 do local b=l*math.pi/2+.4;k.line("SpiderLeg",c,c+Vector3.new(math.cos(b)*.14,0,math.sin(b)*.14),.025,rgb(20,18,22)) end
 end
end
dressers.RD_PIZZA=function(k)
 k.remove({CeramicPlate=true,PurpleOnion=true})
 k.checker("CheckerPaper",5,4,.46,.08,rgb(214,40,44),rgb(250,246,240))
 k.color({BakedCrust=true},rgb(214,150,72))
 for i=1,5 do local a=i*1.25+.6 k.cyl("Pepperoni",.24,.03,Vector3.new(math.cos(a)*.28,.505,math.sin(a)*.28),rgb(190,50,40)) end
 for i=1,4 do local a=i*math.pi/2+.8 k.ball("BasilLeaf",Vector3.new(.18,.03,.11),Vector3.new(math.cos(a)*.7,.52,math.sin(a)*.62),rgb(54,130,50)).Rotation=Vector3.new(0,i*45,0) end
end
-- Remaining pairs.
dressers.BG_MATCHA=function(k)
 k.remove({MilkLayer=true})
 k.color({Drink=true},rgb(84,150,56));k.color({PaperStraw=true},rgb(196,170,100))
 for _,y in {.42,1.02} do k.cyl("BambooNode",1.05,.1,Vector3.new(0,y,0),rgb(184,160,92)) end
 for j=-1,1,2 do k.ball("BambooLeaf",Vector3.new(.14,.03,.4),Vector3.new(.3+j*.08,1.56,.05),rgb(70,140,60)).Rotation=Vector3.new(0,j*30,0) end
end
dressers.BG_SALAD=function(k)
 k.color({Bowl=true},rgb(110,72,44));k.color({Food=true},rgb(164,204,112))
 for i=1,3 do local a=i*2.1 k.ball("CherryTomato",Vector3.new(.22,.16,.22),Vector3.new(math.cos(a)*.45,.95,math.sin(a)*.38),rgb(220,52,40)) end
 for i=1,3 do k.line("LongBean",Vector3.new(-.5,.94,-.25+i*.15),Vector3.new(.2,.97,-.35+i*.15),.06,rgb(70,150,56)) end
 for i=1,7 do k.p("Peanut",Vector3.new(.08,.05,.06),Vector3.new(math.sin(i*2.3)*.4,.98,math.cos(i*1.7)*.32),rgb(214,170,104)) end
end
dressers.BG_SUSHI=function(k)
 k.remove({PickledGinger=true})
 k.color({SushiTray=true},rgb(196,170,110));k.color({SalmonCenter=true},rgb(176,204,92))
 for i=1,6 do k.p("BambooSlat",Vector3.new(.05,.02,1.7),Vector3.new(-.95+i*.32,.19,0),rgb(160,132,78)) end
 for i=1,3 do k.ball("EdamamePod",Vector3.new(.13,.09,.36),Vector3.new(.62+i*.1,.24,-.5),rgb(110,170,72)).Rotation=Vector3.new(0,i*15,0) end
 k.ball("ShisoLeaf",Vector3.new(.4,.02,.3),Vector3.new(.83,.2,.52),rgb(70,140,60))
end
dressers.SK_BASIL_RICE=function(k)
 k.color({PlateRim=true},rgb(70,140,60));k.color({PlateWell=true},rgb(232,244,220))
 for i=1,2 do k.line("LongChili",Vector3.new(-.55,.86,-.3+i*.2),Vector3.new(-.05,.92,-.36+i*.22),.07,rgb(222,36,30)) end
 k.ball("LimeWedge",Vector3.new(.38,.15,.28),Vector3.new(.85,.3,.52),rgb(106,168,63))
 for i=1,7 do local a=-math.pi*.85+i*.22 k.ball("JasmineBud",Vector3.new(.09,.09,.09),Vector3.new(math.cos(a)*1.08,.26,math.sin(a)*.9),rgb(255,255,246)) end
end
dressers.OC_ICED_TEA=function(k)
 k.remove({CreamLayer=true})
 k.color({Drink=true},rgb(186,120,50));k.color({PaperStraw=true},rgb(60,150,210))
 k.cyl("LemonWheel",.46,.06,Vector3.new(.45,1.35,0),rgb(250,220,68),CFrame.identity)
 k.line("UmbrellaStick",Vector3.new(-.1,1.25,-.15),Vector3.new(-.3,2.0,-.25),.03,rgb(240,230,200))
 k.cyl("CocktailUmbrella",.6,.05,Vector3.new(-.3,2.0,-.25),rgb(242,104,92),CFrame.Angles(0,0,math.pi/2)*CFrame.Angles(.25,0,0))
end
dressers.CA_BURGER=function(k)
 k.remove({DinnerPlate=true,SesameSeed=true})
 k.p("WoodBoard",Vector3.new(2.5,.14,1.9),Vector3.new(0,.1,0),rgb(150,104,64))
 k.color({TopBun=true,BottomBun=true},rgb(194,104,38))
 for i=1,3 do k.cyl("Pickle",.3,.04,Vector3.new(-.4+i*.2,1.06,.35),rgb(108,140,52)) end
 k.line("BurgerPick",Vector3.new(0,1.4,0),Vector3.new(0,2.05,0),.04,rgb(196,160,104))
 k.ball("PickOlive",Vector3.new(.16,.16,.16),Vector3.new(0,2.05,0),rgb(70,96,40))
end
dressers.RD_CLUB=function(k)
 k.remove({CeramicPlate=true})
 k.p("DinerBasket",Vector3.new(2.4,.18,1.95),Vector3.new(0,.09,0),rgb(196,40,40))
 k.checker("BasketPaper",5,4,.44,.19,rgb(214,40,44),rgb(250,246,240))
 k.color({CocktailPick=true},rgb(214,40,44))
 for _,x in {-.52,.52} do k.ball("PickOlive",Vector3.new(.14,.14,.14),Vector3.new(x,1.37,.17),rgb(70,96,40)) end
 for i=1,9 do k.p("Fry",Vector3.new(.08,.08,.48),Vector3.new(-.9+i*.18,.24,.78),rgb(244,198,90),CFrame.Angles(0,math.rad(i*9-40),0)) end
end
dressers.CA_COOKIES=function(k)
 k.remove({Plate=true})
 k.cyl("WoodRound",2.1,.12,Vector3.new(0,.09,0),rgb(150,104,64))
 for i=-1,1 do local x=i*.55
  for _,dx in {-.06,.06} do k.p("IcingEye",Vector3.new(.05,.05,.02),Vector3.new(x+dx,.8,-.085),rgb(255,255,255)) end
  for j=1,2 do k.p("IcingButton",Vector3.new(.05,.05,.02),Vector3.new(x,.48-j*.1+.15,-.085),rgb(236,64,80)) end
  k.p("IcingSmile",Vector3.new(.12,.025,.02),Vector3.new(x,.7,-.085),rgb(255,255,255))
 end
 for _,z in {.45,.55} do k.line("CinnamonStick",Vector3.new(-.6,.2,z),Vector3.new(.3,.2,z+.1),.07,rgb(140,74,36)) end
end
dressers.XM_CROISSANT=function(k)
 k.color({CeramicPlate=true},rgb(170,36,44))
 for i=1,14 do k.p("PowderedSugar",Vector3.new(.05,.02,.05),Vector3.new(math.sin(i*2.1)*.7,.72,math.cos(i*1.4)*.25-.3),rgb(255,255,255)) end
 for i=1,3 do k.line("ChocolateDrizzle",Vector3.new(-.7,.7,-.5+i*.12),Vector3.new(.7,.7,-.4+i*.12),.035,rgb(80,44,26)) end
 for i=1,4 do k.ball("Cranberry",Vector3.new(.11,.1,.11),Vector3.new(-.6+i*.25,.24,.62),rgb(186,24,40)) end
 for j=-1,1,2 do k.ball("HollyLeaf",Vector3.new(.28,.04,.13),Vector3.new(.85+j*.1,.24,.5),rgb(36,110,52)).Rotation=Vector3.new(0,j*35,0) end
end
dressers.HW_COCOA=function(k)
 k.color({CupBase=true,Lid=true,Handle=true},rgb(40,30,48));k.color({Drink=true},rgb(60,36,28))
 k.p("PumpkinBand",Vector3.new(.96,.18,.96),Vector3.new(0,.4,0),rgb(236,128,36))
 for i=1,3 do local a=i*2.1;local c=Vector3.new(math.cos(a)*.24,1.66,math.sin(a)*.24)
  k.ball("GhostMallow",Vector3.new(.24,.22,.24),c,rgb(250,250,252))
  for _,dx in {-.045,.045} do k.p("MallowEye",Vector3.new(.035,.04,.02),c+Vector3.new(dx,.03,-.12),rgb(20,18,24)) end
 end
end
dressers.RD_LEMONADE=function(k)
 k.remove({MintLeaf=true})
 k.each({PaperStraw=true},function(a) a.Color=rgb(214,40,44) end)
 for i=1,3 do k.cyl("StrawStripe",.085,.05,Vector3.new(-.24-math.sin(math.rad(10))*(i*.25-.4),1.63+(i*.25-.4),.1),rgb(255,255,255)) end
 k.ball("Cherry",Vector3.new(.2,.2,.2),Vector3.new(.12,1.45,-.12),rgb(196,20,40))
 k.line("CherryStem",Vector3.new(.12,1.53,-.12),Vector3.new(.2,1.75,-.1),.025,rgb(70,110,40))
 for i=1,9 do local a=-math.pi/2+(i-1)*math.pi/8
  local h=k.ball("JarHandle",Vector3.new(.12,.13,.13),Vector3.new(-.52-math.cos(a)*.32,.8+math.sin(a)*.4,0),rgb(214,238,240));h.Transparency=.35
 end
end
dressers.BK_LIME_SODA=function(k)
 k.each({PaperStraw=true},function(a) a.Color=rgb(255,80,170);a.Material=Enum.Material.Neon end)
 for i=1,9 do k.ball("SodaBubble",Vector3.new(.05,.05,.05),Vector3.new(math.sin(i*2)*.3,.25+i*.11,-.38),rgb(236,255,236)) end
 k.cyl("NeonCoaster",1.2,.04,Vector3.new(0,.02,0),rgb(255,80,170)).Material=Enum.Material.Neon
end
dressers.SK_LIME_SODA=function(k)
 k.remove({MintLeaf=true})
 k.cyl("PeaFlowerLayer",.88,.42,Vector3.new(0,.34,0),rgb(78,98,212))
 k.color({PaperStraw=true},rgb(80,130,220))
 for i=1,5 do local a=i*math.pi*2/5
  k.ball("JasminePetal",Vector3.new(.14,.03,.08),Vector3.new(.1+math.cos(a)*.09,1.45,.12+math.sin(a)*.09),rgb(255,255,248)).Rotation=Vector3.new(0,-math.deg(a),0)
 end
 k.ball("JasmineCenter",Vector3.new(.06,.04,.06),Vector3.new(.1,1.46,.12),rgb(250,214,70))
end
function D.Dress(recipe,m)
 local dress=dressers[recipe.Id]
 if dress then dress(kit(m));m:SetAttribute("VariantDressing",true) end
 return m
end
function D.HasDressing(id) return dressers[id]~=nil end
return D

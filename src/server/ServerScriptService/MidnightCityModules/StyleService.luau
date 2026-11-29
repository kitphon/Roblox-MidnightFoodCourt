local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Marketplace=game:GetService("MarketplaceService")
local Tween=game:GetService("TweenService")
local Http=game:GetService("HttpService")
local Profiles=require(script.Parent.Profiles)
local Legacy=require(script.Parent.Catalog)
local Catalog=require(RS.MidnightStyle.StyleCatalog)
local Renderer=require(RS.MidnightStyle.StyleRenderer)
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local Config=require(RS.MidnightStyle.MonetizationConfig)
local Style={Service=nil,TestCooldown={}}
local function ensure(d)
 d.StylePacks=d.StylePacks or {};d.Shop.DecorSlots=d.Shop.DecorSlots or {}
 if d.UseTeamStyle==nil then d.UseTeamStyle=true end
 for _,k in {"StaffStyle","ShopEffect","TeamStyle"} do if d.Equipped[k]==nil then d.Equipped[k]="" end end
 return d
end
local function rgb(v) return Color3.fromRGB(unpack(v)) end
-- Match each ingredient kit to the dishes currently offered by that station.
function Style.UpdateIngredientGuides(model,themeId)
 local layout=model:FindFirstChild("BackroomLayout")
 if not layout then return end
 local menu=Recipes.MenuForModel(model,themeId)
 local key=table.concat(menu,"|")
 if model:GetAttribute("IngredientGuideKey")==key and model:FindFirstChild("IngredientGuides") then return end
 local old=model:FindFirstChild("IngredientGuides");if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="IngredientGuides";folder.Parent=model
 local colors={{238,188,82},{225,133,71},{94,195,158}}
 local groups={}
 for slot=1,6 do groups[slot]={Bin="StockStation"..slot,Color=colors[(slot-1)%3+1]} end
 local function board(name,pos,width,height,color,title,description)
  local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(width,height,.12);p.Position=pos;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.Color=Color3.fromRGB(18,32,39);p.Parent=folder
  local gui=Instance.new("SurfaceGui");gui.Name="IngredientGuide";gui.Adornee=p;gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(700,240);gui.LightInfluence=0;gui.Parent=p
  local heading=Instance.new("TextLabel");heading.Name="Route";heading.Size=UDim2.fromScale(1,.36);heading.BackgroundColor3=color;heading.BorderSizePixel=0;heading.Text=title;heading.TextColor3=Color3.fromRGB(18,32,39);heading.Font=Enum.Font.GothamBlack;heading.TextSize=48;heading.Parent=gui
  local dishes=Instance.new("TextLabel");dishes.Name="FoodNames";dishes.Position=UDim2.fromScale(.025,.39);dishes.Size=UDim2.fromScale(.95,.58);dishes.BackgroundTransparency=1;dishes.Text=description;dishes.TextColor3=Color3.fromRGB(245,242,227);dishes.Font=Enum.Font.GothamBold;dishes.TextSize=38;dishes.TextWrapped=true;dishes.Parent=gui
 end
 local full=Recipes.FullMenuForModel(model,themeId)
 for slot,spec in groups do
  local bin=model:FindFirstChild(spec.Bin);local recipe=Recipes.Get(full[slot])
  if bin and recipe then
   local unlocked=table.find(menu,recipe.Id)~=nil
   local color=unlocked and rgb(spec.Color) or Color3.fromRGB(111,119,126)
   board("StockGuide_"..slot,bin.Position+Vector3.new(0,4.15,0),4.4,1.8,color,unlocked and recipe.Name or ("UNLOCKS LV. "..recipe.UnlockLevel),"INGREDIENTS")
   folder["StockGuide_"..slot].CFrame=CFrame.new(folder["StockGuide_"..slot].Position)*bin.CFrame.Rotation
   local prompt=bin:FindFirstChild("TakeStock")
   if prompt then prompt.ObjectText=recipe.Name.." ingredients" end
  end
 end
 for slot,name in Recipes.Stations do
  local station=model:FindFirstChild(name);local recipe=Recipes.Get(full[slot])
  if station and recipe then
   local unlocked=table.find(menu,recipe.Id)~=nil
   local color=unlocked and rgb(groups[recipe.Slot].Color) or Color3.fromRGB(111,119,126)
   board("StationGuide_"..slot,station.CFrame:PointToWorldSpace(Vector3.new(0,0,-station.Size.Z/2-.08)),math.min(5.4,station.Size.X-.4),1.2,color,unlocked and recipe.Name or "LOCKED",unlocked and "COOK HERE" or "UNLOCKS AT LV. "..recipe.UnlockLevel)
   folder["StationGuide_"..slot].CFrame=CFrame.new(folder["StationGuide_"..slot].Position)*station.CFrame.Rotation
  end
 end
 model:SetAttribute("IngredientGuideKey",key)
end
function Style.GrantPack(player,id)
 local pack=Catalog.Find(id);if not pack or not pack.Items then return false,"Unknown pack" end
 return Profiles.Mutate(player,function(d)
  ensure(d);d.StylePacks[id]=true
  for _,item in pack.Items do d.Owned[item]=true end
  return true,pack.Name.." unlocked"
 end)
end
function Style.CheckPasses(player)
 if Profiles.Sandbox then return end
 for _,pack in Catalog.Packs do
  if pack.PassId>0 then
   local ok,owns=pcall(function() return Marketplace:UserOwnsGamePassAsync(player.UserId,pack.PassId) end)
   if ok and owns and Profiles.Get(player) then Style.GrantPack(player,pack.Id) end
  end
 end
end
local function teamLook(player,item,key)
 local char=player.Character;if not char then return end
 if char:GetAttribute("CrewStyleKey")==key then return end
 char:SetAttribute("CrewStyleKey",key)
 for _,v in char:GetChildren() do if v.Name=="StyleCrewApron" or v.Name=="StyleCrewBadge" then v:Destroy() end end
 if not item then return end
 local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso");if not torso then return end
 local lower=char:FindFirstChild("LowerTorso")
 -- Full crew apron: bib with piping and neck straps, waist band with a back bow, skirt with pocket, and a crew pin.
 local folder=Instance.new("Folder");folder.Name="StyleCrewApron"
 local main,accent=rgb(item.Color),rgb(item.Accent)
 local function piece(name,size,cf,color,weldTo,material,shape)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.Fabric
  p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Massless=true;p.CastShadow=false;if shape then p.Shape=shape end;p.Parent=folder
  local w=Instance.new("WeldConstraint");w.Part0=weldTo;w.Part1=p;w.Parent=p;return p
 end
 local X,Y,Z=torso.Size.X,torso.Size.Y,torso.Size.Z
 local front=-Z/2-.06
 local bibY=lower and -.05 or Y*.18
 local bibH=lower and Y*.82 or Y*.6
 local bib=piece("ApronBib",Vector3.new(X*.62,bibH,.08),torso.CFrame*CFrame.new(0,bibY,front),main,torso)
 for _,s in {-1,1} do
  piece("ApronPiping",Vector3.new(.06,bibH,.09),bib.CFrame*CFrame.new(s*(X*.31-.03),0,-.005),accent,torso)
  local top=bibY+bibH/2;local length=math.max(.2,Y/2-top+.06)
  piece("ApronStrap",Vector3.new(.14,length,.06),torso.CFrame*CFrame.new(s*X*.26,top+length/2-.04,front+.02)*CFrame.Angles(0,0,s*math.rad(-12)),main,torso)
 end
 local waistY=lower and -Y/2+.08 or -Y*.15
 local band=piece("ApronBand",Vector3.new(X+.06,.16,Z+.06),torso.CFrame*CFrame.new(0,waistY,0),accent,torso)
 local bow=piece("ApronBow",Vector3.new(.55,.3,.08),band.CFrame*CFrame.new(0,0,Z/2+.07),accent,torso)
 for _,s in {-1,1} do piece("ApronTie",Vector3.new(.12,.5,.05),bow.CFrame*CFrame.new(s*.12,-.32,0)*CFrame.Angles(0,0,s*math.rad(12)),accent,torso) end
 local skirtParent=lower or torso
 local skirtH=lower and lower.Size.Y+.9 or Y*.55
 local skirtCF=lower and lower.CFrame*CFrame.new(0,-.3,-lower.Size.Z/2-.06) or torso.CFrame*CFrame.new(0,-Y/2-skirtH/2+Y*.2,front)
 local skirt=piece("ApronSkirt",Vector3.new(X*.9,skirtH,.08),skirtCF,main,skirtParent)
 piece("ApronHem",Vector3.new(X*.9,.1,.09),skirt.CFrame*CFrame.new(0,-skirtH/2+.05,-.005),accent,skirtParent)
 local pocket=piece("ApronPocket",Vector3.new(X*.42,skirtH*.28,.09),skirt.CFrame*CFrame.new(0,skirtH*.08,-.01),main:Lerp(Color3.new(1,1,1),.12),skirtParent)
 piece("ApronStitch",Vector3.new(X*.42,.05,.095),pocket.CFrame*CFrame.new(0,pocket.Size.Y/2-.04,0),accent,skirtParent)
 local pin=piece("StyleCrewBadge",Vector3.new(.05,.34,.34),bib.CFrame*CFrame.new(X*.17,bibH*.22,-.06)*CFrame.Angles(0,math.pi/2,0),accent,torso,Enum.Material.Neon,Enum.PartType.Cylinder)
 piece("BadgeCore",Vector3.new(.06,.2,.2),pin.CFrame,main,torso,Enum.Material.SmoothPlastic,Enum.PartType.Cylinder)
 folder.Parent=char
end
function Style.Apply(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner)
 local eq=d and ensure(d).Equipped or {}
 local slots=d and d.Shop.DecorSlots or {}
 if Style.Service and Style.Service.RefreshStationGear then Style.Service.RefreshStationGear(shop.Model,eq.Theme or "") end
 Style.UpdateIngredientGuides(shop.Model,eq.Theme or "")
 local key=tostring(shop.Owner and shop.Owner.UserId or 0)..":"..(eq.Theme or "")..":"..Http:JSONEncode(slots)
 if shop.StyleKey~=key then
  shop.StyleKey=key
  shop.Model:SetAttribute("AppliedStyleTheme",eq.Theme or "")
  shop.Model:SetAttribute("AppliedStyleRevision",key)
  for _,p in shop.Model:GetChildren() do if p:IsA("BasePart") then
   if not p:GetAttribute("StyleBaseColor") then p:SetAttribute("StyleBaseColor",p.Color) end
   if p.Name:find("Wall") or p.Name=="BackDoorHeader" or p.Name=="BackroomLeft" or p.Name=="BackroomRight" or p.Name=="CounterTop" or p.Name=="ShopFloor" or p.Name=="BackroomFloor" then p.Color=p:GetAttribute("StyleBaseColor") end
  end end
  local theme=Catalog.Find(eq.Theme)
  if theme then Renderer.Paint(shop.Model,theme)
  else
   local legacy=Legacy.Find(eq.Theme)
   if legacy and legacy.Kind=="Theme" then for _,p in shop.Model:GetChildren() do if p:IsA("BasePart") and (p.Name:find("Wall") or p.Name=="BackDoorHeader") then p.Color=rgb(legacy.Color) end end end
  end
  for slot,stationName in Recipes.Stations do
   local legacy=shop.Model:FindFirstChild("StationIcon_"..stationName)
   if legacy then for _,p in legacy:GetDescendants() do if p:IsA("BasePart") then
    if p:GetAttribute("RecipeBaseTransparency")==nil then p:SetAttribute("RecipeBaseTransparency",p.Transparency) end
    p.Transparency=1 -- Canonical StationDish models now cover default and legacy themes too.
   end end end
   local station=shop.Model:FindFirstChild(stationName);local prompt=station and station:FindFirstChild("Cook")
   if prompt then prompt.ObjectText=Recipes.Get(Recipes.Theme(eq.Theme)[slot]).Name end
  end
  local old=shop.Model:FindFirstChild("ShopStyle");if old then old:Destroy() end
  shop.Model:SetAttribute("StyleOwnerName",shop.Owner and shop.Owner.DisplayName or nil) -- Open Late sign shows the owner
  Renderer.Build(shop.Model,eq.Theme,slots)
  Renderer.PaintStorefront(shop.Model,eq.Theme or "")
 end
 -- Also covers newly purchased expansions when the equipped theme is unchanged.
 Renderer.MatchSurfaces(shop.Model)
 Renderer.BuildDiningFloor(shop.Model,eq.Theme or "")
 local employees=shop.Model:FindFirstChild("Employees")
 local outfit=Catalog.Find(eq.StaffStyle)
 if employees then for _,m in employees:GetChildren() do
  local outfitKey=(eq.StaffStyle or "")..":"..#m:GetChildren()
  if m:GetAttribute("StaffStyleKey")~=outfitKey and m.PrimaryPart then
   m:SetAttribute("StaffStyleKey",outfitKey)
   local oldAccessory=m:FindFirstChild("StyleAccessory");if oldAccessory then oldAccessory:Destroy() end
   for _,p in m:GetChildren() do if p:IsA("BasePart") then
    if not p:GetAttribute("UniformBaseColor") then p:SetAttribute("UniformBaseColor",p.Color) end
    if p.Name=="Body" or p.Name:find("Arm") or p.Name:find("Apron") or p.Name=="ToolBelt" then p.Color=outfit and rgb(outfit.Color) or p:GetAttribute("UniformBaseColor")
    elseif p.Name=="Neckerchief" or p.Name=="SafetyStripe" or p.Name=="BowTie" then p.Color=outfit and rgb(outfit.Accent) or p:GetAttribute("UniformBaseColor") end
   end end
   if outfit then Renderer.StaffGear(m,m.PrimaryPart.CFrame,outfit) end
  end
 end end
 for p in pairs(shop.Members) do
  local pd=Profiles.Get(p);local item=pd and ensure(pd).UseTeamStyle and Catalog.Find(eq.TeamStyle) or nil
  teamLook(p,item,item and tostring(shop.Owner.UserId)..eq.TeamStyle or "")
 end
end
function Style.ClearTeam(player) teamLook(player,nil,"") end
function Style.Burst(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner);local item=d and Catalog.Find(d.Equipped.ShopEffect)
 if not item then return end
 local counter=shop.Model.CounterTop
 Renderer.ServiceBurst(shop.Model,counter.Position+Vector3.new(0,counter.Size.Y/2,0),item)
 for p in pairs(shop.Members) do RS.MidnightFeedback:FireClient(p,"Style:"..item.Id) end
end
function Style.Snapshot(player)
 local d=Profiles.Get(player);if not d then return nil end;ensure(d)
 return {Items=Catalog.Items,Packs=Catalog.Packs,Slots=Catalog.Slots,Owned=d.Owned,Equipped=d.Equipped,PacksOwned=d.StylePacks,DecorSlots=d.Shop.DecorSlots,UseTeamStyle=d.UseTeamStyle,Sandbox=Profiles.Sandbox}
end
function Style.Command(player,action,id)
 local d=Profiles.Get(player);if not d then return false,"Profile loading" end;ensure(d)
 local pd=Style.Service.PlayerData[player];local shop=pd and Style.Service.Shops[pd.ShopId]
 if action=="StyleVisit" then
  local target=Style.Service.Shops[tonumber(id)]
  if not target or not target.Owner or not player.Character or player:GetAttribute("InTransit") then return false,"Kitchen unavailable" end
  player.Character:PivotTo(CFrame.new(target.Model.ShopFloor.Position+Vector3.new(24,4,-10)))
  return true,"Visiting "..target.Owner.DisplayName.."'s kitchen"
 end
 if action=="StyleTeamOpt" then
  local ok,msg=Profiles.Mutate(player,function(profile) ensure(profile);profile.UseTeamStyle=not profile.UseTeamStyle;return true,profile.UseTeamStyle and "Crew outfit enabled" or "Using your own outfit" end)
  if shop then Style.Apply(shop) end;return ok,msg
 end
 local item=Catalog.Find(id)
 if action=="StyleTestGems" or action=="StyleTestPack" then
  if not game:GetService("RunService"):IsStudio() or not Profiles.Sandbox or not Config.EnableStudioTesting then return false,"Studio testing only" end
  if os.clock()-(Style.TestCooldown[player.UserId] or -10)<.5 then return false,"Please wait" end
  Style.TestCooldown[player.UserId]=os.clock()
  if action=="StyleTestPack" then return Style.GrantPack(player,id) end
  local product=Legacy.Find(id)
  if not product or not product.ProductId or not product.Gems or product.Kind then return false,"Unknown gem pack" end
  return Profiles.Mutate(player,function(profile) profile.Gems+=product.Gems;return true,"Studio test: +"..product.Gems.." Gems. No Robux charged." end)
 end
 if action=="StylePlace" then
  if not shop or shop.Owner~=player then return false,"Owner only" end
  local slot,itemId=tostring(id):match("^(%a+):([%w_]*)$")
  local valid=false;for _,v in Catalog.Slots do if v==slot then valid=true end end
  if not valid then return false,"Unknown decoration spot" end
  local decor=Catalog.Find(itemId)
  if itemId~="" and (not decor or decor.Kind~="Decoration" or decor.Slot~=slot or not d.Owned[itemId]) then return false,"Decoration not owned or wrong spot" end
  local ok,msg=Profiles.Mutate(player,function(profile) ensure(profile);profile.Shop.DecorSlots[slot]=itemId~="" and itemId or nil;return true,"Decoration updated" end)
  if ok then Style.Apply(shop) end;return ok,msg
 end
 if action=="StyleApplyPack" then
  if not shop or shop.Owner~=player then return false,"Owner only" end
  if not item or not item.Items then return false,"Pack unavailable" end
  local ok,msg=Profiles.Mutate(player,function(profile)
   ensure(profile)
   for _,itemId in item.Items do if not profile.Owned[itemId] then return false,"Unlock this pack first" end end
   for _,itemId in item.Items do local entry=Catalog.Find(itemId);if entry.Kind=="Decoration" then profile.Shop.DecorSlots[entry.Slot]=entry.Id else profile.Equipped[entry.Kind]=entry.Id end end
   return true,"Pack applied"
  end)
  if ok then Style.Apply(shop) end;return ok,msg
 end
 if action=="StylePack" then
  if not item or not item.Items then return false,"Pack unavailable" end
  if d.StylePacks[id] then return false,"You own this pack" end
  if Profiles.Sandbox or item.PassId<=0 then return false,"Robux purchases are coming soon. Try Preview." end
  local ok,owns=pcall(function() return Marketplace:UserOwnsGamePassAsync(player.UserId,item.PassId) end)
  if not ok then return false,"Purchase connection unavailable" end
  if owns then local granted,msg=Style.GrantPack(player,id);Style.Service.SyncPlayer(player);return granted,msg end
  local prompted=pcall(function() Marketplace:PromptGamePassPurchase(player,item.PassId) end)
  return prompted,prompted and "Complete the Roblox purchase prompt" or "Purchase unavailable"
 end
 if not item or item.Items then return false,"Item unavailable" end
 if action=="StyleBuy" then
  local ok,msg=Profiles.Mutate(player,function(profile)
   ensure(profile);if profile.Owned[id] then return false,"Already owned" end
   -- Price/currency are server catalog values; the client only supplies the item id.
   local currency=item.Coins~=nil and "Coins" or "Gems"
   local amount=item[currency]
   if type(amount)~="number" or amount<0 or amount%1~=0 then return false,"Item price unavailable" end
   if (profile[currency] or 0)<amount then return false,"Not enough "..currency end
   profile[currency]-=amount;profile.Owned[id]=true;return true,item.Name.." unlocked"
  end)
  Style.Service.SyncPlayer(player);return ok,msg
 elseif action=="StyleEquip" then
  if not d.Owned[id] then return false,"Unlock this item first" end
  if not shop or shop.Owner~=player then return false,"Only the owner can style this kitchen. Your items stay in your collection." end
  if item.Kind=="Decoration" then return Style.Command(player,"StylePlace",item.Slot..":"..id) end
  local ok,msg=Profiles.Mutate(player,function(profile) ensure(profile);profile.Equipped[item.Kind]=profile.Equipped[item.Kind]==id and "" or id;return true,"Style updated" end)
  if ok then Style.Apply(shop) end;Style.Service.SyncPlayer(player);return ok,msg
 end
 return false,"Unknown style action"
end
function Style.Start(service)
 Style.Service=service
 Players.PlayerRemoving:Connect(function(p) Style.TestCooldown[p.UserId]=nil end)
 Marketplace.PromptGamePassPurchaseFinished:Connect(function(player,passId,purchased)
  if not purchased then return end
  for _,pack in Catalog.Packs do if pack.PassId==passId and passId>0 then
   local ok,owns=pcall(function() return Marketplace:UserOwnsGamePassAsync(player.UserId,passId) end)
   if ok and owns and Profiles.Get(player) then Style.GrantPack(player,pack.Id);service.SyncPlayer(player);RS.MidnightNetwork.Notice:FireClient(player,pack.Name.." unlocked") end
  end end
 end)
 for _,shop in service.Shops do
  -- Dining Area expands to the right of ShopFloor, so keep the photo point on the opposite side.
  local marker=Instance.new("Part");marker.Name="PhotoSpot";marker.Size=Vector3.new(4,.12,4);marker.Color=Color3.fromRGB(103,217,191);marker.Material=Enum.Material.Neon;marker.Anchored=true;marker.CanCollide=false;marker.Position=shop.Model.ShopFloor.Position+Vector3.new(-25,-.39,-8);marker.Parent=shop.Model
  local prompt=Instance.new("ProximityPrompt");prompt.Name="Photo";prompt.ActionText="Photo mode";prompt.ObjectText="Kitchen photo spot";prompt.MaxActivationDistance=8;prompt.HoldDuration=.2;prompt.Parent=marker
  prompt.Triggered:Connect(function(p)
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and (root.Position-marker.Position).Magnitude<=10 then RS.MidnightNetwork.OpenPanel:FireClient(p,"Photo:"..shop.Id) end
  end)
 end
 local function join(p) task.spawn(function()
  local untilAt=os.clock()+20
  repeat task.wait(.2) until Profiles.Get(p) or not p.Parent or os.clock()>untilAt
  if p.Parent and Profiles.Get(p) then Style.CheckPasses(p);service.SyncPlayer(p) end
 end) end
 Players.PlayerAdded:Connect(join);for _,p in Players:GetPlayers() do join(p) end
end
return Style

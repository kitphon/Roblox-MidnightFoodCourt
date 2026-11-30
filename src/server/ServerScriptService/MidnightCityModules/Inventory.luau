
local Profiles=require(script.Parent.Profiles)
local Catalog=require(script.Parent.Catalog)
local RS=game:GetService("ReplicatedStorage")
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local Bundles=require(script.Parent.MealBundles)
local Inventory={Service=nil}
local function amount(key,default) return math.max(0,math.floor(Catalog.Get(key,default))) end
local function stockLevel(profile) return profile and profile.Shop and profile.Shop.Upgrades and (profile.Shop.Upgrades.Stock or 0) or 0 end
local function capacityFor(profile) return math.max(1,amount("FrontStockCapacity",6)+stockLevel(profile)*3) end
local function crateQuantityFor(profile) return math.max(1,amount("SupplyCrateQuantity",6)+stockLevel(profile)*2) end
local familyColors={{238,188,82},{225,133,71},{94,195,158}}
Inventory.Foods={}
for index=1,6 do
 table.insert(Inventory.Foods,{Id="STATION_"..index,Key="Station"..index,Name="Menu "..index.." ingredients",Bin="StockStation"..index,Station=Recipes.Stations[index],Color=familyColors[(index-1)%3+1],Index=index})
end
function Inventory.Initial()
 local front,back={},{}
 for _,f in ipairs(Inventory.Foods) do front[f.Id]=amount("StartingFrontStock",3);back[f.Id]=amount("StartingBackStock",6) end
 return {Version=2,Front=front,Back=back,Transit={}}
end
local function ensure(profile)
 if type(profile.Shop.Stock)~="table" then profile.Shop.Stock=Inventory.Initial() end
 local stock=profile.Shop.Stock
 stock.Front=stock.Front or {};stock.Back=stock.Back or {};stock.Transit=stock.Transit or {}
 if (stock.Version or 1)<2 then
  -- Older saves had three shared pools. Copy each pool into both of its former
  -- compatible stations so the migration never removes supplies from a player.
  local legacy={{"NOODLES",1,4},{"FRIED RICE",2,5},{"THAI TEA",3,6}}
  for _,entry in legacy do
   local old,a,b=entry[1],entry[2],entry[3]
   local front=stock.Front[old];local back=stock.Back[old]
   stock.Front["STATION_"..a]=stock.Front["STATION_"..a] or front or amount("StartingFrontStock",3)
   stock.Front["STATION_"..b]=stock.Front["STATION_"..b] or front or amount("StartingFrontStock",3)
   stock.Back["STATION_"..a]=stock.Back["STATION_"..a] or back or amount("StartingBackStock",6)
   stock.Back["STATION_"..b]=stock.Back["STATION_"..b] or back or amount("StartingBackStock",6)
  end
  local primary={NOODLES="STATION_1",["FRIED RICE"]="STATION_2",["THAI TEA"]="STATION_3"}
  for _,bag in pairs(stock.Transit) do
   bag.Food=primary[bag.Food] or bag.Food
   if bag.Items then
    local items={}
    for id,n in pairs(bag.Items) do items[primary[id] or id]=(items[primary[id] or id] or 0)+n end
    bag.Items=items
   end
  end
  stock.Version=2
 end
 for _,f in ipairs(Inventory.Foods) do if stock.Front[f.Id]==nil then stock.Front[f.Id]=3 end;if stock.Back[f.Id]==nil then stock.Back[f.Id]=6 end end
 return stock
end
function Inventory.Data(shop)
 local d=shop and shop.Owner and Profiles.Get(shop.Owner)
 return d and ensure(d)
end
function Inventory.FrontCapacity(shop)
 return capacityFor(shop and shop.Owner and Profiles.Get(shop.Owner))
end
function Inventory.Find(food) for _,f in ipairs(Inventory.Foods) do if f.Id==food then return f end end end
function Inventory.RecipeForStock(shop,food)
 local slot=tonumber(tostring(food):match("^STATION_(%d)$"))
 if not slot or not shop then return food end
 local menu=Recipes.FullMenuForModel(shop.Model,shop.Model:GetAttribute("AppliedStyleTheme") or "")
 return Bundles.StationFood(shop,slot,menu[slot] or food)
end
function Inventory.Name(shop,food)
 local recipe=Recipes.Get(Inventory.RecipeForStock(shop,food))
 return recipe and recipe.Name or (Inventory.Find(food) and Inventory.Find(food).Name) or "ingredients"
end
function Inventory.ActiveFoods(shop)
 local out={};local level=shop and (shop.Model:GetAttribute("MenuLevel") or 1) or 1
 for _,f in Inventory.Foods do
  local recipe=Recipes.Get(Inventory.RecipeForStock(shop,f.Id))
  if not recipe or (recipe.UnlockLevel or 1)<=level then table.insert(out,f) end
 end
 return out
end
local function bagRecipe(shop,bag)
 local recipe=bag and Recipes.Get(bag.RecipeId)
 if recipe and recipe.StockId==bag.Food then return recipe.Id end
 return bag and Inventory.RecipeForStock(shop,bag.Food) or ""
end
function Inventory.Bag(player,shop)
 local stock=Inventory.Data(shop)
 return stock and stock.Transit[tostring(player.UserId)]
end
function Inventory.Available(shop,food)
 food=Recipes.StockId(food)
 local stock=Inventory.Data(shop);if not stock then return 0 end
 local n=(stock.Front[food] or 0)+(stock.Back[food] or 0)
 for _,bag in pairs(stock.Transit) do if bag.Food==food and bag.Mode=="Backroom" then n+=bag.Quantity end end
 return n
end
function Inventory.HasStock(shop)
 for _,f in ipairs(Inventory.ActiveFoods(shop)) do if Inventory.Available(shop,f.Id)>0 then return true end end
 return false
end
local function near(player,part,range)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 return root and part and (root.Position-part.Position).Magnitude<=(range or 11) and not player:GetAttribute("InTransit")
end
-- Mall deliveries can hold several kit types; older single-crate bags only have Food/Quantity.
local function bagItems(bag)
 if type(bag.Items)=="table" then return bag.Items end
 return {[bag.Food]=bag.Quantity or 0}
end
local function storeBag(stock,bag)
 for food,n in pairs(bagItems(bag)) do if Inventory.Find(food) then stock.Back[food]+=math.max(0,n) end end
end
function Inventory.Recover(player)
 Profiles.Mutate(player,function(d)
  local stock=ensure(d)
  for _,bag in pairs(stock.Transit) do storeBag(stock,bag) end
  stock.Transit={};return true
 end)
end
function Inventory.Consume(shop,food)
 food=Recipes.StockId(food)
 if not Inventory.Find(food) or not shop or not shop.Owner then return false end
 local ok=Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d)
  if stock.Front[food]<=0 then return false,"Front stock is empty" end
  stock.Front[food]-=1;return true
 end)
 return ok
end
function Inventory.Refund(shop,food)
 food=Recipes.StockId(food)
 if not Inventory.Find(food) or not shop or not shop.Owner then return end
 Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local cap=capacityFor(d)
  if stock.Front[food]<cap then stock.Front[food]+=1 else stock.Back[food]+=1 end
  return true
 end)
end
function Inventory.CancelCooking(player,shop)
 local pd=Inventory.Service.PlayerData[player]
 if not pd then return end
 if pd.CookingConsumed and pd.CookingConsumed~="" then Inventory.Refund(shop,pd.CookingConsumed);pd.CookingConsumed="" end
end
function Inventory.Visual(player,shop)
 local char=player.Character;if not char then return end
 local bag=Inventory.Bag(player,shop)
 local old=char:FindFirstChild("SupplyCrate")
 local recipeId=bagRecipe(shop,bag)
 local key=bag and bag.Food..":"..bag.Quantity..":"..bag.Mode..":"..recipeId or ""
 if old and old:GetAttribute("BagKey")==key then return end
 if old then old:Destroy() end
 if not bag then return end
 local root=char:FindFirstChild("HumanoidRootPart");if not root then return end
 local model=Instance.new("Model");model.Name="SupplyCrate";model:SetAttribute("BagKey",key);model.Parent=char
 local f=Inventory.Find(bag.Food)
 local body=Instance.new("Part");body.Name="Box";body.Size=Vector3.new(1.8,1.45,1.35);body.Color=Color3.fromRGB(159,116,68);body.Material=Enum.Material.Wood;body.CanCollide=false;body.Massless=true;body.CFrame=root.CFrame*CFrame.new(0,-.15,-1.7);body.Parent=model
 local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=body;w.Parent=body
 local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Front;g.CanvasSize=Vector2.new(320,200);g.Parent=body
 local recipe=Recipes.Get(recipeId)
 local t=Instance.new("TextLabel");t.Name="IngredientLabel";t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(unpack(f.Color));t.Text=bag.Mode=="Delivery" and ("MALL SUPPLIES\n"..(bag.Crates or 1).." CRATE(S)") or string.upper(recipe and recipe.Name or "Ingredients").."\n"..bag.Quantity;t.TextColor3=Color3.fromRGB(26,37,42);t.TextScaled=true;t.Font=Enum.Font.GothamBold;t.Parent=g
end
function Inventory.Return(player,shop)
 if not Inventory.Bag(player,shop) or not shop.Owner then return end
 Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local key=tostring(player.UserId);local bag=stock.Transit[key]
  if bag then storeBag(stock,bag);stock.Transit[key]=nil end
  return true
 end)
 Inventory.Visual(player,shop)
end
function Inventory.Take(player,shop,food)
 food=Recipes.StockId(food)
 local f=Inventory.Find(food);local pd=Inventory.Service.PlayerData[player]
 if not f or not shop or not shop.Owner or not pd or not shop.Members[player] then return false,"Join a kitchen first" end
 local bin=shop.Model:FindFirstChild(f.Bin)
 if not near(player,bin) then return false,"Go to this ingredient bin in the backroom" end
 local bag=Inventory.Bag(player,shop)
 if bag then
  if bag.Mode=="Delivery" then return Inventory.Deliver(player,shop,food) end
  -- Wrong pick: any shelf takes the carried ingredients back into their own backroom pool.
  -- At a different shelf the player then picks up that shelf's ingredients in the same action.
  local carried=Recipes.Get(bagRecipe(shop,bag))
  Inventory.Return(player,shop)
  if Inventory.Bag(player,shop) then Inventory.Service.Sync(shop);return false,"Could not return the ingredients" end
  if bag.Food==food then Inventory.Service.Sync(shop);RS.MidnightFeedback:FireClient(player,"Ready");return true,"Returned "..(carried and carried.Name.." " or "").."ingredients to the backroom" end
 end
 if pd.Held~="" or pd.Cooking~="" then return false,"Empty your hands first" end
 local orderRecipe=Recipes.Get(shop.Order)
 if require(script.Parent.Experience).Training(shop) and orderRecipe and orderRecipe.StockId~=food then
  return false,"Wrong ingredients. Follow the order icon to the "..orderRecipe.Name.." shelf."
 end
 local recipeId=Inventory.RecipeForStock(shop,food)
 -- Locked menu shelves stay closed: their dish cannot be cooked yet, so its ingredients must not leave the backroom.
 local lockedRecipe=Recipes.Get(recipeId)
 if lockedRecipe and (lockedRecipe.UnlockLevel or 1)>(shop.Model:GetAttribute("MenuLevel") or 1) then
  return false,lockedRecipe.Name.." is locked. Reach menu level "..lockedRecipe.UnlockLevel.." to use these ingredients."
 end
 local ok,msg=Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local key=tostring(player.UserId)
  if stock.Transit[key] then return false,"Already carrying a crate" end
  local reserved=0;for _,b in pairs(stock.Transit) do if b.Food==food and b.Mode=="Backroom" then reserved+=b.Quantity end end
  local room=math.max(0,capacityFor(d)-stock.Front[food]-reserved)
  local quantity=math.min(math.max(1,amount("StockCarryQuantity",3)),stock.Back[food],room)
  if quantity<=0 then return false,stock.Back[food]<=0 and "Backroom empty. Buy a crate at the mall." or "Front stock is full or already being refilled" end
  local recipe=Recipes.Get(recipeId)
  stock.Back[food]-=quantity;stock.Transit[key]={Food=food,RecipeId=recipeId,Quantity=quantity,Mode="Backroom"};return true,"Take "..recipe.Name.." ingredients to its cooking station"
 end)
 Inventory.Service.Sync(shop);if ok then RS.MidnightFeedback:FireClient(player,"Ready") end;return ok,msg
end
function Inventory.Restock(player,shop,food)
 food=Recipes.StockId(food)
 local bag=Inventory.Bag(player,shop);local f=Inventory.Find(food)
 if not bag then return false,"No crate" end
 if bag.Food~=food then return false,"These ingredients belong to a different dish" end
 if bag.Mode=="Delivery" then return false,"Deliver purchases to the backroom first" end
 local matching=false
 for _,name in Recipes.Stations do
  local station=shop.Model:FindFirstChild(name)
  local selected=station and Recipes.Get(station:GetAttribute("SelectedRecipe"))
  if selected and selected.StockId==food and station:GetAttribute("Unlocked")==true and near(player,station,7) then matching=true;break end
 end
 if not matching then return false,"Go to an unlocked matching cooking station" end
 local ok,msg=Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local key=tostring(player.UserId);local b=stock.Transit[key]
  if not b or b.Food~=food or b.Mode~="Backroom" then return false,"Crate unavailable" end
  local quantity=math.min(b.Quantity,math.max(0,capacityFor(d)-stock.Front[food]))
  stock.Front[food]+=quantity;stock.Back[food]+=b.Quantity-quantity;stock.Transit[key]=nil
  local recipe=Recipes.Get(Inventory.RecipeForStock(shop,food))
  return true,(recipe and recipe.Name or "Dish").." stock +"..quantity
 end)
 if ok then
  require(script.Parent.Experience).Goal(shop,"Refills",player);task.spawn(require(script.Parent.Quests).Track,player,{Refills=1})
  -- First successful refill completes the one-time refill lesson for this player.
  local own=Profiles.Get(player);if own and not own.RefillTaught then Profiles.Mutate(player,function(d) d.RefillTaught=true;return true end) end
 end
 Inventory.Service.Sync(shop);if ok then RS.MidnightFeedback:FireClient(player,"Ready") end;return ok,msg
end
function Inventory.Deliver(player,shop,food)
 local f=Inventory.Find(food)
 if not f or not near(player,shop.Model[f.Bin]) then return false,"Go to a backroom ingredient shelf" end
 local ok,msg=Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local key=tostring(player.UserId);local bag=stock.Transit[key]
  if not bag or bag.Mode~="Delivery" then return false,"No delivery crates" end
  -- Any shelf accepts the whole mall order; every kit goes to its own backroom pool.
  storeBag(stock,bag);stock.Transit[key]=nil;return true,"Delivery stored in the backroom ("..(bag.Crates or 1)..((bag.Crates or 1)==1 and " crate)" or " crates)")
 end)
 -- First stored mall delivery completes the one-time restock lesson for this player.
 local own=Profiles.Get(player);if ok and own and not own.RestockTaught then Profiles.Mutate(player,function(d) d.RestockTaught=true;return true end) end
 Inventory.Service.Sync(shop);if ok then RS.MidnightFeedback:FireClient(player,"Ready") end;return ok,msg
end
function Inventory.TripLimit() return math.max(1,amount("SupplyTripCrateLimit",8)) end
-- A kitchen with no ingredients, too little Cash for one crate and too few Style Coins to convert
-- would be stuck for good, so the mall gives it one free crate (cooldown EmergencyCrateSeconds).
local function emergencyReady(shop,profile,key)
 if not shop or not profile or Inventory.HasStock(shop) then return false end
 if profile.Shop.Bank>=amount("SupplyCratePrice",45) or (profile.Coins or 0)>=100 then return false end
 local stock=profile.Shop.Stock;if type(stock)=="table" and type(stock.Transit)=="table" and stock.Transit[key] then return false end
 return os.time()-(profile.Shop.EmergencyCrateAt or 0)>=amount("EmergencyCrateSeconds",600)
end
function Inventory.Buy(player,shop,id)
 if not shop or shop.Owner~=player then return false,"Only the owner can purchase with Cash" end
 local food,count=tostring(id or ""):match("^(.-):(%d+)$")
 food=food or id;count=math.floor(tonumber(count) or 1)
 local f=Inventory.Find(food);if not f then return false,"Unknown ingredient" end
 local recipe=Recipes.Get(Inventory.RecipeForStock(shop,food))
 if recipe and (recipe.UnlockLevel or 1)>(shop.Model:GetAttribute("MenuLevel") or 1) then return false,"Unlock "..recipe.Name.." before buying its ingredients" end
 local limit=Inventory.TripLimit()
 if count<1 or count>limit then return false,"Choose 1 to "..limit.." crates" end
 local checkout=workspace.MidnightCity:FindFirstChild("SuppliesCheckout",true)
 if not near(player,checkout,16) then return false,"Visit the supply counter inside the mall" end
 local pd=Inventory.Service.PlayerData[player]
 if pd.Held~="" or pd.Cooking~="" then return false,"Empty your hands first" end
 local price=amount("SupplyCratePrice",45)
 local ok,msg=Profiles.Mutate(player,function(d)
  local quantity=crateQuantityFor(d)
  local stock=ensure(d);local key=tostring(player.UserId);local bag=stock.Transit[key]
  if bag and bag.Mode~="Delivery" then return false,"Refill the station crate you are carrying first" end
  local carried=bag and (bag.Crates or 1) or 0
  if carried+count>limit then return false,"You can carry "..limit.." crates per trip ("..math.max(0,limit-carried).." more)" end
  local total=price*count
  if count==1 and emergencyReady(shop,d,key) then
   d.Shop.EmergencyCrateAt=os.time();total=0
  elseif d.Shop.Bank<total then return false,"Not enough Cash (need $"..total..")" end
  d.Shop.Bank-=total
  if not bag then bag={Food=food,Quantity=0,Mode="Delivery",Crates=0,Items={}};stock.Transit[key]=bag end
  bag.Items=table.clone(bagItems(bag));bag.Items[food]=(bag.Items[food] or 0)+quantity*count
  bag.Crates=carried+count;bag.Quantity+=quantity*count
  if total==0 then return true,"Free emergency crate of "..(recipe and recipe.Name or f.Name)..". Deliver it and reopen your shop." end
  return true,"Purchased "..count.." "..(recipe and recipe.Name or f.Name)..(count==1 and " crate. Carrying " or " crates. Carrying ")..bag.Crates.."/"..limit.."."
 end)
 Inventory.Service.Sync(shop);if ok then RS.MidnightFeedback:FireClient(player,"Ready") end;return ok,msg
end
local function kitDishes(shop)
 local out={};for _,f in Inventory.Foods do out[f.Id]={} end
 if not shop then return out end
 local level=shop.Model:GetAttribute("MenuLevel") or 1
 for index,id in Recipes.FullMenuForModel(shop.Model,shop.Model:GetAttribute("AppliedStyleTheme") or "") do
  local recipe=Recipes.Get(id)
  if recipe and out[recipe.StockId] then table.insert(out[recipe.StockId],{Name=recipe.Name,Level=recipe.UnlockLevel or 1,Unlocked=(recipe.UnlockLevel or 1)<=level}) end
 end
 return out
end
function Inventory.Snapshot(player,shop)
 local stock=Inventory.Data(shop)
 local profile=shop and shop.Owner and Profiles.Get(shop.Owner) or Profiles.Get(player)
 local checkout=workspace.MidnightCity:FindFirstChild("SuppliesCheckout",true)
 local foods={}
 for _,f in Inventory.Foods do
  local copy=table.clone(f);local recipe=Recipes.Get(Inventory.RecipeForStock(shop,f.Id))
  copy.Name=recipe and recipe.Name or f.Name;copy.UnlockLevel=recipe and (recipe.UnlockLevel or 1) or 1
  copy.Unlocked=not shop or copy.UnlockLevel<=(shop.Model:GetAttribute("MenuLevel") or 1)
  table.insert(foods,copy)
 end
 return {Foods=foods,Front=stock and stock.Front or {},Back=stock and stock.Back or {},
 Carry=Inventory.Bag(player,shop),Capacity=capacityFor(profile),Price=amount("SupplyCratePrice",45),
 Quantity=crateQuantityFor(profile),NearMall=near(player,checkout,16) or false,
 TripLimit=Inventory.TripLimit(),Dishes=kitDishes(shop),
 IsOpen=shop and shop.Phase=="Playing" or false,CloseReason=shop and shop.CloseReason or "",
 Emergency=shop and shop.Owner==player and emergencyReady(shop,profile,tostring(player.UserId)) or false}
end
function Inventory.AutoRefill(shop,maxQuantity)
 if not shop or not shop.Owner then return false end
 local movedFood,movedQuantity
 local ok=Profiles.Mutate(shop.Owner,function(d)
  local stock=ensure(d);local cap=capacityFor(d);local best,bestRatio
  for _,f in ipairs(Inventory.ActiveFoods(shop)) do
   local front=stock.Front[f.Id] or 0;local back=stock.Back[f.Id] or 0
   if front<cap and back>0 then
    local ratio=front/cap
    if not bestRatio or ratio<bestRatio then best=f;bestRatio=ratio end
   end
  end
  if not best then return false,"No stock to move" end
  local quantity=math.min(math.max(1,maxQuantity or 3),cap-stock.Front[best.Id],stock.Back[best.Id])
  stock.Front[best.Id]+=quantity;stock.Back[best.Id]-=quantity
  movedFood=best.Id;movedQuantity=quantity
  return true
 end)
 return ok,movedFood,movedQuantity
end
-- A locked dish's shelf shows no prompt at all; its guide board already says which level unlocks it.
local function refreshShelfPrompts(shop)
 local level=shop.Model:GetAttribute("MenuLevel") or 1
 for _,f in ipairs(Inventory.Foods) do
  local bin=shop.Model:FindFirstChild(f.Bin)
  local recipe=Recipes.Get(Inventory.RecipeForStock(shop,f.Id))
  local prompt=bin and bin:FindFirstChild("TakeStock")
  if prompt and recipe then
   prompt.ObjectText=recipe.Name.." ingredients"
   prompt.Enabled=(recipe.UnlockLevel or 1)<=level
  end
 end
end
function Inventory.Sync(shop,state,player)
 local stock=Inventory.Data(shop);local bag=Inventory.Bag(player,shop)
 refreshShelfPrompts(shop)
 for _,f in ipairs(Inventory.Foods) do
  state:SetAttribute("Front"..f.Key,stock and stock.Front[f.Id] or 0)
  state:SetAttribute("Back"..f.Key,stock and stock.Back[f.Id] or 0)
  local bin=shop.Model:FindFirstChild(f.Bin)
  local label=bin and bin:FindFirstChild("Count",true)
  if label then label.Text=tostring(stock and stock.Back[f.Id] or 0) end
 end
 state:SetAttribute("SupplyFood",bag and bag.Food or "");state:SetAttribute("SupplyQuantity",bag and bag.Quantity or 0);state:SetAttribute("SupplyMode",bag and bag.Mode or "")
 state:SetAttribute("SupplyRecipe",bagRecipe(shop,bag));state:SetAttribute("SupplyCrates",bag and bag.Mode=="Delivery" and (bag.Crates or 1) or 0)
 state:SetAttribute("CloseReason",shop.CloseReason or "");state:SetAttribute("ShopOpen",shop.Phase=="Playing")
 Inventory.Visual(player,shop)
 local sign=shop.Model:FindFirstChild("OpenClose");local label=sign and sign:FindFirstChild("Status",true)
 if label then label.Text=shop.Phase=="Playing" and "OPEN" or "CLOSED";label.TextColor3=shop.Phase=="Playing" and Color3.fromRGB(111,234,172) or Color3.fromRGB(255,165,104) end
end
function Inventory.Bind(shop)
 shop.Model:GetAttributeChangedSignal("MenuLevel"):Connect(function() refreshShelfPrompts(shop) end)
 for _,f in ipairs(Inventory.Foods) do
  local bin=shop.Model:WaitForChild(f.Bin)
  for _,label in bin:GetDescendants() do if label:IsA("TextLabel") and label.Name~="Count" and (label.Text=="NOODLES" or label.Text=="FRIED RICE" or label.Text=="THAI TEA") then label.Text="MENU "..f.Index end end
  bin:WaitForChild("TakeStock").Triggered:Connect(function(player)
   local pd=Inventory.Service.PlayerData[player]
   if pd and pd.ShopId==shop.Id and near(player,bin) then
    local ok,msg=Inventory.Take(player,shop,f.Id)
    RS.MidnightNetwork.Notice:FireClient(player,msg or (ok and "Done" or "Unavailable"))
   end
  end)
 end
 local sign=shop.Model:WaitForChild("OpenClose")
 -- The counter sign sat 2.5 studs from the Radio, so fixing a WHISPER often closed the shop by mistake.
 -- Mount it on the left front post instead, facing the street, with a longer hold and shorter reach.
 local post
 for _,p in shop.Model:GetChildren() do if p.Name=="FrontPost" and p:IsA("BasePart") and (not post or (p.Position-sign.Position).Magnitude<(post.Position-sign.Position).Magnitude) then post=p end end
 if post and not sign:GetAttribute("MovedToPost") then
  sign:SetAttribute("MovedToPost",true)
  sign.CFrame=CFrame.new(post.Position.X,post.Position.Y-1.5,post.Position.Z-post.Size.Z/2-sign.Size.Z/2-.02)
  for _,foot in shop.Model:GetChildren() do if foot.Name=="OpenSignFoot" and foot:IsA("BasePart") then foot.Transparency=1;foot.CanCollide=false;foot.CanQuery=false end end
 end
 sign.Toggle.HoldDuration=.6;sign.Toggle.MaxActivationDistance=6
 sign.Toggle.Triggered:Connect(function(player)
  if not near(player,sign) then return end
  -- ToggleShop acts on the player's own kitchen, so a visitor at this sign must not toggle theirs instead.
  local pd=Inventory.Service.PlayerData[player]
  if not pd or pd.ShopId~=shop.Id or shop.Owner~=player then
   RS.MidnightNetwork.Notice:FireClient(player,shop.Owner and ("Only "..shop.Owner.DisplayName.." can open or close this kitchen") or "This kitchen has no owner");return
  end
  local ok,msg=Inventory.Service.ToggleShop(player);RS.MidnightNetwork.Notice:FireClient(player,msg or "Done")
 end)
end
function Inventory.Start(service)
 Inventory.Service=service
 local checkout=workspace.MidnightCity:FindFirstChild("SuppliesCheckout",true)
 checkout.Shop.Triggered:Connect(function(player) if near(player,checkout,16) then RS.MidnightNetwork.OpenPanel:FireClient(player,"Mall") end end)
end
return Inventory

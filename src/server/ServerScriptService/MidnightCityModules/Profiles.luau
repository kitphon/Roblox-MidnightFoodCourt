
local DataStoreService=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local Run=game:GetService("RunService")
local Catalog=require(script.Parent.Catalog)
-- Set the StudioUsesDataStore attribute on MidnightCityModules (and enable Studio API access) to test real saves in Studio.
-- Studio saves go to a separate store so tests never touch live player data.
local studioStore=Run:IsStudio() and script.Parent:GetAttribute("StudioUsesDataStore")==true
-- Studio-only simulation: ignore real entitlements and keep all purchases in memory.
local purchaseSimulation=Run:IsStudio() and script.Parent:GetAttribute("StudioPurchaseSimulation")==true
local Profiles={Sessions={},Sandbox=purchaseSimulation or game.GameId==0 or (Run:IsStudio() and not studioStore)}
local store
if not Profiles.Sandbox then store=DataStoreService:GetDataStore(Run:IsStudio() and "MidnightCityProfiles_v1_Studio" or "MidnightCityProfiles_v1") end
local token=game.JobId~="" and game.JobId or Http:GenerateGUID(false)
local busy={}
-- Plain deep copy; profiles only hold tables, strings, numbers and booleans. Much cheaper than a JSON round-trip.
local function copy(t)
 if type(t)~="table" then return t end
 local out={}
 for k,v in pairs(t) do out[k]=copy(v) end
 return out
end
Profiles.Copy=copy
local function new()
return {Version=3,StylePacks={},UseTeamStyle=true,Coins=Catalog.Get("StarterCoins"),Gems=0,Owned={},Collections={},Equipped={Theme="",Uniform="",Effect="",Emote="",StaffStyle="",ShopEffect="",TeamStyle="",Hat="",Glasses="",Back=""},Shop={DecorSlots={},Bank=Catalog.Get("StarterBank"),KitchenPlan="BALANCED",Upgrades={Kitchen=0,Service=0,Decor=0,Space=0,Stock=0},Workers={}},Stats={Served=0,BestShift=0,FastestFive=0},Receipts={}}
end
local function clean(d)
 if type(d)~="table" then d=new() end
 local defaults=new()
 local savedVersion=tonumber(d.Version) or 1
 for k,v in pairs(defaults) do if d[k]==nil then d[k]=v end end
 for k,v in pairs(defaults.Equipped) do if d.Equipped[k]==nil then d.Equipped[k]=v end end
 for k,v in pairs(defaults.Shop) do if d.Shop[k]==nil then d.Shop[k]=v end end
 for k,v in pairs(defaults.Shop.Upgrades) do if type(d.Shop.Upgrades[k])~="number" then d.Shop.Upgrades[k]=v end end
 for k,v in pairs(defaults.Stats) do if type(d.Stats[k])~="number" then d.Stats[k]=v end end
 -- v3 (2026-12 economy rebalance): Cash upgrade/staff prices were divided by 2.5, so saved Cash
 -- keeps the same buying power. Runs once; the version bump is persisted with the session claim.
 if savedVersion<3 then
  if type(d.Shop.Bank)=="number" then d.Shop.Bank=math.floor(d.Shop.Bank/2.5) end
  d.Version=3
 end
 return d
end
function Profiles.MergeReceipts(candidate,old)
 for id,amount in pairs(old and old.Receipts or {}) do
  if not candidate.Receipts[id] then
   candidate.Receipts[id]=amount
   if type(amount)=="number" then candidate.Gems+=amount end
  end
 end
 return candidate
end
function Profiles.BuildReceipt(base,old,purchaseId,gems)
 local candidate=Profiles.MergeReceipts(copy(base),old)
 if not candidate.Receipts[purchaseId] then candidate.Gems+=gems;candidate.Receipts[purchaseId]=gems end
 return candidate
end
local function lock(id)
 while busy[id] do task.wait() end
 busy[id]=true
end
local function unlock(id) busy[id]=nil end
function Profiles.Load(player)
 local id=player.UserId
 lock(id)
 local data,problem
 if Profiles.Sandbox then data=new() else
  -- Retry for ~30s: the previous server usually releases the session lock within a few seconds of a server hop.
  for attempt=1,6 do
   local ok,result=pcall(function()
    return store:UpdateAsync("u_"..id,function(old)
     old=clean(old)
     if old.Session and old.Session.Token~=token and old.Session.Expires>os.time() then return nil end
     old.Session={Token=token,Expires=os.time()+180}
     return old
    end)
   end)
   if ok and result then data=result;problem=nil;break end
   problem=ok and "Your save is open on another server. Rejoin shortly." or "Your save could not load. Please rejoin."
   if attempt<6 then
    task.wait(5)
    if not player.Parent then break end
   end
  end
 end
 if data then Profiles.Sessions[id]={Data=clean(data),Player=player} end
 unlock(id)
 return data,problem
end
-- Co-op custody: a crew member who inherits a kitchen keeps running the departed owner's shop
-- (Shop table plus the kitchen look) for the rest of the session. Custody never reaches the heir's own save.
Profiles.ShopLookKeys={"Theme","StaffStyle","ShopEffect","TeamStyle"}
local function view(s)
 local c=s.Custody;if not c then return s.Data end
 if not s.View then
  local out=table.clone(s.Data);out.Shop=c.Shop;out.Equipped=table.clone(s.Data.Equipped)
  for _,k in Profiles.ShopLookKeys do out.Equipped[k]=c.Equipped[k] or "" end
  s.View=out
 end
 return s.View
end
function Profiles.SetCustody(player,data)
 local s=Profiles.Sessions[player.UserId];if not s then return end
 local look={};if data then for _,k in Profiles.ShopLookKeys do look[k]=data.Equipped and data.Equipped[k] or "" end end
 s.Custody=data and {Shop=copy(data.Shop),Equipped=look} or nil;s.View=nil
end
function Profiles.InCustody(player) local s=Profiles.Sessions[player.UserId];return s~=nil and s.Custody~=nil end
function Profiles.Get(player) local s=Profiles.Sessions[player.UserId];return s and view(s) end
function Profiles.Mutate(player,fn)
 local id=player.UserId;lock(id)
 local s=Profiles.Sessions[id]
 if not s or s.Closing then unlock(id);return false,"Profile unavailable" end
 local trial=copy(view(s))
 local ok,allowed,message=pcall(fn,trial)
 if ok and allowed~=false then
  local c=s.Custody
  if c then
   -- Shop changes stay with the inherited kitchen; the heir's own shop and look are untouched.
   c.Shop=trial.Shop;trial.Shop=s.Data.Shop
   for _,k in Profiles.ShopLookKeys do c.Equipped[k]=trial.Equipped[k];trial.Equipped[k]=s.Data.Equipped[k] end
  end
  s.Data=trial;s.Dirty=true;s.View=nil
 end
 unlock(id)
 if not ok then warn("Profile transaction rejected",allowed);return false,"Transaction failed" end
 return allowed~=false,message
end
function Profiles.Save(player,release)
 local id=player.UserId;lock(id);local s=Profiles.Sessions[id]
 if not s then unlock(id);return false end
 if release then s.Closing=true end
 local success=true
 if not Profiles.Sandbox then
  local snapshot=copy(s.Data)
  local ok,result=pcall(function()
   return store:UpdateAsync("u_"..id,function(old)
    if not old or not old.Session or old.Session.Token~=token then return nil end
    local candidate=Profiles.MergeReceipts(copy(snapshot),old)
    if release then candidate.Session=nil else candidate.Session={Token=token,Expires=os.time()+180} end
    return candidate
   end)
  end)
  success=ok and result~=nil
  if success then s.Data=result;s.Dirty=false;s.View=nil elseif not release then
   s.Player:Kick("Save connection lost. Please rejoin to protect your progress.")
  end
 end
 if release and success then Profiles.Sessions[id]=nil end
 unlock(id);return success
end
function Profiles.Receipt(player,purchaseId,gems)
 if Profiles.Sandbox then return false end
 local id=player.UserId;lock(id);local s=Profiles.Sessions[id]
 if not s or s.Closing then unlock(id);return false end
 local base=copy(s.Data)
 local ok,result=pcall(function()
  return store:UpdateAsync("u_"..id,function(old)
   if not old or not old.Session or old.Session.Token~=token then return nil end
   local candidate=Profiles.BuildReceipt(base,old,purchaseId,gems)
   candidate.Session={Token=token,Expires=os.time()+180}
   return candidate
  end)
 end)
 if ok and result then s.Data=result;s.Dirty=false;s.View=nil end
 unlock(id);return ok and result~=nil
end
function Profiles.Start()
 task.spawn(function()
  while true do
   task.wait(50)
   for _,s in pairs(Profiles.Sessions) do
    if not s.Closing then task.spawn(function() Profiles.Save(s.Player,false) end) end
   end
  end
 end)
 game:BindToClose(function()
  local pending=0
  for _,s in pairs(Profiles.Sessions) do
   pending+=1;task.spawn(function()
    for _=1,3 do if Profiles.Save(s.Player,true) then break end;task.wait(1) end
    pending-=1
   end)
  end
  local deadline=os.clock()+25;while pending>0 and os.clock()<deadline do task.wait(.1) end
 end)
end
return Profiles

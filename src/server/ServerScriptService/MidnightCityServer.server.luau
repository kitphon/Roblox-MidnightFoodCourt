
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Marketplace=game:GetService("MarketplaceService")
local folder=script.Parent:WaitForChild("MidnightCityModules")
local Catalog=require(folder.Catalog)
local Profiles=require(folder.Profiles)
local Shops=require(folder.ShopService)
local City=require(folder.City)
local Style=require(folder.StyleService)
local Transit=require(folder.Transit)
local network=RS:WaitForChild("MidnightNetwork")
require(RS.MidnightStyle.FoodFactory).RegisterAll(RS:WaitForChild("MidnightIcons"))
Catalog.Start();Profiles.Start();Shops.Start();Transit.Prepare();City.Start();Transit.Start();Style.Start(Shops);require(folder.ShopSaves).Start(Shops)
require(folder.Courier).Start(Shops);require(folder.Leaderboards).Start(Shops)
-- Separate buckets so menu refreshes never block gameplay commands (e.g. CookSkill timing).
local lastSnapshot,lastCommand,skillWindow={},{},{}
local function limited(bucket,player,interval)
 local now=os.clock()
 if now-(bucket[player] or 0)<interval then return true end
 bucket[player]=now;return false
end
network.Snapshot.OnServerInvoke=function(player,full)
 if limited(lastSnapshot,player,.12) then return {Ready=false,Retry=true} end
 -- Clients cache the static catalogs; they pass false to skip them on routine refreshes.
 return Shops.Snapshot(player,full~=false)
end
network.Command.OnServerInvoke=function(player,action,id)
 if type(action)~="string" or #action>24 or (type(id)~="string" and type(id)~="number" and id~=nil) then return {Ok=false,Message="Invalid request"} end
 if type(id)=="string" and #id>80 then return {Ok=false,Message="Invalid item"} end
 if action=="CookSkill" then
  -- Minigame inputs (POUR down/up, TOSS/FOLD taps) can legitimately arrive milliseconds apart,
  -- so they skip the 0.18 s command gap; E.Skill has its own per-kind guards. Only a flood cap here.
  local now=os.clock();local w=skillWindow[player]
  if not w or now-w.Start>=1 then w={Start=now,Count=0};skillWindow[player]=w end
  w.Count+=1
  if w.Count>15 then return {Ok=false,Message="Please wait a moment"} end
 elseif limited(lastCommand,player,.18) then return {Ok=false,Message="Please wait a moment"} end
 if action=="Topup" then
  local product=Catalog.Find(id)
  if not product or not product.ProductId then return {Ok=false,Message="Unknown product"} end
  if Profiles.Sandbox or product.ProductId<=0 then return {Ok=false,Message="Robux purchases are not configured yet"} end
  if not Profiles.Get(player) then return {Ok=false,Message="Profile not ready"} end
  local ok=pcall(function() Marketplace:PromptProductPurchase(player,product.ProductId) end)
  return {Ok=ok,Message=ok and "Complete the Roblox purchase prompt" or "Purchase prompt unavailable"}
 end
 local ok,a,b=pcall(Shops.Command,player,action,id)
 if not ok then warn("Midnight command failed",a);return {Ok=false,Message="Please try again"} end
 return {Ok=a,Message=b or (a and "Done" or "Unavailable")}
end
Marketplace.ProcessReceipt=function(info)
 local player=Players:GetPlayerByUserId(info.PlayerId)
 if not player then return Enum.ProductPurchaseDecision.NotProcessedYet end
 local match
 for _,p in ipairs(Catalog.Products) do if p.ProductId>0 and p.ProductId==info.ProductId then match=p;break end end
 if not match then return Enum.ProductPurchaseDecision.NotProcessedYet end
 local granted=Profiles.Receipt(player,tostring(info.PurchaseId),match.Gems)
 if granted then
  local pd=Shops.PlayerData[player];if pd then Shops.SyncPlayer(player) end
  network.Notice:FireClient(player,"+"..match.Gems.." Gems")
  return Enum.ProductPurchaseDecision.PurchaseGranted
 end
 return Enum.ProductPurchaseDecision.NotProcessedYet
end
-- Owner-only support command: /admin in chat (never delivered to other players). Lets the experience owner
-- make good a purchase that did not arrive. Every grant is logged in the output and in the player's profile.
do
 local TextChat=game:GetService("TextChatService")
 -- Replies must reach the screen: the Notice remote only shows inside open windows, so the owner's
 -- reply goes to the chat window and the player's gift to the HUD notice lane (MidnightGameplay).
 local feedback=RS:WaitForChild("MidnightFeedback")
 local function gift(target,text) network.Notice:FireClient(target,text);feedback:FireClient(target,"SupportGift",{Text=text}) end
 local StyleCatalog=require(RS.MidnightStyle.StyleCatalog)
 local LIMITS={gems=5000,coins=100000,cash=100000}
 local function isAdmin(userId) return game.CreatorType==Enum.CreatorType.User and userId==game.CreatorId and userId~=0 end
 local function find(query)
  query=string.lower(query or "");if query=="" then return nil,"Name a player in this server" end
  local hits={}
  for _,p in Players:GetPlayers() do
   local name,display=string.lower(p.Name),string.lower(p.DisplayName)
   if name==query or display==query then return p end
   if string.sub(name,1,#query)==query or string.sub(display,1,#query)==query then table.insert(hits,p) end
  end
  if #hits==1 then return hits[1] end
  return nil,#hits==0 and ("No player matching '"..query.."' in this server") or ("'"..query.."' matches "..#hits.." players; type more of the name")
 end
 local function log(target,admin,kind,value)
  Profiles.Mutate(target,function(d)
   d.AdminGrants=type(d.AdminGrants)=="table" and d.AdminGrants or {}
   table.insert(d.AdminGrants,{At=os.time(),By=admin.UserId,Kind=kind,Value=value})
   while #d.AdminGrants>20 do table.remove(d.AdminGrants,1) end
   return true
  end)
  print(("[Admin] %s (%d) gave %s %s to %s (%d)"):format(admin.Name,admin.UserId,tostring(value),kind,target.Name,target.UserId))
 end
 local function run(admin,text)
  local words={};for w in string.gmatch(text,"%S+") do table.insert(words,w) end
  local sub=string.lower(words[2] or "help")
  if sub=="help" then
   local packs={};for _,pack in StyleCatalog.Packs do table.insert(packs,pack.Id) end
   return "/admin gems|coins|cash <player> <amount> • /admin pack <player> <packId> • packs: "..table.concat(packs,", ")
  end
  if not Profiles.Get(admin) then return "Your profile is not ready" end
  local target,problem=find(words[3]);if not target then return problem end
  if not Profiles.Get(target) then return target.Name.."'s profile is not ready" end
  if sub=="pack" then
   local pack=StyleCatalog.Find and StyleCatalog.Find(words[4] or "") or nil
   if not pack or not pack.Items then return "Unknown pack. Type /admin help for pack IDs" end
   local ok,msg=Style.GrantPack(target,pack.Id)
   if not ok then return msg or "Could not grant the pack" end
   log(target,admin,"pack",pack.Id);Shops.SyncPlayer(target)
   gift(target,"Support gift: "..pack.Name)
   return "Gave "..pack.Name.." to "..target.Name
  end
  local limit=LIMITS[sub];if not limit then return "Unknown command. Type /admin help" end
  local amount=tonumber(words[4]);if not amount or amount%1~=0 or amount<1 or amount>limit then return "Amount must be a whole number from 1 to "..limit end
  local ok=Profiles.Mutate(target,function(d)
   if sub=="gems" then d.Gems+=amount elseif sub=="coins" then d.Coins+=amount else d.Shop.Bank+=amount end
   return true
  end)
  if not ok then return "Could not update "..target.Name end
  log(target,admin,sub,amount);Shops.SyncPlayer(target)
  local label=({gems="Gems",coins="Style Coins",cash="Cash"})[sub]
  gift(target,"Support gift: +"..amount.." "..label)
  return "Gave "..amount.." "..label.." to "..target.Name
 end
 local command=Instance.new("TextChatCommand");command.Name="MidnightAdmin";command.PrimaryAlias="/admin"
 pcall(function() command.DeliverMessage=false end)
 command.Parent=TextChat:WaitForChild("TextChatCommands",10) or TextChat
 command.Triggered:Connect(function(source,text)
  local admin=Players:GetPlayerByUserId(source.UserId)
  if not admin or not isAdmin(admin.UserId) then return end
  print(("[Admin] %s: %s"):format(admin.Name,text))
  local ok,reply=pcall(run,admin,text)
  feedback:FireClient(admin,"AdminReply",{Text=ok and reply or "Admin command failed"})
  if not ok then warn("Admin command failed",reply) end
 end)
end
Players.PlayerAdded:Connect(function(p) task.spawn(Shops.AddPlayer,p) end)
Players.PlayerRemoving:Connect(function(p) lastSnapshot[p]=nil;lastCommand[p]=nil;skillWindow[p]=nil;Shops.RemovePlayer(p) end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(Shops.AddPlayer,p) end
print("Midnight City ready: 4 kitchens / 4 crew per kitchen / "..(Profiles.Sandbox and "Studio sandbox" or "persistent profiles"))
-- Remind the developer which Robux items still have no ID (they show as "Coming soon" to players).
do
 local Money=require(RS.MidnightStyle.MonetizationConfig);local missing={}
 for key,id in pairs(Money.Passes) do if id<=0 then table.insert(missing,"Pass "..key) end end
 for key,id in pairs(Money.Products) do if id<=0 then table.insert(missing,"Product "..key) end end
 table.sort(missing)
 if #missing>0 then warn("MonetizationConfig: "..#missing.." item(s) not configured yet: "..table.concat(missing,", ")) end
end

-- Global, friend and personal rankings. Studio sandbox boards use only players in the current server.
local Players=game:GetService("Players")
local DataStoreService=game:GetService("DataStoreService")
local Run=game:GetService("RunService")
local Profiles=require(script.Parent.Profiles)
local Quests=require(script.Parent.Quests)
local Catalog=require(script.Parent.Catalog)
local L={Weekly={},AllTime={},BestShift={},FastestFive={},Names={},FriendCache={},FriendBusy={},Live=not Profiles.Sandbox}
local suffix=Run:IsStudio() and "_Studio" or ""
local function stats(player)
 local d=Profiles.Get(player);if not d then return 0,0,0,0 end
 local q=d.Quests;local s=d.Stats or {}
 local week=q and q.Week==Quests.ThisWeek() and q.WeekServed or 0
 return week,s.Served or 0,s.BestShift or 0,s.FastestFive or 0
end
local function weeklyStore() return DataStoreService:GetOrderedDataStore("MidnightServed_W"..Quests.ThisWeek()..suffix) end
local allTimeStore=L.Live and DataStoreService:GetOrderedDataStore("MidnightServed_All"..suffix)
local bestShiftStore=L.Live and DataStoreService:GetOrderedDataStore("MidnightBestShift"..suffix)
local fastestFiveStore=L.Live and DataStoreService:GetOrderedDataStore("MidnightFastestFive"..suffix)
local function push(userId,week,all,best,fastest)
 if not L.Live then return end
 if week>0 then pcall(function() weeklyStore():SetAsync("u_"..userId,math.floor(week)) end) end
 if all>0 then pcall(function() allTimeStore:SetAsync("u_"..userId,math.floor(all)) end) end
 if best>0 then pcall(function() bestShiftStore:SetAsync("u_"..userId,math.floor(best)) end) end
 if fastest>0 then pcall(function() fastestFiveStore:SetAsync("u_"..userId,math.floor(fastest)) end) end
end
local function nameOf(userId)
 local p=Players:GetPlayerByUserId(userId);if p then return p.DisplayName end
 if L.Names[userId] then return L.Names[userId] end
 local ok,name=pcall(function() return Players:GetNameFromUserIdAsync(userId) end)
 L.Names[userId]=ok and name or "Player";return L.Names[userId]
end
local function read(store,ascending)
 local rows={}
 local ok,pages=pcall(function() return store:GetSortedAsync(ascending==true,10) end)
 if not ok then return nil end
 for _,entry in pages:GetCurrentPage() do
  local userId=tonumber(tostring(entry.key):match("^u_(%d+)$"))
  if userId then table.insert(rows,{Name=nameOf(userId),Value=entry.value,UserId=userId}) end
 end
 return rows
end
local function localFriendRows(player)
 local best,fast={},{}
 for _,p in Players:GetPlayers() do
  local include=p==player
  if not include then local ok,value=pcall(function() return player:IsFriendsWith(p.UserId) end);include=ok and value end
  if include then
   local _,_,b,f=stats(p)
   if b>0 or p==player then table.insert(best,{Name=p.DisplayName,Value=b,UserId=p.UserId}) end
   if f>0 or p==player then table.insert(fast,{Name=p.DisplayName,Value=f,UserId=p.UserId}) end
  end
 end
 table.sort(best,function(a,b) return a.Value>b.Value end)
 table.sort(fast,function(a,b) if a.Value==0 then return false elseif b.Value==0 then return true else return a.Value<b.Value end end)
 return {BestShift=best,FastestFive=fast,Loading=false,Limited=false}
end
local function refreshFriends(player)
 if not player.Parent or L.FriendBusy[player.UserId] then return end
 if not L.Live then L.FriendCache[player.UserId]=localFriendRows(player);return end
 local cached=L.FriendCache[player.UserId]
 if cached and os.clock()-(cached.At or 0)<300 then return end
 L.FriendBusy[player.UserId]=true
 task.spawn(function()
  local _,_,selfBest,selfFast=stats(player)
  local best={{Name=player.DisplayName,Value=selfBest,UserId=player.UserId}}
  local fast=selfFast>0 and {{Name=player.DisplayName,Value=selfFast,UserId=player.UserId}} or {}
  local limit=math.max(1,math.floor(Catalog.Get("FriendLeaderboardLimit",20)))
  local friends={}
  local ok,pages=pcall(function() return Players:GetFriendsAsync(player.UserId) end)
  if ok then
   while true do
    for _,friend in pages:GetCurrentPage() do table.insert(friends,friend);if #friends>=limit then break end end
    if #friends>=limit or pages.IsFinished then break end
    local advanced=pcall(function() pages:AdvanceToNextPageAsync() end);if not advanced then break end
   end
  end
  for _,friend in friends do
   local key="u_"..friend.Id
   local okBest,b=pcall(function() return bestShiftStore:GetAsync(key) end)
   local okFast,f=pcall(function() return fastestFiveStore:GetAsync(key) end)
   local name=friend.DisplayName or friend.Username or "Friend"
   if okBest and type(b)=="number" and b>0 then table.insert(best,{Name=name,Value=b,UserId=friend.Id}) end
   if okFast and type(f)=="number" and f>0 then table.insert(fast,{Name=name,Value=f,UserId=friend.Id}) end
   task.wait(.05)
  end
  table.sort(best,function(a,b) return a.Value>b.Value end)
  table.sort(fast,function(a,b) return a.Value<b.Value end)
  L.FriendCache[player.UserId]={BestShift=best,FastestFive=fast,Loading=false,Limited=#friends>=limit,At=os.clock()}
  L.FriendBusy[player.UserId]=nil
 end)
end
local function refresh()
 if L.Live then
  L.Weekly=read(weeklyStore()) or L.Weekly;L.AllTime=read(allTimeStore) or L.AllTime
  L.BestShift=read(bestShiftStore) or L.BestShift;L.FastestFive=read(fastestFiveStore,true) or L.FastestFive
  return
 end
 local week,all,best,fast={},{},{},{}
 for _,p in Players:GetPlayers() do
  local w,a,b,f=stats(p)
  table.insert(week,{Name=p.DisplayName,Value=w,UserId=p.UserId});table.insert(all,{Name=p.DisplayName,Value=a,UserId=p.UserId})
  table.insert(best,{Name=p.DisplayName,Value=b,UserId=p.UserId});if f>0 then table.insert(fast,{Name=p.DisplayName,Value=f,UserId=p.UserId}) end
 end
 table.sort(week,function(a,b) return a.Value>b.Value end);table.sort(all,function(a,b) return a.Value>b.Value end)
 table.sort(best,function(a,b) return a.Value>b.Value end);table.sort(fast,function(a,b) return a.Value<b.Value end)
 L.Weekly,L.AllTime,L.BestShift,L.FastestFive=week,all,best,fast
end
function L.Snapshot(player)
 local w,a,b,f=stats(player);refreshFriends(player)
 local friends=L.FriendCache[player.UserId] or {BestShift={{Name=player.DisplayName,Value=b,UserId=player.UserId}},FastestFive=f>0 and {{Name=player.DisplayName,Value=f,UserId=player.UserId}} or {},Loading=L.Live,Limited=false}
 return {Live=L.Live,Weekly=L.Weekly,AllTime=L.AllTime,BestShift=L.BestShift,FastestFive=L.FastestFive,Friends=friends,MyWeek=w,MyAll=a,MyBestShift=b,MyFastestFive=f}
end
function L.Start(service)
 service.SnapshotExtras.Ranks=L.Snapshot
 Players.PlayerRemoving:Connect(function(p)
  local w,a,b,f=stats(p);local id=p.UserId;task.spawn(push,id,w,a,b,f)
  L.FriendCache[id]=nil;L.FriendBusy[id]=nil
 end)
 task.spawn(function()
  local nextPush=os.clock()+30
  while true do
   if os.clock()>=nextPush then
    nextPush=os.clock()+120
    for _,p in Players:GetPlayers() do local w,a,b,f=stats(p);push(p.UserId,w,a,b,f);task.wait(.5) end
   end
   refresh();task.wait(L.Live and 60 or 10)
  end
 end)
end
return L

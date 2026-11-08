local RS=game:GetService("ReplicatedStorage")
local Profiles=require(script.Parent.Profiles)
local Recipes=require(RS.MidnightStyle.RecipeCatalog)
local Catalog=require(script.Parent.Catalog)
local E={Service=nil,Pings={},PingAt={}}
-- True when the shop's Bank covers at least one Upgrade Desk purchase, so the training guide can send
-- the owner to the desk instead of the bell. Read-only; purchases still go through ShopService.
local function upgradeAffordable(d)
 if not d or not d.Shop then return false end
 for _,item in ipairs(Catalog.Upgrades) do
  local level=(d.Shop.Upgrades or {})[item.Id] or 0
  if level<item.Max and (d.Shop.Bank or 0)>=Catalog.Cost(item,level+1) then return true end
 end
 return false
end
E.Tiers={{Name="Corner Kitchen",Need=0},{Name="Neighborhood Favorite",Need=6},{Name="City Hotspot",Need=25},{Name="Midnight Landmark",Need=60},{Name="Kitchen Legend",Need=125}}
E.Stamps={
 {Id="FIRST_SALE",Icon="🍜",Name="First Bowl",Description="Serve your first order",Coins=20},
 {Id="PERFECT",Icon="⭐",Name="Perfect Timing",Description="Cook a Perfect meal",Coins=30},
 {Id="COMBO_3",Icon="🔥",Name="Hot Streak",Description="Reach a 3-order combo",Coins=35},
 {Id="SPECIAL_GUEST",Icon="🎉",Name="VIP Night",Description="Serve a regular, party or reviewer",Coins=40},
 {Id="SHIFT_WIN",Icon="🌙",Name="Night Complete",Description="Finish a shift with at least one sale",Coins=25},
}
E.Plans={
 {Id="BALANCED",Icon="⚖",Name="Balanced",Description="Standard cooking, patience and meal value",Cook=1,Patience=1,Value=1},
 {Id="RUSH",Icon="⚡",Name="Rush Line",Description="Cook 18% faster • customers lose patience 22% faster",Cook=.82,Patience=.78,Value=1},
 {Id="PREMIUM",Icon="✦",Name="Premium Plates",Description="Meals earn +15% • cooking takes 18% longer",Cook=1.18,Patience=1,Value=1.15},
}
local function plan(d)
 local id=d and d.Shop and d.Shop.KitchenPlan or "BALANCED"
 for _,entry in E.Plans do if entry.Id==id then return entry end end
 return E.Plans[1]
end
function E.Plan(shop) return plan(shop and shop.Owner and Profiles.Get(shop.Owner)) end
function E.AwardStamp(player,id)
 local stamp;for _,entry in E.Stamps do if entry.Id==id then stamp=entry;break end end
 if not stamp or not player then return false end
 local awarded=false
 Profiles.Mutate(player,function(d)
  d.Collections=d.Collections or {}
  if d.Collections[id] then return true end
  d.Collections[id]=os.time();d.Coins+=stamp.Coins;awarded=true
  return true
 end)
 if awarded then
  RS.MidnightFeedback:FireClient(player,"PassportStamp",stamp)
  RS.MidnightNetwork.Notice:FireClient(player,stamp.Icon.." Passport stamp: "..stamp.Name.." • +"..stamp.Coins.." Style Coins")
 end
 return awarded
end
function E.Passport(d)
 local owned=d and d.Collections or {};local rows={};local count=0
 for _,stamp in E.Stamps do
  local row=table.clone(stamp);row.Owned=owned[stamp.Id]~=nil;if row.Owned then count+=1 end;table.insert(rows,row)
 end
 return {Count=count,Total=#E.Stamps,Stamps=rows}
end
local function career(d)
 d.Shop.Career=d.Shop.Career or {Served=0,Perfect=0,Reviews=0,ReviewTotal=0,Visits=0}
 return d.Shop.Career
end
function E.Tier(d)
 local c=career(d);local level=1
 for i,t in E.Tiers do if c.Served>=t.Need then level=i end end
 return level,E.Tiers[level],E.Tiers[level+1]
end
-- Prestige after Kitchen Legend: one Legend Star per 50 more served orders (max 20), +2% meal value each.
E.StarStart,E.StarStep,E.MaxStars=125,50,20
function E.Stars(d)
 local c=career(d)
 if c.Served<E.StarStart then return 0 end
 return math.min(E.MaxStars,math.floor((c.Served-E.StarStart)/E.StarStep))
end
function E.NextStarAt(d)
 local stars=E.Stars(d)
 return stars<E.MaxStars and E.StarStart+E.StarStep*(stars+1) or nil
end
function E.Foods(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner)
 local ids=Recipes.Unlocked(d and d.Equipped.Theme or "",d and E.Tier(d) or 1)
 if d and E.Tier(d)>=3 and d.Shop.SignatureEnabled then ids[2]="SIGNATURE_RICE" end
 return ids
end
function E.Prepare(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner)
 local level=d and E.Tier(d) or 1
 if shop.Model:GetAttribute("MenuLevel")~=level then shop.Model:SetAttribute("MenuLevel",level);shop.StyleKey=nil end
 local enabled=d and E.Tier(d)>=3 and d.Shop.SignatureEnabled==true or false
 if shop.Model:GetAttribute("SignatureMenu")~=enabled then shop.Model:SetAttribute("SignatureMenu",enabled);shop.StyleKey=nil end
end
local function notice(shop,message)
 for p in pairs(shop.Members) do RS.MidnightNetwork.Notice:FireClient(p,message) end
end
function E.Tutorial(player,event)
 local d=Profiles.Get(player);if not d then return end
 local step=d.TutorialStep or 1
 local events={"Open","Cook","Skill","Serve","Upgrade"}
 if events[step]~=event then return end
 local firstOrderReward=false
 Profiles.Mutate(player,function(data)
  data.TutorialStep=step+1
  -- Pay the first meaningful reward as soon as the first meal is served. Older
  -- profiles already waiting at the Upgrade step still receive it on completion.
  if data.TutorialStep>=5 and not data.TutorialRewarded then
   data.TutorialRewarded=true;data.Coins+=50;data.Owned["emote_wave"]=true;firstOrderReward=true
  end
  return true
 end)
 if firstOrderReward then RS.MidnightFeedback:FireClient(player,"FirstOrderReward",{Coins=50,Item="Friendly Wave"}) end
 if step==4 then RS.MidnightNetwork.Notice:FireClient(player,"First order complete! +50 Style Coins + Friendly Wave unlocked. Visit the Upgrade Desk next.")
 elseif step==5 then RS.MidnightNetwork.Notice:FireClient(player,"Training complete! You are ready for another shift.") end
end
function E.Training(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner);return d and (d.TutorialStep or 1)<=4
end
-- Steps 1-4 pause customer patience and interruptions. The Upgrade Desk step (5) keeps that grace only
-- for the shift in which training began, so an owner who never buys an upgrade still gets real
-- patience/interruptions from the next shift on.
function E.TutorialActive(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner);if not d then return false end
 local step=d.TutorialStep or 1
 return step<=4 or (step==5 and shop.UpgradeStepGrace==true)
end
function E.BeginShift(shop)
 local owner=shop.Owner and Profiles.Get(shop.Owner)
 shop.UpgradeStepGrace=owner~=nil and (owner.TutorialStep or 1)<=4
 shop.ShiftGoals={Manual=0,Perfect=0,Refills=0,Paid={}}
 shop.PartyRemaining=0;shop.PartySize=0;shop.PartyIndex=0
end
function E.Goal(shop,kind,actor)
 local g=shop.ShiftGoals;if not g then return end
 g[kind]=(g[kind] or 0)+1
 local targets={Manual=3,Perfect=2,Refills=2}
 if targets[kind] and g[kind]>=targets[kind] and not g.Paid[kind] and shop.Owner then
  g.Paid[kind]=true
  Profiles.Mutate(shop.Owner,function(d) d.Shop.Bank+=60;return true end)
  notice(shop,"Team goal complete: "..kind.." • +$60 Cash")
 end
end
function E.RegularLevel(d)
 local visits=d.Shop.RileyServed or 0
 local level=visits>=15 and 4 or visits>=8 and 3 or visits>=3 and 2 or 1
 return level,visits,({3,8,15,15})[level]
end
function E.Popularity(d)
 local c=career(d)
 return c.Reviews>0 and math.clamp(math.floor(c.ReviewTotal/c.Reviews*20+.5),0,100) or 0
end
function E.Review(shop,quality,score,missed)
 if not shop.Owner then return end
 local speed=shop.Patience or 0
 local meal=quality=="Perfect" and 5 or quality=="Good" and 4 or quality=="Normal" and 3 or quality=="Fair" and 2 or 1
 local service=speed>=.65 and 5 or speed>=.35 and 4 or speed>=.15 and 3 or 2
 local stars=missed and 2 or math.clamp(math.floor((meal+service)/2+.5),1,5)
 local speedName=speed>=.65 and "Fast" or speed>=.35 and "On time" or "Slow"
 local reason=missed and "The order was not served before the guest left." or ("Meal: "..(quality or "Normal")..(type(score)=="number" and (" ("..score.."/100)") or "")..". Service: "..speedName..".")
 local review
 Profiles.Mutate(shop.Owner,function(d)
  local c=career(d);c.Reviews+=1;c.ReviewTotal+=stars
  local popularity=E.Popularity(d)
  review={Stars=stars,Reason=reason,Popularity=popularity,At=os.time(),Rush=stars>=4 and popularity>=80}
  d.Shop.LastFoodReview=review
  return true
 end)
 if not review then return end -- Owner profile closing/unavailable: skip the review safely.
 if review.Rush then shop.RushUntil=workspace:GetServerTimeNow()+60
 elseif review.Popularity<80 then shop.RushUntil=0 end
 for p in pairs(shop.Members) do RS.MidnightFeedback:FireClient(p,"ReviewResult",review) end
 notice(shop,"Food review: "..stars.."/5 • Popularity "..review.Popularity.."/100"..(review.Rush and " • Rush hour for 60 seconds!" or ""))
end
function E.Customer(shop,available)
 local owner=shop.Owner;local d=owner and Profiles.Get(owner)
 local kind="Guest";local food=E.Training(shop) and available[1] or available[math.random(1,#available)]
 if not d then return food end
 local visits=career(d).Visits+1
 Profiles.Mutate(owner,function(data) career(data).Visits=visits;return true end)
 if (shop.PartyRemaining or 0)>0 then
   kind="Party";shop.PartyRemaining-=1;shop.PartyIndex+=1
 elseif not E.Training(shop) then
  if visits%7==0 then kind="Reviewer"
  elseif visits%5==0 or (shop.RushUntil or 0)>workspace:GetServerTimeNow() and visits%2==0 then
   kind="Party";shop.PartySize=math.random(2,3);shop.PartyIndex=1;shop.PartyRemaining=shop.PartySize-1;shop.PartyServed=0
   shop.PartyMenu=table.clone(available)
   for i=#shop.PartyMenu,2,-1 do local j=math.random(1,i);shop.PartyMenu[i],shop.PartyMenu[j]=shop.PartyMenu[j],shop.PartyMenu[i] end
  elseif visits%3==0 then kind="Regular" end
 end
 if kind=="Party" then
  local planned=shop.PartyMenu and shop.PartyMenu[(shop.PartyIndex-1)%#shop.PartyMenu+1]
  if planned and table.find(available,planned) then food=planned end
 elseif kind=="Regular" then
  local theme=d.Equipped.Theme or "";local favorite=d.Shop.RegularFavorites and d.Shop.RegularFavorites[theme]
  if not favorite or not table.find(available,favorite) then
   favorite=food
   Profiles.Mutate(owner,function(data) data.Shop.RegularFavorites=data.Shop.RegularFavorites or {};data.Shop.RegularFavorites[theme]=favorite;return true end)
  end
  food=favorite
 elseif (d.Shop.FeatureSlot or 0)>0 and math.random()<.35 then
  local feature=E.Foods(shop)[d.Shop.FeatureSlot]
  if table.find(available,feature) then food=feature end
 end
 local regularLevel=E.RegularLevel(d)
 shop.CustomerRegularLevel=kind=="Regular" and regularLevel or 0
 shop.CustomerKind=kind;shop.CustomerPatienceFactor=kind=="Reviewer" and .8 or kind=="Regular" and (1.25+.05*(regularLevel-1)) or kind=="Party" and .9 or 1
 shop.CustomerBonus=kind=="Reviewer" and 1.5 or kind=="Regular" and (1.15+.05*(regularLevel-1)) or kind=="Party" and 1.1 or 1
 shop.CustomerTitle=kind=="Regular" and ("Riley • Friendship ♥"..regularLevel) or kind=="Reviewer" and "Food Reviewer" or kind=="Party" and ("Dinner Party "..shop.PartyIndex.."/"..shop.PartySize) or "Guest"
 shop.OrderStarted=workspace:GetServerTimeNow()
 return food
end
function E.Arrived(shop,model)
 model:SetAttribute("CustomerKind",shop.CustomerKind)
 if shop.CustomerKind=="Regular" then shop.CustomerName="Riley";model:SetAttribute("CustomerName","Riley") end
 if shop.CustomerKind=="Reviewer" then
  notice(shop,"Food reviewer! Serve promptly; a Perfect meal earns the best review.")
 elseif shop.CustomerKind=="Regular" then notice(shop,"Riley is back for a favorite dish.")
 elseif shop.CustomerKind=="Party" then notice(shop,shop.CustomerTitle.." • Each guest orders and leaves in turn.") end
end
function E.NewTimingTarget(previous)
 local choices={.25,.35,.45,.55,.65,.75,.82}
 local available={}
 for _,v in choices do if not previous or math.abs(v-previous)>=.18 then table.insert(available,v) end end
 return available[math.random(1,#available)]
end
function E.TimingScore(phase,target,duration)
 local distance=math.abs(phase-target)*Recipes.SkillLeniency("TAP",duration)
 local score=math.clamp(math.floor(100*(1-distance/math.max(target,1-target))+.5),0,100)
 local quality=distance<=.075 and "Perfect" or distance<=.22 and "Good" or distance<=.4 and "Fair" or "Poor"
 return quality,score
end
-- Per-dish cooking minigames (see Recipes.Minigame). Every kind ends in the same
-- Perfect/Good/Fair/Poor + 0-100 score used by rewards, combo and Passport.
-- Distances are scaled so each kind's Perfect window is a similar span of real time
-- (the classic TAP sweep crosses the track twice, one-way kinds once).
-- One-way kinds give a single pass (TAP gives two), so their windows are a little wider than strict time parity.
-- Leniency, Perfect window, pour speed and the short-cook widening live in
-- RecipeCatalog.SkillTuning so the client draws exactly what the server grades.
E.PourFillShare=Recipes.SkillTuning.PourFillShare
local function leniency(pd,kind) return Recipes.SkillLeniency(kind,pd.CookDuration) end
local MISSED=.5
local function grade(dist)
 local quality=dist<=.075 and "Perfect" or dist<=.22 and "Good" or dist<=.4 and "Fair" or "Poor"
 return quality,math.clamp(math.floor(100*(1-dist/MISSED)+.5),0,100)
end
function E.NewSkill(player,pd,food,duration)
 local d=Profiles.Get(player)
 local kind=Recipes.Minigame(food)
 -- Training step 3 teaches the classic sweep; per-dish games start after it.
 if not d or (d.TutorialStep or 1)<=3 then kind="TAP" end
 if kind=="FOLD" and duration<1.2 then kind="SEAR" end
 local targets
 if kind=="TAP" then
  pd.SkillTarget=E.NewTimingTarget(pd.LastSkillTarget);pd.LastSkillTarget=pd.SkillTarget;targets={pd.SkillTarget}
 elseif kind=="SEAR" then targets={.45+math.random()*.3}
 elseif kind=="FOLD" then targets={.25+math.random()*.13,.62+math.random()*.18}
 elseif kind=="TOSS" then
  local beats=duration<1.6 and 2 or 3;local first=.22+math.random()*.08;local gap=(.86-first)/(beats-1)
  targets={};for i=1,beats do targets[i]=first+gap*(i-1) end
 else targets={.6+math.random()*.25} end -- POUR fill line
 pd.SkillKind=kind;pd.SkillTargets=targets;pd.SkillTarget=targets[1]
 pd.SkillHits={};pd.SkillHitCount=0;pd.SkillLastTap=0;pd.SkillHoldStart=0;pd.SkillHit=false
 pd.SkillPractice=kind~="TAP" and not (d and d.SkillSeen and d.SkillSeen[kind])
end
local function finishSkill(player,pd,quality,score)
 pd.SkillHit=true;pd.SkillHoldStart=0
 local cue=quality
 -- First time a player meets a minigame kind: a weak result is lifted to Good, like training.
 if pd.SkillPractice and (quality=="Fair" or quality=="Poor") then quality,score,cue="Good",70,"TrainingGrace" end
 pd.CookQuality=quality;pd.CookScore=score
 if pd.SkillPractice then
  local kind=pd.SkillKind
  Profiles.Mutate(player,function(d) d.SkillSeen=d.SkillSeen or {};if d.SkillSeen[kind] then return false end;d.SkillSeen[kind]=true;return true end)
 end
 E.Tutorial(player,"Skill")
 if cue=="TrainingGrace" then RS.MidnightFeedback:FireClient(player,cue,score) else RS.MidnightFeedback:FireClient(player,quality,score) end
 return true,quality.." • "..score.."/100 cooking score"
end
-- Average over every target; untouched beats/marks count as missed.
local function finishMulti(player,pd)
 local total=0
 for i=1,#pd.SkillTargets do total+=pd.SkillHits[i] or MISSED end
 local quality,score=grade(total/#pd.SkillTargets)
 return finishSkill(player,pd,quality,score)
end
local function pourFill(pd,now) return (now-pd.SkillHoldStart)/math.max(.1,pd.CookDuration*E.PourFillShare) end
local function finishPour(player,pd,fill)
 local quality,score=grade(math.abs(math.min(fill,1.25)-pd.SkillTargets[1])*leniency(pd,"POUR"))
 return finishSkill(player,pd,quality,score)
end
-- Called by ShopService when the cook timer ends, before the untouched-dish fallback.
function E.FinishSkill(player,pd)
 if pd.SkillHit or pd.Cooking=="" then return end
 local kind=pd.SkillKind or "TAP"
 if kind=="POUR" and (pd.SkillHoldStart or 0)>0 then finishPour(player,pd,pourFill(pd,workspace:GetServerTimeNow()))
 elseif (kind=="TOSS" or kind=="FOLD") and (pd.SkillHitCount or 0)>0 then finishMulti(player,pd)
 elseif pd.SkillPractice then finishSkill(player,pd,"Poor",0) end
end
function E.Skill(player,report)
 local pd=E.Service.PlayerData[player];local shop=pd and E.Service.Shops[pd.ShopId]
 if not shop or not shop.Members[player] or shop.Phase~="Playing" or pd.Cooking=="" or pd.SkillHit then return false,"No cooking action available" end
 local now=workspace:GetServerTimeNow();local started=pd.CookEnd-(pd.CookDuration or 1)
 if now<started or now>=pd.CookEnd then return false,"Cooking action expired" end
 local station=shop.Model:FindFirstChild(Recipes.Station(pd.Cooking) or "")
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not station or not root or (root.Position-station.Position).Magnitude>10 then return false,"Stay at your cooking station" end
 local kind=pd.SkillKind or "TAP"
 report=tostring(report or "")
 if kind=="POUR" then
  if report=="down" then
   if (pd.SkillHoldStart or 0)>0 then return false,"Already pouring" end
   pd.SkillHoldStart=now;E.Service.Sync(shop);return true,"Pouring"
  end
  local reported=tonumber(report:match("^up:(.+)$") or "")
  if (pd.SkillHoldStart or 0)<=0 or not reported then return false,"Hold to pour first" end
  -- Down and up travel with the same latency, so the server's own hold time is the anchor;
  -- the client's displayed fill is accepted only when close to it.
  local fill=pourFill(pd,now)
  if reported>=0 and math.abs(reported-fill)<=.12 then fill=reported end
  local ok,message=finishPour(player,pd,fill);E.Service.Sync(shop);return ok,message
 end
 local progress=math.clamp((now-started)/pd.CookDuration,0,1)
 local phase=kind=="TAP" and 1-math.abs(1-2*progress) or progress
 -- Score the marker position the player actually saw, while rejecting stale/spoofed reports.
 local reported=tonumber(report)
 if reported and reported>=0 and reported<=1 and math.abs(reported-phase)<=.12 then phase=reported end
 if kind=="TAP" then
  local quality,score=E.TimingScore(phase,pd.SkillTarget or .65,pd.CookDuration)
  local ok,message=finishSkill(player,pd,quality,score);E.Service.Sync(shop);return ok,message
 elseif kind=="SEAR" then
  local quality,score=grade(math.abs(phase-pd.SkillTargets[1])*leniency(pd,"SEAR"))
  local ok,message=finishSkill(player,pd,quality,score);E.Service.Sync(shop);return ok,message
 end
 -- TOSS / FOLD: several taps, at most one per 0.1 s. FOLD takes its marks in order;
 -- TOSS takes the nearest beat not hit yet, so mashing spends beats at a poor score.
 if now-(pd.SkillLastTap or 0)<.1 then return false,"Too fast" end
 pd.SkillLastTap=now
 local index
 if kind=="FOLD" then index=(pd.SkillHitCount or 0)+1
 else
  local best=math.huge
  for i,t in pd.SkillTargets do if not pd.SkillHits[i] and math.abs(phase-t)<best then best=math.abs(phase-t);index=i end end
 end
 if not index or not pd.SkillTargets[index] then return false,"No cooking action available" end
 pd.SkillHits[index]=math.min(MISSED,math.abs(phase-pd.SkillTargets[index])*leniency(pd,kind))
 pd.SkillHitCount=(pd.SkillHitCount or 0)+1
 if pd.SkillHitCount>=#pd.SkillTargets then local ok,message=finishMulti(player,pd);E.Service.Sync(shop);return ok,message end
 local beatQuality=grade(pd.SkillHits[index])
 RS.MidnightFeedback:FireClient(player,"SkillBeat",{Quality=beatQuality,Index=index,Count=pd.SkillHitCount,Total=#pd.SkillTargets})
 E.Service.Sync(shop)
 return true,beatQuality.." "..pd.SkillHitCount.."/"..#pd.SkillTargets
end
function E.Reward(shop,actor,quality,base,score)
 local d=shop.Owner and Profiles.Get(shop.Owner);if not d then return base end
 local featured=E.Foods(shop)[d.Shop.FeatureSlot or 0]==shop.Order
 local rank=E.Tier(d)
 local timingMultiplier=(quality=="Normal" or quality==nil) and 1 or nil
 if not timingMultiplier then timingMultiplier=.75+.5*math.clamp((score or (quality=="Perfect" and 100 or quality=="Good" and 70 or 0))/100,0,1) end
 local popularity=E.Popularity(d)
 local oldStars=E.Stars(d)
 local activePlan=plan(d)
 local foodValue=math.floor(base*(1+.03*(rank-1))*timingMultiplier*(featured and 1.15 or 1)*(1+popularity/1000)*(1+.02*oldStars)*activePlan.Value)
 local amount=math.floor(foodValue*(shop.CustomerBonus or 1))
 shop.LastSale={FoodValue=foodValue,Bonus=amount-foodValue,Total=amount,Kind=shop.CustomerKind or "Guest",Quality=quality or "Normal",Score=score or 0,Combo=shop.Combo}
 local oldTier=E.Tier(d)
 local review=shop.CustomerKind=="Reviewer"
 Profiles.Mutate(shop.Owner,function(data)
  local c=career(data);c.Served+=1
  if quality=="Perfect" then c.Perfect+=1 end
  if shop.CustomerKind=="Regular" then data.Shop.RileyServed=(data.Shop.RileyServed or 0)+1 end
  local newTier=E.Tier(data)
  if newTier>oldTier then data.Shop.Bank+=newTier*100;data.Coins+=newTier*25 end
  if E.Stars(data)>oldStars then data.Shop.Bank+=150;data.Coins+=40 end
  return true
 end)
 local nowStars=E.Stars(Profiles.Get(shop.Owner))
 if nowStars>oldStars then
  notice(shop,"Legend Star ★"..nowStars.."! Meals now earn +"..(nowStars*2).."% • +$150 Cash")
  for p in pairs(shop.Members) do RS.MidnightFeedback:FireClient(p,"LevelUp") end
 end
 if shop.CustomerKind=="Regular" then shop.LastSale.FriendLevel=E.RegularLevel(Profiles.Get(shop.Owner)) end
 if actor then E.Goal(shop,"Manual",actor);E.Tutorial(actor,"Serve") end
 if quality=="Perfect" then E.Goal(shop,"Perfect",actor) end
 local nowTier=E.Tier(Profiles.Get(shop.Owner))
 if nowTier>oldTier then notice(shop,"Restaurant promoted: "..E.Tiers[nowTier].Name.."! New seating and equipment unlocked.") end
 if review then E.Review(shop,quality or "Normal",score,false) end
 if shop.CustomerKind=="Party" then shop.PartyServed=(shop.PartyServed or 0)+1;if shop.PartyIndex==shop.PartySize then notice(shop,"Dinner party complete! "..shop.PartyServed.."/"..shop.PartySize.." guests served.") end end
 return amount
end
function E.SaleNotice(shop)
 if not shop.LastSale then return end
 for p in pairs(shop.Members) do RS.MidnightFeedback:FireClient(p,"SaleBreakdown",shop.LastSale) end
end
function E.Missed(shop)
 if shop.CustomerKind=="Reviewer" then E.Review(shop,"Poor",0,true) end
 if shop.CustomerKind~="Party" then shop.PartyRemaining=0
 else notice(shop,"A party guest left. The remaining guests are still waiting.") end
end
function E.Visuals(shop)
 local d=shop.Owner and Profiles.Get(shop.Owner);local old=shop.Model:FindFirstChild("CareerDisplay")
 if not d then if old then old:Destroy() end;return end
 local level,tier=E.Tier(d)
 local style=shop.Model:FindFirstChild("ShopStyle")
 local board=style and style:FindFirstChild("ThemedFoodMenu")
 if board and board:FindFirstChild("FoodMenu") then
  for i,id in E.Foods(shop) do
   local card=board.FoodMenu:FindFirstChild(id);local label=card and card:FindFirstChild("BaseDish")
   if label then label.Text="$"..Recipes.Price(id).."  •  "..(d.Shop.FeatureSlot==i and "HOUSE SPECIAL +15%" or "MADE TO ORDER") end
  end
 end
 local diningLevel=d.Shop.Upgrades.Space or 0
 if old and old:GetAttribute("Tier")==level and old:GetAttribute("DiningLevel")==diningLevel then return end
 if old then old:Destroy() end
 local folder=Instance.new("Folder");folder.Name="CareerDisplay";folder:SetAttribute("Tier",level);folder:SetAttribute("DiningLevel",diningLevel);folder.Parent=shop.Model
 local origin=shop.Model.ShopFloor.Position+Vector3.new(0,.5,0)
 local function part(name,size,offset,color)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=origin+offset;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.TopSurface=Enum.SurfaceType.Smooth;p.Parent=folder;return p
 end
 -- Keep the rank plaque on the left wall area, clear of the themed food menu.
 local plaque=part("ReputationPlaque",Vector3.new(5,1,.12),Vector3.new(-11.5,8.8,9.35),Color3.fromRGB(30,47,51))
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(500,100);gui.LightInfluence=0;gui.Parent=plaque
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.Font=Enum.Font.GothamBold;text.TextScaled=true;text.TextColor3=Color3.fromRGB(255,200,100);text.Text="★ "..tier.Name;text.Parent=gui
 -- Seating is purchased through upgrades, never granted by career rank.
 if level>=3 then
  for _,name in Recipes.Stations do
   local station=shop.Model:FindFirstChild(name)
   if station then
    local panel=part("EquipmentTrim",Vector3.new(station.Size.X-.2,.15,.12),Vector3.zero,Color3.fromRGB(255,197,91))
    panel.CFrame=station.CFrame*CFrame.new(0,.9,-station.Size.Z/2-.07)
   end
  end
 end
end
function E.Sync(shop,state,player,pd)
 if shop.Phase=="Playing" then E.Tutorial(player,"Open") end
 local d=shop.Owner and Profiles.Get(shop.Owner);local personal=Profiles.Get(player)
 local level,tier,nextTier=1,E.Tiers[1],E.Tiers[2];if d then level,tier,nextTier=E.Tier(d) end
 local c=d and career(d) or {Served=0,Perfect=0,Reviews=0,ReviewTotal=0}
 local ping=E.Pings[shop];if ping and ping.Expires<workspace:GetServerTimeNow() then E.Pings[shop]=nil;ping=nil end
 local g=shop.ShiftGoals or {}
 local stars=d and E.Stars(d) or 0
 local nextAt=nextTier and nextTier.Need or (d and E.NextStarAt(d)) or c.Served
 local attrs={RestaurantTier=level,RestaurantRank=tier.Name..(stars>0 and (" ★"..stars) or ""),LegendStars=stars,CareerServed=c.Served,CareerPerfect=c.Perfect,NextRankAt=nextAt,
 ReviewScore=c.Reviews>0 and c.ReviewTotal/c.Reviews or 0,CustomerKind=shop.CustomerKind or "Guest",CustomerTitle=shop.CustomerTitle or "",CustomerBonusPct=math.floor(((shop.CustomerBonus or 1)-1)*100+.5),PartyIndex=shop.CustomerKind=="Party" and (shop.PartyIndex or 0) or 0,PartySize=shop.CustomerKind=="Party" and (shop.PartySize or 0) or 0,Popularity=d and E.Popularity(d) or 0,RushUntil=shop.RushUntil or 0,RushSeconds=math.max(0,math.ceil((shop.RushUntil or 0)-workspace:GetServerTimeNow())),RegularLevel=shop.CustomerRegularLevel or 0,
 SkillTarget=pd.SkillTarget or .65,SkillHit=pd.SkillHit==true,SkillKind=pd.SkillKind or "TAP",SkillPractice=pd.SkillPractice==true,SkillHoldStart=pd.SkillHoldStart or 0,
 SkillTargets=(function() local out={};for i,t in pd.SkillTargets or {} do out[i]=string.format("%.4f",t) end;return table.concat(out,",") end)(),
 SkillHitMask=(function() local out={};for i=1,#(pd.SkillTargets or {}) do out[i]=pd.SkillHits and pd.SkillHits[i] and "1" or "0" end;return table.concat(out) end)(),CookQuality=pd.CookQuality or "",HeldQuality=pd.HeldQuality or "Normal",CookScore=pd.CookScore or 0,HeldScore=pd.HeldScore or 0,
 TutorialStep=personal and (personal.TutorialStep or 1) or 1,RefillTaught=personal and personal.RefillTaught==true or false,RestockTaught=personal and personal.RestockTaught==true or false,TeamPing=ping and ping.Message or "",PingStation=ping and ping.Station or "",
 GoalManual=g.Manual or 0,GoalPerfect=g.Perfect or 0,GoalRefills=g.Refills or 0,FeatureSlot=d and d.Shop.FeatureSlot or 0,KitchenPlan=plan(d).Id,KitchenPlanName=plan(d).Name,UpgradeAffordable=upgradeAffordable(d)}
 for k,v in attrs do state:SetAttribute(k,v) end
end
function E.Snapshot(player)
 local pd=E.Service.PlayerData[player];local shop=pd and E.Service.Shops[pd.ShopId];local d=shop and shop.Owner and Profiles.Get(shop.Owner);local own=Profiles.Get(player)
 local level,tier,nextTier=1,E.Tiers[1],E.Tiers[2];if d then level,tier,nextTier=E.Tier(d) end
 local c=d and career(d) or {Served=0,Perfect=0,Reviews=0,ReviewTotal=0}
 return {Level=level,Rank=tier.Name,Next=nextTier and nextTier.Need or c.Served,Served=c.Served,Perfect=c.Perfect,Reviews=c.Reviews,Rating=c.Reviews>0 and c.ReviewTotal/c.Reviews or 0,
 Goals=shop and shop.ShiftGoals or {},Popularity=d and E.Popularity(d) or 0,LastReview=d and d.Shop.LastFoodReview or nil,RegularServed=d and (d.Shop.RileyServed or 0) or 0,RegularLevel=d and E.RegularLevel(d) or 1,TutorialStep=own and (own.TutorialStep or 1) or 1,FeatureSlot=d and d.Shop.FeatureSlot or 0,
 Menu=table.clone(Recipes.Theme(d and d.Equipped.Theme or "")),SignatureEnabled=d and d.Shop.SignatureEnabled==true or false,Foods=shop and E.Foods(shop) or Recipes.Theme(""),
 Stars=d and E.Stars(d) or 0,NextStar=d and E.NextStarAt(d) or 0,MaxStars=E.MaxStars,KitchenPlan=plan(d).Id,Plans=E.Plans,Passport=E.Passport(own)}
end
function E.Command(player,action,id)
 local pd=E.Service.PlayerData[player];local shop=pd and E.Service.Shops[pd.ShopId]
 if action=="TutorialSkip" or action=="TutorialReplay" then
  return Profiles.Mutate(player,function(d) d.TutorialStep=action=="TutorialSkip" and 6 or 1;return true,action=="TutorialSkip" and "Training skipped. Replay anytime in Journey." or "Training restarted. Follow the guide." end)
 end
 if not shop or not shop.Members[player] then return false,"Join a kitchen first" end
 if action=="CookSkill" then return E.Skill(player,id) end
 if action=="KitchenPlan" then
  if shop.Owner~=player then return false,"Owner only" end
  if shop.Phase=="Playing" or shop.Phase=="Closed" then return false,"Choose a kitchen plan between shifts" end
  local selected;for _,entry in E.Plans do if entry.Id==id then selected=entry;break end end
  if not selected then return false,"Unknown kitchen plan" end
  return Profiles.Mutate(player,function(d) d.Shop.KitchenPlan=selected.Id;return true,selected.Name.." plan selected for the next shift" end)
 end
 if action=="SignatureMenu" then
  if shop.Owner~=player then return false,"Owner only" end
  if E.Tier(Profiles.Get(player))<3 then return false,"Reach City Hotspot to unlock Signature Chicken Rice" end
  return Profiles.Mutate(player,function(d) d.Shop.SignatureEnabled=not d.Shop.SignatureEnabled;return true,d.Shop.SignatureEnabled and "Signature Chicken Rice added to your menu" or "Original theme menu restored" end)
 end
 if action=="FeatureDish" then
  if shop.Owner~=player then return false,"Owner only" end
  if E.Tier(Profiles.Get(player))<2 then return false,"Reach Neighborhood Favorite first" end
  local slot=tonumber(id);if not slot or slot%1~=0 or slot<0 or slot>6 then return false,"Unknown menu slot" end
  return Profiles.Mutate(player,function(d) d.Shop.FeatureSlot=slot;return true,slot==0 and "House special removed" or "House special updated. +15% value for this dish." end)
 end
 if action=="CrewPing" then
  local options={Stock={"Need ingredients!","StockStation1"},Ready={"Meal ready — pick up and serve!",""},Help={"Help at the counter!","Serve"}}
  local option=options[id];if not option then return false,"Choose Stock, Ready or Help" end
  if os.clock()-(E.PingAt[player] or -10)<4 then return false,"Wait before sending another signal" end
  E.PingAt[player]=os.clock()
  local station=option[2]
  if id=="Stock" then station="StockStation"..(Recipes.CookingSlot(shop.Order) or 1)
  elseif id=="Ready" then if shop.Prepared=="" and pd.Held=="" then return false,"No meal ready to signal" end;station=Recipes.Station(shop.Prepared~="" and shop.Prepared or pd.Held) or "Serve" end
  E.Pings[shop]={Message=player.DisplayName..": "..option[1],Station=station,Expires=workspace:GetServerTimeNow()+6}
  for member in pairs(shop.Members) do RS.MidnightFeedback:FireClient(member,"CrewSignal") end
  E.Service.Sync(shop);return true,"Signal sent to your kitchen crew"
 end
 if action=="PassMeal" then
  local target=game.Players:GetPlayerByUserId(tonumber(id) or 0);local other=target and E.Service.PlayerData[target]
  local a=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local b=target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
  if not target or target==player or not shop.Members[target] or not other or other.ShopId~=pd.ShopId or not a or not b or (a.Position-b.Position).Magnitude>7 then return false,"Stand beside a crew member (within 7 studs)" end
  if pd.Held=="" or pd.Cooking~="" or other.Held~="" or other.Cooking~="" then return false,"Hold a meal; your teammate needs empty hands" end
  local inventory=require(script.Parent.Inventory)
  if inventory.Bag(target,shop) or inventory.Bag(player,shop) then return false,"Put away ingredient crates first" end
  other.Held=pd.Held;other.HeldQuality=pd.HeldQuality;other.HeldScore=pd.HeldScore;pd.Held="";pd.HeldQuality=nil;pd.HeldScore=nil
  E.Service.Sync(shop);game.ReplicatedStorage.MidnightNetwork.Notice:FireClient(target,"Dish received from "..player.DisplayName);return true,"Dish passed to "..target.DisplayName
 end
 return false,"Unknown gameplay action"
end
function E.Start(service)
 E.Service=service
 game.Players.PlayerRemoving:Connect(function(p) E.PingAt[p]=nil end)
end
return E

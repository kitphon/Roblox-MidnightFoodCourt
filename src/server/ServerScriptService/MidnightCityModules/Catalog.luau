
local Catalog={}
Catalog.Items={
 {Id="theme_teal",Name="Midnight Teal",Kind="Theme",Price=180,Color={28,100,105},Description="Teal walls and mint counter trim"},
 {Id="theme_sakura",Name="Sakura Diner",Kind="Theme",Price=300,Color={145,73,102},Description="Rose walls and warm pink lighting"},
 {Id="theme_gold",Name="Golden Hour",Kind="Theme",Price=450,Color={121,88,37},Description="Brass accents and warm lighting"},
 -- Player wearables: AI-generated textured meshes (Studio generate_mesh). Mesh={MeshId,TextureId,native size,
 -- scale,offset from head/torso centre in head units (1.2-stud R15 head),turn in degrees,optional glow colour}.
 {Id="hat_cap",Name="Night Shift Cap",Kind="Hat",CoversHair=true,Price=150,Mesh={Id=103736364708366,Texture=83689822114153,Size={.94,.8,1.39},Scale=1.22,Offset={0,.74,-.18},Turn=50},Description="Navy cap with a glowing mint brim and noodle patch"},
 {Id="hat_beanie",Name="Cozy Beanie",Kind="Hat",CoversHair=true,Price=200,Mesh={Id=87088641413313,Texture=135819706166574,Size={1.165,1.3,1.143},Scale=1.16,Offset={0,.86,0}},Description="Knitted coral beanie with a fluffy pom-pom"},
 {Id="hat_chef",Name="Tall Chef Hat",Kind="Hat",CoversHair=true,Price=300,Mesh={Id=114014698154281,Texture=139938108090807,Size={1.479,1.415,1.5},Scale=.95,Offset={0,.9,0}},Description="Puffy chef toque with a gold band"},
 {Id="hat_cat",Name="Cat Ear Headband",Kind="Hat",Price=400,Mesh={Id=138379715516135,Texture=109055805860834,Size={.961,.9,.209},Scale=1.35,Offset={0,.68,0}},Description="Fluffy cat ears with a little bell"},
 {Id="hat_noodle",Name="Ramen Bowl Hat",Kind="Hat",CoversHair=true,Price=600,Mesh={Id=100326716891907,Texture=82437559270039,Size={1.417,1.3,1.406},Scale=1,Offset={0,.9,0}},Description="A steaming ramen bowl with chopsticks. Pure food court style"},
 {Id="hat_crown",Name="Gold Crown",Kind="Hat",Price=900,Mesh={Id=105091279143874,Texture=86784071583599,Size={1.38,.654,1.4},Scale=.88,Offset={0,.7,0}},Description="Jewelled crown for the boss of the food court"},
 {Id="glasses_round",Name="Round Glasses",Kind="Glasses",Price=150,Mesh={Id=117048148201172,Texture=72164328529537,Size={1.072,.45,.926},Scale=1.05,Offset={0,.1,-.2}},Description="Tortoiseshell frames with a gold bridge"},
 {Id="glasses_neon",Name="Star Shades",Kind="Glasses",Price=450,Mesh={Id=98213280068481,Texture=89074452199626,Size={1.124,.55,.938},Scale=1.05,Offset={0,.13,-.18}},Description="Pink star party shades with neon rims"},
 {Id="back_pack",Name="Delivery Backpack",Kind="Back",Price=350,Mesh={Id=107117013366607,Texture=127552464469090,Size={1.397,1.209,1},Scale=1.1,Offset={0,.15,1.05},Turn=180},Description="Insulated courier box with a noodle logo"},
 {Id="back_boba",Name="Boba Tea Backpack",Kind="Back",Price=500,Mesh={Id=71656651208058,Texture=140458516844229,Size={1.3,1.432,.98},Scale=1.05,Offset={0,.2,1},Turn=180},Description="A bubble tea cup you can wear, pearls and all"},
 {Id="back_wings",Name="Neon Wings",Kind="Back",Price=1200,Mesh={Id=104850394176046,Texture=97792859444981,Size={2.989,2.4,.158},Scale=1.35,Offset={0,.45,.62},Turn=180,Glow={185,171,255}},Description="Glowing butterfly wings that light up the night"},
 {Id="uniform_chef",Name="Chef Whites",Kind="Uniform",Price=160,Color={240,236,223},Description="Chef coat, apron and tall hat"},
 {Id="uniform_night",Name="Night Crew",Kind="Uniform",Price=220,Color={46,64,88},Description="Navy apron and crew cap"},
 {Id="effect_mint",Name="Mint Spark",Kind="Effect",Price=240,Color={91,234,188},Description="A small mint glow trail"},
 {Id="effect_gold",Name="Golden Spark",Kind="Effect",Price=320,Color={255,200,87},Description="Golden sparkles while walking"},
 {Id="emote_wave",Name="Friendly Wave",Kind="Emote",Price=80,Description="Wave to your guests"},
 {Id="emote_dance",Name="Shift Dance",Kind="Emote",Price=180,Description="Celebrate a successful shift"}
}
Catalog.Upgrades={
 {Id="Kitchen",Name="Kitchen",Price=250,Max=3,Description="Cook faster at each level"},
 {Id="Service",Name="Service",Price=200,Max=3,Description="More patient customers"},
 {Id="Decor",Name="Decor",Price=220,Max=3,Description="Higher earnings per order"},
 {Id="Space",Name="Dining Area",Price=300,Max=3,Description="Expand the shop with more seating and a larger covered floor"},
 {Id="Stock",Name="Stock Storage",Price=240,Max=3,Description="Hold +3 refills for every dish and get +2 refills in every mall crate per level"}
}
Catalog.Workers={
 {Id="Chef",Name="NPC Chef",Price=300,Description="Cooks the correct dish every 9 seconds"},
 {Id="Waiter",Name="NPC Waiter",Price=250,Description="Serves prepared dishes every 6 seconds"},
 {Id="Technician",Name="NPC Technician",Price=350,Description="Clears disturbances after 8 seconds"},
 {Id="Stocker",Name="NPC Stocker",Price=400,Description="Moves up to 3 kits from the backroom to the lowest station every 8 seconds"}
}
Catalog.Products={
 {Id="gems_100",Name="100 Gems",Gems=100,ProductId=0},
 {Id="gems_300",Name="300 Gems",Gems=300,ProductId=0},
 {Id="gems_700",Name="700 Gems",Gems=700,ProductId=0}
}
local MonetizationConfig=require(game.ReplicatedStorage.MidnightStyle.MonetizationConfig)
for _,product in Catalog.Products do product.ProductId=MonetizationConfig.Products[product.Id] or 0 end
Catalog.Premium={
 {Id="premium_neon",Name="Neon District",Kind="Theme",Gems=100,Color={64,38,118},Description="Violet theme with electric blue lamps"},
 {Id="premium_chef",Name="Executive Chef",Kind="Uniform",Gems=80,Color={42,39,35},Description="Black and gold chef uniform"}
}
Catalog.Defaults={StarterCoins=500,StarterBank=100,ShiftSeconds=300,CookSeconds=3,OrderSeconds=40,ServeReward=35,EventInterval=60,EventIntervalMinimum=30,EventIntervalLevelStep=6,EventLevelOneBonus=15,EventFirstDelay=30,EventSeconds=20,EventScareMax=5,FriendLeaderboardLimit=20,WorkerChefSeconds=9,WorkerWaiterSeconds=6,WorkerTechSeconds=8,WorkerStockerSeconds=8,CityEventSeconds=90,CityNightHour=23,CustomerRevisitSeconds=240}
local snapshot
local cached={}
local watched={}
function Catalog.Get(key,fallback)
 local value
 if snapshot then
  local known=cached[key]
  if known==nil then
   local configKey="Midnight_"..key
   value=snapshot:GetValue(configKey)
   if value==nil then cached[key]=false else cached[key]=value end
   -- Missing optional keys use their fallback for this server. Subscribing a
   -- missing key makes Studio warn again on every snapshot refresh.
   if value~=nil and not watched[key] then
    watched[key]=snapshot:GetValueChangedSignal(configKey):Connect(function(updated)
     if updated==nil then cached[key]=false else cached[key]=updated end
    end)
   end
  elseif known~=false then value=known end
 end
 if typeof(value)=="number" and value==value then return math.clamp(value,0,1000000) end
 return fallback or Catalog.Defaults[key]
end
function Catalog.Start()
 if game.GameId==0 then return end
 task.spawn(function()
  local ok,s=pcall(function() return game:GetService("ConfigService"):GetConfigAsync() end)
  if ok then
   snapshot=s;cached={};watched={}
   -- Refreshing can fire frequently in Studio. Keep the per-key cache and let
   -- GetValueChangedSignal update only values that actually changed; clearing
   -- every cached miss here caused missing optional keys to warn every tick.
   s.UpdateAvailable:Connect(function() pcall(function() s:Refresh() end) end)
  end
 end)
end
function Catalog.Find(id)
 for _,list in ipairs({Catalog.Items,Catalog.Premium,Catalog.Upgrades,Catalog.Workers,Catalog.Products}) do
  for _,item in ipairs(list) do if item.Id==id then return item end end
 end
end
function Catalog.Cost(item,level)
 local base=Catalog.Get("Price_"..item.Id,item.Price or item.Gems or 0)
 return math.floor(base*(level or 1))
end
return Catalog

local Catalog={}
Catalog.Items={
 {Id="retro_diner",Name="Retro Diner",Kind="Theme",Gems=145,Color={108,39,48},Accent={250,218,164},Description="Cherry-red trim, checker tiles and a classic diner menu."},
 {Id="ocean_breeze",Name="Ocean Breeze",Kind="Theme",Gems=145,Color={25,79,99},Accent={103,224,233},Description="Ocean colors, portholes and a seaside menu."},
 {Id="bamboo_garden",Name="Bamboo Garden",Kind="Theme",Gems=135,Color={40,73,47},Accent={191,218,133},Description="Bamboo accents, leafy details and a garden menu."},
 {Id="space_bistro",Name="Space Bistro",Kind="Theme",Gems=165,Color={27,27,64},Accent={181,158,255},Description="Planet decorations, star lights and a cosmic menu."},

 {Id="japan_night",Name="Japanese Night",Kind="Theme",Gems=140,Color={72,48,54},Accent={255,164,101},Description="Wood trim, paper lanterns and a ramen sign."},
 {Id="neon_bangkok",Name="Neon Bangkok",Kind="Theme",Gems=160,Color={39,31,74},Accent={91,240,220},Description="Electric signs, bright strips and a city-night counter."},
 {Id="cozy_cafe",Name="Cozy Cafe",Kind="Theme",Gems=120,Color={97,77,61},Accent={244,211,155},Description="Warm wood, pendant lights and cafe shelves."},
 {Id="halloween",Name="Haunted Kitchen",Kind="Theme",Gems=150,Color={49,36,63},Accent={255,151,55},Description="Pumpkins and purple lights. Available all year.",Season="Halloween"},
 {Id="christmas",Name="Winter Cafe",Kind="Theme",Gems=150,Color={36,72,58},Accent={242,91,95},Description="Festive lights and a Christmas tree.",Season="Christmas"},
 {Id="songkran",Name="Songkran Splash",Kind="Theme",Gems=150,Color={33,102,123},Accent={244,207,72},Description="Colorful flags and a water-festival display.",Season="Songkran"},
 {Id="staff_sushi",Name="Sushi Team",Kind="StaffStyle",Gems=65,Color={36,50,73},Accent={239,235,217},Description="Indigo uniforms, headbands and matching aprons."},
 {Id="staff_barista",Name="Cafe Team",Kind="StaffStyle",Gems=65,Color={113,77,53},Accent={233,211,173},Description="Warm cafe aprons for all three employee roles."},
 {Id="staff_cyber",Name="Cyber Team",Kind="StaffStyle",Gems=85,Color={35,34,62},Accent={89,237,226},Description="Dark uniforms with luminous mint details."},
 {Id="serve_stars",Name="Star Service",Kind="ShopEffect",Gems=45,Color={255,211,100},Description="Stars and a bright chime on successful service."},
 {Id="serve_hearts",Name="Heart Service",Kind="ShopEffect",Gems=45,Color={255,125,156},Description="Floating hearts when an order is served."},
 {Id="serve_gold",Name="Golden Service",Kind="ShopEffect",Gems=65,Color={255,193,69},Description="Golden sparkles and a signature bell sound."},
 {Id="decor_aquarium",Name="Aquarium",Kind="Decoration",Gems=70,Slot="Patio",Color={70,178,209},Description="A lit fish tank beside your shop."},
 {Id="decor_plant",Name="Plant Corner",Kind="Decoration",Coins=350,Slot="Entrance",Color={102,170,103},Description="Standard decor · Buy with Coins. Potted plants beside the entrance."},
 {Id="front_mint",Name="Noodle Bowl Mascot",Kind="Decoration",Coins=600,Slot="Front",Color={87,178,153},Description="Standard storefront · A cheerful noodle bowl mascot. Buy once with Coins, place anytime."},
 {Id="front_sunset",Name="Fried Rice Mascot",Kind="Decoration",Coins=600,Slot="Front",Color={210,109,70},Description="Standard storefront · A sunny fried-rice mascot with an egg. Buy once with Coins, place anytime."},
 {Id="front_sakura",Name="Sakura Dumpling Mascot",Kind="Decoration",Gems=75,Slot="Front",Color={236,142,184},Description="Special storefront · A smiling dumpling with blossom lights. Gems only."},
 {Id="front_cosmic",Name="Cosmic Thai Tea Mascot",Kind="Decoration",Gems=85,Slot="Front",Color={149,132,227},Description="Special storefront · A glowing Thai tea mascot with an orbital ring. Gems only."},
 {Id="decor_neon",Name="Open Late Sign",Kind="Decoration",Gems=40,Slot="Wall",Color={105,234,201},Description="A neon wall sign with your shop name."},
 {Id="decor_speaker",Name="Music Corner",Kind="Decoration",Gems=45,Slot="Patio",Color={146,113,194},Description="Decorative speakers and a record player."},
 {Id="team_sakura",Name="Sakura Crew",Kind="TeamStyle",Gems=75,Color={172,97,125},Accent={255,218,227},Description="Matching player aprons and crew badges."},
 {Id="team_midnight",Name="Midnight Crew",Kind="TeamStyle",Gems=75,Color={39,72,98},Accent={110,233,208},Description="Navy player aprons with mint crew badges."}
}
-- Fill in PassId after creating passes in the published experience. Live prices come from the Game Pass on the
-- Creator Dashboard; SuggestedRobux is the target price, set at least ~20% below buying the same items with the
-- best Gems bundle (700 Gems for 249 Robux). Every item in a pack is a Gems item, and StyleService refunds the
-- Gems of items a buyer already owns.
Catalog.Packs={
 {Id="retro_collection",Name="Retro Diner Pack",PassId=0,SuggestedRobux=89,Items={"retro_diner","staff_barista","serve_gold","decor_speaker"},Description="Retro Diner + Cafe Team + Golden Service + Music Corner."},
 {Id="ocean_collection",Name="Ocean Breeze Pack",PassId=0,SuggestedRobux=89,Items={"ocean_breeze","staff_sushi","serve_hearts","decor_aquarium"},Description="Ocean Breeze + Sushi Team + Heart Service + Aquarium."},
 {Id="garden_collection",Name="Bamboo Garden Pack",PassId=0,SuggestedRobux=89,Items={"bamboo_garden","staff_barista","serve_stars","front_sakura"},Description="Bamboo Garden + Cafe Team + Star Service + Sakura Dumpling Mascot."},
 {Id="space_collection",Name="Space Bistro Pack",PassId=0,SuggestedRobux=89,Items={"space_bistro","staff_cyber","serve_stars","decor_neon"},Description="Space Bistro + Cyber Team + Star Service + neon sign."},

 {Id="starter_style",Name="Starter Style Pack",PassId=0,SuggestedRobux=49,Items={"cozy_cafe","staff_barista","decor_neon"},Description="Cozy Cafe + Cafe Team + Open Late sign."},
 {Id="signature_japan",Name="Japanese Night Pack",PassId=0,SuggestedRobux=79,Items={"japan_night","staff_sushi","serve_stars","decor_neon"},Description="Japanese Night + Sushi Team + Star Service + neon sign."},
 {Id="signature_neon",Name="Neon Bangkok Pack",PassId=0,SuggestedRobux=99,Items={"neon_bangkok","staff_cyber","serve_gold","decor_speaker"},Description="Neon Bangkok + Cyber Team + Golden Service + Music Corner."},
 {Id="outfit_collection",Name="Staff Outfit Collection",PassId=0,SuggestedRobux=59,Items={"staff_sushi","staff_barista","staff_cyber"},Description="All three employee outfit sets."},
 {Id="crew_collection",Name="Crew Collection",PassId=0,SuggestedRobux=49,Items={"team_sakura","team_midnight","serve_hearts"},Description="Two player crew sets + Heart Service."},
 {Id="festival_collection",Name="Festival Collection",PassId=0,SuggestedRobux=129,Items={"halloween","christmas","songkran","serve_stars"},Description="Three festival themes + Star Service. No expiry."}
}
local Config=require(script.Parent.MonetizationConfig)
for _,pack in Catalog.Packs do pack.PassId=Config.Passes[pack.Id] or 0 end
Catalog.MenuStyles={
 default={Title="MIDNIGHT MENU",Background={17,31,38},Text={235,239,230},Accent={111,231,193},Font="GothamBold",Radius=12,Labels={"Noodles","Fried Rice","Thai Tea"}},
 japan_night={Title="MIDNIGHT RAMEN",Background={47,29,31},Text={255,236,196},Accent={255,164,101},Font="Antique",Radius=3,Labels={"Tokyo Noodles","House Fried Rice","Tokyo Thai Tea"}},
 neon_bangkok={Title="NEON BITES",Background={20,18,43},Text={212,255,249},Accent={91,240,220},Font="SciFi",Radius=6,Labels={"Neon Noodles","Bangkok Rice","Neon Thai Tea"}},
 cozy_cafe={Title="COZY CAFE MENU",Background={69,50,41},Text={255,242,213},Accent={244,211,155},Font="GothamMedium",Radius=16,Labels={"Cafe Noodles","Comfort Rice","Cafe Thai Tea"}},
 halloween={Title="BOO BITES",Background={40,27,49},Text={255,237,204},Accent={255,158,64},Font="Cartoon",Radius=14,Labels={"Midnight Noodles","Pumpkin-Night Rice","Haunted Thai Tea"}},
 christmas={Title="WINTER FAVORITES",Background={29,57,45},Text={255,245,220},Accent={246,146,147},Font="GothamBold",Radius=12,Labels={"Winter Noodles","Holiday Fried Rice","Festive Thai Tea"}},
 songkran={Title="SPLASH MENU",Background={20,68,83},Text={255,249,218},Accent={244,207,72},Font="Cartoon",Radius=18,Labels={"Splash Noodles","Festival Rice","Golden Thai Tea"}},
 retro_diner={Title="CLASSIC DINER MENU",Background={242,226,198},Text={84,35,42},Accent={174,47,64},Font="Cartoon",Radius=6,Labels={"Diner Noodles","Classic Fried Rice","Diner Thai Tea"}},
 ocean_breeze={Title="SEASIDE FAVORITES",Background={15,63,82},Text={229,252,250},Accent={104,224,234},Font="GothamBold",Radius=18,Labels={"Coastal Noodles","Island Fried Rice","Sunset Thai Tea"}},
 bamboo_garden={Title="GARDEN KITCHEN",Background={32,62,42},Text={238,244,212},Accent={187,219,123},Font="Antique",Radius=4,Labels={"Garden Noodles","Wok Fried Rice","Amber Thai Tea"}},
 space_bistro={Title="COSMIC MENU",Background={18,23,53},Text={231,232,255},Accent={185,171,255},Font="SciFi",Radius=5,Labels={"Cosmic Noodles","Orbit Fried Rice","Starlight Tea"}}
}
-- Real-world shop finishes per theme (StyleRenderer ShopFinish): exterior cladding, wall wainscot, kitchen tile,
-- FloorPattern (StyleRenderer floorPattern: Tatami, Stone, Deck, Rug, Plaid, GridGlow, NeonTile, AquaTile, OldBoards),
-- floor, counter front/stone, metal trim, LED glow, awning stripes, sign frame and pendant light colour.
-- Unlisted fields fall back to `default`; legacy Coins/premium themes have their own palettes here too.
Catalog.Finishes={
 default={Facade="Slate",FacadeColor={56,62,66},Wainscot="WoodPlanks",WainscotColor={104,74,52},Tile={226,229,224},Floor="CeramicTiles",FloorColor={118,122,124},
  Front="WoodPlanks",FrontColor={118,82,55},Stone={228,226,220},StoneMaterial="Marble",Trim={36,38,42},Glow={111,231,193},Awning={{32,62,68},{238,232,216}},Sign={255,92,170},Light={255,214,160},Soffit={132,96,66}},
 theme_teal={FacadeColor={42,74,78},WainscotColor={92,70,52},Tile={208,232,226},FloorColor={98,114,114},FrontColor={28,100,105},Front="SmoothPlastic",Glow={112,232,197},Awning={{28,100,105},{236,244,238}},Sign={112,232,197}},
 theme_sakura={Facade="Plaster",FacadeColor={232,212,212},WainscotColor={170,122,112},Tile={246,224,230},Floor="WoodPlanks",FloorColor={176,134,104},FrontColor={145,73,102},Front="SmoothPlastic",Trim={196,160,140},Glow={255,170,200},Awning={{145,73,102},{250,236,238}},Sign={255,150,190},Light={255,206,196},Soffit={224,196,180}},
 theme_gold={Facade="Limestone",FacadeColor={196,178,142},Wainscot="Wood",WainscotColor={92,62,34},Tile={40,38,34},Floor="Marble",FloorColor={214,204,186},FrontColor={92,62,34},Stone={34,32,30},StoneMaterial="Granite",Trim={204,162,78},Glow={255,200,110},Awning={{121,88,37},{238,224,192}},Sign={255,200,110},Light={255,206,140}},
 premium_neon={Facade="Concrete",FacadeColor={50,42,72},Wainscot="Metal",WainscotColor={42,32,72},Tile={32,28,52},Floor="Concrete",FloorColor={62,58,78},Front="Metal",FrontColor={64,38,118},Stone={22,22,30},StoneMaterial="Granite",Trim={20,20,24},Glow={80,170,255},Awning={{64,38,118},{36,96,210}},Sign={80,170,255},Light={196,214,255},Soffit={40,36,58}},
 retro_diner={Facade="Brick",FacadeColor={142,60,54},Wainscot="Leather",WainscotColor={174,47,64},Tile={245,237,216},FloorColor={245,237,216},Checker={38,39,44},Front="Metal",FrontColor={206,210,214},Stone={240,238,232},Trim={214,218,222},Glow={255,82,98},Awning={{174,47,64},{245,237,216}},Sign={255,82,98},Light={255,236,206},Soffit={224,220,212}},
 ocean_breeze={FloorPattern="Deck",Facade="WoodPlanks",FacadeColor={214,224,224},WainscotColor={188,206,208},Tile={96,182,208},Floor="WoodPlanks",FloorColor={182,156,124},FrontColor={62,126,148},Stone={242,242,238},Trim={190,160,104},Glow={103,224,233},Awning={{25,79,99},{240,244,242}},Sign={103,224,233},Light={236,246,255},Soffit={226,232,230}},
 bamboo_garden={FloorPattern="Stone",Facade="Wood",FacadeColor={152,120,74},Wainscot="Wood",WainscotColor={122,96,60},Tile={202,214,176},Floor="WoodPlanks",FloorColor={124,92,60},FrontColor={176,142,86},Slats="Bamboo",Stone={58,60,56},StoneMaterial="Granite",Trim={40,46,40},Glow={191,218,133},Awning={{40,73,47},{216,222,182}},Sign={191,218,133},Light={255,226,176}},
 space_bistro={FloorPattern="GridGlow",Facade="DiamondPlate",FacadeColor={72,76,98},Wainscot="Metal",WainscotColor={60,62,92},Tile={42,44,82},Floor="DiamondPlate",FloorColor={74,76,92},Front="Metal",FrontColor={92,94,132},Stone={30,30,46},StoneMaterial="Granite",Trim={180,186,202},Glow={181,158,255},Awning={{27,27,64},{181,158,255}},Sign={181,158,255},Light={214,220,255},Soffit={46,48,70}},
 japan_night={FloorPattern="Tatami",Facade="Wood",FacadeColor={56,36,28},WainscotColor={122,84,54},Tile={226,214,192},Floor="WoodPlanks",FloorColor={100,72,50},Front="Wood",FrontColor={162,114,68},Slats="Wood",Stone={204,164,112},StoneMaterial="Wood",Trim={30,24,22},Glow={255,164,101},Awning={{34,40,60},{232,226,210}},Sign={255,164,101},Light={255,206,150},Soffit={150,108,70}},
 neon_bangkok={FloorPattern="NeonTile",Facade="Concrete",FacadeColor={60,58,72},Wainscot="Metal",WainscotColor={40,38,62},Tile={32,30,52},Floor="Concrete",FloorColor={72,72,84},Front="Metal",FrontColor={36,34,68},Stone={24,24,32},StoneMaterial="Granite",Trim={20,20,24},Glow={91,240,220},Awning={{70,40,128},{28,26,50}},Sign={232,105,255},Light={214,255,249},Soffit={34,32,46}},
 cozy_cafe={FloorPattern="Rug",Facade="Brick",FacadeColor={142,88,66},WainscotColor={120,86,60},Tile={238,232,220},Floor="WoodPlanks",FloorColor={136,98,66},FrontColor={110,76,52},Stone={222,212,196},Trim={30,30,32},Glow={244,211,155},Awning={{82,98,72},{240,228,204}},Sign={244,211,155},Light={255,210,150}},
 halloween={FloorPattern="OldBoards",Facade="Brick",FacadeColor={68,60,74},WainscotColor={66,50,62},Tile={88,74,98},Floor="Slate",FloorColor={56,52,62},Front="Wood",FrontColor={62,42,54},Stone={34,30,36},StoneMaterial="Granite",Trim={20,18,22},Glow={255,151,55},Awning={{49,36,63},{255,151,55}},Sign={170,90,255},Light={255,180,120},Soffit={52,44,58}},
 christmas={FloorPattern="Plaid",Facade="Brick",FacadeColor={134,64,58},WainscotColor={122,84,56},Tile={238,238,232},Floor="WoodPlanks",FloorColor={122,88,60},FrontColor={38,74,60},Stone={238,236,230},Trim={198,162,92},Glow={242,91,95},Awning={{176,42,48},{244,242,234}},Sign={242,91,95},Light={255,218,170}},
 songkran={FloorPattern="AquaTile",Facade="Plaster",FacadeColor={240,232,212},WainscotColor={33,102,123},Tile={62,172,202},FloorColor={222,208,172},FrontColor={33,102,123},Stone={246,242,232},Trim={214,172,62},Glow={244,207,72},Awning={{244,207,72},{33,102,123}},Sign={244,207,72},Light={255,236,190},Soffit={232,220,196}}
}
function Catalog.Finish(themeId)
 local finish=table.clone(Catalog.Finishes.default)
 for key,value in Catalog.Finishes[themeId or ""] or {} do finish[key]=value end
 return finish
end
local Recipes=require(script.Parent.RecipeCatalog)
function Catalog.Menu(themeId)
 local skin=table.clone(Catalog.MenuStyles[themeId] or Catalog.MenuStyles.default)
 skin.Labels={}
 for _,id in Recipes.Theme(themeId) do table.insert(skin.Labels,Recipes.Get(id).Name) end
 return skin
end
Catalog.Slots={"Entrance","Patio","Wall","Front"}
function Catalog.Find(id)
 for _,list in {Catalog.Items,Catalog.Packs} do for _,item in list do if item.Id==id then return item end end end
end
return Catalog

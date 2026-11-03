# Feature inventory
Developer workflow now includes two-way sync for maintained scripts and live pre-commit/pre-push guards. See SYNC.md; scene/model synchronization is not automatic.
Updated 2026-11-02. “Implemented” means present in Studio source; deployment and verification are separate. The connected TEST place was published as version 202 on 2026-11-02; fresh live validation is pending.

| Area | Implemented behavior |
|---|---|
| Core restaurant | Open/close, 300-second shift, orders, cook, carry (two-tap 🗑 discard of a held dish, no refund), serve, Cash/Style Coin tips, five-strike failure |
| Top bar & UI style | Top-center card shows TIME LEFT / CASH / LIVES in equal captioned columns plus `LEVEL n` and `N more orders to Level n+1 ›` (opens Journey). All client UI shares one indigo night palette, Builder Sans font, rounded cards and soft outlines; purchased menu themes restyle the HUD cards |
| Cooking | Randomized F timing target; the marker completes one full out-and-back sweep so the timing card can be read before the attempt ends; continuous score and Perfect/Good/Fair/Poor grades; touch controls; the server validates and scores the same bounced marker position seen by the player within a bounded latency tolerance |
| First-shift clarity | Customer patience pauses during the five-step guide and during interruptions; one-time two-step refill lesson when front stock first runs out; one-time three-step BUY SUPPLIES lesson (bus → mall counter → backroom shelf) the first time an owner's kit has no stock left; SHIFT COMPLETE shows orders left to the next level and the dish it unlocks. Training blocks unrelated ingredient crates for the active order, explicitly teaches F/tap timing, and gives Good 70/100 instead of a Poor penalty when the practice timing is missed; normal post-training scoring is unchanged |
| Themes and recipes | 11 menu themes, six fixed cooking bays in one rear-wall row; ABC available at Lv.1, D/E/F at Lv.2/3/4; one optional signature rice replaces B |
| Set meals | Main + drink, after level 2/training, customer waits for both, either delivery order, shared payout |
| Stock | All six menu positions have independent ready/backroom stock; cooking or refilling one dish never changes another dish. The left `STOCK` HUD card has two labelled columns, READY (servings at the station) and STORED (backroom refills), with large numbers and one row per unlocked dish; an empty station turns its row red. Only the next locked dish is shown, as one dim `🔒 Name • Lv.N` line. The card is 200 canvas units wide (narrower columns, same font sizes) and resizes to its rows; it grows to ~.85 effective scale on landscape touch screens (capped to stay on screen). Order and Stock sit 6 px inside the safe area minus half the device side margin (the HUD ScreenGui is full-screen with its canvas centred in the safe area), so on notched phones they are nearer the edge without touching it; Carrying stays 6 px inside the safe area and the touch KITCHEN button copies its x/width from the CarryingCard The backroom builds six compact dish-named shelves; Mall cards, prompts, refill notices, tutorials, courier and NPC Stocker use those same dish names rather than A–F routes. Stock Storage levels add +3 front capacity and +2 refills per mall crate for every dish. Existing three-pool saves migrate to v2 without losing supplies; any crew member can refill the matching station, and a wrong pick can be returned/swapped at another shelf. OPEN/CLOSED remains owner-only on the left front post |
| Shopping/travel | Mall supply counter opens its own window: buy several crates of any kits per trip (default 8), deliver all at any backroom shelf; cards list which dishes/stations each kit feeds. Destination cards open only from a BUS-stop prompt and close after walking away; MIDNIGHT MALL • SUPPLIES is first, the player's stop is second and marked YOUR KITCHEN, while other stops show their owner or VACANT KITCHEN plus the kitchen number. The header names the current stop. The mall stop has a runtime lamp and lit sign. Bus stops for shops and mall, 5-Coin transit; shuttles continuously accelerate/brake to follow traffic instead of hard pause/resume steps |
| Multiplayer | Four kitchens, max four crew each, fifth player does not autojoin full shop; Visitor when unavailable |
| Kick recovery | Removed crew becomes a Visitor at city spawn with clear choices to open a vacant kitchen or apply at another hiring sign; five-minute rejoin block applies to the kicking owner's kitchen |
| Crew cooking lock | Only one crew member can cook the current order's dish: while a teammate is cooking or holding it, the station refuses with "<Name> is already making <Dish> for this order" and no stock is used. Cooking other menu dishes ahead of time is still allowed |
| Co-op | Join/leave/visit/return home, owner lock, role assignment, kick with five-minute rejoin block, owner succession (the heir keeps the departed owner's Cash, level, upgrades, staff, stock and look for the session; the heir's own save is untouched) |
| Give dish | Hold E near eligible teammate while holding food; explicit giver/receiver confirmation |
| Food visibility | Server-created held food model visible across clients; new implementation awaiting second-client validation |
| Workers | NPC chef/waiter/technician/stocker; the Stocker moves up to three kits from backroom storage to the lowest front pool every eight seconds while the shop is open. Role outfits, paid hiring and automated tasks; visible worker parts smooth the server-authoritative root locally every frame |
| Player roles | Chef 20% faster cooking; Waiter +10% serving value; Technician +15 Cash per repair |
| Customer flow | Guests are townsfolk: the citizen with the shortest walk leaves their routine (or their building) and walks to the counter along the sidewalks and zebra crossings; the next one waits to the side while a guest orders; party friends arrive from different places. Takeaway guests never loop back: after buying, a citizen is not recruited again for about four minutes (`CustomerRevisitSeconds`, default 240) unless nobody else can come, so the next order goes to another townsperson or a visitor; during that window they head to the park or a building instead of stopping at the stalls, shop bus stops or shop-front sidewalk. Takeaway guests carry the meal to their next stop and diners walk out, then everyone resumes their routine (a visitor from the nearest building fills in when nobody is close). Riley comes in person when free and within reach. Stock-aware orders and alternatives; varied skin/shirt palettes, four hair looks, detailed faces, collars/outfit accents, hands and shoes |
| Special guests | Reviewer bonuses/review reasons/popularity rush, Riley relationship, Dinner Party group behavior |
| Interruptions | Randomized non-repeating BLACKOUT / WHISPER / SHADOW bag; Lv.1 uses BLACKOUT/WHISPER and Lv.2+ adds SHADOW. Higher levels shorten the configurable interval and deepen/quicken the SHADOW light pulse; HUD shows threat level. FuseBox, Radio and Ward interaction prompts are enabled only for their matching active event, so native mobile repair buttons do not remain on screen. None start during the five-step guide or final EventSeconds+10 seconds; existing Technician can resolve them; city remains nighttime |
| Progression | Five ranks at served totals 0/8/25/60/125; up to 20 Legend Stars, +2% food value per star |
| Physical progression | Backroom work desk opens an independent owner Upgrade window for Cash and close; M opens separate management; Dining Area has three visible expansion levels with covered seating |
| Trees and fairy lights | `City.DressTrees` (shop tree rows from ShopService.Start, park trees from City.Start) varies each tree deterministically by position: 0.8–1.2× size and six looks (round, small, pine stack, cluster, pink blossom, autumn orange); every other tree gets bushes, some with flowers; neon fairy lights sag between neighbouring trees in a row. Extras are tagged `TreeRowDecor` so the dining expansion shifts them with the right-hand tree row. Trees standing on a road, sidewalk/walkway or by a bench first move to the nearest clear spot (rows stay straight), so nothing grows out of the street. Shop street lights share the city lamp curb line (`City.AlignStreetLights`); city lamps within 8 studs of a shop light are removed |
| Mall interior | Runtime `MallInterior`: front wall rebuilt around both display windows so the glass (75% transparent) shows the store; warm interior lights; teal wainscot with neon stripe and a FRESH INGREDIENTS 24/7 banner; entrance mat and planters; three GROCERY shelving units with products; five open-front COLD DRINKS fridges with bottles; snack island; register/screen/scanner and basket stack on the supply counter; two shopping carts. Supply counter, shelves and prompts unchanged |
| Station equipment | Each cooking bay has runtime `StationGear_<station>` by ingredient kit: A/D noodle stock pot on a burner with broth, noodles and idle steam, ladles and bowls; B/E wok on a flame ring with rice, spatula and sauce bottles; C/F tea bar with two glass dispensers, cup stack, shaker, straws and wood bar front. Tiled backsplash per kit, kick plate, knobs on A/B/D/E. The menu dish now sits front-left (max 1.6-stud footprint) |
| Storefront decor | Runtime-built per shop (`Storefront` folder): coral/cream striped awning with valance and warm under-glow, pink neon frame around the name board, bulbs up the posts and along the roof edge. Owned shops chase pink/yellow/cyan (client-animated); vacant shops glow warm; BLACKOUT turns bulbs/frame off. Awning fades locally when the camera is underneath or inside the shop. Owner sign reads `NAME'S KITCHEN` in capitals |
| Shop surface consistency | Backroom walls/office divider and backroom/dining floors match main shop colors and materials across current and legacy themes |
| Realistic shop finish | Every theme (default, legacy and StyleCatalog) builds a per-theme modern finish (`StyleCatalog.Finishes`): tiled floor/backsplash, pantry shelf, wainscot, sconces, track and pendant lights, stone counter with LED and clad front, exterior cladding, fascia, wall lamps and planters, plus theme props in matching materials. Awning stripes and the sign outline follow the theme. Theme LEDs go dark in BLACKOUT; right-wall finish hides with the dining expansion. Food models are not part of the finish |
| Expanded dining layout | No starter or career-rank tables; seating requires purchased Dining Area/Decor upgrades. Roof continues the main roof at the same height; one table per Dining Area level, Decor uses rear planters inside the room; trees move clear. Some served solo guests (~40%) sit at a free seat and eat before leaving, while the next guest is already ordering; a fully served Dinner Party (~50%) sits together when enough seats are free |
| My Look | SHOP opens on My Look: player-character items bought with Style Coins — 11 AI-generated textured mesh wearables (cap, beanie, chef hat, cat ears, ramen bowl hat, crown, two glasses, delivery and boba backpacks, glowing wings) plus the older uniforms, sparkle effects and emotes; welded on equip/respawn; hats hide avatar hats (covering hats also hair, open ones sit above hair) |
| Friends | Kitchen menu Friends tab (crew list, join/visit, lock) and an Overview Play with friends tile with Roblox invite and Find a crew |
| Goals/tutorial | Five-step first-shift tutorial and shift team goals; the actual Bell / Station / Shelf / event object receives a stable mint-and-white outline while the task card names the destination. No intermediate path dots or `NEXT V` waypoint are spawned |
| Retention | Three daily quests, weekly rewards, seven-day login streak |
| Rankings | Journey has weekly/lifetime served, Best Shift and Fastest 5 Orders global boards plus Best Shift/Fastest 5 Friends boards; Shift Complete shows personal records. Sandbox uses server-local results |
| City | 24 named citizens plus Riley with daily routines by role (night-shift worker, nurse, student, jogger, shop clerk, commuter, night owl, retiree): work, shopping, clinic, mall, bus stops, food-stall browsing, park and jogging, going home, inside buildings through their doors. 12 cars (sedan/hatchback/taxi/van with lights) drive both lanes of MainStreet, queue behind other cars and stop for people on the road; pedestrians wait at the curb for a clear crossing and players collide with cars (client-side hitbox); the Bus Arrival event bus stops at the terminal; player shuttles use the eastbound lane going east. Events: rush/bus/rain/quiet night. Citizens have faces (eyes with shine, blush, smile), four hair styles (short, cap, long, bun), shirt sleeves with skin-tone hands, varied skin/hair/pants and shoes. Server-authoritative route roots are smoothed locally every rendered frame; arms and legs swing oppositely with body bob, breathing, idle look and a blended walk/idle transition. Town buildings are dressed at runtime (`TownDetail`): most windows lit warm/TV-blue with frames and sills, side windows, floor band/plinth, neon roof strip and sign underline, glowing entrance with awning and lamp, rooftop AC/antenna, plus apartment flower boxes/planters, market fruit crates and OPEN 24H sign, clinic neon cross and bench, office planters/wall AC, bus terminal departure board and bench |
| City backdrop | `City.luau` `buildOutskirts` surrounds the town with a runtime `Outskirts` model: dark ground at grass height to the baseplate edge, MainStreet + sidewalks/lane marks/lamps continuing to the horizon, a collidable street-front ring of lit mid-rise blocks, a taller second ring and a hazy skyline of towers with lit window rows, neon signs and red roof beacons. Seeded layout, street corridor kept clear, decor has no shadows/touch/queries, streamed as Persistent |
| Fountain plaza & park | `City.luau` `dressPark` moves the scene fountain off MainStreet into the park lawn (445, 22) at runtime: three-tier marble fountain with crown jet, bowl curtains, eight arcing rim jets, mist, underwater lights; cobblestone plaza, paths, lanterns, benches and flowers. The lawn expands at runtime to 128×131.5 studs with a subtly irregular 32-piece oval ground trail, curved rear connector, worn-ground patches, small rocks, low shrubs, shaded grove, picnic tables and bins. Park trees use layered green crowns, visible branches and warm-only fairy lights. Basin/furniture/trees/lanterns/bins/rocks/shrubs have player-blocking geometry; paths, water, ground patches and flowers remain walkable. Anchored citizen NPCs enter at the side paths and use 32 collision-safe outer-edge route points for relaxing, jogging and leaving instead of tweening through props |
| Visitors | Courier delivery jobs, stock support for kitchens and Style Coin reward |
| Cosmetics | Themes, uniforms, staff/team styles, effects, emotes, decor and packs |
| Photo mode | Flexible camera and hidden NPC speech; world photo points stay on the left side of each shop, clear of the right-side Dining Area expansion |
| Economy | Three balances presented by purpose: Cash (owner Bank), Style Coins (personal Coins), Premium Gems (optional premium Gems). Fresh/reset shops start with 100 Cash; saved balances are preserved. All 67 recipes have dish-specific 45–180 menu prices shown on the world menu board; sets sum the main and drink prices before normal gameplay bonuses |
| Monetization | 11 Game Passes, three repeatable Gems products; platform IDs configured |
| Save | Without a Save Slot each visit starts a fresh shop (Coins, Bank, upgrades, employees, stock and level reset; Gems, purchases and decorations stay). Save Slot unlocks permanently for 150 Gems and keeps shop progress automatically, plus one design Save/Load slot. Earlier 79-Robux pass buyers keep access |
| Touch layout | On touch devices shop prompts use Roblox's tappable Default style; idle cooking stations expose no E/touch icon, and only the current actionable station is enabled after the wall check. Walking into fixtures (incl. the front counter; Climbing state disabled) stops instead of auto-jumping/climbing while the manual Jump button remains. KITCHEN sits below CARRYING at the same width; the bottom task card starts 12 px right of a visible tutorial/refill guide's real edge (clamped to the safe area; both share the same bottom line) and returns to center when the guide closes. Phone landscape menus use a slim top bar and short multi-column cards |
| Input/UI | Simplified management navigation, world-first Upgrade/Crew prompts, English fallback plus Thai localization for main management/world actions, keyboard/touch/gamepad prompts where implemented, Shift camera lock, distinct equip states |

## Current navigation
- At Lv.2, Pork Dumplings cooks at Station A (shared with Noodles). Pending orders change the station's displayed dish and prompt automatically; expanded recipes share A/B/C by recipe slot.
- MIDNIGHT MENU board cards follow the physical station line as seen from the dining side (F E D C B A): A–C share one row with Station A's dish on the right; once D–F unlock they fill the upper row so the board reads F→A.
- Restaurant rank plaque is positioned beside the food menu with a clear gap instead of overlapping recipe cards.
- Station A/B/C signs are mounted on the front of the station bases, matching shelf colors/letters without floating above cooking surfaces.
- Hiring/Upgrade labels are visible only when not blocked by geometry. Office noticeboard is mounted in front of its wall; rear lawn starts at the extended pavement edge without overlapping surfaces.
- Stock room: 32x13 L-shaped ingredient pantry (two racks along the left wall, four along the divider left of the OFFICE doorway) with lower interactive bins, shorter racks, ingredient sacks, open vegetable crates, tea jars and a small receiving surface; Office: furnished computer workstation with a usable chair, filing cabinet, noticeboard and the fuse box on its left wall. Interact at the desk to upgrade.
- Backroom: separate front Stock room and rear Office in a 32x27 footprint; six-stud connecting doorway, with Upgrade Desk in the Office. The Upgrade window closes on Escape, when the Roblox menu opens, or when the player walks more than 14 studs from the desk. Stock bins, count labels and sibling box visuals move together.
- Ingredient racks sit against the INGREDIENTS wall with .15-stud clearance, uniformly reduced by 5% including their stock bins and ingredient visuals.
- Shelf labels sit on top of each rack (above the top deck, not covering the stock) under a raised INGREDIENTS header. They list their currently unlocked dishes, with matching color/letter station labels (A/PREP, B/KITCHEN, C/DRINKS). Theme changes, menu unlocks and signature substitution update the mapping automatically; pickup notices/HUD directions use the same letters.
- Tutorial and unlock notices use the current Upgrade Desk, Save / Load design and More options > Travel routes; the shop return button is Back to Kitchen.
- Kitchen [M]: Overview, Staff and Quests (supplies are bought only at the mall counter window). Upgrade is used at the backroom work desk; Crew signup is at the hiring sign beside each restaurant.
- Shop / Gems are prominent shortcuts.
- More: Journey and Travel.
- Overview > My shop: design Save/Load.
- Journey: ranks, menu unlocks, reviews, friendship, goals, tutorial.
- Shop: Packs, Gems, Themes, Outfits, Effects, Decor.
- Legacy Saves/Ranks/City routes redirect to the current locations; legacy Co-op routes return to Overview and world guidance.
- Kitchen Crew popup was removed in favor of contextual Give dish on teammates.

## Monetization catalog (configured 2026-10-23)
| ID key | Roblox ID | Robux |
|---|---:|---:|
| shop_save_slot | 2053955069 | 79 |
| retro_collection | 2053841030 | 179 |
| ocean_collection | 2053187069 | 179 |
| garden_collection | 2053763008 | 169 |
| space_collection | 2055622918 | 199 |
| starter_style | 2054164967 | 69 |
| signature_japan | 2052887087 | 199 |
| signature_neon | 2053889058 | 199 |
| outfit_collection | 2053079082 | 79 |
| crew_collection | 2053955073 | 129 |
| festival_collection | 2053925022 | 249 |
| gems_100 | 3721643107 | 49 |
| gems_300 | 3721643205 | 129 |
| gems_700 | 3721643220 | 249 |

IDs/prices are recorded configuration, not a fresh storefront price check. First 11 are passes; last three developer products. Actual paid fulfillment has not been tested.

## Not implemented / not established
- No in-game user image/video content feed described in the current build; Photo Mode alone is not a feed.
- Visitor ordering as a paying customer and a 3D city leaderboard remain ideas, not completed features.
- No guaranteed revenue; payouts and progression are not tuned from production telemetry.
- Expanded recipes include reused canonical models; they are not 33 wholly new custom asset designs.


## Developer tooling
Versionable source and assets now live alongside this documentation. Rojo 7.7.1 can build a local place; verifier checks all 29 source paths/classes/text. This adds no new player-facing feature. See DEVELOPMENT.md.
## Visual polish — 2026-10-27
- Interior ceiling lighting is softened at runtime in all kitchens and the mall; nighttime city lighting remains unchanged. Kitchen ceiling fixtures retain ShopLight event control.
- Default noodle bowl/rice plate use teal contrast rims and clearer garnish; Thai Tea uses round layered geometry, ice, a sleeve and straw. Station dish previews fit within 1.85 x 1.7 studs, on the existing plating spot.
- Mall shelves have package bands, can lids and bottle caps; central supply displays have pantry bags, fresh produce and tea tins with English labels. Checkout and aisle access remain available. Added props are static/noncolliding; real-phone performance still requires measurement.

## Landmark buildings — 2026-11-01
- Each town landmark has its own runtime silhouette (City.luau): Apartments (brick, balconies, fire escape, penthouse + roof garden), Corner Market (storefront glass, striped awning, FRESH 24/7 billboard, giant apple), City Clinic (white, EMERGENCY canopy, helipad, rooftop cross, ambulance), Late Shift Office (glass curtain wall, lit setback tower with spire), Bus Terminal (copper vault roof, midnight clock tower, bus-bay canopy). Doors and citizen stops are unchanged.
- Corner Market's wide display Glass replaces (and hides) the four lower scene windows so no coplanar faces flicker during a walk-by. City Clinic keeps all patient-facing front/side windows illuminated through the night.
- Midnight Mall exterior: indigo facade with neon edges, lit entrance portal, shop banners and a glass atrium tower with a crescent-moon logo; the MIDNIGHT MALL / SUPPLIES sign is readable from the street.

## Kitchen lighting preference — 2026-10-27
- Kitchen ceiling lights use the original scene values (Brightness 2, Range 23, warm RGB 255/213/164); this supersedes the softened kitchen ceiling lighting note. Food/material improvements and softer mall lighting remain.

## Current kitchen lighting — 2026-10-27
- Supersedes original/soft presets: ceiling Brightness 1.35, Range 21, default warm color at RGB 255/221.5/182.5 midpoint. Theme-specific tints and ShopLight event identity retained. Other food/mall polish unchanged.

## Recipe equipment — 2026-10-27
- Station gear follows full theme recipes (including locked stations and signature rice) and updates when theme changes: pot, wok, tea bar, oven, grill, prep board, steamer, rice cooker, coffee machine or blender. Food placement, station prompts and ingredient pools unchanged. Repeated unchanged refreshes retain equipment instances.

## Storefront collection — 2026-10-27
- Shop > Decor offers ordinary Plant Corner (350 Coins), Noodle Bowl Mascot / Fried Rice Mascot (600 Coins each), and special Sakura Dumpling Mascot (75 Gems) / Cosmic Thai Tea Mascot (85 Gems). Coins are personal player currency, not Shop Bank. Existing aquarium/neon/speaker remain Gems; the four storefront IDs are unchanged so previous ownership is preserved.
- New Front slot equips one rooftop feature above the owner sign, with free removal/re-equip after purchase. UI shows actual currency, insufficient funds, owned/equipped states and previews. Server chooses price/currency from catalog and mutates profiles atomically; client-supplied prices are not used.
- Each Front feature combines an English food sign with a large non-colliding rooftop mascot and distinct silhouette: noodle bowl/chopsticks, fried rice/egg, sakura dumpling/blossoms, or glowing Thai tea/orbit. The permanent nighttime storefront lights and owner sign remain visible.


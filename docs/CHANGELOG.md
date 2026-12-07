# Change history

## 2026-12-07 — Less inflated Cash economy
- Player feedback: about $40 per dish felt unrealistic. Menu prices were divided by 5 to $9–36 (Noodles $10, Ramen $24, Roast $36, Signature Rice $15). The supply crate is now $9 instead of $45, so the profit ratio per dish stays the same. Combo and Decor bonuses are now +1 per step or level instead of +5.
- Cash costs and bonuses were divided by 2.5, so saving up for an upgrade takes about twice as long as before (the user chose half the old pace):
  - Upgrades: Kitchen $100, Service $80, Decor $88, Dining Area $120, Stock $96 (each still multiplied by level).
  - Staff: Chef $120, Waiter $100, Technician $140, Stocker $160.
  - Bonuses: starter Cash $40, team goal +$24, level-up +$40×tier, Legend Star +$60, Technician repair +$6.
  - Deposit: 100 Style Coins → $40 Cash.
  - Daily quest: "Earn $400" → "Earn $80".
- Style Coin tips are now 75% of the new sale (minimum 5), which is half the old Style Coin pace. Style Coin prices, quests, login rewards, stamps, courier pay and bus fare are unchanged. Gems are untouched.
- Profiles are now version 3. A v1/v2 save divides its saved Cash (`Shop.Bank`) by 2.5 once on load, so it keeps the same buying power. Style Coins and Gems are not changed. The Best Shift leaderboard counts meals served, so it is unaffected.
- Files: `RecipeCatalog.luau`, `Catalog.luau`, `Inventory.luau`, `ShopService.luau`, `Experience.luau`, `Quests.luau`, `Profiles.luau`, `MidnightManagement.client.luau`; docs FEATURES and ADMIN_GUIDE_TH.
- Verified in a Studio sandbox. Published as version 345 (2026-12-07 at 4:01 PM, by the user) and confirmed in the Dashboard published-only Version History.

## 2026-12-07 — Content rating questionnaire sent
- Claude completed the Dashboard content rating questionnaire (owner approved every answer and the Send): Simulation; Fear yes (scary elements, rare); violence, sexuality, gambling, language, substances, crude humor no; digital purchases yes (digital goods only, no random paid items, no trading); users interact yes with Roblox block/report/moderation/friends-only; all 7 Roblox questions no. Roblox content maturity rating is now **Minimal, Fear (Occasional/Mild)**; IARC ratings are pending.

## 2026-12-07 — Public beta
- Published v344 (user) with the on-screen `/admin` replies, renamed the experience to `Midnight Food Court [BETA]` with a beta description, set 16 players per server, and released it publicly for ages 16+. Open Cloud confirms visibility PUBLIC.

## 2026-12-01 — /admin replies show on screen
- Live report on v342: `/admin help` showed nothing. Cause: replies went through the `Notice` remote, which the client only draws inside an open Kitchen/Mall/Upgrade/Style window. The owner's reply now appears in the chat window as a system message (`[Admin] …`, `DisplaySystemMessage`), and the player's gift appears in the HUD notice lane (`SUPPORT GIFT: …`) through `MidnightFeedback` cues `AdminReply`/`SupportGift`. Every received command is also printed as `[Admin] <name>: <text>` in the server output for troubleshooting (F9 > Server). Files: `MidnightCityServer.server.luau`, `MidnightGameplay.client.luau`.
- Studio verified; not saved or published.

## 2026-12-01 — Published (v342)
- The user published the TEST place with the `/admin` command (version 342, Dashboard published-only list; Open Cloud updateTime 2026-12-01T04:43:55Z). An earlier version 340 the same morning was not recorded at the time.

## 2026-12-01 — Owner-only /admin support command
- New chat command `/admin` (a `TextChatCommand` created by `MidnightCityServer`) so the experience owner can make good a purchase that did not arrive: `/admin gems|coins|cash <player> <amount>` (limits 5,000 Gems, 100,000 Coins/Cash) and `/admin pack <player> <packId>` (uses `Style.GrantPack`, including the Gems refund for items already owned); `/admin help` lists pack IDs. Only `game.CreatorId` (user-owned experience) is accepted; everyone else is ignored. Players are matched by the start of their name or display name in the same server. Every grant goes through `Profiles.Mutate`, is printed as `[Admin] …` in the server output and is kept in the player's profile as `AdminGrants` (last 20). The player gets a `Support gift` notice and the owner a reply.
- The game hides Roblox chat for everyone; it now stays visible only for the owner so `/admin` can be typed (`MidnightCityHUD`). Other players are unchanged.
- Review note: Gem Developer Products already had a correct `ProcessReceipt` (receipt IDs saved in the DataStore before granting, `NotProcessedYet` when the buyer is offline). They are still not on sale because their Product IDs are 0 in `MonetizationConfig`.
- Files: `MidnightCityServer.server.luau`, `MidnightCityHUD.client.luau`. Studio verified; not saved or published.

## 2026-11-30 — Published (v339)
- The user published the TEST place from Studio with all changes through `a80ece0` as **version 339** (Dashboard published-only list, 3:00 PM Bangkok; Open Cloud updateTime 2026-11-30T08:00:23Z). The list also shows an earlier unrecorded publish, version 323 (2026-11-29 9:28 PM).

## 2026-11-30 — Mall and Upgrade titles clear of Roblox's phone buttons
- On phones the Roblox menu/voice buttons covered the start of the `MIDNIGHT MALL • SUPPLIES` and `UPGRADE DESK` titles. Both windows now start the title after `GuiService.TopbarInset` (as the Kitchen window already did) and re-layout when the inset changes. Desktop is unchanged (the inset does not reach the window there). File: `MidnightManagement.client.luau`.
- Studio verified; not saved or published.

## 2026-11-30 — Free emergency crate for a stuck kitchen
- A kitchen owner with no ingredients (front, backroom or on the way), less Cash than one crate ($45) and under 100 Style Coins could not open, buy or convert coins, so the kitchen was stuck. The mall supply counter now gives that owner one crate for free. The server checks every condition at purchase time, only for 1 crate, with a cooldown (`EmergencyCrateSeconds`, default 600 s, stored as `Shop.EmergencyCrateAt` in the profile). The supply snapshot sends `Emergency`, and the mall card shows a gold `Free emergency crate` button (with 2+ crates selected the disabled button says `pick 1 crate for free`). Files: `Inventory.luau`, `MidnightManagement.client.luau`.
- Studio verified; not saved or published.

## 2026-11-30 — Stations keep cooking the ordered dish after a mid-shift menu change
- Equipping a theme or toggling Signature Chicken Rice during a shift swaps the menu, but the customer's order keeps the old dish. The station used to cook the new menu's dish, so the order could not be filled and serving gave a wrong-dish strike. `interactCook` now picks the pending order (or set-meal item) for that station's slot through `MealBundles.StationFood`, as stock refills already did; other slots and the next customer use the new menu. The HUD already points to the ordered dish's station. File: `ShopService.luau`.
- Studio verified; not saved or published.

## 2026-11-30 — Set meal pays for the delivered dish when the rest sells out
- If a set meal's first dish was delivered and the remaining item is sold out, telling the customer (or the Waiter doing it automatically) now ends the visit as a sale of the delivered part instead of changing the order or leaving. Before, the delivered dish was lost without pay. The sale uses the delivered dish's price, timing quality and score; Combo, stamps, tips and quests count it as one serve. `reward` now sums only delivered set-meal items (the full set is unchanged because every item is delivered by then). Plain orders are unchanged. File: `ShopService.luau`.
- Studio verified; not saved or published.

## 2026-11-30 — Mall stop shelter
- The shelter builder (`Transit.dressStop`, formerly `dressShopStop`) now takes the direction of its glass back wall. Shop stops are unchanged (back to +Z). The Mall stop gets the same shelter, parallel to the mall front with its glass back to the mall (−Z) and opening outward like the shop stops (user choice after first trying it side-on, back to +X); the bus bay stays beside it; its fascia reads "BUS STOP • SHOPPING MALL". It replaces the old Mall lamp post and sign (`dressMallStop` removed). Studio verified; not saved or published.

## 2026-11-30 — Back lot behind each shop
- `ShopService.buildBackroom` builds a `BackLot` on the empty grass tile behind each backroom: a concrete staff yard against the back wall with two dumpsters, two recycling bins, a pallet and crates, two warm wall lamps and a picnic table; three raised herb beds; two small trees; a garden lamp post; and a wooden fence along the far edge with fairy bulbs. 76 parts and 3 PointLights per shop (304 parts, 12 lights in total), all static. The Dining Area grows on the other side of the plot and is unaffected.
- Studio verified; not saved or published.

## 2026-11-30 — Shuttle riders land on the stop
- `Transit.release`: after the server moves an arriving rider onto the stop pad, it repeats the move at 0.3 s and 0.8 s if the rider is still within 5 studs of their bus seat. The client owns the character and could report its seated spot after the weld was removed, which overwrote the first move and left riders on the road next to the bus. Riders who already walked away are not moved. Studio verified; not saved or published.

## 2026-11-30 — Bus shelters at the shop stops
- Moved beside the shop (user request, so the shelter no longer hides the storefront): `Transit.Prepare` (called before `City.Start`) shifts each Kitchen 1–4 pad, its prompt and the shuttle `RoadPosition` to 19 studs left of the shop centre (left because the Dining Area grows right). Pedestrian waiting spots and passenger drop-off follow the pad. The Edit scene is unchanged.
- `Transit.dressShopStop` builds a `StopShelter` behind each Kitchen 1–4 stop pad at server start: two posts, a glass back panel with rails, a roof with a lit teal strip and a "BUS STOP • KITCHEN n" fascia (both sides), a warm light, a wooden bench, a lit BUS / MALL route panel and a bin. The scene's plain `StopPost`/`StopSign` are hidden at runtime (Edit scene unchanged). The pad, its Ride prompt and the pedestrian waiting spots are unchanged. Shelter parts do not take raycasts; posts, glass, bench, panel and bin collide.
- Studio verified; not saved or published.

## 2026-11-30 — Furnished backroom
- `ShopService.buildBackroom`: the stock room gets an upright fridge, a crate stack, a pallet of flat rice sacks, two gas tanks by the receiving bench, ceiling pipes and a wall clock. The office gets a rug under the desk, a bookshelf with binders, a water cooler and a corner plant. 44 parts per shop, all against the walls; the kitchen door, the aisle to the racks and the office doorway stay clear. Only the fridge, crates, pallet, bookshelf and cooler collide.
- Studio verified; not saved or published.

## 2026-11-30 — Street trees and cars
- `City.DressTrees`: round, blossom and autumn street trees (shop rows) now have a slightly flattened crown plus three `TreeLobe` clumps (shaded sides, lit top, turned per tree) instead of one ball. Pine, cluster and park trees are unchanged. 99 lobes in the city (+3 per tree). Lobes carry `TreeRowDecor`, so the Dining Area shift still moves them.
- `Transit.makeCar`: sedans, hatchbacks and taxis have a painted cabin with windshield, rear window and split side windows (lighter glass with a slight reflection) instead of one dark glass block. All cars and vans gained a grille, a rear plate and four hubcaps. 12 cars = 303 parts.
- `MidnightGameplay` traffic smoothing moves each car's parts with one `workspace:BulkMoveTo` call per frame instead of a CFrame write per part.
- Studio verified; not saved or published.

## 2026-11-30 — Cooking station cabinets
- `ShopService.buildStationGear`: every cooking station body now has a stainless counter lip, corner trims, a slightly lighter inset front panel and a front rail with brackets (7 parts per station, about 170 across four shops). The rail sits between the ingredient guide and the lip, so the guide text stays clear. The front panel follows each station's own color, including locked stations. Studio verified; not saved or published.

## 2026-11-30 — Landscape from loading, glowing signs dim in a BLACKOUT
- `default.project.json` and the Studio place set `StarterGui.ScreenOrientation=LandscapeSensor`, so phones are landscape from the first frame, not only after `MidnightCityHUD` runs. The HUD re-apply guard stays as a backup.
- Self-lit SurfaceGuis carry a `PowerGui` attribute: the theme glow signs (Retro DINER/OPEN, Space SPACE/BISTRO, Japan RAMEN/OPEN, Neon EAT/24H, Cozy and Songkran signs), the Space floor grid and the Open Late sign text. `MidnightGameplay` drops their `Brightness` to 0.12 when the storefront power is off and back to 1 when it returns (they stay self-lit; switching them to world lighting left them readable under the street lights). The Japanese cloth RAMEN/OPEN banners are world-lit and untagged. Before, all of these kept glowing in a BLACKOUT.
- SHADOW after a restyle needed no change: the pulse already re-reads every `ShopLight` each tick.
- Files: `StyleRenderer.luau`, `MidnightGameplay.client.luau`, `default.project.json` (sync bridge restarted for the project change). Studio verified; not saved or published.

## 2026-11-29 — Phones stay in landscape
- `MidnightCityHUD` sets `PlayerGui.ScreenOrientation` to `LandscapeSensor`, so phones no longer turn the game to portrait (they can still flip between the two landscape sides). It re-applies the value whenever it changes, because spawning copies the place's `StarterGui.ScreenOrientation=Sensor` back. The StarterGui scene property was left unchanged to avoid a scene export. Studio verified; not saved or published.

## 2026-11-29 — Published version 322
- The user published the TEST place from Studio. Version History (published only) lists version 322 (7:56 PM Bangkok time) above 314. It contains the shop thumbnails (`77784fc`), premium mascots and Gems themes (`7685214`) and the client-side decor performance work with the BLACKOUT restyle fix (`d8125d5`). No live gameplay check yet.

## 2026-11-29 — Restyle during a BLACKOUT
- `StyleService.Apply`: when the theme changes while the storefront power is off (`StorefrontPower=false`), the new theme's pendant `ShopLight`s start disabled. Before, they came on in the dark until power was restored. Studio sandbox verified; not saved or published.

## 2026-11-29 — Decor performance
- Decor animations no longer run on the server. The aquarium (fish, bubbles, seaweed), Music Corner (cones, record), Open Late sign, both premium mascots (orbit, stars, fairy lights, waving arm, straw) and the Bamboo water feature are now described in attributes (`AnimTime`, `AnimTo_<Property>`, `SwimA/SwimB`). Each client plays them locally through `StyleRenderer.StartClientAnimations`, started by `MidnightStyleShop`. Before, every frame of motion was a replicated property change sent to all players.
- Serve celebrations (Star/Heart/Golden Service) are drawn by each client: the server fires `MidnightFeedback("StyleBurst", {Shop, Item})` to all clients, and clients within 160 studs render it. Before, the server created and tweened the effect parts.
- Floor patterns (tatami, aqua tiles, deck/old boards, space and neon grid lines, plaid stripes) are drawn as frames on one SurfaceGui canvas per floor instead of up to ~100 parts. Rugs, the stone path, the space emblem and the three neon strips stay as parts.
- Files: `StyleRenderer.luau`, `StyleService.luau`, `MidnightStyleShop.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Gems themes look distinct inside and from the street
- Floors (`Catalog.Finishes[].FloorPattern`, `StyleRenderer.floorPattern`): Japanese Night tatami mats, Bamboo Garden stepping-stone path with pebble borders and a moss edge, Ocean Breeze deck boards, Cozy Cafe round rug, Christmas plaid rug, Space Bistro glowing grid with a floor emblem, Neon Bangkok tile grid with neon strips, Songkran aqua tiles and Halloween old dark boards with broken planks. Grid and board patterns continue into the Dining Area expansion. Retro Diner keeps its checker floor.
- Street view: the front end caps now carry each theme's feature, below the awning so it is visible from the street. Japanese Night: red and white chochin lanterns and RAMEN/OPEN banners. Bamboo Garden: stone lanterns and climbing bamboo. Space Bistro: SPACE/BISTRO neon signs, a rocket and a satellite dish. Ocean Breeze: life rings and anchors. Cozy Cafe: a COFFEE & TEA chalkboard. Christmas: candy-cane stripes and gift piles. Songkran: jasmine garlands and water jars. The existing Retro Diner (DINER/OPEN) and Neon Bangkok (EAT/24H) vertical signs moved below the awning, where they were hidden before.
- Bamboo Garden interior: bamboo groves in both back corners and a shishi-odoshi water feature (stone basin, rocking bamboo spout, dripping water) on the left wall.
- Free and Coins looks are unchanged. Files: `StyleCatalog.luau`, `StyleRenderer.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Premium storefront mascots rebuilt
- Sakura Dumpling Mascot (75 Gems): a round steamed bun with a pink-tipped pleat swirl, sitting in a slatted bamboo steamer. It has a kawaii face (eyes with shine, blush, open smile) and a waving arm. Cherry-blossom branches over both sign ends, twinkling fairy lights along the sign, a pink glow and drifting petals.
- Cosmic Thai Tea Mascot (85 Gems): a clear cup showing Thai tea, a cream swirl and boba pearls, with a star-printed sleeve, a domed lid, a color-shifting neon straw and a kawaii face. A tilted orbit ring with three planets spins around it, twinkling stars surround it, and the sign ends carry neon star bursts.
- The faces follow the curved surfaces. Motion only runs on live shops (shop cards stay still), and the lights obey BLACKOUT. The free Coins mascots are unchanged, so the Gems ones are clearly a step up. Storefront cards in the Style shop now frame the mascot close up.
- Files: `StyleRenderer.luau`, `MidnightStyleShop.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Shop cards show the real outfits
- Staff outfit cards (Sushi/Cafe/Cyber Team) in the Style shop now show the real Chef, Waiter and Technician wearing the outfit and its gear. Before, they showed box-and-ball dummies. Crew cards (Sakura/Midnight) show your own avatar wearing the real crew apron, falling back to the employees if your character has not loaded. The counter is hidden on these cards so the figures are fully visible.
- The employee figure builder and staff recolor moved into the shared `StyleRenderer` (`WorkerFigure`, `StaffColors`) so the game and the shop cards use the same code. `WorkerVisuals` and `StyleService` call them, and in-game employees are unchanged. No new scripts or mappings.
- Files: `StyleRenderer.luau`, `WorkerVisuals.luau`, `StyleService.luau`, `MidnightStyleShop.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Published version 314
- The user published the TEST place from Studio. Version History (published only) lists version 314 at 14:04 Bangkok time. It contains every 2026-11-29 change listed below. No live gameplay check yet.

## 2026-11-29 — Shop progress saves for everyone
- Shop progress no longer resets on each visit. `ShopSaves.Join` used to wipe Coins, Bank, upgrades, employees, stock and career for anyone without the Save Slot. Cash, Style Coins, stock, upgrades, employees and level now save for every player.
- The paid part is now only the **Design Slot**: save the shop's look (theme, decorations, equipped styles) and load it back. It costs 75 Gems (was 150 for the old Save Slot, which also kept progress). Earlier Save Slot buyers, by Gems or the legacy pass, keep the Design Slot. UI and messages now say Design Slot. With the user's approval, the legacy `Shop Save Slot` Game Pass (2053955069, 79 Robux) was taken off sale in Creator Dashboard, so nobody pays 79 Robux for what is now a 75-Gems item.
- Files: `ShopSaves.luau`, `MonetizationConfig.luau`, `MidnightManagement.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Style packs are cheaper than buying the items with Gems
- New target prices (`SuggestedRobux`): Retro/Ocean/Bamboo/Space 89, Japanese Night 79, Neon Bangkok 99, Starter 49, Staff Outfit 59, Crew 49, Festival 129 Robux. Each is 22–31% below the same items at the best Gems rate (700 Gems for 249 Robux). Earlier, 8 of 10 packs cost more than buying the items with Gems. With the user's approval, the 10 Game Pass prices were changed to these targets in Creator Dashboard on 2026-11-29 (the Save Slot pass is unchanged). The game reads the live pass price, so the new prices apply without a publish.
- Packs now contain only Gems items: Bamboo Garden swaps Plant Corner (a Coins item) for the Sakura Dumpling Mascot, and Starter swaps it for the Open Late sign.
- The first unlock of a pack refunds the Gems price of items the player already owned, so overlapping packs (Cafe Team is in four) never charge twice. Re-checks on join do not refund again. The purchase notice says how many Gems came back.
- Pack cards show what the pack is worth in Gems and, before purchase, how many items you own and the Gems you would get back.
- Files: `StyleCatalog.luau`, `StyleService.luau`, `MidnightStyleShop.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Shop employees get real faces and uniforms
- Chef, Waiter, Technician and Stocker NPCs are rebuilt (`WorkerVisuals.prepare`): faces (eyes with shine, brows, nose, smile, blush), ears, hair, neck, rounded shoulders, sleeves with cuffs, hands, socks and shoes, and hips. Each role has its own look: Chef in a double-breasted coat with neckerchief, long apron and a puffed pleated toque; Waiter in a navy vest with a white shirt, bow tie, gold buttons, long waist apron and a towel over the arm; Technician in blue coveralls with a zip, reflective stripes, tool belt, gloves and a hard hat with goggles; Stocker in a green polo, canvas apron with box cutter and a backwards cap.
- Arms and legs now swing from shoulder and hip joints on both the server and the client smoothing. Carrying, cooking, serving and restocking hold the hands forward. Before, limbs spun around their own middle, and the client overwrote the server's carry/work pose. Idle employees breathe slightly.
- Staff outfits (Sushi/Cafe/Cyber) still recolor the uniform and add their gear on the new bodies. Files: `WorkerVisuals.luau`, `MidnightGameplay.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Crew aprons get real detail
- Sakura/Midnight Crew aprons are rebuilt (`StyleRenderer.CrewApron`): tapered bib and flared skirt, dashed stitching, an embroidered motif (Sakura blossoms / Midnight moon and stars), neck straps with buttons over the shoulders into crossed back straps, a waist band with a two-loop back bow, a stitched two-section pocket with a pen, and a crew hem (Sakura two-tone ruffles / Midnight mint piping). The skirt flares slightly forward so walking legs do not poke through. Embroidery and stitching are SurfaceGui frames, so the apron stays around 26–37 parts.
- The shop Preview for Crew items now shows copies of your own avatar wearing the real apron. Before, it showed staff dummies with the Cafe Team gear by mistake.
- Files: `StyleRenderer.luau`, `StyleService.luau`, `MidnightStyleShop.client.luau`. Studio sandbox verified; not saved or published.

## 2026-11-29 — Paid style items look worth their price
- Service effects: Star Service is now a sparkle fountain with popping, spinning stars; Heart Service a pink puff with swaying hearts; Golden Service no longer reuses the star — it plays a gold glow, a light flash and spinning gold coins that pop up and fall. Built by `StyleRenderer.ServiceBurst`; the shop Preview now replays the real effect instead of static `★ ★ ★` text, and the Golden Service card uses ✦.
- Decorations: Aquarium is a walnut cabinet with a framed lit tank, sand, rocks, coral, swaying seaweed, four swimming fish and rising bubbles. Music Corner has wood speakers with pulsing cones, a spinning record console with tonearm, a record crate and a soft glow. Open Late sign is a neon-framed panel with a crescent moon and the owner's name (its description already promised the name).
- Staff outfits: Sushi Team adds a hachimaki headband and happi collar; Cafe Team a scarf, pocket with pen, name tag and bean pin; Cyber Team a neon visor, earpiece with mic and neon piping. Gear follows the client's employee smoothing. Preview dummies wear the same gear.
- Crew outfits (Sakura/Midnight): the flat slab is replaced by a full apron — bib with piping and neck straps, waist band with back bow, skirt with hem and stitched pocket, and a crew pin.
- New decor lights switch off during a BLACKOUT (`PowerLight`). Files: `StyleRenderer.luau`, `StyleService.luau`, `MidnightStyleShop.client.luau`, `MidnightGameplay.client.luau`. Prices and pack contents are unchanged. Studio sandbox verified; not saved or published.

## 2026-11-29 — Creator Dashboard artwork

- Saved the v2 icon and uploaded the v2 Experience Detail Page thumbnail to the TEST start place. Creator Dashboard confirmed version 305 was already published on 2026-11-28.

## 2026-11-28 — A real-looking shuttle; riders sit inside
- The shuttle is rebuilt as a proper city bus: full body with skirts and a neon stripe, glass windows and windshield, lit `MIDNIGHT SHUTTLE` sign, head/tail lights, bumpers, mirrors, door, roof air-con and a warm interior light. File: `Transit.luau`.
- Riders now sit on forward-facing seats instead of standing welded in place, with about a stud of headroom, so heads and hats no longer poke through the roof. Jumping off mid-trip puts the rider back in the seat. Studio sandbox verified; not saved or published.

## 2026-11-28 — Pre-publish regression (test only)
- Combined-build Studio sandbox pass: open shift, 4 orders cooked and served on three stations, shift end summary and top-bar reset, and a Shop 1 → Shop 4 shuttle ride with zero rider drift. No game-script errors. No source change. Not saved or published. Details in TESTING.md.

## 2026-11-20 — Stable shuttle riders
- Player shuttles are now one welded physics assembly, and every passenger is temporarily welded to the same authoritative root for the trip. The server no longer teleports the bus body and each character separately every Heartbeat, removing the continuous shake and visible rider/body separation.
- Arrival and interrupted-trip cleanup remove the temporary weld, restore the character's previous anchored/PlatformStand state and retain the existing fare, validation, traffic following and destination behavior. A connected single-client sandbox trip measured at most 0.0000342 studs of rider-to-bus drift across 370 rendered frames; no Save or Publish was performed.

## 2026-11-20 — Dining Area floor continues the shop finish
- The purchased Dining Area now receives the same visible theme floor finish as the main shop instead of only matching the hidden structural `ShopFloor`. Solid finishes keep the same color/material/height, and Retro Diner checker tiles continue into all three expansion widths.
- Connected TEST Studio sandbox probes passed for the default finish and a 14-stud Retro Diner expansion. Source build/round-trip passed; no persistent scene/model, Save or Publish change.

## 2026-11-14 — Dinner Party exit route
- Removed the forced six-stud leftward leg from a fully served party's departure. Party guests now step straight away from the counter and immediately resume their city routes instead of walking left and then looping back right.
- Connected Studio sandbox verification used a two-guest runtime party: both guests stayed clear of the former left detour, were released successfully and advanced the customer-flow callback. No scene asset, Save or Publish change.

## 2026-11-12 — Independent theme/food regression (test only)
- A fresh Studio runtime probe reconfirmed 11/11 theme contracts, 67/67 unique visual signatures, zero duplicate names/exact-look groups and 63 geometry signatures. Highest-risk food groups were visually reviewed again.
- Rojo XML build, repository verification and the final 29-script Studio sync checkpoint passed. This retest changed no game source/assets and performed no Save or Publish; details and limits are in TESTING.md.

## 2026-11-12 — Unique dish names and looks across themes
- Renamed four cross-theme duplicate names without changing IDs: `BK_CHICKEN_RICE` Khao Man Gai, `BK_DUMPLINGS` Shrimp Shumai, `SK_DUMPLINGS` Flower Dumplings, `SK_LIME_SODA` Lime Splash Soda, `RD_CLUB` Diner Triple-Decker. Classic keeps Chicken Rice, Cozy Cafe keeps Club Sandwich, Neon Bangkok keeps Lime Soda.
- New dedicated models: `XM_ROAST` Roast Dinner (whole roast bird, roast potatoes/carrots/peas, gravy, red-rim china plate) and `SK_CHICKEN` Grilled Chicken (gai yang skewers, banana leaf, sticky-rice basket, jaew dip). They previously shared one generic model.
- `FoodDetails.Dress` adds a per-variant dressing pass, called from `FoodFactory.Build` after the base model, for all 30 derived recipes in the old duplicate groups (8 dumplings, 6 chicken rice, 4 shakes, 3 pizzas, sushi, matcha, papaya salad, basil rice, iced tea, cheeseburger, club, gingerbread, croissant, hot chocolate, lemonade, lime soda). Each variant changes at least two of vessel, garnish, toppings and colors. Recipe IDs, prices, unlock levels, minigames, cooking bays, stock IDs, server validation, `Profiles.Mutate` and Equip/Unequip are unchanged.
- Fixed readability: gingerbread cookies and generic salad/soup bowls used Ball parts, which Roblox forces into uniform spheres (cookies were dots, bowls small balls); they now use sphere meshes with their intended sizes.
- Result: 67 unique visual signatures for 67 recipes (was 37); exact-look duplicate groups 0 (was 17 groups / 47 IDs). Evidence in TESTING.md. Not saved or published.

## 2026-11-11 — Theme/menu consistency audit (test only)
- Verified all 11 themes build the same six-card/six-station contract and 3/4/5/6 unlock curve while retaining distinct rendered style signatures. All 67 recipes built with valid gameplay metadata; no game source or assets changed.
- Recorded four duplicate player-facing names and substantial canonical-model reuse: 37 exact visual signatures for 67 recipes, with 47 IDs in 17 exact-look groups. Full evidence and testing limits are in TESTING.md.

## 2026-11-11 — UX walkthrough (test only)
- In a single-client 733×391 Studio touch emulator, one Noodles order progressed from open through cook and serve; the guide reached step 5. No game source or assets changed.
- Reconfirmed the Upgrade Desk's 38 px purchase buttons, below the 44 px touch target. Details, test-tool routing limits, and sync checkpoint are in TESTING.md. No Save or Publish.

## 2026-11-11 — Duplicate cook reports the refusal
- `ShopService.interactCook` now passes through the crew lock's refusal. When a teammate is already cooking or holding the current order's dish, `InteractCook` returns `Ok=false` with the teammate/dish message instead of claiming the station activated. The prompt route still shows the notice to the player.
- Source build/round-trip and a fresh three-player Studio Local Server regression passed: duplicate attempts while another player cooked or held the order returned `Ok=false`; after service, the next legitimate cook returned `Ok=true`. The user stopped Local Server and the final sync checkpoint passed. See TESTING.md.

## 2026-11-11 — Three-player co-op QA (test only)
- Studio Local Server with three clients passed crew join, role assignment, shared cooking lock, replicated dish handoff, Waiter serve, team signal, lock/rejoin and owner handover. No game source or assets changed.
- Found a low-priority response mismatch: `InteractCook` returns success when the crew lock refuses a duplicate cook. Details and the incomplete Local Server Stop checkpoint are in TESTING.md.

## 2026-11-11 — QA pass (test only)
- Completed a first-shift sandbox run in the landscape touch emulator: two Noodles orders served, $115 earned, successful shift result, stock warning and Upgrade Desk prompt checked. No game source or assets changed.
- Found touch targets below 44 px in the shift-result CTA (33.6 px) and Upgrade Desk purchase buttons (38 px). Details and remaining coverage are in TESTING.md.

## 2026-11-09 — Reopening keeps the interruption timer; far guests hurry; top bar resets after a shift
- Closing the shop mid-shift remembers the calm time left before the next interruption, and reopening continues from there. An interruption cut short by closing comes back 8 s after reopening (`EventResumeMinimum`). Before, reopening reset the timer (+30 s warm-up), which let players dodge interruptions. File: `ShopService.luau`.
- A guest the kitchen is waiting for walks faster on a long route (up to 2.2×), so the counter is reached in about 8 s even when nearby citizens are on their revisit cooldown. File: `CustomerFlow.luau`.
- The top bar dims while the shop is not playing. After the shift summary closes it shows `--:--` and full hearts instead of the old clock and lost hearts. File: `MidnightCityHUD.client.luau`.
- The shift summary title shrinks to fit beside the close button (`SHIFT ENDED • LET'S TRY AGAIN` used to run under it), and the close button shows `×` like the other windows (the ✕ glyph drew as a box).
- On phones the summary's close button stays at least 44 px (it rendered at 35 px), and the no-service title is now `SHIFT ENDED` so it fits beside it.

## 2026-11-09 — Quick POUR release no longer dropped
- Minigame reports (`CookSkill`) skip the server's 0.18 s gap between commands, so a quick POUR release, or one that arrives close behind the press because of lag, is no longer refused with `Please wait a moment` and left pouring until overflow. Minigame reports have their own flood cap (15 per second), and other commands are no longer blocked by them. File: `MidnightCityServer.server.luau`.

## 2026-11-08 — QA tester pass (test only)
- Studio Play QA of a post-training shift: fail at 5 strikes, refund of the held dish, new shift, real F-hold POUR Perfect, mid-shift Lv. 2 unlock. No code change.
- New findings recorded in TESTING: the shared 0.18 s command limiter can drop a quick POUR release (confirmed); close/reopen re-arms the interruption timer; a 20 s wait for the first guest; the top bar keeps the old timer/hearts after a failed shift.

## 2026-11-08 — Customers can no longer freeze a shift
- Live report (published build, Lv.3, Rush hour): the ORDER card showed `PARTY 2 OF 2` with no dish, and no guest ordered again until the shift ended.
- Cause: in `CustomerFlow` every visit step (walk to the counter, a served party guest stepping aside, a guest leaving) ran as `if not walk(...) then return end`. If the walk was cancelled or the guest model disappeared, the visit never moved on. The order and its patience timer only start on arrival, so nothing timed out.
- Fix: a cancelled walk still finishes the step. The guest steps up to the counter, a served party guest still lets the next one in, and a leaving guest is still handed back. A new watchdog in the shop loop recovers any visit stuck at `Arriving` for 45 s (guest brought to the counter, or the visit reset), `PartyWaiting` for 20 s, `Leaving` for 30 s, or `Ordering` with no dish for 10 s. It resets the visit and calls the next guest, and logs a `visit stalled` warning.

## 2026-11-08 — Published to the TEST place
- The user published the current build (HUD clean-up steps 1–4, UI-audit fixes, gentler interruptions) to Midnight Food Court [TEST] from Studio. Open Cloud confirms place updateTime 2026-11-08T13:23:23Z; the version number was not captured. Live-server checks are pending.

## 2026-11-08 — Gentler interruptions for new kitchens
- Lv.1 kitchens get +15 s of calm between interruptions (`EventLevelOneBonus`, default 15): 75 s instead of 60 s. Lv.2–5 gaps are unchanged (54/48/42/36 s, minimum 30).
- Every shift starts with a 30 s warm-up before its first interruption (`EventFirstDelay`, default 30). A Lv.1 shift now opens with 105 s of calm (was 60 s).
- While the training guide pauses interruptions, the next one stays a full calm gap away. Finishing training mid-shift (e.g. buying the first upgrade) no longer starts an interruption straight away.
- Effect on an idle Lv.1 5-minute shift (events time out): 2 interruptions instead of 3, so at most 2 event strikes. Both new values are ConfigService-overridable (`Midnight_EventLevelOneBonus`, `Midnight_EventFirstDelay`).

## 2026-11-08 — Phone UI audit fixes after the HUD clean-up
- The cooking minigame button keeps a 120×48 (124×52 in the gold zone) touch target on phones. A per-frame resize was resetting it to the desktop 108×36 after the touch layout ran, so on a phone it rendered 36 px tall.
- Phone ORDER / CARRYING cards: dish name, guest badge and `READY` text use 16 canvas px on touch (about 12 px on screen instead of 9–10.6 px). The 🗑 discard button is 58 canvas px on touch (44×44 on screen, was 31×31); desktop keeps 42.
- The phone stock drawer opens at about .9 effective scale (was about .72), with 14 px READY/STORED headers, so rows and headers are 12 px or more (were 9.4–10.1 px).
- ≡ menu items use the documented secondary button fill (58,62,96).

## 2026-11-08 — Compact top bar and ≡ menu (HUD clean-up step 4)
- The top stats card is one 54 px row instead of 94 px: time | coin + cash | hearts | level. The TIME LEFT / CASH / LIVES captions are gone (clock, coin and hearts explain themselves). The level column shows `Lv. N`, a short `6 to Lv. 2 ›` (`N to next ★`, `All ★ earned`) and a thin progress bar; tapping it still opens Journey.
- The separate KITCHEN button, ♫ music button and the phone `STOCK • OK` toggle are replaced by one ≡ button in the top-right corner. Its dropdown holds `⌂ KITCHEN [M]` (`⌂ KITCHEN` on touch), `♫ MUSIC: ON/OFF` and `▤ STOCK • OK/LOW n/EMPTY n ▼/▲`. ≡ turns into × while open; tapping outside closes it. KITCHEN and STOCK close the menu, MUSIC keeps it open so the new state is visible.
- STOCK shows/hides the stock card on every device: phones start hidden (the drawer still takes the Order lane), desktop starts shown and can now hide it. While stock is LOW/EMPTY and the card is hidden, a gold/red dot sits on ≡.
- The M key still toggles the Kitchen window. `OpenMidnightManagement` accepts `"Toggle"` (same as M, keeps the last tab). The old `KitchenButton` instance stays hidden; MidnightGameplay no longer moves it on touch.
- The event card now sits 10 canvas px under the shorter bar (it used a fixed 94 px height).

## 2026-11-08 — Shorter tutorial and lesson text
- The five training steps, the step-5 variants and the refill / buy-supplies lessons use shorter instructions (e.g. `Ring the golden bell to open.`, `Cook the dish at its glowing station.`, `Take the dish to the serving counter.`). On phones the old texts were shrunk below a comfortable size or ran past the card; every instruction now fits in at most two lines at the full phone text size.

## 2026-11-08 — Order bubble and floating cash (HUD clean-up step 3)
- A small client-side order bubble sits above the ordering guest's 3D order icon: dish name (set meals as `✓ Noodles + Thai Tea`), guest type when it is not a plain guest (REVIEWER, PARTY, RILEY ♥N, bonus %), and a patience bar (red under 30%). It hides while the guest's own reply line is showing.
- The ORDER card now hides while that bubble is well inside the screen and comes back when the guest is off camera (hysteresis 8% / 2% margins), so the order is always visible somewhere.
- After each sale, `+$N` rises from the guest (or the serving counter) and fades in 1.4 s. The notice lane still shows the grade and breakdown.
- The CARRYING card is unchanged in this step (it also holds the discard button and steers the touch KITCHEN button).

## 2026-11-08 — One bottom action card (HUD clean-up step 2)
- The first-shift guide and the one-time refill/restock lessons no longer have their own bottom-left card. They show inside the bottom task card: a gold step header (`STEP 1 OF 5 • OPEN YOUR SHOP`), and the lesson instruction on the hint line until the player is next to the target (then `Hold E / Tap`). The guide logic stays in `MidnightGameplay` and is passed to the HUD as `GuideOn` / `GuideTitle` / `GuideText` / `GuideSkippable` attributes.
- Skip training is a small secondary tab above the task card's right corner, still two taps (`Sure? Tap again`, 3 s). On touch it stays 44 px tall.
- While cooking, the minigame card takes the task card's spot at the bottom centre and gets a thin gold cook-timer bar along its bottom edge. The task card and the separate COOKING card are hidden while cooking.
- While waiting for the next customer (after training), the task card shrinks to a slim line (`Customer is walking over`).

## 2026-11-08 — One notice lane for centre-screen messages (HUD clean-up step 1)
- Seven separate centre-screen banners are now one queued notice lane high on the screen (`MidnightGameplay` `NoticeLane`, just under the top stats card). Only one notice shows at a time; up to 4 wait in a queue; tapping a notice skips it.
- Serve result is one notice: `PERFECT   +$48   🔥 ×3` with `95/100 • Food $40 + Party bonus $8` (plus `COMBO ×N LOST` / `RILEY ♥N`) underneath. It replaces the cook's quality notice for the same dish. The old SaleBreakdown receipt and the separate combo pop are gone.
- Also in the lane: cook quality (1.6 s), `PRACTICE COMPLETE`, `FIRST ORDER!`, `🔥 STAMP COLLECTED` + stamp name and coins, `LEVEL UP!` / `LEGEND STAR`, the review (stars, reason, popularity, rush; 5 s), `✓ FIXED` after a repair, `✕ −1 ♥` after a strike, and network errors. Crew signals and `RUSH HOUR Ns` show in the lane when nothing else is queued.
- The HUD event card (RESTORE POWER / DANGER N) moved to the same spot with the same phone scale. A notice covers it briefly, then the disturbance shows again.
- The notice and its detail line size to the wrapped text, so long reviews have no blank gap.
- Notices stay hidden while the shift summary is open. The `MidnightCelebrate` layer from earlier today was removed.

## 2026-11-08 — Combo pop without a box
- At the user's request the `🔥 COMBO ×N` pop no longer has a dark box and gold border. It is gold text (30 px) with a dark outline, so the game scene behind it stays visible.

## 2026-11-08 — Celebration layer above the receipt
- Follow-up: the user still saw celebrations covered on desktop and phone. The combo pill and the stamp/repair pops (`🔥 STAMP COLLECTED`, `✓`, `✕`) now draw on a new `MidnightCelebrate` ScreenGui (DisplayOrder 13), above the sale receipt and quality banner (MidnightGameplay, 12) and below the menus (20+). Its canvas follows the HUD canvas every frame.
- The stamp/repair pop used to slide into the exact spot of the sale receipt. It now appears just below the receipt, has a dark outline, and stays 1.6 s before fading (was 1 s).

## 2026-11-08 — Combo pop no longer hidden; shift summary can be closed
- The `🔥 COMBO ×N` pop now sits in its own gold pill above the centred sale receipt and quality banner (it used to be drawn underneath the receipt, which is on a higher ScreenGui, so players never saw it). It pops in with a short scale bounce and grows to the same readability scale as the receipt on landscape phones.
- The shift summary (`SHIFT COMPLETE` / `SHIFT FAILED` / `SHIFT ENDED`) has a ✕ close button (44 px) and hides by itself after 15 s. Closing it no longer starts a shift; the next shift starts from the golden bell or the `PLAY ANOTHER SHIFT` button as before.

## 2026-11-08 — Fair short-cook timing, station camera, button roles, phone touch targets
- Minigame timing: the Perfect window no longer collapses on fast cooks. Below 1.6 s every window widens by 1.6 / duration (cap ×2.5), so a 0.80 s Kitchen-4 cook keeps ~60–80 ms instead of ~30–40 ms. Default cooks are unchanged. The server and client share one tuning table in `RecipeCatalog.SkillTuning`.
- Camera: inside kitchens the camera keeps 0.9 studs in front of walls, so standing at a station with the camera toward the street no longer shows a white band (the camera was sitting behind the tiled backsplash).
- Buttons: the Kitchen/Upgrade/Mall windows use three roles. Primary is mint, secondary is indigo with white text, and warning is dark with a gold outline (Close shop, Kick, Leave kitchen, Cancel delivery, Overwrite/Confirm).
- Phone: the KITCHEN button, Kitchen-menu tabs and card buttons, music toggle and tutorial Skip are 44 px touch targets. The top-bar captions, rank line and guide text are 12 px or more.
- Wording: `Lv. N` for the kitchen rank everywhere, `♥N` friendship for Riley, `DANGER N` for events, and real plurals instead of `(s)`.
- New QA tool: `tools/ui_audit/` checks one screen for clipping, small text, touch targets, fonts, button roles, overlaps, notch and thumbstick conflicts, and compares desktop with phone runs.

## 2026-11-08 — English-only UI
- Removed the partial Thai localization. On a Thai Roblox locale, the Kitchen menu, Upgrade Desk/Crew prompts and signs, and two visitor HUD lines switched to Thai while the rest of the game stayed English. All player-facing text is now English for every locale, as the project rules require.

## 2026-11-08 — QA quick fixes
- Shift-end title is now `SHIFT COMPLETE 🌙` (was ☀) to match the permanent-night theme.
- The backroom desk prompt reads `UPGRADE DESK` like the guide, task card and window (was `WORK DESK`).
- Kitchen rank uses `Lv. N` everywhere (top bar, progress line, result goal, dish unlocks); Upgrade Desk cards use `Tier N of 3` instead of a second "Level". The stale `8 more orders` placeholder now says 6.
- Tutorial `Skip` is a larger secondary button that needs a second tap (`Sure? Tap again`, 3 s).
- Kitchen Overview `Close shop` during a running shift is a secondary outlined button that needs a second tap (`Tap again to close`, 4 s, survives the auto-refresh); `Open shop` stays primary mint.
- The sale receipt hides the bonus part when the bonus is $0.

## 2026-11-08 — QA/UX consistency review (no code change)
- Source-only review of UI text, fonts, palette, button sizes and the new minigames; followed by a connected Studio Play of the first session. 18 findings and suggested fixes are in TESTING 2026-11-08. No gameplay change.

## 2026-11-07 — Combo label no longer sticks mid-screen
- The gold `COMBO ×N` text in the middle of the HUD stayed on screen for as long as the streak lasted (reported on desktop). It is now a 2.5 s pop each time the combo grows (×2, ×3, …), and it is hidden outside an active shift. The receipt still shows `COMBO ×N` / `COMBO ×N LOST`, and streak music is unchanged.

## 2026-11-07 — Four cooking minigames
- Cooking now has a minigame per dish family instead of one timing bar for everything, still on one F / tap button: TOSS (tap 3 beats), SEAR (tap when the bar turns golden), POUR (hold and release at the fill line) and FOLD (tap two gold marks). Mapping lives in `RecipeCatalog` (`MinigameByShape`, optional per-recipe `Minigame` override).
- Server: `Experience.NewSkill` picks the kind and targets when cooking starts; `Experience.Skill` scores each kind (POUR anchors on the server's own down/up timing and accepts the client's displayed fill within ±0.12); `Experience.FinishSkill` settles partial TOSS/FOLD and an unreleased pour when the cook timer ends. Rewards, combo, Passport and quality thresholds are unchanged.
- Training step 3 still teaches the classic sweep. Each new kind's first try is a no-penalty practice, persisted per player as `SkillSeen`.
- Training button keeps its dish verb (`TAP TOSS`, not `TAP TAP`) — found in follow-up QA.
- Client: the timing card draws each kind (beat rings, sear gradient, pour fill/line, two fold marks) and shows progress such as `1/3`. Minigame inputs no longer go through the shared busy guard. The pour is held by the exact touch/mouse input that started it, so lifting the thumbstick finger does not end it.

## 2026-11-07 — First shift reaches Lv.2
- Neighborhood Favorite (Lv.2) now needs 6 career orders served instead of 8. The youth role-play and the earlier teen playtest both ended their first session at 7 served, one short of Lv.2; 6 leaves a one-order margin for slower young players. Later ranks (25/60/125), promotion rewards (Bank +$200, Coins +50 at Lv.2) and the HUD goal text are unchanged and still derived from `E.Tiers`.
- Existing profiles that already have 6–7 served move to Lv.2 on their next `Prepare`/sync but do not receive the one-time promotion Bank/Coins reward, because the reward only fires when a serve crosses the threshold.

## 2026-11-06 — Youth playtest UX follow-ups (step 5, minigame, refill, plans, phone text)
- Training step 5 no longer contradicts the task card. During a shift the guide says to keep serving and buy an upgrade after the shift. After the shift, if the shop's Cash covers an upgrade, the guide, the task card (`BUY AN UPGRADE`, targeting the backroom desk) and the result button (`GO TO UPGRADE DESK`, which only closes the result) all point at the Upgrade Desk. Otherwise the guide says to earn more Cash and ring the bell. Server state adds a read-only `UpgradeAffordable` attribute; purchases are unchanged.
- On landscape touch, the cooking timing card starts beside a visible training guide instead of covering it.
- The one-time refill lesson no longer starts in the last 30 s of a shift. The task card still says `REFILL FROM BACKROOM`, and a crate already in hand keeps its 2/2 step.
- Kitchen Plan options are disabled with `Change after this shift` while a shift is Playing/Closed, matching the existing server rule. They re-render when the phase changes.
- On landscape touch, the shift result panel (up to 1.35×) and the sale receipt and quality banner (up to 1.35×) scale up around their centres. Desktop is unchanged.

## 2026-11-06 — Phone Stock is a compact drawer
- Landscape touch now shows a 44 px-tall `STOCK • OK/LOW/EMPTY` button instead of keeping the full Stock card beside Order. The status turns gold/red and counts affected unlocked rows without covering the centred Top Stats.
- Activating the button opens the full READY/STORED card in the left lane and temporarily replaces Order; `STOCK • CLOSE` restores Order. Before a shift, the same compact button occupies the empty Order lane.
- The collapsed toggle is the same width as the Order card (112.5 screen px at the tested 750×381 viewport) while retaining its 44.1 px touch height.
- Source/runtime UI only; no Edit scene/model change, Save or Publish.

## 2026-11-06 — Friends cards lead with the kitchen owner
- Reordered each Friends kitchen card so an occupied shop uses `<DisplayName>'s kitchen` as its heading, followed by `Kitchen N • crew/4` and the crew member list. Vacant cards keep `Vacant kitchen` as the heading with their kitchen number and capacity below.

## 2026-11-06 — Gentler early interruption pacing
- The break between interruptions now starts when the previous one ends, and the default gap is 60 s at Lv.1, shrinking 6 s per level to a 30 s floor. Previously Lv.1 could chain events with only ~25 s of calm, costing new players several lives in their first post-training shift.

## 2026-11-06 — Poor dishes break the combo
- A dish cooked with a missed timing press (POOR) still sells but resets the combo, and the sale receipt shows `COMBO ×N LOST` when a streak of 2+ ends. Combo bonus can no longer go negative.

## 2026-11-06 — Phone KITCHEN button hides while carrying
- Fixed a scoping bug that kept the touch KITCHEN button visible on top of the CARRYING card, hiding the held dish. The button now hides while something is carried and returns afterwards, as the 2026-11-05 entry intended.

## 2026-11-06 — Tutorial Upgrade step no longer freezes later shifts
- Customer patience and interruptions stay paused for the Upgrade Desk guide step only during the shift in which training began. A player who skips the desk now gets normal patience, strikes and BLACKOUT/WHISPER/SHADOW events from the next shift onward.
- Guide step 5 now says "Buy an upgrade at the backroom Upgrade Desk to finish training." instead of promising the next guest will wait.

## 2026-11-06 — Youth-perspective playtest recorded (no game change)
- Recorded a single-client sandbox role-play playtest from a 10–18 player perspective (two shifts, phone emulator) with findings in TESTING, HANDOFF and YOUTH_FEEDBACK. No source, scene, Save or Publish change.

## 2026-11-05 — Mobile HUD restored to the desktop visual hierarchy
- Replaced the landscape-touch-only two-column Stock layout with the same one-column READY / STORED card used on desktop. Order and Stock now share the upper-left lane, keep their desktop shapes and scale together for phone readability instead of mixing a tiny Order card with an oversized horizontal Stock card.
- Corrected the desktop active-shift stack: Stock now begins 14.4 screen pixels below Order at the tested 1365×768 viewport instead of overlapping its bottom edge by 8 canvas units.
- Stock remains visible during the first-shift guide so the information hierarchy no longer changes between desktop and phone. The touch layout still reserves the bottom-left and bottom-right zones for Roblox movement controls; Guide and Task keep separate bottom lanes.
- The Carrying card uses the same readable landscape-touch scale as Order. While Carrying is visible, the touch KITCHEN button yields its reserved upper-right lane instead of stacking into the jump-control area.
- Source/runtime UI only; no Edit scene/model change, paid purchase, Save or Publish.

## 2026-11-05 — P3 Passport, strategic kitchen plans and shift music
- Added a persistent Night Market Passport with five icon-led stamps: First Bowl, Perfect Timing, Hot Streak, VIP Night and Night Complete. Each is server-awarded once through `Profiles.Mutate`, grants 20–40 Style Coins and appears in Journey with collected/locked state plus immediate audio/toast feedback.
- Added owner-only Kitchen Plans chosen at the Upgrade Desk between shifts: Balanced; Rush Line (18% faster cooking, 22% faster patience loss); Premium Plates (+15% meal value, 18% slower cooking). The server rejects changes during active or paused shifts and applies all multipliers authoritatively.
- Music now progresses between city idle, active shift, combo streak, final 45 seconds and disturbances while retaining permanent nighttime ambience and the existing mute control.
- Source/profile/runtime UI only; no Edit scene/model change, paid purchase, Save or Publish.
- QA follow-up completed the sandbox Passport through real cook/timing/Serve and the normal successful finish path: 5/5 stamps, duplicate-award guard, Journey/Upgrade mobile layout and all adaptive music states passed. No source behavior changed. One UI follow-up remains: plan buttons look enabled during a shift although server validation rejects switching correctly.

## 2026-11-04 — P1 mobile clarity, rewards and next-shift flow
- Landscape-touch Stock is now a compact two-column, three-row card for all six unlocked dishes. It shifts clear of the bottom-left thumbstick, hides during tutorial steps 1–4 unless a refill is needed, and the empty Carrying card no longer occupies the right side.
- If the player stays more than 10 studs from the current target for eight seconds, a local lightweight `GO HERE` billboard appears above the server-validated target. Existing highlight/task guidance remains; no path parts or persistent scene objects are created.
- Cooking/serve feedback now carries quality score, food/guest value, total reward and combo in one sequence. Customers react with a short quality-based line. The first-order banner returns after the sale breakdown so its +50 Coins and `Friendly Wave` unlock are readable.
- First-order progression now permanently grants the Friendly Wave in addition to 50 Style Coins. Existing/older profiles that reach the pending Upgrade step without the reward receive both through the existing migration-safe tutorial flag.
- The shift result keeps `PLAY ANOTHER SHIFT` as its primary action, debounces repeated presses and starts the next shift directly; the panel names the next level/dish goal or the newly unlocked Friendly Wave/Upgrade step.
- Source/runtime/profile-data only; no Edit scene/model, paid purchase, Save or Publish action.

## 2026-11-04 — P0 first-session recovery and reliable Cook action
- Cook interaction now has a server-validated `InteractCook` route shared by the HUD action and a high-priority E / gamepad binding whenever the current cooking station is actionable. The server still checks kitchen membership, distance, the counter/wall raycast and the unlocked station before calling the existing cooking logic; native proximity prompts remain enabled for touch and normal world interaction.
- A timed-out shift with zero orders now records `ShiftOutcome=NoService`, skips shift-quest and personal-record credit, and shows `SHIFT ENDED • LET'S TRY AGAIN`, retry guidance and a working retry action instead of success celebration. Ordinary wins and five-strike losses keep their distinct results.
- Training's first order is deterministic (the first unlocked dish), customer patience and disturbances remain paused through the guide, and a missed practice timing still becomes Good 70/100. The one-time 50 Style Coin reward now arrives immediately after the first successful serve; older profiles already at the Upgrade step still receive it when finishing training.
- Source/runtime only; no scene/model, paid purchase, Save or Publish change.

## 2026-11-03 — Seated diners no longer face backwards
- Player feedback: a guest sitting down to eat had their body/legs toward the table but their face on the back of the head.
- Cause: `City.move` tweens a `CFrameValue` whose `Changed` handler moves only the invisible root. `Changed` is deferred, so a step queued just before `City.Recruit` cancelled the street walk ran after CustomerFlow had already turned the whole model toward the shop, turning the root back alone. From then on every `PivotTo` kept head, face and torso at that angle (up to 180°) while legs/arms are posed absolutely from the root. The client stops posing the citizen once it leaves `Citizens`, so the server pose became visible; it was most noticeable at the table.
- `City.move` and CustomerFlow `walk` now ignore `Changed` steps from a tween that has been cancelled. A naturally completed tween still applies its final step.
- Source/runtime only; no profile, scene/model, Save or Publish change.

## 2026-11-03 — Locked dish shelves can no longer be taken from
- Player feedback: at the start of a game a player could pick up ingredients from backroom shelves whose dish was still locked.
- `Inventory.Take` (used by both the shelf prompt and the `TakeStock` remote) now refuses a shelf whose dish `UnlockLevel` is above the shop's `MenuLevel`: "<Dish> is locked. Reach menu level N to use these ingredients." No stock moves.
- Courier/mall deliveries at any shelf are unchanged.
- Follow-up feedback: a locked shelf should not show any prompt. Its TakeStock prompt is now disabled (no E / tap button at all) until the dish unlocks; prompts refresh on every shop sync and immediately when `MenuLevel` changes. The "(Locked)" text was dropped; the shelf guide board still shows "UNLOCKS LV. N". The server refusal stays as a backstop. A carried crate is returned at any unlocked shelf.

## 2026-11-03 — Realistic modern shop finish for every theme
- Player request: make the restaurant model look prettier, more modern and closer to a real shop, across every theme, without changing any food models.
- New `ShopFinish` (StyleRenderer, built for the default look, the four legacy Coins/premium themes and all ten StyleCatalog themes from per-theme `StyleCatalog.Finishes` palettes):
  - Inside: tiled/planked/checker kitchen floor, tiled backsplash with a steel pantry shelf (plates, jars, copper pot, bowls, cutting board, sauce bottles), wainscot with chair rail and skirting, wall sconces, two ceiling track-light rails, three pendant lights over the counter.
  - Counter: stone top with a metal edge, clad front (wood battens for Japanese Night, bamboo canes for Bamboo Garden), kick plate and an LED strip under the overhang.
  - Outside: side cladding over the shop and backroom walls with plinth and coping, front end caps, wall lamps, corner planters, roof fascia and soffit, a stone nosing on the raised floor edge.
- Every theme's own props were rebuilt in the same style: noren curtain, chochin lanterns and a shoji panel (Japanese Night); blade signs and neon tubes (Neon Bangkok); shelves, chalkboard, pictures and cafe bulbs (Cozy Cafe); jack-o'-lanterns, cobwebs, bats and portraits (Haunted Kitchen); string lights, wreaths, stockings, garland and a tiered tree (Winter Cafe); checker floor, neon clock, records and DINER signs (Retro Diner); portholes, ship wheel, oars, glass floats and rope (Ocean Breeze); bamboo planters, paper lamps, screen and moss panels (Bamboo Garden); starfield portholes, halo rings, planets, control panel and a roof dish (Space Bistro); flags, jasmine garlands, sign and a silver-bowl water stand (Songkran Splash).
- The awning gained a headbox, folding arms and a front bar. Its stripes and the sign's neon outline now follow the theme (`StyleRenderer.PaintStorefront`, also in the theme preview).
- Back-wall props avoid the menu board and the reputation plaque. An equipped Wall decoration (Open Late sign) moved up to the free right zone, which then clears that zone's theme props.
- Theme LEDs/lamps (`PowerGlow`) go dark during BLACKOUT with the storefront. Pendants are `ShopLight`s. Finish on the right wall hides when the dining expansion removes that wall.
- Food models (`FoodFactory`, station dishes, menu miniatures, station cooking gear) are unchanged. Source/runtime only; no Edit-mode scene asset, profile schema, Save or Publish change.

## 2026-11-03 — L-shaped ingredient pantry keeps the OFFICE doorway clear
- Player feedback: the two right-hand ingredient racks stood directly in front of the six-stud OFFICE doorway, blocking the way to the work desk.
- The stock room is 2 studs deeper (32x13, backroom footprint 32x27). Racks 1–2 now stand along the left wall facing into the room; racks 3–6 line the divider at x −10.5…3, left of the doorway (x 7…13). Each rack is built at one spot and moved with its pick bin, count label and kit visual; ingredient guide boards follow the bin's rotation.
- The fuse box (invisible `FuseBox` prompt part plus its `StationIcon_FuseBox` breaker panel) moves at runtime from the pantry's left wall to the Office's left wall (4 studs past the divider). The receiving bench moves from the left wall to the kitchen wall at x −8.
- Source/runtime only (`ShopService.buildBackroom`, `StyleService.UpdateIngredientGuides`); no profile schema, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Served guests walk away instead of lingering at the stalls
- Player feedback: some guests bought food, then stood in front of the shop doing nothing. Their routine could pick "Checking the food stalls" (standing beside a stall facing the counter), a shop bus stop, or a sidewalk stroll spot in front of the shops.
- During the `CustomerRevisitSeconds` window after a visit, those choices are replaced with the park (or home), so the guest carries the takeaway away; building destinations from their routine stay as they were. Townsfolk who have not just bought still browse the stalls normally.

## 2026-11-02 — Tutorial guide and task card no longer overlap on phones
- Mobile feedback: the first-shift tutorial guide and the bottom task card (e.g. OPEN SHOP) overlapped.
- On landscape touch screens the task card now starts 12 px right of the guide's actual right edge (Position + Size × MobileGuideScale, shared safe-area canvas coordinates), clamped to the right safe edge, instead of a fixed `viewport.X*.4` estimate that the larger stock card had outgrown.
- On landscape touch screens the guide's bottom now sits on the task card's bottom line (canvas y 618), so both share the same bottom margin.
- Client source only; no Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Phone layout: narrower stock card, left cards nearer the edge, KITCHEN aligned
- Mobile feedback: the stock card was too wide, Order/Stock sat too far from the left edge, and the KITCHEN button did not line up with the Carrying card.
- Stock card 238→200 canvas units with tighter columns and 24 px icons; name/count font sizes unchanged.
- `MidnightHUD` now uses `ScreenInsets.None` (DeviceSafeInsets clipped anything moved into the notch margin) and keeps its canvas centred on a `MidnightSafeAreaProbe` ScreenGui, so all other HUD elements keep their safe-area positions. Order/Stock move left by half the side safe margin; Carrying stays 6 px inside the safe area.
- The touch KITCHEN button now reads the CarryingCard's canvas Position/Size/SideCardScale instead of a duplicated formula that used a 16 px margin (the HUD uses 6 px), which had left it 10 px off.
- Client source only; no profile schema, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Readable stock card
- Player feedback: the `DISH STOCK` popup was hard to understand and unreadable on phones (9–12 px text squeezed into "3 ready / 6 back" cells).
- The card is now `STOCK` with READY and STORED column headers, larger dish names (14) and counts (ready 22, stored 17); an empty station turns the count and row red, and an empty backroom turns STORED red.
- Only unlocked dishes get rows; the next locked dish appears as one dim `🔒 Name • Lv.N` line. The card height follows its rows.
- Landscape touch screens scale the card to ~.85 effective size, capped so it stays inside the 640 canvas. `MidnightGameplay` now reads the card's real position/size/scale when moving the tutorial guide beside it.
- Client source only; no profile schema, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Served guests no longer loop back to buy again
- Player feedback: the same customer buying, waiting at the bus stop and coming back looked odd. Removed the returning-guest loop; every takeaway guest now carries the meal off into their own routine.
- `City.Recruit` skips citizens who finished a shop visit within `CustomerRevisitSeconds` (default 240 s) and picks another nearby citizen or a new visitor from the nearest building; a recent guest is used only if nobody else can come. Riley as the named regular is unaffected.
- Replaces the `CustomerReturnWaitSeconds` setting from the entry below. Source/runtime only; no profile schema, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Returning customers wait at the bus stop
- The first eligible solo takeaway guest stays in circulation after buying: they walk from the counter to that kitchen's bus stop, wait about 10–14 seconds, then are preferred for a later order as the same citizen/model instead of immediately resuming a random routine.
- Only one returning guest is held per kitchen. Other guests continue normally, and reviewers, Riley, dinner parties and dine-in guests keep their existing special flow. Closing/ending a shift releases the waiting guest and cleans the runtime folder.
- The wait is server-configurable through `CustomerReturnWaitSeconds` (default 12 seconds). Source/runtime only; no profile schema, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Six independent dish stocks and left-aligned HUD
- Replaced the three shared ingredient pools with six independent, station-backed pools: every unlocked dish now has its own ready and backroom counts. Cooking one dish changes only that dish's stock.
- Existing three-pool saves migrate to stock schema v2 by copying each old pool into both formerly linked menu positions, preserving the player's available supplies rather than deleting or halving them.
- The backroom now builds six compact ingredient shelves, and shelf/cooking prompts, guides, tutorials, Mall cards, courier delivery, NPC Stocker and shortage checks all use dish names instead of requiring A–F memorization. Locked dishes remain visible in the HUD/Mall with their unlock level and cannot be purchased early.
- Order and Dish Stock cards now sit about 6 screen pixels from the left edge instead of 16; Dish Stock presents six named rows.
- Runtime/source-only change; no persisted Edit-mode scene/model asset, Save or Publish change.

## 2026-11-02 — Shared stock clarity
- Replaced the stock HUD's unexplained station letters with the actual unlocked dish names in each shared ingredient group. The card now explicitly says `SHARED INGREDIENT STOCK` and pairs each ready/backroom count with every dish that consumes it.
- Backroom shelf prompts identify their ingredients as shared and list the affected dishes. A completed refill now reports `Shared stock +N for <dish names>` instead of implying that only one cooking station changed.
- Source-only change; no profile schema, stock balance, Edit-mode scene/model, Save or Publish change.

## 2026-11-02 — Clear bus destinations and smooth traffic following
- Travel now lists Midnight Mall first, the player's own stop second, then the remaining kitchens. Kitchen cards identify `YOUR KITCHEN`, the current owner's display name, or `VACANT KITCHEN`, while retaining the Kitchen number for co-op directions; the header also names the current stop.
- Player shuttles no longer alternate hard Tween pause/resume commands when traffic is ahead. They now accelerate, brake and match traffic continuously using bumper clearance, then brake smoothly at the destination.
- Connected single-client Studio verified the Shop 1 Travel menu and a real paid sandbox trip from Shop 1 to Shop 4 with 12 traffic cars. All relevant labels reported `TextFits=true`; after departure the sampled shuttle had no near-zero movement frames and arrived successfully. No game-script errors occurred.
- Source-only change; no Edit-mode scene/model change, Save or Publish.

## 2026-11-02 — Roblox publish v202 and discovery key art
- Explicitly published the connected `Midnight Food Court [TEST]` place (PlaceId 120399989321685 / UniverseId 10772566896) from Edit mode. Studio reported `PublishSuccessful`, `Published new changes` and `Place published`; the quick link identifies the result as place version 202.
- Added a new discovery-focused 512×512 icon and 1920×1080 lead thumbnail under `store/images/`, using the real game screenshots as visual references. Existing screenshot assets were preserved.
- Creator Dashboard upload remains pending because Windows Computer Use stopped when it could not establish the active Chrome URL with enough confidence. Audience/access, maturity answers and listing text were not changed.
- No gameplay source or Edit-mode scene/model asset changed in this session.

## 2026-11-02 — Solid park objects and collision-safe NPC routes
- All substantial park objects now stop players: fountain basin, original/plaza benches, picnic tables, lanterns, tree trunks, bins, rocks and shrubs. Short decorative geometry gets 41 invisible body-height `ParkObstacleCollider` envelopes so an R15 character cannot simply step over it; paths, ground patches, water and flowers remain non-blocking.
- The two street-edge benches that intersected the new loop were moved inward at runtime, and nearby rocks/shrubs/lanterns were repositioned so none of the colliders blocks a walking path.
- Anchored citizen NPCs now enter through the clear east/west park paths and traverse 32 route points along the outer edge of the visible oval. Relaxing park spots also use those route points; leaving/recruited citizens follow the loop back to the nearest side exit instead of tweening through props.
- Source-only/runtime `City.luau` change. No persisted profile, Edit asset, mapping, Save or Publish change.

## 2026-11-01 — Park naturalism pass
- Replaced the park's rigid five-piece rectangular walking loop with a 32-segment, subtly irregular oval ground trail plus a three-segment curved rear connector. Citizen joggers now follow 12 points around the same oval instead of cutting square corners across the lawn.
- Park-only trees now use restrained green, overlapping leaf masses with visible wood branches instead of single giant round/pink/orange crowns; park fairy lights use warm whites while shop tree styling is unchanged.
- Added nine subtle worn-ground patches, eight small rocks and six low paired shrub groups. Rear grove trees and a bin were moved clear of the new trail after runtime overlap scans.
- Runtime/source-only `City.luau` change: fountain, permanent-night atmosphere, park size and persistence behavior are unchanged. No maintained Edit asset, mapping, Save or Publish change.

## 2026-11-01 — Player feedback: stable market glass, fully lit clinic, larger park
- Corner Market: the four original lower `Window` parts are hidden at runtime where the new wide storefront replaces them. The two visible storefront panels are now separated Glass surfaces with their own warm display light; shelves/mullions sit forward of the glass. This removes the coplanar old/new faces that flickered black/cream while walking past.
- City Clinic: all 20 front and side patient-facing windows now stay lit at night instead of inheriting the generic one-in-nine dark-window pattern.
- Park: the runtime lawn grows from 75×75 to 128×131.5 studs while preserving its existing street edge and stopping at the playable city boundary. A cobblestone walking loop/rear connector, five additional lanterns, eight grove trees, two picnic tables and three bins fill the added lawn; the fountain and original permanent-night atmosphere remain unchanged.
- Source-only/runtime changes in `City.luau`; no maintained Edit asset, mapping, gameplay validation, persistence, Save or Publish change.

## 2026-11-01 — Player feedback: cooking timing, contextual travel, stock progression and smooth staff
- Cooking timing now completes one full left→right→left sweep during the existing cook duration. The client reports and the server independently validates the same triangular marker position, preserving the bounded anti-stale/spoof tolerance and Perfect/Good/Fair/Poor scoring.
- Travel destinations no longer appear under More. The existing BUS-stop prompt opens the contextual destination page; walking away closes it. MIDNIGHT MALL • SUPPLIES is first and visually identified as the ingredient destination.
- The mall BUS stop gets a runtime warm lamp, ground light and `BUS • MALL / SUPPLIES` sign without changing Edit assets or putting a collider in the bus road.
- The left HUD card is now explicitly `INGREDIENT STOCK`, labels station/backroom, and uses `N ready / N stored` instead of an unexplained number pair.
- Added Stock Storage levels 1–3 ($240 base scaling): each level adds +3 front capacity and +2 kits to every purchased mall crate. Legacy profiles with no `Stock` field safely read as level 0.
- Added NPC Stocker ($400): while the shop is playing, every eight seconds it moves up to three real kits from the backroom into the lowest proportional front pool; it never creates stock. Added a fourth employee visual/status.
- Employee visuals retain server-authoritative roots but locally interpolate visible parts every rendered frame, removing the visible quarter-second shop-loop steps.
- Source-only/runtime changes. No maintained Edit asset, Save or Publish.

## 2026-11-01 — Fountain off the road, grand fountain plaza in the park
- User report: a round blue model in front of the mall was blocking the road. It was the scene's park `Fountain` + `Water` (445, −31), sitting in MainStreet's westbound lane (road Z −47.5…−22.5); cars had to swerve around it.
- `City.luau` `dressPark` (runtime) moves it into the open lawn behind the park's tree rows (445, 22) and turns it into a fountain plaza: three-tier marble centrepiece (plinth, lower and upper bowls with gold trim, glowing crown finial), 28-segment marble basin wall with capstones, dark tiled floor (the reused `Fountain` part) and glassy pool (`Water`) lit by 12 underwater lights and coins on the bottom. Water: translucent glowing stream geometry (crown jet column with six falling arcs, see-through curtains over both bowl lips, eight parabolic jets from gold rim nozzles) plus soft spray particles and light mist; the bowl water sits just above each lip so the bowls read full. Paved cobblestone plaza with inlay, curbed paths to the park's east/west edges, six lantern posts, four benches facing the water, flower/shrub ring.
- `Transit.luau`: removed the fountain lane swerve (`PLAZA_*`); cars stay in their lanes along the whole street.
- Citizens: park standing spots keep `Fountain.Size.Z/2+5.5` clear of the basin and avoid the plaza benches/lanterns; the jogging loop's back straight runs behind the plaza (was through the basin).
- Edit scene assets unchanged (the fountain is still at −31 in `assets/`; moved at runtime).

## 2026-11-01 — Landmark buildings get their own look
- User request: give the town's landmark buildings a model that fits what each place is. All five shared the same 60x27x25 box from the scene.
- `City.luau` `dressBuilding` now has a per-landmark `looks` table (facade colour/material, roof colour, window light palette, which generic roof items/door awning fit) and builds a signature silhouette at runtime:
  - APARTMENTS: brick walk-up with upper-floor balconies and railings, zigzag fire escape on the east wall, setback brick penthouse, rooftop garden planters and string lights.
  - CORNER MARKET: cream facade, wide lit storefront glass with stocked shelves either side of the door, green-and-white striped awning across the frontage, rooftop `FRESH • 24/7` billboard and a giant apple.
  - CITY CLINIC: white facade with a teal band and cool window light, `EMERGENCY` entrance canopy on two pillars, rooftop helipad with pad lights, lit green rooftop cross, ambulance parked beside the building.
  - LATE SHIFT OFFICE: blue glass curtain wall with metal fins, a 32-stud setback glass tower with a lit window grid, `LATE SHIFT CO.` logo, neon crown, spire and red beacon.
  - BUS TERMINAL: sandstone station with a copper barrel-vault roof (ribs, skylight ridge, glowing ends), clock tower showing 11:59/midnight with a stepped copper cap, long bus-bay canopy on posts with `BAY 1–3` signs.
- MIDNIGHT MALL (follow-up request): exterior landmark in `dressMall` — indigo parapet and side cladding with neon roof edges and sign trim, lit entrance portal (pillars + `ENTRANCE • OPEN 24H` header), vertical `SALE`/`FRESH`/`SNACK`/`24H` banners beside the display windows, and a glass atrium tower over the entrance with a glowing crescent-moon logo. Fixed: the scene `MallSign` only had its `MIDNIGHT MALL / SUPPLIES` text on the inside face; a runtime `StreetFace` copy now shows it to the street. Everything stays flat on the facade or above Y 15 because the bus loop road (`MallBusRoad`, Z −76…−64) runs 1.5 studs in front of the wall.
- Door, sign, window, citizen route points and existing props are unchanged; new parts are non-colliding except ground-level pillars/posts/ambulance, all kept behind the sidewalk (Z ≤ −58). Source-only runtime change; no Edit scene asset changed.

## 2026-10-31 — Living town: citizen routines, customers from the street, traffic
- Player feedback: town NPCs should have their own routines; customers should not pop in at the counter and vanish after buying, but come from and return to their routines; cars should drive on the roads.
- Citizens (`City.luau`): 24 named townsfolk plus Riley, each with one of 8 roles (Night Shift Worker, Nurse, Student, Jogger, Shop Clerk, Commuter, Night Owl, Retiree). Each role has hour blocks on `SimulationHour` (one hour per real minute from 23:00) listing the stops it picks from: building interiors entered through their doors (Apartments = Home, Corner Market, City Clinic, Late Shift Office, Bus Terminal, Mall), food-stall browsing beside each shop, shop bus stops, park spots, park jogging laps and sidewalk strolls. Routes follow the sidewalks and cross MainStreet only at the four zebra crossings. Citizens now use the detailed customer body; the server still replicates only the route root while walking.
- Customers (`CustomerFlow.luau`): each guest is a citizen recruited by `City.Recruit` (shortest walk; Riley in person for Regular visits when within 100 studs, otherwise a guest borrows Riley's look for the visit). They walk over from wherever they were (out of a building door if inside). While one guest orders, the next citizen walks over and waits to the side (`WaitingLine`). Party friends each walk in from their own part of town. Takeaway guests carry the meal in hand to their next stop; diners walk out around the tables. All are handed back with `City.Release` and carry on with their routine. If nobody is within 70 studs, a visitor walks out of the nearest building and later goes home and disappears indoors.
- Closing the shop also releases the guest in line (`CustomerFlow.ReleaseLine` from `ShopService.CloseShop`); shop billboards (closed notice/reply) are removed when a guest returns to town.
- Traffic (`Transit.luau` + `MidnightGameplay`): 12 runtime cars (sedan, hatchback, taxi, van) loop along MainStreet and the outskirts and turn around far out in the haze. They have headlights with beams, tail lights and rolling wheels, keep their lane, swerve around the park fountain, queue behind other cars and shuttles, and stop for pedestrians and players on the road (zebra crossings get right of way). The server moves only each car root; clients smooth it. The `Bus Arrival` city event now sends a bus through traffic that stops at the Bus Terminal for 8 s (the old event bus moved only its invisible root). Eastbound player shuttles now use the eastbound lane and wait up to 6 s for a car ahead.
- No walking through cars: pedestrians (citizens and guests) wait at the curb until no car is on the zebra crossing and every approaching car can still stop (`City.WaitToCross`, `City.CrossingClear` installed by Transit); once someone is on the road, cars yield. Each client adds an invisible solid `CarHitbox` that follows the drawn car (size from the car's `HitboxSize`/`HitboxY` attributes), so the player's own character bumps into cars instead of passing through.
- New optional `Catalog` key: `TrafficCars` (default 12). Source-only runtime change; no Edit scene asset changed.

## 2026-10-31 — Player feedback: restock lesson, co-op inheritance, OPEN/CLOSED sign
- First-run restock lesson: when an owner who has never stored a mall delivery has a kit with no front or backroom stock, the bottom-left guide walks through `BUY SUPPLIES 1/3` (take the BUS at the glowing stop), `2/3` (buy that kit at the glowing supply counter, shown within 40 studs of it) and `3/3` (store the crates at a glowing backroom shelf). Storing the first delivery sets the persisted `RestockTaught` flag; the refill lesson keeps priority while backroom stock remains. No Skip button, like the refill lesson.
- Co-op inheritance: when an owner leaves (or joins another kitchen) and a crew member inherits, the heir now keeps running the departed owner's kitchen — Cash, career level, upgrades, staff, stock, decor and kitchen look (Theme/StaffStyle/ShopEffect/TeamStyle) — instead of switching to the heir's own starter shop. `Profiles.SetCustody` holds a session-only copy; `Profiles.Get/Mutate` route the Shop table and kitchen look to it, so the heir's own saved shop and look are never overwritten. Personal Coins/Gems/stats still go to the heir's profile. Custody passes to the next heir or is discarded when the kitchen is vacated; Save/Load design is refused in an inherited kitchen. Verified in a 2-player Studio Local Server.
- OPEN/CLOSED sign: the sign called `ToggleShop` for whoever pressed it, so a visitor at another kitchen's sign opened/closed their own shop. It now only works for that kitchen's owner; others get `Only <Owner> can open or close this kitchen` (or `This kitchen has no owner`).

## 2026-10-31 — City backdrop around the town
- Player feedback: the map felt like a floating island with an empty grey void past the town. `City.luau` now builds an `Outskirts` model at runtime (`buildOutskirts`, called first in `City.Start`): dark concrete ground at grass height out to the baseplate edge (players no longer step down onto grey baseplate), MainStreet with sidewalks, lane marks and street lamps continuing to the horizon on both ends (12 nearest lamps have real PointLights), a collidable street-front ring of mid-rise blocks just past the grass, a taller second ring, and ~70 hazy skyline towers up to ~800 studs out with lit window rows, a few neon signs and red roof beacons.
- Deterministic (seeded) layout; road corridor kept clear; no shadows/touch/queries on decor; `ModelStreamingMode=Persistent` so StreamingEnabled still sends the far skyline. ~1,430 parts (853 window strips). No Edit-mode scene asset changed.

## 2026-10-31 — Store listing and images
- Added store/STORE_LISTING.md (name, 936-character English description, genre/devices, Maturity questionnaire notes, update note) and store/images/ (512×512 icon + four 1920×1080 thumbnails captured in Studio Play). No game source or asset change; nothing entered into the Creator Dashboard.

## 2026-10-31 — Release preflight for the next TEST publish
- Added docs/RELEASE_CHECKLIST.md: unpublished changes since v133, preflight results, Studio publish steps, post-publish live checks and pre-public-launch items. No game source or asset change.

## 2026-10-31 — Dine-in guests at the Dining Area
- When a shop owns the Dining Area upgrade, a served solo guest (not a Dinner Party) has a 40% chance (`DineInChance` config, fallback 0.4) to carry the meal to a free `DiningSeat` instead of leaving with a takeaway bag. They walk around the table, sit facing it with the dish on the table, eat for 10–16 s with a hand-to-mouth motion, then walk back to the street and despawn.
- Diners move to a `DiningGuests` folder and stop being `shop.Customer`, so the next guest arrives after the normal spacing while they eat; one guest per seat. Closing/out-of-stock departures and parties keep the takeaway behaviour. Diners are removed when the shop is released or has no Dining Area. Score, cash and order flow unchanged.
- Dinner Parties can dine too: when the last party member is served, the whole party (2–3 guests) has a 50% chance (`PartyDineInChance`, fallback 0.5) to sit together if enough seats are free, filling a whole table first and putting a third guest at the next table. Each guest eats their own dish (`MealFood` remembered from their takeaway); a member whose order was unavailable sits with friends without a plate. Otherwise the party still leaves together with takeaways.

## 2026-10-31 — Player feedback: sign, co-op refill, climbing, discard, return ingredients
- OPEN/CLOSED sign no longer sits beside the Radio: `Inventory.Bind` moves it at runtime from the counter (2.5 studs from the Radio) onto the left front post, facing the street (7.1 studs away), hides the old counter sign feet, and makes its Toggle prompt a 0.6 s hold with 6-stud reach. Edit-mode scene asset unchanged.
- Station refill while carrying ingredients works again for owner and crew: the HUD's "only the actionable station" filter disabled every Cook prompt while `SupplyFood` was set, so a picked-up crate could never be put into its station. The matching station is now enabled while carrying backroom ingredients, whether the shop is open or closed.
- Counter climbing: every spawned character gets `Humanoid.AutoJumpEnabled=false` and the Climbing state disabled (the map has no ladders/trusses), in addition to `Player.AutoJumpEnabled=false`.
- Wrong dish: the CARRYING card shows a 🗑 button while holding a dish; first tap arms it (`Tap again to discard`, 2.5 s), second tap sends `DiscardHeld`. The server clears the held dish without refund or strike.
- Wrong ingredients: any backroom shelf takes the carried crate back into its own backroom pool. At the same shelf the prompt reads `Return ingredients`; at another shelf `Swap ingredients` returns it and picks up that shelf's ingredients in one action.

## 2026-10-31 — Trees off roads/sidewalks, aligned street lights
- Trees no longer grow out of the street or sidewalk. The park's front row (scene asset at Z −25) sat on MainStreet and every shop's front tree pair (Z −14) stood on the ShopSidewalk edge with bushes on the walkway. `City.DressTrees` now finds the nearest spot clear of Asphalt roads, `*Sidewalk`/`*Walkway` parts (trunk 3.5 studs past the edge) and park benches (4 studs) before adding bushes, and keeps each moved row straight: shop front rows now stand at Z −10, the park front row at Z −6 behind the benches.
- Street lights line up: each shop's `StreetPole`/`StreetLight` (Z −19) moves onto the city lamp curb line (Z −22) via new `City.AlignStreetLights`, called from shop setup; city lamps closer than 8 studs to a shop light (X −25, 200, 245) are removed so poles never stand side by side.
- Runtime-only changes: the Edit-mode scene assets keep the original positions.

## 2026-10-31 — SHOP window matches the Kitchen menu
- SHOP now uses the Kitchen menu layout: `SHOP` title + tagline, one 44-unit header row with `‹ Kitchen`, symbol wallet boxes (`★` Style Coins, `◆` Premium Gems; only the relevant ones per tab) and a 44×44 close button, emoji icon side tabs (👕 🎁 💎 🎨 👔 ✨ 🏮) with the same selected/Packs/GET GEMS colors, and a section heading + one-line description above the cards.
- `Back to Kitchen` moved from the bottom-left corner into the header as `‹ Kitchen`. The secondary `Preview` button now has a visible lighter fill instead of matching the card color.
- Phone layout follows the Kitchen phone bar (`Shop · My Look` heading after Roblox's buttons, back, wallets, close; text-only tabs).

## 2026-10-31 — Kitchen menu icons and header alignment
- Replaced the hand-drawn rectangle icons in the Kitchen menu (side tabs, tiles, Mall kit cards) with centered emoji on soft tinted badges (🏠 🤝 🍳 ✅ 🛍️ 💎 ⋯ 🍜 💾 ⭐ …). Side-tab icons are larger (0.8 scale) and evenly inset.
- Desktop header row now uses one control height: Emote button, wallet boxes and the close button are all 44 units tall on the same row with 8-unit gaps (close became a 44×44 square instead of 32×34). Phone wallets are also 44 tall to match.
- Quests wording: `Login streak • Day 1 of 7` and `Done 0 of 2 • Reward: 80 Style Coins` instead of `Day 1/7` / `0 / 2 • 80 Style Coins`.

## 2026-10-31 — Emote shortcut and symbol wallets
- Kitchen menu Emote button now explains itself: with nothing equipped it reads `♪ Get emote` and opens SHOP → My Look; with an emote equipped it reads `▶ Wave` / `▶ Dance`, closes the menu first so the player can watch, then performs it through the existing server `Emote` command.
- Kitchen menu balances drop the small corner captions: each box is a centered colored symbol badge plus the amount (`$` Cash, `★` Style Coins, `◆` Premium Gems). Upgrade Desk and Mall headers show `$100` instead of `Cash: $100`; Kitchen menu buttons and rewards drop the redundant word (`Need $250`, `Hire • $300`, `+$60 once per goal`, `+$15 per repair`). On desktop the Emote button is vertically centered on the wallet box.
- Phone: Kitchen heading and SHOP title/Back button start to the right of Roblox's own top-left buttons (`GuiService.TopbarInset`), so they are no longer hidden.

## 2026-10-31 — Top bar clarity and modern UI style pass
- Rebuilt the top-center stats card as three equal columns with captions — **TIME LEFT**, **CASH**, **LIVES** — separated by thin dividers, with the same 14-unit padding on both edges. Hearts no longer carry a trailing space that pushed them off-center.
- The level row now says what it means: `LEVEL 1` on the left and `8 more orders to Level 2 ›` on the right (Legend levels: `N more orders to the next ★`, or `All Legend Stars earned`) instead of a bare `0 / 8`. Tapping it still opens Journey.
- Shared modern style across HUD, gameplay popups, Kitchen/Upgrade/Mall windows and SHOP: one indigo night palette, Roblox Builder Sans font (replacing Gotham), larger rounded corners and a soft light outline on windows/cards. The unthemed shop's HUD cards follow this palette; purchased menu themes keep their own colors/fonts.
- Phone follow-up: removed other bare fractions players could misread — Upgrade cards say `Level 0 of 3`, Mall says `Front 3 of 6` / `Carrying 0 of 8 crates`, Quests say `2 of 5 done this shift`, the Kitchen supplies tile says `Noodles: 3 ready, 6 in back`, the HUD stock card header is `READY • IN BACK` with `3 • 6` rows, the order card shows `SET 1 OF 2` / `PARTY 1 OF 3`, and tutorial titles read `STEP 1 OF 5 • …`. Top-bar captions and level row text were enlarged slightly for phones.
- Presentation-only client change; no remote, server validation or profile data changed.

## 2026-10-31 — Kitchen Cash display name shortened to Cash
- Renamed the player-facing **Kitchen Cash** label to **Cash** across the HUD, Kitchen/Upgrade/Mall/Save UI, reward and role messages, and server purchase feedback.
- This is presentation-only: the shop balance remains `Shop.Bank`, while Style Coins and Premium Gems remain separate balances. No profile migration or persisted-value change is required.

## 2026-10-31 — Realistic menu pricing and lower starting cash
- Replaced the single 35-Cash base reward with per-recipe night-market prices across all 67 recipes: 45–180 Kitchen Cash depending on the dish. Menu boards now show the listed price; combo, timing, rank, popularity, featured-dish, customer and role bonuses still apply.
- Set meals now start from the actual sum of their main and drink prices instead of a flat 2.2× multiplier.
- Reduced a fresh shop's starting Kitchen Cash from 500 to 100. Existing persisted Save Slot balances are not rewritten.

## 2026-10-31 — Mobile HUD, station prompts and photo point feedback
- Idle cooking stations no longer expose E/touch prompt icons; only the station that can advance the player's current task is enabled locally, with the existing wall and server validation retained.
- Removed the top customer-type popup and customer persona billboard. On touch screens the task card returns to bottom center whenever the tutorial/refill guide is hidden, and KITCHEN now sits directly below CARRYING at the same width.
- Moved each runtime PhotoSpot to the left side of its shop, opposite the right-side Dining Area expansion, so Dining levels 1–3 do not cover it.

## 2026-10-31 — Removed unstable `NEXT V` waypoint
- Removed the intermediate pathfinding waypoint after player feedback that it appeared unpredictably.
- Navigation now highlights only the real task object with a stable mint fill and white outline; the existing task card continues to name the destination.

## 2026-10-31 — Clear waypoint navigation and wall-safe cooking prompts
- Replaced the dense pulsing gold-dot route with one floating mint waypoint that follows the same reachable path and advances as the player walks.
- Cooking station prompts now use matching client/server obstruction raycasts: station equipment is allowed, while the stock-room wall and other solid barriers hide the prompt locally and reject the interaction on the server.

## 2026-10-31 — Release candidate published to TEST
- Published `Midnight Food Court [TEST]` PlaceId 120399989321685 / UniverseId 10772566896 as Roblox place version 133 after explicit user approval. Audience/access settings were unchanged.
- A fresh Roblox Player joined a new deployed server for the exact place/universe successfully. This was a join/load smoke only; real-phone performance, deeper live gameplay and paid receipt/pass fulfillment remain pending. No Robux was spent.

## 2026-10-30 — Optional ConfigService fallbacks no longer spam the server log
- `Catalog.Get` now stores a missing optional config as an explicit `false` sentinel instead of the Lua `condition and false or value` idiom, which evaluates back to `nil`. Missing keys are looked up once per server rather than every caller tick; configured keys retain `GetValueChangedSignal` and real-time snapshot refresh behavior.

## 2026-10-30 — Sync bridge ignores late Studio load noise until the scene is stable
- The Studio bridge now remains in `warming-up` until Edit mode has been quiet for eight seconds. Load-time property events extend the warm-up instead of permanently setting `SceneDirty`; after the guard arms, any Edit scene/property change still sets `SceneDirty` exactly as before. This fixes repeated false commit blocks immediately after opening an unchanged place.

## 2026-10-29 — Mobile interruption prompts no longer stick on screen
- The world prompts for FuseBox, Radio and Ward are now disabled unless the matching BLACKOUT, WHISPER or SHADOW interruption is active during a shift. This prevents the native mobile `Banish Shadow` button (and the other repair buttons) from appearing while no matching event exists; desktop interaction validation remains unchanged.

## 2026-10-29 — Mobile characters stop at counters and cooking stations
- `MidnightGameplay` disables Roblox player auto-jump. Walking into collidable counters, cooking stations or similar shop fixtures now stops the character instead of automatically jumping/climbing onto them; the normal touch Jump button remains available for deliberate jumps.

## 2026-10-29 — Feedback pass: clearer currency, escalating events, records and guide routing
- Currency presentation now calls the three existing balances **Kitchen Cash** (run/upgrade the current kitchen), **Style Coins** (travel and ordinary cosmetics) and **Premium Gems** (optional special cosmetics/save unlock). Kitchen only shows the balance relevant to the current tab; SHOP shows contextual balances. The Upgrade Desk no longer advertises the one-way Coins-to-Bank conversion. Profile field names and ownership are unchanged, so this is migration-free.
- Restaurant interruptions use a shuffled bag with no adjacent repeat instead of the fixed BLACKOUT → WHISPER → SHADOW sequence. Lv.1 uses BLACKOUT/WHISPER; Lv.2+ adds SHADOW. Higher levels shorten the configurable interval down to a configurable minimum and deepen/quicken SHADOW lighting; the HUD shows `THREAT Lv.N`. New balance keys use the existing ConfigService-backed Catalog.
- Journey rankings now include global Best Shift, global Fastest 5 Orders and corresponding Friends boards. Completed shifts persist the best served count and fastest first five orders in `Stats`; OrderedDataStores publish both records. Friend scores load asynchronously and are capped by configurable `FriendLeaderboardLimit` (20 default). Shift Complete shows personal records.
- The gold task trail now recomputes the shortest reachable access route around wall/counter targets, projects every dot to the floor and keeps the final access point visible. HUD changes its shop reference when `ShopId` changes, fixing trails/highlights that could continue pointing at a previous crew's kitchen.

## 2026-10-29 — Mesh wearables replace part-built cosmetics
- User feedback: the part-built hats/glasses/back items looked cheap. All wearables now use textured meshes made with Studio's AI `generate_mesh` (assets published to the user's inventory; IDs in `Catalog.Items[].Mesh`). `StyleRenderer.Wearable` builds one Part + FileMesh `SpecialMesh` from {mesh, texture, native size, scale, offset, turn, optional glow}; wings get a lavender PointLight.
- Items: Night Shift Cap 150, Cozy Beanie 200, Tall Chef Hat 300, Cat Ear Headband 400 (with bell), Round Glasses 150, Star Shades 450, Delivery Backpack 350, Neon Wings 1200, plus new **Ramen Bowl Hat** 600 and **Boba Tea Backpack** 500. Neon Shades renamed Star Shades. Wearables list before the older Chef Whites / Night Crew uniforms and sparkles in My Look.
- My Look thumbnails frame each item at a distance based on its size.

## 2026-10-28 — My Look (Coins cosmetics) and visible co-op
- SHOP opens on a new **My Look** tab for the player's own character: existing Coins uniforms, sparkle effects and emotes (previously at the bottom of Outfits/Effects) plus nine new Coins wearables — Night Shift Cap 150, Cozy Beanie 200, Tall Chef Hat 300, Cat Ear Headband 400, Gold Crown 900, Round Glasses 150, Neon Shades 450, Delivery Backpack 350, Neon Wings 1200 (legacy `Catalog.Items`, kinds Hat/Glasses/Back; prices overridable via `Midnight_Price_<id>`). Executive Chef (Gems) also moved here. Outfits tab renamed **Staff & Crew**.
- `StyleRenderer.Wearable` builds the wearables from parts; `ShopService.characterLook` welds them to the head/torso on equip and respawn. A Midnight hat hides the avatar's own hat accessories; cap/beanie/chef hat also hide hair, ears/crown are lifted above the hair. Unequip restores the original transparency. New `Equipped` keys Hat/Glasses/Back (default ""). Buy/Equip use the existing server-validated `Buy`/`Equip` commands through Profiles.Mutate.
- Cards show the Coins price badge (was "PREMIUM PACK") and a close-up mannequin thumbnail.
- Kitchen menu: **Friends** tab (the Co-op crew list) is back in the main navigation, and Overview starts with a **Play with friends** tile (crew size, how many kitchens are hiring, Invite friends via SocialService, Find a crew). The Co-op tab also starts with the invite tile.

## 2026-10-28 — Teen feedback: guide trail, tutorial text, awning view
- MidnightCityHUD: a local floor trail of pulsing gold dots follows a PathfindingService route from the player to the current task target (fuse box, radio, stations, shelves, bell, counter, bus stop) whenever it is more than 10 studs away. Targets on walls/counters route to the floor beside them, so the BLACKOUT trail leads through the backroom doorway to the fuse box. Recomputed when the target changes, the player moves 3 studs or every 2 s; up to 28 dots (~70 studs); hidden when the HUD is off.
- MidnightGameplay: the first-shift guide is 12 px taller and its instruction auto-shrinks (13 → min 9 px) instead of clipping; step 3 now reads "Press F or tap the action button when the white marker is in the gold zone. Practice only: you cannot fail."
- MidnightGameplay: the storefront awning also fades locally while the camera is inside the shop footprint, so the valance no longer hides guests at the counter.

## 2026-10-28 — Compact phone menus
- On touch landscape screens (height < 600) the Kitchen menu, SHOP, Upgrade Desk and Mall supply windows use one slim top bar and short two-column cards (Kitchen/SHOP), two-column upgrade cards and three-column mall cards, so 3–4 cards are visible at once instead of less than one. Previously a single 214–300 px card was taller than the visible area.
- Kitchen: the tab heading replaces the title in the top bar (subtitle hidden), narrower tab list, 152 px cards; long titles, descriptions and button labels auto-shrink (UITextSizeConstraint, min 9 px). SHOP: Back to Kitchen / Photo mode move into the top bar, 196 px cards with a 70 px preview.
- Desktop and non-touch narrow layouts are unchanged.

## 2026-10-28 — Mobile bell fix; Save Slot now Gems and gates shop progress
- MidnightCityHUD: on touch devices every shop prompt uses Roblox's Default (tappable) style instead of the invisible Custom style, so phones get an on-screen button at the golden bell and stations; desktop/gamepad keep the Custom style. The task-card hint reads "Tap here or the button" on touch.
- ShopSaves: without a Save Slot, each join resets Coins, shop Bank, upgrades, employees, stock, career level/served counts, Riley visits, regular favorites, last review and house-special slot to starter values. Gems, owned items, receipts, equipped looks, placed decorations, the saved design slot, quests/login, tutorial and settings always persist. The reset is skipped if pass ownership cannot be confirmed (lookup failure with no cache).
- Save Slot is unlocked permanently for 150 Gems (`MonetizationConfig.ShopSaveGems`, new `SaveBuyGems` command, server-validated through Profiles.Mutate, no double charge). Owners keep automatic progress persistence between visits. The Robux pass button is removed; earlier pass buyers still have access.
- Kitchen > Save / Load design shows the Gems price, "Need N Gems" when short, and a "Fresh start each visit" explanation for players without the slot.

## 2026-10-28 — Teen-playtest fixes: events, upgrade step, Upgrade window
- ShopService no longer starts interruptions during the whole guide (step 5 Upgrade Desk included; previously only steps 1–4) or in the final EventSeconds+10 seconds of a shift, so a late SHADOW can no longer block serving and void the held dish at shift end.
- Guide step 5 text now reads "Buy an upgrade at the backroom Upgrade Desk. Your next guest waits for you." (patience was already frozen; events no longer cost hearts there).
- MidnightManagement: Escape closes the Upgrade/Mall window even though Roblox marks Escape as processed; the Roblox menu opening also closes them; the Upgrade window closes when the player is more than 14 studs from their shop's desk.

## 2026-10-28 — Teen-perspective playtest (no game change)
- Recorded a heuristic 15–18 playtest in TESTING.md. No source, assets or behavior changed.

## 2026-10-28 — Smooth ambient-citizen walking
- Ambient citizens now animate locally every rendered frame instead of stepping at 20 Hz. Framerate-independent damping smooths replicated route position, facing, walk speed and walk/idle blending while retaining the existing opposite arm/leg swing, body bob, breathing and idle head look.
- `City` now replicates only each citizen's invisible authoritative route root; visible anchored body parts are posed from `CitizenRest` on each client, removing the server/client CFrame fight that caused arm and leg snapping. Routes, schedules and permanent nighttime behavior are unchanged.

## 2026-10-28 — More detailed food-court customers
- Runtime customer models now have skin-tone hands, shoes, collars, outfit accents, four deterministic hair variations and fuller faces (brows, eye shine, nose, smile and skin-adaptive blush). Caps gain a brim and casual outfits vary between a chest stripe and pocket.
- Hands and shoes follow the existing arm/leg walking swing. All added parts remain anchored runtime decoration with collision, touch and query disabled; customer flow, order logic and special-guest behavior are unchanged.

## 2026-10-28 — Commit d00c8b1
- Committed all Studio-synced scripts, reviewed MidnightShops asset, docs and `tools/review_scene.py` (hook bypassed with user approval after a passing check). No game changes.

## 2026-10-27 — Sync audit only
- No game source or asset changes. Scripts synced (29); full 33-asset scene export 0 differences; SceneDirty still awaiting user acknowledgement. See TESTING.md.

## 2026-10-27 — QA only: Waiter role bonus, kick block expiry
- No game source or asset changes. Waiter role adds 10% (49→53) and a non-Waiter gets none; a kicked player can rejoin after the 5-minute block. See TESTING.md.

## 2026-10-27 — QA only: NPC workers, crew roles, full shop, lock/kick
- No game source or asset changes. Local Server multi-client tests of hiring, NPC Chef/Waiter/Technician running a shift alone, crew Chef/Technician role perks, fifth player vs full shop, Leave/Lock/Kick and the 5-minute rejoin block. See TESTING.md.

## 2026-10-27 — QA only: 4-player crew, NPC Chef + crew lock, owner disconnect
- No game source or asset changes. 4-player Local Server: full crew race (Won, 28 served, 0 strikes), NPC Chef cooperates with the lock (no duplicates, players pick up the chef dish without using stock), owner disconnect hands the shop to the earliest crew member. See TESTING.md.

## 2026-10-27 — Crew cooking lock
- ShopService `cook()`: while one crew member is cooking or holding the current order's dish, other members cannot start the same dish (English notice "<Name> is already making <Dish> for this order"; no stock consumed). Prevents duplicate dishes that later became wrong-dish strikes. Cooking other dishes ahead is unchanged.

## 2026-10-27 — QA only: 2-player Local Server
- No game source or asset changes. Two owners played their own shops at the same time; crew join, owner-only checks, crew cooking, PassMeal and held-dish visibility tested. See TESTING.md.

## 2026-10-27 — QA only: Lv.4 shop and other themes
- No game source or asset changes. Single-client sandbox Play tests of a Lv.4 shop (all six stations A–F cooked and served with game-spawned orders) and of the Cozy Cafe, Japanese Night and Space Bistro themes. See TESTING.md.

## 2026-10-27 — Shelf signs above the racks; menu board in station order
- StyleService `UpdateIngredientGuides`: the backroom shelf signs (`StockGuide_1..3`, e.g. "A + D / PREP" with dish names) now sit on top of each rack, centred over it (bin position + (0, 6.15, 0); bottom ~0.3 stud above the rack posts) instead of hanging in front of the upper shelf, so the ingredient crates/sacks/jars are no longer covered. Bin ProximityPrompts unchanged.
- ShopService `buildBackroom`: the INGREDIENTS header on the divider wall is raised from y 8 to y 10.6 (just under the backroom roof) so it stays readable above the moved signs.
- StyleRenderer `BuildMenu`: MIDNIGHT MENU cards are mirrored to match the physical station line seen from the dining side (F E D C B A, Station A on the right). At Lv.1 the row reads Thai Tea, Fried Rice, Noodles (C, B, A); once D–F unlock they take the upper row (F E D) and A–C move to the lower row, so the board reads F→A left to right. Column/row now follow each dish's `CookingSlot`. Stations, prompts, tutorial and HUD unchanged.

## 2026-10-27 — Gap between guide and task card on phones
- MidnightCityHUD: the landscape-touch task card now starts 24 px (was 8) past the left-40% thumbstick zone, leaving a visible gap after the first-shift guide.

## 2026-10-27 — Larger tutorial and task cards on landscape phones
- MidnightGameplay: on touch landscape the first-shift guide gets UIScale clamp(.71/canvasScale,1,1.35) and its height is included when placing it above the bottom row; the guide baseline stays at the old bottom-left button height.
- MidnightCityHUD: on touch landscape the OPEN SHOP/task card scales the same way, keeps its bottom edge, and is pushed right of the left-40% thumbstick zone; its subtitle uses TextSize 17 on touch (was 14).
- KITCHEN button on touch now sits just above the jump button (1,-16,1,-102 on small screens) so the bottom row is free for the larger task card.

## 2026-10-27 — KITCHEN button off the phone thumbstick
- MidnightManagement names the button `KitchenButton`; on touch devices it reads "KITCHEN" (Thai "ร้านอาหาร") without the [M] key hint and is 124×40.
- MidnightGameplay finds it by name (the old text search missed the Thai label) and, on touch when not cooking, anchors it bottom-right just left of Roblox's jump button (small screens: right edge at -107; large: -182; portrait: above the jump button), clear of the left-40% dynamic thumbstick zone. The cooking-time positions are unchanged. The first-shift guide keeps the left edge on touch instead of following the button.

## 2026-10-27 — Guide/stock overlap check uses shared canvas coordinates
- The 2026-10-26 overlap fix compared AbsolutePosition across ScreenGuis, which did not match the rendered layout under Studio device emulation (guide stayed on top of the stock card). It now compares in the 960×640 canvas that MidnightCityHUD and MidnightGameplay share (StockCard at leftEdge,325, 148×134 at .9 scale) and moves the guide to the card's right when guideY is above the card bottom.

## 2026-10-26 — Guide card no longer covers the stock card on short screens
- MidnightGameplay: when the first-shift guide (above the KITCHEN button) would overlap the HUD StockCard, it moves to the right of the stock card at the same height. Desktop layouts where they do not overlap are unchanged.

## 2026-10-26 — Decor performance tweaks
- Storefront chase loop animates only shops within 220 studs of the camera and writes Material/Color/LocalTransparencyModifier only when the value changes.
- City decor helpers (town, mall, trees) disable CastShadow on small parts (size magnitude < 2): fairy lights, flowers, products, bottles, fruit, etc.

## 2026-10-26 — Varied trees, bushes and fairy lights
- New `City.DressTrees(model,trunkName,crownName)` resizes/reshapes existing trunk/crown parts at runtime and adds TreeExtra/TreeBush/BushFlower/FairyLight parts (non-collide/non-query). ShopService calls it per shop in Start; City calls it for the park. `refreshExpansion` now also shifts parts with the `TreeRowDecor` attribute, and DressTrees refreshes any existing `DiningTreeBaseCFrame`.

## 2026-10-26 — Furnished Midnight Mall with see-through windows
- City.luau `dressMall` hides each solid FrontWall segment (Transparency 1, no collide/query) and builds framing pieces around its DisplayWindow, then makes the glass 75% transparent; adds interior lighting, wall dressing, grocery aisles, drink fridges, snack island, checkout details and carts. All runtime-only; the Edit-mode mall asset is unchanged.

## 2026-10-26 — Full-shift regression check (no code changes)
- Verified one full sandbox shift after the station equipment change; results in TESTING.md.

## 2026-10-26 — Real-looking cooking stations
- ShopService `buildStationGear` (called from `buildCookingStations`) adds decorative non-collide/non-query equipment to all six bays by kit: noodle pot (A/D), wok burner (B/E), tea bar (C/F), plus backsplash, kick plate and knobs.
- StyleRenderer places the station menu dish at a front-left plating spot capped to a 1.6-stud footprint (was centered, filling the top) so it does not overlap the gear.

## 2026-10-26 — Lit, detailed town buildings
- City.luau `dressBuilding` runs at City.Start for every MidnightCity model with Building/Sign parts: recolours existing front windows (deterministic ~8/9 lit in warm or TV-blue Neon, rest dark), adds window crosses/sills, three side windows per floor on both sides, plinth/floor band/roof neon strip, sign PointLight + neon underline, lit door with frame/awning/lamp/step, rooftop AC units and antenna, and a signature prop set per building. Window tones are deliberately darker because Neon + Bloom blew pale values out to white.

## 2026-10-26 — City citizen faces and arms
- City.luau citizens now get a face on the walking (-Z) side (eyes + shine, blush, two-piece smile), hair (short/cap/long/bun by index), sleeve + skin-tone hand arms, shoes, and varied skin/hair/pants palettes; shirts are brighter for night readability. The old arms existed but were the shirt colour and blended into the body.

## 2026-10-26 — Storefront awning, neon frame and chase lights
- ShopService `buildStorefront` creates a runtime `Storefront` folder per shop: striped awning + valance + warm ShopLight glow, neon frame inside the name-board edges, chase bulbs on both front posts and the roof edge. All parts are non-collide/non-query.
- Shops expose `StorefrontLive` (has owner) and `StorefrontPower` (set by `lights`, so BLACKOUT darkens the front). MidnightGameplay animates the bulbs locally (0.15 s step) and fades the awning (LocalTransparencyModifier 0.85) while the camera is inside the awning box.
- Owner sign uses `DisplayName:upper().."'S KITCHEN"`, fixing the mixed-case `name'S` look.

## 2026-10-26 — Visual/model review (no game changes)
- Youth-perspective screenshot review of shops, stations, backroom, town, mall and NPCs; recommendations recorded in HANDOFF/TESTING. No source or assets modified.

## 2026-10-26 — Removed misplaced StationIcon_Ward
- Deleted `StationIcon_Ward` from all four shops (assets/Workspace/MidnightShops.rbxm). It sat at the Ward's old Edit position, so the SHADOW task highlight pointed ~17 studs away from the runtime Ward behind the radio; the HUD now falls back to the Ward itself.

## 2026-10-26 — First-session fixes from youth playtest
- Customer patience is frozen while an interruption (BLACKOUT/WHISPER/SHADOW) is active and while the shop owner is in the five-step guide (`Experience.TutorialActive`, TutorialStep ≤ 5); events no longer silently drain the order timer.
- One-time refill lesson: when the active order's front stock is empty and the backroom has stock, the guide shows `NEW • REFILL 1 / 2` (take a crate from the highlighted shelf) then `2 / 2` (bring it to the station); completes on the first successful refill (`RefillTaught` profile flag, exposed as a state attribute). The task card now says `REFILL FROM BACKROOM` and targets the shelf instead of `MENU UNAVAILABLE` while back stock remains.
- SHIFT COMPLETE shows the next goal: "N more orders to Lv.X • unlocks <dish>" (or the next Legend Star).

## 2026-10-26 — Youth-perspective full first-shift playtest
- No code changes. Played a full first shift on a fresh sandbox profile: 7 served, 2 strikes, funds 500→1040, Journey 7/8 (one short of Lv.2).
- Recorded friction: no tutorial grace on the order timer while tutorial/events overlap, first-shift front-stock depletion with no refill tutorial, and a SHIFT COMPLETE panel that does not show the remaining orders to the next level. Heuristic retention ~8–12 minutes for typical first-time ages 10–15. See TESTING.md.

## 2026-10-25 — Mall supply window, multi-crate trips, kit clarity
- Out-of-stock task hint now reads "Go to the BUS stop, then buy supplies at the MALL" and wraps inside the task card; menu directions removed. OPEN/CLOSED sign hint no longer points to Kitchen → Supplies.
- Removed the Supplies tab from Kitchen [M]; legacy `Stock` routes open Overview. Overview supplies card is info-only (front/backroom per kit + mall hint).
- Mall supply counter opens an independent `MidnightMall` window (not the Kitchen menu): per-kit quantity stepper, total price, carried-crate counter, "Your delivery" summary and courier card for visitors. Closes on ×, Escape or walking away from the counter.
- `Inventory.Buy` accepts `KIT:count` and stacks purchases of different kits into one delivery (default `SupplyTripCrateLimit` 8 crates per trip; still owner-only, near-counter, empty-hands, shop-funds validated inside `Profiles.Mutate`). Any backroom shelf stores the whole delivery into each kit's own pool. Legacy single-kit delivery bags remain compatible for Deliver/Return/Recover.
- Kit clarity for dishes 4–6: snapshot lists the dishes each shared kit feeds (with station letter or unlock level); mall cards show them and the HUD stock card labels each row with its unlocked stations (e.g. `A D`). HUD now refreshes on shop MenuLevel/SignatureMenu changes.

## 2026-10-25 — Youth-perspective follow-up playtest
- Replayed the latest first-order tutorial in the connected TEST place as a single desktop client: Noodles practice completed Good 70/100, served successfully, funds 500→538 and Journey 0/8→1/8 in about 40 seconds after opening.
- Recorded a heuristic 5–10 minute likely first-session tolerance for the current solo Lv.1 loop, with 15–25 minutes plausible for progression-motivated players. Flagged the immediate post-order Upgrade Desk handoff and early three-recipe repetition as retention risks.
- Documentation-only session; no game source/assets, Save or Publish changed. Mobile, multiplayer, full-shift and organic-promotion playtests remain pending.

## 2026-10-25 — Single wall-aligned cooking row
- Arrange all six bays in one rear-wall row: 4.1-stud bases, .3-stud gaps and .15-stud wall clearance, keeping the stock doorway clear. Unlock progression unchanged.
- Fit mounted labels and all canonical dish previews to the narrower bays; relocate/resize original cooktops and clone matching tops for the extra bays. Steam follows explicit station identity.
- Four-plot geometry/cooktop checks, all 67 dish preview bounds, Lv.1/Lv.2 visuals, actual E Dumplings cooking at D and right-side stock-entry navigation checked. Source build/sync completed; no Save/Publish.

## 2026-10-25 — Six fixed cooking bays with rank unlocks
- Every kitchen now starts with two rows of three physical cooking bays. A/B/C open at rank 1; D/E/F unlock at ranks 2/3/4 respectively, retaining visible locked bases and unlock labels before availability.
- Each menu item has its own fixed CookingSlot/Station. Orders no longer replace A/B/C dishes; Dumplings is D. Server callbacks resolve only unlocked menu entries, with disabled locked prompts and consistent model/guide states.
- Keep ingredient Slot/StockId compatible with the three existing shared kit categories. Crate guidance follows the selected recipe's cooking bay, and matching unlocked bays can refill their ingredient pool. Ready pickup, bundle, signature and HUD targeting use the six-bay map.
- Verified all four kitchens, 55 menu/rank combinations plus 25 default/legacy rank combinations, actual E Dumplings refill/cook at D, E/F refill, ready F pickup, bundle acceptance, signature B and side-aisle navigation. Build/sync checked; no Save/Publish.

## 2026-10-25 — Expanded-recipe ingredient refill repair
- Normalize recipe IDs to their shared station stock IDs before Take/Restock validation. A Pork Dumplings station can now accept its Prep kit crate; previously MK_DUMPLINGS was compared directly to NOODLES and rejected.
- Backroom prompts, carried-crate label and carrying/refill HUD identify the pending recipe, including bundle slots. Existing stock IDs/counts/capacities remain compatible; old transit bags derive recipe context.
- Fix empty-front-stock guidance for expanded B/C recipes so each points to its correct shelf rather than falling back to A.
- Seeded rank-2 sandbox: actual E took three kits, refilled Station A from zero to three, cooked and held Pork Dumplings, leaving two front kits. All 67 recipe selections plus bundle routing, B/C/legacy refills and wrong-slot rejection checked. Build/fresh sync completed; no Save/Publish.

## 2026-10-25 — Separate Upgrade window and consistent shop surfaces
- Desk E opens a separate MidnightUpgrade ScreenGui with its own cards, funds, deposit, feedback, close button and responsive scrolling. Upgrade content is removed from the M menu; M switches back to management without retaining Upgrade.
- Backroom exterior walls, office divider/door sections and backroom floor now match the main shop surfaces. Dining floor inherits the main floor color/material, including when added after a theme is already equipped.
- Checked 15 default/current/legacy theme variants across Dining Area levels 1–3 (45 sandbox cases). Actual E, separate UI purchase, M routing and independent close tested. Source build/sync checked; no Save/Publish.

## 2026-10-25 — Upgrade desk page no longer remembered by M
- Closing Upgrade resets its remembered destination to Overview. M/Kitchen cannot reopen a cached Upgrade page; only the server world-desk OpenPanel event opts into opening it.
- Generic OpenMidnightManagement Upgrade requests redirect to Overview. Other remembered management tabs remain unchanged.
- Single-client sandbox: actual desk E, Kitchen level-1 purchase through validated remote, storefront M reopen, repeated desk visit and generic-route regression passed. Build/fresh sync checked; no Save/Publish.

## 2026-10-25 — Shadow relocation, persistent flicker and purchased seating
- Spawn a separate non-colliding Shadow behind the radio instead of recoloring the ordering customer; move the validated Ward interaction there and update directions.
- Slowly pulse shop-light brightness while SHADOW remains. Restore original light levels on resolution/closure; remove automatic Shadow timeout and prevent serving from consuming food or dismissing the apparition. Existing Technician resolution remains.
- Remove career-rank patio tables and update Journey reward wording. Starting kitchens have no dining tables; seating comes from purchased upgrades.
- Verified single-client sandbox banishment with actual E, restored brightness, forced expired deadline, closure, four starter plots, five rank fixtures and purchased Dining Area levels 1–3. Source build/sync checkpoint completed; no Save/Publish.

## 2026-10-25 — Lv.2 cooking guidance and Dining Area repair
- Stations now show the pending recipe name and canonical dish model, including Pork Dumplings at Station A. Prepared-meal pickup still takes precedence; bundle orders can preview different pending dishes at two stations.
- Applied pending-recipe presentation after style rendering, preventing base theme names from overwriting the active recipe prompt.
- Dining roof now matches the main roof height, thickness/depth/material and joins at its edge; support posts reach its underside.
- When Dining Area is expanded, rank patio tables are suppressed and Decor adds interior rear planters instead of a second outside table row. Rank/decor earnings remain unchanged. Right-side decorative trees move clear of expanded seats/roof.
- Sandbox actual-player E cooking produced Pork Dumplings at rank 2; 67 recipe presentation routes and bundle cases checked. Dining levels 1–3 x ranks 2–5 had no outside/stray tables; planter clearance checked. Temporary QA bridges cleaned, build/sync completed; no Save/Publish.

## 2026-10-25 — Rank plaque clears food menu
- Moved ReputationPlaque (including Corner Kitchen and later rank names) away from the food board to the adjacent wall area; 2.25-stud horizontal gap.
- Single-client Studio screenshot and geometry check passed. Build/sync checked; no Save/Publish.

## 2026-10-25 — Station labels mounted on bases
- Moved Station A/B/C signs from above the stations onto their front base faces, preserving color/route text and a small anti-flicker gap.
- All 12 signs across four plots fit within base height; visual review, build and sync completed. No Save/Publish.

## 2026-10-25 — Occluded signs, office board and rear ground repair
- Crew hiring and Upgrade Desk SurfaceGuis now respect wall occlusion (AlwaysOnTop=false).
- Moved the office noticeboard and its papers entirely in front of the rear wall, fixing the clipped white paper shapes.
- Sized pavement to the actual backroom plus a three-stud rear margin and trimmed the matching rear grass tile to its edge at runtime. Removes the coplanar grass/concrete overlap introduced by the earlier pavement expansion.
- Four-plot geometry/GUI checks and single-client visual/walking review passed. Build and final sync checked; no Save/Publish.

## 2026-10-25 — Ingredient-to-dish guidance
- Added matching color/letter guides at stock shelves and cooking stations: A/PREP, B/KITCHEN, C/DRINKS. Each shelf names the currently unlocked dishes that consume its kit.
- Guides update on menu/theme/level/signature changes; stock prompt includes actual dish names. Pickup notices and HUD directions use the same station letters.
- Single-client sandbox: actual shelf labels/pickup notice checked and visually reviewed; detached fixture verified 55 theme/level cases plus signature substitution, then destroyed. Build and final sync checked; no Save/Publish.

## 2026-10-25 — Wall-aligned ingredient racks at 95% size
- Moved all three ingredient racks against the INGREDIENTS divider with a .15-stud rear gap.
- Uniformly scaled rack geometry, ingredient props, pick bins, count plates and detached box icons to 95%, keeping the shelf feet at floor height and preserving direct bin references.
- All four plots passed scale and world-corner wall checks; stock pickup and office navigation passed in one Studio sandbox client. Visual review, build and sync completed; no Save/Publish.

## 2026-10-25 — Stock spacing and detached box visual fix
- Increased Stock depth from 8 to 11 studs; backroom now 32x25, with Office kept at 14 studs deep.
- Fixed the actual overlap cause: StockNoodlesIcon/StockRiceIcon/StockTeaIcon are sibling models, so moving the interactive bins alone left their boxes at old coordinates. Bin labels and sibling visuals now move together.
- Derived walls, divider, racks and office furniture from shared depth values to keep future layout changes consistent.
- Sandbox checks across four plots: no bin/icon corners crossed the office divider; minimum box clearance 2.45 studs. Stock pickup and navigation passed. Final build/sync checked; no Save/Publish.

## 2026-10-25 — Compact food pantry revision
- Reduced Stock depth from 14 to 8 studs (about 43% less floor area); total backroom depth is now 22 instead of 28. Moved the office and furnishings together to keep its existing usable size.
- Lowered racks and replaced archive-like reserve cartons with fabric ingredient sacks, open crates of cabbage/tomatoes/carrots, and tea ingredient jars. Added dedicated pantry lighting and a smaller receiving surface; removed the oversized pallet/trolley arrangement.
- Shifted racks left to preserve the six-stud office doorway approach. Sandbox stock pickup and no-jump navigation to Office passed; inspected the food props in Play. Build and final sync checkpoint performed; no Save or Publish.

## 2026-10-25 — Furnished stock room and office
- Stock now uses three steel racks with lower interactive pick bins, upper reserve cartons, receiving bench, pallet and hand trolley. The original bins/prompts are moved together; stock validation is preserved.
- Office now has a wooden desk, monitor/stand, computer tower, keyboard, mouse/pad, desk lamp, usable chair facing the monitor, filing cabinet and noticeboard.
- Native Stock/Upgrade/Crew prompts remain visible after ShopId changes; previously the HUD could switch all of them to hidden custom prompts.
- Single-client Studio sandbox: stock take/refill, E upgrade panel, chair occupancy and stock-to-office navigation path passed; both rooms visually inspected. No Save/Publish.
- Staged all 33 Edit assets and compared the XML scene to the repository: zero semantic property differences after order normalization (referent IDs ignored). Preserved staged exports under ignored .sync/scene-review; no asset replacement was needed. Duplicate bridge session isolated by rotating its local token after review.

## 2026-10-25 — Mandatory task completion sync checkpoint
- AGENTS.md and SYNC.md now require script reconciliation, reviewed scene export where needed, verification and a fresh successful sync check at the end of every task.
- A blocked checkpoint must be documented and reported as incomplete; restarting/clearing SceneDirty cannot substitute for exporting changes.
- Documentation-only update; current sceneDirty blocker is not resolved by this rule. No Save or Publish.

## 2026-10-25 — Separate stock room and office
- Expanded each backroom from 32x12 to 32x28 studs with matching walls, roof and pavement.
- Added a partition with a six-stud doorway, STOCK/OFFICE signs and office lighting. Stock bins remain in the front room; Upgrade Desk moves into the rear office.
- Layout is generated by maintained ShopService source during startup; no Edit scene assets changed. Build/round-trip and runtime dimensions passed. No Save or Publish.

## 2026-10-25 — Correct navigation instructions
- First-shift upgrade guidance now directs players to the backroom Upgrade Desk.
- Save Slot unlock notice uses Kitchen > Overview > Save / Load design.
- Travel HUD includes Kitchen > More options > Travel; shop return button reads Back to Kitchen.
- Source search and Rojo XML round-trip passed. No Save or Publish performed.

## 2026-10-24 — Post-kick visitor recovery
- Removed the obsolete `MANAGE → Co-op` instruction from the no-kitchen HUD state.
- A player without a kitchen now sees two current choices: open their own vacant kitchen from Overview, or apply to another crew at a green `NOW HIRING` sign.
- Updated leave/kick/full-capacity server messages to use the same world-first directions. The existing five-minute block still applies only to the kitchen whose owner removed that player.
- English and Thai no-kitchen HUD guidance are included. No two-client kick test or Publish was performed.

## 2026-10-24 — World-first upgrades, crew signup and shop growth
- Added a physical Upgrade work desk in each backroom and a green Crew hiring sign beside every restaurant. The desk opens upgrades for the owner; the hiring sign joins the selected occupied, unlocked kitchen through existing server validation.
- Removed Upgrade and Co-op from the management navigation. Visitor guidance now points players to the world signup circles.
- Added a three-level Dining Area upgrade. Each level expands the covered floor and adds a table with seating; the side wall opens and existing patio decor moves beyond the expansion.
- Added locale-based Thai translations for the main management navigation, common actions and the two new world prompts; English remains the fallback.
- Verified in the connected Studio test place and through a Rojo XML build. No Save or Publish was performed.

## 2026-10-24 — Guarded two-way source synchronization
- Added localhost bridge and local Studio plugin, shared-version reconciliation, recovery copies, conflict refusal and atomic editor updates.
- Added fresh Studio audit and Git index checks to pre-commit/pre-push hooks; pause during Play and detect scene edits during active session.
- Added one-click Python/CMD startup and authenticated server restart, without changing PowerShell execution policy.
- Live Studio/file exchange and conflict tests passed; QA changes restored. No gameplay logic change or publication.
- Source EOF/line endings canonicalized; old migration checksums remain historical.
Updated 2026-10-24. Earlier entries summarize the user's handoff and dated QA reports, not every historical edit.

## 2026-10-24 — Menu expansion
- Six recipes per theme; extra recipes unlocked at levels 2/3/4.
- Added MealBundles; concurrent station work and food/drink delivery in either order.
- Combined set completion/payout, duplicate-item rejection, dual-icon/checkmark Order HUD.
- Journey locked recipes and six-position house special selection.
- Six-item menu board, one station display per ingredient category.
- Evidence: outputs/Menu_Expansion_2026-10-24/report.md.
- Not verified published.

## 2026-10-24 — Co-op interaction and visible carried dishes
- Removed Kitchen Crew panel and replaced transfer with E/.25s/7-stud teammate prompts.
- Added sender and receiver confirmation.
- Added MidnightHeldDishes server Script; removed local-only world dish clone from HUD.
- Held-dish checks covered 34 pre-expansion recipes, server-to-client replication and clearing. Full two-client test pending.
- Not verified published.

## 2026-10-24 — Menus and controls
- Simplified management and shop navigation; merged Saves/Ranks/City functions into existing sections.
- Prominent Shop/Gems shortcuts, clear Equip/Unequip states and ownership badges.
- Added camera mouse lock; final toggle is Shift, though script name still MidnightCtrlLock.
- Evidence: outputs/Menu_Consolidation_2026-10-24/report.md, outputs/Shop_UX_2026-10-24/report.md, outputs/Ctrl_Lock_2026-10-24/report.md.

## 2026-10-23 to 2026-10-24 — Monetization and persistence
- Created/configured 11 passes and 3 Gems products.
- Isolated Studio simulation for no-cost fresh purchase-state testing; real Player ignores sandbox flag.
- Verified synthetic cloud save/reload and receipt-idempotence logic.
- User reports publishing and seeing a real purchase popup; no paid purchase made.
- Evidence: outputs/Monetization_Setup_2026-10-23/report.md, outputs/Studio_Purchase_Simulation/report.md, outputs/Cloud_Save_QA_2026-10-23/report.md.

## Earlier implementation and hardening
- Built 4-shop co-op restaurant loop, world/city, workers, supplies, mall/transit, themes/cosmetics, Save Slot.
- Fixed radio/fusebox positioning, cooking messages, NPC overlap/flow, backroom access, stock shortage handling, UI layout and food models through iterative user feedback.
- Added special customers, reviews, Riley friendship and Dinner Party behavior.
- Separated Command/Snapshot rate limits; per-shop loop error isolation; profile load retries and deep copy.
- Implemented owner succession, ingredient refunds, role perks and kick cooldown.
- Added quests/login, stars/leaderboards, courier jobs and audio.
- Five-client QA found/fixed owner-departure persistence removal error.
- Mobile QA adjusted HUD, cooking/crew touch targets, tutorial spacing and scrolling.
- See TESTING.md for dated evidence and limits.

## 2026-10-24 — Handoff documentation
- Added root README, AGENTS and centralized HANDOFF/FEATURES/CHANGELOG/TESTING.
- Verified current place identity, sandbox flags and 29-script inventory through Studio MCP.


## 2026-10-24 — Git/source migration
- Exported all 29 scripts plus 33 scene/asset models directly from confirmed Studio Edit place.
- Added Rojo project, pinned local bootstrap, manifest/checksums, verifier, Git ignore/attributes and development workflow.
- Built binary/XML place and verified all sources round-trip at original class/path; no gameplay code changed.
- Git initialized locally; no remote or push. Separate Studio build playtest pending.

## 2026-10-24 — Guarded Rojo live sync
- Added `tools/start_rojo_sync.ps1` to stop before serving when Git has unresolved conflicts, conflict markers are present, repository validation fails, or the pinned Rojo version is not 7.7.1.
- Added an optional `-RequireBaseline` check for sessions that expect the original Studio export to remain byte-identical.
- The launcher leaves Studio change-preview acceptance manual so out-of-sync changes are not applied silently.
- No Save or Publish was performed.
# 2026-10-25 — Youth-perspective playtest notes
- Recorded a single-client first-session heuristic playtest for ages 10–15: opening, first Thai Tea cook/serve, reward/progress feedback, and a blackout repair.
- Identified onboarding clarity risk around cooking timing and an interaction/task mismatch near the tightly grouped station/stock area during a Fried Rice order.
- No player-facing code, source asset, Save or Publish change was made. Final sync checkpoint remains blocked by a pre-existing staged `StyleRenderer.luau` mismatch with Studio.
# 2026-10-25 — Clearer first-shift cooking and ingredient guidance
- Reworked the cooking timing prompt to explicitly say when to press F/tap, highlight the action button when the marker reaches gold, and explain that the practice attempt has no penalty.
- A missed timing action during first-shift training now completes as Good 70/100; normal play still awards Poor 0/100 when the timing action is missed.
- During training, unrelated ingredient crates are rejected for the active order with the correct dish and station letter, preventing a nearby prompt from sending a new player down the wrong task path.
- Single-client sandbox integration and post-training regression passed; no Save or Publish.

# 2026-10-25 — Cooking F timing reconciliation fix
- Fixed F/tap timing being judged at server receipt time instead of the marker position visible to the player.
- `CookSkill` now includes the displayed phase; the server accepts it only within a bounded 0.12 tolerance of authoritative time and retains all active-cook, distance and one-hit validation.
- Added a debounced F input fallback for cases where another ContextActionService binding consumes the key.
- Actual client F in the gold zone returned Perfect 97/100 in single-client Studio QA. No Save or Publish.

## 2026-10-27 — Visual review only (checkpoint incomplete)
- Inspected current shop, food/equipment, pantry, town/NPCs, mall and park in touch-emulated single-client Studio Play. Recorded visual improvement priorities and limitations in TESTING.md; no gameplay/source/asset changes, Save or Publish. Final checkpoint blocked by older staged StyleRenderer and outstanding SceneDirty review; see HANDOFF.md.

## 2026-10-27 — Kitchen, food and mall visual polish
- Reduced overlapping interior ceiling lighting while preserving night sky and ShopLight event controls; darker station backsplash and steel improve contrast.
- Teal noodle bowl/rice plate rim, clearer egg/vegetable garnish, round layered Thai Tea with ice/sleeve/straw, and modestly larger station dish previews.
- Mall: darker shelf frames, package bands/can lids/bottle caps; dressed three existing supply tables with pantry bags, produce and tea tins plus English category signs. Static visual changes only; checkout behavior unchanged.
- Single-client touch-emulator visual review, checkout prompt and 67 recipe construction checks passed; no server errors. Build/source round-trip and 33-asset comparison passed; no Save/Publish. Real-phone performance pending.

## 2026-10-27 — Restore kitchen lighting by user preference
- Removed the kitchen ceiling lighting override, restoring original scene light settings. Retained food, kitchen material colors and mall improvements. Build/source sync verified; no Save/Publish.

## 2026-10-27 — Kitchen lights halfway between presets
- User-selected midpoint: Brightness 1.35, Range 21, default warm color blended 50/50. Default theme refresh preserves the chosen color; equipped theme tint retained. Verified 12 runtime lights and desktop screenshot; no Save/Publish.

## 2026-10-27 — Recipe-specific station equipment
- Added oven/grill/prep/steamer/rice-cooker/coffee/blender models alongside existing pot/wok/tea bar; refresh by recipe identity during Style.Apply. Eleven-menu construction and Cafe runtime visual checks passed; final sync checkpoint passed. No Save/Publish.

## 2026-10-27 — Coins/Gems storefront collection
- Added four rooftop decorations and Front slot; ordinary signs/plant use Coins, special rooftop designs use Gems. Buy UI and server purchase path support both currencies while retaining ownership and placement validation. Sandbox purchase/placement tests and desktop screenshots passed. No Save/Publish.


## 2026-10-28 — Visual review follow-up
- Reviewed current runtime visuals in single-client desktop Studio for a hypothetical 10–15 audience; no child-user study. Priorities: storefront/building identity, food contrast, mall composition, outdoor landmarks. See TESTING.md for coverage and limitations.
- Documentation only; no game source/assets/behavior changed. Stop + fresh sync check passed, 29 scripts, pending=[], SceneDirty=false. No Save/Publish.

## 2026-10-28 — Purchasable storefront food mascots
- Upgraded the four existing Front decorations into food mascots while preserving their IDs and ownership: Noodle Bowl and Fried Rice cost 600 Coins; Sakura Dumpling costs 75 Gems; Cosmic Thai Tea costs 85 Gems.
- Added large rooftop silhouettes, mascot faces, English food signs and themed accents. Purchase currency/price remains catalog-controlled on the server through Profiles.Mutate; Front placement and free removal/re-equip are unchanged.
- Studio sandbox purchase, insufficient-funds, placement and visual checks passed. Repository build/source round-trip and final sync checkpoint passed. No persistent scene asset, Save or Publish.

## 2026-11-03 — Youth-perspective first-session playtest
- Ran two heuristic perspectives (ages 10–15 and 15–20) in the connected TEST place at a 750x381 touch-enabled Studio viewport. This was one adult evaluator role-playing the audiences, not research with minors.
- Completed one full five-minute shift timer with zero served orders and reviewed the spawn/onboarding, night kitchen, Overview, Journey, Quests, Store and Gem Shop screens in a fresh second session.
- Recorded a candidate cooking-interaction blocker and the misleading `SHIFT COMPLETE` result for a zero-order shift; both require a normal human-input retest before code changes. No game source, persistent scene, Save or Publish change was made.

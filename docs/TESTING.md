# Test evidence and remaining verification

## Restock lesson, co-op custody, OPEN/CLOSED sign — 2026-10-31
- Environment: connected TEST Studio (PlaceId 120399989321685 / UniverseId 10772566896 confirmed), single-client Play, sandbox (`Studio sandbox`), desktop. Server probes ran as temporary runtime Scripts (removed; 0 `QA_` leftovers).
- Restock lesson: sandbox NOODLES front/back set to 0 with TutorialStep 6 → guide `NEW • BUY SUPPLIES 1 / 3`, Skip hidden; at the mall counter → `2 / 3` with TrainingTarget on `SuppliesCheckout`; `Inventory.Buy NOODLES:1` → `3 / 3` targeting `Shop1.StockNoodles`; delivery at the shelf stored (back 6), `RestockTaught=true`, guide hidden. Wording later changed to `Prep kits ran out` / `buy Prep kit crates` (not re-captured).
- Custody (unit): `SetCustody` with a fake shop (Bank 9999, Kitchen 3, career 60, theme TEST_THEME) → `Get` returned it (tier 4); `Mutate` Bank+1 / Coins+7 updated custody Bank 10000 and personal Coins, real Shop.Bank stayed 100 and real theme empty; clearing restored the real shop.
- Sign: real prompt hold at vacant Shop2's sign → `This kitchen has no owner`, own Shop1 stayed closed; hold at own Shop1 sign → `Shop is open.`, ShopOpen true.
- 0 game script errors (only known optional ConfigService messages and an error from an MCP plugin-VM probe).
- 2-player follow-up: user-started Studio Local Server (Player1 uid -1, Player2 uid -2), TEST PlaceId/UniverseId confirmed, `Profiles.Sandbox=true`. Temporary server QA Scripts (removed, 0 `QA_` leftovers). Player2's Shop2 seeded with Bank 7777, Kitchen 2 / Service 1, Chef, career 30 (Lv.3), backroom NOODLES 42; Player1's own Bank set to 111. Player1 joined Shop2 as Crew (`Join`), then Player2 was kicked (real PlayerRemoving → `RemovePlayer`). Result: Player1 Owner of Shop2 in custody, view Bank 7777 / Kitchen 2 / Service 1 / Lv.3 / Chef / NOODLES 42, 1 employee model, phase Ready; Player1's real save Bank 111 / Kitchen 0. Player1's client showed Owner, Bank 7777, Lv.3 City Hotspot, billboard `PLAYER1'S KITCHEN`. In custody: SaveDesign refused with the inherited-kitchen message; Decor upgrade spent custody Bank 7777→7557 (real Bank stayed 111, real Decor 0); ToggleShop opened/closed. Then Player1 was kicked: Shop2 vacant (all 4 vacant), Player1 session and custody released. 0 server errors (only known optional ConfigService messages).
- Sign in Local Server: ProximityPrompt input (plugin `InputHoldBegin`, a client LocalScript and MCP E-key hold) did not reach the server this session, so the two-owner sign press was not replayed there; covered only by the single-client vacant-sign/own-sign run above.
- NOT tested: two-owner sign press with real input, 3+ players / chained heirs, live server, real phone. Build + `verify_repository.py --xml` OK (29 scripts, 33 assets, 62 paths). No Edit asset change; not committed; no Save/Publish.

## City backdrop (Outskirts) — 2026-10-31
- Environment: connected TEST Studio (PlaceId 120399989321685 / UniverseId 10772566896 confirmed), single-client Play, sandbox, desktop viewport.
- Server: `Outskirts` built with 1,428 parts (175 blocks, 853 window strips, 44 lamps, 12 PointLights), `Persistent` streaming mode; scan found 0 backdrop blocks inside the playable grass rectangle or the street corridor. Client received all 1,428 parts. First pass added 2,035 parts (workspace ~5,790 → 7,822); window strips were then cut from 1,468 to 853, so the backdrop adds ~1,430 (workspace ~7,220).
- Visual: client RenderStep camera captures from the shop row looking north, between town buildings looking south, east along MainStreet past the park, west along the shop street, and a high overview — all show lit city instead of empty ground. Camera binding removed afterwards; 0 script errors (only the known optional ConfigService messages).
- Not tested: real phone / low graphics frame rate with the extra parts, multiplayer/live server, bus ride onto the street extension. Pre-existing oddity noticed (not changed): the park `Fountain` part (445, -31) sits partly on MainStreet.
- Checkpoint: Play stopped; Rojo XML build + `verify_repository.py --xml` OK (29 scripts, 33 assets, 62 paths); bridge status synced / pending [] / SceneDirty false; City.luau staged so `sync_bridge.py check` passed (SYNCED, 29 scripts). Not committed; no Save/Publish.

## Store image capture — 2026-10-31
- Environment: connected TEST Studio, single-client Play, sandbox (`Studio sandbox` startup line). Device Emulator turned off by the user; viewport 1630×612.
- A client-side RenderStep camera, hidden ScreenGuis and `MaxPromptsVisible=0` framed the shots; owner sign text and OPEN sign were changed client-side only for the capture. TutorialSkip + real StartShift prompt hold opened a shift; a real Cook prompt produced the timing-bar frame. Captures came from the Windows desktop (monitor 2) and were cropped/upscaled with Pillow.
- Side effect: two missed timing cooks in the sandbox (POOR, lives 5→3); sandbox profile only. Play stopped afterwards; no Edit-mode change. Not captured: Dining Area diners, mall, co-op.

## Release preflight — 2026-10-31
- Environment: connected TEST Studio, PlaceId 120399989321685 / UniverseId 10772566896 confirmed (Edit PlaceVersion 133).
- `sync_bridge.py check`: SYNCED, 29 scripts. Rojo binary/XML build + `verify_repository.py --xml`: 29 scripts, 33 assets, 62 paths, exact round-trip.
- Place contains only the 29 maintained scripts. Studio-only flags (`StudioUsesDataStore`, `StudioPurchaseSimulation`, `EnableStudioTesting`) are gated by `RunService:IsStudio()`. MonetizationConfig has 11 pass IDs and 3 Gems product IDs.
- Single-client Studio Play smoke (sandbox): server and client loaded (MidnightState + all game ScreenGuis present) with 0 errors; only the known optional ConfigService missing-key messages. Play stopped.
- Not tested: gameplay replay of the unpublished commits beyond their own sessions, live server, real phone, real purchases. No Save/Publish performed in this preflight.

## Dine-in guests at the Dining Area — 2026-10-31
- Environment: connected TEST Studio (PlaceId 120399989321685 / UniverseId 10772566896), single desktop client Play, `Profiles.Sandbox=true` asserted. Temporary server QA Scripts (gone after Stop) added sandbox Bank, bought Dining Area ×2 through `Service.Command(...,"Upgrade","Space")` (4 seats), opened the shift, then drove `CustomerFlow.Spawn`/`Depart` directly with a served dish.
- Result: 12 visits → 5 dine-in, 7 takeaway; every departure called the next-customer callback without waiting for the diner; max 3 simultaneous diners, no seat shared. With the real `NOODLES` key the dish sat on the table on the diner's side; screenshot showed two guests seated at the back seats eating. Diners left and the folder emptied ~13 s later. No script errors (only the usual optional ConfigService notices).
- Follow-up (same day, same single-client sandbox): bought Dining Area level 3 (6 seats, 3 tables). Organic serve path: the server put the current order in the player's held slot (cooking minigame skipped) and a client helper held the real `Shop1.Serve` prompt, so serve went through tryServe → reward → nextOrder → Depart. Run 1: 14 served, 0 strikes, 2 dined. Run 2 kind breakdown: Guest 3, Party 7, Regular 2 → dined 3 (Guest 2, Regular 1); the run's 4 strikes came from orders timing out while the client helper was disconnected. A Reviewer's Perfect review keeps re-triggering 60 s rush hours where nearly every guest is a Dinner Party, so dine-in became rare (no diner in ~2 min); with rush forced off, guests dined again. Level-3 screenshots: guests seated at the 1st and 3rd tables (back seats) and a front-seat close-up, facing the table with the dish in front. Release: with 3 diners seated, `Service.RemovePlayer` on the owner removed `DiningGuests` and `DiningExpansion`. No game-script error.
- Party dine-in follow-up (same environment, Dining Area 3, rush forced off, real Serve prompt via client helper): 30 served; kinds Guest 9 / Party 14 / Reviewer 2 / Regular 5; dined Guest 2 / Party 8 (3 party groups) / Reviewer 2 / Regular 4; max 6 diners at once, 0 shared seats. A 3-guest party took both seats at the x 38 table plus one at x 31; screenshot showed a party seated across the middle table and the next one. No game-script error (new optional `PartyDineInChance` ConfigService notice only).
- Phone emulator follow-up: user enabled the Studio Device Emulator; Play reported TouchEnabled=true at 666×374 landscape. Same sandbox setup (Dining Area 3, real Serve prompt via client helper). Diners seated (a 2-guest Dinner Party sharing the middle table, Riley/Regular at a back seat) were captured from a fixed camera at the shop front and a close dining angle: guests, dishes and tables read clearly; the feature adds no UI or touch prompts, and the existing HUD (order card, task card, thumbstick, KITCHEN, jump) layout was unchanged. Emulator only — not a real phone, no frame-rate measurement.
- Multiplayer follow-up: user-started Studio Local Server with 2 clients (Player1 uid -1, Player2 uid -2) on PlaceId 120399989321685 / UniverseId 10772566896, `Profiles.Sandbox=true` asserted. A temporary server QA Script (removed afterwards) skipped the tutorial, bought Dining Area 3 for Player1 (Shop1), joined Player2 as Crew and opened the shift; Player2's client helper held the real Serve prompt while the server put the current order in Player2's held slot. 37 served by the crew member, 0 strikes, 13 dined (Guest 3, Regular 3, Reviewer 1, Party 6). The first 17 serves produced no diner; later serves dined normally, which looks like random variance plus a party-heavy stretch (one kind sample: Guest 2 / Party 4 / Reviewer 1 / Regular 3). The server and both clients listed the same seated diners (CustomerId 34 at seat 38,1 and 36 at 31,1; Eating, root Y 1.60, TableMeal present), and Player1's window screenshot showed them seated. No errors on either client or on the server. Studio Local Server only — not a live server, real devices or network latency. The Local Server windows stayed in Play after an MCP stop request; the user should close them with Cleanup. No Save/Publish.

## Player feedback fixes (sign, refill, climbing, discard, return) — 2026-10-31
- Environment: connected `Midnight Food Court [TEST]`, PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Studio sandbox Play (no touch). Source-only runtime change; no Edit scene/model change.
- Sign: in Play all four shops' OPEN/CLOSED sign moved to the left FrontPost (e.g. Shop1 −11, 6, −12.41), 7.1 studs from the Radio, Toggle hold 0.6 s / reach 6. Street screenshot reviewed (OPEN sign on the post).
- Return/swap through the real `TakeStock` remote at the shelves: Rice taken (Back 6→3), returned (Back 3→6, `Returned … ingredients to the backroom`), taken again then swapped at the Noodles shelf (Rice Back 6, Noodles Back 6→3, carrying NOODLES). Local prompt labels read `Return ingredients` / `Swap ingredients`. Thai Tea return message rechecked after the wording change.
- Refill: carrying NOODLES with the shop closed, standing on the kitchen side of NoodleStation, the Cook prompt was Enabled (previously the HUD forced it off). `FillStock` (same `Inventory.Restock` the prompt calls) refilled Front 3→6. Limitation: in this MCP Play session no ProximityPrompt accepted input (real E key and `InputHoldBegin` on both the station and a shelf never began a hold), so the physical prompt hold itself was not exercised.
- Discard: a temporary Play-only server QA script put a dish in hand (and opened the shop); the 🗑 button appeared, two real mouse clicks within the arm window cleared Held (Thai Tea), button hid, Strikes 0. Direct `DiscardHeld` also returned `Threw away Fried Rice`. The QA script was destroyed.
- Climbing: character Humanoid AutoJumpEnabled=false, Climbing state disabled. `Humanoid:MoveTo` into the counter from the street side and from the kitchen side stopped at the counter with 0.00 / 0.07 rise and no state changes.
- LogService 0 errors. Binary/XML build and 29-source round-trip passed.
- Not tested: real phone thumbstick against the counter, two-player co-op refill by a crew member (fix is in the shared client path used by owner and crew), touch tap on the 🗑 button, Thai locale. No Save or Publish.

## Trees off roads/sidewalks, aligned street lights — 2026-10-31
- Environment: TEST place, single-client Studio sandbox Play after each sync; server-side runtime decor change (City.luau, ShopService.luau).
- Before: 22 park vegetation parts on MainStreet; shop front trunks/bushes on ShopSidewalk; 8 shop StreetPoles at Z −19 vs 13 CityLampPoles at Z −22 (some only 2–3 studs apart in X).
- Intermediate failures found and fixed in this session: first-hit stepping pushed park trees to Z −60 / X 513.5; nearest-spot search shifted 3 park trees sideways and left a bush touching a bench (bench clearance raised 3→4, row alignment added).
- Final: 0 TreeTrunk/ParkTree/TreeBush/BushFlower parts overlapping any Asphalt road, Sidewalk/Walkway, Crosswalk, BenchSeat, lamp/street pole, shop Counter or PhotoSpot. Tree rows: shop fronts all Z −10, park front row straight at Z −6. All 18 remaining poles at Z −22, min X gap 11; 8 shop light heads moved; 10 city lamp heads remain. Street and park screenshots reviewed. LogService 0 errors.
- Not tested: phone view, multiplayer, dining-expansion tree shift after this change. Edit-mode scene assets unchanged. No Save or Publish.

## SHOP window matches the Kitchen menu — 2026-10-31
- Environment: TEST place, desktop 1630×612 (no touch), single-client sandbox Play after sync; source-only client change.
- Screenshots of My Look and Themes reviewed against the Kitchen menu: same header row, wallets, close, icon tabs and heading/subtitle positions; Themes shows both ★ and ◆ wallets, My Look only ★. 🪴 rendered as a missing glyph and was replaced with 🏮 (verified). Clicking `‹ Kitchen` closed SHOP and opened the Kitchen panel. LogService 0 errors.
- Item preview viewports appeared empty in captures while the whole 3D scene behind the panel was also unrendered; all 18 SHOP ViewportFrames contained a model and camera, so this was treated as a Studio capture/render state, not a SHOP regression.
- Phone follow-up (user-enabled emulator, touch 750×381): Themes and My Look screenshots plus Kitchen Overview for comparison. `‹ Kitchen`, ★ and ◆ boxes all 44 px tall in one row (My Look shows only ★); heading `Shop · Themes`; no visible clipped label; item previews rendered in this session.
- Not tested: compact window, Packs/Gems/Effects/Decor tabs visually. No Save or Publish.

## Kitchen menu icons and header alignment — 2026-10-31
- Environment: TEST place, desktop 1630×612 (no touch), single-client sandbox Play after sync; source-only client change.
- Measured: Emote, wallet and close all rendered 39 px tall at the same Y; tile buttons share row Y 130 and height 30 (two-button rows 148+148 with a 12-unit gap filling the same width as single 307-wide buttons). Screenshot reviewed: emoji icons render centered in every side tab and tile; Staff tab shows 🍳. LogService 0 errors.
- Phone follow-up (user-enabled emulator, touch 735×413): Overview and Quests screenshots reviewed; emoji icons centered; Emote, Coins, Gems and close all 44 px tall at the same Y after the wallet fix; Quests wording updated; no visible clipped label (only the hidden Travel tab's 🚌 glyph reported TextFits=false); 0 errors.
- Not tested: Mall/Journey tile icons on phone, compact window. Emoji appearance depends on Roblox's emoji font per platform. No Save or Publish.

## Emote shortcut and symbol wallets — 2026-10-31
- Environment: TEST place (PlaceId 120399989321685), user-enabled Device Emulator, touch landscape 801×413, single-client sandbox Play. Source-only client change.
- Kitchen menu screenshot: `$ 100` badge+amount centered, heading `Kitchen overview` visible right of Roblox's buttons (TopbarInset Min.X 164). Clicking `♪ Get emote` (simulated mouse) opened SHOP → My Look; SHOP header repositioned by the same rule.
- Bought and equipped Friendly Wave with sandbox Style Coins through the normal `Buy`/`Equip` commands (no Robux); button changed to `▶ Wave`. Clicking it closed the Kitchen panel and an Action-priority animation track started. LogService had 0 errors.
- Desktop follow-up (1630×612, no touch, fresh Play after sync): screenshots of Kitchen (`▶ Wave` beside `$ 100`, centers within 0.4 px), SHOP, Upgrade Desk and Mall all fit. Clicking `▶ Wave` closed the menu, 1 Action track played and the wave was visible in the screenshot; 0 errors.
- Not tested: compact (narrow desktop) window layout, Dance emote, R6 avatars, Coins/Gems wallet tabs visually, Thai locale, real phone. Note: Roblox's top-left buttons also cover the decorative MIDNIGHT logo on the phone HUD (pre-existing, unchanged). No Save or Publish.

## Top bar clarity and modern UI style — phone follow-up — 2026-10-31
- Environment: same TEST place, user-enabled Studio Device Emulator, touch-enabled landscape 801×413, single-client sandbox Play. Source-only client change; no Edit scene/model change.
- Screenshots reviewed at phone size: top bar (all labels `TextFits=true`, no overlap with MIDNIGHT logo or ♫ button), stock card, tutorial guide, task card, KITCHEN button, Kitchen overview, SHOP (My Look), Upgrade Desk (character placed at the desk so the 14-stud auto-close stays open) and Mall supplies (character placed at SuppliesCheckout). All windows fit with no clipped text.
- After the fraction-wording change, a fresh phone Play found no visible HUD/Gameplay TextLabel with `TextFits=false`; stock card read `READY • IN BACK` / `3 • 6`; Upgrade cards read `Kitchen • Level 0 of 3`. LogService had 0 error messages.
- Not exercised: Quests tab, set-meal/party order card text, tutorial steps 2–5, Legend Star wording, themed shops, Thai locale, real phone, multiplayer. No Save or Publish.

- Environment: connected `Midnight Food Court [TEST]`, confirmed PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Studio sandbox Play (1630-wide viewport, no touch). Source-only client change; no Edit scene/model change.
- Confirmed Studio Source contained the edits for all four client scripts before Play. Runtime PlayerGui inspection of TopStats: card 580–1049 px, content 594–1035 px (14 px both sides); TIME LEFT / CASH / LIVES columns each 143 px wide; every label `TextFits=true`; progress text read `8 more orders to Level 2  ›` with `LEVEL 1`.
- Screenshots reviewed: top bar, stock card, tutorial guide, task card and the Kitchen overview window in the new palette/font; default-theme HUD cards match after the follow-up fix. Studio console showed no game-script error (only the existing optional ConfigService notices).
- Checkpoint: Play stopped; Rojo XML build + `verify_repository.py` passed (29 scripts, 33 assets, exact round-trip); after staging the reviewed client scripts (no commit), `tools/sync_bridge.py check` passed — 29 scripts acknowledged, no pending/conflicts/SceneDirty.
- Not tested: phone/Device Emulator layout with the new font metrics, Thai locale, purchased menu themes on HUD cards, SHOP/Upgrade/Mall windows visually, Legend-star wording at Level 5, multiplayer. No Save or Publish.

## Cash display-name consistency — 2026-10-31
- Environment: connected `Midnight Food Court [TEST]`, confirmed PlaceId 120399989321685 / UniverseId 10772566896, single-client Studio sandbox Play. Source-only text change; no Edit scene/model change.
- Static search found no remaining `Kitchen Cash` player-facing string in `src/`. Rojo XML build and repository verification passed: 29 scripts, 33 binary assets, 62 mapped paths, with exact normalized source round-trip.
- Runtime PlayerGui inspection found `CASH` in both the top HUD and Kitchen wallet and no `KITCHEN CASH` text. The Studio console showed no game-script error; only the existing optional ConfigService missing-key notices appeared.
- Profile keys and values were not changed (`Shop.Bank`, `Coins`, `Gems` remain separate). Purchase/reward flows, Thai locale, mobile layout, multiplayer, Save, and Publish were not exercised in this wording-only test.

## Menu pricing and starter cash — 2026-10-31
- Environment: connected `Midnight Food Court [TEST]` Edit/Play session, confirmed PlaceId 120399989321685 / UniverseId 10772566896, one Studio sandbox client. Source-only change; no Edit scene/model change.
- Runtime assertions covered all 67 recipes: every recipe had a numeric price, range 45–180. Default menu values were Noodles 50, Fried Rice 60 and Thai Tea 45; a Noodles + Thai Tea set produced a 95 base value by summing both items.
- A fresh sandbox profile joined Shop1 with 100 Kitchen Cash. All 12 visible `BaseDish` labels across four shops began with a price after the owner/House Special refresh path ran; none reverted to the old price-less text.
- Rojo XML build passed with 29 scripts, 33 binary assets and 62 mapped paths; every source round-tripped exactly. Studio console showed no game-script error, only the existing one-time optional ConfigService missing-key warnings.
- This test did not run an organic cook/serve cycle, multiplayer, cloud migration, real phone, Save or Publish. Existing persisted Save Slot balances are intentionally unchanged; the 100-Cash default applies to fresh/reset shops.

## Mobile feedback: prompts, HUD, customer labels and PhotoSpot — 2026-10-31
- Environment: connected `Midnight Food Court [TEST]`, confirmed PlaceId 120399989321685 / UniverseId 10772566896, single-client Studio sandbox Play with touch-enabled 750×381 Device Emulator. Source-only runtime change; no Edit scene/model asset change.
- Cooking prompts: all six Cook prompts retained Roblox Default style. With no actionable cooking task all six were disabled. A locally controlled Noodles order enabled only NoodleStation from two clear kitchen-side positions; Rice/Tea/D/E/F stayed disabled. NoodleStation disabled from both obstructed-side probes, retaining the wall guard.
- Mobile layout: while the tutorial guide was visible, the task card kept its avoidance layout. With TutorialStep 6 the guide hid and the 360-unit task card returned to the bottom center. A visible CARRYING card and KITCHEN button were screenshot-reviewed: KITCHEN was directly below it and both rendered at the same 79-pixel width in the 750×381 viewport.
- Customer labels: a real `ToggleShop` opened Shop1 and spawned a real customer. Neither the former top `CustomerType` screen popup nor a `CustomerPersona` billboard existed; the order card remains available. This does not remove short contextual customer replies.
- PhotoSpot: all four runtime points measured at ShopFloor-local `(-25, -0.39, -8)`. The maximum Dining Area expansion occupies local X `16..37`, so the points are on the opposite side and geometrically clear through level 3.
- Studio console showed no game-script error. Existing one-time optional ConfigService missing-key warnings appeared. No multiplayer, portrait capture, real phone, Save, Publish or paid test was performed.

## Direct target highlight replaces `NEXT V` — 2026-10-31
- Follow-up to the waypoint section below: removed the entire client pathfinding/waypoint folder after user feedback that `NEXT V` appeared unpredictably. The earlier waypoint behavior is historical and no longer current.
- Fresh single-client Studio Play confirmed `Workspace.MidnightGuideArrows` does not exist. The stable mint/white `NextAction` highlight targeted `StationIcon_StartShift`; a locally forced BLACKOUT switched the same highlight directly to `StationIcon_FuseBox` with no intermediate marker.
- Cooking wall protection was rechecked and remains intact: Shop1 NoodleStation `Cook.Enabled=false` from the stock-room side and `true` from the kitchen side.
- Rojo XML build/source round-trip passed before Play. Studio console had no game-script error; existing one-time missing optional ConfigService warnings appeared. Source-only; no Edit scene/model change, Save or Publish.

## Waypoint navigation + cooking wall guard — 2026-10-31
- Environment: connected `Midnight Food Court [TEST]`, PlaceId 120399989321685 / UniverseId 10772566896, one Studio desktop client with sandbox profile. Source-only runtime change; no Edit scene/model asset change.
- Navigation: the former gold-dot line was replaced with a single local mint Neon waypoint. It was visibly rendered in the shop and pulsed at the first reachable route point. A locally forced BLACKOUT selected `StationIcon_FuseBox`; after path computation the waypoint stabilized at `(7.72, 3.2, -0.54)` from a `(4, 5, -2)` start, heading right toward the backroom access rather than straight through `BackWall`. This verifies the first waypoint/path selection, not an organic full walk or real-phone readability.
- Wall guard: at Shop1 NoodleStation, a client position behind `BackWall` (stock-room side) produced `Cook.Enabled=false`; the same prompt was `true` from the kitchen side. Real `InputHoldBegin/End` attempts recorded `Back=0`, `Front=1`. Matching server raycasts rejected the back position with hit `Workspace.MidnightShops.Shop1.BackWall`, while the front position was accepted through its own `Cooktop` equipment. The server bind retains its independent obstruction check even if a client changes prompt state.
- Build/round-trip: Rojo XML build passed with 29 scripts, 33 binary assets and 62 mapped paths; every source round-tripped exactly. Console had no game-script error; existing one-time missing optional ConfigService warnings appeared. No multiplayer, real phone, Save or Publish was performed for this feedback change.

## TEST publish and deployed-server join — 2026-10-31
- User explicitly approved publishing only `Midnight Food Court [TEST]`. Studio identity was rechecked as PlaceId 120399989321685 / UniverseId 10772566896; no access/audience setting was changed and no Robux transaction was attempted.
- The user invoked Studio Publish. Studio's status/output reported `Published new changes in "Midnight Food Court [TEST]" to Roblox`, `Place published`, and linked publish notes for **v133**. The Edit DataModel's in-memory `game.PlaceVersion` remained 130 after publish, so the explicit Studio v133 success output is the publication evidence rather than that stale in-session property.
- Fresh deployed join: opened the exact TEST game page while signed in as the owner, launched a new Roblox Player process, and joined a new RCC server. Player log recorded `Launching experience at 120399989321685`, `Joining game ... place 120399989321685`, `universeid:10772566896`, join time 4.0329 seconds, accepted network connection, assigned peer id and replicator creation.
- Inspected the live client's load window. No game-script error/stack appeared. Non-game warnings included a wrap-deformer mesh fetch warning and a blocked NVIDIA overlay DLL; these are client/driver observations, not failures attributed to maintained game source.
- Scope: this verifies successful TEST publication and a fresh live-server join/load. It does not prove a full live cooking shift, cloud profile rejoin/persistence, cross-server leaderboards, multiplayer latency, real-phone performance or receipt/pass fulfillment. No paid purchase was made.
- Final documentation checkpoint: Studio remained in Edit mode and `python tools/sync_bridge.py check` passed with all 29 scripts acknowledged; the only working-tree changes are this publication evidence in `CHANGELOG.md`, `HANDOFF.md` and `TESTING.md`.

## Release-readiness preflight — 2026-10-30 (completed)
- Confirmed the connected `Midnight Food Court [TEST]` Edit DataModel is PlaceId 120399989321685 / UniverseId 10772566896. Local sync server was started; status reported `synced`, 29 scripts, pending `[]`, no conflicts, and Play stopped.
- The initial fresh `python tools/sync_bridge.py check` was blocked by `SceneDirty=true`. Exported all 33 mapped assets through `SerializationService` to ignored `.sync/scene-review`, generated the staged review project, built `build/scene-before.rbxlx` and `build/scene-review.rbxlx`, and ran the semantic comparator: **0 differences**. Maintained `assets/` were not overwritten.
- After the user reopened Studio, identity/Edit mode were reconfirmed and a second full 33-asset export/build comparison also returned **0 differences**, but the installed plugin again set SceneDirty during place loading. This reproduced the known load-time false positive rather than an asset mismatch.
- Bridge fix: it now stays in `warming-up` until the Edit scene has been quiet for eight seconds; load-time changes extend warm-up, while changes after arming still set SceneDirty. `python tools/test_sync_bridge.py` passed all 11 tests, the plugin Rojo build passed, and the updated plugin installed successfully.
- After loading the updated plugin, status reached `synced`, `SceneDirty=false`, pending `[]`; staging the reviewed current `src/` resolved the stale-index guard and `sync_bridge.py check` passed for all 29 scripts.
- Post-warm-up guard regression: changed Baseplate color from RGB 91/91/91 to a one-step darker red component; bridge reported `SceneDirty=true` within one exchange. Restored exact RGB 91/91/91, exported all 33 assets again and rebuilt/compared: **0 differences**. This proves late load noise is ignored while subsequent Edit changes remain guarded.
- Final restart loaded the updated plugin; after warm-up status was `synced`, pending `[]`, SceneDirty=false and a fresh check passed for all 29 scripts. Preflight checkpoint complete.
- No gameplay test, source/asset change, Studio Save, Roblox Publish or paid transaction was performed in this preflight.

## Release candidate smoke, config log and isolated persistence — 2026-10-30
- Build/integrity: generated `build/MidnightFoodCourt-release.rbxl` and `.rbxlx`; repository verifier passed 29 scripts / 33 assets / 62 paths and exact normalized source/class/path round-trip. All 11 sync-bridge filesystem tests passed.
- Single-client Studio sandbox, touch-enabled client: MidnightHUD loaded; all six Shop1 Cook prompts existed and used Default style. Moving the runtime character within 4.68 studs of NoodleStation enabled the mint `NearbyCookingStation` highlight on that station; moving 30 studs away disabled it.
- Real interaction smoke: used the OpenClose prompt to start the tutorial shift, received a real Fried Rice order, used the RiceStation Cook prompt and F minigame, obtained replicated Held `FRIED RICE`, then used the Serve prompt. Result: Bank 500→538, Served 1, Strikes 0, held/order cleared, tutorial advanced to step 5. Test repositioned the runtime character because automated pathfinding could not route to the bell; it does not prove organic walking/path discovery.
- Found repeated optional ConfigService missing-key warnings. Root cause was `value==nil and false or value`, which stores nil rather than false in Lua. Catalog now assigns the sentinel explicitly, subscribes change signals only for configured keys, and retains snapshot refresh. After the final fix, a 15-second marker window had **0 ConfigService warnings and 0 errors**; gameplay smoke also had 0 server errors.
- Isolated cloud API checks in Studio: normal DataStore `MidnightCityReleaseQA_v1` Set/Get round-tripped a Version 2-shaped fixture, then Remove/Get verified deletion. Isolated OrderedDataStore wrote scores 7 and 12, returned descending order correctly, and removed both keys. Generated QA keys were separate from player profiles and cleaned. This proves Studio API access and basic cloud operations, not live profile rejoin, cross-server friends results or production rate-limit behavior.
- Final single-client Play was stopped. Fresh sync checkpoint passed with 29 scripts acknowledged, pending `[]`, no conflicts/SceneDirty. No real phone, paid purchase, explicit Studio Save or Roblox Publish was performed.

## Two-player release regression — 2026-10-30
- Environment: Studio Local Server with two actual clients (`Player1`/`Player2`), TEST PlaceId 120399989321685 / UniverseId 10772566896, sandbox profiles. Both initially owned separate kitchens; Player2 used the real Shop1 hiring prompt and moved to ShopId 1 with Role `Crew` while Player1 remained `Owner`.
- Player1 opened Shop1 and received a real Noodles order. The first automated prompt attempt did not trigger until the runtime camera faced the station; with normal proximity/camera conditions, NoodleStation began cooking. The F timing input completed cooking and Player1 held Noodles.
- Replication: both actual clients saw `Player1.MidnightHeldDish` with FoodId `NOODLES` and 193 descendants. After Player2 moved within 3.53 studs, Player1's local Give Dish prompt enabled. The server-validated `PassMeal` remote transferred the dish: Player1 held/model cleared and both clients saw Player2 holding the replicated Noodles model.
- Duplicate protection: while Player2 held the current order's Noodles, Player1 triggered NoodleStation again; Player1 remained `Cooking=""`/`Held=""` and Player2 retained the dish, confirming the crew duplicate-cook lock.
- Player2 used the real Serve prompt. Both clients synchronized to Served 1, Bank 538, Strikes 0, order/held cleared. Server, Player1 client and Player2 client each reported 0 errors.
- The user stopped the Local Server; only the main Edit DataModel remained. Fresh final `sync_bridge.py check` passed with all 29 scripts acknowledged, no pending/conflicts/SceneDirty. This is Studio Local Server evidence, not deployed-server latency or real-device testing. No Save/Publish or paid transaction.

## Mobile Banish Shadow prompt visibility — 2026-10-29
- Environment: connected `Midnight Food Court [TEST]` Studio, confirmed PlaceId 120399989321685 / UniverseId 10772566896, iPhone 17 Pro Device Simulator landscape (874×402 preset, 750×381 viewport), single-client Studio sandbox Play.
- Initial mobile runtime: `TouchEnabled=true`; Repair, Silence and Ward prompts used Roblox Default style but all had `Enabled=false`. The character was placed 4.93 studs from Ward and a screenshot confirmed no `Banish Shadow` button on screen.
- A temporary normal server QA Script used the running `ShopService` instance to exercise prompt state transitions: SHADOW = Ward only; BLACKOUT = Repair only; WHISPER = Silence only; cleared event = all three false; restored Ready state = all three false. The temporary Script was removed before Stop.
- The forced-state probe briefly set `Phase=Playing` without a synthetic `Ends` time and caused one expected QA-only tick arithmetic error. A separate clean mobile Play then ran for three seconds with all prompts false and no new script error after the clean-run marker; only existing ConfigService missing-key warnings remained.
- Play stopped and Device Simulator reset to the default viewport. Source-only change; no scene/model edit, real-phone test, Save or Publish.

## Mobile counter/station auto-jump prevention — 2026-10-29
- Environment: connected `Midnight Food Court [TEST]` Studio, confirmed PlaceId 120399989321685 / UniverseId 10772566896, single-client Play with iPhone 17 Pro Device Simulator in landscape (874×402 preset, 750×381 viewport), Studio sandbox profile.
- Runtime checks: `UserInputService.TouchEnabled=true`, `Player.AutoJumpEnabled=false`; Roblox `TouchGui.JumpButton` still existed and was visible. Shop1 `NoodleStation` and `CounterTop` remained collidable.
- Collision probes: after placing the character on the accessible side, client movement pushed continuously toward the NoodleStation for 2 seconds and toward CounterTop for 2 seconds. Both probes stayed in `Running`, never entered Jumping/Climbing, and had `Rise=0` studs, confirming the character stopped without climbing. These were controlled `Humanoid:Move` probes in the mobile simulator, not an organic physical-phone thumbstick test.
- Console contained only the existing ConfigService missing-key warnings and the expected bridge pause/offline message during Play; no new gameplay script error. Play was stopped and Device Simulator reset to the default viewport. No scene/model edit, Save or Publish.

## Feedback pass: currencies, escalating events, records and routing — 2026-10-29
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, Edit + two single-client desktop Play sessions, Studio sandbox profile. No real DataStore, friends, multiplayer, phone or paid test.
- Events: an actual runtime server QA Script used the real `Profiles`/`ShopService` module instances. Lv.1 four forced draws were WHISPER, BLACKOUT, WHISPER, BLACKOUT (no SHADOW, no adjacent duplicate); after setting career served to 8 (Lv.2), the first bag was BLACKOUT, SHADOW, WHISPER (all three once, no duplicate). The real client rendered `RESTORE POWER / THREAT Lv.2`; screenshot reviewed. This manipulated scheduling only; no organic 300-second shift or event-resolution interaction was replayed.
- Records: runtime shift state was set to 7 served / first five in 90 seconds and allowed to finish through the normal server loop. Profile `Stats.BestShift=7`, `Stats.FastestFive=90`, phase Won. Journey rendered global/friend Best Shift and Fastest 5 cards; desktop screenshot reviewed. Sandbox global/friend boards contain only this server. Live OrderedDataStore writes, cross-server ordering, `GetFriendsAsync`, refresh budget and real friend privacy/results remain untested.
- Currency UX: Journey showed only `KITCHEN CASH`; My Look showed `500 Style Coins`. Static/runtime inspection confirmed contextual wallet visibility and renamed purchase/reward text. Upgrade conversion card is absent. Gems tab, Quests dual balances, Save Slot and phone layout were not re-captured in this session; underlying profile keys and purchase validation were not changed.
- Navigation: a real server BLACKOUT produced 23 visible floor dots from the front area toward Shop1 FuseBox; the closest endpoint was 5.09 studs from the wall target (inside prompt range). Client-local ShopId 1→2 changed `NextAction.Adornee` to `Workspace.MidnightShops.Shop2.StationIcon_StartShift`, then restored to 1, proving the stale-shop reference fix. Direct test automation still could not route its own character to OpenClose; character placement for measurement used a temporary client CFrame. Organic walking, WHISPER/SHADOW/stations/shelves/bus/courier targets, a real crew switch, phone performance and StreamingEnabled behavior remain untested.
- Build: Rojo XML build and repository verifier passed (29 scripts, 33 assets, 62 paths, exact source round-trip). Synthetic `_QA_*` runtime Scripts were created only during Play and removed by Stop. No intentional Edit scene/model changes. Only existing ConfigService missing-key notices were observed; Catalog now caches missing/found values until the config snapshot refreshes to avoid repeated lookups.
- Final checkpoint: Play stopped; fresh `python tools/sync_bridge.py check` passed with 29 scripts acknowledged, no pending/conflicts/unreviewed SceneDirty, bridge connected. Reviewed source and docs are staged, not committed. No Studio Save and no Roblox Publish.

## Mesh wearables — 2026-10-29
- Environment: connected `Midnight Food Court [TEST]` Studio (new session id), PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Play, sandbox profile. Sync server had stopped overnight; restarted with `start_sync.py` (29 scripts synced).
- Generated 11 meshes in Edit (all completed, assets loaded with AssetFetchStatus Success in Play). Fit tuned on a real R15 avatar with large hair: every hat, both glasses and all three back items captured on the character (local preview parts for items beyond the 500 sandbox Coins); cap needed a 50° turn, boba stays turned outward, beanie/noodle/crown/pack heights adjusted. Server path: Buy+Equip Tall Chef Hat, Round Glasses, Boba Tea Backpack via the Command remote — one SpecialMesh part welded each, hair hidden for the chef hat, boba 0.92 studs behind the torso.
- Long avatar hair covers back items from behind (seen with this avatar); not solved. Neon Wings, Ramen Bowl Hat and Gold Crown were not bought through the server (insufficient sandbox Coins), only previewed with the same builder. R6 avatars, other players seeing items, real phone and DataStore persistence not tested.
- My Look desktop cards reviewed at four scroll positions: thumbnails show each item clearly with Coins price badges.
- Scene: generated models were removed from Workspace; all 33 assets exported to `.sync/scene-review` and compared with the build: Workspace/Lighting/Sound/ReplicatedStorage 0 differences; the 144 reported differences are all the 16 ModuleScripts embedded in the `MidnightCityModules` folder export (maintained in `src/`, not a scene change). Receiver stopped.
- Checkpoint (resolved 2026-10-29): after the user restarted the Studio bridge/place, a fresh `python tools/sync_bridge.py check` passed — 29 scripts acknowledged, no pending/conflicts/SceneDirty. Earlier note kept for history: the installed plugin had still reported SceneDirty (set while the generated meshes were added/removed); a server restart does not clear it. Remaining step: stop/restart the Studio bridge (toolbar StopMidnightSync then reopen the place, or reopen Studio) after confirming the review above, then rerun `python tools/sync_bridge.py check`. Scripts themselves are synced. No Save/Publish.

## My Look cosmetics + Friends tab — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client Play, sandbox profile (500 starter Coins each Play), Device Emulator landscape phone.
- SHOP opened on My Look with 16 cards (uniforms, effects, 9 new wearables, emotes, Executive Chef). Price badges show "N COINS"; unaffordable items show "Need N Coins" disabled; thumbnails reviewed (cap, beanie, chef hat, cat ears, shades, backpack, wings).
- Server via the real Command remote: Buy Neon Shades (450) → purchased and equipped, parts welded; buying 900/1200 items with too few Coins → "Not enough Coins"; Equip of an unowned item → "Buy this item first". Cat Ear Headband: buy/equip → 4 wedge parts above the head, avatar's 2 hat accessories hidden, hair kept; first version was hidden inside large avatar hair, fixed by the hair lift and lighter colour, re-captured visible. Unequip → parts removed, accessories restored.
- Not tested: covering-hat hair hiding (cap/beanie/chef) and crown/wings on a real avatar, R6 avatars, other players seeing the wearables (multiplayer), real DataStore persistence of Equipped Hat/Glasses/Back, Thai text.
- Friends: Overview shows the Play with friends tile (crew 1/4, Invite friends, Find a crew); Friends nav tab lists the 4 kitchens with Join/Visit and the invite tile. `CanSendGameInviteAsync` returned true in Studio; the Roblox invite prompt itself was not opened and no real friend joined.
- No new script errors. Play stopped; checkpoint below.

## Teen feedback fixes (guide trail, tutorial text, awning) — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client Play, sandbox profile, Device Emulator active (landscape phone, TouchEnabled).
- Trail: before the fix a path straight to the FuseBox part returned NoPath (part sits on the wall). After: from the shop floor (4,5,-2) with a locally forced BLACKOUT (`Phase=Playing`, `Event=BLACKOUT` set on the client copy only) 18 dots ran via the side doorway (x≈17) into the backroom to the fuse box; bell target gave 4 dots. Screenshot reviewed. Real BLACKOUT from the server, moving targets during a full shift, bus-stop/courier targets and performance on a real phone were not tested.
- Tutorial: step 3 text at TutorialStep=3 reports TextFits=true and is fully visible on the emulator; step 1 also visible. Refill-lesson texts rely on the same auto-shrink but were not displayed.
- Awning: camera behind the player at the counter (inside the shop) now shows the street and guests with the awning faded (screenshot compared with the pre-fix capture where the valance covered the counter view). Outside view unchanged by design, not re-captured.
- Upgrade window Esc / walk-away (feedback item 2) was already fixed and tested on 2026-10-28; not re-tested.
- No new script errors (only existing ConfigService missing-key notices). Play stopped; sync checkpoint below.

## Compact phone menus — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client Play, sandbox profile, Studio Device Emulator active (750×381, TouchEnabled=true).
- Kitchen Overview: 4 cards in two columns (280×152), all visible at once with buttons; Staff tab 4 cards incl. Player crew text fits. SHOP Themes: 2-column 280×196 cards, preview, name, description, Preview/Get Gems buttons readable; Back to Kitchen in the top bar. Upgrade Desk (opened via OpenPanel at the Shop1 desk): 2×2 cards visible. Mall (at the supply counter): all three kit cards with −/+ and Buy fit without scrolling. Screenshots reviewed.
- Tab switching was driven by the `OpenMidnightManagement` bindable because MCP mouse clicks do not reach the touch emulator; Upgrade/Mall opened by a server `OpenPanel:FireClient` after repositioning the character (no purchases made). No game script errors.
- Not tested: desktop re-capture after the change (desktop code paths only restore the previous values), Quests/Journey/Co-op tabs and the Staff member-role row with real crew members at phone size, real phones, Thai text. 
- Checkpoint: Play stopped; binary/XML build and `verify_repository.py` passed (29 scripts, 33 assets, 62 paths). Fresh bridge audit: state synced, pending [], no conflicts, SceneDirty false; `sync_bridge.py check` prints COMMIT BLOCKED only because the Git index holds the pre-change copies (edits unstaged). No Save/Publish.

## Mobile bell + Gems Save Slot / session reset — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Play, sandbox profile (StudioPurchaseSimulation on, so no DataStore). Device Emulator was not active; TouchEnabled=false.
- Bell (before fix): bell `Start` prompt is Custom style (no on-screen button) with 6-stud range; desktop flow at 4.1 studs showed "Hold E / Tap" and `InputHoldBegin/End` started the shift. Root cause for phones inferred, not reproduced: Custom prompts draw no tap target, so touch players only had the bottom task card. After fix: desktop prompts unchanged (Start/Serve/Repair/Silence/Ward and A–C Cook still Custom). The touch branch (Default style + touch hint) was **not run** — needs a user-started emulator Play or a real phone.
- Reset: `ShopSaves.ResetProgress` on a synthetic inflated profile reset Coins/Bank to 500/500, upgrades 0/0/0/0, workers, stock, career, Riley, favorites, review, feature slot; kept Gems, Owned, Equipped, DecorSlots, Receipts, TutorialStep, ShopSaveSlot, Quests, SignatureEnabled. The join path ran in Play (`ShopProgressSaved=false`). Real rejoin with cloud DataStore was **not tested** (the sandbox always starts a fresh profile).
- Gems unlock via the real Command remote: 0 Gems → "Need 150 Gems"; Studio test Gems 200 → unlocked, 50 left, Owned=true; buying again → "already unlocked", no charge. UI checked in both states (owned: PERMANENTLY OWNED / Progress stays safe; not owned: "Need 150 Gems" disabled, Fresh start text). Owned-pass path (`UserOwnsGamePassAsync`) not tested live. No script errors.
- Checkpoint: Play stopped; bridge `synced`, pending [], no conflicts, SceneDirty false. A bridge race during multi-step edits created a ShopSaves conflict (Studio had edits 1–2, base had edit 1, no Studio-only change); both sides were kept in `.sync/conflicts/17` and Studio was given the full disk version. `verify_repository.py` passed (29 scripts, 33 assets, 62 paths). `sync_bridge.py check` still prints COMMIT BLOCKED only because the Git index holds older copies (changes unstaged). No Save/Publish.

## Teen-playtest fixes — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client Play with a fresh sandbox profile; the Studio Device Emulator was active (750×381 viewport, touch + keyboard). Inputs: MCP Hold E/F/Escape/Space; walking via client `Humanoid:MoveTo`; one QA reposition to the desk after MoveTo climbed onto a backroom shelf; `TutorialSkip` sent through the same Command remote the Skip button uses because the refill card hid the button.
- Tutorial step 5: new text fits in three lines at phone size. Waited ~94 s into the shift on step 5 with a Thai Tea guest ordering: 0 events, patience 1.0, 0 strikes (before the fix an event fired ~45 s in).
- Closing stretch: after finishing the guide with 25 s left and the next event long overdue, no event started; shift ended `Won`, 0 strikes. Control: the next normal shift fired BLACKOUT ~43 s in, so regular event cadence is unchanged.
- Upgrade window: opened via the desk prompt; Escape closed it (Roblox menu also opened, as expected); reopened, stood up and stepped ~2 studs → stayed open; walked to 21.6 studs → closed.
- Not tested: SHADOW specifically at shift end (covered by the no-new-event rule), crew/non-owner desk use, multiplayer, real phone, gamepad B. No Save/Publish.
- Checkpoint: Play stopped; bridge state `synced`, pending [], no conflicts, SceneDirty false, all 29 scripts acknowledged. Binary/XML build and `verify_repository.py --xml` passed (29 scripts, 33 assets, 62 paths, exact round-trip). The check still prints COMMIT BLOCKED only because the Git index holds older copies (changes unstaged); stage reviewed changes before committing.

## Teen-perspective playtest (ages 15–18 heuristic) — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Play with a fresh sandbox profile (Lv.1, $500). Inputs were real MCP keyboard/mouse (Hold E, F, M, UI clicks); walking used client `Humanoid:MoveTo` because Studio pathfinding could not route into the backroom. Heuristic review, not research with real teenagers.
- Shift 1 (tutorial): bell → Noodles cook/serve (+$38, 1/8) → tutorial sent the player to the backroom Upgrade Desk while a Thai Tea order was waiting; Kitchen 1/3 bought ($538→$288), training +50 Coins. The character ended up seated in the office chair and the shift timed out: 1 served, 2 strikes, phase `Won`. Agent input latency (~10–20 s per action) made this slower than a human.
- Shift 2: 6 served / 1 strike, $349, Regular Riley, Dinner Party with combo x3, one Perfect 87 Thai Tea (others Fair 53–59/Poor 46), BLACKOUT x2, WHISPER x2 (one expired = strike), SHADOW x2, Station A refill tutorial (empty front stock → shelf A → refill) worked. Final SHADOW blocked serving in the last seconds and the held Noodles was discarded at shift end, so the profile finished 7/8 orders, one short of Lv.2.
- Observations: tutorial card body text clips ("This practice try cannot…"); events fired about every 40–60 s in the fixed BLACKOUT→WHISPER→SHADOW order; no world arrow/beam to the fuse box; the camera can clip into the awning at the serving counter; Upgrade panel stays open when walking away and Escape does not close it; three currencies (Shop funds, Coins, Gems) are shown side by side; the Outfits tab sells NPC staff uniforms only and every card is Gems-only.
- Console: ConfigService missing-key fallbacks only (pre-existing); no script errors.
- Not tested: Lv.2+, mall/bus, multiplayer crew, phone, real purchases (shop opened in Studio test-unlock mode only, nothing bought), Save/Publish.
- Checkpoint: Play stopped; `tools/sync_bridge.py check` SYNCED, 29 scripts acknowledged; no source, scene or asset change; temporary `_G.QA_*` client helpers were removed by Stop.

## Smooth ambient-citizen walking — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Play in Studio sandbox. Confirmed all 12 runtime citizens were walking and reviewed a nighttime street capture.
- Client RenderStepped probe sampled a nearby walking citizen's left arm for 120 frames. Before separating the visual parts from server root replication, 119/120 frames changed but the arm moved an average 0.416 studs per frame and peaked at 0.796 studs. After the change it still changed on 119/120 frames (the first is initialization), while average movement fell to 0.116 studs and maximum to 0.176 studs over a 14.0-stud root route, confirming continuous motion without the previous large correction jumps.
- A follow-up run found 12 citizens, including eight beyond the 110-stud full-animation radius. All eight distant citizens' bodies matched their replicated route-root rest pose exactly (`maxFarRestError=0`), validating the lower-frequency distant update path without leaving bodies behind at their spawn points.
- No new script errors appeared. ConfigService missing-key messages and the installed sync plugin's Play-mode `HttpEnabled` capability warning were pre-existing/non-fatal.
- Scope: local single-client desktop visual/continuity test only. Real phone performance, low graphics, multiplayer replication, live server, Save and Publish were not tested. Citizens are runtime-generated; no Edit-mode scene/model asset or mapping change was made.
- Final checkpoint: Play stopped; bridge `SYNCED` with all 29 scripts acknowledged, pending `[]`, no conflicts or unreviewed SceneDirty. Binary and XML builds passed; `verify_repository.py --xml` confirmed 29 scripts, 33 binary assets, 62 mapped paths and exact source round-trip. No Edit asset export was required for this runtime-only change.

## Detailed customer models — 2026-10-28
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685 / UniverseId 10772566896, single-client desktop Play in Studio sandbox. Temporary runtime-only calls to `CustomerFlow.Spawn` created Guest, Reviewer, Riley/Regular and Dinner Party customers across the four shop models; Stop removes them.
- All four lead customers reached `Activity=Ordering`; Guest/Reviewer/Party had 41 descendants and Riley had 46. Each had both hands and shoes, zero touch-enabled BaseParts, and the Dinner Party created two waiting companions. A close desktop capture was visually reviewed: brows/eye shine/blush/smile, swept hair, collar, shirt stripe, hands and shoes were visible under the existing nighttime city lighting. No new script errors appeared; ConfigService missing-key messages and the installed plugin's Play-mode HttpEnabled capability warning were pre-existing/non-fatal.
- Rojo XML build and `verify_repository.py --xml` passed: 29 scripts, 33 binary assets, 62 project paths and exact normalized source round-trip. This was a synthetic visual/model integration check, not a full organic shift, multiplayer, real-phone, performance benchmark, Save or Publish test.
- Final checkpoint: Play stopped; bridge `SYNCED` with all 29 scripts acknowledged and no pending changes, conflicts or unreviewed SceneDirty. The models are generated at runtime, so no Edit-mode asset export or mapping change was required.

## Sync audit — 2026-10-27
- Environment: connected `Midnight Food Court [TEST]` Studio, Edit mode (Play already stopped). Confirmed PlaceId 120399989321685 / UniverseId 10772566896.
- Scripts: bridge `synced`, pending [], all 29 acknowledged. First check hit `paused-play` just as Play ended; re-check found only the scene guard.
- Scene: SceneDirty=true. Exported all 33 mapped Edit assets to `.sync/scene-review/assets` (old staging moved to `assets.prev-20261027`; MidnightCityModules exported with scripts stripped), receiver stopped. Normalized compare vs `assets/`: **0 differences** — no scene asset change to promote.
- Rojo .rbxl/.rbxlx build + `verify_repository.py --xml` OK (29/33/62).
- **Checkpoint incomplete:** clearing the plugin SceneDirty flag via MCP was denied by the tool permission classifier, so `sync_bridge.py check` still reports the scene commit guard. Remaining step: user acknowledges SceneDirty (review shows 0 differences) or restarts the bridge per SYNC.md. No source/assets changed. No Save/Publish.
- Follow-up after the user restarted Studio + bridge (new Studio connection ID): the fresh session reported SceneDirty=false, then true again within ~1 minute with no user-reported edit. Re-exported all 33 assets (old staging kept at `assets.prev-20261027b`): **0 differences**. A read-only 15 s Changed/AttributeChanged/DescendantAdded/Removing probe over all watched asset roots (11,820 hooks) saw 0 changes, so the flag likely came from a one-time load-time property event (e.g. asset/sound load), not a scene edit — cause not confirmed. Check still blocked only by the SceneDirty guard; scripts synced (29), no pending/conflicts. No Save/Publish.
- 2026-10-28 follow-up: the bridge running from the installed plugin cannot be cleared via MCP (`_G.MidnightRepoSyncControl` absent in that context); a third export (staging kept at `assets.prev-20261027c`) again showed **0 differences**. After the user reopened the place, `sync_bridge.py check` PASSED (29 acknowledged, pending [], SceneDirty=false) and the Git index matched those hashes. The plugin then logged `stopped` (cause not confirmed) before the pre-commit live audit, so commit `d00c8b1` was made with `--no-verify` on explicit user approval. Bridge currently stopped in Studio; reopen the place to resume sync. No Save/Publish.

## Waiter role bonus + kick block expiry — 2026-10-27
- Environment: same 5-player Studio Local Server (sandbox), Shop1 owner Player1. Temporary server Script wrapped `Experience.Reward` in memory to record the pre-role amount; the wrapper was removed and the original function restored and confirmed (`rewardRestored=true`). Local multi-client Studio test, not a live server.
- Kick block expiry: Player3's ban in Shop1 had expired (-154 s) → `Join` 1 succeeded ("Joined shop 1", Role Crew).
- Waiter role: owner assigned Player2 Waiter. Player2 cooked and served Thai Tea via the real prompts: pre-role 49 → total 53 (+floor(4.9)=4, LastSale.Total 53). Player4 (Technician role) served Thai Tea: 50 → 50 (no bonus). Server errors: 0.
- Not tested: live server, real phones (both need a Publish and real devices/accounts).

## NPC workers, crew roles, full shop, lock/kick — 2026-10-27
- Environment: Studio Local Server, sandbox asserted, server Source contained the crew lock. Part A ran on the 4-player server after the owner handover (Player2 owner, Player3/4 crew); that server was replaced mid-test by a new 5-player Local Server (Player1-5), where Part B ran. Temporary server QA Scripts removed; client QA code in-memory and cleaned up. Local Studio multi-client test, not a live server.
- Hiring (owner Player2): Chef -$300, Waiter -$250, Technician -$350 through the normal `Hire` command (bank 2000→1100); a second Chef hire → "Already hired"; crew Hire → "Owner only"; Employees models Chef/Waiter/Technician spawned.
- NPC-only shift (no player input, 90 s server monitor): chef prepared the correct dish for 4/4 orders, the waiter served each ~6 s later (served +4), the technician cleared BLACKOUT after 8.2 s, 0 strikes.
- Crew roles: owner assigned Player3 Chef and Player4 Technician; bad role → "Unknown role", self → "Crew member not found", crew assigning → "Owner only". Chef role cook: CookDuration 2.4 s (3 × 0.8), dish held after ~2.3 s; served normally. Technician role (5-player server): Player4 repaired BLACKOUT via the real FuseBox prompt → event cleared, shop funds 2000→2015, notice "Technician repair bonus • +$15 shop funds".
- Full shop / visitor: with 4 owners, Player5 started as Visitor (shop 0). After Player2-4 joined Shop1 (4 members), Player5 `Join` 1 → "Shop is locked or full"; Player5 `Home` → "Your shop is ready", Owner of freed Shop2.
- Leave/lock/kick: crew `Leave` → Visitor in the city with guidance text. Owner `Lock` → Player4 `Join` refused "Shop is locked or full"; unlock → join succeeded. Owner `Kick` Player3 → "Player3 removed for 5 minutes"; Player3 became Visitor at the city, rejoin refused "The owner removed you from this kitchen. Try again in 5 min."
- The 1 strike in the 5-player shift came from an order left uncooked while the test waited for an event (no players cooking). Server LogService: 0 errors.
- Not tested: kick-ban expiry after 5 minutes, Waiter role +10% value check, live server, mobile.
- Checkpoint: no source/asset changes in this step; bridge `synced`, no pending, sceneDirty=false; commit guard still stops at the older staged StyleRenderer copy in the Git index. Local Server windows left open for the user. No Save/Publish.

## Four-player crew, NPC Chef with the crew lock, owner disconnect — 2026-10-27
- Environment: user-started Studio Local Server; 4 clients connected (Player1-4, although 3 were requested). Server Source contained the crew lock; `Profiles.Sandbox=true` asserted. Temporary server QA Scripts (seed/probe/monitor) removed; client QA code in-memory only and cleaned up. Local multi-client Studio test, not a live server.
- 4-person crew: Player2-4 `Join` 1 → Crew (shop full at 4; a fifth join could not be tried with 4 players). All four autoplayers raced every order (serve only a matching held dish). Shift `Won`: 28 served, 0 strikes, 0 client/server errors. Cooks per player 11/8/6/4; lock refusals 27/35/25/37. A 60 s server monitor sampling every 0.1 s (545 samples) found no moment where two members cooked/held the current order's dish at once.
- NPC Chef: hired by the owner through the normal `Hire` command (sandbox shop funds -$300). During the 4-player race the chef made 0 dishes because a player always started the order first (chef interval 9 s). With bots paused: the chef also waited while a crew member was holding the order dish and during SHADOW (correct, `mealInProgress`). New shift: Player2 cooked and held Chicken Rice for 14 s and the chef made no duplicate. After serving, the chef prepared Thai Tea alone; Player3's Cook prompt at that station picked it up (Held=THAI TEA, Prepared cleared, FrontTea unchanged 4→4, no stock used) and serving it gave served 2, 0 strikes.
- Owner disconnect: server `Player1:Kick()` (closed Player1's client). Shop1 passed to Player2 (earliest crew join), Player3/4 stayed Crew, phase reset to Ready, sign became "PLAYER2'S KITCHEN", crew got "Player2 now owns this kitchen. Open the shop when ready." Player2 could open/close the shop; Player3 `ToggleShop` → "Owner only". Server errors: 0.
- Observation (not changed): shops abandoned when their owners joined Shop1 show phase `Lost` while unowned even though no shift was running there; a new claim resets them to Ready.
- Not tested: a fifth player joining a full shop, Waiter/Technician workers, live server latency, mobile, rejoin after kick ban.
- Checkpoint: no source/asset changes in this session step; bridge `synced`, no pending. sceneDirty became true again around the Local Server run; fresh 33-asset export vs `assets/`: 0 differences, verify_repository OK (29/33/62); sceneDirty left for the user to acknowledge; commit guard still stops at the older staged StyleRenderer copy in the Git index. Local Server windows left for the user to close (Player1's window closed by the kick). No Save/Publish.

## Crew cooking lock — 2026-10-27
- Change: ShopService `cook()` refuses to start the current order's dish when another shop member is already cooking or holding that dish (notice "<Name> is already making <Dish> for this order"); checked before `Inventory.Consume`, so no stock is used. Non-order dishes can still be cooked ahead. Synced to Studio and confirmed in the Edit Source before testing.
- Environment: user-restarted Studio Local Server, 2 clients (Player1 owner, Player2 crew via `Join`), server `Profiles.Sandbox=true`, server Source contained the lock. Temporary seed Script removed; client QA code in-memory only. Local 2-client Studio test, not a live server.
- Step test: order Fried Rice (B). Player1 started cooking; Player2's real Cook prompt at B was refused with the notice, Player2 Cooking/Held stayed empty, FrontRice stayed 2 (only Player1's portion used). Refused again while Player1 held the finished dish (Player2's client saw Player1's MidnightHeldDish = FRIED RICE). After Player1 served (set meal 1/2), Player2 cooked the second item Lemon Iced Tea, and Player1 at F was refused ("Player2 is already making Lemon Iced Tea..."). Player1 could still cook Noodles ahead while the order was Lemon Iced Tea.
- Race test (both autoplayers chase every order; they serve only a held dish that matches the order): shift `Won`, 24 served, Strikes stayed at 1 for the whole race (that strike came from an order that timed out during the step test, before the race). Lock refusals: Player1 28, Player2 11; no duplicate dishes. The pre-cooked Noodles was served when a Noodles order arrived. Compare the same race without the lock earlier today: strikes built up and the shift ended `Lost`.
- Server LogService: 0 errors. Rojo build + verify_repository OK (29/33/62). Bridge `synced`, no pending, sceneDirty=false; commit guard still stops at the older staged StyleRenderer copy in the Git index. No Save/Publish.
- Not tested: 3-4 crew members, Chef worker together with the lock, owner-disconnect heir transfer, live server latency, mobile.

## Multiplayer: Studio Local Server, 2 players — 2026-10-27
- Environment: user-started Studio Test > Local Server with 2 clients (Player1 uid -1, Player2 uid -2), PlaceId 120399989321685, `Profiles.Sandbox=true` asserted on the server. MCP reached the server and both client windows separately. Temporary server QA Scripts (removed) used `Profiles.Mutate` to skip the tutorial for both players and set Player1 to tier 4; client autoplayers were in-memory `_G` only. This is a local 2-client Studio test, NOT a live Roblox server, real devices or network latency.
- Two owners, two shops at once: each player auto-owned a shop (Shop1, Shop2). Both opened with the real bell prompt and played simultaneously: Shop1 (Lv.4) served 5, Shop2 (Lv.1) served 3 within ~60 s, 0 strikes, 0 errors; each player received only its own shop's notices.
- Crew join and permissions: Player2 `Join` 1 → Role=Crew, teleported into Shop1, Shop1 members Player1+Player2. Crew `ToggleShop`, `Lock` and `Kick` were rejected with "Owner only". Player2's abandoned running shift in Shop2 ended as `Lost` and the shop was released (by design; a new claim resets it to Ready). Owner `Leave` is rejected ("Join another kitchen to release your shop").
- Uncoordinated crew (both autoplayers chase the same order): no script errors; shop served 12 orders, both members cooked, refilled and handled events (crew cleared WHISPER/SHADOW). Both players can cook the same order at once — nothing reserves an order or station for one cook — so a leftover duplicate dish stays in hand, and serving it to the next customer is a wrong dish (strike + customer leaves, by design). With this bot behaviour the shift later reached 5 strikes and ended `Lost` while the bots were paused.
- Coordinated crew (Player2 cooks/refills and `PassMeal`s to Player1, who serves and handles events): 6/6 PassMeal succeeded, Player1 served each one; set meal 1/2 → 2/2 flow, Dinner Party and BLACKOUT handling worked. Each client saw the other player's `MidnightHeldDish` (FoodId MK_LEMON_TEA, THAI TEA, MK_CHICKEN_RICE), so held-dish replication works. 2 strikes in this run came from the test bot reading the old order after a set meal changed items (cooked a second Chicken Rice) — a bot timing artifact.
- Server LogService: 0 errors. Not tested: ownership transfer to the crew member when the owner disconnects or joins another kitchen (would need closing a client window), 3–4 player crews, Kick of a real crew member, mobile clients, live server/latency, shared-profile persistence (sandbox).
- Checkpoint: Edit DataModel untouched by the Local Server; bridge `synced`, no pending, sceneDirty=false; no source/asset changes. Local Server windows were left open for the user to close (MCP Stop did not close them). No Save/Publish.

## Lv.4 shop + other themes (single-client Play) — 2026-10-27
- Environment: connected `Midnight Food Court [TEST]` Studio, PlaceId 120399989321685, Studio sandbox (`Profiles.Sandbox=true` asserted), ONE desktop client. Temporary server QA Scripts (removed) used `Profiles.Mutate` to set TutorialStep 6, Career.Served 60 (tier 4 "Midnight Landmark", MenuLevel 4) and later the equipped theme + front/back stock refill; no source/asset changes. Client autoplayer (in-memory `_G`, removed by Stop) used the real ProximityPrompts (bell, Cook, Serve, FuseBox/Radio/Ward) plus `CookSkill`/`TakeStock`/`FillStock` through the normal Command remote. Customers/orders spawned by the game itself (not seeded orders).
- Default theme Lv.4: board screenshot shows top row Lemon Iced Tea / Chicken Rice / Pork Dumplings (F E D) and bottom Thai Tea / Fried Rice / Noodles (C B A); all six Cook prompts enabled with matching labels. Shift 1: `Won`, 9 served (4 at F), 3 strikes caused by test-tool downtime while diagnosing. Shift 2: 16 served, 0 strikes, Perfect grades; D (Pork Dumplings) x4, E (Chicken Rice) x3, F x3 plus A/B/C cooked and served; backroom refill for MK_DUMPLINGS at D worked; then closed with `OUT OF STOCK` once all stock was used (correct behaviour).
- Cozy Cafe (Lv.4): theme walls/lamps, "COZY CAFE MENU" board and station labels all match (F Strawberry Milkshake, E Cafe Cheeseburger, D Gingerbread Cookies, C Cafe Latte, B Club Sandwich, A Croissant). The shift resumed from the earlier OUT OF STOCK close (156 s left, by design) and finished `Won`, 17 more served, 0 strikes; A/B/C/E/F cooked+served, D got no order. Visual issue confirmed: station gear is still noodle pot/wok/tea bar (burger on a wok) — the known theme-specific gear item.
- Japanese Night and Space Bistro (Lv.4): screenshot check only — "MIDNIGHT RAMEN" / "COSMIC MENU" boards, theme wall colours and all six station labels/dish models matched board order. No shift played.
- Test-tool finding (not a game bug): after a scripted camera, the default camera stopped following teleports, so ProximityPrompt selection used the stale camera and the bell/Cook holds did not fire. Fixed in the QA tool by moving a scripted camera with each teleport.
- Server LogService: 0 errors (ConfigService missing-key notices and the installed plugin's HttpEnabled message only).
- Checkpoint: Stop; 33-asset export vs `assets/`: 0 differences; verify_repository OK (29/33/62); bridge `synced`, no pending. `sync_bridge.py check` still stops at the older staged StyleRenderer copy in the Git index. No Save/Publish.
- Not tested: multiplayer (needs a Studio Local Server with 2+ players started by the user), Lv.5/Legend stars, Signature Rice menu, the other 7 themes in Play, phone layout at Lv.4, live server.

## Shelf signs + menu board order — 2026-10-27
- Main-session review after the subagent: Edit Source contained both changes; Play screenshots confirmed menu cards Thai Tea / Fried Rice / Noodles above stations C B A (A rightmost) and backroom signs above the racks with ingredients visible. That review Play/Stop set the bridge SceneDirty again; re-export of all 33 assets vs `assets/`: 0 differences. SceneDirty left for the user to acknowledge.
- Environment: Studio Play (sandbox, single client), PlaceId 120399989321685 / UniverseId 10772566896, Shop1 Lv.1 default theme. Scripted client camera, ScreenGuis hidden.
- Sync note: Studio had been reopened (new studio id) and the local sync server was not running. Before starting it, every Studio script was compared against `.sync/base.json` (all 29 equal; only the 3 edited files differed on disk). Started `tools/start_sync.py`; the installed plugin still fails (`HttpEnabled` / lacking capability LocalUser), so a fresh bridge session was bootstrapped through MCP from repo `Bridge.luau` + `.sync/plugin-config.json` (bundle served once from a temporary localhost server, token not printed, HttpEnabled restored). Each edit was confirmed in Studio `Source` before Play.
- Backroom (all 4 shops, server measurement): rack top 7.79, shelf signs 8.08–10.13, INGREDIENTS header 11.30–12.90, roof bottom 13.00 — no overlap. Screenshots from the aisle (eye ~6.5) and from a higher third-person angle: signs above the racks and readable, noodle sacks / vegetable crates / tea jars fully visible, INGREDIENTS header visible above the signs. An intermediate attempt (signs at the back of the rack top) was rejected because the top deck hid the dish-name line from eye height.
- TakeStock prompts on StockNoodles/StockRice/StockTea exist and Enabled=true in all 4 shops.
- Menu board: screenshot from the dining side shows cards Thai Tea, Fried Rice, Noodles left→right with Stations C, B, A on the right side of the counter (F, E, D locked on the left). Lv.2+ checked by building the board on a temporary ServerStorage probe model (MenuLevel 1/2/3/4/5/10/99, removed afterwards): Lv.2 top row D on the right; Lv.4+ top row Lemon Tea, Chicken Rice, Dumplings (F E D), bottom row Thai Tea, Fried Rice, Noodles (C B A). Real Lv.2+ shop not played.
- Output: no script errors (only existing ConfigService missing-key notices and the installed plugin's HttpEnabled message).
- Checkpoint: Play stopped; scripts `synced`, pending [], sceneDirty false (fresh bridge session); Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. `sync_bridge.py check` stops at the existing commit guard "Staged source differs from Studio: StyleRenderer.luau" (Git index holds an older staged copy; staging not touched). No Save/Publish.

## Guide/task card gap — 2026-10-27
- Emulator Play 685×338, touch: screenshot shows ~15 px between the guide and OPEN SHOP card; the card's right edge stays left of the jump button; KITCHEN above jump unchanged.
- Process note: the first Play started before the bridge had pushed the edit into Studio (running client source still had `.4+8`); the status file's disk hashes are not proof of the Studio push. Verified Edit `Source` contained the change, then replayed. Check Studio source before Play after edits.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. SceneDirty still set. No Save/Publish.

## Larger phone text — phone verified 2026-10-27
- User-started Play with Device Emulator: 685×338, TouchEnabled=true, guide UIScale 1.34, KITCHEN at (1,-16,1,-102). Screenshot: guide and OPEN SHOP card text clearly larger and readable; KITCHEN above the jump button; thumbstick ring visible; OPEN SHOP card right of the thumbstick zone and left of jump.
- Observations: guide and task card now sit edge-to-edge (≈2 px gap) and the guide's left part still lies over the dynamic-thumbstick zone near the ring. Cosmetic; not changed.
- No code changed in this check. Play stopped afterwards for the checkpoint.

## Larger phone text — 2026-10-27 (phone render not verified)
- MCP-started Play did not pick up Device Emulator twice (1630×761, TouchEnabled=false). Desktop screenshot confirms the non-touch layout is unchanged (KITCHEN [M] bottom-left, guide below stock card, task card bottom-centre) and no new Output errors.
- Phone check pending: needs a user-started Play with the emulator on (earlier pattern that worked). Expected at 685×338: guide/task text at ~.71 effective scale (was ~.53), task card ~256×70 px right of the thumbstick zone, KITCHEN above jump.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. SceneDirty still set. No Save/Publish.

## KITCHEN button on touch — 2026-10-27
- Environment: Studio Device Emulator phone (685×338, TouchEnabled=true; emulator also reports keyboard/mouse), single client. TouchGui: DynamicThumbstickFrame covers the left 40% / lower two-thirds; JumpButton 70px at (1,-95,1,-90).
- Result: button text "KITCHEN", 124×40 at (1,-107,1,-24) anchor (1,1); screenshot shows the thumbstick ring unobstructed bottom-left, KITCHEN left of the jump button and right of the OPEN SHOP action card, guide beside the stock card.
- Not tested: tapping the button on the emulator/real device (Activated wiring unchanged), cooking-active and portrait positions, Thai locale, desktop after the change (non-touch path only switched to name lookup).
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. SceneDirty still set. No Save/Publish.

## Phone emulator verification — 2026-10-27
- User started Play manually with Device Emulator on: viewport 685×338, TouchEnabled=true, mobile thumbstick/jump visible. MCP-started Play also picked up emulation later in the session (685×338).
- First fix failed visually: a red marker parented to the guide rendered over the stock card while MCP-read AbsolutePosition claimed it was beside it — AbsolutePosition across ScreenGuis is not trustworthy under emulation. Reworked to canvas math (see CHANGELOG); after Stop/sync and Play, the screenshot shows the guide to the right of the stock card with rows A/B/C all visible.
- Remaining phone UI observations (not fixed): KITCHEN [M] button covers the left thumbstick ring and still shows the keyboard hint; small body text in guide/OPEN SHOP cards; portrait, cooking timing button and mall/management windows not checked.
- Desktop after the canvas rework not re-captured (emulator stayed on); by the same canvas math desktop 1630×761 keeps the guide below the stock card (guide top ≈455 vs card bottom ≈452 canvas units, a narrow margin).
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. SceneDirty still set. No Save/Publish.

## Phone re-check attempt — 2026-10-27 (blocked)
- User re-enabled Device Emulator; an MCP-started Play still reported ViewportSize 1630×761 for 5 consecutive seconds (TouchEnabled=false), so the guide/stock-card fix could not be confirmed at phone size. Desktop layout unchanged (guide y 483 below stock bottom 472). Suspected cause: emulation not applied to MCP-started Play sessions or reset on Play start; next try: user starts Play manually with the emulator on, then inspect via MCP. No changes.

## Phone Device Emulator check — 2026-10-26 (partial)
- Second attempt: Play client reported ViewportSize 732×448 (landscape phone size) but TouchEnabled=false and no TouchGui, so touch-only layout code (`layoutTouch`, thumbstick) did not run. Two screenshots were captured before emulation switched back to 1630×761 mid-session (cause unknown; possibly the scripted camera/MCP camera reset).
- Phone-size findings: storefront awning/lights/backdrop decor read fine; the FIRST-SHIFT guide card overlapped the FRONT / BACK stock card (C row hidden); KITCHEN [M] button is large relative to the screen and still shows the keyboard hint; small body text (guide instruction, OPEN SHOP subtitle) is near the readability limit.
- Fix: guide now moves beside the stock card when they would overlap. Desktop 1630×761 re-checked: guide at y 483 below stock card bottom 472, unchanged. **Not re-verified at phone size** because emulation was off.
- Not tested: real touch device/thumbstick overlap with the bottom-left KITCHEN button and guide, portrait, cooking timing button on touch, mall/management windows at phone size.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); 33-asset export vs `assets/` **0 differences**. SceneDirty still set. No Save/Publish.

## Phone Device Emulator attempt — 2026-10-26 (blocked)
- User reported switching Studio's Device Emulator to a phone, but both the Edit and Play client camera reported ViewportSize 1630×761 with TouchEnabled=false, KeyboardEnabled/MouseEnabled=true and no TouchGui; the Play screenshot showed the desktop layout. Emulation was therefore not active in the viewport MCP reads, so no phone look/UI result was recorded. No source/asset changes; Play stopped.

## Decor performance / phone-size check — 2026-10-26
- Environment: connected TEST Studio, single-client Play on the developer PC (60 FPS cap). No phone, Device Emulator or low graphics-quality run: Device Emulator cannot be switched through MCP and Studio quality settings were not changed. The Studio viewport (~2.14:1) roughly matches phone-landscape framing, but UI scale/text size on a real phone was not checked.
- Inventory: workspace 5,484 parts (StreamingEnabled=true); decor added today ≈2,200 parts (StationGear 560, Trees 519, TownDetail 396, MallInterior 319, Storefront 232, citizens 261 vs ~84 before), 21 extra PointLights (90 total, 0 with shadows), 755 Neon parts, 33 emitters.
- Render cost, decor shown vs hidden on the client (2 s samples): town 4.05/1.12 vs 4.55/1.51 ms CPU/GPU, mall 4.02/1.22 vs 3.94/1.43, kitchen 4.42/1.65 vs 4.47/1.61, shop row 5.76/2.18 vs 4.71/1.79 (largest delta). Chase-light tick 0.67 ms every 150 ms for all four shops.
- After tweaks (distance-culled chase loop, no redundant writes, small decor without shadows): shop row 4.30 ms CPU / 0.64 ms GPU; Shop1 bulbs still change colour between samples; tree decor 423 of 519 parts no longer cast shadows.
- Risk/heuristic: PC numbers do not predict phone FPS; low-end phones may still feel the ~2,200 extra parts in the dense shop row. If a real device shows drops, next levers are fewer fairy lights/tree extras or client-side culling of far decor.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences**. Bridge SceneDirty still set (user to acknowledge/restart). No Save/Publish.

## Trees, bushes and fairy lights — 2026-10-26
- Environment: connected TEST Studio, single-client Play. Extras: 108 per shop (e.g. Shop1), 87 in MidnightCity park. Screenshots: alley between Shop1/Shop2 tree rows and the park — round/small/pine/cluster/blossom/autumn variants, bushes with flowers and lit fairy-light strings all visible.
- Not tested: a shop with Dining Area/Space upgrades (right-row extras shifting via `TreeRowDecor`), mobile performance (~520 extra parts across shops + park), multiplayer.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences** (runtime-only). Bridge SceneDirty still set (user to acknowledge/restart). No Save/Publish.

## Mall interior / windows — 2026-10-26
- Environment: connected TEST Studio, single-client Play. MallInterior ~300 parts. Screenshots: street view through both windows (grocery aisles left, fridges/snack island right), interior from entrance, fridge close-up.
- Iterations: interior lights at Brightness 1.3 washed the room out → 0.5; first fridges were solid boxes hiding the bottles → open-front cabinets with shelves and 70%-transparent doors; banner wrapped with a bullet → shortened to "FRESH INGREDIENTS 24/7".
- Regression: holding the real SuppliesCheckout prompt still opened the MidnightMall window (MallPanel visible, Prep/Kitchen/Drink kits listed).
- Not tested: walking collision around the new shelves/carts, courier visitor route into the mall, mobile performance, multiplayer.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences**. Bridge SceneDirty still set (user to acknowledge/restart). No Save/Publish.

## Full shift after station equipment change — 2026-10-26
- Environment: connected TEST Studio sandbox, one desktop client, fresh sandbox profile (TutorialStep 1, Bank 500, Lv.1). Temporary client autoplayer (in-memory `_G`, removed by Stop) teleported the character to each spot, held the real ProximityPrompts (`InputHoldBegin/End`) for bell/Cook/Serve/FuseBox/Radio/Ward, and sent `CookSkill`, `TakeStock`, `FillStock` through the normal Command remote with ±0.08 random aim error. Server validation unchanged.
- Result: full 300-second shift completed, `Phase=Won`: 13 served, 1 strike, shift cash $1130, Bank 500→2010. All 13 CookSkill calls accepted (Perfect 94–98 / Good 87 range). Cook + serve worked at Stations A (Noodles), B (Fried Rice), C (Thai Tea); backroom refills worked for C and A; Lv.2 reached mid-shift and an MK_DUMPLINGS order routed to Station D (enabled, refill accepted). Events handled: BLACKOUT, WHISPER, SHADOW, BLACKOUT. Station gear (CanQuery=false, prompts RequiresLineOfSight=false) did not block any prompt; no script errors in Output (only ConfigService missing-key warnings and sync messages).
- Tool artifacts, not game bugs: early Cook presses and two refill commands failed until the server caught up with the teleported position (0.25 s wait too short); once the refill failed the autoplayer kept the crate and did not retry, so the Station D dumplings order waited (OrderUnavailable, patience frozen) until a manual fill at 0:21; that order was not cooked before time ran out (the single strike came during the final BLACKOUT window).
- Not tested: normal walking/pathing, Station D cook completion, set meals, mobile, multiplayer.
- Checkpoint: no source/asset changes this run; scripts `synced`, pending []; 33-asset export vs `assets/` **0 differences**. Bridge SceneDirty still set (user to acknowledge/restart). No Save/Publish.

## Cooking station equipment — 2026-10-26
- Environment: connected TEST Studio, single-client Play. Gear part counts: A/D 22, B/E 27, C/F 20. Screenshots: front row close-up, gameplay camera from behind the player (steam visible above pots), pot/wok close-up.
- First pass had a white-looking pot and a pancake-looking wok; darkened steel, shrank pot, added wok rim/larger rice/bigger flames and re-verified. Cook prompts still present (A/B/C enabled, D locked at Lv.1 as before).
- Not tested: a full cook/serve cycle after the change, theme menus with non-noodle/rice/tea dishes (gear is per kit, so e.g. cafe/pizza themes still show pot/wok/tea gear), mobile performance, multiplayer.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences** (runtime-only). Bridge SceneDirty still set from Play/Stop (user to acknowledge/restart). No Save/Publish.

## Town building lighting/detail — 2026-10-26
- Environment: connected TEST Studio, single-client Play. TownDetail part counts: Apartments 116, Market 76, Clinic 68, Office 69, Bus Terminal 67. Screenshots: street overview toward Apartments/Market/Clinic, Apartments entrance close-up, Clinic, Bus Terminal.
- Iterations: first window colours bloomed to near-white → darkened palette and re-verified; departure board overlapped a window and wrapped → moved/resized to two lines. A scripted text edit briefly put a raw newline inside a Luau string on disk during Play; fixed before Stop, and the synced/verified source contains `
`.
- Not tested: mobile performance with ~400 extra parts and ~15 PointLights, multiplayer, rain-event fog look.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences** (runtime-only decor). Bridge SceneDirty still set from Play/Stop (user to acknowledge/restart). No Save/Publish.

## Citizen faces and arms — 2026-10-26
- Environment: connected TEST Studio, single-client Play. All 12 citizens build 23 parts (was 7). Close-up screenshots while walking confirmed face on the walking side, readable eyes/blush/smile, cap and bun styles, skin-tone hands under streetlights.
- First Play started before the bridge pushed City.luau (Studio still had old source); stopped, confirmed Studio source, replayed. Wait for sync before Play.
- Not tested: walking animation (citizens still glide), mobile/perf with 12×23 parts, multiplayer.
- Checkpoint: scripts `synced`, pending []; Rojo build + `verify_repository.py --xml` OK (29/33/62); full 33-asset export vs `assets/` **0 differences** (citizens are runtime-only). Bridge SceneDirty still set from Play/Stop (user will acknowledge/restart). No Save/Publish.

## Storefront decor — 2026-10-26
- Environment: connected TEST Studio, single-client Play (sandbox). Screenshots from street, side, close-up and gameplay camera.
- Verified: all four shops build 58 Storefront parts; Shop1 owner sign `CHAMPNOHELL'S KITCHEN`; owned Shop1 bulbs change colour between 0.16 s samples (chase); vacant Shops 2–4 warm static; synthetic `StorefrontPower=false` on the server (attribute only, not a full BLACKOUT event) turned all Shop1 bulbs non-neon; awning fade LTM 0.85 for Shop1 with camera at (4,7.5,-17), Shop2 unaffected; default gameplay camera inside the shop shows the awning as an unobstructed top frame. First frame version was hidden by roof/awning; moved inside the board edges and re-verified.
- Not tested: real BLACKOUT event cycle, multiple clients/other owners, mobile performance, themed shops (decor colours are fixed, not theme-tinted).
- Checkpoint: scripts `synced`, pending []; Rojo build (.rbxl/.rbxlx) and `verify_repository.py --xml` OK (29/33/62); full 33-asset Edit export vs `assets/` **0 differences** (decor is runtime-only, generated by ShopService). Bridge SceneDirty remains set from Play/Stop and Edit captures; clearing it via MCP was denied by the tool permission classifier, so `sync_bridge.py check` still reports the scene commit guard. Remaining step: acknowledge SceneDirty (review shows 0 differences) or restart the bridge per SYNC.md. No Save/Publish.

## Youth-perspective visual/model review — 2026-10-26
- Environment: connected TEST Studio (PlaceId 120399989321685), single-client Play, scriptable QA camera (client-only RenderStep bind, HUD hidden for shots); Edit-mode overview capture. Heuristic review as an age 10–15 player, not child-user research.
- Captured: own shop exterior/interior, cooking stations + food props, backroom shelves, Kitchen 2 vacant, town buildings (Apartments/Corner Market/City Clinic), Midnight Mall exterior/sign, citizen NPCs.
- Findings (no changes made): shops/town are flat untextured boxes; town buildings too dark with flat windows; citizen NPCs have no face/arms (customers do have eyes/hair/arms); cooking stations are plain grey crates with tiny labels; backroom shelf signs hide ingredients; mall is mostly empty with opaque windows and stretched sign; blocky tree wall; owner sign shows `champnohell'S` capitalization; menu board order (Noodles left) is opposite station order (Station A right).
- Checkpoint: Play stopped; scripts `synced`, pending []. Stop/Play and Edit captures set bridge SceneDirty. Full 33-asset export (MidnightCityModules exported shallow, scripts stripped as in prior reviews) vs `assets/`: **0 differences** (previous staging kept at `.sync/scene-review/assets.prev-20261026b`). Clearing the plugin's in-memory SceneDirty flag via MCP was denied by the tool permission classifier, so `sync_bridge.py check` still reports the scene commit guard; remaining step: user acknowledges SceneDirty (review already shows 0 differences) or restarts the bridge session per SYNC.md. Pre-existing staged-index guard (ShopService) unchanged. No source/assets changed. No Save/Publish.

## StationIcon_Ward removal / scene checkpoint resolved — 2026-10-26
- Usage audit: the only reference is the HUD task highlight (`shop:FindFirstChild("StationIcon_"..target.Name) or target`); StyleService/StyleShop only touch cooking-station icons. In Play, the server moves `Ward` behind the radio (e.g. Shop2 Ward 106,2.1,-8) while the Edit-mode `StationIcon_Ward` stays at its old spot (102,9.2,7.3), 17.4 studs away — so in Shops 2–4 the SHADOW highlight pointed at the wrong place. Shop1 (icon already missing) highlighted correctly.
- Removed `StationIcon_Ward` from Shops 2–4 in Edit (one ChangeHistory recording); 0 remain. Play check: with Event=SHADOW the client `NextAction` highlight adorns `Shop1.Ward` behind the radio (local-only attribute preview; full SHADOW event not replayed).
- Scene review: full 33-asset export vs `assets/` showed exactly 12 removals (4 icon Models + 8 Parts), nothing else. Promoted the reviewed staged `assets/Workspace/MidnightShops.rbxm`, rebuilt (.rbxl/.rbxlx), `verify_repository.py --xml` OK (29/33/62), re-compare **0 differences**. Then cleared the MCP-bootstrapped bridge SceneDirty flag. Final status: `synced`, pending [], SceneDirty=false.
- `sync_bridge.py check` still stops only at the commit guard: the Git index holds older staged copies (now ShopService first) than the Studio-matching working tree. Stage reviewed changes before committing. No Save/Publish.

## First-session fixes: patience freeze / refill lesson / next-level goal — 2026-10-26
- Environment: connected `Midnight Food Court [TEST]` Studio sandbox (Studio had been reopened; new MCP connection id), one desktop client, fresh sandbox profile. Confirmed PlaceId 120399989321685 / UniverseId 10772566896. Before pushing edits, checksummed all 29 Studio scripts against `.sync/base.json` and disk: Studio equalled base for every script, only the 5 edited files differed on disk (no conflict).
- Sync infrastructure: the local sync server had stopped and was restarted with `tools/start_sync.py`; the installed plugin still cannot write HttpEnabled (`lacking capability LocalUser`), so a fresh bridge session was bootstrapped through MCP from repo `Bridge.luau` + `.sync/plugin-config.json` (bundle served once from a temporary localhost server, token not printed, HttpEnabled restored). Status became `synced`; all 5 edits verified present in Studio.
- Patience during tutorial: after opening (TutorialStep 2, THAI TEA order) the player stayed idle 15 s; Patience stayed 1.000 and no strike. Tutorial order cooked/served normally (Bank 500→538).
- Patience during events (after TutorialSkip): BLACKOUT started at Patience 0.858; after the event cleared Patience read 0.867 (no drop for the event duration). The blackout's own repair timer still expired and gave its existing strike (unchanged, intended).
- Refill lesson: played until THAI TEA front stock was 0 with back stock 6. Guide showed `NEW • REFILL 1 / 2`, task card `REFILL FROM BACKROOM / Go to shelf C / DRINKS` (screenshot reviewed, Skip hidden). Walked by PathfindingService waypoints to the shelf (2.3 s), actual prompt hold took the crate → guide `NEW • REFILL 2 / 2 … STATION C`; walked to Station C (4.4 s), prompt hold refilled FrontTea 0→3, `RefillTaught=true`, guide hidden, Patience ~0.99 throughout.
- Shift end: completed the shift (10 served, reached Lv.2 mid-shift). SHIFT COMPLETE panel showed `$619 • 10 served` and `15 more orders to Lv.3 • unlocks Chicken Rice`; all labels TextFits=true (screenshot reviewed). Server/client error log: 0 errors.
- Not tested: the Lv.1 wording ("N more orders to Lv.2 • unlocks Pork Dumplings") as a screenshot, Lv.5/star wording, mobile/narrow layout of the taller result card, Thai locale, multiplayer (crew members see the owner's TutorialActive patience freeze), live server, Save/Publish. TutorialActive freezes patience for the whole 5-step guide including the Upgrade Desk step, so a player who never buys an upgrade or skips has no order timer pressure until they do.
- Checkpoint: Rojo builds + `verify_repository.py --xml` passed (29 scripts / 33 assets / 62 paths); bridge `synced`, no pending. **Incomplete:** the new bridge session reports SceneDirty=true. Full 33-asset export to `.sync/scene-review/assets` (previous staging kept at `assets.prev-20261026`) compared with `assets/`: 3 differences — Edit-mode `Workspace/MidnightShops/Shop1/StationIcon_Ward` (Model + 2 Parts) exists in `assets/` but is missing from Studio; Shops 2–4 still have it. This session made no Edit scene changes; the removal predates or is outside this session. Both sides preserved, SceneDirty not cleared, pending user decision (restore into Studio from asset, or accept removal and update the asset). Commit guard also still reports the pre-existing staged-index mismatch.

## Youth-perspective full first-shift playtest — 2026-10-26
- Environment: connected `Midnight Food Court [TEST]` Studio sandbox, one desktop client, fresh profile (TutorialStep 1, Bank 500, Lv.1). Confirmed PlaceId 120399989321685 / UniverseId 10772566896; bridge `synced`, no pending, SceneDirty=false before and after. Heuristic review from the perspective of ages 10–15, not research with child participants and not measured analytics.
- Method: opened the shop by walking to the bell, then cooked/served the tutorial order with real prompt holds. From 2:44 left, a temporary client autoplayer (in-memory `_G` helpers, gone after Stop) walked to prompts, handled events and sent `CookSkill` through the normal Command remote with a random ±0.12 aim error around the gold target to imitate an average child's timing. Server validation was unchanged.
- Result: full 300-second shift completed (`Phase=Won`): 7 served, 2 strikes, Shop funds 500→1040, shift payout $420, Journey 7/8 — one order short of Lv.2. Grades Good 70 (practice) then Good 84–85 and Perfect 99–100. Events observed: BLACKOUT, WHISPER, SHADOW roughly every 45 s; customers included a Dinner Party (3 guests) and Riley (Regular, Friend Lv.1 +15%). Typical order cycle ~13–15 s plus ~5 s customer gap.
- Positive for ages 10–15: rising funds and COMBO ×6/Perfect pop-ups feel rewarding; event variety and party/regular customers break repetition in the first shift; nighttime look and large dish cards are clear.
- Friction: (1) the first two strikes happened in the first ~90 s while the tutorial/order/blackout were all competing (tutorial 5/5 asks for the Upgrade Desk while the blackout card and a waiting order are shown); the strikes were partly caused by QA tool delay, but the order timer has no grace during the tutorial. (2) Front stock (3 per kit) ran out at ~3:30 into the first shift; A and B reached 0 and the task card showed MENU UNAVAILABLE while Riley waited — first-time players meet the backroom refill loop under time pressure with no tutorial step for it. (3) The SHIFT COMPLETE panel shows only `$420 • 7 served` and does not say "1 more order to Lv.2", so a near-miss reads as a dead end. (4) Cook prompts did not trigger while the camera faced away from the station (Studio MCP observation; normal players usually face the station).
- Heuristic retention estimate: typical first-time 10–15-year-olds ~8–12 minutes (one shift plus part of a second, likely leaving around the stock-out/near-miss), 20–30 minutes for players who reach Lv.2 and unlock a new dish in shift 2. Not measured.
- Not tested: backroom refill by normal walking (autoplayer's direct MoveTo got stuck against the station row, so refill attempts after 1:28 failed — automation limitation, not a confirmed game bug), shift 2/Lv.2 promotion, mobile/device emulator, multiplayer, live server, paid purchase, Save or Publish. No game source or assets changed.
- Checkpoint: after Stop, status `synced`, pending [], SceneDirty=false. `python tools/sync_bridge.py check` still stops at the pre-existing commit guard (Git index has older staged Inventory/HUD/Management copies than the Studio-matching working tree); not changed in this session.

## Mall supply window / multi-crate trip / kit labels — 2026-10-25
- Environment: connected `Midnight Food Court [TEST]` Studio sandbox, one desktop client. Confirmed PlaceId 120399989321685 / UniverseId 10772566896; 29 scripts synced before and after edits (no pending/conflicts).
- Kitchen [M] navigation now Overview/Staff/Quests/SHOP/GET GEMS/More (no Supplies); `OpenMidnightManagement:Fire("Stock")` lands on Overview with the info-only supplies card (screenshot reviewed).
- Actual client hold on the mall `SuppliesCheckout` prompt opened the separate MallPanel with Kitchen panel hidden; cards listed Prep/Kitchen/Drink kits with dishes (A Noodles + Lv.2 Pork Dumplings, etc.).
- Real `Command` remote: NOODLES:3, THAI TEA:2, FRIED RICE:3 succeeded (Bank 500→140, Carrying 8/8, Items 18/18/12); FRIED RICE:4 at 5/8 rejected with "3 more"; 0 and 99 rejected; buttons showed "Hands full • deliver first". Rapid calls hit the existing rate limit as expected.
- Walking to Shop1 backroom auto-closed the mall window; an actual hold on the Drink kits shelf stored the whole delivery (Back 6/6/6 → 24/24/18), cleared the carried crate.
- Runtime MenuLevel=2 on Shop1 → HUD stock rows `A D / B / C`; synthetic Phase=Closed + CloseReason=OUT OF STOCK showed "BUY SUPPLIES / Go to the BUS stop, then buy supplies at the MALL" fully inside the task card (TextFits=true, screenshot reviewed). No console script errors.
- Not tested: mobile/narrow layout of the mall window, gamepad, crew member (non-owner) and visitor-courier views in a real second client, multiplayer, bus ride with a full delivery, Thai locale strings for the new window. Runtime QA state reset by Stop Play.
- Checkpoint: Rojo build + `verify_repository.py --xml` passed (29 scripts / 33 assets / 62 paths). SceneDirty was already set before this session; exported all 33 mapped Edit assets to `.sync/scene-review` and compared against `assets/`: **0 differences** (previous staging kept at `.sync/scene-review/assets.prev-20261025`). The running plugin flag cannot be cleared without a bridge restart, so `sync_bridge.py check` still reports COMMIT BLOCKED (scene) while scripts are `synced` with no pending changes. Follow-up (user-approved): stopped the MCP-hosted bridge session via `_G.MidnightRepoSyncControl.Stop()` and started one fresh session from repo `tools/studio_sync/Bridge.luau` + `.sync/plugin-config.json` (bundle fetched once from a temporary localhost server, then removed; token not exposed; HttpEnabled restored). Fresh status: `synced`, no pending, `sceneDirty=false`. `sync_bridge.py check` now stops only at the commit guard because the Git index holds older pre-session staged copies of HUD/Management/Inventory (working tree = Studio). Stage the reviewed changes before committing. The installed plugin's old-token session (seen as 403 in Output) cannot authenticate and is not counted. No Save/Publish.

## Cooking F timing input / client-server marker reconciliation — 2026-10-25
- Confirmed connected TEST PlaceId 120399989321685 / UniverseId 10772566896 and successful pre-edit live sync checkpoint. Source-only fix; no Edit scene/model changes.
- Diagnosis: the UI marker used the client-visible clock, while `Experience.Skill` scored only the server receipt time. Frame/network delay could therefore move the evaluated phase outside the gold zone after the player pressed F on it. ContextActionService also had no fallback if a higher-priority binding consumed F.
- Client now submits its displayed marker phase with `CookSkill`. Server still requires an active cook, one unused hit, correct shop membership and proximity, accepts only a finite 0–1 phase within 0.12 of its authoritative phase, and otherwise scores the authoritative phase. A debounced `UserInputService.InputBegan` F fallback shares the same one-request timing action.
- Runtime normal-script QA bridge armed the actual ShopService/Experience state; with the client-visible phase inside the gold interval, a real client F keypress produced `SkillHit=true`, `Perfect`, 97/100. An earlier off-zone F produced Good 68/100, confirming input registration and continuous scoring rather than unconditional success.
- Temporary QA Scripts/BindableFunctions were removed by Stop Play. Rojo XML/source verification and a fresh final live sync checkpoint passed with no pending changes, conflicts or SceneDirty. No mobile/gamepad, multiplayer latency, Save or Publish test.


## Youth-perspective follow-up playtest — 2026-10-25
- Environment: connected `Midnight Food Court [TEST]` Studio sandbox, one desktop client. Confirmed PlaceId 120399989321685 / UniverseId 10772566896 and a successful 29-script sync before Play. This is a heuristic review from the perspective of ages 10–15, not research with child participants.
- Replayed the opening flow: held E at the bell, received a Noodles order, cooked at Station A, completed the no-penalty practice as Good 70/100 without a timing input, carried and served the meal. Shop funds rose 500→538 and Journey progress 0/8→1/8 in about 40 seconds after opening.
- Positive observations: the large dish image, persistent task card, station letter/name, carrying panel, reward total and progress bar make the first success easy to understand. The nighttime shop has a strong identity and the first reward arrives quickly.
- Retention concern: after the first order the tutorial immediately sends the player to the backroom Upgrade Desk. The core action is already exposed as fetch/interact/serve, while Lv.1 has only three recipes; without stronger short surprises, choices, collection goals or visible near-term unlock previews, repetition is likely to become noticeable during the first or second five-minute shift.
- Heuristic session estimate: many first-time 10–15-year-old players are likely to tolerate roughly 5–10 minutes in the current solo Lv.1 loop; players attracted by restaurant progression may continue 15–25 minutes. This estimate is an inference from this single-client run and the documented pacing, not measured retention analytics.
- Scope/limitations: runtime character repositioning was used after automated pathfinding could not route to the bell, so normal walking/path discovery was not validated. No full shift, organic promotion, mobile/device emulator, multiplayer, live server, paid purchase, Save or Publish test. No game source/assets were changed.

## First-shift clarity / training grace — 2026-10-25
- Confirmed connected TEST PlaceId 120399989321685 / UniverseId 10772566896 and passed the required pre-edit live sync checkpoint after updating the Git index to the already-synced Studio source. No Edit scene/model changes were made.
- Single-client Studio sandbox, actual first-shift flow: with a Noodles order at TutorialStep 2, a validated `TakeStock` request for Fried Rice was rejected with `Wrong ingredients for Noodles. Follow the order icon to STATION A.` No wrong crate was created.
- Actual cooking with no F/tap input during training completed as Good 70/100, carried the correct meal, and displayed `PRACTICE COMPLETE • GOOD 70/100` rather than Poor. The redesigned timing panel and guide were visually reviewed while cooking: `PRESS F / TAP WHEN WHITE REACHES GOLD`, gold target, moving white marker, and practice/no-penalty explanation were visible.
- Regression after TutorialSkip: an actual Thai Tea cook with no timing input completed as Poor 0/100, confirming the grace applies only to training. Normal timed-hit qualities were not exhaustively replayed in this session.
- Rojo XML build and all 29 source round-trips passed before Studio QA. Single-client desktop only; mobile touch sizing and multiplayer simultaneous stock handling remain untested. No paid transaction, Save or Publish.


## Single rear-wall station row — 2026-10-25
- Connected TEST PlaceId 120399989321685 / UniverseId 10772566896; successful pre-edit source audit. Earlier playtest's staged StyleRenderer mismatch was not used to overwrite current source; current live/disk audit passed before edits.
- All four plots: six bases share Z, width 4.1, .3 gaps and .15 rear-wall clearance. Final base ends .2 stud before doorway's left edge, preserving the existing doorway width. Six cooktops per plot match their bay X/Z and fit its width; original floating tops removed through relocation.
- Sandbox rank/theme fixtures checked all 66 themed/default dish previews plus Signature Rice against bay width/depth; all fit. Labels now fit base width. Lv.1 and Lv.2 desktop screenshots reviewed; Lv.2 D remained unlocked, E/F locked.
- Actual E at wall-row D cooked/held MK_DUMPLINGS, shared front stock three→two. Initial inputs with camera facing away did not trigger; oriented character/camera toward station before successful input. This is a seeded single-client sandbox order, not organic progression or a general interaction-ambiguity fix.
- Character_navigation from side aisle to stock entrance succeeded. Steam identity mapping reviewed statically; no separate particle/multiplayer/mobile test. Runtime QA scripts removed by Stop. Final XML/source round-trip and fresh full sync checkpoint checked; no Save/Publish.

## Youth-perspective first-session playtest — 2026-10-25
- Environment: connected `Midnight Food Court [TEST]` Studio sandbox, one desktop client. Confirmed PlaceId 120399989321685 / UniverseId 10772566896. This was a heuristic playtest from the perspective of a 10–15-year-old, not research with child participants.
- Played the opening flow with normal keyboard input: opened the five-minute shift, received a Thai Tea order, interacted with Station C, carried the finished drink and served it. Bank rose 500→526 and career progress 0/8→1/8. A blackout interruption appeared during the second order and the fuse-box interaction cleared it.
- Positive observations: the nighttime identity is distinctive; the large task card and dish imagery make the next goal easy to recognize; the first reward arrives quickly; the early interruption breaks up the cook/serve loop.
- Friction observed: the initial cooking attempt completed at Poor 0/100 without making the timing action sufficiently obvious. During the Fried Rice order, interaction around the tightly grouped stations/stock area resulted in carrying Noodles ingredients and the HUD redirected to Station A, creating a mismatch between the active order and task guidance. This is likely confusing for younger players even though the stock system is internally valid.
- Pacing review: one shift is 300 seconds, orders allow 40 seconds, disturbances are scheduled every 45 seconds, and the first promotion requires eight served orders. The five-minute session length is suitable, but Lv.1 has only three recipes and the repeated fetch/cook/serve loop risks feeling repetitive before promotion if interaction mistakes consume customer patience.
- Scope/limitations: session ended early after the second-order interaction issue; no full-shift completion, organic promotion, mobile/device-emulator, multiplayer, paid purchase, Save or Publish test. Runtime character repositioning was used to reach interactions, so this does not validate normal walking/path discovery.
- Console was dominated by repeated missing ConfigService-key fallback warnings and local sync-plugin HTTP/capability messages; no new gameplay exception was identified in the captured output.
- Completion checkpoint is blocked: `python tools/sync_bridge.py check` reports staged `src/shared/ReplicatedStorage/MidnightStyle/StyleRenderer.luau` differs from Studio. The discrepancy was preserved and not overwritten. No Edit-mode scene/model changes were made.

## Six fixed cooking bays — 2026-10-25
- Confirmed connected TEST PlaceId 120399989321685 / UniverseId 10772566896, successful pre-edit live script audit. Runtime-generated scene changes represented in maintained source; no Edit asset changes intended.
- All four kitchens generated six bases. Single-client sandbox normal server QA Script checked 11 menu sets x ranks 1–5 = 55 combinations: three/four/five/six/six enabled Cook prompts; exact SelectedRecipe/Station mapping, compatible stock IDs, unlocked dish models and visible locked-level labels. Additional default + four legacy theme checks x five ranks = 25 cases (five default cases repeated), covering 75 unique theme/rank combinations overall.
- Actual client E on shelf A took three Dumplings kits; E on D refilled front zero→three, then E cooked and held MK_DUMPLINGS, front three→two. Prompt/hint identifies D; final server Take notice explicitly says STATION D. Initial rapid reposition/input did not pick up; repeated after character/camera stabilization succeeded. These use seeded orders/profiles, not organic progression.
- Synthetic sandbox E/F refill actions succeeded for Chicken Rice/Lemon Iced Tea. Ready Lemon Tea model was at F and normal PickupPrepared succeeded. Bundle acceptance passed drink-first then Dumplings; initial incomplete test fixture lacked Score/Quality and was corrected before passing. SignatureEnabled at rank 3 selected Signature Rice at B. Server locked-menu validation reviewed; no malicious-remote/multiplayer exploit test claimed.
- Lv.1 desktop screenshot reviewed with six bases, ABC dishes and DEF locked signs. Character_navigation succeeded through the right-side aisle from front/middle to stock entry. No real-phone, full theme visual tour, owner-transfer or simultaneous crew cooking regression.
- Runtime QA scripts/BindableFunctions removed on Stop; final XML/source build and fresh full sync checkpoint checked. Save/Publish not performed.

## Pork Dumplings refill / ingredient context — 2026-10-25
- Confirmed TEST PlaceId 120399989321685 / UniverseId 10772566896. Pre-edit sceneDirty reviewed via fresh staged export of all 33 mapped assets and normalized comparison: zero semantic differences; export receiver stopped.
- Root cause: station callback passes expanded recipe ID to Inventory.Restock, which compared it directly with the shared crate Food ID (MK_DUMPLINGS vs NOODLES). Stock normalization now precedes both Take/Restock lookup/validation. Internal stock IDs remain shared station kit categories.
- Single-client sandbox normal QA Script seeded rank 2, MK_DUMPLINGS order, zero A front/six back. Real E at shelf A took three (back six→three); prompt read STATION A / Pork Dumplings ingredients, carried crate label PREP KITS / Pork Dumplings / 3 and SupplyRecipe=MK_DUMPLINGS. Real E at station A refilled front zero→three, removed crate; another E cooked and held MK_DUMPLINGS, front three→two. Initial local-bin-frame reposition landed badly; corrected world-space placement before successful interaction. No organic customer-spawn progression claim.
- Resolver checked all 67 recipes and simultaneous dumplings/lemon-tea bundle slots. Synthetic sandbox Take/Restock via recipe IDs also passed Chicken Rice (B), Lemon Iced Tea (C), legacy Noodles (A), rejecting wrong-slot refill without consuming the crate. Old transit bag without RecipeId resolved Dumplings correctly and returned stock.
- Expanded B/C empty-front shelf routing reviewed statically; no second-client/mobile or mall purchase regression. QA removed on Stop; Edit SceneDirty=false. Final XML/source build and fresh full sync checkpoint checked. No real purchase, Save or Publish.

## Separate Upgrade UI / complete-theme surface matching — 2026-10-25
- Confirmed connected TEST PlaceId 120399989321685 / UniverseId 10772566896 and successful pre-edit sync. Source-only changes; no Edit asset change.
- Temporary normal server QA Script asserted Profiles.Sandbox, seeded theme selection with Profiles.Mutate and purchased Space through validated commands. Compared seven backroom wall/office-divider sections against LeftWall and both BackroomFloor/ExpandedFloor against ShopFloor for exact Color, Material and MaterialVariant equality: 15 variants x three expansion levels = 45 passing cases. Variants include default, ten StyleCatalog themes and four legacy themes. Reflectance is copied by implementation but not separately asserted.
- Real client held E at work desk: separate MidnightUpgrade.UpgradePanel visible, KitchenPanel hidden, five cards (four upgrades + funds). Actual UI mouse click purchased Kitchen Lv.1; price/level/status refreshed correctly. M hid Upgrade and opened main management; generic OpenMidnightManagement Upgrade route did not open it. Revisited desk with E successfully. After final close-button color/backdrop adjustment, independent close mouse click hid Upgrade and backdrop without opening M.
- Desktop Upgrade layout screenshot reviewed. Retro Diner Dining Lv.2 floor and backroom walls visually reviewed; all-theme sweep checked properties rather than 45 individual screenshots. Runtime character repositioning used; no walking/path test. Responsive reflow implemented; real-phone/viewport-emulator QA remains pending.
- Temporary QA removed by Stop; Edit SceneDirty=false. Final Rojo XML/source round-trip and fresh full sync checkpoint checked. No multiplayer, real purchase, Save or Publish.

## Upgrade page reopened by M — 2026-10-25
- Confirmed TEST PlaceId 120399989321685 / UniverseId 10772566896. Pre-test sceneDirty reconciled by fresh staged export of all 33 mapped assets and normalized XML comparison: zero semantic differences; receiver stopped.
- Single-client Studio sandbox: actual E at work desk opened Grow your kitchen; M closed it, character moved to storefront, M reopened Kitchen overview. Revisited desk with actual E and purchased Kitchen level 1 through normal Command remote (Ok=true), then closed/reopened with M at storefront: Overview. Generic OpenMidnightManagement:Fire("Upgrade") also returned Overview.
- Escape was intercepted by Roblox core pause menu during QA; resumed before completing the M regression. No claim of Escape-close regression coverage. Movement used runtime character repositioning, not a walking/navigation test.
- Stop restored Edit, runtime QA left no persistent scripts/assets. Rojo XML/source verification and fresh full sync checkpoint checked. No mobile/multiplayer, Save or Publish.

## Shadow behind radio / purchased seating only — 2026-10-25
- Connected Studio TEST, PlaceId 120399989321685 / UniverseId 10772566896; single-client sandbox. Pre-edit scene guard reconciled by fresh export of all 33 mapped assets and normalized XML comparison: zero semantic differences. Export receiver stopped; maintained assets unchanged.
- Runtime sandbox QA seeded SHADOW through the normal event loop. Separate apparition stood three studs directly behind each plot's radio; original customer remained unchanged at the counter. Shop1 screenshot reviewed with customer and radio visible separately.
- Sampled all five ShopLight brightness values at different ticks; partial dimming varied and all remained enabled. Forced an expired event deadline: SHADOW and dimming persisted. Actual held E at the relocated Ward cleared SHADOW and restored every original brightness exactly; repeated successfully after final placement adjustment.
- Attempted E at Serve while carrying a seeded meal during SHADOW: meal retained, zero strikes, same guest/event. Closing during another SHADOW removed the apparition and restored lighting. Technician/shift-end/owner-transfer cleanup paths reviewed statically, not separately exercised.
- All four starting plots had zero DiningTable/UnlockedTable/TableTop objects. Career rank fixtures 1–5 with Space/Decor zero generated no rank tables. Normal validated Space upgrade commands then produced exactly one/two/three DiningTable objects at levels 1/2/3. Office chair is intentionally excluded from dining counts.
- QA Scripts/BindableFunctions removed with Stop; confirmed absent in Edit and SceneDirty=false. Final source XML round-trip/build and fresh full sync checkpoint checked. No multiplayer, real-phone, real purchase, Save or Publish; seeded fixtures do not establish organic progression testing.

## Lv.2 cooking / Dining Area — 2026-10-25
- Connected Studio TEST single-client sandbox, PlaceId 120399989321685 / UniverseId 10772566896. Pre-edit sceneDirty reviewed by staging all 33 mapped assets and normalized XML comparison (zero semantic differences); temporary export receiver stopped before implementation.
- Diagnosis: expanded recipes already route through MealBundles.StationFood, but station prompts/models showed the base theme dish; Dining canopy used a hard-coded lower height and three systems independently placed dining/rank/decor tables.
- Temporary normal server QA Script accessed the running ShopService/Profiles state, asserted sandbox, and seeded a rank-2 Pork Dumplings order. Real client saw A / Pork Dumplings and its canonical preview, held E at Station A, then held MK_DUMPLINGS after cooking. This is a seeded-order integration test, not an organically spawned customer/live progression test.
- Unparented shop fixture verified all 67 recipe selections/prompt names and active previews, concurrent dumplings+lemon-tea bundle previews and clearing of the completed slot. Fixture destroyed.
- Actual validated Upgrade commands exercised Dining levels 1–3; rank fixtures 2–5 (12 combinations) showed one/two/three tables, zero table/seat corners outside expanded floors, no old rank/decor table rows, matching roof height/thickness/depth, and matching roof seam. Decor 3 planter checks at all dining levels found zero planter/table/seat overlaps and zero planters outside the floor.
- Roof top Y=14 matches main roof; right-side crown clearance is at least .5 stud at Dining levels 2–3. Visual review of Dining level 2 completed.
- QA scripts/BindableFunctions disappeared after Stop; confirmed Edit SceneDirty=false. Final Rojo XML/source round-trip and fresh sync checkpoint checked. No multiplayer, real-phone, paid transaction, Save or Publish.

## Rank plaque/menu separation — 2026-10-25
- Confirmed target PlaceId/UniverseId in Edit; one connected Studio sandbox client.
- Actual Corner Kitchen plaque right edge x=-5 versus menu left edge x=-2.75: 2.25-stud gap in Shop1. Screenshot shows both rank text and all three starting dish cards unobstructed.
- Shared rank plaque placement applies to later tiers; no level progression replay performed. Stop Play, source XML round-trip and final sync checkpoint checked. No Save/Publish.

## Station base sign placement — 2026-10-25
- Connected Studio TEST, one sandbox client. Confirmed PlaceId/UniverseId in Edit before edits.
- All 12 StationGuide panels across four plots: local vertical offset 0, height within base bounds, .08-stud center offset in front of base face, AlwaysOnTop=false. Shop1 screenshot confirmed Station B attached to the front base below the cooking surface.
- Stop Play, XML source round-trip/build and final sync checkpoint checked. No gameplay/economy change, mobile/multiplayer, Save or Publish.

## Signs, white board clipping and rear lawn — 2026-10-25
- Environment: connected Studio TEST single-client sandbox; correct PlaceId 120399989321685 / UniverseId 10772566896 confirmed in Server before edits, followed by Stop and fresh sync audit.
- Diagnosed: WorldActions sign helper used AlwaysOnTop=true; office board/papers intersected the one-stud rear wall; expanded pavement and original rear grass overlapped at the same Y=1 surface.
- All four plots: four affected SurfaceGuis each with zero AlwaysOnTop=true; board-to-wall clearance .06 stud and papers entirely ahead of board. Pavement rear and grass front both z36, zero positive-area overlaps between any shop pavement and city GrassTiles.
- Visual review: complete cork board with three papers inside Office; outside rear wall occludes Upgrade/hiring text. Actual client navigated across rear grass successfully; before/after walking captures reviewed. Geometry check establishes removal of the coplanar overlap; no real mobile hardware test.
- Fixes are generated at runtime by maintained ShopService, including matching grass-tile trim. Stop restores the original Edit assets; final build/source round-trip and sync checkpoint checked. No Save or Publish.

## Ingredient-to-dish labels — 2026-10-25
- Environment: connected Studio TEST single-client sandbox, correct PlaceId/UniverseId confirmed during fresh 33-asset scene reconciliation.
- Pre-edit sceneDirty: staged all 33 current Edit assets; normalized XML comparison returned zero differences. Acknowledged only after export/review, stopped the temporary receiver, and passed fresh sync before edits.
- Actual client default labels: A/PREP Noodles, B/KITCHEN Fried Rice, C/DRINKS Thai Tea. Visual capture reviewed shelf text. Actual FRIED RICE pickup returned Take Kitchen kits to STATION B; prompt identified B / KITCHEN and Fried Rice.
- Isolated unparented shop clone: verified label contents for 11 themes x levels 1–5 (55 cases), including additional unlocked recipes. Japan level-3 SignatureMenu showed Signature Chicken Rice + Chicken Rice Bowl and omitted replaced Sushi. Fixture destroyed afterward; these checks are not live profile/theme-purchase tests.
- Stop Play, Rojo XML round-trip and final sync checkpoint checked. HUD station-letter text reviewed statically; no mobile/multiplayer, paid purchase, Save or Publish performed.

## Wall-aligned racks, 95% scale — 2026-10-25
- Connected Studio TEST, one real client, Studio sandbox; confirmed PlaceId/UniverseId before editing.
- All four shops: rack models GetScale()=.95, shelf width 7.03/depth 3.515 (from 7.4/3.7), bin width 5.7 (from 6). Checked world corners of racks, food props, bins/count plates and sibling icons: zero divider crossings, minimum rear gap .15 stud.
- Actual FRIED RICE stock pickup succeeded; no-jump stock-to-office navigation returned Success. Screenshot reviewed with INGREDIENTS sign visible above the wall-aligned shelves.
- Stopped Play and checked source XML build/round-trip plus final fresh sync audit. No persistent Edit asset change; runtime layout remains in synced source. No multiplayer/mobile, Save or Publish.

## Stock room spacing / wall penetration — 2026-10-25
- Connected Studio TEST, one real client, Studio sandbox. Confirmed PlaceId 120399989321685 / UniverseId 10772566896 before edits.
- Root cause inspection: stock box icons are sibling Models of their pick bins. Previous translation moved bin descendants but omitted sibling icons, leaving boxes behind the relocated divider.
- Runtime across all four shops: Stock depth 11, Office depth 14, backroom 32x25. Audited world-space corners of 15 bin/count/icon parts per plot; zero corners crossed the stock-facing divider plane, minimum clearance 2.45 studs.
- Actual TakeStock FRIED RICE succeeded at relocated bin. No-jump path from stock aisle (14,3,11) to office (10,3,24) returned Success. Inspected room captures; no new permanent Edit models created.
- After Stop Play, final Rojo XML/source round-trip and fresh sync checkpoint checked. No multiplayer/mobile, Save or Publish performed.

## Compact ingredient pantry — 2026-10-25
- Connected Studio TEST, one client, Studio sandbox. Stock footprint reduced from 32x14 to 32x8; backroom floor 32x22. Office divider moved to Shop1 z16, pick bins to z13; office furniture moved with the rear room.
- All four runtime plots: zero ReserveCarton objects and 27 food props (sacks, crates, vegetables and jars); lower racks have nine shelf decks. Final stock light brightness .65, range 18.
- First compact rack placement blocked navigation. Shifted racks left; final no-jump Pathfinding from (14,3,10) to office (10,3,21) returned Success. Actual TakeStock FRIED RICE at relocated bin succeeded.
- Play screenshots reviewed for shorter racks, open produce crates, sacks/jars and aisle. No physical mobile or multiplayer test; existing office interaction code is unchanged.
- Rojo XML round-trip and final sync checkpoint checked after Stop Play. Runtime-only furnishings remain in maintained generating source; no Edit asset change, Save or Publish.

## Stock/office furnishing and scene reconciliation — 2026-10-25
- Environment: connected Studio TEST, PlaceId 120399989321685 / UniverseId 10772566896; single real client, Studio sandbox.
- Reconciled pre-existing SceneDirty before source edits: serialized all 33 mapped Edit assets into .sync/scene-review, built baseline/review XML and compared normalized properties/structure. Zero differences; serialization child ordering and referent IDs excluded from comparison. Terrain still has zero cells; known Rojo unsupported Terrain property warning remains.
- Two bridge sessions were reporting conflicting dirty state. After export/review, rotated the local bridge token and connected one current bootstrap session; fresh working-tree audits passed. Installed plugin restart behavior is not validated by this recovery.
- All four runtime shops: 12 shelf decks, 18 reserve cartons, native enabled bin and Upgrade prompts, and an OfficeChair Seat.
- Shop1: TakeStock FRIED RICE succeeded from relocated bin; FillStock succeeded (+3). Held E at the office desk opened the actual Upgrade panel with Kitchen/Service/Decor/Dining Area cards.
- Chair: actual Humanoid occupied Seat and faced +Z toward monitor. Pathfinding from stock aisle (14,3,13) to office (4,3,28) succeeded with eight waypoints, no jumping.
- Screenshots inspected: stocked steel shelving with clear aisle; workstation with monitor/keyboard/mouse/lamp, chair and filing cabinet. This supersedes the earlier white-capture limitation for these rooms.
- Stop Play restored Edit mode with SceneDirty=false; runtime furniture remains represented by synced generating source. Temporary export HTTP receiver stopped. Final source build/round-trip and sync checkpoint performed; no multiplayer, mobile hardware, Save or Publish.

## Task completion checkpoint rule — 2026-10-25
- Documentation-only change to AGENTS.md and SYNC.md; reviewed the rule for script sync, scene export, fresh check, blocked-task reporting and separate Save/Publish status.
- No game source/assets changed or gameplay tests run. Existing sceneDirty blocker remains unresolved; stock/office furnishing is pending comparison/export before implementation.

## Expanded backroom — 2026-10-25
- Connected Studio sandbox Play: all four kitchens created a 32x28 backroom, partition and rear office desk. Shop1 desk at 4,4,30; stock bin remains at 4,2.8,17; divider at z22 with a six-stud doorway.
- Rojo XML build and all 29 source round-trips passed. Geometry is generated from source; no permanent Edit scene mutation or manual asset export needed.
- Screen capture returned a white scene, so room appearance and walk-through were not visually verified. Stock interaction and Upgrade prompt activation were not replayed for this layout.
- No multiplayer, Save or Publish performed.

## Navigation wording — 2026-10-25
- Environment: repository plus connected Studio Edit place (PlaceId 120399989321685, UniverseId 10772566896).
- Corrected four outdated instructions: upgrade tutorial, Save Slot unlock notice, travel HUD and shop return button.
- Search found none of the four old strings in src; Rojo XML build and all 29 source round-trips passed. Existing Terrain warning remains.
- Bridge was reconnected through the existing bootstrap after plugin startup failed to answer audits. Working-tree sync audit passed before editing; final audit recorded in this session.
- Text-only verification; no Play, paid purchase, Save or Publish performed.

## Post-kick visitor recovery — 2026-10-24
- Rojo XML build and exact 29-script round-trip verification passed after replacing all obsolete Co-op references in the HUD and server leave/kick guidance.
- In one connected Studio Play client, a local `ShopId=0` UI-state simulation displayed `CHOOSE YOUR NEXT STEP` and `Tap for options, or find a green NOW HIRING sign`; this verifies the rendered HUD state only.
- Static review confirmed the HUD action now routes to Overview, Overview offers `Open my kitchen` through the existing server `Home` command, and a second card points to hiring signs/city spawn.
- Limitation: no real two-client owner-kick flow was run, so server-to-client transition, five-minute same-shop block and immediate joining of a different owner's shop still require multiplayer verification.
- No Save or Publish was performed.

## World-first restaurant UX — 2026-10-24
- Environment: connected `Midnight Food Court [TEST]` Studio session, PlaceId 120399989321685 / UniverseId 10772566896, Studio sandbox, one real Play client.
- All four runtime kitchens created both `WorldActions.Upgrade` and `WorldActions.CrewJoin` prompts.
- Walk/hold-E test on the gold circle opened the Upgrades panel; the main navigation contained nine simplified destinations and no Upgrade/Co-op button.
- Upgrade catalog rendered Kitchen, Service, Decor and Dining Area. A sandbox Dining Area purchase spent 300 Shop funds, set level 1, created 10 expansion parts with a 7x20 floor, and opened the right wall.
- Visual inspection confirmed the two circles are visible outside the front counter. Rojo XML build and exact 29-script round-trip verification passed; known Terrain warning unchanged.
- Locale observed in this client was `en-us`; Thai dictionary/prompt selection was code-reviewed but not run under a Thai locale emulator. Crew signup with a second real client remains untested.
- No DataStore persistence, paid purchase, multiplayer, Save or Publish test was performed.

### Revised world placement
- Replaced the front Upgrade circle with a five-part work desk in each backroom at a clear location beside the stock area; the prompt remains owner-only.
- Replaced the front Crew circle with a freestanding hiring board and smaller green discovery pad beside each restaurant. Runtime inspection confirmed the prompt is enabled and still uses the selected shop's existing join validation.
- Connected Studio Play created both models for Shop 1 at the expected positions (`DeskTop` 11,4,12 and hiring board -17,6.4,-3); visual inspection confirmed the desk and side sign do not occupy the front service area.
- Single-client Studio could not validate a successful Crew join because the local player already owned that kitchen; two-client validation remains pending.

## Two-way bridge — 2026-10-24
- 11 automated filesystem/Git-index reconciliation tests passed.
- Actual Studio: disk→Studio, Studio→disk, conflict refusal with both versions preserved, recovery and fresh audit passed.
- Actual pre-commit blocked on conflict, then pre-commit/pre-push passed after cleanup.
- A main-repo temporary-index test could not stage due sandbox object-database permissions; stale-index rejection was instead verified in an isolated real Git repository.
- Actual Play pause/Stop resume and reversible scene-edit guard passed.
- CMD launcher and Python server restart passed; no execution-policy setting altered.
- Final Rojo XML build and all 29 source round-trip checks passed; known Terrain warning unchanged.
- Persistent plugin restart-autoload not verified. Full scene/asset equality remains outside script sync.
- No gameplay-profile persistence, paid purchase, Git commit or Roblox Publish performed.
Updated 2026-10-24.

Reports are historical evidence. New changes can invalidate earlier results; read each report's scope. Compilation is not gameplay verification, sandbox grants are not paid checkout, and one client is not multiplayer.

| Evidence directory under outputs/ | Scope |
|---|---|
| Handoff_QA_2026-10-23 | Cooking/pour, quests, courier, stars/ranks and initial checks |
| Readiness_2026-10-23 | Touch controls, guards, save/design/receipt-related checks |
| Coop_5Clients_QA | Five actual Studio clients, 41 assertions, roles/pass/kick/Visitor/cook/serve/owner succession |
| Device_Emulator_QA_2026-10-23 | Phone/tablet layout issues identified |
| Mobile_UI_Fixes_2026-10-23 | Responsive HUD and touch layout fixes |
| Cloud_Save_QA_2026-10-23 | Isolated real Studio DataStore fixture persistence/idempotence; fixture cleaned |
| Auto_Gameplay_Save_QA | Actual client cook/serve, two Studio sessions and save reload; restored test profile |
| Monetization_Setup_2026-10-23 | Marketplace metadata checks for 14 configured items, not paid fulfillment |
| Studio_Purchase_Simulation | 14 free sandbox command checks and fresh-session reset |
| Shop_UX_2026-10-24 | Store UI/ownership/equip presentation |
| Menu_Consolidation_2026-10-24 | 38 navigation/catalog/wiring checks; selected screenshots |
| Ctrl_Lock_2026-10-24 | Shift camera toggle and focus/modal-related controls; note test clone differences |
| Menu_Expansion_2026-10-24 | All themes/unlocks/recipe icon references; bundle logic; real single-client cooking/serving set |

## Latest checks
- Latest source set: 29 scripts compiled in Edit mode.
- Six recipes in all 11 themes; valid stations/stocks/icons, level counts 3/4/5/6.
- Pure bundle state tests: either order, partial completion, duplicate rejection and clear.
- Actual sandbox cook/serve: Pork Dumplings + Lemon Iced Tea. Bank 500 stayed 500 after first item, became 575 after second; Served 1; relevant Front stocks each 3→2.
- Confirmed client receives set names/icons; six board models present; screenshot inspected.
- Crew panel absent and gameplay UI loads.
- Replicated held model reached a client; clearing worked. Second-client visibility still pending.
- No new errors observed during latest play; ConfigService missing-key warnings remain.
- Temporary latest QA bridge/script removed by stopping Play.

## Next checks (not completed)
- Two real clients for E transfer and visible held dishes, including empty/full hands, distance, death and respawn.
- Two real clients cook different items concurrently and deliver in both orders; one payout only.
- Set shortage/menu alternative, timeout, cancellation/reopen, special NPCs/events and owner succession.
- Device Emulator for new set card and six-recipe Journey.
- Per-theme visual QA of all new variants and expanded board.
- Deeper deployed-server gameplay beyond the completed join smoke (full shift, persistence/rejoin and multiplayer latency).
- Real Robux receipt/pass purchase flow remains untested; do not spend without authorization.
- Real phone hardware and cross-server leaderboard behavior.

## Safe testing modes
- Free Studio purchases: StudioPurchaseSimulation=true. Stop + Play resets.
- Studio DataStore QA: turn simulation off, keep StudioUsesDataStore=true, use isolated fixtures and restore/clean them.
- Live Player: simulation flags do not grant free paid items.
- Never use an owner's automatic pass ownership as proof of first-time purchase fulfillment.
- Do not disable server purchase/ownership checks merely to make a UI test pass.
- Multiplayer changes should get actual multi-client tests; mocks cannot prove replication.


## Repository export/build — 2026-10-24
- Confirmed PlaceId/UniverseId before read-only export.
- Exported 29 scripts and 33 assets; validated 62 mapped file paths and binary model headers.
- Rojo 7.7.1 binary and XML builds succeeded; source text/classes/paths match for every script.
- Terrain CountCells=0; unsupported VoxelGridAssetContentMap warning documented in DEVELOPMENT.md.
- Separate Studio session playtest of generated build NOT performed. Existing gameplay results refer to original place.
- Migration details: outputs/Repository_Migration_2026-10-24/report.md. SHA-256 checksums also verified; staging is blocked only in agent environment by .git/index.lock permissions.

## Rojo live-sync preflight — 2026-10-24
- Environment: filesystem validation plus the connected Studio Edit DataModel; no Play session and no publication.
- Confirmed PlaceId 120399989321685 and UniverseId 10772566896, Studio PlaceVersion 16.
- Baseline SHA-256 validation passed for 29 scripts and 33 binary assets; 62 Rojo paths were present.
- XML build succeeded in `.codex-preflight/`; all 29 sources round-tripped with exact normalized text, class and path. The documented Terrain `VoxelGridAssetContentMap` warning remains.
- Compared all 29 maintained Studio scripts with repository files using normalized byte length and CRC32; every path/class/content matched before starting `rojo serve`.
- Rojo 7.7.1 server started on localhost:34872. Automated Studio-window capture timed out twice, so plugin connection/change-preview acceptance was not claimed or automated.
- No gameplay, multiplayer, paid checkout, Save or Publish test was performed.
## 2026-10-27 — Visual review for ages 10–15 (heuristic; checkpoint incomplete)
- Confirmed TEST PlaceId 120399989321685 / UniverseId 10772566896. Single-client Studio Play, touch emulator reported 705x338; not a real phone or child-user study. Reviewed spawn HUD, storefront/street, kitchen equipment/food, pantry, town/NPCs, mall and park via temporary camera captures. No shift/cooking interaction or alternate-theme test in this session.
- Strengths: night identity, striped awnings/neon, varied tree colors/fairy lights, lit town windows, recognizable kitchen equipment and pantry ingredients.
- Findings: bright kitchen backsplash/white dishes lose detail; mall has large empty surfaces and products read as simple colored blocks; repeated shop silhouettes and town building shapes; food/menu details small at normal distance; NPC faces present but dark outdoors. Priorities: lighting/material contrast, food silhouettes/garnish, mall product clusters, shop identity and restrained NPC idle/walk animation. These are design judgments, not measured youth preferences.
- Only runtime ScreenGuis/camera changed for inspection; Stop returned to Edit. No intentional source or scene edits; no Save/Publish. Started/reused tools/start_sync.py bridge. Before and after check failed: `Staged source differs from Studio: src/shared/ReplicatedStorage/MidnightStyle/StyleRenderer.luau`.
- Final status: synced, pending [], sceneDirty=true. Checkpoint INCOMPLETE: review staged StyleRenderer against current source; export current Edit assets to staging and compare/review against maintained assets before acknowledging SceneDirty. No dirty flag reset or bridge restart performed. No asset equivalence claimed for this session.

## 2026-10-27 — Kitchen/food/mall visual polish
- Final fresh `python tools/sync_bridge.py check`: PASS (29 scripts acknowledged). Edit mode confirmed, SceneDirty=false, bridge connected; no pending/conflicts. Immediate first post-acknowledgement check saw stale dirty status; subsequent fresh audit passed after bridge exchange, without another reset or restart.
- Environment: confirmed TEST 120399989321685 / Universe 10772566896, single-client Studio Play, touch emulator 705x338. No real phone/child research/multiplayer/paid test. Runtime camera/HUD visibility used for screenshots; removed by Stop.
- Screenshots: default kitchen at normal and close range now preserves backsplash/steel/food colors; Thai Tea has a round cup, orange tea, milk cap, ice, teal sleeve and red straw. Teal bowl/plate edges and larger garnish read clearly. Mall overview and close views of produce, grocery shelves and drink fridges reviewed. Night ClockTime remains 23; no global Lighting edits.
- All 67 RecipeCatalog recipes built through FoodFactory with valid PrimaryPart/nonzero bounds, then probe models destroyed. Includes derived dishes that inherit modified noodle/rice geometry; maximum 214 descendants. This is model-construction coverage, not visual approval of every theme or gameplay coverage.
- All four shops have three ceiling lights at brightness .7. Mall checkout prompt still enabled; actual InputHoldBegin/End near checkout opened visible MidnightMall MallPanel. Server LogService had 0 errors before Stop. Did not purchase supplies or run a full cooking shift.
- MallInterior child count 319 -> 643 (packaging details and three central product displays). Added parts use existing noncollision/nonquery/nontouch helper with small-part shadows disabled. Phone GPU/frame-time impact remains unmeasured; do not infer device performance from the emulator.
- Checkpoint: before edits exported/reviewed all 33 assets (0 differences), acknowledged SceneDirty, updated stale Git staging to current source; fresh sync check passed. Confirmed all four changed Studio Sources before Play. After Stop exported all 33 assets again (first export hit HttpEnabled race with bridge; retry sets HttpEnabled immediately before each request and restores prior value), fresh comparison 0 differences. Binary/XML build and exact source round-trip passed (29 scripts / 33 assets / 62 paths). Reviewed SceneDirty acknowledged. No bridge restart, persistent scene edit, new script, mapping change, Save or Publish.

## 2026-10-27 — Restore original kitchen lighting
- User preferred the original light. Removed only kitchen ceiling runtime brightness/range/color override in ShopService; other visual polish retained.
- Confirmed TEST PlaceId/UniverseId; stopped existing Play. Before edits exported all 33 Edit assets, compared with repository: 0 differences, then acknowledged SceneDirty and passed fresh sync check.
- Verified Studio Source no longer contains override; all 12 Edit ceiling lights across 4 shops have Brightness 2, Range 23 and RGB 255/213/164. Binary/XML build and 29-script exact source round-trip passed. Fresh final sync check passed. No new Play/visual comparison in this small revert; no Save/Publish.

## 2026-10-27 — Kitchen lighting midpoint
- Final fresh sync checkpoint PASS: 29 scripts acknowledged, Edit mode, no pending/conflicts, SceneDirty=false; bridge kept connected.
- Confirmed TEST identity; before-edit sync passed following Stop and 33-asset export/review (0 differences). Set kitchen ceiling Brightness 1.35 / Range 21 and default Color3 midpoint between RGB 255/213/164 and 255/230/201.
- First runtime assertion caught theme() restoring default old color on the owned shop. Updated only its default fallback; equipped theme colors retained. One Play started before the bridge pushed this correction; stopped, confirmed corrected Studio Source, then retested successfully.
- Final single-client desktop Play: all 12 kitchen ceiling lights across four shops matched brightness/range/color (floating tolerance), ClockTime 23; kitchen screenshot reviewed. No full shift/mobile/multiplayer or event test in this small visual change.
- Stop; all 33 assets freshly exported and compared: 0 differences; reviewed SceneDirty acknowledged. Binary/XML build and exact source round-trip passed. No Save/Publish.

## 2026-10-27 — Recipe equipment
- TEST identity confirmed; before-edit sync check passed. Single-client desktop sandbox normal server QA Script built all 11 menus on a temporary six-station probe, checked 12 children (6 stations + 6 equipment groups) and no rebuild on unchanged refresh; probe destroyed.
- Profiles.Mutate selected Cozy Cafe for the real sandbox player; actual runtime gear: Oven/Prep/Coffee/Oven/Grill/Blender. Screenshot inspected. Setting Career.Served alone did not unlock menu immediately in this test, so screenshot is Lv.1 with D–F locked. No full shift or performance test.
- Stop removed runtime QA. Fresh 33-asset export comparison 0 differences; build/source round-trip and final fresh sync check passed. No Save/Publish.

## 2026-10-27 — Coins/Gems storefront decorations
- Normal runtime Script on one real Studio sandbox player (`Profiles.Sandbox` asserted) seeded Coins=1000/Gems=100 with Profiles.Mutate. Mint purchase -> 400/100; duplicate rejected unchanged; Cosmic -> 400/15; Sunset and Sakura insufficient-fund purchases rejected unchanged; unowned equip and wrong-slot placement rejected. Place Mint -> remove -> re-equip Cosmic passed with ownership retained. Plant Corner purchased for 350 Coins -> 50/15.
- Decor UI opened via its real OpenStyleShop BindableEvent. Read actual action labels: Place Front/Entrance, Need 600 Coins (disabled), Get Gems, Remove for equipped Cosmic. UI screenshot shows Coins/Gems badges separately; street screenshot confirms rooftop planet/sign does not replace owner sign/awning. 0 Server LogService errors.
- Existing ShopSaves validates slot against catalog item and copies DecorSlots, so Front fits its schema without migration; cloud persistence/design purchase not tested. Multi-client owner validation unchanged, not re-tested this session. Sandbox funds only; no real Robux/Gem purchase.
- Stop cleaned QA scripts/bridge; 33 fresh asset exports compared with repository: 0 differences. Build/source round-trip passed. No Save/Publish.


## 2026-10-28 — Current visual review for ages 10–15
- Heuristic design review, not research with children. Confirmed TEST PlaceId 120399989321685 / UniverseId 10772566896; StudioPurchaseSimulation=true. Single-client desktop Play viewport 1630x551, TouchEnabled=false.
- Inspected actual runtime spawn view, kitchen food/equipment, street/storefronts, town buildings/NPC silhouettes, mall displays, and rear-of-shop open space using temporary camera captures. Park capture was obstructed by foliage; no comprehensive park assessment. Runtime HUD temporarily hidden for model inspection; Stop removed this change.
- Strengths: consistent night palette, warm shop frontage, readable colorful food and recognizable equipment. Suggested priorities: distinct shop/building silhouettes; food surface contrast without changing the chosen global light mood; mall wall/checkout dressing and product groupings; purposeful landmarks in empty outdoor spaces. These are subjective proposals, not implemented features or measured youth preferences.
- Navigation tool could not find a route from spawn to (5,4,-25). This is an automation limitation in this session, not proof of a player movement defect. No full shift, cooking, real-device performance, alternate-theme coverage, multiplayer or paid test.
- Started tools/start_sync.py; pre-test and final fresh sync checks PASS (29 scripts). Stopped Play, bridge state=synced, pending=[], sceneDirty=false. No source or persistent Edit scene/model modifications; no asset export/build needed. No Save or Publish.

## 2026-10-28 — Storefront food mascots
- Confirmed TEST PlaceId 120399989321685 / UniverseId 10772566896. Single-client desktop Studio sandbox; temporary normal server QA Script/BindableFunction used Profiles.Mutate and was removed before Stop.
- Actual StyleBuy commands from 3000 Coins / 300 Gems: Noodle Bowl 600 Coins -> 2400/300; Fried Rice 600 Coins -> 1800/300; Sakura Dumpling 75 Gems and Cosmic Thai Tea 85 Gems -> 1800/140. Catalog snapshot reported the same four names, prices and currencies. With 599 Coins / 74 Gems, the corresponding 600-Coin / 75-Gem purchases were rejected and balances stayed unchanged.
- Actual StyleEquip commands placed all four IDs into the single Front slot. Runtime street captures reviewed the larger noodle bowl/chopsticks, fried rice/egg, dumpling/blossoms and Thai tea/orbit silhouettes; each retained the separate owner sign and permanent night lighting. This proves one sandbox profile and one desktop client, not cloud persistence, multiplayer replication or real-device performance.
- One console error was caused only by the QA attempt to call unsupported TextButton:Activate while navigating to the Decor tab; purchase commands, server validation and rendering continued normally. No paid transaction was attempted.
- First start_sync reinstall attempt could not overwrite the plugin file while Studio held it open; the existing local server/bridge remained connected. Pre-edit and final fresh sync checks passed. Rojo XML build and repository verifier passed: 29 scripts, 33 binary assets, 62 paths, exact source round-trip. Temporary runtime QA was cleaned; Play stopped, pending=[], conflicts=nil, SceneDirty=false. No Edit scene/model changes, Save or Publish.

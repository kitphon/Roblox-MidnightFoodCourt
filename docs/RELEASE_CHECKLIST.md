# Release checklist — Midnight Food Court
Prepared 2026-10-31 (Asia/Bangkok). Target: Midnight Food Court [TEST], PlaceId 120399989321685 / UniverseId 10772566896.

## Current state
- Live on Roblox: place version 133 (published 2026-10-31, before the commits below).
- Not yet published: commits `8cc569e` → `346c469` (modern UI pass + top bar, dish-specific prices, fresh Bank 100, mobile prompt/task-card fixes, Kitchen/SHOP menu restyle, emote shortcut, tree/street-light placement, sign placement, crew refill, climbing/discard/return fixes, dine-in guests and parties).
- Studio Edit DataModel matches `src/` (29 scripts synced, no SceneDirty). Build + exact round-trip pass. No QA scripts left in the place.

## Preflight done (2026-10-31)
- [x] PlaceId / UniverseId confirmed in Studio.
- [x] `tools/sync_bridge.py check`: SYNCED, 29 scripts.
- [x] Rojo binary/XML build and `verify_repository.py --xml`: 29 scripts, 33 assets, 62 paths, exact round-trip.
- [x] Only the 29 maintained scripts exist in the place (no temporary QA scripts).
- [x] Studio-only flags (`StudioUsesDataStore`, `StudioPurchaseSimulation`, `EnableStudioTesting`) are all gated by `RunService:IsStudio()`; live servers ignore them.
- [x] Pass/product IDs are set in `MonetizationConfig` (11 passes, 3 Gems products).
- [x] Studio Play smoke: server + client start with 0 errors; only the known optional ConfigService missing-key messages.

## Publish steps (user, in Studio)
1. Stop Play; keep the bridge connected.
2. File → Publish to Roblox (or Alt+P) to the existing **Midnight Food Court [TEST]** — never "Publish as" a new experience, and not the similarly named private experience.
3. Confirm Output shows `Published new changes` / `Place published` and the new version number (expect 134).
4. Do not change audience/access settings unless deliberately launching publicly.

## After publish
- [ ] Join a fresh live server; check the Developer Console (F9) for server/client errors.
- [ ] Play one full shift live (cook, serve, refill, an event, dine-in).
- [ ] Rejoin and confirm progress persistence (with and without a Save Slot).
- [ ] Real phone (landscape): HUD, Kitchen/SHOP, counter walk, prompts, 🗑 discard tap, performance.
- [ ] 2 real accounts on a live server: crew join, co-op refill, PassMeal, diners replicate.
- [ ] Record the version number and results in TESTING.md / HANDOFF.md.

## Before a broad public launch
- [ ] Real purchase verification of one Gems product and one pass (needs explicit owner approval to spend Robux).
- [ ] Creator Dashboard: icon, thumbnails, description, genre, Maturity & Compliance questionnaire, supported devices, audience.
- [ ] Optional: set the `Midnight_*` ConfigService keys or keep the code defaults (missing keys are harmless).

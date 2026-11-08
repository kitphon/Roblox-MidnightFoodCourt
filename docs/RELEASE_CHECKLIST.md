# Release checklist — Midnight Food Court
Prepared 2026-10-31 (Asia/Bangkok). Target: Midnight Food Court [TEST], PlaceId 120399989321685 / UniverseId 10772566896.

## Current state
- Latest publish to the TEST place: 2026-11-08 (Open Cloud updateTime 13:23:23Z; version number not captured), after the HUD clean-up, UI-audit fixes and interruption pacing. Earlier: place version 202 on 2026-11-02. Studio reported `PublishSuccessful`, `Published new changes` and `Place published` for PlaceId 120399989321685.
- Fresh live-server/real-phone/multiplayer/persistence validation after v202 remains pending.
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
Completed 2026-11-02 for version 202. For the next release: stop Play, keep the bridge connected, publish to the existing **Midnight Food Court [TEST]** (never Publish As), confirm both success messages/version, and do not change audience/access unless deliberately launching publicly.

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

# Public beta launch plan

Prepared 2026-12-01 for opening `Midnight Food Court [TEST]` (UniverseId 10772566896, PlaceId 120399989321685) to everyone as a beta. Nothing in this file has been applied yet; each setting change needs the owner's approval.

## Current settings (Open Cloud, 2026-12-01)
- Visibility: `PRIVATE`
- Age rating: `AGE_RATING_UNSPECIFIED` (the Maturity & Compliance questionnaire has not been done)
- Name: `Midnight Food Court [TEST]`; description: empty
- Server size: 50 (the city has 4 kitchens × 4 crew = 16 kitchen seats)
- Devices: desktop, phone, tablet and VR on; console off. VR has never been tested.
- Voice chat: on

## Proposed changes (Open Cloud can apply these after approval)
| Setting | From | To | Why |
|---|---|---|---|
| Name (root place `displayName`) | Midnight Food Court [TEST] | Midnight Food Court [BETA] | Tells players it is a test build |
| Description (root place) | empty | draft below | Players need to know what to do and that progress may reset |
| Server size (`serverSize`) | 50 | 16 | Matches 4 kitchens × 4 crew; fewer players without a kitchen |
| VR (`vrEnabled`) | on | off | Never tested in VR |

### Description draft (player-facing, English)
```
🌙 BETA — Run your own night-time food stall!

Cook dishes with quick minigames (toss, sear, pour, fold), serve hungry customers and keep your combo going. Handle blackouts and spooky surprises, buy ingredients at the mall, then upgrade your kitchen, hire staff and unlock new menus and themes.

👥 Team up with friends: up to 4 cooks per kitchen.
📱 Plays on phone (landscape), tablet and PC.

⚠️ This is a beta. Things may break, and progress may be reset before the full release. Found a bug? Tell us!
```

## Owner-only steps (in Creator Dashboard)
1. Complete the Maturity & Compliance questionnaire (Experience > Audience). Without an age rating the experience cannot be fully public.
2. Decide on Game Pass sales during the beta (see risks). Either keep them on sale after a real test purchase, or set them Offsale for now.
3. Switch the experience to Public (Experience > Settings / Audience).
4. Check the icon and thumbnails are current.

## Risks before going public
1. Real Robux purchases have never been verified end to end (Studio simulation only). A broken receipt would take players' Robux without giving the item. Option A: the owner buys the cheapest pass (49) on a second account and checks it arrives. Option B: set passes Offsale during the beta.
2. Leave/rejoin persistence on a live server has not been confirmed. One rejoin check (open shop, serve, leave, rejoin, see Cash/level) before going public is recommended.
3. Several real players together has not been tested live (crew, owner leaving/heir, shuttle with many riders). The beta itself will exercise this; expect bug reports.
4. If the full release later moves to a different experience, beta progress does not carry over. The description already warns that progress may reset.
5. Real phone FPS with the decorated city has not been measured.

## Pre-launch checklist
- [x] Owner approves the proposed changes (name, description, server size, VR) — approved 2026-12-01
- [x] Changes applied 2026-12-07 through the Dashboard and read back through Open Cloud: name, description, server size 16. VR still on (set it in Studio Game Settings)
- [x] Maturity questionnaire done: content rating questionnaire sent 2026-12-07, Roblox rating Minimal (Fear Occasional/Mild), IARC pending
- [ ] Pass decision: real test purchase passed, or passes Offsale (owner)
- [ ] Live rejoin check: progress kept
- [ ] Join on a real phone: landscape, controls, FPS acceptable
- [x] Visibility set to Public 2026-12-07 (ages 16+)
- [x] Record the launch in HANDOFF/TESTING/CHANGELOG

# P1 batch 16 — optional close camera and input reliability

2027-01-01. Baseline: commit c91aa888eb846ea1d726221cdfc1eba5585cc756; batch 15 Windows/Web packages and Chromium startup verified (156 assertions/17 suites). No public deployment yet.

## Scope and acceptance
Actual batch 15 frames showed a small player and overview-like arena. Introduce an optional 1.5x presentation-only close view as a prototype, with default wide view retained until visual review and human playtesting. The camera eases horizontal tracking, clamps to arena edges, anchors the floor and uses the same transform for static and dynamic geometry. HUD and control regions remain in screen coordinates. No collision, motor, damage, enemy or progression tuning. Toggle using C or the view button. Camera recenters on restart/respawn. Show a contextual jump prompt on the hazard approach.
Add real mouse support to existing controls, ignore touch-emulated mouse events to avoid duplicate actions, and pause/clear pointers when application focus is lost. The current one-pointer mouse implementation cannot hold two on-screen actions simultaneously; use keyboard combinations or multitouch for that.
Acceptance: camera transforms, clamp, floor alignment, reset, unchanged collision and input regions, mouse pause/resume and focus handling pass regression. Seven staged actual render captures include close exit and encounter. Extend browser smoke test to validate pixel-observable keyboard and mouse movement, pause/resume and camera buttons. No fabricated game state or input outcomes. Revert if pinned regression or rendering fails. Human camera/art acceptance still pending.

## Local verification
Godot 4.8.stable.official.6b1d9928d: python evaluation/run.py --report /tmp/nr16.json passed 171 assertions/18 suites plus import and headless launch, empty stderr. New camera and pointer suite adds 15 assertions. Browser test source passes Node syntax check; pinned export and rendered/browser evidence pending.

# P1 batch 18 — mobile input stabilization

Baseline: batch 17 commit 660e42eca04d7fe2c228e8facdcd814d1b5b2924 passed pinned Godot verification, rendering and both export jobs (53117222254, 53117222195, 53117222206); browser audio preferences survived reload.

## Scope
- Queue brief jump, dash and attack inputs per pointer until the next simulation sample; retain ordinary held-input behavior and existing motor/combat edge rules.
- Clear canceled touch independently, and clear the mouse pointer when leaving the window. Clear all controls on pause, suspend, restart, completion and respawn to prevent stale input.
- Explicitly preserve the original 16:9 aspect ratio and disable mouse-to-touch emulation; existing emulated mouse filtering prevents double activation.
- Extend the actual Web export smoke with a separate 800×450 touch-emulated Chromium context and CDP simultaneous touches, cancellation, and scaled pause/resume checks.
- No new level, mechanics, art or music. Physical Android, portrait/rotation, real controller and real audio QA still pending. A sequence of multiple rapid action presses inside one physics tick is coalesced; this is not a combat combo/input-buffer system.

## Local verification
Godot 4.8.stable.official.6b1d9928d: 204 passing assertions across 20 suites plus import and launch, no stderr. Node syntax check passed. The new input-only suite disables dummy playback to avoid teardown warnings; the existing audio suite remains unchanged. Pinned 4.4.1 exports and new browser touch validation are CI gates, not yet asserted here.

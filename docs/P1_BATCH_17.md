# P1 batch 17 — persistent local audio preferences

Baseline: camera correction cefc413eae55db92cef7f96355d4bf3e2a35f691 passed pinned verification, rendered evidence and Windows/Web packaging (runs 53114366150, 53114366152, 53114366139). The previous seven browser checks include the opaque HUD strip.

## Scope
Add a pause-menu settings screen for sound effects volume (0–100% in 10% steps) and mute, with mouse, touch and keyboard access. Audio preferences are local only via versioned Godot ConfigFile; not a save-game, account, cloud sync or analytics system. Missing files use existing audio defaults; invalid types/defaults are handled without changing gameplay. Saving failure is shown rather than claimed as saved. Existing audio bank maps percentage to gain, stops voices on mute/zero and suppresses new muted cues. Keep pause, restart and gameplay physics unchanged. The settings screen blocks gameplay/restart input until closed. Settings persist across a restart. No new recordings/music or production audio quality claim.

## Acceptance
Settings suite covers defaults, clamp, file round trip, applied gain, pause isolation, mouse/keyboard adjustment, restart and zero-volume behavior. Existing regression suites unchanged. Render a staged settings frame; extend browser tests to validate volume and mute visually, return safely to pause, and verify preferences after actual browser reload. Test physical audio separately; browser screenshots and dummy audio do not establish real audible volume. Browser local storage persistence may depend on the profile and browser permissions. Revert changes if existing gameplay regresses.

## Local evidence
Godot 4.8.stable.official.6b1d9928d, python evaluation/run.py --report /tmp/nr17.json: 188 assertions across 19 suites, import and launch passed; no stderr. Node syntax check passed. Browser and pinned 4.4.1 CI pending.

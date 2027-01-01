# P1 batch 19 — second playable sector and pulse hazard

Batch 18 baseline e7b2613a06fe171f0e8754637a00103d3a568619 passed 204 assertions/20 suites, pinned engine, actual renders and Windows/Web exports, plus 17 Chromium checks (runs 53118372464, 53118372530, 53118372501).

## Implementation
- Keep original sector, its physics, checkpoint, enemy and completion behavior. At first completion, NEXT SECTOR or N opens sector 02; RESTART or R returns to sector 01 from either sector. Completion is explicit, not automatic.
- Relay has wider timed field, changed physical platform positions and matching art markers, a fresh local checkpoint/drone and full health at entry. Shared layout provides collision and visual bounds; timed phase is live 0–1.35s, safe 1.35–2.65s, warning 2.65–3s, repeating. Warning does not damage, and pulse clock freezes on pause. Color/height and text indicate phase.
- Current sector death retains its own checkpoint. Settings persist across sector switches and restart. Session-only mission; no campaign saves or level selection. Enemy behavior and procedural art remain provisional and reused by design.
- Add sector unit/integration suite and extend input-only playthrough through both sectors, including a timed crossing and final restart. Add four staged rendered captures (transition and three pulse phases). No production art, additional audio or public deployment.

## Local evidence
Godot 4.8.stable.official.6b1d9928d: 227 passing assertions across 21 suites, plus import and launch; no stderr. Two-sector input-only run completed in 869 simulated physics steps including pauses, combat and final restart. This is deterministic automated input, not a measured human completion time. Pinned 4.4.1 export/render and browser checks pending CI.

## Visual evidence correction
First pinned capture passed, but its staged completion background still showed the initial checkpoint and enemy counts. Corrected the capture fixture to set valid objective state and exit position via progression.visit(), and use wide framing for the new sector. No gameplay change. This is staged visual evidence, not a recorded human run.

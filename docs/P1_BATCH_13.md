# P1 batch 13 — session controls and HUD

## Scope and acceptance
Finish the specified pause/restart loop, align touch hit regions with rendered buttons, keep completed runs visible until an explicit restart, and display health, dash readiness, checkpoint and encounter state. Freeze simulation and audio while paused; restart resets game state and stops previous cues. Avoid changing movement, damage values, level geometry or export configuration. Roll back by reverting this commit if the pinned workflow detects regression.

## Verification
Prior commit cbe7b19588fc5f1cce279d701a36a36073c732b7: pinned Godot 4.4.1 Actions verification run 52445268840 succeeded (121 assertions/14 suites); Windows packaging job succeeded and Web export job failed in run 52445268851. Web exporter reported configuration errors without a specific reason; no fix claimed.
Local reconstructed source snapshot tested with installed Godot 4.8.stable.official.6b1d9928d: `python evaluation/run.py --report /tmp/nr-after.json` passed 134 assertions in 15 suites plus import and headless launch. Added 13 session assertions. Scene suite still emits an existing ObjectDB audio playback/resource cleanup warning. Pinned Godot 4.4.1 CI pending at time of writing.
Manual rendered HUD review, actual audio playback, Windows device and Android testing remain pending. This is not a release build.

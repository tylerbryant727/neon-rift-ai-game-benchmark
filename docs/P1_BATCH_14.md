# P1 batch 14 — facility depth and rendered evidence

## Scope and acceptance
Continue original provisional 2D art direction: industrial bays, conduits, reactor housings, access panels, material highlights and overhead light shapes. Render the unchanging background in its own lower-z CanvasItem instead of rebuilding its draw commands every physics tick. Dynamic contact shadows follow the actual floor/platform/lift surface; the checkpoint and exit display the same progression state the gameplay uses. Set dressing is non-colliding; all movement and obstacle geometry remain unchanged. No performance target or approved art claim.
Regression acceptance: all preceding suites pass; new facility checks cover layering, shared hazard bounds, support surface selection and objective indicator state. Revert this commit if pinned CI reveals a regression.

## Actual render evidence
A separate pinned Godot 4.4.1 workflow attempts to capture five 960x540 in-engine frames using a virtual X display: spawn, platforms, encounter, unlocked exit and pause. Frames are explicitly staged by the capture script and are not a complete recorded playthrough. The script rejects missing, wrongly sized or low-variation frames; uploaded images still require human review. Local environment cannot open a display socket; local rendered evidence not available.

## Verification
Previous batch 13 commit 0f425efbeddd3b90385a2bd9f73f5f75a90cf832 succeeded in verification run 52599711119 (134 assertions, 15 suites). Windows package succeeded, Web package failed in run 52599711084.
The existing scene test previously invoked many simulated physics updates without yielding. Now it still uses the same fixed dt and unchanged assertions but yields between updates and allows audio playback to finish before releasing the arena. Local Godot 4.8 test no longer emits the ObjectDB audio cleanup warning; real-device audio remains unverified.
Full local reconstructed-source test: `python evaluation/run.py --report /tmp/nr14.json` on Godot 4.8.stable.official.6b1d9928d passed 144 assertions in 16 suites, import and launch, with empty stderr for all checks. Pinned CI and rendered frames pending. The local render script also correctly refused a headless-only display.

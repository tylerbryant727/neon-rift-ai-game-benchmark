# Playtest — P1 early gameplay candidate
Provisional vector characters, procedural facility and synthesized SFX; not approved production art or recorded audio.
Windows: extract the latest successful artifact, open NeonRift.exe. Unsigned development build; do not bypass security controls. No real-device QA yet.
Web: export packaging is currently blocked; when a successful package is available, extract and serve locally with python -m http.server 8000, then open localhost:8000. No public hosting configured.

## Controls
- Arrows: movement and jump. Shift: dash. X: attack.
- Esc: pause/resume. R: restart from pause or completion screen.
- Touch: five visible movement/action buttons, pause in top-right, explicit resume/restart buttons. Tap outside those buttons should do nothing.

## Goal and acceptance
Cross the spikes using the platforms/lift, activate the checkpoint, defeat the drone with two in-range attacks separated by recovery, and reach the exit. Death returns to checkpoint if activated. Restart restores the full initial state.
- Verify damage vs dash immunity; no damage cue when harm is prevented.
- Check left/right/attack/jump/dash touch zones, simultaneous touches, release and drag.
- Pause during movement, cooldown and enemy windup; no gameplay simulation should advance. Resume and finish.
- Confirm completion stays visible while an action finger remains down. Restart only on R or the explicit restart button.
- Check HUD legibility, art, animation and actual audio on target devices.
Record device, OS, engine/build SHA, gameplay video and defects. Do not claim release readiness before manual sign-off.

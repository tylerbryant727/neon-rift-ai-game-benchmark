# Playtest — P1 early gameplay candidate
Provisional vector characters, procedural facility and synthesized SFX; not approved production art or recorded audio.
Windows: extract the latest successful artifact, open NeonRift.exe. Unsigned development build; do not bypass security controls. No real-device QA yet.
Web: [download the verified startup package](https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions/runs/53118372501/artifacts/18393256887), extract all files together, open a terminal in the extracted directory and run python -m http.server 8000 --bind 127.0.0.1, then open http://localhost:8000/index.html. Chromium startup and basic movement were verified automatically; human browser playthrough and mobile testing remain pending. No public hosting configured.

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

## Optional close camera and input
Press C or click/tap CLOSE to test a closer view. WIDE restores the full arena. Camera is presentation-only; no collision changes. Mouse input works on visible buttons, but single-pointer mouse cannot hold multiple controls. Losing application focus pauses the game. Review close-view hazard readability and camera motion before approving it as the default.

## Player audio preferences
Pause (Esc or the pause button), then select SETTINGS or press S. Use left/right or the minus/plus buttons to adjust effects volume, M or the mute button to toggle mute, and Esc or BACK to return to the pause menu. Settings do not modify the level or progression. Preferences use local device/browser storage; persistence across browser profiles/devices is not supported.

## Mobile input stabilization
Brief jump, dash and attack taps are sampled on the next physics update, including taps released before that update. Movement remains hold-based. Simultaneous fingers are tracked independently; opposite directions cancel, and a drag outside a button releases its active direction. Touch cancellation, application suspension, pause, restart, completion and respawn clear affected controls. A mouse leaving the game window clears its own action. Test on a physical touchscreen, including interruptions, screen rotation and low frame rates. Browser touch emulation is not Android device certification.


## Two-sector mission (Batch 19)
After the first exit, select NEXT SECTOR or press N. Sector 02 (Relay) starts with full health, fresh checkpoint and drone, and the same local audio settings. The pulse strip alternates live (red/raised), safe (teal/retracted) and warning (amber/retracted). Watch the HUD and time the crossing through the safe window, or jump/dash based on the original movement rules. The pulse clock freezes while paused. Death retains the current sector checkpoint if activated. R or RESTART begins the mission again at sector 01; the final sector shows MISSION COMPLETE with no next-sector button. The level sequence is session-only; permanent campaign saves and a level select are not implemented.

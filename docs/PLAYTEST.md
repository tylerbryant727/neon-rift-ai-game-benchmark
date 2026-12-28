# Neon Rift P0 manual playtest
This is an early technical prototype with primitive shapes, not approved art or animation. The objective is to verify the control and collision foundation.
Windows: extract the artifact, open NeonRift.exe on a compatible Windows PC. Unsigned development build; do not disable security controls to run it.
Web: extract all files into one folder, run python -m http.server 8000 from that folder and open http://localhost:8000 in a browser. Do not open the HTML directly from disk. This is not a hosted public demo.
Controls: left/right arrows move, up arrow jumps, Shift dashes. On-screen touch controls are intended for touch devices but have not been physically tested.
Review: launch, move both ways, jump and land, cross spikes normally and while dashing, verify cooldown, die and respawn. Record control latency, collision discrepancies, layout, device, OS, screen size, video and any errors. Stop and report if the build cannot launch.
Current limitations: no complete level, enemy combat, human character art, final animation, audio, Android package, or validated benchmark tasks. Successful export is not evidence of real-device playability.

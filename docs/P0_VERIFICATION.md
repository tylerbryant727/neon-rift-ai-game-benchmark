# P0 baseline verification
Status: pending actual Godot execution. Local execution environment lacks Godot and could not resolve github.com to download it. No runtime pass is claimed.

The CI workflow proposes Godot 4.4.1 as a reproducible initial compatibility target, not the client's requested Godot version. Reassess engine compatibility before external submission.

Verification includes project import, six rule assertions, scene integration assertions (movement, jump/landing, spike damage, continuous contact, dash displacement and immunity, damage after dash, respawn), and headless launch smoke check. Headless execution cannot validate visuals, audio, touch hardware, frame rates or exports. The scene suite exercises keyboard input and directly sets state to arrange test scenarios; it does not represent a full player playthrough.

Local: install Godot and run python evaluation/run.py --godot PATH_TO_GODOT --report results/p0.json. In editor, import game/project.godot and press F5. Record manual observations of keyboard movement, jump, dash, spikes and UI. Record actual Android touch tests later.

P0 exit gate: successful runtime report and manual gameplay review, with defects fixed or documented. P1 remains gated. No executable has been exported.

# P1 batch 15 — full-run test and web export investigation

## Prior evidence reviewed
Pinned CI for batch 14 succeeded with 144 assertions/16 suites, Windows package succeeded, Web export failed. Downloaded and visually inspected all five actual in-engine frames from artifact 18178601443. HUD, hazard and state colors are legible; character scale, sparse interaction and repetitive composition are not yet premium. No external player release.

## Acceptance and changes
- Add a bounded input-only integration playthrough starting with a fresh arena, walking, jumping, pause/resume, activating checkpoint, allowing real enemy approach, performing two strikes, reaching the exit and restarting. No teleport or direct changes to health, enemy state or progression. The first explored route (jump from too far away) took damage; a later jump position was successful without damage. Record this as a level readability/tuning concern, not a blocked level.
- Investigate Web export configuration: existing Web preset enabled mobile VRAM texture compression but project did not explicitly enable ETC2/ASTC texture import. Enable that project setting, preserving desktop export settings and single-threaded Web variant. Godot source and project settings document this prerequisite; the actual fix requires pinned export confirmation.
- Extend Web pipeline to require nonempty HTML/JS/WASM/PCK, run a bounded Chromium/Playwright startup against a local server, log errors, record loaded resources and capture real browser frames before uploading a playable package. No public deploy.
- Add phase and release-gate documentation. No character scale or physics tuning without visual and gameplay review. Revert if pinned regression occurs.

## Local evidence
Godot 4.8.stable.official.6b1d9928d: `python evaluation/run.py --report /tmp/nr15-full.json` passed 156 assertions/17 suites plus import and launch, empty stderr on all checks. Input-only playthrough completed in 442 fixed steps and restarted; note this demonstrates a short single-sector prototype, not campaign length or human usability. Browser export and smoke pipeline unverified locally (Godot 4.4.1 export templates and graphical/browser environment not installed); await pinned CI.

## Pinned result and corrective follow-up
Run 52601462806 succeeded (Godot 4.4.1), and rendered evidence run 52601462540 succeeded. Both Windows and Web export steps in run 52601462791 succeeded. The Web test never started a browser: Playwright 1.51.1 installation failed because ubuntu-latest resolved to Ubuntu 26.04, an unsupported OS for that pinned browser tool. Pin packaging to Ubuntu 24.04, preserve install logs, and upload the successful Web export separately with an explicit **candidate** name before startup validation. This is not a published or browser-approved build. Full release artifact remains gated on startup validation.

## Confirmed distribution breakthrough
Corrective commit 0e886bc70bd78ef86264183a305e85bf17827a3f: pinned verification run 52601779740 passed. Packaging run 52601779633 succeeded on both Windows and Web. Actual Chromium report loaded HTML, JS, WASM and PCK, logged Godot 4.4.1 on WebGL 2, and returned no errors. Downloaded both screenshots from evidence artifact 18178766747 and visually verified the rendered arena and character movement after ArrowRight. This is automated startup and basic keyboard evidence, not a human full browser playthrough. No public site deployed.
- Web artifact: 18178227790 (9,674,527 bytes zipped).
- Windows artifact: 18179231385 (34,138,458 bytes zipped).

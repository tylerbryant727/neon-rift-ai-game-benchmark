# P0 baseline verification
Automated baseline passed on Godot 4.4.1.stable.official.49a5bc7b6, GitHub Actions run 52316757434, commit de7e1fa7bb1a0a4c30ef96d49d50833e431e4faf.
Job logs confirm import, six rule assertions, ten scene assertions and headless launch all passed; all four checks returned zero and had empty stderr. Evidence artifact ID 18059217307. Run: https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions/runs/52316757434
Manual gameplay, real-device tests, visual fidelity and exports remain unverified. Godot 4.4.1 is initial compatibility target, not the client's requested version.
Next: build Windows and Web playtest packages with pinned export templates, check package output, then manually review following PLAYTEST.md. P1 remains gated on baseline manual review; no change to game mechanics in this packaging phase.
Local verification: python evaluation/run.py --godot PATH_TO_GODOT --report results/p0.json.

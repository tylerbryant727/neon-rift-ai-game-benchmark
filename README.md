# Neon Rift / GameAgent Bench

Independent AI-assisted game engineering portfolio, early prototype. Not affiliated with an Upwork client or a commercial game studio.

## Quick start
Install Godot 4.x, import `game/project.godot`, and press F5. Arrow keys move/jump, Shift dashes. On-screen touch buttons are provided. The prototype uses procedural shapes; no external assets.

Run rules tests: `python evaluation/run.py --godot godot` (use the path to your Godot executable if necessary).

## Status
Source implementation only: Godot runtime, Android export, mobile usability and actual gameplay have not been verified. No agent evaluation results are claimed. The test runner executes one rules suite; isolated agent workspaces, scoring, reference patches and full game integration tests are future work.

## Roadmap
1. Verify game and tests on Godot; fix defects.
2. Add enemy AI, checkpoints, animation, audio and focused level design.
3. Test Android and Windows exports on real hardware.
4. Build isolated benchmark baselines and held-out tests; compare agents under identical budgets.
5. Publish reproducible results and gameplay evidence.

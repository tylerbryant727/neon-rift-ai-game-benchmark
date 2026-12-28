# Neon Rift / GameAgent Bench
Independent AI-assisted game engineering portfolio. Not affiliated with an Upwork client or commercial game studio.

## Current milestone
P0 technical prototype: automated baseline passed (Godot 4.4.1, 16 assertions, import and headless launch). [CI evidence](https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions/runs/52316757434). Manual gameplay and platform QA remain pending. Windows and Web playtest packaging is configured; see Actions for actual build status.

## Playtest
Install Godot 4.4.1, import game/project.godot and press F5. Arrow keys move/jump; Shift dashes. Prototype uses primitive graphics intentionally. See [playtest instructions](docs/PLAYTEST.md).
Run tests: python evaluation/run.py --godot godot --report results/p0.json.

## Standards
[Engineering standards](docs/standards/INDEX.md) | [Agent instructions](AGENTS.md) | [Verification status](docs/P0_VERIFICATION.md)

## Roadmap
P0: manual playtest and fixes. P1: complete playable vertical slice. P2: approved character art, animations, environment and audio. P3: real-device Windows and Android testing. P4: isolated benchmark tasks and reproducible agent evaluations. P5: portfolio release.
No commercial studio experience or agent evaluation results are claimed.

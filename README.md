# Neon Rift / GameAgent Bench
Independent AI-assisted game engineering portfolio. Not affiliated with an Upwork client or commercial game studio.

## Current milestone
P1 early vertical-slice candidate: movement, one-way platforms and moving lift, hazards, checkpoint, enemy AI, directional combat, procedural animation, provisional vector art and synthesized sound cues, pause/resume and restart. The previous pinned Godot 4.4.1 build passed automated verification and Windows packaging. Web export and automated Chromium startup succeeded after enabling ETC2/ASTC texture import and pinning a compatible runner. No public hosted demo yet. See [Actions](https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions) for the latest status. Five actual rendered frames have been generated and reviewed; human playtest, production art/audio and device QA remain pending.

## Playtest
Import game/project.godot in Godot 4.4.1 and press F5. Arrows move/jump, Shift dashes, X attacks, Esc pauses/resumes, R restarts from the pause or completion screen. See [playtest instructions](docs/PLAYTEST.md).
Run tests: python evaluation/run.py --godot godot --report results/p1.json.

## Release and access
[Quality gates and hosting plan](docs/RELEASE_GATES.md) | [Latest development batch](docs/P1_BATCH_15.md). Browser link will be published only after export, startup and playtest gates.

## Standards
[Engineering standards](docs/standards/INDEX.md) | [Agent instructions](AGENTS.md) | [Baseline verification](docs/P0_VERIFICATION.md)

## Roadmap
P0: manual playtest and fixes. P1: complete playable vertical slice and human review. P2: approved character art, animations, environment and audio. P3: real-device Windows and Android testing. P4: isolated benchmark tasks and reproducible agent evaluations. P5: portfolio release.
No commercial studio experience or agent evaluation results are claimed.

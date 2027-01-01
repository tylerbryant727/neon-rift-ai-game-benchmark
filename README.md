# Neon Rift / GameAgent Bench
Independent AI-assisted game engineering portfolio. Not affiliated with an Upwork client or commercial game studio.

## Current milestone
P1 two-sector vertical-slice candidate: movement, one-way platforms and moving lift, hazards, checkpoint, enemy AI, directional combat, procedural animation, provisional vector art and synthesized sound cues, pause/resume, persistent audio settings, mobile touch controls and explicit sector transition. Sector 02 introduces a timed pulse field and alternate platform arrangement. Batch 18 (e7b2613) passed 204 local assertions, 20 suites, pinned Godot 4.4.1 verification, Windows/Web exports, visual capture and 17 Chromium checks including mobile multitouch. Batch 19 adds a continuous two-sector input-driven playthrough; see its CI status in [Actions](https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions). No public hosted demo yet; real device QA and production art/audio remain pending.

## Playtest
Import game/project.godot in Godot 4.4.1 and press F5. Arrows move/jump, Shift dashes, X attacks, Esc pauses/resumes, R restarts the mission from the pause or completion screen. N or NEXT SECTOR continues after sector 01. See [playtest instructions](docs/PLAYTEST.md).
Run tests: python evaluation/run.py --godot godot --report results/p1.json.

## Release and access
[Quality gates and hosting plan](docs/RELEASE_GATES.md) | [Latest development batch](docs/P1_BATCH_19.md). Browser link will be published only after export, startup and playtest gates.

## Standards
[Engineering standards](docs/standards/INDEX.md) | [Agent instructions](AGENTS.md) | [Baseline verification](docs/P0_VERIFICATION.md)

## Roadmap
P0: manual playtest and fixes. P1: complete playable vertical slice and human review. P2: approved character art, animations, environment and audio. P3: real-device Windows and Android testing. P4: isolated benchmark tasks and reproducible agent evaluations. P5: portfolio release.
No commercial studio experience or agent evaluation results are claimed.

# Neon Rift — quality gates and distribution plan

Status as of 2027-01-01. This is an independent prototype/portfolio project, not a commercial release.

## Evidence-based phase assessment

| Stage | Status | Remaining gate |
|---|---|---|
| P0 Core baseline | Automated baseline verified | Human gameplay/device review |
| P1 Functional vertical slice | Two-sector candidate (Batch 19) | Pinned CI, human full-mission test, content scope and tuning |
| P2 Presentation | Provisional procedural art/audio | Approved art direction, readable scale, larger environment, animations, effects, audio and accessibility |
| P3 Platforms | Batch 18 Windows/Web export and 17 Chromium checks successful; Batch 19 CI pending | Actual Windows launch/playtest, physical phone browsers, Android APK/device QA |
| P4 Agent benchmark | Standards, runner and regression suites | Independent tasks, isolated reference solutions, repeatable scoring, real agent evaluation |
| P5 Release | Not ready | Sign-off on all required gates, versioned builds, documented distribution and feedback |

Batch 14's pinned verification passed (144 assertions/16 suites, no stderr). Windows artifact 18176768930 produced; rendered evidence artifact 18178601443 contains five actual 960x540 staged frames. Browser export previously failed with an empty configuration error. Batch 15 corrected the mobile texture-import prerequisite, and the pinned Web export succeeded. Browser test setup first failed on Ubuntu 26.04 before launching the game. After pinning Ubuntu 24.04, run 52601779633 passed both package jobs, including actual Chromium startup, game file loading and keyboard interaction. Artifact 18178766747 contains browser log and screenshots; both images inspected and zero reported browser errors. Manual full browser and mobile-device playtests remain pending. Review of the five rendered frames: status HUD, hazard, objective and pause overlays readable; tiny player/drone, broad HUD strips and repetitive facility still resemble a diagnostic arena rather than the intended cinematic experience. No camera, scale or collision changes until a presentation prototype is reviewed. Actual art, animation and audio remain provisional.

## Independent release gates

1. **Gameplay:** complete both sectors with only input, including hazard, checkpoint, enemy and exit; restart; additional death/respawn and pause cases; no critical blockers.
2. **Visual:** engine-rendered screenshots and human gameplay clips; review silhouette, camera/scale, readability, collision alignment and transitions. Staged screenshots are not a full playthrough.
3. **Audio:** confirm cues, levels, mute/volume and audible playback on speakers/headphones. Headless waveform tests are insufficient.
4. **Distribution:** pinned reproducible export, checksums, browser startup test and real keyboard/touch playthroughs; clean Windows OS launch; Android 15 physical testing when APK is ready.
5. **Performance:** define reference devices and document frame times, memory, loading, sustained play and thermal behavior. No FPS claims without measurements.
6. **Documentation:** controls, known issues, license/provenance, asset registry, changelog, version, commit and QA evidence. No release tag or player-facing deployment without sign-off.

## Distribution and hosting

- Local browser testing from the successful [Web artifact](https://github.com/tylerbryant727/neon-rift-ai-game-benchmark/actions/runs/53118372501/artifacts/18393256887): extract the whole Web artifact, run `python3 -m http.server 8000 --bind 127.0.0.1` in its directory, then visit `http://localhost:8000`. Other people cannot reach your localhost.
- Browser playtest: serve all exported HTML/JS/WASM/PCK files together on an HTTPS static host. Use single-threaded Web export for the initial demo; confirm WebGL 2 and real browser/device behavior.
- Recommended eventual demo: GitHub Pages project site, e.g. `https://tylerbryant727.github.io/neon-rift-ai-game-benchmark/` (illustrative future URL; not deployed or verified). Alternatively, Netlify or Cloudflare Pages. Static hosting avoids needing an always-running game server for the current single-player prototype. No public deployment until Web startup and approved playtesting pass.
- Windows: versioned downloadable archive (current Action artifact is a development candidate, not a release; may require GitHub sign-in and expires). Distribute an approved build via a release once real device QA passes.
- Android: signed or internal testing APK after Android build and device validation. App-store publishing is separate.

## Workflow and review cadence

For each batch: identify issue and acceptance criteria; implement narrowly; run regression, then pinned CI; inspect generated evidence; log what passed, failed and was not tested; fix regressions before feature expansion. Keep main usable for development and don't promote an unverified candidate to a public player release.


## Current scope and remaining milestones
No meaningful global completion percentage is defined: the final content/level count and production acceptance criteria have not been agreed. Two sectors are now implemented for the vertical slice; the second is a gameplay variation, not a separate production-quality environment. Remaining: human playthrough of both sectors; approve visual direction and asset provenance; implement approved extra levels, enemy diversity and campaign save/progression if required; actual Windows and Android/device browser testing; performance measurements; benchmark tasks and independent evaluation; hosting approval and public distribution.

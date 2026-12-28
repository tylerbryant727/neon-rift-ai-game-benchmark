# Architecture and verification plan
The Godot prototype separates rule state (health, dash timing) from the arena controller (input, movement, collision and rendering). This is intentionally a small vertical slice rather than a finished game.

Next: split input, player and hazards into scenes; add enemy state machine, combat, checkpoints and persistence. Use fixed physics steps and explicit state transitions. Add integration tests for actual scene movement, hazard overlap, and multitouch.

Benchmark lifecycle: freeze a baseline commit, define objective acceptance criteria, verify failure on baseline and success on a reference implementation, preserve regression tests, evaluate agent patches in isolated workspaces, record exact engine version, commit, agent configuration, budget and raw test output. Public examples are demonstrations, not blind model evaluations.

Release gate: verified Godot execution, real Android and Windows builds, gameplay capture and reproducible test logs. Do not claim studio employment or commercial shipping history.

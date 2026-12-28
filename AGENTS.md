# Mandatory agent instructions
Scope: entire repository. Read docs/standards/INDEX.md and the relevant specifications before changing code. These are project-specific standards, not industry certifications.
- Plan each change: requirements, dependencies, risks, acceptance criteria, test and rollback strategy. Keep changes incremental and reviewable.
- Preserve causal, temporal, spatial and physical continuity; presentation follows authoritative gameplay state. Document deliberate abstractions.
- Never replace approved assets with placeholders silently, fake screenshots or test results, hardcode answers, weaken tests to pass, or claim runtime/platform verification without evidence.
- Use licensed assets with provenance; no secrets or private client material in this public repository.
- Keep independent evaluator tests and solutions inaccessible to evaluated agents. Public tasks are demonstrations, not blind evaluations.
- Run relevant automated and runtime checks; record commands, versions, hardware, results and unresolved failures. If execution is unavailable, explicitly mark unverified.
- Do not declare a release ready with critical defects, failed required tests, or missing evidence. Human review is required for aesthetics and motion quality.
- Current phase is planning and baseline verification. No feature expansion until the applicable vertical-slice specification and acceptance criteria are agreed.

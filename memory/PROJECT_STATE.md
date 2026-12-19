# Project State

## Current baseline

**Project:** Creators  
**Game:** PROJECT: ROOM ZERO  
**Branch:** `feature/creators-foundation`  
**State:** Foundation documentation and C-002 context-engine specification drafted.

## Verified repository facts

- The repository is private.
- The default branch is `main`.
- The foundation branch exists and contains the initial project documentation.
- `docs/CONTEXT_ENGINE.md` defines the C-002 context-engine contract and acceptance criteria.

## Not yet implemented or verified

- Creators backend or context-engine runtime.
- OpenAI API integration, model selector, and usage telemetry.
- Persistent conversation storage.
- Independent GitHub authentication for the Creators backend.
- Live repository retrieval by a Creators backend.
- RuStudio MCP connection, tool discovery, and permission enforcement.
- ROOM ZERO gameplay systems.

## ROOM ZERO design additions

- `docs/room-zero/VISUAL_PHENOMENA.md` records VP-001, **Atlas Drift** (working label), as a proposed future visual phenomenon based on the user's Rustudio web-rendering observation.
- `docs/room-zero/CROSS_TEAM_AND_INTERPRETATION_SYSTEMS.md` records proposed systems derived from a user-provided Gemini critique: cross-team blind spots, route-quarantine reframing, asymmetric interpretation, stale memory, deferred BRAINCELL contradictions, skepticism as an ambiguous signal, re-entry mismatch, inhabitant misattribution, mundane bureaucracy, and quiet environmental changes.
- `docs/room-zero/GAMEPLAY_STRUCTURE_AND_SYSTEM_INVESTIGATION.md` records a second user-provided Gemini investigation covering the underdefined gameplay loop, missing navigation/communication/inspection/recovery systems, five candidate systems (Ledger Drift, Witnessed Silence, Contradiction Leases, Residual Cartography, and Convergence Seams), and multiplayer failure modes.
- These are design investigations only. Their proposals are not approved baseline decisions, implemented systems, or mandatory features. The Convergence Seams proposal does not replace the current DREAD separation baseline.

## Active milestone

**C-002 — Creators Context Engine**

- Specification: drafted in `docs/CONTEXT_ENGINE.md`.
- Implementation: not started.
- Verification: not run.
- Next prerequisite: select backend runtime and deployment target.
- Credential: not required for specification or mock-based development. Create a repository-limited fine-grained token only when the backend secret configuration and live GitHub adapter are ready.

## Status discipline

A design document is not an implementation. A source file is not proof of runtime behavior. A test is verified only when its procedure and result are recorded.

## Gameplay loop reassessment

- `docs/room-zero/GAMEPLAY_LOOP_REASSESSMENT.md` records a follow-up Gemini reassessment proposing the candidate loop **Orient → Commit → Compare → Reconcile**, skill without mastery, a lossy environmental observation model, and multiplayer as non-convergent testimony. It also rejects standalone Contradiction Leases and the proposed Witnessed Silence scope, defers Residual Cartography, narrows Ledger Drift, and retains Convergence Seams for evaluation only. All remain proposals; no implementation is authorized.

- `docs/room-zero/CORRIDOR_4B_PLAYABLE_HYPOTHESIS_REVIEW.md` records a user-provided Gemini scenario and review. It demonstrates possible silent coordination and unresolved testimony, but does not yet demonstrate a sustainable exploration loop. Mark, the stain, the door discrepancy, and the scenario layout remain proposals; no mechanics are approved or implemented.


## Operational leverage hypothesis

- `docs/room-zero/OPERATIONAL_LEVERAGE_HYPOTHESIS.md` records a user-provided redesign of Corridor 4B: optional inspection should provide actionable, fallible information that can influence later decisions without granting progression or making inspection mandatory.
- The review distinguishes direct observation, player interpretation, and the operating heuristic chosen from that interpretation. It also identifies evidence limits for the door, connector loop, and damp stain, and requires conditional rather than universal transfer.
- The Skipper, Mapper, and Reader are treated as possible emergent priorities, not classes or fixed roles.
- This remains a proposed hypothesis. No mechanic, level, reward, clue log, or implementation is approved or claimed.

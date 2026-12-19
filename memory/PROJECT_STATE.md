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

## Active milestone

**C-002 — Creators Context Engine**

- Specification: drafted in `docs/CONTEXT_ENGINE.md`.
- Implementation: not started.
- Verification: not run.
- Next prerequisite: select backend runtime and deployment target.
- Credential: not required for specification or mock-based development. Create a repository-limited fine-grained token only when the backend secret configuration and live GitHub adapter are ready.

## Status discipline

A design document is not an implementation. A source file is not proof of runtime behavior. A test is verified only when its procedure and result are recorded.

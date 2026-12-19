# Decisions

Record accepted project decisions here. Include date, rationale, affected components, and whether a decision supersedes an earlier one.

## D-001 — Separate Creators from ROOM ZERO

- **Decision:** Creators is the AI-assisted development environment; ROOM ZERO is the game.
- **Rationale:** The development tool and the game have different responsibilities and lifecycles.
- **Status:** Accepted.

## D-002 — Keep project knowledge provider-independent

- **Decision:** Store authoritative project specifications and engineering records in version-controlled files rather than relying exclusively on model memory.
- **Rationale:** Models and providers may change; project knowledge should remain portable.
- **Status:** Accepted as an architectural direction.

## D-003 — Begin with read-only integrations

- **Decision:** Initial repository and RuStudio integration should be read-only. Mutations require explicit approval.
- **Rationale:** Establish observability and verify tool contracts before granting write or execution capabilities.
- **Status:** Proposed baseline; enforcement is not yet implemented.

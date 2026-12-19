# PROJECT: ROOM ZERO — Persistence

## Proposed persistence layers

| Type | Duration | Scope |
|---|---|---|
| Room memory | Current expedition | Individual team |
| Building memory | Across expeditions | Global, selective |
| Temporary state | Short duration | Team or room |

## Examples

A moved chair might remain moved throughout an expedition, while temporary lighting changes eventually recover.

Not every action needs to be remembered forever.

## Design constraints

- Persistence is selective, not total.
- Room memory is scoped to the current expedition and individual team.
- Building memory may carry selected information across expeditions.
- Temporary state has a limited duration and a defined team or room scope.

## Open engineering questions

- Exact schemas and versioning.
- Expiration and recovery rules.
- Conflict handling for concurrent team state.
- DataStore budgets, retries, and failure behavior.
- Privacy and data minimization.
- Migration and corruption recovery.

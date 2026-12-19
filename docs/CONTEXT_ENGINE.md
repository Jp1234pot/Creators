# C-002 — Creators Context Engine

## Status

**Specification:** Draft foundation  
**Implementation:** Not started  
**Verification:** Not run  
**Target repository:** `Jp1234pot/Creators`  
**Initial access boundary:** Read-only

This document defines the first implementation milestone for project-aware context. It is a contract for later code, not evidence that a context engine exists.

## 1. Objective

Retrieve authoritative project knowledge from the configured GitHub repository, select material relevant to a task, and deliver a bounded context package to the model with traceable source and revision metadata.

The engine must preserve the distinction between:

1. **Design:** what ROOM ZERO is intended to do.
2. **Implementation:** what source code and project structure currently contain.
3. **Verification:** what has actually been observed or tested.

A design statement must never be silently promoted into an implementation or verification claim.

## 2. Initial scope

### Included

- Read-only access to one explicitly configured repository and branch.
- Retrieval of an explicit allowlisted set of project documents.
- Parsing of Markdown documents and their headings.
- Context selection using task relevance and document relationships.
- Source attribution for every included excerpt or fact.
- Revision tracking using commit SHA and file blob SHA where available.
- Detection and reporting of explicit contradictions between retrieved records.
- Context size limits and deterministic ordering.
- Clear errors for missing files, inaccessible repositories, invalid responses, and stale revisions.

### Excluded

- Repository writes, commits, branch creation, or pull-request creation.
- Arbitrary repository-wide code execution.
- Automatic resolution of conflicting project decisions.
- Treating model-generated summaries as authoritative memory.
- RuStudio MCP calls or Studio mutation.
- Secret entry through the user interface or model prompt.

## 3. Source registry

The initial registry should include:

| Source | Role |
|---|---|
| `docs/PROJECT_IDENTITY.md` | Creators and ROOM ZERO identity boundary |
| `docs/ARCHITECTURE.md` | Creators target architecture |
| `docs/room-zero/*.md` | Game design specifications |
| `memory/PROJECT_STATE.md` | Current project status |
| `memory/DECISIONS.md` | Accepted and proposed decisions |
| `memory/UNRESOLVED.md` | Open questions |
| `memory/VERIFICATION.md` | Evidence-backed verification records |

The registry is an allowlist, not permission to read every repository path. Future additions must be explicit and reviewed.

## 4. Context package contract

Each assembled package must contain:

- Task identifier and normalized task description.
- Repository full name, requested branch/ref, and resolved commit SHA.
- Selected source records, each with path, blob SHA if available, heading or range, and content.
- Source classification: design, implementation, verification, decision, or unresolved.
- Selection reason for each source.
- Detected conflicts and unresolved references.
- Truncation/omission report.
- Context-engine version and assembly timestamp.

If the backend cannot establish a commit-level snapshot, it must label the snapshot as non-atomic and avoid claiming that all files came from one revision.

## 5. Retrieval and assembly pipeline

1. Validate task input and configured repository identity.
2. Resolve the requested branch to a commit SHA.
3. Read only allowlisted paths.
4. Validate response status, content encoding, path identity, and size limits.
5. Record each file's blob SHA and source classification.
6. Parse headings and split content into bounded sections without changing source meaning.
7. Rank sections by direct task relevance, explicit references, and required project-wide invariants.
8. Include mandatory context: project identity, relevant architecture boundaries, current state, and applicable decisions.
9. Detect explicit conflicts, such as a decision marked superseded or a state claim contradicted by a verification record.
10. Assemble a bounded package with provenance attached to every selected section.
11. Return the package and a retrieval report. Do not silently discard conflicts or truncation.

## 6. Conflict handling

The engine reports conflicts; it does not decide project truth by guessing.

Examples:
- A design document says a system is planned, while project state says it is not implemented. This is normally a valid design/implementation distinction, not a contradiction.
- Two accepted decisions prescribe incompatible behavior. Report a decision conflict.
- A verification record claims a pass for a revision that differs from the currently retrieved revision. Report revision scope.
- A document says a feature is implemented while the state record says it is not. Report a status conflict and request evidence.

Conflict output must include both source paths and the relevant excerpts or headings.

## 7. Security and credentials

- GitHub credentials remain server-side and must never enter prompts, logs, client bundles, Luau, or committed files.
- Prototype authentication may use a fine-grained personal access token with access limited to this repository and **Contents: Read-only**. Do not request write permissions for C-002.
- A GitHub App may be preferable for a longer-lived multi-user deployment; that choice remains open until the backend deployment model is selected.
- Load credentials from a protected environment or secret manager. Never put a real token in `.env.example`.
- Redact authorization headers and token-like values from errors and logs.
- Enforce request timeouts, response-size limits, rate-limit handling, and bounded retries.
- The user must create and store the credential in the backend's secret configuration. It must not be pasted into chat.

## 8. Failure behavior

The engine must fail closed when:
- Repository identity does not match configuration.
- The configured branch/ref cannot be resolved.
- A required source is missing or inaccessible.
- Content cannot be decoded or validated.
- A response exceeds configured limits.
- Provenance cannot be attached to a selected source.

Optional source failures may be returned as partial context only when explicitly marked. The model must be told which sources were unavailable.

## 9. Acceptance criteria

C-002 is not complete until all criteria pass:

- **C2-A01:** Repository and branch are configuration values, not user-controlled arbitrary URLs.
- **C2-A02:** Retrieval is restricted to the explicit path allowlist.
- **C2-A03:** Every selected source has a path and revision identifier.
- **C2-A04:** Context package records the resolved repository commit.
- **C2-A05:** Design, implementation, verification, decision, and unresolved records remain distinguishable.
- **C2-A06:** A known conflicting fixture is reported with both source references.
- **C2-A07:** A planned feature is not misreported as implemented.
- **C2-A08:** Missing required files and invalid responses fail closed.
- **C2-A09:** Context truncation is explicit and reproducible.
- **C2-A10:** Tests prove that credentials are absent from prompts, logs, and returned context.
- **C2-A11:** No repository write operation is exposed by the C-002 adapter.
- **C2-A12:** A repeated retrieval at the same commit and configuration produces the same ordered source set.

## 10. Implementation gate

Before coding the live adapter, select the backend runtime and deployment target. Then implement the repository client behind a narrow interface and test it against mocked GitHub responses.

Only when the backend can load a secret securely and run locally or in its intended host should the user create a fine-grained token. The token must be limited to this repository with Contents: Read-only. Live retrieval must be tested without printing or exposing the token.

## 11. Completion evidence

Record:
- Source revision and implementation commit.
- Backend runtime and version.
- Test commands and complete results.
- Mock test coverage for success, denial, missing files, rate limits, malformed responses, conflict reporting, and truncation.
- A live read-only retrieval result with secrets redacted.
- A negative check proving that write operations are unavailable.

Until this evidence is recorded in `memory/VERIFICATION.md`, C-002 remains unverified.

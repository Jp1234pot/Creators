# Creators Architecture

## 1. Purpose and scope

Creators is intended to connect an AI model to project documentation and a live RuStudio development environment. The architecture below is a proposed target, not a description of a completed implementation.

## 2. Logical components

| Component | Responsibility | Initial boundary |
|---|---|---|
| User interface | Chat, task status, model selection, approvals | No provider secrets in client code |
| Creators backend | Orchestration, authentication, policy enforcement | Holds server-side credentials |
| Model adapter | Sends context and tool definitions to a selected model | Model ID is explicit and observable |
| Project knowledge | Versioned specifications, decisions, and state | Git repository is authoritative |
| Context manager | Retrieves relevant project material and assembles task context | Cite source paths and revisions internally |
| RuStudio MCP connection | Discovers and invokes available Studio tools | Begin read-only |
| Permission manager | Enforces action scopes and approvals | Deny by default for mutations |
| Verification layer | Runs checks and records evidence | No unsupported success claims |

## 3. Data flow

1. A user submits a task through the Creators interface.
2. The backend identifies the selected model and task scope.
3. The context manager retrieves relevant documentation from the Creators repository.
4. If needed, the backend requests live project information through the configured RuStudio MCP connection.
5. The model reasons over the supplied context and available tool descriptions.
6. Read operations may run within their granted scope.
7. Mutating or consequential operations are presented for explicit approval.
8. Results, changed files, test output, and verification status are recorded separately.

## 4. Model selection and observability

The model is selected in the API request, not by the API key. Creators should:

- Store the configured model identifier in server-side configuration.
- Display the selected identifier in the interface.
- Record the requested model and returned response metadata for each task.
- Avoid hardcoding an unverified model identifier in documentation.
- Check current API model availability and feature compatibility during implementation.

## 5. Repository access

The private GitHub repository is the authoritative source for versioned project knowledge. The future backend must authenticate independently to GitHub using a narrowly scoped credential or GitHub App installation.

The current ChatGPT GitHub connection does not automatically grant the future Creators backend access.

Initial repository integration should be read-only. Never embed GitHub credentials or OpenAI API keys in Luau, client-side application bundles, or committed files.

## 6. RuStudio MCP integration

The integration must first discover and record the actual MCP endpoint, transport, authentication requirements, tool names, input schemas, and supported operations. Prior research suggested a RuStudio MCP interface, but its current availability and exact capabilities must be re-verified before implementation.

Do not assume that a local loopback endpoint is reachable by a remote API service. If a relay or backend bridge is required, validate its security and transport behavior.

## 7. Permission stages

| Stage | Capabilities |
|---|---|
| P0 | Documentation-only reasoning |
| P1 | Read repository and read-only Studio inspection |
| P2 | Propose code and instance changes without applying them |
| P3 | Apply individually approved changes |
| P4 | Run individually approved runtime or test operations |

No stage is considered enabled merely because it appears in this document.

## 8. Trust and verification

Keep these states distinct:

- **Specified:** stated in an approved design document.
- **Implemented:** present in source or project structure.
- **Observed:** retrieved from a live environment.
- **Tested:** exercised by a recorded test procedure.
- **Verified:** evidence satisfies the stated acceptance criteria.
- **Unresolved:** evidence is missing, contradictory, or incomplete.

A successful tool call is not, by itself, proof that the intended game behavior works.

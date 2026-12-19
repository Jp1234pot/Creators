# Unresolved Questions

This file tracks open questions. An item should be removed only when its resolution is documented in an accepted decision or specification.

## Creators

- Which backend runtime and deployment target should be used for C-002?
- Which currently available OpenAI API model(s) meet the required tool-calling and context needs?
- What is the intended user interface and authentication model?
- What storage is required beyond the Git repository and conversation state?
- What usage limits, budget controls, and audit logs are required?

## GitHub

- For the first live backend prototype, should authentication use a fine-grained personal access token, with a GitHub App considered for longer-term multi-user deployment?
- What credential rotation and revocation procedure should be used?
- C-002's initial permission boundary is specified as repository-scoped Contents: Read-only. Additional permissions require a separate reviewed milestone.

## RuStudio MCP

- What is the currently supported MCP endpoint and transport?
- Is a cloud relay available and how is it authenticated?
- What tools and input schemas are actually exposed?
- Which operations are read-only, mutating, or capable of executing code?
- How will the backend securely reach the MCP service?

## ROOM ZERO

See the individual design documents for system-specific open engineering questions.

### Gameplay structure investigation

- What is the expedition's purpose or exit condition, if any?
- What player decisions should sustain engagement during uneventful exploration?
- Which navigation, communication, inspection, and recovery affordances are necessary?
- What is the maximum permitted cross-team influence?
- Should DREAD separation remain a fixed forward displacement, or may a later design support convergence-based reunion?
- How should shared BRAINCELL use relate to individualized perceptual exposure?
- Which observations should expose provenance without revealing definitive truth?
- What information may persist between expeditions, and who may contribute to it?
- Which inhabitants have functional roles beyond environmental presence?

All items above remain unresolved. The Gemini-derived investigation is proposed material, not an accepted decision.

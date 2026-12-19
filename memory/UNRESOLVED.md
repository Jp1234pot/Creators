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

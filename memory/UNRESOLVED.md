# Unresolved Questions

This file tracks open questions. An item should be removed only when its resolution is documented in an accepted decision or specification.

## Creators

- Which backend runtime and deployment target should be used?
- Which currently available OpenAI API model(s) meet the required tool-calling and context needs?
- What is the intended user interface and authentication model?
- What storage is required beyond the Git repository and conversation state?
- What usage limits, budget controls, and audit logs are required?

## GitHub

- Which authentication method will the Creators backend use: fine-grained token for a prototype or GitHub App for longer-term use?
- Which exact repository permissions are required for each operation?

## RuStudio MCP

- What is the currently supported MCP endpoint and transport?
- Is a cloud relay available and how is it authenticated?
- What tools and input schemas are actually exposed?
- Which operations are read-only, mutating, or capable of executing code?
- How will the backend securely reach the MCP service?

## ROOM ZERO

See the individual design documents for system-specific open engineering questions.

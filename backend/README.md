# Creators Backend

This directory is reserved for the Creators backend.

Planned responsibilities:

- Secure OpenAI API requests and model selection.
- GitHub repository retrieval.
- RuStudio MCP transport and tool orchestration.
- Context assembly and task state.
- Permission checks, approvals, and audit records.

No backend implementation is present yet.

## Security baseline

- Keep provider and GitHub credentials server-side.
- Load secrets from an approved secret manager or protected environment configuration.
- Never commit real credentials.
- Do not expose secrets to Roblox clients or Luau scripts.
- Apply least-privilege permissions and bounded request budgets.

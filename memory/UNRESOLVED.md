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

### Gameplay loop reassessment

- Can **Orient → Commit → Compare → Reconcile** sustain meaningful decisions during ordinary traversal without objectives, rewards, or mandatory interactions?
- What expedition duration and pacing should be targeted, and what playtest evidence should determine it?
- How can solo players and quiet parties participate meaningfully without voice chat?
- How can learned player heuristics remain useful but non-deterministic?
- What minimum bounded observation history is needed for environmental responses?
- What rule interaction model and test coverage are needed before setting a maintainable rule-family ceiling?
- Should rare Ledger Drift discrepancies be folded into existing room/building memory?
- Should Convergence Seams ever extend or replace DREAD's current forward-displacement behavior?

All remain unresolved. The follow-up reassessment does not approve a new baseline mechanic.

### Corridor 4B playable hypothesis

- Does ordinary inspection provide information that changes later route decisions, or do players rationally ignore it?
- Can position and flashlight aim communicate enough without voice/text chat or a dedicated Mark system?
- Does the door-state disagreement read as intentional ambiguity, a mundane self-closer, player memory error, or a software defect?
- Does the damp stain contribute anything beyond attracting attention?
- Do optional inspections remain relevant on repeat runs, or does the forward route dominate?
- What playtest evidence distinguishes engagement from mere time spent waiting or re-checking?

All remain unresolved. Corridor 4B is a proposed prototype scenario, not an approved level or mechanic specification.


### Operational leverage hypothesis

- Can an optional observation in one room change a later decision in a useful but defeasible way?
- What makes a later feature sufficiently related for a learned heuristic to transfer without implying a universal building rule?
- Can players distinguish direct observation, interpretation, and the operating heuristic they choose to follow?
- Can a confidence trap remain consequential but manageable, without becoming an unavoidable punishment?
- Does investigation retain value on repeat runs while direct-route play remains fully viable?
- Can players communicate these heuristics through spatial signals without voice/text chat or a mandatory clue log?

All remain unresolved. `OPERATIONAL_LEVERAGE_HYPOTHESIS.md` is a design proposal, not an accepted gameplay system.

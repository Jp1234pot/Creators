# PROJECT: ROOM ZERO — Gameplay Loop Reassessment

**Status:** Proposed design reassessment. Nothing in this document is approved or implemented.
**Source:** User-provided Gemini follow-up responding to the earlier gameplay-structure investigation; curated with compatibility notes.
**Related document:** [GAMEPLAY_STRUCTURE_AND_SYSTEM_INVESTIGATION.md](GAMEPLAY_STRUCTURE_AND_SYSTEM_INVESTIGATION.md)

## Executive assessment

The follow-up improves the investigation by moving from a list of possible systems toward a candidate minute-to-minute player loop:

**Orient → Commit → Compare → Reconcile.**

This is a useful design hypothesis, not an established gameplay rule. It frames exploration as route commitment under partial memory: players orient from imperfect cues, make traversal choices, compare observations, and decide whether a discrepancy warrants further action or can be left unresolved.

The principal unresolved risk remains experiential: the loop may be coherent on paper but still feel passive during long stretches without salient occurrences. It must be evaluated through player behavior, not assumed to work because its verbs are well-defined.

## 1. Candidate exploration loop

### Orient
Players read physical and architectural cues such as sightlines, floor transitions, signage, sound occlusion, and spatial continuity.

**Constraint:** Cues should support orientation without becoming a deterministic puzzle language or a truth detector.

### Commit
Players make traversal choices: pace, grouping, splitting, lingering, passing through, or leaving a trace where the environment permits it.

**Constraint:** These choices should have understandable local implications without becoming mandatory checklists or resource-farming actions.

### Compare
Players compare what changed with what remained anchored across teammates, routes, or repeated visits.

**Constraint:** No account should receive automatic authoritative status merely because it is more detailed, more popular, or recorded by the game.

### Reconcile
Players choose whether to re-check, reroute, wait, use an existing capability such as BRAINCELL, or continue while accepting uncertainty.

**Constraint:** Reconciliation is a player decision, not a promise that every discrepancy can be resolved.

## 2. Skill without mastery

The follow-up proposes that players can develop practical judgment without gaining power over the building.

Candidate learned skills:
- Distinguishing relatively stable structural cues from contingent environmental changes.
- Recognizing different forms of mismatch without knowing their cause.
- Learning how teammates communicate and where their interpretations tend to diverge.
- Recognizing when not to interact with an occurrence.

This framing is compatible with ROOM ZERO if heuristics remain local, defeasible, and non-universal. A learned pattern should improve judgment in some contexts without becoming a permanent solution key.

**Open design test:** Can experienced players become more observant and coordinated without becoming reliably able to predict or control the building?

## 3. Proposed building observation model

The follow-up describes the building as a **lossy, archival state-sorter**, using sparse observations, delayed ingestion, bounded history, collisions between independent rule families, and some changes that are not player-triggered.

This may be useful as an implementation model for environmental response. It is not an approved explanation of the building's ontology, identity, intention, or internal nature.

Candidate implementation properties:
- Store coarse bounded observations rather than inferred motives or emotional states.
- Permit delayed and incomplete processing.
- Allow separately scoped rules to affect the same environmental context.
- Retain some independent environmental variation so that every change is not attributable to player action.

Risks:
- Too much consistency can make the building look like a deliberate intelligent antagonist.
- Too little consistency can make behavior feel arbitrary and unlearnable.
- Too many interacting rule families can make debugging and verification impractical.
- A visible response immediately following an action can create false causal assumptions.

**Constraint:** Do not encode a master plan, universal player-intent classifier, or omniscient memory model. The proposed sorter is a technical hypothesis only.

## 4. Reassessment of the five candidate systems

| Candidate | Follow-up assessment | Curatorial assessment |
|---|---|---|
| Ledger Drift | Retain only rare, low-stakes signage or manifest discrepancies; remove audit-delta framing. | Potentially testable as a small extension of existing room/building memory. Records must never control authoritative access, route ownership, or progression. |
| Witnessed Silence | Reject in its proposed scope. | Defer. Per-player witness tracking adds replication and lifecycle complexity while overlapping individualized perception and DREAD. |
| Contradiction Leases | Reject as a standalone system. | Do not introduce a separate timed exception economy. Any future bounded BRAINCELL exception must be evaluated inside the existing BRAINCELL design, not as a new resource loop. |
| Residual Cartography | Deprioritize until the single-expedition loop works. | Defer. It overlaps selective building memory and risks veteran advantage, stale guidance, and global memory poisoning. |
| Convergence Seams | Retain for guarded prototyping. | Interesting DREAD recovery-topology option, but it changes the current forward-displacement baseline. It must not replace that baseline without an explicit decision. |

No candidate is approved for implementation by this reassessment.

## 5. Multiplayer as non-convergent testimony

The follow-up reframes multiplayer disagreement as a gameplay structure rather than merely a difference in visual effects.

Candidate structure:
- Players who separate carry different partial accounts into later shared spaces.
- The game does not automatically certify one player's account as true and another's as false.
- Players decide which account is useful for a particular claim, such as a sound location or a sign observation.
- Physical constraints may eventually force a route decision without resolving the original disagreement.

Risks and constraints:
- Disagreement must not become arbitrary obstruction or a griefing tool.
- Voice chat cannot be a required dependency.
- Silent players and players who do not communicate must still have meaningful ways to orient and participate.
- No player should be able to falsify authoritative route ownership or critical progression by supplying misleading testimony.
- Accessibility options must not remove essential information or impose a competitive disadvantage.

**Open design test:** Can a quiet or non-voice team still make meaningful decisions using shared environmental cues and optional low-bandwidth communication?

## 6. Rejected and deferred directions

### Reject: Contradiction Leases as a standalone system
The timed-lease framing risks turning BRAINCELL into a cooldown or buff/debuff sub-game and duplicates its existing mechanical-contradiction concept.

### Reject or defer: Witnessed Silence in its proposed scope
Per-player witness state is expensive relative to its current gameplay value and overlaps existing perceptual systems.

### Revise: Ledger Drift
Keep only occasional, low-stakes record/signage inconsistencies. Do not build a separate audit subsystem.

### Deprioritize: Residual Cartography
Do not add cross-expedition player-facing annotations until ordinary traversal and within-expedition coordination are demonstrated to work.

### Retain for evaluation: Convergence Seams
Investigate only after DREAD separation and route recovery invariants are documented. Any prototype must have server-authoritative route validation, disconnect handling, and a fallback that prevents softlocks and route skipping.

## 7. Unresolved design questions

1. What expedition duration and pacing should be targeted, and what evidence would justify that target?
2. How does the experience remain engaging for solo players, quiet parties, and parties with uneven participation?
3. What low-bandwidth communication or shared reference mechanisms are optional but useful?
4. How can player skill become meaningful without creating deterministic rules for predicting the building?
5. What observation history is actually necessary for the proposed environmental response model?
6. How many independently scoped response rules can be maintained and tested before interactions become difficult to reason about?
7. Should Ledger Drift be represented as part of existing room/building memory rather than a distinct subsystem?
8. Under what conditions, if any, should Convergence Seams replace or extend the current DREAD forward-displacement behavior?

## 8. Technical caution: rule-family ceiling

Do not choose an arbitrary maximum number of rules before the rule schema and interaction model exist.

A practical ceiling should be derived from:
- Explicit ownership and scope for each rule.
- Defined input and output contracts.
- Deterministic priority or conflict handling where rules overlap.
- Bounded state and event history.
- Unit tests for each rule in isolation.
- Pairwise and selected higher-order interaction tests.
- Lifecycle tests for room unload, player disconnect, team changes, and expedition end.
- Observability sufficient to explain which rule contributed to an outcome without claiming that the in-world building has a complete explanation.

The engineering goal is not to maximize the number of rules. It is to keep the response model inspectable, bounded, and testable.

## 9. Recommended investigation order

1. Specify a minimal ordinary-traversal scenario with no major occurrence, puzzle, reward, or combat.
2. Identify the concrete decisions players can make in that scenario and what local consequences those decisions have.
3. Evaluate the scenario with solo, quiet-party, and communicating-party assumptions.
4. Define what information is shared, individualized, remembered, or lost during separation.
5. Only then prototype a minimal environmental response model.
6. Revisit Ledger Drift and Convergence Seams only if the baseline loop exposes a specific need they solve.

## Acceptance status

This document records a proposed Gemini reassessment and curatorial analysis. The loop, observation model, non-convergent testimony structure, and candidate systems remain proposals. Existing ROOM ZERO baseline documents remain authoritative for their own established design content until an explicit decision changes them. No gameplay implementation or runtime verification is claimed.

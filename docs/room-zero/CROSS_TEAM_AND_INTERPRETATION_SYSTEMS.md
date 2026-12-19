# PROJECT: ROOM ZERO — Cross-Team and Interpretation Systems

**Status:** Proposed design material. None of the systems below are approved or implemented.  
**Source:** User-provided Gemini critique and proposal list, curated here with design constraints and evaluation notes.  
**Purpose:** Explore mechanics that emerge from ROOM ZERO's imperfect building interpretation, independently routed teams, selective memory, and non-lethal perceptual systems.

## Design premise

The building does not need to deliberately deceive players. Its incomplete, outdated, or conflicting interpretations may create conditions in which players cannot reliably agree about what happened.

These systems should arise from the existing identity of ROOM ZERO rather than from adding familiar horror-game conventions. Not every disagreement should be a hallucination: sometimes one interpretation may be accurate, both may be inaccurate, or the difference may have no practical significance.

## 1. Cross-Team Blind Spots

### 1.1 Echoed Assumptions

**Proposal:** Behavior from one team may become an imperfect input to the building's interpretation of another team's surroundings.

Examples:
- Team A repeatedly rushes through classrooms and forcefully closes doors.
- Team B later encounters an apparently recently used coffee cup in an otherwise empty office.
- A sign in Team B's route points toward a room that is not present on its route.
- Footsteps seem to come from a distant branch associated with another team's activity.

**Constraint:** Team A's behavior must not directly control Team B's route or environment. It may influence an interpretation that the building subsequently expresses through limited environmental details. The result should remain indirect, selective, and potentially inaccurate.

### 1.2 Route Quarantine Friction

**Proposal:** When a team attempts to force access across a boundary assigned to another team's route, the building may reframe the apparent threshold instead of presenting a conventional access-denied barrier.

Possible expressions:
- The doorway appears to be a janitor closet.
- The threshold appears to be a blank section of plaster wall.
- A maintenance ticket or work order refers to a doorway that the team cannot locate.

**Constraint:** Route ownership remains server-authoritative. Environmental reframing is presentation, not a security boundary. It must not grant access to another team's route or weaken route isolation.

## 2. False Consensus and Testimony Drift

### 2.1 Asymmetric Object Naming

**Proposal:** Teammates may receive different labels or sensory descriptions for the same object.

Example:
- One player hears a low hum.
- Another player hears something resembling a typewriter.

The underlying authoritative object may remain unchanged. Differences belong to individualized interpretation or presentation.

**Constraint:** Do not make every discrepancy a deliberate deception. Preserve uncertainty about whether an interpretation is accurate, incomplete, or irrelevant. Provide accessibility and comfort controls for individualized audio and visual effects.

### 2.2 Stale Building Memory as Rumors

**Proposal:** Selective memory carried across expeditions may leave behind conclusions that are outdated or wrong.

Possible expressions:
- Chalk warnings refer to hazards that are no longer present, or never existed.
- A locker behaves differently when a team acts as though it expects a particular inhabitant.
- Old schedules, signs, or notes imply a history that does not align with the current environment.

**Constraint:** Persistent information is not a reliable global truth store. Preserve provenance, uncertainty, decay, and the possibility of contradictory records. Avoid turning every note into a clue or objective.

## 3. Negative-Space Mechanics and BRAINCELL Restraint

### 3.1 Deferred or Unresolved Contradictions

**Proposal:** A mechanical contradiction caused by BRAINCELL use may remain unresolved and become relevant later through an otherwise mundane interaction.

The consequence need not occur immediately after use, and its later expression need not be a fixed punishment.

**Constraint:** Do not turn this into a predictable hidden debt meter. Avoid a deterministic use-count-to-punishment loop. Any delayed effect must remain bounded by explicit authoritative rules and must not corrupt shared game state.

### 3.2 Skepticism as a Stance

**Proposal:** A player or team may decline to engage with an occurrence. The absence of an expected response may itself become one possible input to the building's interpretation.

A lack of engagement could sometimes coincide with reduced DREAD escalation, but should not guarantee suppression.

**Constraint:** Refusal must not become a reliable DREAD-off switch or an optimal exploit. Non-engagement is one ambiguous signal among many, not immunity.

## 4. Non-Lethal Consequence Loops

### 4.1 Re-Entry Mismatch

**Proposal:** After a DREAD-related separation and return, the separated player may have a different room sequence, remembered layout, or interpretation from the rest of the team.

This can create navigation disagreement without ending the expedition.

**Constraint:** Keep the authoritative route and player position valid. Distinguish player-specific perception or memory from actual route state. The mismatch should not create a softlock or make cooperation impossible.

### 4.2 Inhabitant Misattribution

**Proposal:** An inhabitant may react to a player's team or to an imperfectly attributed history that the player did not personally create.

Possible expressions:
- An inhabitant recognizes the player as though they belong to another team's prior encounter.
- An inhabitant offers an unexpected badge or refers to an action the player did not perform.
- An inhabitant asks about an event associated with an outdated or mistaken building memory.

**Constraint:** Treat this as uncertain attribution, not a reliable reputation or quest system. Avoid implying that one team's actions grant direct control over another team's NPC interactions.

## 5. Anti-Clone Presentation Principles

### 5.1 Mundane Bureaucracy

**Proposal:** Use ordinary administrative artifacts to express imperfect memory and conflicting interpretations.

Examples:
- Work orders.
- Outdated schedules.
- Conflicting floor maps.
- Maintenance notes.
- Room labels that no longer match the visible layout.

**Constraint:** These artifacts should support the feeling of an ordinary building with imperfect records. Avoid turning them into lore dumps, mandatory puzzle instructions, or a constant stream of ominous messages.

### 5.2 Quiet Failure States

**Proposal:** Express environmental change through absence or subtle alteration rather than a dramatic scare.

Examples:
- A familiar background hum is missing.
- A door is now unlocked without explanation.
- A chair faces a different direction.
- An expected object is absent.

**Constraint:** Quiet changes should remain legible enough to be experienced, but need not always be noticed or explained. Not every change requires a sound sting, cinematic, or explicit confirmation.

## Cross-system constraints

- **Imperfect interpretation:** The building observes and interprets; it does not know everything.
- **Independent occurrences:** Not every event is caused by player behavior or by another team.
- **Team isolation:** Cross-team influence is indirect and cannot override route ownership or authoritative state.
- **Selective persistence:** Memory may be stale, partial, contradictory, or absent. It is not perfect or permanent.
- **Perception versus world state:** Individualized presentation must not silently mutate authoritative gameplay state.
- **Non-lethal continuity:** DREAD-related disruption does not end the expedition and should not create unrecoverable states.
- **No guaranteed exploit loops:** Skepticism, BRAINCELL restraint, or any other single behavior must not become a deterministic way to disable a system.
- **No forced horror grammar:** Prefer contextual, mundane, and sometimes unnoticed changes over constant pursuit, stingers, lore dumps, or explicit scare confirmation.

## Open questions

- What information, if any, can pass between team interpretations, and at what level of aggregation?
- How are cross-team echoes selected, attributed, and allowed to decay?
- How are individualized labels and sensory cues represented without changing authoritative objects?
- Which building memories can cross expedition boundaries, and how is their uncertainty represented?
- How can delayed BRAINCELL consequences remain bounded without becoming predictable?
- How should re-entry mismatch preserve navigation, accessibility, and cooperative play?
- What prevents inhabitant misattribution from becoming a conventional reputation or quest mechanic?
- Which quiet environmental changes are detectable, and how can players avoid being forced to notice every one?

## Acceptance status

This document records proposals for later evaluation. It does not amend the existing baseline as approved design, authorize implementation, or establish that any example is required. Promote an individual proposal into the approved baseline only after explicit review and a corresponding decision record.

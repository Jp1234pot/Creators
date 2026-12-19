# PROJECT: ROOM ZERO — Gameplay Structure and System Investigation

**Status:** Proposed design investigation. No proposal below is approved or implemented.  
**Source:** User-provided Gemini deep design investigation, curated with evaluation notes and compatibility checks against the existing ROOM ZERO documents.  
**Purpose:** Examine the playable loop, multiplayer identity, missing interaction systems, cross-system failure modes, and five candidate mechanics.

## Executive finding

The largest unresolved design risk is not a lack of atmospheric content. It is the absence of a sufficiently defined minute-to-minute gameplay loop.

ROOM ZERO currently has a recognizable environmental premise and several unusual system ideas, but it does not yet explain consistently what players choose to do during an ordinary stretch of an expedition, why those choices matter, or what makes continued exploration engaging when no conspicuous occurrence happens.

The investigation suggests a direction based on **grounding, observation, communication, commitment, and recovery**. These are candidate verbs and system areas, not a finalized gameplay loop.

## 1. Existing strengths identified by the investigation

- **Non-lethal spatial separation:** DREAD can alter the party's spatial arrangement and information distribution without ending the expedition.
- **Non-binary disagreement:** Differences between players need not resolve into a simple true-versus-false or sane-versus-hallucinating distinction. A discrepancy may be divergent, mutually missed, asymmetrically noticed, or irrelevant.
- **Parallel teams:** Multiple independently routed teams in one expedition create opportunities for indirect information bleed and different interpretations.
- **Non-meter BRAINCELL design:** The existing concept avoids a conventional mana bar and predictable punishment meter.
- **Rooms that need not be objectives:** Ordinary rooms can exist without being puzzles, gates, or mandatory encounters.

These strengths are observations from the critique, not new approved mechanics.

## 2. Design weaknesses and unresolved tensions

### 2.1 The exploration loop is underdefined

The current documents do not yet establish a repeatable set of player decisions for uneventful periods. Traversal alone may become passive if rooms offer no meaningful affordances, commitments, or reasons to compare information.

Potential player verbs to investigate:
- Traverse and choose routes.
- Inspect objects, spaces, or environmental records.
- Compare observations with teammates.
- Leave, carry, or interpret traces.
- Wait, wedge, tag, move, or otherwise interact with ordinary affordances.
- Decide whether a situation warrants using BRAINCELL.
- Manage separation and reunion risk.

**Constraint:** These verbs should not turn every room into a checklist, puzzle, resource node, or mandatory interaction. Some rooms must remain ordinary and skippable.

### 2.2 Side rooms need value without mandatory objectives

The critique identifies a gap between the intention that rooms can simply exist and the lack of established reasons to enter optional spaces.

Possible value can be informational, navigational, social, environmental, or simply experiential. No single category should be required in every room.

**Open issue:** Determine how optional exploration can matter without making players feel that every unvisited room contains a missed reward.

### 2.3 The building's interpretation risks appearing too intelligent

If player behavior produces highly legible, repeatable reactions, players may infer a deliberate personality or a simple hidden classifier.

**Constraint:** Keep observation partial, aggregated where appropriate, fallible, and non-exhaustive. Avoid obvious one-action/one-reaction rules. Randomness alone is not a substitute for coherent constraints.

### 2.4 Perceptual cinematics need post-cinematic consequences

The existing peaceful DREAD cinematic identity is intentional. The critique raises a multiplayer concern: a cinematic may feel like a pause unless the player's subsequent information, spatial relation, communication, or route experience differs.

**Constraint:** Do not require every cinematic to change mechanics. Investigate whether some encounters can produce subtle, recoverable differences after the interruption without turning captions into instructions or the cinematic into a conventional punishment.

### 2.5 Room categories do not yet define traversal

Room categories organize content, but do not specify spatial consequences such as elevation, bottlenecks, sightlines, alternate paths, or return-path friction.

**Open issue:** Define a spatial grammar for route construction separately from room themes and visual categories.

### 2.6 Shared BRAINCELL use and individual perception need a clearer boundary

BRAINCELL is shared at team scope, while perceptual consequences may be individualized. The design does not yet answer how individual exposure is attributed, whether repeated users can transfer or distribute effects, or how team-level use relates to individual presentation.

**Constraint:** Do not assume that rotating users should reliably evade effects, or that every team member must receive identical perception. The authoritative mechanical outcome and individualized sensory presentation must remain distinguishable.

### 2.7 Inhabitants need a reason to exist without becoming quest-givers

NPCs that never affect the experience may become decorative overhead. Making every inhabitant interactive, however, risks turning the building into a conventional quest or dialogue system.

**Open issue:** Identify a limited set of meaningful environmental roles for inhabitants, including the possibility that some simply remain present and do nothing.

## 3. Missing system areas to investigate

These are identified gaps, not approved features.

### 3.1 Spatial grounding and navigation

Potential functions:
- Player-created or environmental markers.
- Physical landmarks and sightline anchors.
- Inconsistent floor plans or room labels.
- Ways to reconstruct a route after DREAD separation.

**Constraint:** Avoid a perfect global minimap that removes uncertainty. Markers must not become an exploit for crossing quarantined routes or a source of unbounded persistent data.

### 3.2 Low-bandwidth field communication

Potential channels:
- Short-range sound or voice propagation.
- Typed or stamped notes.
- Delayed intercoms.
- Physical signals or markers.

**Constraint:** Communication limits must not exclude players who cannot or do not use voice chat. Text and accessibility alternatives are necessary. Do not make unreliable communication the only way to cooperate.

### 3.3 Inspection and provenance

Potentially expose limited context about an observation, such as:
- Whether it is local or ambient.
- Whether it is recent or stale.
- Whether it was directly observed or inherited.
- Whether its source is uncertain.

**Constraint:** Never expose a definitive "real versus fake" indicator. Provenance should clarify the origin or quality of an observation without resolving its truth.

### 3.4 Consequence-bearing ordinary interactions

Potential interactions to investigate include moving, wedging, tagging, carrying, waiting, or dismantling ordinary objects.

**Constraint:** Actions should have bounded, understandable physical consequences. Avoid making every interaction a hidden trigger or permanent commitment.

### 3.5 Separation recovery

The current DREAD concept establishes separation and continued expedition, but recovery and reunion rules remain open.

**Constraint:** Separation may create tension and information asymmetry, but must not create an unrecoverable route, require a server hop, or depend on an unavailable teammate.

### 3.6 Expedition pacing and exit structure

Potential soft phases:
- Entry.
- Drift.
- Divergence.
- Convergence or exit.

**Constraint:** These are possible pacing descriptions, not a mandatory linear quest. The expedition's exit condition remains undecided.

## 4. New candidate systems

### 4.1 Ledger Drift — deferred audit and schema mismatch

**Proposal:** The building's records of rooms, occupancy, use, or route assignment may diverge from live environmental conditions. The mismatch becomes an observable inconsistency rather than a debt meter.

Possible expression:
- A room is listed as decommissioned while its lights remain on.
- A record refers to an elevator or floor arrangement that no longer matches the visible building.
- Different teams receive different versions of a manifest.

**Potential player value:** Records become imperfect navigational or interpretive material rather than lore exposition.

**Risks and constraints:**
- Keep records separate from authoritative route and access control.
- A stale record must never grant access or bypass a progression gate.
- Prevent stale room references after room streaming, replacement, or despawn.
- Avoid turning every mismatch into a solvable database puzzle.
- Bound record storage and define provenance, expiration, and sampling.

**Assessment:** Strong thematic fit. The central risk is allowing the record layer to become a second authoritative game state.

### 4.2 Witnessed Silence — acoustic and presence occlusion

**Proposal:** Some environmental cues may depend on whether, or by whom, an event was registered. Later cues may be absent, delayed, or attributed imperfectly.

Possible player experience:
- Players decide whether to verify a threshold or continue without checking.
- A cue may be registered by one player but not another.
- An event may leave an incomplete witness record.

**Risks and constraints:**
- Avoid requiring gaze or active observation as a universal event trigger.
- Do not allow AFK or alternate accounts to control witness counts.
- Prune all per-player witness state on disconnect and session cleanup.
- Keep audio/presentation differences bounded and accessible.
- Do not create high-frequency per-player replication overhead.

**Assessment:** Interesting but technically and behaviorally expensive. Prototype only after the basic observation and communication model is defined.

### 4.3 Contradiction Leases — scoped rule exceptions

**Proposal:** A BRAINCELL contradiction may temporarily apply to a specific eligible object or threshold, with a bounded duration or use count. Expiration causes the system to reconcile the exception with local context.

Possible expression:
- A door accepts one interaction from an otherwise invalid side.
- A mundane mechanism temporarily behaves under a limited exception.

**Risks and constraints:**
- Never lease exceptions to critical route ownership, server security, or progression gates.
- Server validates every lease and its expiry.
- Prevent lease chaining across streamed room boundaries.
- Define behavior for simultaneous requests, disconnects, and object destruction.
- Reconciliation must not produce physics or state corruption.

**Assessment:** A concrete way to make BRAINCELL feel like bounded mechanical interference. However, it risks replacing the existing broad capability with a tactical ability system. Treat as an optional model for evaluation, not a reinterpretation of BRAINCELL's baseline.

### 4.4 Residual Cartography — cross-expedition framing artifacts

**Proposal:** Building memory may preserve sparse, uncertain assumptions attached to room types or locations rather than complete maps.

Possible expression:
- A veteran remembers an elevator as unreliable because of a previous expedition.
- An old annotation suggests a wing was inaccessible.
- The current expedition does not necessarily confirm the inherited assumption.

**Risks and constraints:**
- Do not store full player-generated maps by default.
- Prevent griefed or coordinated expeditions from poisoning a global memory pool.
- Use bounded, sampled, decaying, and provenance-aware records.
- Avoid giving veterans reliable route solutions that make newcomers mechanically inferior.
- Define whether annotations are global, party-scoped, or merely local to a current expedition.

**Assessment:** Strong fit with selective building memory. The scope and trust model must be decided before implementation.

### 4.5 Convergence Seams — DREAD reunion topology

**Proposal:** A separated player may eventually reunite with their team through a structural junction, stairwell, service hall, or other route seam rather than an immediate hard teleport.

Possible player experience:
- The separated player and remaining team approach a shared structural point from different directions.
- Their route information or room interpretations may not match at reunion.

**Risks and constraints:**
- Server validates the reunion location and route ownership.
- Never allow seam selection to skip mandatory route boundaries or progression constraints.
- Handle disconnects, delayed arrivals, and teams that never reach the seam.
- Preserve a fallback recovery path to avoid softlocks.

**Compatibility note:** The current DREAD baseline says a player awakens several rooms ahead after a cinematic interruption. Convergence Seams would alter or extend the recovery topology. It must remain an alternative proposal until explicitly reviewed; it does not replace the existing baseline.

**Assessment:** Strong multiplayer potential, but it changes a central DREAD transition and requires careful route validation.

## 5. Cross-system failure modes

### 5.1 DREAD separation and inaccessible team state

A player may awaken in a region whose doors, route conditions, or interactions depend on teammates they cannot reach.

**Required invariant:** A separated player must retain a valid, recoverable path that does not require unavailable team state.

### 5.2 BRAINCELL preparation and farming

Teams may deliberately trigger low-risk contradictions to prepare a later advantage.

**Required invariant:** No repeatable low-risk action should generate a deterministic transferable buff or bypass critical progression. Avoid hidden debt meters as the only countermeasure.

### 5.3 Cross-team telemetry griefing

A team may intentionally generate noisy behavior to bias another team's interpretation.

**Required invariant:** Cross-team inputs must be bounded, filtered, rate-limited, and non-authoritative. One team must not be able to directly control another team's route, NPCs, or critical state.

### 5.4 Divergent NPC perception and collision

One player may see an inhabitant or obstruction that another player does not.

**Required invariant:** Shared collision and progression authority must remain consistent. Individualized NPC appearances should not create conflicting physical blockers unless the game explicitly supports and safely validates that behavior.

## 6. Roblox multiplayer engineering constraints

- Keep authoritative route ownership, critical interactions, and progression on the server.
- Prefer transmitting compact, scoped presentation parameters over replicating complete divergent geometry.
- Treat client-side perception as presentation, not authority.
- Bound per-player and per-team event histories with explicit lifecycle cleanup.
- Clean up connections, temporary instances, witness records, and room references on player disconnect, team changes, room unload, and expedition end.
- Account for StreamingEnabled and delayed instance availability.
- Define network ownership and collision behavior for shared physical objects and NPCs.
- Avoid high-frequency per-player RemoteEvent traffic for purely cosmetic cues.
- Test simultaneous interactions, latency, disconnects, rejoining, and team changes before claiming multiplayer correctness.

These are design constraints for future engineering, not evidence that any implementation has been tested.

## 7. Decisions still required

1. What is the expedition's purpose or exit condition, if any?
2. What player actions should remain meaningful during long uneventful stretches?
3. What is the maximum allowed cross-team influence: presentation only, or may it influence non-critical environmental selection?
4. Is DREAD separation always a fixed forward displacement, or may it eventually support a recoverable reunion topology?
5. Which physical interactions are authoritative and shared, and which may be individualized presentation?
6. How much provenance can players inspect without receiving a reliable truth detector?
7. What information, if any, should persist between expeditions, and who can contribute to it?
8. What is the intended relationship between shared BRAINCELL use and individual perceptual exposure?
9. Which inhabitants have functional roles, and which may remain purely environmental?
10. How should accessibility options interact with individualized audio, visual, and communication differences?

## 8. Suggested review order

This is a review sequence, not an implementation authorization:

1. Define the expedition's basic player loop and exit/continuation structure.
2. Define route, room, and player recovery invariants.
3. Specify observation, provenance, and communication at a minimal level.
4. Decide the boundary between authoritative world state and individualized presentation.
5. Evaluate the five candidate systems against those decisions.
6. Only then prototype the highest-value, lowest-risk interactions.

## Acceptance status

This investigation records a user-provided Gemini critique and candidate design directions. It does not approve a gameplay loop, adopt any of the five candidate systems, replace existing DREAD or BRAINCELL behavior, or authorize implementation. Each proposal requires explicit review and a corresponding decision record before promotion into the approved baseline.

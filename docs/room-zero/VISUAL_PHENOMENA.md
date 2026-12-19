# PROJECT: ROOM ZERO — Visual Phenomena

## Purpose

This document records visual phenomena proposed for ROOM ZERO. Entries may originate from observations of external software or rendering behavior, but an observed defect is not automatically part of the game's world or an approved implementation.

Keep the following distinct:

- **Observation:** what was actually seen, including its environment and visible characteristics.
- **Interpretation:** a possible technical explanation for the observation.
- **Design proposal:** the intended appearance or behavior if adapted into ROOM ZERO.
- **Implementation:** a later technical realization, which must be documented separately and verified.

Entries in this document are design proposals unless explicitly marked otherwise.

---

## VP-001 — Atlas Drift (working label)

**Status:** Proposed visual phenomenon  
**Implementation:** Not started  
**Origin:** User observation while loading Rustudio in a web browser  
**Scope:** Future ROOM ZERO visual development

### Observed appearance

The user reported a loading/rendering error with characteristics resembling atlas or UV corruption, or a missing/mismatched texture binding with magenta fallback tinting.

The visible fragments were described approximately as:

- Upper/lower bands: `eyouopeyouop...` and `eyouopeyouopeyc`, appearing as clipped or repeating text runs.
- Middle band: `yourplaces/ope, yourplac`, clipped across the view.
- Additional fragment: `gexYZ`.
- UI/glyph icons also appeared among the fragments.
- Magenta fallback-like tinting was present.
- The arrangement was view-dependent: the visible corruption changed with the viewing angle.

The text fragments are recorded as visual samples, not as confirmed readable messages. Their exact spelling, spacing, and placement remain approximate to the user's description.

### Technical interpretation — unverified

The appearance could be consistent with several different rendering failures, including:

- Incorrect atlas or UV-region sampling.
- Missing or mismatched texture bindings.
- Fallback material or texture behavior.
- View-dependent rendering or sampling differences.

No root cause has been established. The original Rustudio browser error has not been independently reproduced or diagnosed.

### ROOM ZERO design proposal

Adapt the visual language as an intentional, controlled phenomenon rather than depending on a real asset-loading failure.

Candidate characteristics:

1. **Band fragmentation:** clipped horizontal regions containing partial text and image fragments.
2. **Repetition and displacement:** fragments recur with imperfect alignment and changing offsets.
3. **Glyph contamination:** interface-like symbols appear mixed into ordinary surface imagery.
4. **Magenta fallback appearance:** magenta may appear as one component of the visual language, not necessarily as a uniform overlay.
5. **View dependence:** camera orientation or viewing position changes the sampled arrangement, visibility, clipping, or alignment.
6. **Non-semantic fragments:** fragments need not resolve into a coherent sentence or instruction.

The effect should remain a visual occurrence. It does not inherently imply that the building is communicating, that the text is meaningful, or that the phenomenon has an intentional agent.

### Constraints and open questions

- Preserve the distinction between the original software error and the fictional ROOM ZERO adaptation.
- Do not intentionally break asset references or rely on missing assets as the implementation mechanism.
- The authoritative game state and underlying assets should remain valid while the visual presentation is altered.
- Decide later whether the effect belongs to a surface/material, a screen-space layer, a camera-dependent sampling system, or a combination.
- Determine whether different viewers see different fragment arrangements.
- Define onset, duration, recovery, and repeat behavior only when the broader visual-phenomena design is developed.
- Avoid turning the fragments into a conventional puzzle or guaranteed message.

### Naming

**Atlas Drift** is a provisional working label only. It is not a finalized in-world term.


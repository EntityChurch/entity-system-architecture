# PROPOSAL — a published specification cites no commit, and the build notes in ten documents are removed

**Status:** **Folded 2026-12-20** in the commit that wrote it. DRAFT 1 — 2026-12-20: it removes claims and moves no requirement (§3).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Proposes:** removing the commit citations from ten documents under `specs/`, and the build-state clause each one
anchors (§2). No rule is added, removed or changed.
**Target:** `EXTENSION-NETWORK`, `EXTENSION-REGISTRY`, `EXTENSION-CONTINUATION`, `EXTENSION-ENCRYPTION`,
`EXTENSION-SIGNALING`, `EXTENSION-DISCOVERY`, `EXTENSION-SUBSCRIPTION`, `EXTENSION-SUBSTITUTE`,
`APP-CONVENTION-SEMANTIC-CONTENT-SITE`, `APP-CONVENTION-EMBED`. **No version moves** (§3).
**Rests on:** `SPECIFICATION-FORMAT` §9.1 (*editorial: nothing an implementation does could differ*) and §9.2 (the
removal of a claim is worked from a proposal).
**Configuration space:** none.

## §1 The defect

A published specification is read by someone outside this project. A short commit hash in it resolves to nothing for
that reader: the published history is a different history from the one the hash was taken in. Measured
2026-12-20 by the citation gate over the published surface: 33 commit citations in these ten documents, every one
unreachable from the published history.

Each one also anchors a build-state claim: *"observed at"*, *"measured at"*, *"source-read at"*, *"the reference
is"*. A claim of that kind is true when written and stale afterwards, and inside a specification it is read as part of
the rule. **The fix is removal, never a fresher pin.** A citation re-pointed to a newer commit is the same defect with
a later date.

## §2 The sites

Disposition: **remove**, the clause is a build note and carries no rule; **reword**, the clause carries a reason the
reader needs, so the reason stays and the commit, the implementation's name and its source paths come out.

| document | where | cites | disposition |
|---|---|---|---|
| NETWORK | §5.4a, *What it cost*, last sentence | 1 | remove the *Observed* parenthetical |
| NETWORK | §6.5.3.1, the *Corrected 2026-08-10* callout | 3 | reword: *implementations split on it*, the readings without names |
| NETWORK | History, Amendment 12 in part | 1 | reword *found that* without the name; remove the *Observed* parenthetical |
| NETWORK | History, Amendment 12 in part, second | 1 | reword: *the reference conformance oracle* FAILed such a peer; all three implementations had converged; remove the closing *Confirmed by* parenthetical |
| NETWORK | History, Amendment 12 in part, third | 4 | remove the citation after `§3.13`; reword the *Adopted from convergence* parenthetical without names or oracle state |
| NETWORK | History, Amendment 7 | 1 | reword: *an implementation's review* |
| REGISTRY | §6a.9, the layer-1 ruling | 1 | reword the italic note without the name or citation |
| REGISTRY | §6a.9.2, the opening note | 3 | reword: two exposed only the registration operations, one invented the pair adopted here |
| REGISTRY | §6a.9.2, *Resolution order is store-first* | 1 | reword without the name or citation |
| CONTINUATION | §3.5a, the stale-slot drop body | 3 | remove the *source-verified converged* parenthetical |
| ENCRYPTION | §6.1, `kdf_params` | 1 | reword: the reason it is a named type, without who confirmed it |
| ENCRYPTION | §7.3, *Why this one mattered most*, last sentence | 1 | reword: an implementation already bound the full hash; the spec trailed it |
| ENCRYPTION | §8.2, `wrapped_keys` | 1 | remove *Go is the reference* |
| SIGNALING | §6.3, *Corrected 2026-08-10* | 1 | remove the citation after the observed message |
| SIGNALING | §11.5.1, the G4 note | 1 | remove the parenthetical: it corrects our own earlier document, which a reader cannot see |
| DISCOVERY | §3.3, unknown `profile_ref` | 1 | remove the *Sentinel in go* parenthetical |
| SUBSCRIPTION | §2.2, the notification re-home banner | 1 | remove the *Correcting the record* paragraph, our sequencing log |
| SUBSTITUTE | §6, *the vector MUST read the `code`* | 1 | reword: the reason the code must be read, without the dated observation |
| SEMANTIC-CONTENT-SITE | §4.2, the index-of-indexes reference | 1 | remove the implementation's file and citation |
| SEMANTIC-CONTENT-SITE | §12 Provenance | 3 | remove the citations; EMBED is cited by version |
| EMBED | §11 Provenance | 2 | remove the citations |

**Not changed:**

- `EXTENSION-REVISION`'s `3fa9c0d2…` is an example digest prefix, not a commit.
- `EXTENSION-ENCRYPTION`'s hex in its CBOR diagnostic is bytes.
- `DOMAIN-LOCAL-FILES` (6) is superseded by `EXTENSION-HOST-FILESYSTEM` and frozen. Its successor carries none.
- **The rest of each history entry.** Several carry other rationale that belongs in a proposal (`L5`). That move is
  larger than this one and is not made here; this removes what cannot be resolved and what goes stale.

## §3 Why no version moves

Every edit removes a build note or rewords a clause that states no requirement. No MUST, SHOULD, field, code or
pseudocode line changes. Under §9.1, nothing an implementation does could differ, so the arm is editorial and no
version moves. It is still worked from this proposal because §9.2 names *the removal of a claim*.

## §4 Review — the seven questions

1. **Spec delta.** §2's sites, no rule.
2. **Wire.** None.
3. **Conformance.** None.
4. **Who builds.** Nobody.
5. **What breaks if it is wrong.** A reworded clause that dropped a reason. Each rewording keeps the reason and drops
   only who and where.
6. **Implementations.** Nothing to tell them: no obligation moves.
7. **Search.** Found by the citation gate over `CANONICAL-DOCS.toml`'s published surface; the `guides/` hits are
   not under `specs/` and are not in this proposal.

**Realization.** Rests on `SPECIFICATION-FORMAT` §9.1–§9.2 only. **No operation, field or code.**

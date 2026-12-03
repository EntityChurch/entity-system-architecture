# PROPOSAL — four corrections folded without a proposal: a scope that denied its own schema, a build-state claim, lifecycle stamps, and a tier

**Proposes:** nothing new. **This is a reference proposal, written after the fold**, for four
corrections that landed in the specification corpus on 2026-11-21 under the implementation-finding
trailer, before `SPECIFICATION-FORMAT` 1.6 §9.2 retired that route. It records for each one where
it came from, what was checked, who reviewed it, and what it changed. A change with no proposal has
no record of having been analysed. This document is that record.

**Status:** **IMPLEMENTED — reference proposal, written after the fold, 2026-11-21.** All four
changes are already in the documents named below.
**Depends:** `EXTENSION-SIGNALING.md` §1.1, §6.5 · `SYSTEM-DATA-EXCHANGE.md` §4 · `EXTENSION-NETWORK.md` §6.5 · `SYSTEM-ARCHITECTURE.md` §13.1 · `EXTENSION-SUBSTITUTE.md` header · `STYLE-NAMING-CONVENTIONS.md` · `SPECIFICATION-FORMAT.md` §9.1, §9.2
**Kind**: proposal · **Authority**: non-binding; records the rationale for text that is already binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: anyone asking why these sections read as they do.

---

## §0 Summary

| # | Document | Change | Version | Reviewed by |
|---|---|---|---|---|
| 1 | `EXTENSION-SIGNALING` §1.1 | the out-of-scope list no longer calls the browser leg's SDP/ICE schema "a separate spec"; §6.5 of the same document defines it | **1.3 → 1.4** (Correction) | the reporting reader · one authoring session |
| 2 | `SYSTEM-DATA-EXCHANGE` §4 | a claim that five further layers "are specified but not yet folded", naming no document, is replaced by the true statement: no normative text specifies them | none (editorial; §4 carried no obligation) | the reporting reader · one authoring session |
| 3 | `EXTENSION-SIGNALING`, `EXTENSION-NETWORK`, `STYLE-NAMING-CONVENTIONS` | eleven lifecycle stamps (fold dates, proposal-state banners) removed from normative text; the tags they carried stay | none (editorial) | one authoring session, from a gate's findings |
| 4 | `SYSTEM-ARCHITECTURE` §13.1, `EXTENSION-SUBSTITUTE` header | `SUBSTITUTE` moves from Tier 1 to Tier 2b; a release priority is not a tier | none on `SUBSTITUTE`; `SYSTEM-ARCHITECTURE` carries the edit | the reporting reader · one authoring session |

⚠ **What this record cannot add after the fact:** **no second party reviewed any of the four
before it landed.** Each was checked against the live text by the session that made it, and the
two seats that consume these sections were told afterwards. That is the gap a proposal written
first would have closed. It is stated here, not repaired.

---

## §1 `EXTENSION-SIGNALING` §1.1: a scope that denied a schema the document defines

**Where it came from.** An outside reader of the corpus reported that §1.1's out-of-scope list
called the browser leg's SDP/ICE schema "a separate spec", while §6.5 of the same document defines
it as `webrtc-sdp-ice/1` and §7.3's mode table records it as landed.

**What was checked.** All three sections were read at the current text, and the contradiction was
confirmed.

**What changed.** The out-of-scope bullet now names only what is genuinely external: the SDP
format, the ICE handshake and consent-freshness RFCs, and the browser's own ICE stack, all of which
§6.5 already declines to re-derive. §1.1's includes list names §6.5.

**Why it bumps.** An implementation omitting §6.5 could cite the old §1.1 as authority and cannot
cite the new one. A reader's obligations could differ, which is §9.1's Correction arm.

## §2 `SYSTEM-DATA-EXCHANGE` §4: a build-state claim, removed rather than refreshed

**Where it came from.** The same reader asked for §4 to cite the proposal that holds the five
further layers it said were "specified but not yet folded".

**Answered differently from how it was asked.** A specification does not cite a proposal as
authority, and a build-state claim inside a specification is re-read as a rule and outlives its
truth. **So the fix is removal, not a fresher pointer.** §4 now says what is verifiable: no
normative text specifies those layers, and an implementation needing one today has nothing to
implement.

**What was checked before asserting the absence.** The proposal holding the layers was still in
`active/`. No document under `specs/` or `guides/` holds them.

## §3 Eleven lifecycle stamps

**Where it came from.** A corpus gate that flags lifecycle state inside normative text was widened
the same day to read every specification and guide. The commit that removed them counts eleven
sites.

**What changed.** Fold dates and proposal-state banners were removed from `EXTENSION-SIGNALING`
§6.3 and §6.5, from `EXTENSION-NETWORK` §6.5.2d and three amendment banners, and from one site each
in `STYLE-NAMING-CONVENTIONS` and a deployment guide. Every normative tag stays. **The date a
requirement entered a document is not a property of the requirement.**

## §4 `SUBSTITUTE` is Tier 2b, and a release priority is not a tier

**Where it came from.** The same reader asked which vocabulary owns "Tier N": a specification's
own header, or `SYSTEM-ARCHITECTURE` §13.1's classification.

**The ruling.** A version is a claim about one document's content, so the document owns it. A tier
says where a document sits among the others, which no single document can determine, so §13.1 owns
it, and a header stating a tier is a restatement that cites §13.1. `SUBSTITUTE`'s header read
"Operational — Tier 1 (CDN release v1 critical path)", naming a build priority in the
classification's vocabulary. Build order belongs to the extension roadmap.

**Applying §13.1's own criterion.** Tier 1 is what a peer needs to run; Tier 2 is what a production
multi-peer deployment needs. A peer runs without `SUBSTITUTE`, and it fetches from remote sources
over HTTP, so it is network (2b), not management (2c). §13.1's own row had already reasoned this
and not acted on it.

**Enumerated by subject.** Six sites were found and changed: the Tier 1 table, its member count
(twelve → eleven), the 2b table, the dependency graph's note, `SUBSTITUTE`'s header and the roadmap
cell.

⚠ **This is the one change of the four that is proposal-shaped on its merits.** A tier is a claim
about the corpus's structure, not a correction to one document. The governing design is
`PROPOSAL-MATURITY-MODEL-AND-ROADMAP-COMMUNICATION`. **A further tier change goes through an
amendment to it.**

---

## §5 Why there was no proposal at the time

The corpus's authoring standard then allowed an implementation finding to be fixed in place under a
commit trailer, without a proposal. All four were filed that way. **That route is retired**
(`SPECIFICATION-FORMAT` 1.6 §9.2): every change under `specs/` is now worked from an active or
implemented proposal, and wording-only hygiene is the one checked exception. Under the current rule
§1 and §4 would each need a proposal or an amendment first. §2 and §3 moved no version and no
requirement, so today they would qualify as declared hygiene.

## Amendment log

- **2026-11-21.** Written after the fold, as the record the four changes lacked.

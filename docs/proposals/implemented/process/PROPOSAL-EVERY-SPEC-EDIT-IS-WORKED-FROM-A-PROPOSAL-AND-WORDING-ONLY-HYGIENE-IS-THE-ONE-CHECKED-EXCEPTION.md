# PROPOSAL — every spec edit is worked from a proposal, and wording-only hygiene is the one checked exception

**Proposes:** `SPECIFICATION-FORMAT` §9.2 is rewritten to make one rule. **Every change to a document
under `specs/` is worked from a proposal that is active or implemented, of any size and any version
arm.** The only exception is a declared wording-only edit, and the claim is checked. The
implementation-finding commit trailer is retired.

**Status:** **IMPLEMENTED 2026-11-21** — folded into `SPECIFICATION-FORMAT.md` **1.6** §9.2 · revision 1. Enforced by the provenance gate at error.
**Depends:** `SPECIFICATION-FORMAT.md` §9.1, §9.2 · `PROPOSAL-THE-NO-REV-BUMP-CARVE-OUT-EXEMPTS-A-PROPOSAL-NEVER-A-VERSION-AND-THE-BUMP-LADDER-HAS-NO-ARM-FOR-THE-CHANGE-WE-MAKE-MOST` (§9.2's current text) · the provenance gate, `spec-tool/provenance.py`
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: specification authors in both corpora, and anyone reviewing a change to one.

---

## §0 Summary

| | |
|---|---|
| **The rule** | **A change to a specification is worked from a proposal.** A new specification starts as a DRAFT proposal. A change to an existing one is an amending proposal. A version move of any size, Major or Minor, Additive or Correction, names the proposal that authorized it |
| **The proposal must be able to authorize** | It sits in `active/` or `implemented/`. A **banked, declined or superseded** proposal records a decision *not* to proceed, so it cannot be what a fold rests on |
| **The one exception** | `Spec-Change: hygiene`: typography, reflow, a broken link, a citation re-pointed to an authority whose rule is unchanged. **It is a claim, and it is checked**: a hygiene commit that moves a version or adds or removes a requirement fails; one that rewrites a line carrying MUST, SHOULD or MAY is reported for a reviewer |
| **Retired** | The implementation-finding trailer. It let a requirement move on the strength of a finding report |
| **Why** | A proposal is where the analysis lives: where the change came from, what it rests on, who reviewed it and in how many passes. **A change with no proposal has no record of having been analysed**, and its rationale ends up in the specification text, where it is re-read as a rule |
| **Cost** | §9.2 rewritten, one Document History line, one paragraph in each corpus's contributor guidance. **No requirement in any specification changes, and no implementation behaviour changes** |

---

## §1 What the current text allows, and what it cost

§9.2 today says two things. A version moves whenever obligations move, and a process trailer cannot
exempt that. And a trailer exempts a **commit** from the proposal obligation. The second half is the
gap.

**Measured over one corpus's history, 2026-08-01 to 2026-11-21, 478 commits:**

| | commits | file-level findings |
|---|---|---|
| a `**Version**` header moved and no proposal was named | 56 | 119 |
| a requirement was added or removed and no proposal was named | | 81 |
| the text changed otherwise (a tier moved, a claim was removed, a spec was added) and no proposal was named | | 156 |
| **any of the above** | **79** | |

Of the 119 version moves, 95 carried no trailer at all. 24 claimed an exemption under one of the two
trailers.

**The failure this produced is concrete.** A required field in a transport profile was renamed at a
Major version bump under the implementation-finding trailer, with no proposal named. The ruling the
change claimed to fold said the opposite: delete the field, do not rename it. That ruling sat in a
**banked** proposal, which nobody opened, because no step in the process required naming one. The
change passed every gate and reached two implementers before it was reverted.

**Three things made it possible, and each is closed below:**

1. **A trailer could stand in for a proposal** when a requirement moved (§2).
2. **Any proposal on disk satisfied the check**, including a banked one (§3).
3. **An edit that moved neither a version nor a requirement count was invisible to the gate.** A
   document's maturity tier was reclassified that way the same day (§4).

---

## §2 The rule, and the one exception

> **Every change to a document under `specs/` names a proposal in `active/` or `implemented/`.**

This applies to every document under `specs/`, normative and architectural alike. An architectural
document's claims are still claims about the system, and its version moves under §9.1's ladder like
any other.

**The exception is wording-only hygiene, declared in a commit trailer:**

```
Spec-Change: hygiene
```

It covers what §9.1 already calls *editorial*: typography, reflow, a moved narrative section, a
broken link, a citation re-pointed to an authority whose rule is unchanged. **Nothing an
implementation does could differ, so no version moves.**

**The claim is checked, never trusted:**

- A hygiene commit that **moves a version** fails. A version move says obligations moved, and that
  contradicts "wording only".
- A hygiene commit that **adds or removes a requirement** fails.
- A hygiene commit that **rewrites a line carrying MUST, SHOULD or MAY** without changing the count
  is reported for a reviewer. It may be wording, or one rule swapped for another, and only a reader
  can tell which.

---

## §3 The implementation-finding trailer is retired

The trailer existed so that a defect found by an implementation could be fixed in place without
waiting for a proposal. **The speed was real, and so was the cost.** The finding report says where a
defect was found. It does not record what the remedy was weighed against, which other documents
state the same rule, or whether a ruling already exists. **That analysis is what a proposal is
for.**

**A finding still reaches the corpus exactly as before.** It arrives in a routing packet, is
triaged, and is fixed. What changes is where the fix is recorded: an amendment to the proposal that
governs the section, or a new short proposal if none does. **A routing packet is where a finding
arrives, never what authorizes a fold.**

A Correction (§9.1) still bumps Minor. Only the record changes.

---

## §4 The proposal must be one that can authorize the change

| State | Can it authorize a spec edit? |
|---|---|
| `active/` | **Yes.** It is the design being worked |
| `implemented/` | **Yes.** A later fold or correction under a landed design |
| `banked/` | **No.** Deliberately set aside; its rulings are not live |
| `declined/` | **No.** Rejected |
| `superseded/` | **No.** Replaced; cite the replacement |

**A change can still *cite* a banked proposal**, for example to explain why text is being restored.
It cannot *rest* on one.

---

## §5 The edits

**`SPECIFICATION-FORMAT.md` §9.2**, retitled *Every change is worked from a proposal* and replaced
with:

> **Every change to a document under `specs/` is worked from a proposal in `active/` or
> `implemented/`.** A new document starts as a DRAFT proposal; a change to an existing one is an
> amending proposal. **This holds for every arm of §9.1**: Major, Minor Additive and Minor
> Correction. It also holds for a change that moves no requirement, such as a reclassification or
> the removal of a claim. A banked, declined or superseded proposal cannot authorize a change.
>
> **The one exception is wording-only hygiene**, declared as `Spec-Change: hygiene` in the commit.
> It covers §9.1's *editorial* class and nothing else: **it moves no version and adds or removes no
> requirement**, and a hygiene commit that does either is non-conformant to this standard. The
> claim is checked, not trusted.
>
> **The cause of a change never decides whether it needs a proposal, and never decides whether the
> version moves.** A defect found by an implementation is a Correction under §9.1, worked from an
> amendment to the proposal that governs the section.
>
> ⚠ The version answers one question: *the obligations in this document moved*. Which ones moved
> belongs in `## Document History` and in the proposal it cites.

**`SPECIFICATION-FORMAT.md` `## Document History`**, a v1.6 line naming §9.2's change.

**Each corpus's contributor guidance** stops describing a trailer that exempts a commit from the
proposal obligation, and names `Spec-Change: hygiene` as the only trailer.

---

## §6 What this does not change

- **§9.1's ladder.** The arms and the consumer's test are untouched.
- **The conformance bar.** A proposal is still demonstrated against the conformance corpus before it
  is ratified where the corpus requires it.
- **How fast a finding is answered.** An amendment to an active proposal can be a few lines.

---

## §7 Enforcement

The provenance gate (`spec-tool/provenance.py`) implements §2 to §4 at error severity. It checks:
a version move, a change in requirement count, or any other text change in a `specs/` document;
whether the commit names a proposal in an authorizing state; and whether a hygiene claim is true.
It is validated by self-tests in both directions, and over the measured window it reproduces §1's
counts.

---

## Amendment log

- **revision 1, 2026-11-21.** First draft.
- **2026-11-21.** Folded into `SPECIFICATION-FORMAT.md` 1.6 §9.2, with §5's text verbatim.

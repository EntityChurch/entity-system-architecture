# PROPOSAL — a tree path is data from whoever wrote it, and a peer takes as its own only a root it computed or a head it signed

**Status:** DRAFT 1 — 2026-11-24. For build. It folds when two implementations have built it, and a check drives
each of its rows with a mutation that turns it red.
**Tier:** extension.
**Proposes:** one paragraph in `specs/extensions/EXTENSION-TREE.md` §3 (before §3.3a), and one sentence each in §3.3a
(the published root) and §3.4.1 (root tracking location).
**Configuration space:** adds none.
**Rests on:** core §7.3 (*a peer's identity key signs only the content hash of an ECF entity it has decoded and decided
to sign*) · core §5.2 (a write is authorized by the writer's grant, and only by it) · TREE §3.3a (the head pointer at
`system/peer/published-root`) · TREE §3.4.1 (the tracked root at `system/tree/root/{P}`). **It adds no mechanism and no
refusal.** It says which of a peer's acts a tree binding may feed.

## 1. The problem

TREE keeps two values a peer treats as its own state at ordinary tree paths:
- the **tracked root** at `system/tree/root/{P}` (§3.4.1), which an engine updates incrementally and which a publisher
  signs;
- the **published head** at `system/peer/published-root` (§3.3a), which carries `seq` and `predecessor` and which
  closure serving and the manifest route read as *"this peer's current publication"*.

Both are tree paths. A principal holding `put` over one can bind there whatever it likes, because a grant means what
it says. **Three implementations then treated the bound value as the peer's own:**

| consumer | what it took from the binding |
|---|---|
| the publisher | signed the tracked root bound there, as its own publication |
| the root tracker | built every incremental root on the bound one, and never repaired it |
| the next head | took `seq` and `predecessor` from the bound head |
| closure serving | served the closure of any head bound there, signed or not |
| the manifest route | answered with any entity bound there, unchecked |
| a startup seed | resumed from the bound head after a restart, checking only its type |

Each is a peer's signature, or a peer's service, issued over a value someone else chose. Under core §7.3 a key signs
only what its holder decided to sign, and a hash read back from a path another writer may have bound is not a
decision.

## 2. The change

**Who may write these paths is unchanged.** It is whoever the grant says, as for every path. A rule refusing a path's
own grant holder would be an exception to the authority model, it would protect no consumer that reads the path for
any other reason, and the next value a peer keeps in its tree would need its own exception.

**What changes is what the peer does with what it reads there.** One paragraph, in TREE §3:

> **A binding is data from whoever wrote it `[MUST]`.** A peer that keeps its own state at a tree path (the
> tracked root of §3.4.1, the published head of §3.3a) takes a value read there as its own only if it computed that
> value or signed it. It signs, serves under closure, answers the manifest route with, chains its next head from,
> versions, or builds an incremental root on **only a root it computed or a head it signed**. A binding it cannot
> account for is repaired (recomputed from the live tree) or ignored, never adopted. Any reader may still read the
> path as data, with the authority any binding carries: that of its writer.

§3.3a and §3.4.1 each gain a sentence pointing to it. **Version:** EXTENSION-TREE takes the next minor at the fold (4.15 today; the binding-admission fold also targets 4.16, so whichever folds second takes 4.17).

**Classes of site an implementation sweeps.** The rule reaches every reader of either path, not only the publisher:
- every site that **signs** a root or a head;
- every site that **serves** under the published root: closure serving, the manifest route, snapshot fast paths;
- every site that **chains** from the current head: `seq`, `predecessor`;
- every site that **builds on** a tracked root: incremental tracking, auto-versioning;
- every site that **resumes** from either after a restart.

A peer that keeps other state of its own at a tree path checks its readers the same way. This proposal states the
rule only for the two values TREE defines.

## 3. Rows a check set must drive

| row | expects |
|---|---|
| a principal holding `put` at `system/tree/root/{P}` binds a root the tracker did not compute | the peer never signs it, never builds on it, and the next tracked root is computed from the live tree |
| two spellings of one prefix | share one storage path and one root; disabling one does not remove the other's root |
| a principal holding `put` at `system/peer/published-root` binds an unsigned or foreign head | it opens no closure, answers no manifest request, and is not chained from |
| a restart with a foreign head bound | the peer resumes from a head it signed, or rebuilds |
| control | the peer's own head and root are served, signed and chained from as before |

Each refusal row requires its control, and each turns red when the guard is removed.

## 4. Review — the seven questions

1. **Rules added and removed.** +1 MUST (the paragraph). No refusal code, and no write rule.
2. **Remove-one.** Without it, `put` at either path is a signing oracle over the peer's publication key and a way to
   choose what the peer serves as its own.
3. **Derivation.** Core §7.3, applied to the two values TREE keeps in the tree.
4. **Defect first.** Found at three implementations, at six consumers (§1).
5. **The ledger.** One MUST.
6. **Reduction verdict.** An instance of core §7.3. The paragraph names its sites so that an implementation sweeps
   readers and not only the publisher.
7. **Band and regime.** Band A: the authority model decides what a peer's signature may cover.

# PROPOSAL — a merge writes an invariant pointer only through the predicate, and two signatures there are not a conflict

**Proposes:** `EXTENSION-TREE`, `EXTENSION-REVISION` and `EXTENSION-NETWORK` revisions, and wording in
`APP-CONVENTION-FEED`, `EXTENSION-CONTINUATION` and `SDK-IDENTITY-INFRASTRUCTURE`, that follow two core rules in the
stabilization fold: a binding at an invariant pointer is made only through `signature_verifies_at_pointer`, whatever
layer writes it, and a signature is located by its signer and target, never by its own `content_hash`.
**Status:** **DECLINED 2026-10-23** `[operator]`, the same day it was filed. Its premise was wrong twice. (1) It called merge's index write a security defect, but merge checks the caller's `put` capability on every target path before it writes (§5.4's pre-check, which this draft quoted around), so a merge writes only where the peer granted it. (2) It extended a core rule, *the predicate binds every writer*, that core `PROPOSAL-POST-0.8.3.30-C-A-SIGNATURE-MEANS-WHAT-ITS-MATH-SAYS-AND-THE-INVARIANT-POINTER-IS-WHERE-YOU-LOOK` withdraws: what sits at an invariant pointer is governed like any other path. The extension items that survive are in `PROPOSAL-A-READER-THAT-DOES-NOT-FIND-A-SIGNATURE-ASKS-FOR-IT-AND-THE-VERIFIER-IS-THE-SIGNER-S-KEY-TYPE`. Was: DRAFT 1, 2026-10-23. Not built. Only the `EXTENSION-TREE` §5.4 finding has been read at source by the
author. The others come from one corpus sweep and are re-read before the revision text is written.
**Depends:** core `PROPOSAL-POST-0.8.3.30-A-A-SIGNATURE-SLOT-HOLDS-ONE-ENTITY-AND-WHAT-THE-SIGNATURE-DOES-NOT-COVER-IS-FIXED-BY-THE-SLOT`
DRAFT 3, §3b items 4 and 5, and `PROPOSAL-POST-0.8.3.30-B-ONE-FLOOR-PEER-REACHES-EVERY-OTHER-AND-THE-CORE-STABILIZES-ON-IT`
DRAFT 2, §3a item 2. The core rules land first; these follow.
**Configuration space:** no change. No choice is added or removed.
**Research:** none. The design is the core proposal's.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of tree merge and diff, revision merge and checkout, and anyone who stores signatures.

---

## §0 The verdict first

`system/signature` is the one entity whose own bytes no signature covers. The core now fixes every free field from the
invariant pointer, and accepts that the **keyholder** can make several valid signatures over one target. Two
consequences for the extensions:

1. **A layer that writes the location index directly has to apply the predicate.** `EXTENSION-TREE` §5.4 merge
   *"operates on the location index … below the protocol get/put level"* and calls `target_tree.index.put(target_path,
   hash)` in its empty-path branch and its `source-wins` branch, with no check at an invariant pointer. A snapshot or a
   `source_envelope` can therefore bind at `/{p}/system/signature/{hex(t)}` an entity that core §3.5 refuses, such as
   F173's relabel. **This is a security defect**, not only noise.
2. **A different hash at an invariant pointer is not a disagreement.** Merge, diff and three-way merge treat any
   differing hash as a conflict or a change. At an invariant pointer, two entities that both pass the predicate say
   the same thing: P signed T.

## §1 Ruled

1. **`EXTENSION-TREE` §5.4 `[MUST]`:** where `target_path` is an invariant pointer, the binding is made only when
   `signature_verifies_at_pointer` holds for the incoming entity there. The entity is resolved from the snapshot, which
   is the one place merge leaves the location index. A failing binding is not made, is counted in `skipped`, and is
   not a conflict. Where both the existing and the incoming entity pass, the binding is `skipped` and is not a
   conflict, under every strategy. Where the existing entity fails and the incoming one passes, it is replaced, as the
   core's reclaim does.
2. **`EXTENSION-TREE` §4 diff and §3 root comparison:** a note that a difference at an invariant pointer between two
   entities that both pass is not a disagreement. Diff still reports it, because the bytes differ. A consumer that acts
   on a diff (§5.4's *"fully synchronize"* recipe) applies §1 item 1.
3. **`EXTENSION-REVISION`** merge (§4.4.4, §5.2) and the version-transcription operations that apply bindings: the
   same rule as item 1, in their own pseudocode. `keep-both` never places a second signature off its pointer.
   Whether `system/signature/*` joins §6.1's required excludes, as `EXTENSION-HISTORY` §6.3 already has it, is decided
   while writing the revision, from what versioning an invariant pointer would be for.
4. **`EXTENSION-NETWORK` §6.5.1a:** `system/peer/transport/{peer_id}/{profile-id}` → `{peer_id_hex}`, the hex of the
   identity entity's content hash (core §3.5). All three reference builds write that form. Wording.
5. **Wording, to be re-read before it is written:**
   - `APP-CONVENTION-FEED` §1.1.1: *"the signature entities dedup"* holds only for reused bytes. It becomes one signature
     per (author, entry).
   - `EXTENSION-CONTINUATION` §4.3's `persist_if_not_durable`: durability is whether the pointer holds an entity that
     passes, not whether this hash is present. The same section's overview says capabilities reference signatures,
     and no capability field does.
   - `SDK-IDENTITY-INFRASTRUCTURE` §8.3's `AddRecoverySignature`: *idempotent* is keyed on the constituent, not on
     signature bytes.

## §2 What a check set must drive

- Merge of a snapshot that holds a relabeled signature (F173's S2) at P's pointer, into an empty target → nothing is
  bound there. **Control:** the same snapshot holding S1 → S1 is bound.
- Merge under `source-wins` where the target holds S1 and the source holds S2 → S1 stays, and no conflict is reported.
- Merge where both hold an entity that passes → `skipped`, with no conflict.

## Amendment log

- **DRAFT 1, 2026-10-23.** From the extension sweep owed by the core proposal's §6a. `EXTENSION-TREE` §5.4 was read at
  source. The rest are from the sweep, to be re-read.

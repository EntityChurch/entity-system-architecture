# PROPOSAL — each file is decided by its own writes, a sync merge decides nothing, and a conflict travels in the version

**Status:** ⭐ **Amendment 14 FOLDED 2026-12-20 as `EXTENSION-REVISION` 4.2 (§23; 23.9)**, with 23.7 as 23.8 widens it (a handler's answer is one of three; anything but a well-formed none or a held resolution ends the cascade): at a shallow boundary a walk knows two things of the history below it, and answers only where they settle the state; the boundary a 409 names; a row for a peer's own configuration order. B-610 closes. · ⭐ **Amendment 13 FOLDED 2026-12-19 as `EXTENSION-REVISION` 4.1 (§22): a merge with nothing coming in writes nothing; an open `.merge-rule` gives no rule to any reader.** · ⭐ **FOLDED 2026-12-19 as `EXTENSION-REVISION` 4.0**, with `GUIDE-REVISION` 2.0, `GUIDE-REVISION-AUTO-VERSION` 2.0 and FILES Amendment 20, from DRAFT 13 and all twelve amendments. Deferred by the owner: moves and declared units (§14.5; backlog B-582, B-583). Open after the fold: indirect conflicts (§7 item 2, B-604), `.conflicts/` on a disk (§7 item 3, B-605), a conflict at `.merge-rule` itself (B-607). · **DRAFT 13 — 2026-12-19 (Amendment 12, §21): a commit keeps the live tree in step with the version it answers, whether or not it moved the head; the fold condition is met.** · **DRAFT 12 — 2026-12-19 (Amendment 11, §20): an edited copy stands in the live tree, and a version holds none beside an open unit; auto-version binds nothing under `.conflicts/`; §19 and a peer's own resolution are met at two kernels.** · **DRAFT 11 — 2026-12-18 (Amendment 10, §19): a pick is judged by what the head binds, never drops a person's write, ends what it closes, names only what its caller reads, and mints nothing where nothing changes.** · **DRAFT 10 — 2026-12-18 (Amendment 9, §18): `resolve` reads the record and ends displays only, so an edited copy stands; a merge a person asks for with nothing coming in decides nothing; a pick is a person's write, decided by its caller or not made.** · 2026-12-18 (§17, no rule changed): §5 is met at a second kernel; §16.1's word is not yet the second kernel's, and the wire score of its per-file build is unblocked. · **DRAFT 9 — 2026-12-17 (Amendment 8, §16): a merge that leaves a conflict open says so; §15.1 needs no history below the frontier; a merge a person asks for is stated as the second kernel built it; the second kernel's harness is received.** · DRAFT 8 — 2026-12-17 (Amendment 7, §15): a path is decided by the cover members that hold its whole frontier; under `.conflicts/` a marker is no record and is carried; a member-only write holds what its version shows at `p`. (§15.4 withdrawn the same day: the history already keeps every save.)** · DRAFT 7 — 2026-12-17 (Amendment 6, §14): the red run is the harness's, and the many-peer condition is met; `declared_by` is the node that declares; a version's place is `EXTENSION-REVISION` 3.21 §3.4's definition; moves and declared units stay out; a second kernel, with its own many-peer harness, is the condition left.** · DRAFT 6 — 2026-12-17 (Amendment 5, §13): a receiver computes in order, and a read it cannot make is no answer; in a version the accept is the marker; §12.4's rule lands first for cross-links (FOLLOWING §26); the many-peer condition waits on one red run.** · DRAFT 5 — 2026-12-16 (Amendment 4, §12): the cost is carried; a sync merge leaves a path its inputs agree on; a writing version's records are its base state's; a derived version's place in history is its cover, at fetch, `since` and the relationship.** · DRAFT 4 — 2026-12-16 (Amendment 3, §11): the merge `EXTENSION-REVISION` carries, at its fold condition; nothing displayed is a write; a display that ended is unbound; two histories with no common write go in by §3. · DRAFT 3 — 2026-12-16 (Amendment 2, §10): a configuration never answers a resolution; a delete is the marker; the record is computed; a handler is handed two entities in content order. · DRAFT 2 — 2026-12-16 (Amendment 1, §9): a sync merge reads only what every holder of the writes holds; a derived version is marked and checked; a peer's own handler writes. §2.4 is replaced. · DRAFT 1 — 2026-12-16 (§1 corrected the same day: rationale only, no rule changed). **For review and an in-process spike, before any kernel builds it.** Opened at the
owner's direction (backlog B-580). It replaces how a merge decides a shared prefix's state. It does not change the
version entry, the trie, `fetch`, the remote pointer or the rule record.

**Proposes:** one change to `EXTENSION-REVISION`, in four parts:
- **(P-1)** A shared prefix's state at each path is a function of the **writes** to that path in its history: the ones
  no later write to that path descends from (its **frontier**). One is bound. Several is an **open conflict**.
- **(P-2)** Going in under following is a **sync merge**. It decides nothing, and two peers holding the same writes
  mint the same version. FOLLOWING Am. 10's same-root cross-link is the one-root case of it.
- **(P-3)** An open conflict is **recorded inside the version**, so every peer holding the version sees it, and a
  person resolves it by writing.
- **(P-4)** A merge a person asks for with a strategy (`source-wins`, a patch series, two unrelated histories) is the
  sync merge **plus that person's decisions**, each recorded as a write.

**Target:** `EXTENSION-REVISION` §2.2, §2.3, §2.4, §3.3 (for `merge`), §3.4, §4.4.4, §4.4.5, §4.4.6–§4.4.9, §4.4.15, §4.4.16, §5, §6.3, §7.2, §11.2 · `GUIDE-REVISION`,
`GUIDE-REVISION-AUTO-VERSION` · read by `APP-CONVENTION-FILES` F-13, `APP-CONVENTION-REPOS` §2.2, §6.2, and
`EXTENSION-HOST-FILESYSTEM` §5.4 (a conflict on disk).
**Depends:** `PROPOSAL-FOLLOWING-IS-FETCH-GOING-IN-IS-MERGE-AND-TWO-PEERS-MERGING-ONE-PAIR-OF-HEADS-MAKE-ONE-VERSION` R-1
(following is `fetch`, going in is `merge`), R-4 (the rule record travels in the prefix), §21 (Am. 10, `under(v)`),
§22.3 (the order at a path is by content).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-REVISION`; authors of anything that keeps a folder current across peers, or
shows a person its conflicts.
**Terms:** write — a version's binding at a path that differs from what that version's parents give it (P-1)
**Terms:** frontier — the writes to a path in a history that no other write to that path in it descends from (P-1)
**Terms:** open conflict — a frontier of two or more writes with different entities (P-1)
**Terms:** conflict unit — a path, its conflict record and its kept copies, written as one (P-3)
**Terms:** sync merge — going in: a merge that decides nothing (P-2)
**Terms:** derived version — a version marked `derived: true`, whose root is the sync merge of its parents (P-2; §9.2)
**Terms:** cover — the writing versions under a set of heads that no other one there descends from; Am. 10's `under(v)`, generalized (P-2)
**Terms:** base state — what a version's parents give it: nothing, its one parent's tree, or the sync merge of its parents (§2.1)
**Terms:** per-path base — the writes to a path that every member of its frontier descends from and that no other such write descends from (§9.3)
**Terms:** resolution — a write to `p` in a version whose base state shows `p` as an open conflict (§10.1)
**Terms:** conflict record — a `system/revision/conflict` bound at `.conflicts/{p}` inside the prefix, naming an open conflict's frontier (§4)
**Terms:** display — what an open frontier at `p` shows: the entity bound at `p`, its kept copies and its conflict record, computed from the frontier and never a write (§2.3, §4, §11.2)
**Configuration space:**
- **Removed:** the merge base a merge reads, chosen among common ancestors (§3.3, FOLLOWING 22.4, Am. 13); `merge_order`
  for going in.
- **Narrowed:** `source-wins`, `target-wins` and `caller-perspective` decide only in a merge a person asks for (P-4).
- **Unchanged:** the rule record's strategy, `deletion_resolution`, `keep_both_order`, handlers (P-1's display and
  §5's handler, below).

**Intake:** `AUDIT-2026-12-16-a-the-history-converges-the-merge-does-not-and-a-shared-folder-could-be-a-function-of-its-writes`
(the finding and the regions searched) and FOLLOWING Am. 10 to Am. 13 (four amendments on one seam, measured by a
many-peer harness at up to 14 peers).

---

## §0 In one page

**What the history already is.** Every version is content-addressed, and a version names its root and its parents.
The set of versions grows only by union, so two peers holding the same versions hold the same history, whatever order
they received it in. This is a join-semilattice, and it holds today.

**What went wrong.** The state a peer's folder holds was made by merging **pairs of heads**, three-way, over a common
ancestor. Each such merge **decided** things (which entity keeps a path, what goes beside it) and recorded those
decisions in a new version, which later merges read as fact. Three-way merge is not associative, so peers that met
the same writes in different orders recorded different facts. FOLLOWING Am. 10 to Am. 13 each removed one decision
that depended on order. The last one could not be removed without a base that claims an agreement the peers lack.

**What this proposes.** Decide each path **from its writes**, never from a merge of trees. A write that a later write
to the same path descends from is superseded. The writes left are the path's frontier. **One write in the frontier is
the file. Several is an open conflict**, shown the same way at every peer, and recorded in the version so every peer
shows it. Going in under following decides nothing, so two peers holding the same writes hold the same version, in
any order and any topology. A person resolves a conflict by writing, and that write is the only thing that closes it.

**This is not new.** It is how file synchronizers have detected conflicts since the 1980s (version vectors, per file),
and it is the multi-value register of the CRDT literature. Here the history we already store is the clock (§1).

---

## §1 Prior art, and where this corpus took the other branch

### 1.1 The literature

| work | what it established | what this proposal takes |
|---|---|---|
| Parker et al., *Detection of Mutual Inconsistency in Distributed Systems*, IEEE TSE, 1983 (LOCUS) | **version vectors**: per file, a write's causal history decides whether two copies are ordered or concurrent; concurrent is a conflict, never resolved silently | the per-file causal test. Our history answers *descends from* directly, so no vector is kept |
| Coda (Kistler & Satyanarayanan, 1992) and Ficus | disconnected operation; per-file conflict detection on reconnect; **application-specific resolvers** chosen by file type | the handler slot (REVISION §5.3, §5.4) as the per-type resolver |
| Balasubramaniam & Pierce, *What is a File Synchronizer?*, MobiCom 1998; Pierce & Vouillon, *What's in Unison? A Formal Specification and Reference Implementation of a File Synchronizer*, UPenn MS-CIS-03-36, 2004 | a file synchronizer specified formally: propagate a change only where the other replica did not change since the last agreement, and **report the rest as conflicts, never decide them** | a sync step decides nothing it cannot decide from causality alone |
| Saito & Shapiro, *Optimistic Replication*, ACM Computing Surveys, 2005 | the survey of the whole field: causal detection, syntactic vs semantic resolution, commitment | the vocabulary; and that a deterministic resolver is a function of the concurrent set |
| Shapiro, Preguiça, Baquero & Zawirski, *Conflict-free Replicated Data Types*, SSS 2011; and *A Comprehensive Study of Convergent and Commutative Replicated Data Types*, INRIA RR-7506, 2011, §3.2.2 | state-based convergence needs a join that is commutative, associative and idempotent; the **multi-value register** (specified in RR-7506) keeps every concurrent write, and *"clients can later reduce multiple values to a single one, by a new assignment"* | P-1 is a multi-value register per path over our history; P-3's *a person resolves by writing* |
| Sanjuan, Pöyhtäri, Teixeira & Psaras, *Merkle-CRDTs*, 2020 | a Merkle DAG of content-addressed events **is** a logical clock: causality is *descends from* | why no version vector is added |
| Tao, Shapiro & Rancurel, *Merging Semantics for Conflict Updates in Geo-Distributed File Systems*, SYSTOR 2015 | direct conflicts (same file) vs **indirect** ones (namespace: a file where another side made a directory, cycles) | indirect conflicts named as open (§7) |
| Kleppmann, Mulligan, Gomes & Beresford, *A Highly-Available Move Operation for Replicated Trees*, IEEE TPDS 33(7), 2022 (online 2021) | concurrent moves break replicated trees, including shipping sync products | a move is a delete plus a write here, as today; named as open (§7) |
| Gentle & Kleppmann, *Eg-walker*, EuroSys 2025 | a CRDT used as a **merge computation**, replayed from the event graph, with no CRDT state stored | REVISION §5.4 as written; under P-1 it receives the frontier set, so it is replayed and never fed back |
| DeCandia et al., *Dynamo*, SOSP 2007, and Riak | concurrent writes kept as **siblings**; the client reconciles and writes back with the causal context it read, which supersedes them; syntactic (descends) vs semantic (concurrent) reconciliation | the multi-value register in production; P-3's closing write |
| Terry et al., *Managing Update Conflicts in Bayou*, SOSP 1995 | per-write merge procedures that may not read time-varying or server-specific information, so they act alike on every server | §2.4: a handler is deterministic in its input |
| Khanna, Kunal & Pierce, *A Formal Investigation of Diff3*, FSTTCS 2007 | the first formal study of three-way merge; several natural intuitions about it are false in general | nothing algebraic is assumed of three-way merge |
| Syncthing (per-file version vectors; the losing copy renamed `.sync-conflict-…` and synced as an ordinary file) | the product shape a person already knows: both copies visible on every device, resolved by deleting one | P-3's kept copy under `keep-both` |
| Git's recursive merge; jj's `Merge<T>`; Pijul's patch pushouts | whole-tree three-way merge with a virtual ancestor for criss-crosses (git); conflicts as committable algebra (jj); merge order-independent by construction (Pijul) | git's design is the one REVISION took. jj's conflicts-as-data is P-3 |

**The split the literature makes, and why it matters here.** Version control (git, jj) merges **whole trees**,
because a commit is a unit a person made and reviewed, and a merge is a person's deliberate act, with someone to
resolve what it cannot. File synchronizers (LOCUS, Coda, Unison, Syncthing) decide **per file, by causality**,
because nobody is present when the sync runs. **A folder kept current across several peers is the second problem.**
Within it, **two parties** can keep a per-file base, the last state both agreed on (Unison's archive; Dropbox Nucleus's
*synced tree*), while **many parties** with no hub track causality per file (LOCUS, Ficus, Syncthing, Dynamo). Following
among several peers is the many-party case. The full read, with every source checked:
`EXPLORATION-KEEPING-A-FOLDER-IN-STEP-IS-NOT-MERGING-A-BRANCH-WHAT-THE-FIELD-LEARNED-AND-WHY-EACH-FILE-IS-DECIDED-BY-ITS-OWN-WRITES`.

### 1.2 This corpus's own record

- **The pre-split archive's sync landscape review** (v7.0, *Sync and Version Landscape*) compared git, jj, Pijul,
  Automerge and Syncthing. It recorded that Syncthing keeps **version vectors per file** and detects conflicts by
  concurrency, and concluded *"Syncthing's lack of history means it can't do three-way merge — this is what the version
  graph adds."* **That is the fork:** the version graph could have been Syncthing's per-file clock, and was used to
  enable git's merge instead, chosen as *"the practical default"* because every widely adopted **version control**
  system uses it. Its conflict representation (Option B) was *"a conflict entity at the path"*, **in the tree, so it
  travelled with the version**. The landed §2.2 moved it to a peer-local side channel. P-3 returns to the review's choice.
- **The archive's *Convergence and Distributed History*** named three deployment models: hub-and-spoke (*"this is the
  git model"*), peer-to-peer content-convergent, and hybrid. Its §10 then argued the system is *"a layered CRDT"*. Its
  formal properties assert associativity *"for non-conflicting changes"* and commutativity for conflicts *"IF the
  resolution strategy is commutative"*. **Associativity under conflicts was never shown**, and a three-way merge's
  base enters the next merge, so it does not hold. That paragraph is the source of the belief that the merge is a CRDT. Its table also says conflicts under a CRDT handler converge *"always"*: the exploration above (§3) gives four writes under a `max` handler where pairwise merge loses one, and git's recursive base makes every peer agree on the loss.
- **REVISION 3.18 to 3.21** (FOLLOWING R-3, Am. 10 to Am. 13) then built the peer-to-peer model on git's algorithm and
  measured it. 22.5 states it plainly: *"Not claimed: that every order of merging one set of writes reaches one root."*
- **`APP-CONVENTION-FILES` made `keep-both` the default** because a conflict entity *"stays on the peer that merged …
  and a version that looks settled then travels to the other device."* That is P-3's defect, worked around at the app
  tier.
- **REVISION §5.4** (*"CRDT as merge strategy … no CRDT metadata persists"*) is the *optional CRDT resolver that does
  not carry history*. It is right, and under P-1 it gets the input it needs: the concurrent set, not a pair.
- **`EXTENSION-HISTORY`** records per-path transitions, but per peer and locally (*"does not provide cross-peer
  coordination"*). It cannot be the source of a cross-peer frontier. The version history is.

**So the vehicle was right and the algorithm was borrowed from the other problem.** REVISION holds the history, and
P-1 reads only that history. A second extension would need the same history and would make two authorities for one
prefix. What changes is what `merge` computes when it goes in.

---

## §2 The model `[MUST]`

### 2.1 Writes

For a version `V` with parents `P₁ … Pₙ`, **`V`'s base state** is:
- nothing, when `V` has no parent;
- `P₁`'s tree, when it has one;
- **the sync merge of its parents** (§3), when it has more.

**`V` writes path `p`** when its binding at `p` differs from its base state's binding at `p`. A delete is a write (the
deletion marker, or absence where the base binds something). **A write to any member of a conflict unit (§4) is a
write to the unit's path, and to each of its members.**

### 2.2 The frontier and the state

**The frontier of `p` under a set of heads** is the set of writes to `p` in their combined history that no other write
to `p` there descends from. *Descends from* is §3.2's ancestry walk. A walk that meets a shallow boundary before it
decides answers `409 shallow_history`, as a merge does today.

**The state at `p`** is a function of that frontier alone:

| frontier | state |
|---|---|
| empty | unbound |
| one write | its binding (unbound, if it is a delete) |
| several, one entity among them (concurrent identical writes) | that entity; no conflict |
| several, every one a delete | unbound; no conflict |
| several, otherwise | **resolved by the path's handler** if the rule names one and it resolves (§2.4); else **an open conflict** (§4) |

### 2.3 What an open conflict shows

Read from the prefix's rule (§5.1's cascade, its record read from the state at `.merge-rule`; §5 below):
- **The entity bound at the path:** an edit, never a deletion marker, while any edit is in the frontier. Among edits,
  `keep_both_order` (and `_beside`, read from each frontier write's own version) where it decides, else the smallest
  content hash (FOLLOWING 22.3). *`deletion_resolution: preserve-on-conflict`* means an edit against a delete shows the
  edit **and records no conflict** (FILES' default, kept).
- **Under `keep-both`:** every other edit is bound beside the path, at §2.3's kept-copy name, which is a function of
  that entity.
- **Under `manual`, `three-way` or `three-way-fallthrough`:** nothing beside.
- **In every case except `preserve-on-conflict`:** the conflict record (§4).

### 2.4 A handler decides from the set — ⚠ replaced by §9.3 (Amendment 1)

A field merge (§5.2), a CRDT computation (§5.4) or a custom handler (§5.3) receives **the frontier's entities, ordered
by content hash**, and the entities of the writes every frontier member descends from that no other such write
descends from (its per-path base; more than one is passed as a set). It returns one entity, or *unresolved*.

- The result is **not a write**. It is recomputed from the frontier whenever the state is, and never fed into another
  merge. So a handler needs to be **deterministic in its input**, not associative. This is the Eg-walker shape.
- **A peer that cannot run the handler the rule names mints no derived version for that prefix** and answers
  `501 unsupported_operation` naming the handler. A peer that shows the conflict open where another resolves it would
  hold a different state for the same writes. Today's §5.3 delegation under the caller's capability is replaced by
  this rule for a sync merge.

---

## §3 The sync merge `[MUST]` (P-2) — ⚠ steps 1 and 3 read the mark, §9.2

**Going in under following** (FOLLOWING R-1: `merge` with no per-call strategy) is a sync merge:

1. **The cover** `N`: the writing versions under the two heads that no other one there descends from. A version is
   **writing** when it has one parent, or when its root differs from the sync merge of its parents. Otherwise it is
   **derived**, and its cover is its parents'. *(Am. 10's `under(v)`, where a cross-link was the derived case for one
   root.)*
2. **The state** at every path is §2.2's, computed over `N`'s history. A path where every member of `N` binds one entity,
   and no member records a conflict there, needs no walk.
3. **The version** is `{root: trie(state), parents: sorted(N)}` when `N` has more than one member, and `N`'s member
   when it has one. If it is the local head, nothing is written.
4. The answer is `200 merged` naming the version, with the paths whose conflict opened or closed.

**Why it converges, by construction:**
- **One cover, one version.** The version is a content-addressed function of `N` and the history under it. Two peers
  holding the same writes compute the same hash. *(FOLLOWING §21.4 items 1–4, now for every root.)*
- **No write is lost.** A write leaves a path's state only when a later write to that path descends from it. A sync
  merge writes nothing, so it can supersede nothing.
- **Order and topology do not enter.** Nothing in steps 1–3 reads which pair met first, a version hash, or a merge
  base. A star, a ring and a mesh holding the same writes hold one version.
- **It ends.** A derived version writes nothing, so it adds no write to any frontier. With no new writes, covers stop
  growing and heads stop moving. *(Am. 10's storm cannot occur.)*

**What it does not claim:** that peers that are not connected agree, or that a conflict closes without a person.
Both are true of every system in §1.1.

---

## §4 A conflict travels in the version, and a person closes it by writing `[MUST]` (P-3)

- **The conflict record** for path `p` is bound **inside the prefix**, at the trie-relative path
  `.conflicts/{p}`, beside `.merge-rule`. It is a `system/revision/conflict` entity naming each frontier write's
  version and entity (absent for a delete), sorted by version, and the entity shown at `p`. It is part of the derived
  state, so it is in the version, and **every peer holding that version holds the record.** §2.2's peer-local store
  (`system/revision/{H}/conflicts/`) is retired.
- **The conflict unit** of `p` is `p`, its record, and its kept copies. **Any write to any member of the unit is a
  write to `p`** (§2.1), and it supersedes every write in `p`'s frontier, because its version descends from all of them.
  - **Accept what is shown:** delete the kept copy, or delete the record. `p` keeps what it binds, and the conflict is
    closed at every peer once that version arrives.
  - **Take the other one:** bind it at `p` (or delete `p` and keep the copy under its own name).
  - **Edit the shown file and leave the copy:** the conflict closes, and the copy is now an ordinary file the person
    kept.
  - `resolve` (§4.4.5) does one of these in one act.
- **A version that writes a unit writes every member of it as that version binds it, and binds no record for it**
  `[MUST]`. So a kept copy the person left is from then on an ordinary file they wrote, and a record never outlives
  its conflict. A version's records are exactly those its own state implies: a writer that touches a unit drops the
  record in the same version, and a record a writer left anyway is not a conflict. Only §3 binds a record.
- **Two people resolving one conflict differently** make two writes to `p` that neither descends from: a new open
  conflict between the two resolutions. That is the multi-value register's answer, and the only honest one.
- **A version that writes elsewhere leaves the conflict open.** A commit that does not touch the unit inherits it from
  its base state.

---

## §5 A merge a person asks for `[MUST]` (P-4)

`merge` or `pull` **with a per-call `strategy`** (H-7), or any merge of two histories with no common write
(REVISION §8.7.3; B-571's explicit join), is the sync merge of §3 followed by **the caller's decisions** at each open
conflict:

- **`source-wins` / `target-wins`** take the frontier writes reachable only from the remote head, or only from the
  local one. Where every frontier write is reachable from both, there is no side to take, and the conflict stays open.
- **`caller-perspective`** keeps its meaning here, because a caller exists.
- Each decision is a binding that differs from the sync merge's, so **the resulting version is writing**, its decisions
  are writes, and it syncs like any other write. Its parents are `sorted(N)`.
- **A merge a person asks for never runs on a follow.** A follow goes in by §3 only.

**Two unrelated histories** have no write that both descend from. Every path the two bind differently is an open
conflict, and the caller's strategy decides it or leaves it for review, as §8.7.3 says today.

---

## §6 What changes, what retires, and every use case checked

### 6.1 Retired

| retired | why |
|---|---|
| §3.3's merge base, for `merge` (FOLLOWING R-3, 22.4, 23.5, Am. 13's 24.3) | no merge reads a base. `find-ancestor` stays as a query |
| `normalize_merge_sides`; `merge_order: deterministic` for going in | nothing is ordered but content, for display |
| the peer-local conflict store (§2.2) | P-3 |
| §7.2's conditions (a)–(g) | replaced by §3's argument |
| §4.4.4 *Two heads with one root* (Am. 10) as a separate rule | the one-root case of §3 |

### 6.2 Use cases, each checked against the model

| use case | where it lives | under this proposal |
|---|---|---|
| a person's folder on several of their devices, edited offline and reconnected | `APP-CONVENTION-FILES` F-11, F-13, F-14 | **converges in any order**; edits to different files never conflict; one file edited on two devices is a kept copy on **every** device (`keep-both` default unchanged), closed by deleting either |
| the same, under `manual` | FILES F-13 | the conflict shows at every device, not only the one that merged. Fixes FILES' stated reason for avoiding it |
| a folder shared with other people (a copy, a group) | share-a-copy convention; FILES A9-4 | as above. A one-way reader that edits its copy holds its own write, which is what it did |
| a code repository kept current across a person's peers | `APP-CONVENTION-REPOS` §1–§2 | sync merge. A repository's own *"conflict recorded on the merging peer only"* (§2.2) is retired by P-3 |
| a maintainer merging a contributor's patch series, or a branch | REPOS §6.2 | P-4: the maintainer's strategy decides, and the merge is a write. Git's workflow, unchanged in meaning |
| joining two unrelated histories | REVISION §8.7.3; B-571 | P-4, explicitly; never a follow's side effect |
| auto-versioning (every save a version) and mutual follows | `GUIDE-REVISION-AUTO-VERSION` | commits are writes; going in is §3; the storm of Am. 10 cannot occur |
| hub-and-spoke (one authoritative peer) | archive deployment model 1 | works unchanged: the hub's merges are sync merges, and spokes fast-forward |
| a JSON record or a counter edited on two peers | REVISION §5.2, §5.4 | the handler resolves from the frontier set (§2.4); no conflict where it resolves |
| a text document with a CRDT resolver | §5.4 (Eg-walker) | given every concurrent version at once, as that algorithm expects |
| the host filesystem watcher | `EXTENSION-HOST-FILESYSTEM` §5–§6 | the watcher's binds are commits. A kept copy is a file on disk as today. `.conflicts/` on disk is §7 item 3 |
| single-writer publishing and following a signed root | core; walks; subscriptions | **untouched**: no merge runs |
| kept versions, history bounds, shallow clones | KEPT; §3.3's 409 | a frontier that crosses a boundary answers `409 shallow_history`, as a merge base does today |
| a rollback (HISTORY extension) | `EXTENSION-HISTORY` §4.3.2 | a rollback's binding is a write like any other |
| changing a prefix's rule | §2.3a `.merge-rule` | the rule is the state at `.merge-rule`; a conflict there shows the default rule until resolved |

**Not covered, by any version of REVISION:** a concurrent **move** of a directory against an edit inside it (a delete
plus a write at another path, as today), and **indirect** conflicts (a file where another peer made a directory).
§7 items 1 and 2.

---

## §7 Open, for the spike and the review

1. **Moves.** A move is a delete and a write. A concurrent edit at the old path then conflicts with its delete and is
   shown at the old path. Kleppmann et al. (2021) is the reference design for moves done right. Not in this proposal.
2. **Indirect conflicts** (Tao et al. 2015): a file bound at `a` and another at `a/b`. Whether the tree admits both is
   `EXTENSION-TREE`'s, and the hosts must say what they show. To be measured.
3. **`.conflicts/` on a disk.** A host filesystem should not write the record as files a person edits by accident.
   Proposed: `EXTENSION-HOST-FILESYSTEM` treats `.conflicts/` and `.merge-rule` as not mirrored to disk, and a
   person's deletion of a kept copy on disk is the resolution. For the hosts' review.
4. **Cost.** Finding a path's frontier walks its history. Only paths where the cover's members differ need a walk,
   and a conflict record names its frontier, so a walk stops there. Implementations may cache each version's writes
   by its hash. **The spike measures this at S14 and against a long auto-versioned history.** If the cost cannot be
   carried, this proposal fails.
5. **Recognizing a derived version** needs the sync merge of its parents. It is content-addressed, so a peer computes it
   once per version and may cache it. The spike reports the cost.
6. **A handler's per-path base** when several writes qualify (a criss-cross at one path, §2.4). Proposed: the handler
   receives the set, and a three-way field merge with more than one base leaves the conflict open. To be measured as
   a rate.

---

## §8 Rows, the requirements a check set satisfies

| row | requirement |
|---|---|
| `REV-SYNC-ORDER-FREE` | three peers write one path concurrently; their heads are merged in every bracketing at five peers: one version hash at every peer, and one conflict record naming all three writes |
| `REV-SYNC-NO-LOST-WRITE` | at every peer and after every merge, each write is the path's binding, a kept copy, or named in its conflict record, until a write descending from it is present |
| `REV-CONFLICT-TRAVELS` | a peer that only fast-forwards to another's sync merge holds the conflict record (red under the peer-local store) |
| `REV-RESOLVE-BY-ACCEPT` | deleting the kept copy closes the conflict at every peer, with the shown entity at the path |
| `REV-RESOLVE-TWICE` | two peers resolve one conflict differently: a new open conflict between the two resolutions |
| `REV-DERIVED-WRITES-NOTHING` | a commit on top of a sync merge that touches another path leaves the conflict open; the sync merge's own writes are empty |
| `REV-NO-SPURIOUS-CONFLICT` | FOLLOWING G-16a-1's criss-cross: two sides that both settled `doc` and a later edit `x'`: `x'` bound, no conflict, no copy (red under any merge-base rule of §22–§24) |
| `REV-HANDLER-FROM-SET` | a field merge of three concurrent JSON writes gives one entity in every order; a peer without the named handler mints nothing and answers `501` |
| `REV-ASKED-MERGE-DECIDES` | `pull` with `source-wins` over an open conflict: a writing version; a third peer receiving it shows no conflict |
| `REV-SYNC-ONE-ROOT` | FOLLOWING §21.7's rows, unchanged, under §3 |
| `REV-PRESERVE-ON-CONFLICT` | an edit against a delete under `preserve-on-conflict`: the edit bound, no record; under `manual`: the edit bound, a record naming both |

**Many-peer:** K3 and K5 at S5 (N = 3, 5), S8, S14 and S16, each run against the 3.21 merge as the control. A K3 or K5
red under this proposal is a counterexample to §3's argument and stops it.

**Realization.** Rests on what `EXTENSION-REVISION` already stores and walks: the version entry (§2.1, root and sorted
parents), the ancestry walk (§3.2), the trie and its diff (`EXTENSION-TREE` §3), the rule record (§2.3a), and content
hashes. **One type changes:** `system/revision/conflict` names a frontier and moves into the prefix. No new operation,
and no new field on a version.
**Configuration space:** as the header. **No peer can opt out of §3** for a prefix it shares, since a peer that decides
in a sync merge holds a different state for the same writes.
**Folds as `EXTENSION-REVISION` 4.0** (it retires a landed MUST, §3.3's base for `merge`) when two kernels run §8's rows
red under their mutations, one kernel reports the many-peer rows, and §7 item 4's cost is measured and carried.

---

## §9 Amendment 1 — DRAFT 2 (2026-12-16): a sync merge reads only what every holder of the writes holds; a derived version is marked and checked; a peer's own handler writes `[MUST]` (§2.1, §2.2, §2.4, §3, §6.1, §7, §8)

**From the first review of DRAFT 1 by a kernel planning its spike**, read against `EXTENSION-REVISION` §2.1, §2.3a,
§5.1–§5.4 and §9.5 and the file-bundle convention's draft, `PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2. Six holes were found. Three are ruled here (§9.2, §9.3), and
three are already answered by landed or drafted text (§9.4, §9.5). §2.4 is replaced. Every other section stands, read
with the corrections in §9.6.

### 9.1 The principle the holes share

**A sync merge reads only what every peer holding the same writes also holds: the writes, and the rule record bound
inside them. Whatever one peer adds from its own state, its configuration or its handler code, is that peer's
decision, and a decision is a write.**

DRAFT 1 broke this twice. §2.4 let a sync merge run *"the handler the rule names"*, and the landed rule record never
names a handler (`EXTENSION-REVISION` §2.3a: an entry naming one is skipped, because which code runs on a peer is that
peer's own configuration, §5.1 steps 1 and 2). And §3 recognized a derived version only by recomputing it, so a
kernel whose sync merge differs from the others mints a version that every other kernel reads as a write. A defect
then supersedes a person's edit at every peer, and nothing records it.

### 9.2 A derived version is marked, and is refused when it does not recompute `[MUST]`

- **The version entry gains one optional field**, `derived: {type_ref: "primitive/bool", optional: true}`, written
  only when true. A version that §3 step 3 mints with two or more parents carries `derived: true`. So does any merge,
  a merge a person asks for included, whose root equals the sync merge of its parents: a merge that decides nothing
  is the sync merge, whoever asked for it. No other version carries it.
- **Classifying reads the mark.** §2.1's base state and §3 step 1 read: a version is **derived** when it carries
  `derived: true`, and **writing** otherwise. Nothing is recomputed to classify.
- **Checking.** Before a peer goes in, by merge or by fast-forward, to a version whose history holds a derived version
  it has not checked, it computes that version's sync merge from its parents. **When the roots differ, or a version
  carries `derived: true` with fewer than two parents, going in answers `409 derived_mismatch`**, naming the version and
  the first path, in byte order, where the two roots differ. The head does not move. A check is made once per version
  hash and may be kept. A peer's own derived versions are checked by being minted.
- **Why refuse, not accept as a write.** Either the minting kernel or the checking one is wrong, and the two are told
  apart only by a third. Accepted as a write, the difference becomes a person's decision at every peer that receives
  it, and is never reported. Refused, it stops at the first peer that checks, and names the path. A refusal costs the
  sync of one lineage until a kernel is fixed; the other choice costs a write.
- **What the mark does not change.** It is in the entry, so two peers minting one derived version mint one hash. It
  carries no author, time or location (§2.1 stays location-independent). It cannot be used to decide anything: a marked
  version that passes the check decides nothing by construction. It makes `REV-DERIVED-WRITES-NOTHING` checkable on
  the wire.

### 9.3 What a sync merge decides, and what is a peer's own write `[MUST]` (replaces §2.4)

**At an open frontier the sync merge applies the rule record's matching entry** (the state at `.merge-rule`, validated
as §2.3a says), and where no entry matches or no record is bound, the default `three-way`. It never reads peer-local
configuration and never dispatches a handler.

For a frontier `F` holding two or more different entities at `p`, and `p`'s per-path base set `B` (§2.4 of DRAFT 1:
the writes every member of `F` descends from that no other such write descends from):

| the entry decides by | the state at `p` |
|---|---|
| `F` holds a delete and an edit | the entry's `deletion_resolution` (default `preserve-on-conflict`): **`preserve-on-conflict`** removes the deletes from `F` and decides on the edits (one edit: bound, no record) · **`deletion-wins`** unbound, no record · **`three-way-fallthrough`** an open conflict · **`deterministic`** the lowest of `F`'s hashes and the canonical deletion marker's, no record |
| `three-way` (the default) | the N-way field merge below. Resolved: its entity, no record. Otherwise an open conflict |
| `keep-both` | the N-way field merge first. Where it leaves conflicts only on fields `keep_both_fields` does not name: one entity, each such field from the edit §2.3 shows at the path. Otherwise §2.3's display, with the copies beside |
| `manual` | an open conflict, even where the field merge would resolve it (`EXTENSION-REVISION` §2.3's *"even for auto-resolvable changes"*) |
| `lww`, `source-wins`, `target-wins` | an open conflict. `lww` has no comparison basis (§2.3, unchanged). A sync merge has no source and no target; those two decide only in a merge a person asks for (§5) |

**The N-way field merge `[MUST]`.** It runs when `B` has exactly one member, and that member and every write in `F` are
one type with map `data` (§5.2's conditions). For each key, take each write's state `(present, value)`, and collect the
distinct states that differ from `B`'s. **None: `B`'s state. Exactly one: that state. More than one: the key
conflicts.** The merge resolves when no key conflicts. For two writes it is §5.2's merge, key for key. It reads the
set, never an order, so it needs no sort. An empty `B` (a create against a create) or a `B` with more than one member
leaves the conflict open (§7 item 6, measured as a rate).

**A peer's own resolution is a write `[MUST]`.** After the sync merge, a peer whose own configuration resolves an open
conflict the sync merge left (§5.1 steps 1 and 2: a per-type or per-path entry, a built-in strategy or `handler`)
binds the result in **a version on top of the derived one**: one parent, the derived version; no mark; a write. It is
minted in the same going-in operation, so the live tree and a mirrored disk see one change.

- **Its handler dispatches under §5.3 as landed**, under the caller's capability, or as the peer's own act when the
  peer goes in on its own (`EXTENSION-REVISION` §9.5, *an operation that serves nobody binds nothing*). DRAFT 1's sentence retiring §5.3's
  delegation for a sync merge is struck: there is nothing to replace.
- **Two peers with one configuration mint one version.** Peers with different configurations, or one without the
  handler, mint different writes or none. Those are concurrent writes like any person's: one entity, no conflict;
  different entities, an open conflict between the resolutions (§4). A handler need not be associative. It needs to be
  deterministic in its input only for two peers to mint one hash, not for any write to be kept.
- **A missing handler stops nothing.** DRAFT 1's *"a peer that cannot run the handler … mints no derived version for
  that prefix"* is withdrawn. A peer without the handler shows that one path open, every other path keeps syncing, and
  the conflict closes there when a resolution from a peer that has the handler arrives, since it descends from the
  whole frontier.

**Authority `[MUST]`.** Going in is the follower's `merge` (FOLLOWING R-1), authorized as `EXTENSION-REVISION` §9.5
authorizes `merge`: the version entry and the head under the revision handler's own grant; every binding, **now
including the conflict record and the kept copies, which are in the prefix**, under the caller's capability or as the
peer's own act. §9.5's two rows writing `system/revision/{H}/conflicts/{path}` (`merge (conflicts)`, `resolve`) retire
with the store (§6.1). The remote's grant authorizes only the read that brought the versions.

### 9.4 A directory entry needs no rule here

The file-bundle convention's draft (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §2) binds `directory` only at an empty directory, and already says *"a merge can leave a
`directory` with bindings below it; the name, and everything done to the bundle as a whole, ignores it, so it is
redundant, not ill-formed."* So one person emptying a folder while another adds a file to it gives the entry at `d` and
the file at `d/y`, both writes kept, which is what both people did. There is nothing to tell a person. A host
materializes `d` with `y` in it. If `y` later leaves, the entry is what remains, and `d` is the empty directory its
writer left.

- A producer that unbinds a filled directory's entry writes a delete at `d`. Against a concurrent emptying, that is a
  delete against an edit, decided by §9.3's first row (under the files convention's default, `preserve-on-conflict`:
  the entry stays, redundant, and no record is written).
- **Why not derive the entry in this extension.** `EXTENSION-REVISION` knows no application type. A rule naming
  `app/file-bundle/directory` would move the convention's meaning into the extension, and a binding at `d` beside
  bindings below it is a well-formed tree (`tree = path → hash`).
- §7 item 2 (a file at `d` against a directory there, or a file at `a` against one at `a/b`) stays open. That is a
  different case: two people disagree about what a name is.

### 9.5 The smaller items

1. **`.conflicts` is reserved as `.merge-rule` is `[MUST]`.** At the prefix's top level, `.conflicts` and every path
   below it are this extension's. A convention that projects the prefix as files lists no binding there and refuses a
   file or directory of that name at the top level. A `.conflicts` inside a directory is an ordinary path. There is no
   installed base, so nothing migrates.
2. **§7 item 3 rests on `EXTENSION-HOST-FILESYSTEM` Amendment 11 (A11-1):** an enumeration unbinds only an entity the
   peer saw at that path on its disk. `.conflicts/` and `.merge-rule` are never mirrored, so their absence from a disk
   is no evidence against them. A watcher without A11-1 unbinds the record on its next rescan, and that is a defect in
   the watcher, not a case for this proposal.
3. **What a person sees under the files convention.** Its default rule names `keep_both_order: "modified_at"` read
   beside the file, so **the latest save keeps the name** and the other is the copy, as a person expects from other
   sync tools. The smallest content hash decides only where no order is declared. Nothing changes here.
4. **Cost.** With the mark, classifying is free. Checking is one sync merge per received derived version, once per
   hash, which is the work of minting it. §7 item 5 now reads so; the spike reports both.

### 9.6 Corrections to the body

| where | DRAFT 1 | DRAFT 2 |
|---|---|---|
| header **Configuration space** | handlers unchanged | **Narrowed:** a handler and peer-local configuration decide only in the peer's own write (§9.3) |
| §2.2, the last row | *"resolved by the path's handler if the rule names one"* | resolved by §9.3's table, then by the peer's own write |
| §2.4 | a handler decides from the set; a peer without it mints nothing | replaced by §9.3. The per-path base set is defined there unchanged |
| §3 step 1 | writing when the root differs from the recomputed sync merge | writing unless it carries `derived: true` (§9.2) |
| §3 step 3 | `{root, parents}` | `{root, parents, derived: true}` when it has more than one parent |
| §6.1 | — | adds: `EXTENSION-REVISION` §9.5's two rows at `system/revision/{H}/conflicts/` |
| §7 item 5 | recompute to recognize | recompute once, to check (this amendment's §9.5 item 4) |
| §8 `REV-HANDLER-FROM-SET` | a peer without the handler answers `501` | that half is withdrawn; see `REV-OWN-HANDLER-WRITES` |
| **Realization** | no new field on a version | **one optional field on a version**, `derived`; `system/revision/conflict` changes as before |

### 9.7 Rows added

| row | requirement |
|---|---|
| `REV-DERIVED-MARKED` | a sync merge with two parents carries `derived: true` and has one hash at two peers; a commit on top of it carries no mark |
| `REV-DERIVED-MISMATCH-REFUSED` | a peer receives a derived version whose root binds the deletion marker at `p` where the sync merge binds the edit and a record: going in answers `409 derived_mismatch` naming the version and `p`, and the head does not move. **Mutation:** accepting it as a write, which supersedes the edit at every peer (K5 red) |
| `REV-FIELD-MERGE-N` | three concurrent writes to one JSON record under the default rule, each changing a different key: one entity holding all three, no record, in every order of meeting. Two of them changing one key to different values: an open conflict |
| `REV-OWN-HANDLER-WRITES` | peer P is configured with a handler that resolves `p`, peer Q is not: P's head is a write on top of the derived version; Q shows `p` open until P's version arrives, then closed; every other path syncs at Q throughout |
| `REV-DIR-ENTRY-BELOW` | one peer empties `d` (its entry bound), another adds `d/y`: no record, both bound, and a third peer materializes `d/y` |
| `REV-CONFLICTS-RESERVED` | a file named `.conflicts` at a folder's top level is refused by the files convention; `notes/.conflicts` is an ordinary file |

**Fold condition:** unchanged (§8), with these rows among those two kernels run.

---

## §10 Amendment 2 — DRAFT 3 (2026-12-16): a configuration never answers a resolution; a delete is the marker; the record is computed `[MUST]` (§2.1, §2.2, §3, §4, §9.2, §9.3)

**From two kernels' reviews of DRAFT 2, before either built it**: one planning the spike (four findings, G-16g-1…4)
and one reading it against its own merge (four, F1–F4), and from the first many-peer measurement of the merge this
draft replaces under `manual`. Eight holes. **Seven are ruled here and one is named.** Two of them are DRAFT 2's own
errors against landed text (§10.5, §10.6). Every other section stands, read with §10.9.

### 10.1 A peer's own configuration never resolves a frontier that holds a resolution `[MUST]` (G-16g-1)

**DRAFT 2 did not end.** §3's *"It ends"* holds for derived versions, which write nothing. §9.3 then let a going-in
mint a write. Two connected peers whose configurations resolve one conflict to different entities each mint a
resolution. The resolutions are a new open frontier, and each configuration resolves that too. That repeats every
round, three versions at a time, while the two stay connected. DRAFT 2 §9.3 called the first conflict between
resolutions honest. It is. The second automatic round is the defect.

- **A resolution** is a write to `p` in a version whose base state shows `p` as an open conflict. It is read from the
  history, so it needs no field.
- **A peer's own configuration resolves an open frontier at `p` only when no member of it is a resolution.** Otherwise
  `p` stays open at that peer for a person.
- **It ends again.** A configuration's write is itself a resolution, so a configuration never answers one. With no new
  person's write, each peer's configuration writes at most once per frontier of non-resolutions, and the frontiers stop
  growing.
- **A person's resolution and a configuration's are not told apart.** Both are writes after a conflict was shown, so a
  configuration never overrides two people who disagree. That is the rule. Telling them apart would need a mark on the
  version naming who decided, and §9.2 keeps author and location out of the entry.

### 10.2 What a handler is handed in a peer's own resolution `[MUST]` (G-16g-2)

§5.3's `system/revision/merge-request` is `{base?, local, remote}`. A frontier has no sides. **A peer's own handler is
dispatched only where `F` holds exactly two entities and `B` has at most one member.** `local` is the entity whose
floor-format content hash is lower (FOLLOWING 22.3's key), `remote` the other, and `base` is `B`'s one member or absent.
Anywhere else the path stays open at that peer. This is the landed request, with no new field. A request carrying a set
of entities is a separate proposal, if a handler needs one.

- **Why content order and not *mine* (§10.8).** Two peers with one configuration must mint one write. Each peer's
  *mine* is a different side, so an asymmetric handler (a diff3) would make two peers with one configuration mint two
  resolutions, which §10.1 then leaves open for a person, a conflict nobody caused.
- **The same holds for a peer's own built-in entry.** `source-wins`, `target-wins` and `caller-perspective` in a peer's
  configuration leave the path open in its own resolution, as in a sync merge (§9.3): a going-in has no caller-chosen
  side.

### 10.3 A check that meets a shallow boundary leaves the version unchecked `[MUST]` (G-16g-3)

When §9.2's check needs history the peer does not hold (a `fetch` with `depth`, or a history bound, §8.6), the version
is **unchecked**: not refused, and not recorded as checked. Going in proceeds as it would without the version's mark
being read, since a shallow peer already takes the history beyond its boundary on trust. **An unchecked derived version
is checked before anything reads its mark**: the first operation whose walk reaches its parents checks it first. A sync
merge that needs the version's cover needs its parents, so it reaches the boundary and answers `409 shallow_history`
as §2.2 says, and `pull` deepens. A shallow fetch of a history that holds a merge never becomes a full one because of
the check.

### 10.4 A derived version's parents are its cover `[MUST]` (G-16g-4)

§9.2's check also confirms that the parents are sorted and that **none descends from another**. Otherwise the version
is refused as a mismatch (`409 derived_mismatch`, naming the version and no path). A version whose parents are `{A, B}`
with `A` under `B` recomputes to `B`'s state, but it is a second hash for that state, and §3's *one cover, one version*
fails where it was minted.

### 10.5 A delete is a write of the marker, and absence is no opinion `[MUST]` (F1, correcting §2.1)

DRAFT 2 §2.1 said *"a delete is a write (the deletion marker, or absence where the base binds something)"*. **Landed
`EXTENSION-REVISION` §4.4.4 says absence is not deletion** (only the canonical marker is), and §6.1 Amendment 2 has
every in-scope path of a version's trie bound, to an entity or to the marker. Both kernels carry that. **§2.1's
parenthetical now reads: *(a binding of the canonical deletion marker).*** A version that omits a path its base state
binds writes nothing there. Nothing a person does changes: a commit already binds the marker for a path its base binds
and its live tree lacks, and the live tree never holds a marker.

### 10.6 The state binds the marker where a delete decides `[MUST]` (F2, correcting §2.2 and §9.3)

DRAFT 2 left the root's spelling of a delete open (*"unbound, if it is a delete"*), and §9.2 makes the root bytes. A
kernel that binds the marker and one that omits the path compute two roots for one cover, and each refuses the other's
derived versions at every deleted path. **Where the state at `p` is a delete, the root binds the canonical deletion
marker at `p`**: a frontier of one delete, of deletes only, `deletion-wins`, and `deterministic` where it picks the
marker. An empty frontier (no write ever) binds nothing. **The live tree unbinds the marker**, as landed §4.4.4's
apply translation says. §2.2's table reads *"the canonical deletion marker"* in its second and fourth rows, and §9.3's
*"unbound, no record"* for `deletion-wins` reads the same.

### 10.7 The conflict record is computed, never written `[MUST]` (F3, correcting §4)

DRAFT 2 made every road that mints a writing version (a commit, an auto-version, a host watcher, `resolve`, a shell
verb) responsible for dropping the record of a unit it touched. A stale record left by one road was then a write to
`.conflicts/{p}` that later sync merges kept.

- **`.conflicts/` is not a frontier path.** In every version, derived or writing, the record at `.conflicts/{p}` is
  what `p`'s frontier implies (§2.3), computed from the other paths alone. A version's base state carries the computed
  records, never its parents' bindings there.
- **A change under `.conflicts/{p}` against the base state is still a write to `p`** (§4's unit), at the entity the
  version binds at `p`. So deleting the record still accepts what is shown. A road that leaves the record exactly as
  its base state shows it has changed nothing there.
- **§4's *"binds no record for it `[MUST]`"* becomes `[SHOULD]`.** It is housekeeping now, not correctness. A writing
  version's own bindings under `.conflicts/` are read only for that comparison.
- **§9.2's check covers it.** A derived version's root binds the computed records, so a kernel that computes them
  differently is refused at the first peer that checks.

### 10.8 Which write is *mine* is the reader's, and is computed (F4)

The record names versions and entities only (§9.2), and a person's view needs *yours* and *theirs*. **A frontier write
is this peer's side when it is reachable from the head this peer held before it went in, and the other side when it
is reachable only from the remote head.** A write reachable from both was already held on both, and has no side. An
SDK computes it, and nothing of it is on the wire. *Why it is named:* a reader-local side derived from the version
order got the person's own edit wrong in about half of conflicts, and no engine row could see it.

### 10.9 The merge this replaces, measured under `manual`

**The first many-peer measurement under `manual`** (FOLLOWING Am. 14, §25.3): S14 under `manual` (two writers, one
path, six rounds, four peers) is red at K5 10/10, and S16 7/10. At the end every peer shows an older save, while the
writers' newest saves are in every history. The cause is that a pairwise merge reads what two heads *bind* as what
was *written*. That is §0's defect, measured. This draft answers all three traced mechanisms by construction: a
superseded save is never in a frontier, a merge's display is not a write (§9.2), and the record travels in the
version (§4). **S14/manual and S16 are the spike's first K5 rows**, against 3.21 as the control.

### 10.10 Corrections to the body

| where | DRAFT 2 | DRAFT 3 |
|---|---|---|
| §2.1 | *"(the deletion marker, or absence where the base binds something)"* | *"(a binding of the canonical deletion marker)"* (§10.5) |
| §2.2, rows 2 and 4 | unbound | the canonical deletion marker (§10.6) |
| §3, *It ends* | a derived version writes nothing | and a configuration never answers a resolution (§10.1) |
| §3 step 2 | §2.2's state | §2.2's state; the records under `.conflicts/` computed from it (§10.7) |
| §4, the writer's record | `[MUST]` | `[SHOULD]` (§10.7) |
| §9.2, *Checking* | roots compared | roots compared, and the parents a cover (§10.4); a check short of history leaves the version unchecked (§10.3) |
| §9.3, *A peer's own resolution* | any open conflict the sync merge left | only where no frontier member is a resolution (§10.1), with the request of §10.2 |
| §9.3, `deletion-wins` | unbound | the canonical deletion marker (§10.6) |
| **Terms** | — | **resolution** — a write to `p` in a version whose base state shows `p` as an open conflict (§10.1) |

### 10.11 Rows added

| row | requirement |
|---|---|
| `REV-OWN-HANDLERS-DISAGREE-ENDS` | P and Q, connected, each configured to resolve `p`, P always to `e1` and Q always to `e2`; each goes in after each move of the other's head. After at most two going-ins at each, both heads are one version, `p` is open naming both resolutions, and no further version is minted. **Mutation:** a configuration that resolves any open frontier (K3 red: the heads never settle) |
| `REV-OWN-HANDLER-REQUEST` | a peer-local handler that returns its `local` side, at two peers with one configuration: one resolution hash. A frontier of three entities: open at both, the handler never called. **Mutation:** `local` as the peer's own side (two hashes) |
| `REV-DERIVED-NOT-A-COVER` | a version marked `derived: true` with parents `{A, B}`, `A` under `B`: `409 derived_mismatch` naming the version |
| `REV-DERIVED-SHALLOW-UNCHECKED` | a depth-1 fetch of a history whose head is a derived version: the fast-forward proceeds and the version is unchecked; the deepen that brings its parents checks it |
| `REV-DELETE-IS-THE-MARKER` | one peer deletes `p`, another receives: the derived root binds the canonical marker at `p` at both kernels (one hash); the live tree has no `p`; a version that omits `p` while its base binds it leaves `p` as it was. **Mutation:** an omitted path read as a delete |
| `REV-RECORD-IS-COMPUTED` | a commit on top of a sync merge, through a road that copies the stale record of a conflict another peer has since closed: no conflict at any peer receiving it. **Mutation:** `.conflicts/` read as a frontier path |
| `REV-NEWEST-SAVE-IN-VIEW` | S14 under `manual`: at the end, at every peer, each write no other descends from is bound at the path or named in the record **that peer's head holds**. Red under 3.21 (10/10 at go) |

**Fold condition:** unchanged (§8).

---

## §11 Amendment 3 — DRAFT 4 (2026-12-16): the merge `EXTENSION-REVISION` carries; nothing displayed is a write; a display that ended is unbound; two histories with no common write go in by §3 `[MUST]` (§3, §4, §5, §6.2, §9.3, §10.1, §10.6, §10.7)

**From the first build.** One kernel built DRAFT 2, with the four readings DRAFT 3 then adopted (§10.1–§10.4), in
process behind its many-peer harness, and reported seven readings where the draft was silent. The build was read
against DRAFT 2 and crossed DRAFT 3. Three readings are already DRAFT 3's or landed text (§11.5), one corrects §10.1
(§11.6), one is not equivalent to §10.6 (§11.5), and two needed a ruling (§11.2, §11.4). The first of those exposed a
hole that §10.7 introduced. Every other section stands, read with §11.7.

### 11.1 The per-file design is the merge (G-16i-0)

**The pairwise merge is superseded as the design `EXTENSION-REVISION` carries.** This proposal goes to its fold
condition (§8) and folds as `EXTENSION-REVISION` 4.0. Measured at the first kernel, 10 runs a scenario, each claim the
scenario names, the 3.21 merge run beside it at the same seeds:

| scenario | 3.21 | this draft (DRAFT 2's model) | versions minted per write, 3.21 → this draft |
|---|---|---|---|
| S5/3, S8, S14 (`keep-both`) | 0/10 each | 0/10 each | 13–21 → 4–6 |
| S5/5 (`keep-both`) | 1/10 (K3 late) | 0/10 | 71 → 11 |
| S14 under `manual` | K5 10/10 | 0/10 | 23 → 5.5 |
| S16 (`manual`, one writer deleting) | K5 3/10 (7/10 in an earlier run) | 0/10 | 29 → 7.3 |

Under `manual` every peer ends showing one of the two writers' newest saves, and holds one record naming both. Each
red met while building was the build's, traced before it was fixed, and §9.2's check found one of them on its first
run.

**Of §8's condition:** one kernel reports the many-peer rows (met, for DRAFT 2's model). **Owed:** that kernel's build
of §10's and this amendment's changes; §7 item 4, the cost in time per going-in and walk depth at S14 and on a long
auto-versioned history; and a second kernel running §8's rows red under their mutations. **3.21 still folds**
(FOLLOWING §25.4). Its three grounds are unchanged by this measurement: both kernels' default builds run it, it removes
3.20's four version-hash reads, and §7 item 4 can still fail.

### 11.2 Nothing displayed is a write `[MUST]` (G-16i-1; correcting §10.7)

§9.1 says what a sync merge reads. **This is its other half: what a peer shows is never read as a write, by a merge, a
commit or a transcription. A write is a binding that a person or a writer changed against what was shown.** §0's
defect was a merge reading a display as a write. §10.7 brought the same reading to the live tree.

**The hole.** §10.7 made *"a change under `.conflicts/{p}` against the base state"* a write to `p`. A record that the
live tree holds and the head no longer binds is such a change. One is left whenever a record's removal from the live
tree has no authority (the first build met it in 2 of 10 S5/3 runs: the revision handler's own grant was refused the
removal, correctly), and whenever a transcription has not yet replaced it. Under §10.7 the next commit then wrote `p`,
and superseded every write in `p`'s frontier: a leftover display decided a conflict.

- **Under `.conflicts/`, only the absence of a record that the base state binds is a write** (to `p`, at the entity
  the version binds at `p`: §4's *accept what is shown*). A record the live tree holds where the base state binds none,
  or binds other bytes, is not a write, is in no version (§10.7: records are computed), and is no conflict.
- **A reader shows the records its head binds.** The live tree's `.conflicts/` is a transcription of them, and can lag.
- **Keeping the live tree in step.** An operation that moves the head binds the head's records under `.conflicts/` and
  unbinds any other there, under that operation's principal: `merge` and `checkout` as §9.5 authorizes their bindings,
  and **`commit` under the caller's capability, or as the peer's own act** (§9.5 gains the row `commit (records)`,
  `{prefix}/.conflicts/{path}`, caller capability). A commit that serves nobody binds nothing (§9.5) and leaves the
  live tree's records as they were, which by the first bullet decides nothing. The revision handler's own grant never
  binds them.
- **In a transcription, a record present under `.conflicts/` is replaced or unbound without the condition** of
  `EXTENSION-REVISION` §4.4.4 invariant (2), since no present record is anyone's write. An absent record where the
  local version binds one is a person's accept and is left alone, as invariant (2) leaves any edit.

### 11.3 A display that ended is unbound `[MUST]` (G-16i-3)

Landed §4.4.4's *absence is not deletion* is about writes: a version that omits a path a write bound says nothing
about it (§10.5). A kept copy and a record are displays, computed from `p`'s frontier and written by nobody. **When the
target's state no longer shows one, the display ended, and the apply unbinds it where the live tree still holds the
local version's entity there**, in one step with that check (FOLLOWING §25.2). A kept copy a person edited is a live
write and stands. Records follow §11.2's last bullet. Keeping an ended display left peers on one head with different
folders at the first build.

### 11.4 Two histories with no common write go in by §3 `[MUST]` (G-16i-7)

§3 needs no common write: each path's frontier is taken over the union of the two histories, and every path the two
bind differently is an open frontier, decided by the rule record like any other. **Whether a standing follow may join
two unrelated histories without a person is a question of consent, not of what the merge computes.** That guard is
backlog B-571, judged once, at a follow's install or first going-in, and it never changes a merge. §5's trigger loses
*"or any merge of two histories with no common write"*: §5 is a merge with a per-call strategy. A peer set whose peers
write before their follows land is joining by §3.

### 11.5 Readings that stand, and one that does not

- **G-16i-4, a later write supersedes only the writes it descends from: stands** (§2.2). Two people save identical
  bytes apart and one then edits before receiving the other's save: an open conflict. Supersession reads ancestry,
  never content, as a version vector does (Syncthing gives this conflict, and so does a three-way merge). A write that
  superseded every write *of an entity* it descends from would make descent read content.
- **G-16i-6, no handler where the frontier holds a delete: stands**, as landed §5.1 says (*a delete against an edit
  never reaches the default three-way*; `deletion_resolution` decides it). In a peer's own resolution (§9.3, §10.2) a
  frontier holding a delete is decided by that peer's own `deletion_resolution`, under §10.1, and never handed to a
  handler.
- **G-16i-2, the marker bound where a cover member binds it: not equivalent to §10.6, which is the rule.** The two
  agree until a frontier decided by `deterministic` loses a member. Cover member `X` holds `{d, e}` (a delete and an
  edit) and `deterministic` shows `e`. Member `Y` holds `e₃`, which descends from `e` and not from `d`. The merged
  frontier is `{d, e₃}`. Where the marker's hash sorts below `e₃`'s, the state is a delete, and no member binds the
  marker. §10.6 binds it, the cover reading binds nothing, and §9.2's check refuses one of the two roots. **The state
  is read from the frontier, never from what the cover's members bind**, which is §11.2 again.

### 11.6 §10.1 overstated the storm (G-16i-5)

§10.1 said two configurations that disagree resolve each other *"every round"*. Under §10.2's dispatch they do not. Two
resolutions of one pair `{a, b}` both descend from `a` and `b`, so their per-path base is `{a, b}`, and no handler is
handed it. The loop ends after one extra round. The kernel that reported the storm corrected its own claim the same
way. **§10.1's rule stands** on two grounds: three concurrent edits, where `P` has met `a` and `b` and `Q` has met `a`
and `c`, give resolutions whose per-path base is `{a}`, so each configuration overrides the other's resolution once;
and its last bullet, which does not depend on the loop: a configuration never overrides a resolution.

### 11.7 Corrections to the body

| where | DRAFT 3 | DRAFT 4 |
|---|---|---|
| **Terms** | — | **display** (§11.2) |
| §4, *accept what is shown* | delete the kept copy, or delete the record | delete the kept copy, or the record the base state binds (§11.2) |
| §5, the trigger | a per-call strategy, or any merge of two histories with no common write | a per-call strategy (§11.4) |
| §5, *Two unrelated histories* | the caller's strategy decides or leaves for review | go in by §3; under a per-call strategy, §5 decides as above (§11.4) |
| §6.2, *joining two unrelated histories* | P-4, explicitly; never a follow's side effect | §3; whether a follow may join is B-571's guard (§11.4) |
| §9.3, *Authority* | merge's bindings | adds `commit (records)` (§11.2) |
| §10.1, *That repeats every round* | every round | once more, then ends; the rule stands (§11.6) |
| §10.6 | — | the state is read from the frontier, never from the cover's bindings (§11.5) |
| §10.7, second bullet | a change under `.conflicts/{p}` is a write to `p` | only the absence of a record the base state binds (§11.2) |
| **Realization** | one optional field on a version | and one row in `EXTENSION-REVISION` §9.5 (§11.2) |

### 11.8 Rows

| row | requirement |
|---|---|
| `REV-LEFTOVER-RECORD-IS-NOT-A-WRITE` | the live tree holds a record at `.conflicts/p` that its head does not bind; a commit of another path: the version writes nothing at `p`, and a concurrent write to `p` arriving later is shown against `p`'s real frontier. **Mutation:** a present record read as a write (§10.7 as DRAFT 3 wrote it): the commit writes `p` |
| `REV-ACCEPT-IS-AN-ABSENCE` | the live tree lacks a record its base state binds: the commit writes `p` at the entity shown, and the conflict closes at every peer receiving it |
| `REV-COMMIT-KEEPS-RECORDS-IN-STEP` | a commit under a caller that closes `p`: the live tree's `.conflicts/p` is unbound under the caller's capability; the same commit serving nobody leaves it bound and binds nothing |
| `REV-DISPLAY-ENDED-UNBOUND` | under `keep-both`, `p` open with a copy shown; a resolution from another peer arrives: at every peer the copy leaves the live tree and the folders are equal on one head; at a peer whose person edited the copy, the copy stays. **Mutation:** *absence is not deletion* applied to a display (K3: one head, different folders) |
| `REV-UNRELATED-HISTORIES-SYNC` | two peers each write `p` and `q` before their follows land: going in by §3, `p` and `q` are each decided by the rule record, with one version hash at both |
| `REV-DELETE-IS-THE-MARKER` (adds) | §11.5's `deterministic` case: the derived root binds the marker at `p` at both kernels, one hash. **Mutation:** the marker bound only where a cover member binds it (`409 derived_mismatch` between the two) |
| `REV-OWN-HANDLERS-DISAGREE-ENDS` (redrawn) | three concurrent edits `a`, `b`, `c` at `p`; `P` meets `a`, `b` and `Q` meets `a`, `c`, each configured to resolve `p` differently: `p` ends open naming the two resolutions, and neither is overridden. **Mutation:** §10.1 removed: a resolution overridden (three resolutions, not two) |

**Fold condition:** §8's, with §11.1's account of what is met.

---

## §12 Amendment 4 — DRAFT 5 (2026-12-16): the cost is carried; a sync merge leaves a path its inputs agree on; a writing version's records are its base state's; a derived version's place in history is its cover `[MUST]` (§2.2, §3, §4, §7, §9.2, §10.7, §11.5; `EXTENSION-REVISION` §3.4, §4.4.6–§4.4.9)

**From the first kernel's build of DRAFT 4 and its cost measurement.** Five readings came back. One confirms the last
condition that could stop the design (§12.1). Two choose between readings the draft left open (§12.2, §12.3). One
corrects this draft's own worked case (§12.6). One is a refusal the build met. Traced, that refusal turned out to be one
case of three, all with the same cause (§12.4). Every other section stands, read with §12.7.

### 12.1 The cost is carried, and what carries it is stated (G-16j-0; §7 item 4)

**Measured at the first kernel**, one going-in at the end of a linear auto-versioned history of 10,000 writes, five
shapes, 3.21's two history walks on the same store as the control (ms):

| shape | 3.21's walks | this draft, a peer that has read the history | this draft, first read | §9.2's check, first read |
|---|---|---|---|---|
| one of 50 files per save | 66 | 0.3 | 18 | 17 |
| a file last written 10,000 versions back | 68 | 23 | 1,070 | 15 |
| one document saved at every version, both heads edit it | 68 | 0.15 | 13 | 16 |
| 20,000 files | 73 | 23 | 371 | 25 |
| two peers following each other; a third peer's save goes in | 31 | 87 | 1,135 | 2,848 |

A first read costs about 0.1 ms a version to learn what it writes and 0.3 ms to check a derived version, once per
version. **§8's cost condition is met.**

**As first built it was not.** Two following peers took 3.9 s per going-in at 3,000 writes, and the process ran out of
8 GB before 10,000. §7 item 4 called the measure that fixed it optional. **So the draft now states the requirement and
the means `[SHOULD]`:**

- **A going-in costs the paths whose cover members differ and the walks below them, never the whole history once per
  path.**
- **The means:** each version's writes are kept by its hash, computed once, from one diff of its tree against its base
  state. A per-path base is found as a merge base is: paint down from the frontier's members, newest first, and stop at
  the first writes every member reaches. Collecting every write below each member is quadratic on a file saved at every
  version. A tree diff costs the change, not the tree.
- **Why a `[SHOULD]` and not a `[MUST]`.** Two kernels that skip it agree on every root. Cost is not visible on the
  wire, so a `[MUST]` would have no conformance check. The row is the kernel's own cost report (§12.5).

**Not claimed:** that a going-in is independent of history length. Two costs stay linear. A frontier walk goes down to
the path's last write (23 ms for a file untouched for 10,000 versions, at a peer that has read the history). And
finding the paths that hold a record reads the first member's tree (about 20 ms at 20,000 files). A kernel may keep each
version's open paths by hash, as it keeps its writes. Neither is a rule.

### 12.2 A sync merge leaves a path its inputs agree on `[MUST]` (G-16j-2; correcting §2.2 and §11.5)

**§3 step 2's shortcut is the rule, and the reason is not cost.** Where every member of the cover binds one entity at
`p`, and none binds a record at `.conflicts/{p}`, **the state at `p` is that binding**, and no frontier is read. §2.2's
frontier is read only where the members differ at `p`, or one of them binds a record for it.

- **Why.** A writing version with one parent carries its parent's tree as its base state (§2.1), so a decision with no
  record (`preserve-on-conflict`, `deterministic`, a field merge that resolved) is carried forward by every commit on top
  of it. A cover with that one member *is* that version (§3 step 3). If a cover with two agreeing members re-read the
  frontier, a write **elsewhere**, which only adds a member, would change `p`. With the rule record changed in between,
  it would delete a file that every version being merged shows and that nobody touched. **A sync merge never changes
  what all its inputs show.**
- **What a rule change does.** A rule record decides the frontiers that are open when it is read: where the members
  differ, or a record is held. A decision taken without a record stands under a later rule until someone writes `p`. A
  person who wants it redone saves the file.
- **This reads no display as a write.** §11.2 forbids treating what a peer shows as a decision. Here nothing is decided.
  Where every input binds one entity, the merge keeps it. §11.5's last sentence now reads: *the state is read from the
  frontier wherever the cover's members differ, never from what one member binds*. G-16i-2's case is one where they differ.
- **Determinism is unchanged.** The members, their bindings and their records are a function of the cover, so two
  peers holding the same writes still mint one version.

### 12.3 A writing version's records are its base state's, less the units it writes `[MUST]` (G-16j-3; restoring §4, correcting §10.7)

§10.7 made §4's writer rule a `[SHOULD]`, because the merge never reads a writing version's records. §11.2 then had a
reader show *"the records its head binds"*, so a stale record in a writing head is a conflict shown to nobody's cause at
every peer that fast-forwards to it. **§4's rule is `[MUST]` again, stated as one equation:** a writing version binds
under `.conflicts/` exactly what its base state binds there, less the record of every unit (§4) it writes.

- **Both kernels asked for it, and the second gave the stronger reason.** Under a `[SHOULD]` the bytes depend on the
  kernel. Two kernels writing one change over one base mint two versions whenever one drops a stale record and the
  other does not, and a third peer fast-forwarding to either shows different conflicts. §10.7's argument is untouched:
  the merge still computes records and never reads them as a frontier path, so a writer that gets this wrong still
  decides nothing. The `[MUST]` fixes what a reader shows.

- **The writer's trap** (the first kernel's): when the live tree holds a record with other bytes than the base state's,
  the writer binds the **base state's** record. Dropping it would be the absence §11.2 reads as an accept, and the
  version would close a conflict nobody saw.
- **Checked as derived versions are.** §9.2's check gains this: before going in to a version whose history holds a
  writing version it has not checked, a peer compares that version's `.conflicts/` with its base state's, less its
  written units. **A difference answers `409 derived_mismatch`**, naming the version and the first differing path under
  `.conflicts/` in byte order. One code covers both cases: *a part of a version that is computed does not recompute.* The check
  reads the diff §12.1 already keeps, so it costs nothing more.

### 12.4 A derived version's place in history is its cover `[MUST]` (G-16j-4, and two more sites with the same cause)

**The cause.** A derived version's parents are its cover (§10.4), so when a peer goes in twice, `D1 = {A, B}` and then
`D2 = {A, B, C}`, **`D1` is not an ancestor of `D2`.** That is what makes one cover one version, and it stays. But
`EXTENSION-REVISION` places a head in history by ancestry wherever it compares or locates one, on the pairwise merge's
promise that a new head descends from the old. A derived head breaks that promise every time a peer goes in twice with
no commit between. **A derived version's place in history is its cover: `v` is at or behind `h` when every member of
`v`'s cover is `h` or an ancestor of `h`.** A writing version's cover is itself, so for writing versions this is
ancestry, unchanged.

**The sites, enumerated by subject** (every operation that compares a version with a head, or names one as a position;
`EXTENSION-REVISION` §3–§4 read for it):

| site | as landed | the failure | now |
|---|---|---|---|
| `fetch-entities` admission (§4.4.7 step 2) | a snapshot is admitted as the root of a version a reference reaches | a follower reads `D1`, the remote goes in again, `D1` is reached by nothing, and the follower's fetch is `404 snapshot_not_found`, its pull `502 remote_refused`. Measured: 0 refusals under 3.21, 34 in three S8 runs here, every first pull | **a receiver never fetches a derived version's tree: it computes it from its parents**, which is §9.2's check, made when the version is fetched instead of when it goes in. A follow admits a derived version by computing it, then moves the remote pointer. A writing version stays reachable from every later head, so every snapshot a receiver asks for stays admitted |
| `fetch` `since` (§4.4.6, §4.4.8 *Where to start*) | one version; one the responder cannot place is ignored, and the walk runs from the start | a pull passes its remote pointer, a derived head the remote has since replaced, so **every pull is served the whole history.** No error, so nothing reports it. Read in the first kernel's `handleFetch`, not yet counted | **`since` is a list** (`array_of system/hash`). Behind it is behind any member. A pull passes its remote pointer's cover, which is the pointer itself when that is a writing version. A member the responder cannot place is dropped alone |
| relationship (§3.4), read by `merge`'s fast-forward and by `push` (§4.4.9) | `ahead` and `behind` by ancestry | a remote at `D1` is `diverged` from a pusher at `D2`, which holds everything `D1` holds. `push` refuses a diverged remote, and pulling first changes nothing, since going in to `D1` from `D2` mints `D2` again. **No push to that remote ever succeeds** | `behind`, `ahead` and `in_sync` by cover: local is behind remote when local is at or behind remote. `push` then fast-forwards the remote. A follower fast-forwards where it would otherwise recompute the same version |

**Checked, and unaffected:** a `fetch` page's `frontier` (it names versions that a served version declares as parents,
and a replaced derived head has no child, since a commit on top of it keeps it reached); kept versions (a kept version
is a reference); `log` and `find-ancestor` (queries over the history, where a replaced derived head is outside it, as
any unreferenced version is). A replaced derived head is reached by nothing, so it is collected. That is by design: it
is a function of versions that are kept.

**The one case left to a retry.** A version §10.3 leaves unchecked, whose parents lie beyond a shallow boundary, cannot
be computed, so its tree is fetched. A pull refused `404 snapshot_not_found` for such a tree re-reads the remote's head
and fetches again, **at most three times**, then answers as today. *Not claimed:* that a shallow follower keeps up with
a remote that goes in faster than one round trip.

**Not taken, and why.** *Retry every refused pull* leaves the race in place and makes it likelier as going in gets
faster: the first kernel saw it rise from 1 run in 10 to 10 in 10 after the cost work. *Admit a derived version whose
cover a reference reaches* asks the responder to find a version nothing names, which it may already have collected.
*Keep the last few heads as references* is state that grows and is cleaned up, and its window is a guess.

### 12.5 Rows

| row | requirement |
|---|---|
| `REV-PULL-RACES-GOING-IN` | `F` reads `P`'s head `D1`; `P` goes in again before `F` fetches. `F`'s pull completes, no `fetch-entities` request names `D1`'s root, and `F`'s remote pointer is `D1`. **Mutation:** a derived tree fetched (S8's first pull `502 remote_refused`) |
| `REV-SINCE-IS-A-COVER` | `F`'s pointer is `D1`; `P` goes in to `D2`, then commits once. `F`'s next pull is served no version under `D1`'s cover: only `D2`, the commit, and the history `C` brought. **Mutation:** `since` as the pointer alone (the whole history served) |
| `REV-PUSH-OVER-A-DERIVED-HEAD` | remote at `D1`, local at `D2` covering `D1`'s writes: `push` answers `pushed` and the remote fast-forwards. **Mutation:** relationship by ancestry (`diverged`, and still `diverged` after a pull) |
| `REV-SHALLOW-REREAD` | a depth-1 follower whose remote replaces its derived head between `fetch` and `fetch-entities`: the pull re-reads and completes. Refused four times running, it answers `502 remote_refused` |
| `REV-AGREED-PATH-STANDS` | an edit against a delete at `p` under `preserve-on-conflict` (the edit, no record); the rule record changes to `deletion-wins`; a concurrent write to `q` makes a two-member cover: `p` keeps the edit at every peer. A later write to `p`, concurrent with a delete, is decided under the new rule. **Mutation:** the frontier read where the members agree (`p` deleted) |
| `REV-WRITER-RECORDS` | a writing version binding a record its base state does not, or binding none where it wrote no unit and the base binds one: `409 derived_mismatch` naming the version and the path. A writer whose live tree holds other bytes at a record binds the base state's. **Mutation:** the writer drops the record (the conflict closes at every peer) |
| `REV-DELETE-IS-THE-MARKER` (redrawn; §12.6) | under `keep-both`, `p` open with `B`'s copy beside it; a commit elsewhere carries the copy; `B`'s writer then saves `p`. Going in, the copy is a display that ended: the root binds nothing there, at both kernels, one hash. **Mutation:** the marker bound where a writing member binds the path (`409 derived_mismatch` between the two) |
| `REV-COST` | the kernel's own report, not a cross-kernel row: §12.1's five shapes at 10,000 writes, with the time per going-in at a peer that has read the history and at a first read, and 3.21's walks beside. **And** a differential: the kept writes and the painted base give the same root and the same per-path bases as the uncomputed walk, at every version of random many-peer histories. **Mutation:** either measure broken (a root differs) |

### 12.6 §11.5's worked case was ours, and wrong

§11.5 gave a `deterministic` case to separate G-16i-2 from §10.6. It described G-16i-2 as *"the marker bound where a
cover member binds it"*. The kernel had built *"where a writing member binds the path at all"*. In §11.5's case `Y`
binds `e₃` at `p`, so that build bound the marker too, and the row could not tell the two apart. **§10.6 stands.** The
case that separates them is an ended display that a writing member carries (§12.5's redrawn row), and the mutation is
the reading the kernel actually built.

### 12.7 Corrections to the body

| where | DRAFT 4 | DRAFT 5 |
|---|---|---|
| §2.2, *The state at `p`* | a function of the frontier alone | where every cover member binds one entity and none a record for `p`, that binding; elsewhere, the frontier (§12.2) |
| §3 step 2 | a path the members agree on needs no walk | the state at such a path is what they bind: a rule, not a shortcut (§12.2) |
| §4, the writer's record | `[SHOULD]` (§10.7) | `[MUST]`: base state's records, less the units written; checked (§12.3) |
| §7 item 4 | the cache is a *may*; cost to be measured | measured and carried; the bound and its means `[SHOULD]` (§12.1) |
| §9.2, *Checking* | derived versions | and a writing version's records (§12.3); and a receiver computes a derived tree, never fetches it (§12.4) |
| §10.7, third bullet | the writer's record `[SHOULD]` | `[MUST]` (§12.3) |
| §11.5, G-16i-2's case and last sentence | read the frontier, never the members' bindings | the frontier wherever the members differ (§12.2); the separating case is §12.6's |
| **Target** | — | adds `EXTENSION-REVISION` §3.4 (relationship), §4.4.6 and §4.4.8 (`since`), §4.4.7 (admission), §4.4.9 (`push`) |
| **Realization** | one optional field on a version; one §9.5 row | and **`fetch-params.since` becomes a list** (§12.4). No new operation, code or type |

**Fold condition** (§8, §11.1), as of this amendment: one kernel reports the many-peer rows (**met**, DRAFT 2's model;
**re-run owed on DRAFT 5**); the cost is measured and carried (**met**, §12.1); a second kernel runs §8's rows red
under their mutations (**owed**).

## §13 Amendment 5 — DRAFT 6 (2026-12-17): a receiver computes in order, and a read it cannot make is no answer; in a version the accept is the marker; the many-peer condition waits on one red run `[MUST]` (§9.2, §11.2, §12.1, §12.4, §12.7)

**From the first kernel's build of DRAFT 5** and its count of the `since` effect. The design held. Two rules the text
left unstated were found by a build bug (§13.1). One reading is confirmed (§13.2). One site turned out to be in the
landed text already (§13.3). And one run stands unexplained (§13.4).

### 13.1 A receiver computes in order, and a read it cannot make is no answer `[MUST]` (G-16l-1; §12.4 site 1, §9.2, §12.1)

**What the build met.** It computed the derived versions of a transfer head first. A writing version `W` above an older
derived version `D` reads `D`'s tree as its base state (§2.1). Read before `D` was computed, `D`'s trie mostly resolved,
because most nodes are shared with `W`'s fetched tree. `D`'s **record** did not resolve, because a record is computed
and never fetched (§10.7). The walk read that miss as *no record*, kept the wrong write set under `W`'s hash, and minted
a derived version every other peer refused. The same walk read a rule record it did not hold as the default rule.

- **In order.** A receiver computes a derived version before it reads any version whose base state that version is.
  Oldest first, by generation, satisfies this. `fetch` already returns versions in topological order (§4.4.6).
- **A read the computation cannot make is no answer.** A computation of a derived tree, a write set, a version's records
  (§12.3) or §9.2's check that reaches an entity it does not hold **never reads it as absent**: not as no record, not as
  the default rule, not as *no merge* for a field merge or keep-both. The operation answers **`502 incomplete_walk`**,
  `missing_hash` the entity and `declared_by` the version being computed, the code §4.4.8 already uses for a walk that
  cannot complete. Where the entity lies beyond a shallow boundary, §10.3 applies instead.
- **A kept result is kept only from a complete read.** §12.1's means keep each version's writes by its hash. A write set
  computed on a read that failed is not a result, and is never kept: a hash-keyed store keeps a wrong answer forever.

Each rule needs the other. Without the second, the first fails silently whenever any other path leaves an entity
unheld. Without the first, the second turns a correct computation into a refused pull.

### 13.2 In a version, the accept is the marker; an omitted record is no opinion (G-16l-2; correcting §11.2)

**Confirmed as the first kernel read it.** §11.2's first bullet spoke of the live tree: there, a record the person
removed is the accept. A commit carries that accept into the version as **the marker at `.conflicts/{p}`**, as it carries
every delete (§10.5). **In a version, an omitted record is no opinion**, so a writing version that omits a record its
base state binds, where it wrote no unit, fails §12.3's equation and is refused `409 derived_mismatch`.
§11.2's first bullet now opens: *In the live tree, under `.conflicts/`, only the absence of a record that the base
state binds is a write; a commit binds it in the version as the marker (§10.5).*

### 13.3 §12.4's rule is stated over every version whose parents are its cover (G-16k-1)

The first kernel counted site 2 (§12.4) and found it in **landed 3.20 too**: a cross-link's parents are the content
versions under it, so a cross-link is placed by its cover in the same way a derived version is. Under 3.21, S8 dropped a
`since` on 24–33% of first pages, which carried 73–83% of all versions served, with no error. **Nothing was lost**: a
dropped `since` re-serves versions the follower already holds. **Sites 2 and 3 land first for cross-links, as FOLLOWING
§26, folded with 3.21.** This draft keeps them for derived versions, which include the cross-link once it folds (P-2).
Site 1 is this draft's alone, since a cross-link's root is the root of each of its parents and is always admitted.

### 13.4 The many-peer condition waits on one red run (G-16l-0, G-16l-4; §8, §12.7)

The first kernel reported 0 red in 60 runs on DRAFT 5 with no harness retry, at idle. **One other full run on the same
build had four K5 reds (lost writes, under `manual`) and one K4, with nothing refused**, and 300 runs since have not
reproduced them. **A lost write is the failure this design exists to end. The condition is not met while that run is
unexplained.** It is met when the run is attributed to something other than this draft, or the defect it shows is found
and fixed with a row.

### 13.5 Rows

| row | requirement |
|---|---|
| `REV-DERIVED-IN-ORDER` | one transfer carries a writing version `W` above an older derived version `D` that holds an open record. The receiver admits both, and both recompute at every peer. **Mutation:** compute the head first (`W`'s write set misses `D`'s record; `409 derived_mismatch` at the other peers) |
| `REV-MISSING-READ-IS-NO-ANSWER` | a computation reaches a record and a rule record that the receiver does not hold: `502 incomplete_walk` naming the entity, and nothing is admitted or kept. **Mutation:** a miss read as absent (no record; the default rule) |

`REV-SINCE-IS-A-COVER` and `REV-PUSH-OVER-A-DERIVED-HEAD` stand for derived versions. Their cross-link forms are
FOLLOWING §26.4.

### 13.6 Corrections to the body

| where | DRAFT 5 | DRAFT 6 |
|---|---|---|
| §9.2, *Checking*, and §12.4 site 1 | a receiver computes a derived tree | in order, and a read it cannot make answers `502 incomplete_walk` (§13.1) |
| §11.2, first bullet | the absence of a record is the accept | in the live tree; in a version the accept is the marker (§13.2) |
| §12.1, *The means* | writes kept by hash | kept only from a complete read (§13.1) |
| §12.4, sites 2 and 3 | derived versions | and cross-links, landed first as FOLLOWING §26 (§13.3) |
| **Fold condition** | many-peer rows: re-run owed on DRAFT 5 | 0/60 at idle; **open on one unexplained run** (§13.4) |

**Fold condition** (§8, §11.1), as of this amendment: one kernel reports the many-peer rows (**open**, §13.4); the cost is
measured and carried (**met**, §12.1); a second kernel runs §8's rows red under their mutations (**owed**).

## §14 Amendment 6 — DRAFT 7 (2026-12-17): the red run is the harness's; `declared_by` is the node that declares; a version's place is §3.4's definition; the scope stays; the second kernel is the condition `[MUST]` (§7, §13.1, §13.3, §13.4)

**From the first kernel's answer to §13.4** (G-17a-0, -2, -5, -6), and a reading of the red run's own trace. One
condition is met (§14.1), one field gets the meaning it already has (§14.2), one rule now has a home in the landed text
(§14.3), and the scope is ruled (§14.5).

### 14.1 The red run is attributed to the harness, and §13.4 is met (G-17a-0)

**The checker.** In the build the red run used, the harness marked a write superseded only when a later put or delete
replaced it **in the binding that write's parent version showed**. Under `manual`, a write made while a conflict record
is open supersedes **every** write the record names, because it descends from each of them (§2.2). So the checker read
a correct resolution as the loss of every recorded side that was not the one shown.

**The trace** (S16, seed 900000, the one the report printed in full). `p0` wrote `fd62787b…` at .273; `p2` wrote
`70c891e9…` at .272, from a version that did not hold `p0`'s. Every peer that held both showed `70c891e9…` (`p0` at .300,
`p3` at .304): one order at the path, as §2.3 requires. So when `p2` took in `p0`'s write, its merge changed only
`.conflicts/shared/s0.txt` and left **no line in the trace**, which followed `shared/s0.txt`. `p2`'s put and its delete
were **31 ms** apart, against 1.8 and 2.3 ms for its two other pairs in the same run, and merges landed at `p1` and `p3`
inside that window. Then `p2`'s delete resolved both writes. The checker marked only `70c891e9…` superseded, and printed
*"p0 does not hold p0's round-5 write"*: that line, verbatim. The 31 ms also says why this run: other work on the host
slowed the process, which opened the window; at idle, `p2`'s put-then-delete is too quick for a merge to land between.

- **Three of the four K5s have this shape** (`shared/s0.txt`, ending in `p2`'s deletes). The fourth's trace was not kept.
- **The other lead is excluded:** the harness's peers run inside the one test binary, compiled once at start, and the
  older source was on disk for 1.5 s, 32 s after that; 0 of 30 runs with that source reproduce it.
- **Not proven:** the trace did not follow the record path, so it cannot show `p2`'s merge directly. Since the red run,
  0 K5 in 687 runs, 357 of them under load. The checker now applies §2.2's rule, and on any K5 it prints the path's whole
  history at the peers concerned.

**Ruled: attributed to the harness. §13.4 is met.** The evidence is positive: a demonstrated defect in the checker that
produces exactly this report, a trace consistent with it at every line, and a timing that says why it happened in that
run. **A K5 at any kernel from here reopens §13.4 and is read before anything else.**

### 14.2 `declared_by` is the node that declares the entity (G-17a-2; corrects §13.1)

`EXTENSION-TREE` §3.8 R3 gives `declared_by` one meaning: **the hash of the node that holds the dangling link.** §13.1's
*"the version being computed"* declares nothing (it is what the computation is making), and the first kernel's reading,
*the root of the tree being read*, is a step above the node. **§13.1 now reads:** `missing_hash` the entity and
`declared_by` the trie node that names it. One field, one meaning, wherever `incomplete_walk` is answered.
`REV-MISSING-READ-IS-NO-ANSWER` checks it.

### 14.3 A version's place is §3.4's definition, read over every version whose parents are its cover (G-17a-5)

`EXTENSION-REVISION` 3.21 §3.4 states, as a definition and not as a list of sites, that **a version's place in history
is the content versions under it**, for cross-links. A derived version's parents are its cover (§10.4) and its root is
its own, so it is not a cross-link by §3.4's test. **This proposal widens §3.4's test** to every version whose parents
are its cover. §12.4's three sites and §13.3 then follow from §3.4 with no site named.

**Why a definition and not a list.** Seven readers of a version's parents met this cause, and three rounds of listing
them by hand missed some. **The fold condition asks each kernel for a check over its readers, not a list:** every
function that reads a version's parents is classified for how it places a set, and a new reader fails the build until
it is. A kernel reports the check and shows it failing on an unclassified reader.

### 14.4 Admission is decided once per operation (G-17a-4)

A pull's merge refused the version its own transfer had admitted, because a concurrent operation moved a reference
between the two checks. **The rule is right, and it is the core's**: what an operation admitted (received, computed from
what it admitted, or readable when it first relied on it) stays admitted for the rest of that operation. It is stated
narrowly, over admission by reachability. **A revoked capability still passes no later check**, as the core already
says. It goes to the core as its own proposal. This draft's receiver computes derived trees under it: a tree computed
from admitted parents is admitted, as the core's *supplied* already says.

### 14.5 The scope stays: moves and declared units are out (G-17a-6)

**Ruled by the owner, 2026-12-17.** `EXTENSION-REVISION` stays the layer that keeps a folder or a repository current
across peers, as its §1.1 writes it. It is not made the replication layer for all application data now.

- **Moves** (§7 item 1) stay out. A move is a delete and a write: a concurrent edit at the old path survives there.
  Nothing is lost.
- **Declared multi-path units** (paths that must change together, decided as one) stay out. Each path is decided by
  its own writes, so a merge can combine paths no single writer held together, as git's merge can. An application
  that needs such a unit keeps one writer for it.
- **What makes deferring safe:** every save stays in the history (§2), so what each peer wrote can always be read back,
  even where a combination is not coherent for an application's own meaning. A tool built later reads that history;
  it changes no rule here.

Both are recorded as deferred, not opened. Finishing this design comes first.

### 14.6 The fold condition

| condition | state |
|---|---|
| one kernel reports §8's many-peer rows | **met** (§14.1) |
| the cost is measured and carried | **met** (§12.1) |
| **a second kernel** runs §8's rows, as amended through §13.5, red under their mutations | **owed** |
| **the second kernel's own many-peer harness** reports K5 at S14/`manual` and S16, and K3 at S5/5 and S8 | **owed** |
| each kernel reports the check over its parent readers (§14.3) | **owed** at the second; the first has it |

**Why the second kernel's own harness.** A lost write is the failure this design exists to end. Every K5 so far, red or
green, was measured by one harness, and that harness's checker has been wrong twice (K4's head read by ancestry, K5's
supersession). One oracle cannot tell *the peer is wrong* from *the oracle is wrong*. A second harness, built to §2.2's
supersession rule and §2.3's display from the text, is the independent measurement.

### 14.7 Corrections to the body

| where | DRAFT 6 | DRAFT 7 |
|---|---|---|
| §13.1, *A read the computation cannot make* | `declared_by` the version being computed | the trie node that names the entity (§14.2) |
| §13.3, §12.4 | sites listed | follows from `EXTENSION-REVISION` §3.4's definition, widened to every version whose parents are its cover (§14.3) |
| §13.4 | open on one unexplained run | **met**: attributed to the harness (§14.1) |
| §7 item 1 | moves open | **deferred** by the owner's ruling, with declared units (§14.5) |
| **Fold condition** | many-peer open; second kernel owed | §14.6 |

## §15 Amendment 7 — DRAFT 8 (2026-12-17): a path is decided by the members that hold its whole frontier; under `.conflicts/` a marker is no record and is carried; a member-only write holds what its version shows at `p` `[MUST]` (§2.1, §12.2, §12.3, §13.2)

**From the second kernel's build of DRAFT 7, and the first kernel's reading of the second kernel's harness.** One rule
is widened, because its stated reason did not hold (§15.1). Three readings the text left open are ruled (§15.2, §15.3).
One addition was withdrawn the same day (§15.4). `since` is corrected in the landed text's own track
(FOLLOWING §28), and §12.4's `since` row is read with it.

### 15.1 A path is decided by the cover members that hold its whole frontier `[MUST]` (R-17a-2; corrects §12.2)

**The hole.** `p`'s frontier is `{d, e}`, a delete and an edit. Under `preserve-on-conflict` the derived version binds
`e` with no record, and commits on top carry it; call one of them `X`. The rule record then changes to `deletion-wins`.
A peer that last synced before `d` and `e` commits elsewhere, as `Z`. The cover is `{X, Z}`. At `p`, `X` binds `e` and
`Z` binds the older `o`, so the members differ, §12.2 reads the frontier `{d, e}` under `deletion-wins`, and `e` is
deleted at every peer, with no record, and nobody wrote `p`. The pairwise merge keeps `e` here, since only `X`'s side
changed `p` against their base.

**§12.2's reason did not hold.** It reads *"a sync merge never changes what all its inputs show"*. `Z` is an input, but
it is only behind at `p`: it holds `o`, which both frontier writes descend from, and so it shows nothing a person
decided. The member that holds the whole frontier did decide, under the rule of its day.

**The rule.** A member's **own frontier** at `p` is `p`'s frontier under that member alone. The **deciding members** at `p`
are the members whose own frontier at `p` is the cover's frontier at `p`, or every member where none is. **Where every
deciding member binds one entity at `p`, and none binds a record at `.conflicts/{p}`, the state at `p` is that
binding.** Elsewhere the frontier is read (§2.2).

- **It widens §12.2 and narrows nothing.** Where every member agrees, every deciding member agrees. A walk is still
  needed only where the members differ, and the cover's frontier is computed from the members' own frontiers anyway.
- **Where deciding members disagree,** two peers decided one frontier differently (the rule changed concurrently at
  two peers), and the rule read decides, as before.
- **Determinism is unchanged.** Each member's own frontier is a function of its history, so the deciding members are a
  function of the cover.
- §12.2's sentence reads: *"A decision a writing version carries without a record stands under a later rule until
  someone writes `p`, or a member holding the same frontier carries a different one."*

### 15.2 Under `.conflicts/`, a marker is no record, and a writing version carries it `[MUST]` (R-17a-3; completes §12.3 and §13.2)

§12.3's equation is byte-exact only if what a version binds at `.conflicts/{p}` is said in every case. Two cases were not.

- **In the equation, a marker binds no record.** So the version that accepts (§13.2) meets *"less the record"*.
- **A writing version that writes a unit whose record its base state binds** binds the marker at `.conflicts/{p}`,
  whichever member of the unit it wrote. §13.2's accept is one case of this. So is an edit at `p` itself.
- **A writing version carries every marker its base state binds under `.conflicts/`,** as `EXTENSION-REVISION` §6.1
  carries any marker. §10.7's first bullet (*"the base state carries the computed records"*) is about records.
- **A derived root binds under `.conflicts/` only the records it computes** (§10.7, §11.3), so it binds no marker there.
- **§12.3's check compares a marker as a binding.** A check that reads a marker and an absence as one value accepts two
  byte strings for one change, and §12.3 is a `[MUST]` to prevent exactly that.

### 15.3 A member-only write holds what its version shows at `p` (G-17c-2; reads §2.1 with §10.5 and §10.7)

§2.1 makes a write to any member of `p`'s unit a write to `p`. §10.7 gives it *"the entity the version binds at `p`"*.
§10.5 says a version that omits a path its base state binds writes nothing there. Read together: **where a version
writes only a member of `p`'s unit and omits `p`, the write's entity at `p` is its base state's binding at `p`.** The
accept holds what was shown (§4). Where neither the version nor its base state binds `p`, the version wrote no unit,
since a record or kept copy exists only for a path whose frontier was open.

A conformant writer does not omit `p` where its base binds it (`EXTENSION-REVISION` §6.1). This reading says what a
checker counts, so that a kernel that drops `p` in the version that touched its copy shows as a lost write, never as a
held one.

**For checkers, the multi-parent case.** A version with several parents writes wherever it differs from the sync merge
of its parents (§2.1). A sync merge's version differs nowhere. A merge a person asks for (§5) is a writing version with
several parents, and its decisions are writes. A checker that gives every multi-parent version no writes reads the side
such a merge overrides as lost.

### 15.4 Withdrawn the same day (R-17c-1)

DRAFT 8 added a computed *set aside* list and a `EXTENSION-REVISION` §8.6 retention floor for it. **Withdrawn by the
owner, 2026-12-17: the remark it came from was offhand, and the system already holds the answer.** Every save is a
version, every version is retained unless a peer chooses a bound (§8.6 defaults to none), and every entity is in the
content store. A file that leaves the tree is recovered from the version that held it. How a person finds that version
is a host's interface, not a rule here. R-17c-1 is declined, with no row and no change to §8.6.

### 15.5 Rows

| row | requirement |
|---|---|
| `REV-AGREED-PATH-STANDS`, the stale-member arm | as §12.5, with the `q`-writer last synced before `d` and `e`: `p` keeps `e` at every peer. **Mutation:** §12.2 as DRAFT 7 (the members differ, the frontier is read, `p` is deleted) |
| `REV-WRITER-RECORDS`, the marker arms | a version accepts by removing the record: it binds the marker at `.conflicts/{p}`. A commit elsewhere on top of it binds the marker there too. **Mutation:** the marker omitted in either (`409 derived_mismatch` at the peer that checks) |

### 15.6 The fold condition, as of this amendment

| condition | state |
|---|---|
| one kernel reports §8's many-peer rows | **met** (§14.1) |
| the cost is measured and carried | **met** (§12.1) |
| a second kernel runs §8's rows, as amended through §15.5, red under their mutations | **in progress** |
| the second kernel's own many-peer harness reports K5 at S14/`manual` and S16, and K3 at S5/5 and S8 | **reported, not yet received**: 0 of 10 at each, with 3.21 as the control at 10 of 10 K5 at S14/`manual` and S16. Its checker was read against §2.1–§2.3 by the first kernel and holds; §15.3 applies to it before §5 is harnessed |
| each kernel reports the check over its parent readers (§14.3) | **met** at both, by their reports |

### 15.7 Corrections to the body

| where | DRAFT 7 | DRAFT 8 |
|---|---|---|
| §12.2, the rule | where every member binds one entity and none a record | where every **deciding** member does (§15.1) |
| §12.2, *What a rule change does* | a decision stands until someone writes `p` | … or a member holding the same frontier carries a different one (§15.1) |
| §12.3 | *less the record of every unit it writes* | and binds the marker there for such a unit; carries every marker its base binds under `.conflicts/`; a marker is no record (§15.2) |
| §12.4, the `fetch` `since` row | behind `since` is behind any member | by ancestry, and a version asked for in `frontier` is served (FOLLOWING §28.1, §28.2) |

## §16 Amendment 8 — DRAFT 9 (2026-12-17): a merge that leaves a conflict open says so; §15.1 is read by reachability; §5 is stated as built; the second kernel's harness is received `[MUST]` (§3, §5, §8, §12.1, §15.1, §15.6)

**From the second kernel's batch review of DRAFT 7 and 8 (R-17f-3), its build of §5, and the first kernel's wire score
of the second kernel's build (G-17h-1).** Every reading below is the second kernel's recommendation, checked here
against the draft's own text. None is taken because a kernel built it.

### 16.1 A merge that leaves a conflict open answers `merged_with_conflicts` `[MUST]` (G-17h-1; reads §3 step 4)

§3 step 4 names the success word. It does not replace `EXTENSION-REVISION` §4.4.4's, and nothing in this draft says it
does. **A merge whose version holds a conflict open at a path it computes** (one where the cover's members differ, §3
step 2) **answers `merged_with_conflicts`, naming those paths in `conflicts`; otherwise `merged`.** A dry run answers
`would_conflict` or `would_merge` by the same test. This holds for the sync merge and for §5.

- **Why.** The word is what a caller reads to decide whether to show a conflict, and a caller built on §4.4.4 reads it
  so. Under this draft the word is a function of the cover, as the version is, so two peers minting one version
  answer one word.
- **A conflict the merge does not compute is not counted.** Where every member binds the same record, the conflict
  is inherited, and the merge reports nothing new about it. A caller that wants every open conflict reads
  `.conflicts/`.

### 16.2 §15.1, read by reachability `[MUST]` (R-17f-3 §3.3; restates §15.1, same set)

**The deciding members at `p` are the members that hold every write in `p`'s frontier, or every member where none
does.** This is §15.1's set. A member's own frontier at `p` is the cover's frontier `f` exactly when the member holds
every write in `f`. If it holds them all, each is maximal in the union of the members' writes and so maximal for the
member, and any other write it holds lies below one of them. If its frontier is `f`, it holds `f`.

**The difference is cost, and at a shallow boundary it is an answer.** Computing each member's own frontier walks
below `f` for a member that is only behind at `p`, and so can meet a boundary that `f` alone does not need. The first
build of §15.1 at the second kernel answered `409 shallow_history` on `REV-SHALLOW-RELATION-3` for that reason.
Reachability from `f` reads nothing below it.

### 16.3 What a kernel keeps by hash, it holds (R-17f-3 §3.2; adds to §12.1's means) `[MUST]`

A tree computed on a walk and stored by nobody (the base state of a merge a person asks for, the sync merge of its
parents) **is recomputed where it is needed and never named by a kept hash alone.** A kernel that keeps a computed tree
by hash holds its bytes. Otherwise a later operation reads a root nobody stored and answers that it is incomplete.
Before §5, no per-file version had several parents and no mark, so no earlier shape reached this.

**And for the rows (§8):** a row for any road that mints a version has a third peer pull what it minted. A commit that
bound a marker nothing stored passed six rows at its own peer, and every pull of it was `502 incomplete_walk`.

### 16.4 §5, stated as built `[MUST]` (R-17f-3 §3.5, the four `PF-ASKED-*`)

- **`source-wins` / `target-wins` take one side's frontier writes where they bind one entity** (the marker for a
  delete). Where that side holds none, or several entities, the conflict stays open. A side's writes are those
  reachable from its head and not from the other's (`PF-ASKED-SIDE`).
- **Sides are read by reachability whatever `merge_order` says** (`PF-ASKED-ORDER`). A merge a person asks for is that
  person's write, not a version two peers must mint alike.
- **Any other per-call value outranks the rule record's at the paths left open, and decides only where the rule with
  that value in it decides without a record.** Elsewhere the conflict stays open. **A per-call value never reaches a
  path the sync merge decided**: a caller built on 3.21's per-call strategy should expect it there and will not see it
  (`PF-ASKED-OTHER-VALUES`). A per-call `keep-both` decides nothing new. This draft gives it no other meaning.
- **A decision is a write.** Its version is writing, its parents are the cover, it binds the marker at the decided
  record (§15.2), and **the decided unit's kept copies end with it**: they are unbound (§11.3, `PF-ASKED-COPIES`). A
  decision that keeps what the sync merge already showed is a write too, since it closes the record.
- **Nothing decided, no version.** The answer is the sync merge's.

### 16.5 Four readings of the body (R-17f-3 §3.5)

| reading | ruled |
|---|---|
| `PF-RECORD-SHAPE` | §4's record is `{path, frontier: [{version, entity?}], shown?}`, `frontier` sorted by version, `entity` absent for a delete, `shown` absent where `p` binds nothing. It gets a `system/revision/conflict` type block at the fold |
| `PF-DERIVED-FALSE` | a `derived` member whose value is not `true` is a mismatch (§9.2): `409 derived_mismatch`. A mark has one value |
| `PF-COPY-OVER-A-WRITE` | where a kept copy's name is also a path some write binds, the path's own state binds there. The display binds a copy only where that state is unbound and is not a delete (§11.2: nothing displayed is a write) |
| `PF-MISMATCH-PATH` | §9.2 names the first differing path where the receiver holds the claimed tree, and otherwise names the version alone. A receiver does not fetch to name a path |

### 16.6 Three rows, read as the kernels drive them (R-17f-3 §3.4)

- **`REV-SINCE-IS-A-COVER`:** its mutation reads *"no `since` (the whole history served)"*. Under `fetch`'s `since` by
  ancestry (`EXTENSION-REVISION` 3.22), *the pointer alone* excludes the same versions as the cover, so it no longer
  discriminates.
- **`REV-PUSH-OVER-A-DERIVED-HEAD`** is driven where `push` is served. A kernel that answers `501` to `push` is not
  short a row.
- **`REV-PRESERVE-ON-CONFLICT`:** *"under `manual`"* reads *under the rule record `manual` with
  `three-way-fallthrough`*.

### 16.7 The fold condition, as of this amendment

| condition | state |
|---|---|
| one kernel reports §8's many-peer rows | **met** (§14.1); DRAFT 8 holds there too (0 failed claims in 57 runs) |
| the cost is measured and carried | **met** (§12.1) |
| a second kernel runs §8's rows, as amended through §16, red under their mutations | **in progress:** 28 of 38 and both §15.5 arms, in process; and the first kernel's validator scores ten §8 ids over the wire at the second kernel's build, ten of ten. Left: `REV-DERIVED-IN-ORDER`, `REV-DERIVED-SHALLOW-UNCHECKED`, `REV-SHALLOW-REREAD`, the four own-resolution rows (§9.3, §10.1, §10.2), `REV-CONFLICTS-RESERVED`, `REV-DIR-ENTRY-BELOW` |
| the second kernel's own many-peer harness reports K5 at S14/`manual` and S16, and K3 at S5/5 and S8 | **met, received:** 0 of 10 at each, and 0 of 10 at S14 with asked merges, against 3.21 as the control at 10 of 10 K5 at S14/`manual`, S16 and S14/asked. The control's K5 is an upper bound, since 3.21's records are peer-local |
| **§5 at a second kernel** | **new, open.** One kernel has built §5. `REV-ASKED-MERGE-DECIDES` needs a second |
| each kernel reports the check over its parent readers (§14.3) | **met** at both |

*Consistent under one oracle where the first kernel's validator scores the second's build, which is not independent
convergence. The second kernel's harness shares no merge code with its kernel, so it is an independent check of that
kernel, and not a second implementation agreeing with the first.*

### 16.8 Corrections to the body

| where | DRAFT 8 | DRAFT 9 |
|---|---|---|
| §3 step 4 | `200 merged` | `merged`, or `merged_with_conflicts` where a computed path stays open (16.1) |
| §5, first bullet | take the frontier writes reachable only from one head | … where they bind one entity (16.4) |
| §15.1, the rule | members whose own frontier at `p` is the cover's | members that hold every write in the cover's frontier (16.2) |
| §8, `REV-SINCE-IS-A-COVER` | mutation: `since` as the pointer alone | mutation: no `since` (16.6) |


## §17 The fold condition, as of 2026-12-18 (no rule changed)

**From the first kernel's check of §16 against its own build and its reading of the second kernel's walk, and its
wire score of the second kernel's per-file build.** Nothing in §16 changes. This section records where each fold
condition stands, and corrects one reading this draft's record relied on.

### 17.1 §16.1 stands, and only the first kernel has built it

§16.1 counts a conflict only at a path the merge computes, where the cover's members differ. **A conflict every member
already binds is inherited and is not counted.** That rule stands. The record behind it read the second kernel's
success word as already built that way. It is not: the second kernel's sync merge re-reads every path any member
holds a record at, which is right for the version, and its word is then taken over all of them. So it answers
`merged_with_conflicts` for a merge of two versions that both carry one unchanged open conflict. The first kernel's
wire rows score the second kernel's per-file build 11 of 12, and the inherited case is the one it fails.

The first kernel had the same shape and has corrected it: its word now names only the paths where the members differ
at the path, its record or a kept copy of it, and `.conflicts/` still shows the inherited conflict. It found a second
gap the same way: a dry run under this draft was answered by `EXTENSION-REVISION` 3.21's merge. A dry run is the
merge's own test (§16.1) and now runs the same walk, applying nothing.

### 17.2 The fold condition

| condition | state |
|---|---|
| one kernel reports §8's many-peer rows | **met** (§14.1) |
| the cost is measured and carried | **met** (§12.1) |
| a second kernel runs §8's rows, as amended through §16, red under their mutations | **in progress:** as §16.7, ten rows left at the second kernel; **and §16.1's word at the second kernel** (17.1) |
| the second kernel's own many-peer harness | **met, received** (§16.7) |
| **§5 at a second kernel** | **met.** The first kernel built §5 after reading the second's, and its check of it against §16.4 holds bullet by bullet; `REV-ASKED-MERGE-DECIDES` passes at both. *The second build was written from the first's source, so this is two kernels consistent, not two independent readings of §16.4.* |
| each kernel reports the check over its parent readers (§14.3) | **met** at both |
| the first kernel's validator scores the second kernel's per-file build over all of `revision` and `revision_perfile`, against its default build at the same commit | **open, unblocked**: the second kernel's local-dispatch fix is committed |

## §18 Amendment 9 — DRAFT 10 (2026-12-18): `resolve` reads the record and ends displays only; a merge a person asks for with nothing coming in decides nothing; a pick is a person's write and leaves nothing open `[MUST]` (§4, §5, §6.1, §11.3, §16.4)

**From the first kernel's three asks (G-18a-1, G-18a-2, G-18a-3), the third kernel's reading of `resolve` (SA-PY-187),
and the second and third kernels' builds of G-18a-3.** §18.1 and §18.2 rule between readings the kernels hold. §18.3
fills a hole: the draft named neither `cherry-pick` nor `revert`.

### 18.1 `resolve` under this draft `[MUST]` (G-18a-1, SA-PY-187; reads §4, §11.2, §11.3)

- **The conflict is the record** the live tree transcribes at `{prefix}.conflicts/{p}` (§11.2). None there answers
  `404 no_conflict`. The peer-local store is retired (§6.1), and nothing reads it.
- **`resolved` is admitted only where it is bound at `p` or at a kept copy of the unit**, and, for a principal, where
  the principal may `get` it there (`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ`,
  the `resolve` row). Otherwise `404 resolved_not_found`, exactly as a hash not held. **The first half holds for
  every caller, the peer's own act included:** it is what `resolve` means, a choice among what the unit shows (§4's
  *accept* and *take the other*). The second half is the core's readability rule, which the peer's own act is not
  judged by (core §6.8). **§4's third act, an edit, is a write to `p`**, by `put`, and needs no `resolve`.
- **The act** binds `p` to `resolved` (or unbinds it, for none), and unbinds the record and the unit's kept copies,
  in one act. **Nothing is minted.** The next version records it: the absent record is a write to `p` (§11.2), and
  its marker at `.conflicts/{p}` closes the conflict (§13.2, §15.2).
- **A kept copy is the unit's while it binds the frontier entity its name was made from.** A copy a person edited is
  that person's write, and `resolve` leaves it bound. §11.3 says this of an ended display, and the reason is the same
  here: a display is computed and nobody's write (§11.2), so ending it loses nothing, while an edit is a write, and
  unbinding it would delete something a person made in an act they did not ask for. **`resolve` ends displays. It
  never ends a write.**
- **`remaining_conflicts`, and `status`'s count,** are the records under `.conflicts/` at the paths the principal may
  read.

### 18.2 A merge a person asks for, with nothing coming in, decides nothing `[MUST]` (G-18a-3; reads §5, §16.4)

**The relationship is read first.** Where the remote head is the local head, the answer is `already_in_sync`. Where
it is an ancestor of the local head, the answer is `already_ahead`. Both come before any per-call value is read, and
neither decides anything, mints anything or moves the head. A dry run answers the same.

- **Why.** §5 is the sync merge of §3 followed by the caller's decisions at each conflict it leaves open. The sync
  merge of a head and its own ancestor is that head, and it computes no conflict (§16.1: *a conflict the merge does
  not compute is not counted*). So there is nothing for a per-call value to decide. A `target-wins` that minted a
  version there would be a write the caller did not ask for, answered with a word (`merged`) that says a merge
  happened. And `EXTENSION-REVISION` §4.4.4 answers both before it reads any strategy, which §5 does not replace.
- **Behind is not this case.** Where the local head is an ancestor of the remote one, the cover has one member, and
  something comes in. The caller's decisions run over the conflicts the remote's state holds open, sides read by
  reachability (§16.4). A call that asks nothing, or whose decisions decide nothing, fast-forwards and answers
  `fast_forward`.
- **§9.3's own resolutions are unchanged**, including their gate on a cover of two or more members.

### 18.3 A pick is a person's write, and leaves nothing open `[MUST]` (G-18a-2; `EXTENSION-REVISION` §4.4.15, §4.4.16)

`cherry-pick` and `revert` mint a version whose one parent is the local head. **Under §3 step 1 it is a writing
version, and every binding it makes that differs from the local head is a write, the caller's.**

**What 3.21 called a pick's conflict is not a conflict under this draft.** A conflict is a frontier of several writes
(§2.2). A pick adds no history beside the local head: the picked version is not its parent, so nothing it reads is
concurrent with anything. What 3.21 recorded at such a path was a choice the pick could not make for the caller. This
draft has exactly one place for a caller's choice (§5), and no place for a conflict that is in no version: §4 lets
only §3 bind a record, and §6.1 retires the store a pick wrote. A record a pick left in the live tree would be shown at
one peer and decided by nothing, which is the defect P-3 removed.

- **A path needs the caller's decision** when the pick would write it and either the local head has written it since
  the picked change's ancestor, to an entity other than the one the pick would bind, or **the local head holds an open
  conflict there**. Writing a path with an open conflict writes its unit and closes the conflict (§4), and a pick
  closes nothing it was not asked to.
- **The caller decides by a per-call `strategy`**, which `cherry-pick-params` and `revert-params` gain, validated as
  `merge`'s is (`400 invalid_strategy`): **`source-wins`** binds what the pick applies (for `cherry-pick`, the picked
  version's binding; for `revert`, its parent's), and closes an open unit there; **`target-wins`** leaves the path as
  the local head binds it, and an open conflict there stays open. No other value is admitted for a pick.
- **With no `strategy`, a pick that meets such a path writes nothing.** It answers `200` with `status: "undecided"`,
  no `version`, and the paths in `conflicts`, as a stale head answers `stale_local_head_retry`. One act, one version
  (§4.4.4), or none.
- **A pick reads no rule record**, as `EXTENSION-REVISION` §5.1 step 0 already says, and runs no handler: the rule
  decides a frontier (§2.2, §9.3), and a pick makes none.
- **A pick binds no record and writes no kept copy.** `cherry_picked_with_conflicts` and `reverted_with_conflicts`
  retire.

**Rests on:** §5's per-call strategy (H-7) and its validation, carried by two more operations' params; §4.4.4's one
act, one version; the `stale_local_head_retry` answer's shape. One new status word, `undecided`. No new type.

### 18.4 Rows

| row | requirement |
|---|---|
| `REV-RESOLVE-EDITED-COPY-STANDS` | under `keep-both`, a person edits the kept copy, then resolves `p` to the shown entity: `p` keeps it, the record is unbound, **the edited copy stays bound**, and the next version binds the marker at the record. Red when `resolve` unbinds whatever is bound at the copy's name |
| `REV-RESOLVE-UNIT-ONLY` | `resolve` naming a held entity bound neither at `p` nor at a kept copy of the unit: `404 resolved_not_found`, nothing bound, the record still bound |
| `REV-ASKED-NOTHING-COMING-IN` | A holds `p` open at `D`. An asked `target-wins` merge of `D` answers `already_in_sync`, and of an ancestor of `D` answers `already_ahead`. A's head does not move and `p` stays open. Red when the asked merge is not placed first (it answers `merged`) |
| `REV-PICK-DECIDES-OR-WRITES-NOTHING` | `cherry-pick` of a version that changed `p`, where the local head has since written `p` differently: with no `strategy`, `undecided` naming `p`, no version, head unmoved, nothing bound under `.conflicts/` and nothing in `system/revision/{H}/conflicts/`. With `source-wins`, `p` binds the picked entity; with `target-wins`, `p` is unchanged; neither binds a record. The same for `revert`. Red when a pick records a conflict anywhere |
| `REV-PICK-OVER-AN-OPEN-CONFLICT` | `cherry-pick` of a change to `p` where the local head holds `p` open: with no `strategy`, `undecided`; with `source-wins`, the unit is written and the next reader sees no conflict at `p`; with `target-wins`, `p` stays open |

### 18.5 The fold condition, as of this amendment

| condition | state |
|---|---|
| one kernel reports §8's many-peer rows | **met** (§14.1) |
| the cost is measured and carried | **met** (§12.1) |
| a second kernel runs §8's rows, as amended through §16, red under their mutations | **in progress:** five of §16.7's ten are now built at the second kernel. Left: the four own-resolution rows (§9.3, §10.1, §10.2), which need a peer's own resolution built there first. `REV-PUSH-OVER-A-DERIVED-HEAD` is not owed where `push` answers `501` (§16.6). **§16.1's word is built at the second kernel**, and its inherited-conflict row passes there (17.1 closed) |
| the second kernel's own many-peer harness | **met, received** (§16.7) |
| §5 at a second kernel | **met** (§17.2) |
| each kernel reports the check over its parent readers (§14.3) | **met** at both |
| the first kernel's validator scores the second kernel's per-file build over all of `revision` and `revision_perfile`, against its default build at the same commit | **met.** The three per-file builds score the same rows on both categories, by name: `revision_perfile` 16 of 16 (with §11.8's two rows over the wire) and `revision` 123 · 1 · 18 at each. The 18 are 3.21 rows planting at or asserting what this draft retires (§6.1), and are not evidence about this draft. *One oracle scored all three, so this is consistency under one validator, not independent convergence* |
| **§18 at two kernels** | **new, open.** §18.1 is built at the first and second kernels, and the third holds the other reading of an edited copy. §18.2 is built at all three. §18.3 is built nowhere. Each row of §18.4 is owed at two kernels |

### 18.6 Corrections to the body

| where | DRAFT 9 | DRAFT 10 |
|---|---|---|
| header, **Target** | … §4.4.4, §4.4.6–§4.4.9 … | adds §4.4.5, §4.4.15, §4.4.16 (18.1, 18.3) |
| §4, *`resolve` does one of these in one act* | one of the three | the first two; the third is a write to `p` (18.1) |
| §5 | the sync merge followed by the caller's decisions | after the relationship: nothing is decided in sync or ahead (18.2) |
| §6.1, retired | the peer-local store | and a pick's conflicts, with `cherry_picked_with_conflicts` and `reverted_with_conflicts` (18.3) |
| §11.8, `REV-LEFTOVER-RECORD-IS-NOT-A-WRITE` | one mutation, a present record read as a write | at one peer whose every version is its own commit, the writer rebuilds records from the parent, so the reader is never handed a record that differs from its base. **Over the wire at one peer the row is driven at the writer** (a leftover kept over the parent's marker; an older record dropped). **The reader's half is reached only by a version fetched from another peer**, and is a many-peer row |

## §19 Amendment 10 — DRAFT 11 (2026-12-18): a pick is judged by what the head binds; it never drops a person's write; what it closes it ends; it names only what its caller reads; and it writes nothing where nothing changes `[MUST]` (§18.1, §18.3)

**From the three kernels' builds of §18.3** (the first kernel's G-18i-2, the second kernel's R-18e-1..3 and its
`PF-PICK-COPIES`, the third kernel's P-18c-1..3). §18.3 named its condition and its acts and left five readings open.
The kernels that built each one built it the same way, none built one differently, and each follows from a rule this draft already states. No new
record, field or operation.

### 19.1 A path needs a decision by what the head binds, not by when it wrote it `[MUST]` (R-18e-1, P-18c-2; corrects §18.3's first bullet)

§18.3's *"the local head has written it since the picked change's ancestor"* reads as a walk of history. A cherry-pick's
ancestor need not be in the head's history at all, so there is often nothing to walk; and a head that wrote `p` and then
wrote back the ancestor's entity has *written it since* while losing nothing to the pick. All three kernels judge it by
value. The bullet now reads:

- **The pick writes `p`** where the entity it would bind at `p` differs from what the local head's version binds there,
  the deletion marker included (§10.5). **A path the pick writes needs the caller's decision** where either the local
  head binds there an entity other than the picked change's ancestor binds, or **the local head holds an open conflict
  there**.
- **A path the pick does not write needs no decision**, even over an open conflict: nothing is written there, so the
  unit is not written and the conflict stays open (§4). That is §18.3's *"a pick closes nothing it was not asked to"*.

Where the head binds what the change was made from, applying the change loses nothing the head shows. That is the
whole of what the decision protects.

### 19.2 A pick never drops a person's write `[MUST]` (P-18c-3, G-18i-2; reads §18.1 into §18.3)

§18.3's *"A pick binds no record and writes no kept copy"* says what a pick **makes**. Two kernels also read it as what
a pick **skips**, and skipped every path shaped like a kept copy. Under §18.1 an edited copy is that person's write and
an ordinary file; so is any file that only carries the shape. Skipping it drops a change the picked version made and
still answers `cherry_picked`. The sentence now reads:

- **A pick does not apply a record, or a kept copy of a unit open in the picked change's ancestor or the picked
  version.** A kept copy is the unit's while it binds the frontier entity its name was made from (§18.1). Every other
  path, whatever its name, is a file and is applied.

### 19.3 What a pick closes, it ends, as a decided conflict does `[MUST]` (R-18e-2, `PF-PICK-COPIES`; completes §18.3's `source-wins`)

`source-wins` *"closes an open unit there"*. Under `keep-both` the unit has kept copies. Left bound, they are files
nobody wrote beside a record that is now the marker, and no later merge ends them: the drift §11.3 was written against.
§18.1 already says what ending a unit means. The bullet now reads:

- **`source-wins` binds what the pick applies and closes an open unit there: its record and its kept copies end, as
  `resolve` ends them (§18.1).** An edited copy is a write and stands.

### 19.4 `undecided` names only what its caller may read `[MUST]` (R-18e-3; reads §18.1's count into §18.3)

§18.1 counts `remaining_conflicts` at the paths the principal may read, and the core never answers about a path its
caller cannot read. §18.3's `undecided` named *"the paths"*.

- **`conflicts` in an `undecided` answer lists the paths the principal may read.** Where every path that needs a
  decision is one the principal may not read, the answer is still `undecided`, with `conflicts` absent. The pick writes
  nothing, as before. A caller cannot decide a path it cannot read.
- The peer's own act is not judged by readability (core §6.8), and names every path.

### 19.5 A pick that changes nothing mints nothing `[MUST]` (P-18c-1; reads §18.2 into §18.3)

A pick can leave nothing to write: the head already binds every path as the pick would, or every path that needed a
decision was decided `target-wins`. A version minted there has no write in it (§3 step 1), so it is a write the caller
did not ask for: §18.2's reason, unchanged.

- **A pick that writes no path mints no version and leaves the head where it is.** It answers its applied word
  (`cherry_picked`, `reverted`) with no `version`.

### 19.6 The published types, at the fold (the third kernel's §1, the second kernel's §2.6)

The fold edits `cherry-pick-params` and `revert-params` to carry `? strategy` (validated as `merge`'s, §18.3), and the
two result types' `status` comments to add `undecided` and drop the two `_with_conflicts` words. Their `version` comment
reads *"Absent for `stale_local_head_retry`, `undecided`, and a pick that writes nothing (§19.5)"*. A kernel that
publishes its type definitions publishes the field when it builds §18.3 or at the fold; either is conformant to this
draft.

### 19.7 Rows

| row | requirement |
|---|---|
| `REV-PICK-JUDGED-BY-VALUE` | the local head wrote `p` and then wrote back the ancestor's entity; a `cherry-pick` of a change to `p`, with no `strategy`: `cherry_picked`, `p` binds the picked entity. **Mutation:** a history walk (`undecided`) |
| `REV-PICK-APPLIES-AN-EDITED-COPY` | a picked version changed a path named like a kept copy that binds no frontier entity of any unit: the pick applies it. **Mutation:** a name-shaped skip |
| `REV-PICK-ENDS-WHAT-IT-CLOSES` | under `keep-both`, the head holds `p` open with a kept copy; a `source-wins` pick of a change to `p`: the record and the unedited copy are unbound in the version. **Mutation:** the copies left bound |
| `REV-PICK-WRITES-NOTHING` | a `target-wins` pick whose only changed path needs a decision: `cherry_picked`, no `version`, head unmoved. **Mutation:** a version minted |

`REV-PICK-ENDS-WHAT-IT-CLOSES` extends `REV-PICK-OVER-AN-OPEN-CONFLICT` to `keep-both`; both pick rows of §18.4 ran
under the default rule, so neither reached 19.3.

### 19.8 The fold condition, as of this amendment

| condition | state |
|---|---|
| every condition of §18.5 above its last row | unchanged |
| **§18 at two kernels** | **met for §18.1–§18.3 as written**: all five §18.4 rows pass over the wire at all three kernels (`revision_perfile` 21 of 21 at each, the first kernel's validator). *One oracle scored all three, and the third kernel's pick is a port of the first's: consistency, not independent convergence* |
| **§19 at two kernels** | **open.** 19.1 is built at all three. 19.2 and 19.3 are built at the first and second kernels, in process only; the third kernel's pick is a port of the first's from before they were. 19.4 and 19.5 are built at none: all three name every path and mint. Each row of 19.7 is owed over the wire at two kernels |
| the second kernel's own resolution (§9.3, §10.1, §10.2) and the four rows that wait on it | **open**, as §18.5 |

**Rests on:** §4, §10.5, §11.3, §18.1–§18.3, and core §6.8 (readability, and the peer's own act). Adds no record,
field, operation or status word.

## §20 Amendment 11 — DRAFT 12 (2026-12-19): an edited copy stands in the live tree, and no version holds one beside an open unit; auto-version keeps nothing in step; the fold condition `[MUST]` (§11.2, §19.3)

**From the three kernels' builds of §19 and of a peer's own resolution** (the first kernel's G-19a-1, the second
kernel's R-19a-2). Neither changes what any kernel does: each states in the text what all three already do, or what
the one that built it did and the text left unsaid.

### 20.1 An edited copy stands in the live tree; no version holds one beside an open unit (G-19a-1; corrects §19.3's last sentence)

§19.3 ends *"An edited copy is a write and stands."* A pick's version is built from the head's version, and **no
version holds an edited copy beside an open unit**: a commit that writes a kept copy writes the unit (§2.1, *a write to
any member of a conflict unit is a write to the unit's path*), and the version binds the marker at its record (§4,
§15.2). So the conflict is closed in the version that holds the edit, and a later pick finds no open unit to end there.
The sentence is true only of the live tree. It now reads:

- **In the live tree, a kept copy a person has edited and not yet committed is that person's write, and the pick leaves
  it**, as every binding of a transcription is conditional on the value it read (`EXTENSION-REVISION` §4.4.4, *One act,
  one version*). **In a version there is no such copy** to end or keep.

§18.1's *"a copy a person edited … `resolve` leaves it bound"* needs no change: `resolve` acts on the live tree and
mints nothing, so it is the live-tree case already. §19.2's *"an edited copy is that person's write and an ordinary
file"* needs none either: once committed, the unit it belonged to is closed, and it is a file.

### 20.2 Auto-version binds nothing under `.conflicts/` `[MUST]` (R-19a-2; completes §11.2's *Keeping the live tree in step*)

§11.2 says *"an operation that moves the head binds the head's records under `.conflicts/`"*, and names `merge`,
`checkout` and `commit`. Auto-version moves the head too (`EXTENSION-REVISION` §6.1), and the sentence covers it by its
subject. It should not:

- **A binding there would be a write made inside its own trigger.** Auto-version runs within the write that triggered it.
  Each record it bound would be a write under the tracked prefix, which triggers auto-version again, and a write to
  `.conflicts/` paths the triggering writer never asked to make and need not hold `put` on.
- **What it leaves decides nothing.** A live record the head does not bind is not a write (§11.2's first bullet), and a
  writer re-binds the base state's record or carries the marker at its next version (§12.3, §15.2).
- **The next operation that moves the head brings the live tree into step**, under its own principal, as §11.2 says.

The bullet gains: **"Auto-version binds nothing under `.conflicts/`; the next operation that moves the head keeps the
live tree in step."**

### 20.3 The fold condition, as of this amendment

| condition | state |
|---|---|
| every condition of §18.5 above its last row | unchanged |
| §18 at two kernels | met (§19.8) |
| **§19 at two kernels** | **met.** §19.1–§19.5 are built at all three kernels. The four §19.7 rows, and one for §19.4, pass over the wire at the first and second kernels and at the third (`revision_perfile` 27 of 27, 27 of 27, 26 of 27, the first kernel's validator); the third kernel's one failure is its own resolution (below). *One oracle scored all three, and the third kernel's pick is a port of the first's: consistency, not independent convergence* |
| **the second kernel's own resolution (§9.3, §10.1, §10.2, §11.5)** and the four rows that wait on it | **met.** Built at the second kernel in its own code, the four rows and a fifth for the built-in arm in process, each red under its mutation. The first kernel rebuilt its own to the same reading (entities counted, kept copies unbound, the built-in and delete arms), and its first wire row for §9.3 passes at both. The third kernel's is the first's earlier shape and fails that row |
| **§11.2 `commit (records)` across kernels** | **open.** Built at the second kernel, in process, red under its mutations, with the refusal whole where the caller may not `put` a record. The third kernel clears the record from the live tree at such a commit. At the first kernel the live tree keeps a record the new head no longer binds. No wire row drives it yet |

**Rests on:** §2.1, §4, §11.2, §12.3, §15.2, §19.3, and `EXTENSION-REVISION` §4.4.4 and §6.1. Adds no record, field,
operation or status word.

## §21 Amendment 12 — DRAFT 13 (2026-12-19): a commit keeps the live tree in step with the version it answers, whether or not it moved the head; the fold condition is met `[MUST]` (§11.2, §20.2, §20.3)

**From the first kernel's wire row for `commit (records)`** (G-19c-1), which found the three kernels split on a case the
text did not decide. No other rule moves.

### 21.1 A commit keeps the live tree in step with the version it answers (G-19c-1; completes §11.2 and §20.2) `[MUST]`

**The case.** On a prefix with `auto_version` on, a write at an open unit's member is versioned at once, and that
version binds the marker at the unit's record (§4, §15.2). By §20.2, auto-version leaves the live record. A person then
runs `commit`. The live tree's trie, with its records made (§12.3), equals the head's root, so the commit dedups
(`EXTENSION-REVISION` §6.2) and answers the head. It moves nothing. §11.2 and §20.2 keep the live tree in step at *"an
operation that moves the head"*, so they say nothing about this commit. Two kernels bring the records into step here;
one leaves them.

**From what a commit is.** A commit's answer is a version: a new one, or, by §6.2, the head it found already there.
Either way the caller is told *"this version is your tree"*. §11.2's bullet exists so that the live tree shows the
records of the version the caller was just given. Whether the head moved is the dedup check's business and changes
nothing about which version that is. On an auto-versioned prefix every write is versioned already, so a commit there
always dedups, and under the narrower reading nothing but a later merge or checkout would ever clear a closed
conflict from the live tree. A reader of the live tree would see a conflict the version had closed. That decides
nothing (§11.2's first bullet), but it is what a person sees, and the commit they ran to fix it would do nothing.

**[MUST]** §11.2's *Keeping the live tree in step* gains, after its `commit` clause:

- **"`commit` keeps the live tree in step with the version it answers, whether it moved the head or found the head
  already there (`EXTENSION-REVISION` §6.2)."**

It is the same act on both roads, with the same authority: the record steps are checked as `put` under the caller's
capability before the first write, and a caller who may not `put` one is refused whole (`403 capability_denied`, the
live tree's records as they were). On the dedup road there is no version to withhold and no head to leave unmoved, so
*refused whole* means only that: nothing is written. §20.2 is unchanged. Auto-version still binds nothing under
`.conflicts/`, and **the next `commit`, `merge` or `checkout` keeps the live tree in step**, whether or not it moves the
head.

**Not stated here, and not a fold condition:** whether a `merge` that has nothing coming in, or a `checkout` of the
version the head already names, keeps the records in step. `checkout`'s job is to make the live tree that version, so
it does by its definition. For `merge`, §18 says a merge a person asks for with nothing coming in decides nothing. The
first kernel is asked to add an arm for each to the row and report. A divergence there is a defect against §11.2 as
written, not a reason to hold the fold.

### 21.2 The fold condition is met

| condition | state |
|---|---|
| every condition of §20.3 above its last row | met (unchanged) |
| **§11.2 `commit (records)` across kernels** | **met.** Built at all three kernels, each in its own code. One wire row per arm (a write at `p`; an edited kept copy; an older record and a stray) passes at all three, and so do the refusal-whole row and §20.2's row. `revision_perfile` scores 31 of 31 at each kernel under the first kernel's validator, and each row is red under its own mutation at the first kernel. *One oracle scored all three, and the third kernel's own resolution is a port of the first's: consistency, not independent convergence* |
| **21.1's dedup arm** | built at the first and second kernels (two of three, as a fold condition asks). The third kernel builds it. The first kernel adds the arm to `rev_pf_auto_version_keeps_nothing_in_step` |

**So `EXTENSION-REVISION` 4.0 folds** from this proposal and its twelve amendments, over the targets the header names.
`GUIDE-REVISION-AUTO-VERSION` takes §20.2 and 21.1 at the same fold.

**Rests on:** §4, §11.2, §12.3, §15.2, §20.2, and `EXTENSION-REVISION` §6.2 (a commit that finds the head already
there answers it). Adds no record, field, operation or status word.

## §22 Amendment 13 (2026-12-19, after the fold): a merge with nothing coming in writes nothing; an open `.merge-rule` gives no rule to any reader `[MUST]` (§18.2, §21.1; `EXTENSION-REVISION` 4.0 §2.2, §2.3a, §4.4.4, §5.1, §6.1)

**From the first kernel's measurement of A-19h-4** (G-19d-1) and **the second kernel's build of A-19h-3** (R-19f-1),
the first two reads of the folded text. Both are the same shape: one rule stated in several places, and one of those
places scoped narrower or wider than the rest, here a pseudocode's control flow against its prose. Each part below is already built as ruled at
two or more kernels, so this amendment folds as `EXTENSION-REVISION` 4.1 when it is written.

### 22.1 A merge with nothing coming in writes nothing (G-19d-1; corrects 21.1's last paragraph) `[MUST]`

**The case.** 21.1 wrote *"the next `commit`, `merge` or `checkout` keeps the live tree in step, whether or not it
moves the head"* and, in the same section, put a `merge` with nothing coming in under *Not stated here*. The fold
carried the first sentence into §2.2 and §6.1 as `[MUST]`. §4.4.4 answers `already_in_sync` and `already_ahead` before
any record step, and §5.1 says that in sync or ahead *"nothing is decided, minted or moved."* The first kernel's
measurement (a stray record in the live tree, then a `merge` of the head and of an ancestor) finds **all three
kernels leave the stray on both arms**, following the pseudocode.

**From what the answer is.** 21.1 rests on a commit's answer naming a version: *"this version is your tree."* A merge
with nothing coming in names none. `merge-result`'s `version` is absent for `already_in_sync` and `already_ahead`
(§4.5). The caller learns how two histories relate and nothing about the live tree, so 21.1's reason does not carry.

**From what the call is for.** Going in answers `in_sync` on most follows: §6.3's table gives it the action *none*.
Under the other reading every such poll is a write to the live tree, and a follow running as a principal that may
not `put` the stray is refused (`403`) on the call §6.3 says does nothing. The first kernel recommended that reading
and named this cost. **It is chosen against, knowingly.**

**What leaving it costs.** A stray record decides nothing (§2.2). A person has two calls that clear it: `commit`, on
either road (21.1), and `checkout` (§4.4.12, which binds the target's records whether or not the head moves).

**[MUST]**, in `EXTENSION-REVISION`:

- **§2.2**, *Keeping the live tree in step*: *"A `merge` that moves the head, and `checkout`, bind their version's
  records …"*; its last sentence becomes *"The next `commit` or `checkout` keeps the live tree in step, whether or not
  it moves the head, and so does the next `merge` that moves it. **A `merge` that answers `already_in_sync` or
  `already_ahead` writes nothing**, under `.conflicts/` or anywhere else (§4.4.4)."*
- **§6.1**, *Auto-version's records*: the same last sentence.
- **§4.4.4**: the two early returns carry the comment that they write nothing.
- **§5.1**: *"nothing is decided, minted, moved or written."*
- `REV-AUTO-VERSION-KEEPS-NOTHING-IN-STEP` names the calls as §2.2 does, and **`REV-NOTHING-COMING-IN-WRITES-NOTHING`**
  is added (22.3).

`GUIDE-REVISION-AUTO-VERSION` takes the same correction.

### 22.2 An open `.merge-rule` gives no rule to any reader (R-19f-1; clarifies §2.3a) `[MUST]`

**The case.** §2.3a's sentence *"A conflict at `.merge-rule` itself leaves no rule record: the default rule decides
until it is resolved"* closes the bullet that opens *"A sync merge reads the record from its own state"*. In place, it
reads as scoped to the sync merge. But two other readers take the rule from the state: a merge a person asks for
(§5.1, *"any other per-call value outranks the rule record's"*: a value the call does not carry is the record's) and a
peer's own resolution. Before A-19h-3 no reader had to tell an open `.merge-rule` from a closed one, since its record
never travelled. Once it does, an open `.merge-rule` binds the entity its display shows, which is one side's rule.
**The second and first kernels each found that their asked merge and own resolution read that entity as the rule**,
independently, and each fixed it by routing every reader through one function.

**From the rule.** A rule that one side's write would supply while the two sides disagree on it is a rule nobody's
writes settled. The sync merge already refuses it. A reader that accepted it would decide the paths left open under
a rule the sync merge did not use, so the asked merge's decisions and the sync merge's would rest on two different
rules.

**[MUST]**, in `EXTENSION-REVISION` §2.3a: the sentence leaves *Which state supplies it* and joins *What counts*, stated
for every reader: *"**`.merge-rule` held open is no rule record, to every reader.** While the state binds a record at
`.conflicts/.merge-rule`, the entity at `.merge-rule` is its display (§2.2): the sync merge, a merge a person asks for
and a peer's own resolution each read no record there, and the default rule decides until the conflict is
resolved."* §11.2's row for the rule record names it. No new row: the first kernel's
`rev_pf_merge_rule_takes_the_default` drives the sync merge, and the second kernel's model row drives the asked merge
(its third step). Adding an asked-merge arm to the first kernel's row is asked (22.4).

### 22.3 Rows

| id | drive |
|---|---|
| `REV-NOTHING-COMING-IN-WRITES-NOTHING` | A holds `p` open at head `D`, and A's live tree binds a record at `.conflicts/q` that `D` does not. Going in (no per-call value) with `D` answers `already_in_sync`, and with an ancestor of `D` answers `already_ahead`: no `version`, head unmoved, the stray still bound, nothing written. **Mutation:** the record steps run before the early return |
| `REV-AUTO-VERSION-KEEPS-NOTHING-IN-STEP` (restated) | the live record stays until the next `commit`, the next `checkout`, or the next `merge` that moves the head |

The first kernel's `rev_pf_merge_nothing_in_keeps_records` is this row, a measurement until now. It becomes a check.

### 22.4 The fold

| part | built as ruled at |
|---|---|
| 22.1 | **three kernels** (the first kernel's measurement, both arms each). Nothing to build. The first kernel's measurement becomes a check, red under the mutation |
| 22.2 | **the first and second kernels**, each in its own code. The third kernel is asked to check every reader of the rule |

**So `EXTENSION-REVISION` 4.1 folds** from this amendment, with `GUIDE-REVISION-AUTO-VERSION` 2.1.

**Rests on:** §2.2, §2.3a, §4.4.4, §4.5 (`version` absent for `already_in_sync`, `already_ahead`), §5.1, §6.1, §6.3's
table, §4.4.12. Adds no record, field, operation or status word.

## §23 Amendment 14 — DRAFT (2026-12-20, after the fold): at a shallow boundary a walk knows two things of the history below it, and answers only where they settle the state `[MUST]` (`EXTENSION-REVISION` 4.1 §3.3, §3.5, §5.1, §5.2, §8.6, §11.2a)

**From the first kernel's sweep to 4.0** (G-19e-1, G-19e-2). **Not built as ruled at two kernels, so it does not fold
when written.** It folds as `EXTENSION-REVISION` 4.2 when 23.6's condition is met.

### 23.1 The case (G-19e-1)

**Measured** (the first kernel's validator, one author's rows): every per-file kernel answered `409 shallow_history` on
`REV-SHALLOW-RELATION-3` and on `REV-SHALLOW-COMMON-1`'s second control, which the 3.21 builds pass. This is the
row's **second bite**. The first was §16.2 (the deciding members, read by reachability). This one is the same sentence
of §3.5 in another shape: *"A walk that meets a shallow boundary before it decides answers `409`"* says neither when a
walk has decided nor what it may read at the boundary. Three kernels filled the gap three ways.

**The first kernel traced two causes and fixed both.**

1. **A descent walk ran to the start of history.** Its first fix read a parent not held as no parent. For one commit,
   that turned an unknown into *does not descend*. Its second fix ends a line at a version whose parents are not all
   held, with *no* only where the target descends from that version. **That is sound:** a target that descends from
   `v` is no ancestor of `v`, since the history is a DAG. 23.2 states it.
2. **The per-path base asked whether `X` wrote `p`**, which only `X`'s parent answers. The fix: a boundary writes what
   it binds, as a root does, where it is a writing version, binds no record at `.conflicts/{p}`, and every version the
   walk read descends from it. **That is not sound.** Below `X`, let two concurrent writes `w1`, `w2` to `p` be
   field-merged by a sync merge. That decides without a write and leaves no record, so `X` binds the merged entity `m`
   and writes nothing at `p`. Above `X`, heads `a` and `b` each change a different field of `m`. A deep peer's per-path
   base is `{w1, w2}`, two members, and the field merge leaves `p` open (§5.2: *"a `B` with more than one member leaves
   the conflict open"*). With the fix, a shallow peer's base is `{X}`, and it resolves. **Two peers mint two
   versions.** Two identical concurrent saves below `X` do the same. §8.6 already says *"a per-path base below it may
   lie beyond the bound, and that walk then answers `409 shallow_history`, never a guess."* The text never said what
   a guess is.

The fix's condition has a second defect: *every version the walk read* is the set a kernel happens to load. A
cross-peer answer cannot depend on it.

**The first kernel's wire row stands as written.** Its fixture changes one field of `p` two ways, so the field merge
leaves `p` open over any base: 23.2's third case completes it. **Its in-process arm that field-merges `f` to a
resolved entity over `X` is the arm 23.2 refuses.**

### 23.2 What a walk knows at a boundary `[MUST]`

**[MUST]**, in `EXTENSION-REVISION` §3.5: the last paragraph (*"A walk that meets a shallow boundary…"*) is replaced by:

> **At a shallow boundary `[MUST]`.** A boundary (§3.3) stands for the history below it. Of that history a walk knows
> two things, and nothing else:
>
> 1. **Every version in it is an ancestor of the boundary.** So a write that descends from the boundary supersedes
>    every write in it, and a member of the cover that descends from the boundary holds every write in it.
> 2. **Where the boundary binds `p`** (an entity, or the canonical deletion marker), **the writes to `p` at or below
>    it that no other there descends from are either one write binding what the boundary binds, or several.** The
>    boundary either wrote `p`, or binds what its base state gives there. The walk does not know which, or which
>    writes they are: the base state is below the boundary.
>
> **A descent test has three answers.** Walking down from `u` for `t`, a line that reaches a version whose parents
> are not all held ends there. It ends with *no* where `t` descends from that version through held versions, since
> `t` is then no ancestor of it. Otherwise it ends with no answer. The test answers *yes* where a line finds `t`, and
> *no* where every line ends without finding `t` and none ends with no answer. Otherwise it has no answer.
> **An unanswered descent is never *no*.**
>
> **A walk never asks whether a boundary writes `p`.** It finds the state at `p` in three cases, and only in them:
>
> | case | the state at `p` |
> |---|---|
> | **every boundary the frontier walk reaches is superseded** by a write it finds (fact 1); where the rule reads the per-path base, every boundary its walk reaches is superseded by a write common to the frontier | §3.5's table, over held writes |
> | a boundary is not superseded, and **every member of the cover descends from it** and holds every write the walk found | where every member binds one entity at `p` and none binds a record at `.conflicts/{p}`, that binding (*the deciding members*, above). Otherwise there is no answer |
> | the frontier is found, the rule reads the per-path base (§5.2's field merge, under `three-way` or `keep-both`; a handler's `base`, §5.1), every write in the frontier descends from **one writing boundary that binds `p`**, and the walk down from the frontier finds no write to `p` and reaches no other boundary before it | decided with the boundary's binding as a base of one member (fact 2). **Where that leaves `p` open, it is the state**, since a base of several members leaves it open too (§5.2). Where it resolves, there is no answer |
>
> **Elsewhere**, and wherever a descent test the state needs has no answer, the walk answers `409 shallow_history`,
> and `pull` deepens (§4.4.8). A derived boundary is never a base: its tree is unchecked (§3.7). **So a shallow
> peer's state at `p` is a deep peer's, or none, and never a different one**, as §3.4's relationship is.

And in §3.4, beside `is_ancestor`, the test as pseudocode:

```
descends(u, t):
  ; yes, no or UNKNOWN (§3.5, At a shallow boundary). Never no for unknown.
  if u == t: return yes
  queue = [u]; seen = {}; unknown = false
  while queue:
    v = queue.pop_front()
    if v in seen: continue
    seen.add(v)
    if v == t: return yes
    if some parent of v is not held:
      if held_path(t, v): continue          ; t descends from v: t lies nowhere below v
      unknown = true                        ; t may lie beyond v; its held parents are still walked
    queue.extend(the held parents of v)
  return UNKNOWN if unknown else no
```

`held_path(t, v)` is §3.4's `is_ancestor(v, t)` through held versions only.

**Rests on:** §2.1 (a root version writes what it binds), §3.3 (a boundary; *never guessed across*), §3.5 (a write; the
frontier; the per-path base; the deciding members), §3.7 (an unchecked derived version), §5.2 (*a `B` with more than
one member leaves the conflict open*), §8.6. Adds no record, field, operation or status word. Fact 2 follows from
§3.5's definition of a write: a boundary that binds `p` either wrote it, or binds its base state's binding there.

### 23.3 The boundary a 409 names `[MUST]`

§3.5 says *"whose `version` is the boundary"*, in the singular, where several can fail. §3.3 and §3.4 each pin
theirs: the smallest, as unsigned bytes. The first kernel built a preference of its own, *one some head does not
descend from first*. **Under 23.2 it is not needed:** a boundary is a candidate only where a case failed on it, and
in the first kernel's control only `Y` fails. `X2` is superseded on the line that reaches it.

**[MUST]**, in §3.5, after 23.2's text: *"**Which boundary it names.** `version` is a boundary a failing case stood
on: one not superseded, one the third case could not decide from, or one where an unanswered descent test's line
ended. Where several qualify, it is the smallest of them at the first path that fails, compared as unsigned bytes,
taking `.merge-rule` first and then every other path in byte order (§3.6). As in §3.3 and §3.4, the name is a
function of the history, never of the order a walk met the boundaries."*

**Where it bites, and where it cannot.** `merge` reads the relationship first (§3.4). A boundary only one head's walk
reaches is named there, by §3.4's rule, before any frontier walk runs. 23.3 therefore names only among boundaries
both walks reach.

### 23.4 Which configuration gets a row (G-19e-2)

§5.1's *Which configuration* (the per-type entry for the frontier's entities, in content order until one decides,
then the most specific per-path entry) is `[MUST]` and is driven by no row. The first kernel retired the 3.21 cascade
rows that drove it inside a sync merge, rightly, since §5.1 rules that out. The order still decides a peer's own
write, and two peers with one configuration mint one write only if they read it alike. A `[MUST]` that
chooses between configurations needs a check that drives the choice: `REV-OWN-RESOLUTION-WHICH-CONFIG` (23.5).

### 23.5 Rows

| id | drive |
|---|---|
| `REV-SHALLOW-RELATION-3` (restated) | two diverged heads `a`, `b` over a common `X` whose parent is not held, `X` the only held maximal common ancestor. `p` both wrote, one field changed two ways: the merge completes, `p` open, its record naming the two writes, nothing below `X` read. A path one head wrote: that write. A path neither wrote: the members' binding. Control: a boundary only one walk reaches → `409` naming it |
| `REV-SHALLOW-BASE-AT-A-BOUNDARY` | the same heads, each changing a different field of `p` (maps of one type): `409 shallow_history`, `version` = `X`, in two DAGs a deep peer tells apart. In the first, `X` wrote `p` (deep: resolved). In the second, `X` binds what a sync merge below it field-merged from two writes, with no record (deep: open, a base of two members). After `pull` deepens, each gives the deep peer's version. **Mutation:** the boundary's binding read as the base (the second DAG resolves at the shallow peer) |
| `REV-SHALLOW-DESCENT-UNKNOWN` | *in process.* `b → u → a` with `u` not held: `descends(b, a)` has no answer, never *no*; with `u` held, *yes*. Control: `x → u` with `u` not held, and `t` a descendant of `x`: `descends(x, t)` is *no*, since the line ends at `x` and `t` descends from `x`. **Mutation:** a parent not held read as no parent. *In process because no wire DAG is shown that reaches the test ahead of §3.4's relationship and of a merge version's own base state, both of which refuse first. A wire arm is the first kernel's to propose, if it finds one* |
| `REV-SHALLOW-FRONTIER-CUT-AT-A-BOUNDARY` | *in process* (from the second kernel, R-20b-1). `Z ← u ← Y ← W ← a`, `Y ← Y′`, `Z ← Z2`, `b` derived over `{Z2, Y′}`, `u` not held, `W` and `Z` writing `q`. `W` supersedes `Y` (fact 1), and `Z` is found from `b` with no write above it. `descends(W, Z)` ends at `Y` with no answer, so the frontier at `q` has no answer: `409`, `version` = `Y`. A deep peer's frontier is `{W}`, since `Z` lies below `Y`. **Mutation:** no descent test between found writes (the frontier `{W, Z}`, an open conflict a deep peer does not have). *In process because on the wire the cover's `maximal` refuses first (`a` against `Z2`, unanswered at `Y`)* |
| `REV-SHALLOW-MAXIMAL-PAST-ITS-LAST-MEMBER` | *in process* (R-20b-1). Members `{B, z}`, `z ← … ← X ← Y1 ← B`, `X` not held, `z` held to its root and so of a higher generation than `B`'s held one. `maximal({B, z})` has no answer (`descends(B, z)` ends at `Y1`), never `{B, z}`: `409` naming `Y1`. Deep: `{B}`. **Mutation:** a walk ordered by generation that stops once every member has popped (it never meets `Y1`). A generation counted over history not held to its roots is no order (23.2's pseudocode prunes only on one that is) |
| `REV-OWN-RESOLUTION-WHICH-CONFIG` | a peer whose own configuration holds a per-type entry for `p`'s type and per-path entries `*` and `p`, each naming a handler that resolves `p`'s open conflict to a different entity. Its write on top of the derived version is the per-type handler's. Arm: the per-type handler returns none → the `p` entry's, not `*`'s (`pattern_specificity`). Arm: the frontier's two entities are of two types, each with a per-type entry → the entry for the type of the entity first in content order. **Mutation:** path before type |

### 23.6 The fold

| part | built as ruled at |
|---|---|
| 23.2, the descent test | the first kernel (2026-12-19) · the second (2026-12-20, read in source 2026-12-20: `PfWalk::descends`) |
| 23.2, the three cases | **the second kernel** ((2026-12-20): `frontier_walk`, `state_over`, `base_or_boundary`). The first kernel's base fix (2026-12-19) takes the boundary's binding as the base where the field merge resolves, and its condition reads the versions the walk loaded |
| 23.3 | the second kernel (smallest as unsigned bytes, `.merge-rule` first). The first kernel's preference agrees on its control |
| 23.5 | the second kernel: every row but `REV-OWN-RESOLUTION-WHICH-CONFIG`, each red under its mutation, and the two it proposed (its own measurement, one author's rows: `revision` 131 P / 0 W / 0 F / 0 S). The first kernel holds the restated row's fixture and `REV-SHALLOW-DESCENT-UNKNOWN` (`TestPerFile_ADescentThroughAVersionNotHeldIsUnknown`) |

**Folds as `EXTENSION-REVISION` 4.2 when two kernels build 23.2 and 23.3 with 23.5's rows**, each red under its
mutation.

**2026-12-20 (later), the first kernel's build read** (go `-20-a`, code (2026-12-20)): 23.2, 23.3 and every row of 23.5
are built at the first kernel, each red under its mutation, and the first kernel's base fix is replaced by 23.2's third
case. **The second kernel now holds `REV-OWN-RESOLUTION-WHICH-CONFIG` too** (rust `-20-d`), in process and on the
wire. Both built one reading of an unserved handler that §23.7 declines, so **the fold waits on §23.7's arm at both
kernels**, and on nothing else.

### 23.7 A handler the peer does not serve ends the cascade (G-20c-1, declined) `[MUST]`

**The question.** §5.1 tries the per-type entries *"until one decides"*, then the most specific per-path entry. Both
kernels read a handler the peer does not serve as one that returns none, and try the next entry. The first kernel's
wire arm rests on that reading, because its validator serves no handler.

**Declined: not serving a handler and the handler returning none are two facts.** A handler that returns none has
decided, in its input alone, that it resolves nothing, and every peer that serves it decides alike. A peer that does
not serve it knows nothing of what it would decide. Read as one, they collapse at the seam between peers: under one
configuration, the peer serving the handler writes the handler's resolution, and the peer without it falls through and
writes the per-path entry's. Two automatic resolutions of one frontier are two writes, and the person inherits an open
conflict between them (§4), where §5.1's *"the conflict closes there when a resolution from a peer that has the handler
arrives"* says the peer without the handler waits. **That sentence is only true if the peer without the handler writes
nothing**, so the landed text already reads this way, and §9.3's *"or one without the handler, mint … none"* agrees.

**`EXTENSION-REVISION` §5.1, *A missing handler stops nothing*, gains a first sentence:**

> **A handler the peer does not serve is not a handler that returns none:** the cascade ends at its entry, and no
> later entry is tried for that path.

**`REV-OWN-RESOLUTION-WHICH-CONFIG` (23.5) gains an arm, which is the wire arm:** the per-type entry names a handler
the peer does not serve, and the `p` entry names a built-in that would decide (the first kernel's `wc/*` manual,
`wc/doc` three-way): the peer writes nothing on top of the derived version, and `p` stays open with the sync merge's
record. **Mutation:** an unserved handler read as one that returns none (the `p` entry's field merge is written). The
arm *the per-type handler returns none → the `p` entry's* stays, in process, where a test handler can return none.

**What moves.** At both kernels, the unserved arm: the first kernel's wire arm expects the open path, not the field
merge; the second kernel's in-process arm *a per-type handler not served → `doc`'s* becomes *→ open*. Nothing else.

**Noted, no change** (go `-20-a`). G-20c-2: 23.2's third case refuses a shape a shallow peer could answer (a write
under one head only, in no common set). It refuses where it could answer, never the reverse, and stays as written.
G-20c-3: the first kernel finds the deciding members by descent from every write in `F`, which in a deep history is
the same as *`m`'s own frontier is `F`*. Either construction is the text's.

### 23.8 A handler's answer is one of three (G-20d-1, R-20f-1; taken) `[MUST]` — widens 23.7

**The question.** 23.7's sentence names *"a handler the peer does not serve"*. Both kernels built 23.7 from its reason,
not its words, and the reason reaches further: a dispatch can come back without a resolution in more ways than one,
and only one of them is the handler's own decision. Both proposed the same reading independently, and the second kernel recommends the words follow
it.

**Taken.** 23.7's reason is that a fall-through must rest on something every peer serving the handler reads alike. A
well-formed `merge-response` with `resolved: false` is that: the handler decided from its input. Every other way a
dispatch comes back depends on the peer: what it serves, what the caller may reach there, what it holds. A peer
falling through on any of them writes a later entry's resolution that a peer whose handler answered does not, which
is 23.7's collapse again, at a different status code. Stopping errs toward writing nothing, which §5.1 already treats
as harmless. **A handler handed nothing** (§5.1 *What it is handed*: not exactly two entities, or a base of more than
one member) is not dispatched, and the next entry is tried, since every peer reads one frontier alike.

**[MUST]**, `EXTENSION-REVISION` §5.1: 23.7's sentence is replaced by a bullet before *A missing handler stops nothing*:

> **A handler's answer is one of three `[MUST]`.** A `system/revision/merge-response` with `resolved: true` naming an
> entity the peer holds **decides**. One with `resolved: false` is **none**: the handler decided from its input that
> it resolves nothing, every peer serving it decides alike, and the next entry is tried. **Anything else ends the
> cascade at that entry, and no later entry is tried for that path**: a handler the peer does not serve, a dispatch
> refused or failed with any status, a response that is not a well-formed `merge-response`, or `resolved: true` naming
> no entity or one the peer does not hold. Each depends on the peer, never only on the handler's input. A handler
> that is handed nothing is not dispatched, and the next entry is tried.

**Rows.** `REV-OWN-RESOLUTION-WHICH-CONFIG`'s no-answer arms, as the second kernel built them in process: not served,
a 500, a 403, a response of another type, `resolved: true` with no entity, an entity not held. In each, the head is the
derived version and the record names both writes. **Mutations:** an unserved handler read as none; a refusal read as
none; an entity not held read as none; a well-formed none read as no answer. The wire arm is 23.7's.

**What moves.** Nothing: both kernels built this reading.

### 23.9 The fold — 2026-12-20

| part | built as ruled at |
|---|---|
| 23.2, 23.3, 23.5 | both kernels (23.6) |
| 23.7, 23.8 | the first kernel (the wire arm red under its mutation, and an in-process row over eight outcomes) · the second (six no-answer arms and the wire shape in process) |

**Measured on one validator** (the first kernel's), `revision_perfile` @ `check_set_digest
sha256:0555f6e67e270bb41427e6230ce82b242d384a480b2b713832b57f46325316a9`: the first kernel 34 P / 0 W / 0 F / 0 S; the
second kernel's ruled build 34/0/0/0, and its previous build (the declined reading) 33/0/1/0, the which-config row
alone. The rows are one author's: the scores show the two kernels agree with each other, and nothing beyond that.

**So `EXTENSION-REVISION` 4.2 folds** from 23.2, 23.3, 23.5, 23.7 as 23.8 words it, and 23.8's rows. **Kept in the
fold:** §3.5's sentence *"The deciding members are found by reachability from the frontier, which reads nothing below
it"* (Amendment 8, §16.2). 23.2 replaces the paragraph that carried it and withdraws nothing it says, so it stays as
the paragraph's last sentence. Backlog B-610 closes.

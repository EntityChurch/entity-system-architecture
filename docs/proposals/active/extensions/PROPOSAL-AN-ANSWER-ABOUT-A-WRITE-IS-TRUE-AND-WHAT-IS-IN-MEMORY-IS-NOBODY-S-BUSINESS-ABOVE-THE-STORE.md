# PROPOSAL — an answer about a write is true, and what is in memory is nobody's business above the store

**Status:** DRAFT 3 — 2026-11-19, **Amendment 2 — 2026-11-21 (§15)**. DRAFT 2 was built by one host's kernel and its browser host through a six-step
store round. DRAFT 3 is what that round found (§12): **a binding is observable from its commit and not before**,
and what a crash test can and cannot show. Every other section is DRAFT 2's. DRAFT 1's history is §10. **Amendment 1 (2026-11-20, §13)** carries the loading
rule's four further homes, lists memory-only as a composition, and adds what a deployment states about its store. **Partly folded
(2026-11-20, §14):** the loading rule's removal only — `SYSTEM-COMPOSITION` 1.10, `EXTENSION-ATTESTATION` 1.10,
`EXTENSION-COMPUTE` 3.38, `GUIDE-RESTART-AND-PERSISTENCE`. Everything else is DRAFT 3 as amended and is not folded.
Hosts may build it now (proposal → build → validate → fold). Refiled from `active/core/` to `active/extensions/`: everything it edits
is extension, SDK or guide text. The two core sentences it needs ride the core revision
`PROPOSAL-POST-0.8.3.33-K-LOSING-STATE-NEVER-WIDENS-AUTHORITY-A-ROOT-IS-HONORED-ONLY-WHILE-ITS-ISSUER-HOLDS-ITS-RECORD`
(§6).
**Proposes:** edits to `specs/SYSTEM-COMPOSITION.md` §2.2, §2.7, §2.7A, §6.7 (opening), §6.7.1, §6.7.2, §6.7.4.1, a new
§6.7.6, and §8's checklist · `specs/extensions/EXTENSION-QUERY.md` §3.3 · `specs/sdk/SDK-OPERATIONS.md` §2.7, §2.7.1,
§3.2, §3.3 · `guides/GUIDE-PERSISTENCE.md` §3, a new §3a and §3b, §8.3 · `specs/extensions/EXTENSION-ATTESTATION.md` §5.7 · `specs/extensions/EXTENSION-COMPUTE.md` §7.1, §10.2 ·
`specs/extensions/EXTENSION-QUERY.md` §9.1 · `guides/GUIDE-PERSISTENCE.md` §3c (Amendment 1) · `guides/GUIDE-RESTART-AND-PERSISTENCE.md` §7, §1,
§3 · the glossary's *synchronous* and *synchronous consistency* entries.
**Configuration space:** adds none. Which composition a peer's storage uses, how strongly it keeps a write, and what it
keeps in memory stay the implementation's (§6.7.5). This proposal makes the text say so in every place it is read.
Amendment 1 adds no choice either: it asks a deployment to state the ones it already makes (§13.3).
**Rests on:** core §6.10 (per-binding atomicity: the commit is the state crossing) · core §3.3 (`207`, `500
storage_error`, `507 storage_full`) · core §1.11 (the contract is at the boundary) · SYSTEM-COMPOSITION §1.1 (Store then
Bind), §1.3 (Phase 1 and Phase 2), §2.7 (consumer failure: post-commit, a halt is `207`). **It adds no mechanism.**
It restates where the text already ruled, in the places the text is read.

## 1. The problem

The landed text describes **one** way to build a store — a memory store whose writes a persistence consumer at
position 0 mirrors to a durable backend — **and reads as if it were the only one.** The second conformant way, a
store that *is* the durable backend (core §1.10's *persistent-only*), appears in one §6.7.5 bullet and in core §1.10. Implementers built to
the text they read, and three hosts met the same seven gaps:

1. **§6.7.4.1 requires the whole state in memory.** *"Persistence implementations MUST hydrate the in-memory stores at peer
   startup … reads both persisted content and persisted location-index entries into memory."* §6.7.5, one heading
   later, grants the opposite freedom. §8's checklist repeats the MUST, and `GUIDE-RESTART-AND-PERSISTENCE` §3 teaches
   every handler to rebuild its in-memory structure from a full scan at start. **A peer that obeys holds every entity
   it has ever stored**, and one whose working set exceeds memory cannot conform.
2. **§2.2 and §2.7 teach persist-before-apply.** *"Durability before visibility"*, *"content is durable before any
   consumer observes it"*, *"a write that didn't persist must not be visible to downstream consumers"*, and the
   checklist's *"abort the operation on failure"* read as a veto over the write. §2.7's consumer rules are post-commit:
   a halting consumer at position 0 stops the chain and the write answers `207` (§2.7, and the v7.0 cascade review's
   *"persistence is not a privileged case"*). The sentences are true **of the consumers after position 0**, and say it
   nowhere.
3. **A refused bind leaves content behind, and nothing says so.** A `tree_put` runs Store then Bind (§1.1). A Bind that
   fails after a new Store has fired the content-store event, so content consumers ran and the bytes may remain,
   unbound.
4. **`207` is called success in four places.** §2.7, §2.7A, QUERY §3.3 (*"after a tree write returns successfully …
   MUST reflect"*) and the glossary's *synchronous consistency*. A halt at position 0 skips query at position 1, so a
   `207` is exactly the write a query index may not reflect.
5. **The SDK cannot carry the outcome.** `put` returns *"the content hash"* (SDK §3.2), so a `207` has nowhere to go
   on the dispatched road either. L0 is defined as *"synchronous read/write"* (§2.7), which on an event loop reads as
   *"must not wait"*. And no text says what an L0 write reports at all.
6. **Nothing says what the store itself must be able to say.** That a write, a read, a listing and a check whether an
   entity is still held can each fail and say so; that a failure is never an absence; that a wait belongs inside the commit or inside a
   consumer, never at the reply. `GUIDE-PERSISTENCE` §3 cites *"the store trait"* in SDK §16.4, which contains none,
   and §8.3 defers browser storage *"until an impl commits to an approach."*
7. **Smaller defects.** §6.7.2's path lock is written for the mirror composition and held through the final consumer,
   which can re-enter. §2.7A's *"no protocol footprint … wire messages"* is false once a `207` names consumers. §2.7
   calls subscription asynchronous while §2.2 and SUBSCRIPTION place it at position 8 of Phase 1.

**The cost** is answers that are false in both directions — *saved* for bytes a crash loses, *failed* for bytes a
retry saves — and a scaling ceiling the protocol never asked for.

## 2. The model, stated once

**Two compositions are conformant, and a peer may combine them.**

| | **Persistent** — the store is the durable backend | **Mirrored** — a memory store, mirrored by a persistence consumer at position 0 |
|---|---|---|
| the commit (Store + Bind) | lands on the durable medium | lands in memory |
| a commit failure | the write did not land: `500 storage_error` / `507 storage_full` | the same |
| a persistence-consumer failure | — (none is registered, or it mirrors a second copy) | a **halt**: the write landed and stays, later consumers are skipped, `207` names the consumer |
| after a crash | every committed write | every write whose mirror completed |
| combined | a durable store plus a mirror consumer for a second copy | |

- **What an answer guarantees is order, not time.** `200`: the commit happened and every Phase 1 consumer completed.
  `207`: the commit happened, and the envelope says where the chain stopped. `500`/`507` from the commit: nothing was
  bound. **No step is time-bound by the protocol.** A store or a consumer takes as long as its medium takes. A store
  MAY bound its own wait and refuse, provided nothing landed — the refusal is then true. A caller whose own deadline
  runs out learns *unknown* (core §6.11(c)).
- **There are exactly two places a wait belongs: inside the commit, or inside a Phase 1 consumer.** A wait at the
  reply, outside both, is not in the model.
- **What is held in memory is latency.** No answer depends on it (§6.7.5).

## 3. The edits — `SYSTEM-COMPOSITION`

### 3.1 §6.7 opening: two compositions, not one

Replace the first paragraph and its bullets (*"Persistence is treated as a transparent consumer-only extension …"*
through *"memory-only behavior is unchanged."*) with:

> A peer's storage takes one of two conformant compositions, or both:
>
> - **Persistent.** The content store and location index **are** the durable backend. The commit (§1.1's Store and Bind)
>   lands on the durable medium, and no persistence consumer is needed.
> - **Mirrored.** A memory store, mirrored by a persistence consumer at position 0 on both event types
>   (§2.2, §2.7). The content-store consumer mirrors every entity addition, tree-bound or not. The tree-change consumer
>   mirrors the location-index update.
>
> A peer may combine them: a durable store with a mirror consumer for a second copy. A memory-only peer registers no
> persistence consumer. **§6.7.1, §6.7.2 and §6.7.4.1 describe mirrored deployments; in persistent ones their
> obligations are met by the commit itself.** §6.7.6 holds for every composition.

### 3.2 §2.2: position 0's reason is placement, not veto

- The tree-event list, line 0: *"(mirror store+bind to durable backend; absent if memory-only)"* → *"(mirrored
  deployments only, §6.7; absent in persistent and memory-only ones)"*.
- The content-event list, line 0: *"(durability before visibility; if configured)"* → *"(mirrored deployments only,
  §6.7)"*.
- Replace *"Persistence fires first so that content is durable before any consumer observes it. Query runs after
  persistence so that an index lookup is never stale relative to what's on disk."* with:

> Persistence fires first so that **no later consumer acts on a write its mirror has not taken**: a halt at position 0
> skips every consumer after it (§2.7). The write itself has landed in the peer's store and is visible to reads; the
> `207` tells the caller the mirror did not complete.

### 3.3 §2.7: the consumer rules, said for persistence too

- *Error return to tree.put*, last sentence: replace *"Callers treating status as binary accept/reject SHOULD accept
  both 200 and 207; callers needing strict cascade completion distinguish them."* with:

> A `207` means the write landed; whether that suffices depends on what the caller needs. A caller that needs a
> consumer's effect — a query index current, a mirror taken, a notification sent — reads `consumers_skipped` and
> `consumers_halted`.

- *Phase 2 consumers*, first sentence: *"Asynchronous consumers (subscription at position 8, telemetry, audit, external
  bridges) run post-return."* → *"Asynchronous consumers (telemetry, audit, external bridges, and subscription's
  delivery to remote peers) run post-return. Subscription's matching runs at position 8 of Phase 1 (§2.2)."*
- Replace the last paragraph (*"Persistence at position 0 … must not be visible to downstream consumers."*) with:

> **Persistence at position 0** on either event type MUST be Phase 1. A persistence-consumer failure is a halt like any
> other (above): the write landed and stays, the consumers after position 0 are skipped, and the write answers `207`
> naming the persistence consumer. **It is not a refusal.** A write the commit itself could not make is a refusal,
> `500 storage_error` or `507 storage_full` (§6.7.6), and lands nothing.

### 3.4 §2.7A: `207` is partial, and it has a footprint

- *Status 207*, last two sentences: replace *"Callers that only need binary success/failure SHOULD treat both 200 and
  207 as success. Callers that need to know which consumers ran read the `system/tree/partial-result` envelope."* with
  *"The write landed. A caller that needs to know which consumers ran reads the `system/tree/partial-result`
  envelope (§2.7)."*
- *No protocol footprint*: append *"The exception is a halt: a `207`'s envelope names consumers on the wire, so a
  consumer's name is observable to the caller (the names rule above)."*

### 3.5 §6.7.1: the argument for mirrored deployments, scoped

- Heading paragraph: *"A baseline crash-safety property emerges from the combination of:"* → *"In mirrored
  deployments, a baseline crash-safety property emerges from the combination of:"*.
- Item 1: *"caller sees OK only after persistence commits."* → *"a `200` means the mirror completed; a mirror failure
  is a halt answering `207` (§2.7)."*
- Item 3: *"Startup hydration (memory rebuilds from persistence on peer init)."* → *"Startup readiness (§6.7.4.1)."*
- After *"…State converges either way."* add: *"In persistent deployments the same argument holds with the commit in place of
  the mirror."*
- WAL paragraph, after *"accept-before-durable semantics (returning OK before persistence completes)"*, add: *"— a
  valid deployment whose `200` claims the commit and the chain, never the medium; it SHOULD say so where the
  deployment is described"*. Append to the paragraph: *"Group commit — one medium commit for many writes — belongs
  inside the store, which answers each write when the commit holding it completes."*

### 3.6 §6.7.2: scoped, and the re-entrance hazard

- First sentence: *"If the memory store is accessed concurrently with emit processing"* → *"In mirrored
  deployments, if the memory store is accessed concurrently with emit processing"*.
- Append:

> *Informative.* A consumer that dispatches outward while the lock is held, and is re-entered for the same path,
> deadlocks; an implementation using this lock releases it before such a dispatch, or does not hold it across
> consumers that dispatch. In persistent deployments the commit's own isolation serves the purpose and no emit-wide
> lock is needed.

### 3.7 §6.7.4.1: readiness, not loading into memory

Replace the heading and both paragraphs with:

> #### 6.7.4.1 Startup readiness
>
> A peer with durable storage MUST make its durable state **readable** before it accepts external EXECUTEs: every
> persisted entity and location-index entry is then answerable by a read, from memory or from the medium, as §6.7.5
> leaves to the implementation. **Nothing requires the state to be loaded into memory.** A derived index (query,
> attestation, a handler's routing structure) answers only once it is current, whether it was persisted with the data,
> rebuilt, or is rebuilt incrementally on first use.
>
> In mirrored deployments, readiness is usually reached by hydration — reading the mirror back into the memory
> store. That runs during peer initialization, outside the emit pathway.

### 3.8 New §6.7.6: answers about storage are true

Insert before §6.7.5:

> #### 6.7.6 Answers about storage are true
>
> Whatever the composition (§6.7) and however much is held in memory (§6.7.5):
>
> 1. **A failed commit lands nothing `[MUST]`.** A write whose commit fails answers `500 storage_error`, or `507
>    storage_full` when the medium reports it is full, and its binding is absent: no later read, consumer or sync
>    observes it. The Store step may already have added the content (§1.1), and that content may remain, unbound.
>    Whether it is then served by hash is the content extension's rule for the peer's topology (EXTENSION-CONTENT
>    §6.4), not the write's. **A binding is observable from its commit and not before `[MUST]`.** Which point is the
>    commit is the store's to declare (§6.7, §6.7.5): the medium's own commit in a persistent composition, or the
>    memory store's apply in a mirrored one, whose medium write is then the mirror. No read, consumer or sync observes a
>    binding at a point the store does not answer as its commit, because a failure after that point would take back a
>    write something already saw. A writer that reads its own write without waiting for its answer gets it by the
>    read waiting on the pending write to that path, never by seeing it early.
> 2. **A read that fails is an error, never an absence.** Core §3.3 states it for every read and listing: a store
>    failure is `500 storage_error`, never *not found* and never a listing missing what the store could not read. It
>    holds equally for a peer-internal check of whether an entity is still held: when it fails, the answer is never *not held*.
> 3. **An actor that cannot establish a fact does not act on either answer `[MUST]`.** A destructive action — a
>    collection, a revocation sweep, an unbind — whose precondition read failed does not proceed, and reports the
>    failure. When a check of whether something is held fails, it is never read as *unreferenced*.
> 4. **No step is time-bound by the protocol.** A store or a Phase 1 consumer takes as long as its medium takes. A
>    store MAY refuse at its own bound, provided nothing landed (item 1).
> 5. **What is held in memory is not observable `[MUST]`.** No answer, status, or ordering — only latency — depends on
>    whether an entity, a body or an index entry is held in memory.
>
> How a store meets this — group commit, a log, a cache, an on-disk index, accept-before-durable with a declared answer — is
> the implementation's. `GUIDE-PERSISTENCE` §3a–§3b describes the common shapes.

### 3.9 §8's checklist

- *"Do your persistence consumers abort the operation on failure (Phase 1 semantics, §2.7)?"* → *"In mirrored
  deployments, does a persistence-consumer failure halt the chain and answer `207` naming it (§2.7)? Does a commit
  failure answer `500`/`507` with the binding absent (§6.7.6)?"*
- *"Does your peer perform startup hydration of both content store and location index before accepting requests
  (§6.7.4)?"* → *"Is your durable state readable — from memory or from the medium — before your peer accepts
  requests (§6.7.4.1)?"*
- *"If your peer has persistence, does it register persistence consumers at position 0 …"* → replace *"If your peer has persistence"*
  with *"If your peer's store is mirrored (§6.7)"*.
- Add: *"Does every read, listing and check of whether an entity is held your store performs either answer or fail with `500
  storage_error`, never an absence (§6.7.6)?"*

## 4. The edits — `EXTENSION-QUERY` §3.3 and the glossary

**QUERY §3.3.** Replace *"after a tree write returns successfully, subsequent queries MUST reflect the write"* with
*"once a tree write's chain has run the query consumer — a `200`, or a `207` that does not name query among
`consumers_skipped` — subsequent queries MUST reflect the write. A write whose `207` skipped query is reflected once
the index is next made current (rebuild, or a later write to the path); the peer surfaces the halt (SYSTEM-COMPOSITION
§2.7)."*

**Glossary.**
- *synchronous*, sense 1: append *"Order, not atomicity: a Phase 1 consumer runs after the commit, and its failure
  does not undo it."* Sense 2 is rewritten to follow SDK §2.7 (below): *direct*, a read or write without handler
  dispatch, which may wait.
- *synchronous consistency*: follows QUERY §3.3 as rewritten.

## 5. The edits — `SDK-OPERATIONS`

### 5.1 §2.7, Level 0: direct, and it reports what happened (W-3)

Replace *"Synchronous read/write to the peer's content store and location index. No handler dispatch."* with:

> Direct read/write to the peer's content store and location index, without handler dispatch. **Direct is not
> synchronous**: a read or write may wait for its medium, and an SDK exposes it in whatever form its language waits in.
> **An L0 write reports what the commit and the chain did `[MUST]`** — committed, committed with a halt (the
> `system/tree/partial-result` of SYSTEM-COMPOSITION §2.7A), or refused (`storage_error`, `storage_full`) — in the
> SDK's idiom. A halt is a fact about the write, not about the road it took, and an L0 road that drops it reports
> *saved* for a write whose chain stopped. An L0 read that fails is an error, never an absence (§6.7.6).

### 5.2 §2.7.1, the table

- *Render-time reads (sync UI)* — the *Why* becomes: *"Read-only. A render that cannot wait reads the last value a
  live subscription delivered, never a store probe; a value not yet delivered renders as not-yet-loaded, never as
  absent."*
- *Pre-runtime state seeding* — *"Yes, with rationale"* → *"Yes, for state no person is shown and no peer observes.
  State a person is told about is written as an operation (L1), so its outcome reaches them."*

### 5.3 §3.2 `put`: the signature carries the outcome

- `put(path, type, data) → hash` → `put(path, type, data) → (hash, outcome)`.
- *Returns:* *"The content hash of the stored entity, and the write's outcome: committed, or committed with a halt
  (`207`, with its `system/tree/partial-result`). A binding MAY carry the outcome in its language's idiom, provided a
  halt is never indistinguishable from a full commit."*
- *Errors* gains *"500 `storage_error` — the commit failed; nothing was bound"* and *"507 `storage_full`"*.
- The same applies to `put_cas`.

### 5.4 §3.3 `list`, the L0 note

Append to *L0 vs L1 list shapes*: *"Whatever the shape, a listing that fails partway is an error, never a
shorter listing (SYSTEM-COMPOSITION §6.7.6). An L0 listing MAY be incremental — a cursor or an iterator — rather than
one collection."*

## 6. Core sentences — carried by `-K`, not here

Two rules this proposal relies on belong in the core, because a core-only peer answers reads and writes too:

- **A store failure is `storage_error`, never an answer of absence.** Already in `-K`'s §3.3 replacement.
- **…and never a listing missing what the store could not read.** `-K`'s sentence covers `404`; a shortened
  `200` listing is the same defect. Added to `-K` as an amendment before receipt (its §11.1).

The halt sentence for §6.10, `survives`, the §1.10 pointer, the restart and restore procedures and the
`system/connection/*` boot sweep are also `-K`'s, and its §9 routes their guide companions. **This proposal does not
repeat them.** DRAFT 1's §3.8 is withdrawn for that reason.

## 7. The edits — the guides

### 7.1 `GUIDE-PERSISTENCE` §3: backends and compositions

- Table, *Future backends* row: *"The store trait is normative; backends are implementation-defined per
  SDK-OPERATIONS §16.4."* → *"IndexedDB and OPFS for the browser, an embedded KV, custom. What every backend must make
  true is SYSTEM-COMPOSITION §6.7.6; the store's internal interface is the implementation's (§3a)."*
- Add after the decision flow: *"Each backend is used in one of two compositions (SYSTEM-COMPOSITION §6.7): as the
  store itself (**persistent** — SQLite in every reference peer today), or as the mirror behind a memory store
  (**mirrored**). Persistent is the simpler one to make true; mirrored trades a crash window for write
  latency, and its `207` says when the mirror did not complete."*

### 7.2 New `GUIDE-PERSISTENCE` §3a: what a store must be able to say

> The protocol names no store interface. It names answers, and an interface that cannot express an answer cannot give
> it. Whatever its shape, a store's interface must be able to say:
>
> - **a write failed, and nothing was bound** — a write and a bind each return a result, not unit;
> - **a read failed** — distinct from *absent*. A `(value, found)` pair cannot say it; a `Result<Option<_>>` or an
>   `(value, found, err)` can;
> - **a listing failed** — distinct from *empty* or *shorter*. A listing that stops early on an error returns the
>   error;
> - **a check of whether an entity is held failed** — distinct from *not held* (SYSTEM-COMPOSITION §6.7.6 item 3);
> - **a delete failed** — distinct from *nothing was there*.
>
> And it must not lie by construction:
>
> - **No panic and no abort on a storage error** in a peer that serves others: the error is a `500`, not a stopped
>   process.
> - **Nothing applied stays applied when the commit fails.** A store that writes memory first and the medium second
>   undoes the memory write, or writes the medium first.
> - **A wait belongs in the commit.** Group commit lives in the store, which answers each write when the commit that
>   holds it completes — never a queue that answers first and commits later, unless the deployment declares that its
>   `200` does not claim the medium (SYSTEM-COMPOSITION §6.7.1).
>
> A reviewer checks this once, at the interface, rather than at every call site.

### 7.3 New `GUIDE-PERSISTENCE` §3b: a working set larger than memory

> A memory-only peer, and a peer whose whole tree fits comfortably in memory, are valid deployments and need none of
> this. A peer over a real file tree, a large application, or a constrained device (a browser tab, a phone) does. The
> protocol requires nothing here (SYSTEM-COMPOSITION §6.7.5); these are the shapes storage engines have used for
> decades, applied to this one.
>
> 1. **The medium is the system of record, and memory is a bounded cache over it.** That holds for the location index
>    and the entity headers as much as for bodies. An index kept whole in memory grows with the number of entities —
>    not their size — and a file tree's count is unbounded in practice. An unbounded cache is a leak by construction
>    (`GUIDE-IMPL-DISCIPLINE` §4.1.1, item 4).
> 2. **Keep the index in an on-disk ordered structure** (a B-tree, an LSM tree, or the medium's own index: SQLite's
>    tables, IndexedDB's object stores) and cache its pages. A path lookup and a prefix listing are then range reads
>    on the medium.
> 3. **Answer `has` without the whole index in memory.** A compact filter over held hashes (a Bloom filter, say) answers most
>    *absent* cases from memory; a *maybe* is confirmed on the medium.
> 4. **List with a cursor, and let it fail.** A listing that returns one collection materializes a whole directory. A
>    cursor bounds memory to a page and carries a storage error to the caller (§3a). The tree's own listing already
>    pages (core `system/tree:get`, `limit`/`offset`).
> 5. **Persist derived indexes with the data, or rebuild them incrementally.** A handler's routing structure, a query
>    index or an attestation graph rebuilt by a full scan at startup makes boot cost the whole tree and puts the scan
>    in memory. Writing the index entry in the same commit as the binding, or rebuilding from a checkpoint, does not
>    (`GUIDE-RESTART-AND-PERSISTENCE` §3).
> 6. **Stream large bodies.** CONTENT chunks a large body. Reassembling it into one buffer to serve it undoes that;
>    serve the chunks in order.
> 7. **Commit the content and the binding that names it together.** Where the medium has transactions, one transaction
>    holds both. Where it does not, write the content first: an orphan is garbage, never a wrong answer.
> 8. **Measure what is in memory.** Count the cache, the part of the index in memory and any write queue, and report them
>    where the peer reports its health. A bound that is not measured is not a bound.
>
> Making a read able to wait is the expensive change, because it reaches every call site. **Make every store read
> able to wait from the start** — body, header, index lookup and listing — even on a backend that never does, and the
> choice of what stays in memory becomes a cache policy rather than a rewrite.

### 7.4 `GUIDE-PERSISTENCE` §8.3

Replace *"Specific WASM persistence specifics land when an impl commits to an approach."* with: *"IndexedDB and OPFS
have no synchronous API from the page. A browser store therefore needs reads and writes that can wait (§3b's last
paragraph), commits only when the medium has (IndexedDB's transaction `complete` event, under the durability setting
the deployment chooses), and an index that does not grow without bound (§3b items 1–4). What it must make true is
SYSTEM-COMPOSITION §6.7.6."*

### 7.5 `GUIDE-RESTART-AND-PERSISTENCE` §1 and §3

- §1: *"(SYSTEM-COMPOSITION §6.7.4 mandates that derived state rebuild after hydration; …)"* → *"(SYSTEM-COMPOSITION
  §6.7.4.1 requires that derived state answer only once it is current; …)"*.
- §3, the pattern paragraph: *"At start, the handler reads its tree entries and rebuilds its in-memory structure."* →
  *"The structure is derived from the tree. It is rebuilt at start, rebuilt incrementally on first use, or persisted
  with the data it indexes — and it answers only once it is current. A full scan at start is the simplest of the
  three and the one that does not scale (`GUIDE-PERSISTENCE` §3b item 5)."*
- §3, the *Query* row's *Tree source* *"content store + tree (full scan)"* → *"content store + tree (a full scan, or
  the persisted index)"*.
- §3, *Existing spec material*, first bullet: re-quote §6.7.4.1 as rewritten.

## 8. Conformance

**Sites:** §6.7.6 items 1, 3, 5 (item 2's site is core §3.3, checked under `-K`) · SDK §2.7's L0 write outcome · SDK §3.2's outcome · QUERY §3.3.

**Requirements a check set must satisfy** (arch specifies, the anchor and the implementers write and run). Every
storage-failure row is written **from the contract against an injected failure**, never from one kernel's observed
behaviour: the two reference kernels' storage defects are complementary, and a row written from either passes the
other for the opposite reason.

| cell | drive | expect |
|---|---|---|
| failed bind | inject a bind failure on `tree:put` | `500 storage_error` (or `507`); a following `get` is not the new hash; content may remain |
| failed unbind | inject on `tree:delete` | `500 storage_error`; the binding is still there |
| failed read | inject on `get` of a bound path | `500 storage_error`, never `404` |
| failed listing | inject partway through a listing | `500 storage_error`, never a shorter `200` |
| consumer halt | a registered Phase 1 consumer that fails | `207`; binding present; later consumers skipped and named |
| L0 halt | the same through the SDK's L0 write | the SDK reports the halt, distinguishable from a full commit |
| cold and warm | the same reads against a cold and a warm store | identical answers |
| not before the commit | a write whose commit is held open (an injected delay), and a read of its path issued meanwhile; then the commit fails | the read answers the prior state or waits; it never answers the new hash. After the failure, no read answers it |
| a write survives what it was answered for | answer a write, then lose what the store's declared commit does not cover (§6.7.1) | the answered write is present |

**What a crash harness can show, stated so a row is not read as more (DRAFT 3).** Killing the process keeps the
operating system's page cache. So a kill catches **an answer given before the commit**, and never **a commit that
was not flushed**: a build whose commit is relaxed passes it. The second needs a loss below the process (a host power
cut, a virtual disk dropped without flush), or an injected loss at the store's medium boundary. A row says which of
the two it drives. A gate whose post-crash assertion reads through a credential the crash invalidated asserts
nothing about the peer: it must present the credential under test and require its specific answer.

**State:** authored; not yet exercised. Every row needs a declared fault-injection profile — a test mode in which the
peer under test fails its store on command — which no seat has today. Defining it is part of building this draft.
Pinned after two seats exchange it.

## 9. What a builder will find, and what this does not do

**Reading the reference stores against §6.7.6 and §3a–§3b turns up each kind of gap** (read 2026-11-18; findings
against a draft, not conformance failures):
- reads with no error channel (`(T, bool)`, a `Vec` listing), so a storage error becomes an absence or a short list;
- a delete with no error arm, answering `404` for a storage failure;
- index reads that abort the process on a storage error;
- derived indexes rebuilt by a whole-tree listing at startup;
- an index held whole in memory over an on-disk medium;
- a blob reassembled into one buffer;
- content and binding committed separately.

**This does not:**
- specify a store interface, a rule for what is held in memory, a cache bound or a size line (core §1.11, §6.7.5). §3a and §3b are
  guidance;
- add transactional rollback to the tree. A commit that fails never landed; nothing is undone;
- define a collection policy (`GUIDE-GC`);
- revive `EXTENSION-DURABILITY`, which is retired;
- restate anything `-K` carries (§6).

## 10. History

**DRAFT 1 (2026-11-17)** framed a persistence failure as a refusal (*never `207`*) and made `binding_committed`
mean durable. That re-privileged persistence, which the v7.0 cascade review had rejected (*"persistence is just
another consumer"*), and it was withdrawn the same day, before any seat built it.

| DRAFT 1 | DRAFT 2 |
|---|---|
| §1 items 1–2 (a persistence failure is a success; accept-before-durable is invisible) | **reframed** as §1 items 2 and 4: the text teaches persist-before-apply, and calls `207` success |
| §3.1 *never 207* · §3.2 `binding_committed` = durable · §3.3 remove accept-before-durable | **withdrawn**. §3.3 keeps §2.7's consumer rules and says them for persistence; §3.5 keeps accept-before-durable, declared |
| §3.4 readiness, not loading into memory | **kept and widened** (§3.7): readiness for every durable peer, not only a mirror; the checklist and the restart guide follow |
| §3.5 items 1–3 | **withdrawn** |
| §3.5 item 4 (a failed read is an error) | **kept and widened** (§3.8 item 2): listings and check of whether an entity is helds |
| §3.5 item 5 (what is in memory is not observable) | **kept** (§3.8 item 5) |
| §3.6 L0 is direct | **kept**, plus **W-3**: L0 reports the outcome (§5.1) |
| §3.7 GUIDE-PERSISTENCE | **kept** without the topology pointer, plus §3a and §3b |
| §3.8 core §1.10 | **withdrawn**: `-K` carries it |
| — | **added:** two compositions in §6.7; F264's four homes; F265; F267 and W-2; F268; F270; W-1; W-4; *no step is time-bound* and a store's own bound; SDK §3.2's outcome; the working-set guidance |

## 11. Review — the seven questions (arch, 2026-11-18, before any seat reads it)

**1. Rules added and removed.**

| rule | landed sentence it replaces | kind |
|---|---|---|
| §6.7.4.1 readiness `[MUST]` | *"MUST hydrate the in-memory stores … into memory"* | **reversal**: the obligation becomes readable, not loaded |
| §2.7 persistence is a halt, never a refusal `[MUST]` | *"MUST be Phase 1 with abort-on-failure: a write that didn't persist must not be visible to downstream consumers"* | **restatement** of §2.7's own halt rule and the v7.0 cascade ruling; the old sentence read as a veto |
| §2.7 and §2.7A: a `207` is not called success | two SHOULDs (*"SHOULD accept both"*, *"SHOULD treat both … as success"*) | **removal** of two SHOULDs |
| QUERY §3.3 consistency `[MUST]` | *"after a tree write returns successfully … MUST reflect"* | **reversal, narrowed**: the landed MUST cannot hold for a `207` that skipped query |
| §6.7.6 item 1, a failed commit lands nothing `[MUST]` | none in SYSTEM-COMPOSITION; implied by core §6.10 | **addition** |
| §6.7.6 item 3, no action on an unestablished fact `[MUST]` | none (`GUIDE-GC` §7.1 says only *roll back, not partially reap*) | **addition** |
| §6.7.6 item 5, what is in memory is unobservable `[MUST]` | none; §6.7.5 grants the freedom without its converse | **addition** |
| SDK §2.7, an L0 write reports its outcome `[MUST]` | *"Synchronous read/write …"* | **addition** with a reworded definition |
| SDK §3.2, `put` returns the outcome | *"Returns: The content hash"* | **reversal** of a signature |
| §6.7.1 an accept-before-durable peer SHOULD say so | none | **addition** (SHOULD) |

**2. Remove-one.** Item 1: lose it and a refused write may stay visible (a browser store built exactly that). Item 3: lose
it and a check of whether an entity is held, failing, reaps live data (a reference kernel answers *not held* on a SQL
error). Item 5: lose it and §6.7.5's freedom lets an unloaded entity read as absent (a browser application hit this
one layer up). L0 outcome: lose it and a person is told *saved* for a write whose chain halted (an SDK host did
this). `put` outcome: the same on the dispatched road. The accept-before-durable SHOULD: lose it and such a peer's
`200` is indistinguishable from a committed one to whoever runs it. That is the
weakest of the six, kept because §6.7.1 already permits accept-before-durable and this only asks that it be said. **§6.7.2's
lock SHOULD is dropped to an informative note**: nothing landed is lost without it, and its deadlock is not driven.

**3. Derivation.** No new mechanism. Every rule is expressed with landed parts: the commit (core §6.10), the halt and
`207` (§2.7, §2.7A), `storage_error`/`storage_full` (core §3.3), and the SDK's existing L0/L1 split.

**4. Defect first.** Shown in built peers, each read in its own source (§9's list): a browser store whose write was
visible and then refused; a failed delete answering `404`; a listing with no error channel; a check of
whether an entity is held answering, on an error, *not held*; *saved* reported for a document that never bound; an index held
whole in memory over IndexedDB and OPFS. And in text: §6.7.4.1 against §6.7.5.

**5. The ledger.** MUSTs: +4 (items 1, 3, 5; the L0 outcome), −0 net from the rewrites (§6.7.4.1, §2.7 and QUERY §3.3
each replace one with one). SHOULDs: +1 (accept-before-durable), −2 (`207` as success). An extension-tier proposal that adds
four MUSTs owes each a remove-one answer, given in question 2.

**6. Reduction verdict.** **Merged**: item 2 now points at core §3.3 (as `-K` amends it) instead of restating it.
**Dropped**: §6.7.2's SHOULD. **Already covered elsewhere, and so not here**: the restart, restore and boot-sweep text
(`-K` §9), and DURABILITY (retired). Searched: `specs/`, `guides/`, `entity-core-protocol/specs/`, the glossary, and
the archive's `v7.0-core-revision` cascade and persistence documents (analysis 11-17 (c) §1).

**7. Band and regime.** The answers (§6.7.6, the SDK outcome) are Band A: the core's own codes, and every designer
reaches the same rule. What a store holds in memory, its index structure, and its cache are deliberately **not**
specified (P9): they are the deployed world's, and §3a–§3b are guidance about them, never structure.

## 12. DRAFT 3 — what the store round found

One kernel built DRAFT 2 §5.1, §5.3, §5.4 and §6.7.6 items 1 and 3 in a six-step round, and its browser host built on
every step. Building found three things the draft did not say.

| from | finding | DRAFT 3 |
|---|---|---|
| the browser host | a fire-and-forget write had to stay visible before its commit, because the app writes a row and reads it in the same pass; a write held invisible until its commit broke three end-to-end rows on IndexedDB | **A binding is observable from its commit and not before** (§3.8 item 1). The store declares where its commit is. A writer that reads its own write early gets it by the read **waiting** on the pending write, never by seeing it before the commit. This is §3b's *make every read able to wait*, used for the case that asked for an exception. A host that wants the in-memory apply to be the commit declares a mirrored composition and inherits its rules: the medium write is the mirror, its failure is a halt, and across a restart `-K` K5's mirrored branch applies |
| the browser host | the crash gate passed a build whose commit was relaxed, because a process kill keeps the page cache. Its revocation assertion read through a credential the kill had invalidated, so it passed whatever the peer said | **§8 says what a kill can show** and adds two rows. A kill gate catches an answer before the commit, never an unflushed commit |
| the kernel | the index reads that wait and fail are built this round, and a listing is a paged cursor. **The bound on an index that grows with the tree is a stated limit until after the release**, reported through the store's health | **No text change.** §3b already makes a bound the implementation's and asks every read to be able to wait. The limit is recorded here so it is not read as unknown |

**What changed against the four sections the kernel built against** (so its build is re-taken against these, not the
DRAFT 2 text):
- **§3.8 item 1:** gains *observable from its commit and not before*, and how an early read is served (it waits).
  Item 3 is unchanged.
- **§5.1, §5.3, §5.4:** unchanged.
- **§8:** two rows and the crash-harness paragraph, added.

**The seven questions, for the delta.** Rules added: one MUST (observable from its commit), replacing nothing landed;
remove it and a failed commit can take back a write a reader already saw, which §6.7.6 item 1 forbids in words but
did not pin in time. Derivation: the commit (core §6.10) and §3b's waiting read. Reduction: the bound needs no text
(already §3b). Band A.

## 13. DRAFT 3 Amendment 1 — every home of the loading rule, memory-only as a composition, and what a deployment states

**Why.** §3.7 removes *"MUST hydrate … into memory"* from `SYSTEM-COMPOSITION` §6.7.4.1, and §3.9 and §7.5 follow it
into the checklist and the restart guide. **Four more sections state the same model, and DRAFT 3 does not reach
them**, so a fold of DRAFT 3 alone would leave a peer reading a loading or scanning rule in each. The search was by
subject (startup loading, rebuild at start, full scan, in-memory index) across `specs/` and `guides/`. Two further
gaps were filed against DRAFT 3 and are closed here: memory-only is not listed as a composition, and §7.1 states a
build fact. And the store's guide text says what a store must say about each write, but not what a deployment must say
about itself (`EXPLORATION-A-PEERS-BOUNDS-ARE-ITS-RUNTIMES-WHAT-THE-PROTOCOL-FIXES-WHAT-A-PEER-DECLARES-AND-HOW-A-SYSTEM-GROWS-PAST-ONE-PEER`
§3–§4).

### 13.1 The four further homes

- **`EXTENSION-ATTESTATION` §5.7, *Persistence and rebuild*.** Replace *"Per `SYSTEM-COMPOSITION.md` §6.7.4 (Startup
  hydration), persistence rehydrates the content store and tree on peer initialization; query indexes and other
  derived state — including ATTESTATION's required indexes — rebuild after hydration completes."* with *"Per
  `SYSTEM-COMPOSITION.md` §6.7.4.1 (Startup readiness), a peer's durable state is readable before it serves, and
  derived state — including ATTESTATION's required indexes — answers only once it is current."* In the next
  sentence, *"rebuild by walking `system/attestation` entities in the tree after hydration"* → *"rebuild by walking
  `system/attestation` entities in the tree"*.
- **`EXTENSION-COMPUTE` §7.1, *Index persistence and rebuild*.** Replace *"On peer restart, the compute handler MUST
  rebuild the dependency index by scanning for installed subgraphs:"* with *"On peer restart, the dependency index
  MUST be current before the compute handler evaluates or triggers any subgraph. Rebuilding it by scanning the
  installed subgraphs, as below, is one way; persisting it with the subgraphs it indexes is another
  (`SYSTEM-COMPOSITION` §6.7.4.1):"*. §10.2's *"Dependency index rebuild on restart (§7.1)"* → *"Dependency index
  current after restart (§7.1)"*. **The obligation is unchanged in what a caller observes.** What it no longer fixes
  is the method.
- **`EXTENSION-QUERY` §9.1, *In-Memory Indexes* (implementation notes).** After *"for 1,000,000 entities, seconds."*
  add: *"That cost grows with the entity count and is paid at every start. §9.2's SQL backend, or any index persisted
  in the same commit as the data, avoids it (`SYSTEM-COMPOSITION` §6.7.4.1)."*
- **`GUIDE-RESTART-AND-PERSISTENCE` §7, question 1.** *"The handler reads the tree to rebuild any in-memory shadow at
  start."* → *"Any in-memory shadow is derived from the tree: rebuilt at start, rebuilt on first use, or persisted
  with the data, and it answers only once it is current (§3)."* And in §3's table, which §7.5 already edits, **remove
  the *Impl status* column.** It states which hosts have shipped each pattern, and a guide does not carry build
  state.

### 13.2 Memory-only is a composition

- **§2's table** gains a first column, **Memory-only**: the stores are in memory; *the commit* lands in memory; *a
  commit failure* is the same as the others; *after a crash* nothing survives, and the restarted process is a fresh
  peer (`SYSTEM-COMPOSITION` §6.7.4, *"a deployment choice, not a conformance failure"*).
- **§3.1's replacement text**: *"A peer's storage takes one of two conformant compositions, or both:"* → *"A peer's
  storage is memory-only, or takes one of two durable compositions, or both:"*, with a first bullet: *"**Memory-only.**
  The content store and location index are in memory and nothing survives the process. No persistence consumer is
  registered, and §6.7.4's restart equivalence is vacuous for it."* The bullet list's closing sentence *"A memory-only
  peer registers no persistence consumer."* is then removed as redundant.
- **§7.1**: *"(**persistent** — SQLite in every reference peer today)"* → *"(**persistent**)"*. Which hosts use which
  composition is not the guide's to say.

### 13.3 New `GUIDE-PERSISTENCE` §3c: what a deployment states about its store

> Every limit on what a peer holds is a choice its builder made (`SYSTEM-COMPOSITION` §6.7.5); the protocol bounds
> requests, not holdings (core §4.10). A deployment SHOULD state its choices, so that whoever runs it, holds authority
> at it, or compares it with another knows what it gives:
>
> - **the composition** (memory-only, persistent, mirrored, or a combination);
> - **the failure an answered write survives**: none, the process exiting, or the operating system crashing or losing
>   power. A host that relaxes its medium's flush survives the first and not the second, and says so. Surviving the
>   loss of the machine is not a property of one store; it needs a second peer;
> - **its hard bounds** in bytes, in entity count and in body size, and that it answers `507 storage_full` at each;
> - **its soft bounds** and its response to them (`GUIDE-GC` §5.1);
> - **what it keeps in memory**: the index, the headers, a body cache, and their bounds;
> - **what a restart costs**: proportional to its configuration, or to the entities it holds.
>
> The statement is configuration, under `system/config/{concern}` (core §3.13) or wherever the deployment is
> described. What the store currently holds is operational state beside it (count, bytes, reclaimable space). **A
> statement is a claim, not a guarantee**: another peer can read it and cannot verify it. What it buys is a contract
> the peer's own answers are checked against (§8, *a write survives what it was answered for*), and a conformance
> figure that names the deployment it was measured in.

### 13.4 Two additions to `GUIDE-PERSISTENCE` §3a

Append to §3a's *"must not lie by construction"* list:

> - **A copy that can be incomplete answers *have* or *don't know*, never *absent*.** A cache, a mirror in another
>   thread or process, and a snapshot taken while bodies are still being read can each lack an entity the store holds.
>   *Absent* is the store's answer, not the copy's (`SYSTEM-COMPOSITION` §6.7.6 item 5). A snapshot that cannot read a
>   body waits for it or fails; it does not leave the entry out.
> - **A read followed by a write binds on what was read.** A writer that reads a value, derives a new one and writes
>   it binds conditionally: on the hash it read, or on absence for *create if absent*. A blind write after a read is
>   correct only where one writer owns the path, and a peer that syncs or has two front ends does not have one.

### 13.5 The seven questions, for the delta

Rules added: none at `MUST`. 13.1 replaces one method `MUST` (COMPUTE §7.1) with the outcome it was there to secure,
and points three sections at the rule §3.7 already states. 13.3 is a `SHOULD` in a guide. Removing 13.1 leaves four
homes teaching a loading rule the folded §6.7.4.1 no longer has; removing 13.4 leaves the
one failure observed in the store round's browser host without a rule (a mirror's miss read as absent). Derivation:
§6.7.4.1 as §3.7 rewrites it; §6.7.6 item 5; core §6.10's single-path write, which makes conditional binding the
whole of the fix. Band A.

## 14. Partial fold (2026-11-20): the loading rule goes first

**Why ahead of the rest.** The lifecycle folds a proposal once, when it is validated. This part is the exception, and the
reason is its direction: it only **removes** an obligation. `SYSTEM-COMPOSITION` §6.7.4.1's *"MUST hydrate the in-memory
stores"* is known wrong (it bounds every durable peer by its memory), no peer has to build anything to meet the
replacement (a peer that hydrates still conforms), and so there is nothing for a build to validate. The rest of the
proposal adds rules and waits for its builds.

**Folded:**
- `SYSTEM-COMPOSITION` 1.9 → 1.10: §6.7.4.1 as §3.7 rewrites it; §6.7.1 item 3 as §3.5 rewrites it; §8's readiness
  question as §3.9 rewrites it. **One adaptation:** §3.7's *"In mirrored deployments"* is written *"Where a peer serves
  from memory stores backed by a durable mirror"*, because the folded text does not yet define the two compositions
  (§3.1 stays DRAFT).
- **A sixth home, found at the fold:** §6.7.4's *mechanism* paragraph cited §6.7.4.1 as *"store-level hydration"*,
  quoted its removed sentence as *"the blanket clause"*, and restated COMPUTE §7.1 as a rebuild requirement. All three are
  rewritten to the folded text. §13.1's search was by subject across `specs/` and `guides/` and did not reach a
  restatement inside the document it was correcting.
- `EXTENSION-ATTESTATION` 1.9 → 1.10 and `EXTENSION-COMPUTE` 3.37 → 3.38: §13.1's text.
- `GUIDE-RESTART-AND-PERSISTENCE`: §7.5's §1 edit, §3's pattern paragraph (its cross-reference to `GUIDE-PERSISTENCE`
  §3b dropped, as §3b is not folded), §3's *Existing spec material* re-quoted, §13.1's §7 edit and the *Impl status*
  column removed.

**Held, with the rest of the proposal:** `EXTENSION-QUERY` §3.3 and §9.1, and §3's *Query* row (QUERY's derived index
is open in the store round, and its persistence wants its own review); §2, §3.1–§3.4, §3.6, §3.8 (§6.7.6, the new
MUSTs); §5 (SDK); §7.1–§7.4, §13.2–§13.4 (`GUIDE-PERSISTENCE`). **No completeness marker:** this proposal stays in
`active/`.

## 15. DRAFT 3 Amendment 2 (2026-11-21): a listing tells its caller whether it is the whole

From a reference SDK's correction to one of our rows. **`SDK-OPERATIONS` §3.3 lets a binding present a listing's
entries *"provided it carries every entry"*, and never requires it to expose the listing's `count`, `offset` or
`next_page`.** Core leaves `limit`'s default implementation-defined, and an SDK talks to any conformant kernel. So a
binding that drops `count` makes a page indistinguishable from the whole listing, and it is conformant by the letter.
§5's `SDK-OPERATIONS` edits gain:

> **A binding that presents a listing exposes its `count` and `offset` `[MUST]`, so that a caller can tell a page from
> the whole listing.**

⚠ **Not ruled here:** following `next_page`, which is a hash, under
`PROPOSAL-POST-0.8.3.33-L-A-HASH-THE-CALLER-NAMES-IS-AUTHORITY-TO-NOTHING`. A page hash is a name, and a request for
it needs an anchor. That is traced before this folds.


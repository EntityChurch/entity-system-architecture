# PROPOSAL — `SDK-DATA-EXCHANGE`: one entry point, a kind judges, a source only answers, a duty schedules, and obtained bytes are bound as obtained

**Status:** DRAFT 1 — 2026-12-10. For build. It folds when two SDKs from separate lineages meet §1–§4 and the rows
of §7 agree at both.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** sdk.
**Target:** a new `specs/sdk/SDK-DATA-EXCHANGE.md` 0.1. It is the SDK document that
`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` (*DX*) names for
the entry point and for `D21`.
**Requirement:** an application keeps a copy of someone else's data current by registering what it keeps and how to
judge it, and calls one operation when it needs the data. It never writes its own walk, its own scheduler or its own
store path for what it obtained.
**Rests on:** DX §5.0.0, §6.0, §6.0.1, §6.1, §6.2.1–§6.2.4, §6.3.4a, §6.4, §6.5, §6.6, §6.7, §19, §20, §21 ·
`SYSTEM-DATA-EXCHANGE` §2.1–§2.3 (`DX-R8`, `DX-R9`, `DX-R18`) · `SDK-OPERATIONS` §3.2 (the already-constructed
entity), §4.1 · `PROPOSAL-SDK-AN-OPEN-ONLY-EXECUTE-BEGINS-NO-SESSION-FOR-ANYTHING-IT-CAUSES-AND-NEVER-REACHES-THE-WIRE`
(*OPEN-ONLY*) · `PROPOSAL-AN-SDK-DOCUMENT-STATES-THE-SDK-SURFACE-AND-CITES-THE-WIRE-IT-RESTS-ON` §2.
**Counterparty:** the application that embeds the SDK. No other peer can observe any of this; every rule here is
between an application and its SDK.
**Configuration space:** none. Cadence, concurrency and when a pass may dial are the host's, chosen in code.
**Terms:** kind — what an application registers for one class of subject: which records declare its subjects, how
to judge what a source served, and one pass over one subject
**Terms:** duty — the loop that decides when a pass runs over the kept subjects, and records how each went
**Terms:** bind as obtained — store an entity whose bytes came from elsewhere, exactly as they arrived

---

## §0 What this draft takes from the code, and what it does not

Two SDK lineages built this before it was written. **The Rust lineage** has a kind socket and a duty over an entry point
(`ensure_current`, and a `keep` module). **The Go lineage** has three separate loops that meet DX §6.6 without an entry
point, and a source seam (`fetch.Source`). **The code is
input, not the template.** Each obligation below is stated from DX and cites it, and the code is named only where it
showed that the obligation can be built, or showed that one was missing. Every signature here is illustrative. The
obligations are what a binding in any language meets.

**Two lineages, so agreement between them is one reading confirmed once, not independent convergence.** The Rust lineage was designed in one host and lifted
into an SDK, so it counts once.

## §1 Four parts, and who may decide what

| part | decides | never decides |
|---|---|---|
| **the entry point** | which source to ask next, from each source's declared leg; when the walk ends; the result | whether bytes are good, or newer |
| **a kind** | whether served bytes are usable, and how they order against the held copy; how a `shared` subject reconciles; what one pass over a subject does | which source is asked, or in what order |
| **a source** | what it answers, or that it did not serve | anything about what it served |
| **the duty** | when a pass runs, over which subjects, how many at once; what each subject's last pass came to | how a subject is judged |

**[MUST]** An SDK enforces this table by the types it offers, not by review: a source's result has no way to carry a
verdict, and only a kind's verification produces `unreadable` after a decode, `declined` or `unsupported` (DX 20-7).
*Both lineages already do. The Rust lineage's `Source` returns `Answered`, `NotServed` or `NotAttempted`; the Go lineage's
`fetch.Source` returns bytes "as served", and the checks run above it.*

## §2 The entry point (DX §6.0)

One operation. Illustratively: `ensure_current(subject, intent, trigger, held, sources, kind) → report`.

- **[MUST]** Its result is one of `current`, `updated` (with the new value) or `unavailable` (with every attempt and
  its outcome), and `current` and `updated` carry `truncated`, `disagreement` and `behind` (DX §6.0, §6.2.3). **`truncated`
  carries the resumption point**, not only the fact (DX 19-3).
- **[MUST]** It asks unconditionally. Holding a copy is never a reason not to ask (DX §6.0).
- **[MUST]** It hands the held witness and the offered one, with the source each came from, to the kind's comparison,
  and never reads a witness itself (DX 19-1). *same* → `current`; *newer* → `updated`; *older* → that source is
  `behind` and the walk **continues** (19-1a); *diverged* → the kind's reconciliation for a `shared` subject, or
  `disagreement`.
- **[MUST]** It walks the legs in DX's order, the writer live, the writer's publication, then a republisher (DX 20-4),
  read from each source's **declared** leg. A caller orders sources within a leg and never across legs (DX 20-7).
- **[MUST]** It reports each attempt as exactly one of DX §6.2.1's outcomes and 20-1's `incomplete`, never merged. An
  `incomplete` carries what the commitment named and the commitment that named it (DX 20-1a).
- **[MUST]** It holds nothing. Applying an `updated` result is the kind's pass (§3), through §5's operation.
- **[MUST NOT]** A consumer reads an acquired subject from a source except through it (DX §6.0). An SDK that exports
  a source read beside the entry point documents it as a source's implementation, not as a way to read a subject.

## §3 A kind — the registration interface

This is what a convention registers **with** (DX §15.5: *"register against the mechanism instead of containing
it"*). An application registers one kind per class of subject, and the duty runs every registered kind.

| a kind provides | rests on |
|---|---|
| **its declarations:** the prefixes whose records declare its subjects, and how to read the declared subjects from them | DX §6.6: a declared intent is a durable record with its own withdrawal; 20-6: the reader's own record, never a field of the subject |
| **verify:** served bytes → a verified value with its witness, or `unreadable` · `declined` · `unsupported` | DX §6.2.1, §6.2.1a, 20-2; §6.3: the same check whichever source served |
| **compare:** held and offered, each with its source → *same* · *newer* · *older* · *diverged* | DX 19-1. Every ordering the corpus holds lives here (a signed `seq`, a `replaces` chain, version descent, a source-minted token compared only against the same source) |
| **reconcile** (optional): a `shared` subject's rule for *diverged* | DX §6.5 |
| **one pass over one subject:** call the entry point, apply the result, and return the subject's status (§4) | DX §6.6 |

- **[MUST]** A kind's pass applies `updated` by binding what was obtained as obtained (§5), and removes the held copy
  only on a served absence the writer signed and that orders newer (DX 19-2). `absent` never removes a held copy.
- **[MUST]** A kind keeps the floor a stronger witness set, keyed by the writer, beside its held copies and for as long
  as they are held (DX 20-3), never inside the declaration (DX §6.4).
- **A kind may be kept by its own duty.** A subject class with its own loop (a folder, kept by `APP-CONVENTION-FILES`
  A10-1's pull and byte sweep) registers its declarations so that status and reach are read in one place, and declines
  the pass. *Corrected 2026-12-10: the first text named REPLICA here, which `APP-CONVENTION-FILES` Amendment 10
  superseded on 2026-11-26.* A folder's keep runs under the authority its asker armed, never the keeper's own
  (`PROPOSAL-A-PERSON-S-DEVICE-TELLS-ANOTHER-OF-THEIR-PEERS-WHAT-TO-KEEP-AND-READS-HOW-IT-IS-GOING` §7.1).
  *The Rust lineage's kind socket already lets `pass` return none.*

## §4 The duty — when a pass runs, and what it records

- **[MUST]** Triggers: start-up, a change to any registered kind's declarations, and a connection event for a
  subject's writer (DX §6.6). A pass is idempotent and safe to run on each.
- **[MUST]** **Whether a pass also runs on a timer, how often, and whether that pass may open a connection is the
  host's** (DX §21). The SDK takes the choice from the host; it never fixes one. *The Rust lineage's `dial_mode` hard-codes
  "a timer pass never dials". That is the rule DX §21 withdrew, and it is a host's to choose. As an SDK default it
  re-imposes the rule on every host that embeds it.*
- **[MUST]** Where the host chooses that a pass opens no connection, the pass dispatches under OPEN-ONLY's option, which
  reaches every sub-dispatch the pass causes. **A source that checks whether a link is open and then dispatches does not
  meet this**: the link can drop between the check and the dispatch, and a sub-dispatch an extension makes is beyond
  the check. A refusal under the option is *not attempted*, never a source's failure. *The Go lineage marks its catch-up
  pass this way. The Rust lineage passes the mode to each source and nothing makes a source honour it.*
- **[MUST]** At most one pass runs over a subject at a time. A trigger that arrives during a pass is kept and runs
  after it. *Why: two passes applying two results to one held copy race on the copy and on its floor.* Both lineages
  meet this with one pass over the whole kept set at a time, which is stronger than needed.
- **[SHOULD]** The subjects of one pass are worked with bounded concurrency. One unreachable writer must not hold up
  the rest, and the rest must not open unbounded fetches. The bound is the host's.
- **[MUST]** Each kept subject has a status from its last pass that keeps four facts apart: **why it ran**; **whether
  it looked** (a pass that could not look is never *current*, DX §6.6); **whether the held copy changed**; and
  **whether work is left** (a truncated walk, DX 19-3).
- **[MUST]** A back-off never derives from *transferred nothing*. A pass with work left is not backed off (DX §6.3.4a,
  19-3).
- **[MUST]** A subject whose declaration is withdrawn leaves the kept set, and its status goes with it.
- **The status's record shape is the host's** until DX 20-6's single keep shape is designed. The four facts are not.

## §5 Bind as obtained (`D21`, `DX-R8`)

The ordinary `put(path, type, data)` is the one a developer reaches for, and for a republished entity it is the
broken one. Decoding a body through a type that does not declare one of the author's fields and putting it back moves
the hash, and the author's detached signature no longer names the entity (DX §5.0.0, measured three of three).

Illustratively: `bind_obtained(path, entity_as_obtained) → hash`.

- **[MUST]** It takes the entity as obtained: its type, its data as an undecoded value, and the hash it was named by.
  It recomputes the hash over those bytes and refuses on a mismatch before anything is dispatched.
- **[MUST NOT]** It decodes the data through a type, or re-encodes it from a decoded value.
- **[MUST]** It dispatches `system/tree:put` with the entity and its hash, as `SDK-OPERATIONS` §3.2's
  already-constructed branch does, and forwards the hash it was given (that section's last sentence).
- **[MUST]** Where the author's detached signature was obtained, it is bound beside the entity at the signer-rooted
  pointer in the republisher's own view (`DX-R18`), and a republisher never supplies one (`DX-R12`).
- *Both lineages already do this in convention or host code (the Rust lineage's feed convention keeps the author's
  bytes; the Go lineage recomputes the hash before storing a fetched file). Neither SDK offers it, and that is the gap.*

## §6 What this document does not own

The cadence and its numbers · the clock and the spawner · which kinds a host registers · each kind's records and its
declaration shape (each convention's; one keep shape for every subject is DX 20-6's K-6, not designed) · a batch
presence operation (DX 20-5) · which holder is asked for which chunk (a guide, DX 20-5).

**Content under a verified hash is below this model** (DX 20-5). That is the reason a source separates the one mutable
read the model judges, a writer's root or pointer, from the reads below it, which are named by hash and can be served
by any holder. *The Go lineage's `fetch.Source` draws the line there (`Root` against `Leaf` and `Blob`).*

## §7 Conformance — what a check set must discriminate

Requirements, not vectors. **Satisfaction mode:** an SDK check, driven through the SDK's own surface at one kernel;
nothing here is observable on the wire.

| # | check |
|---|---|
| SDX-1 | a source serving bytes that fail the kind's verification: the result is never `updated`, the attempt is the kind's outcome, and the walk continues |
| SDX-2 | an obtained entity whose data holds a field none of the SDK's types declare: `bind_obtained` stores it under the hash it was obtained by (`DX-R9`, `DX-C2`); a mismatched hash is refused and nothing is dispatched |
| SDX-3 | an *older* answer from the writer and a newer one from a republisher: `updated`, with the writer `behind` |
| SDX-4 | a trigger for a subject during its pass: one pass at a time on that subject, and the second runs after the first |
| SDX-5 | every source unheard, or refused under OPEN-ONLY: the status says *did not look*, never *current* |
| SDX-6 | a truncated walk whose first part is already current: *work left*, the resumption point carried, and the next pass not backed off |
| SDX-7 | a connection event for a kept subject's writer: a pass over that subject within one timer period, with the timer switched off as the control |
| SDX-8 | a host that chooses no connections for a pass, and a kind whose pass causes a sub-dispatch to a peer with no open session: refused `no_open_connection`, no connection attempted, and the subject's status says *did not look* |
| SDX-9 | a declaration withdrawn: the subject leaves the kept set and its status is gone |

## §8 Realization — each rule and what it rests on

| rule | rests on | rung |
|---|---|---|
| the entry point, its outcomes and its walk | DX §6.0, §6.2, 19-1, 20-1, 20-4 | 3: a binding over a composition DX specifies |
| a kind's verify and compare | DX §6.2.1, 19-1 | 3 |
| the duty's triggers and status | DX §6.6, §6.3.4a, §21 | 3 |
| a pass that opens no connection | OPEN-ONLY's option on `SDK-OPERATIONS` §4.1 | 3 |
| bind as obtained | `system/tree:put` (`ENTITY-CORE-PROTOCOL` §6.3) through `SDK-OPERATIONS` §3.2; `SYSTEM-DATA-EXCHANGE` §2.1 | 3 |
| the four-part split, enforced by type | designed here, from DX 20-7 | 7 |

**No wire form; no new operation on any peer.**

## §9 Open questions

1. **Does a duty belong to one application, or to the peer?** Two applications keeping one subject run two duties
   today. Lean: one per peer, with kinds registered by each application, once a second application keeps a subject
   another already keeps.
2. **The status as a record another of the person's peers reads**: its path and shape come with
   DX 20-6's keep shape.
3. **A URL source's connection event** (DX 20-4's open item): the nearest analogue is the network coming back.
4. **A writer subscribing to this peer's copy, as a trigger** *(added 2026-12-10, from one lineage's folder and chat
   work)*. When a subject's writer subscribes to this peer's head for that subject, the writer is reachable and
   active on it. That is the cue a conversation needs when the other member opens it after this peer did, and §4's
   three triggers do not include it. §4's list is a floor: a pass is idempotent, so a host that adds this trigger meets
   §4 today. **Whether it becomes a fourth required trigger** waits for a second lineage to build it.

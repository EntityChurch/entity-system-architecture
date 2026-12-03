# EXPLORATION — the local cascade and the distributed one: where convergence is proved, and where it is only hoped

**Status:** EXPLORATION (2026-10-17, **revision 2** — §5.3 was wrong in revision 1 and is corrected in
place, with the error kept because its shape is the lesson; the document was renamed for the same
reason). Written to be attacked. **Nothing here is ruled**, and the three
items that look most like defects are proposal material, never a direct edit.

**Why this document exists.** The four-way read's second pass found that reactive propagation has no
specified order, and that finding was derived **entirely inside one peer**. The question it provoked
is the better one: *the address space is universal, but each peer holds its own copy — so every
distributed component needs a subscription / inbox / continuation chain to cross the boundary. Are
these two structures the same mechanism, and does an internal subgraph converge the way a distributed
one does?*

⭐⭐ **The answer is no, and the gap is not a detail: the local cascade has a TERMINATION ARGUMENT and
the distributed one has a BUDGET.** Everything else below follows from that sentence, and the
mutable/immutable boundary is what explains which half of the system each problem lands in.

**Read, opened rather than grepped:** `EXTENSION-COMPUTE` §2.1, §2.5, §4.6, §7.1–§7.5 ·
`SYSTEM-COMPOSITION` §1.3, §1.4, §2.2, §3, §4, §5 · `EXTENSION-SUBSCRIPTION` §4.1, §4.5, §5.2,
§5.5–§5.7, §6.3, §8.5 · `EXTENSION-TREE` §3.4.1 (the tracked root) · `EXTENSION-REVISION` §4.4 and
its merge-window note · `EXTENSION-CLOCK` §2, §4–§5 · `ENTITY-CORE-PROTOCOL` §1.12, §4.0, §5.9.

---

## §0 The result

1. ⭐⭐ **Two structures, not one mechanism.** A same-peer cascade is synchronous, stack-bounded,
   convergence-checked by content hash, and **has an observable settle point** — when the outermost
   `tree.put` returns, everything is done. A cross-peer cascade has **no settle point, no stack, no
   quiescence signal, and a cooperative depth counter**; it is bounded by TTL. *Nothing anywhere can
   observe that a distributed cascade has finished* (§1, §4).
2. ⭐⭐ **The reason is structural and already written down: the universal address space NAMES, it does
   not FETCH.** `EXTENSION-COMPUTE` §2.1 says it outright — an absolute path naming another peer's
   namespace *"is a local-tree entry kept current by subscription/inbox, never a fetch across the peer
   boundary."* ⇒ **every reactive graph is local by construction, and a distributed reactive graph is
   a chain of local graphs joined by delivery** (§2).
3. ⭐⭐ **The mutable/immutable split predicts which problems are hard.** Content is immutable, needs
   no freshness, and is verifiable by anyone who holds it; a tree binding is mutable, authority-bearing
   and only meaningful *as of* a moment. **Every hard problem in this document is on the binding side,
   and the content side has none of them** — including the glitch, which is not a bad value but a bad
   binding sequence (§3).
4. ⛔⭐ **A derived value carries no record of what it was derived from.** `system/compute/subgraph`
   records the expression, the grant and the installer; the result at `result_path` is the bare value.
   In a system whose thesis is content-addressed self-description, **the one entity whose meaning
   depends on other entities' versions is the one that cites none of them** — and citing them is cheap,
   makes every §5 failure *detectable*, and is the missing half of the provenance use case (§3.3).
5. ⛔ **State alignment between peers is a COMPOSITION rather than a surface — and nine passages
   address it as though it were a surface.** ⚠ **Revision 2 of this section; revision 1 was wrong and
   the error is recorded in §5.3 because its shape is the lesson.** There is deliberately no sync
   extension and no sync operation: alignment is assembled from subscription, inbox, continuation,
   `tree:extract`, `GET` and a root comparison (§4), and **it is reachable today.** The checkable
   defect is **five references to an owning *"sync extension"* / *"sync engine"* / *"sync handler"* —
   one of them a `MUST NOT` addressed to it, one a deployment precondition — plus three citations
   naming `EXTENSION-NETWORK` as the home of *"sync conventions"* in a document that contains the word
   zero times** (§5.3).
6. **Eight edge cases, enumerated with what the text actually says** (§5), of which two are
   contradictions inside a single section and one is a collision with a landed MUST.

---

## §1 Two structures

| | **same-peer cascade** | **cross-peer cascade** |
|---|---|---|
| mechanism | the emit pathway: a consumer's `tree.put` fires a nested emit on the same call stack (`SYSTEM-COMPOSITION` §4.1) | subscription → inbox delivery EXECUTE → remote `tree.put` → remote consumers (`EXTENSION-COMPUTE` §7.5) |
| ordering | a **total** consumer order, 0–8, with `run_after` constraints (§2.2, §2.10) | **none.** Per-subscription FIFO only; cross-subscription order impl-defined (`EXTENSION-SUBSCRIPTION` §5.2) |
| depth accounting | a real stack: increment on nest, decrement on return (§3.1) | `cascade_depth` **carried on `system/bounds`**, plus a peer-local `chain_id → depth` map, combined with `max()` (§3.4) |
| who enforces the bound | the peer, on itself | **the sender, cooperatively** — the receiver can only honour what arrived |
| termination | ⭐ **proved: the stack unwinds.** Convergence check suppresses no-op writes; depth 32 refuses | ⭐ **not proved: bounded by TTL** (`ENTITY-CORE-PROTOCOL` §5.9) and by the same convergence check at each hop |
| settle point | ⭐⭐ **yes** — *"when the outermost `tree_put` returns, all synchronous consumers … have completed"* (§4.1) | ⛔ **none. There is no quiescence signal and nothing to wait on** |
| failure mode | a halted consumer returns 207 with a `system/tree/partial-result` envelope (§2.7A) | a delivery that fails leaves the chain severed, with a chain-error marker at best (`EXTENSION-SUBSCRIPTION` §4.7) |
| what a reader can conclude | *all tree state is current* (§4.1) | *something arrived; more may be coming; nothing says how much* |

⭐ **The asymmetry is not sloppiness — it is the price of not having a coordinator.** A settle point
across peers is exactly what a Lingua Franca RTI grants and what a two-phase commit buys, and both are
a party everyone must consult. **The system refuses that party on purpose.** What it has not done is
*state* that the two structures differ, which is why they keep being reasoned about as one.

### 1.1 The consequence the specifications already live with

`SYSTEM-COMPOSITION` §4.2 is three sentences long and it is carrying the whole distributed story:
*"Cross-peer subscription notifications escape the synchronous recursion… Cross-peer cascades are
bounded by TTL, not by the local cascade depth counter."* ⇒ **the local model's two strongest
properties — total consumer order and a settle point — stop at the peer boundary, and the document
that owns the model says so in passing rather than as a boundary.**

---

## §2 The address space names; it does not fetch

**This is the sentence that settles it,** `EXTENSION-COMPUTE` §2.1 on `compute/lookup/tree`:

> All three forms read the **local** tree; an absolute path naming another peer's namespace is a
> local-tree entry kept current by subscription/inbox, **never a fetch across the peer boundary.**

And the canonicalization rule beside it: a peer-relative path is qualified to `/{local_peer_id}/…`
before use, *identically at resolution and at dependency registration*, so a dependency keys on the
same absolute-at-rest path that tree writes notify on.

⭐⭐ **So the universal address space is a NAMING scheme with global coordinates and LOCAL reads.**
`/{peer-B}/app/x` is a globally unambiguous name for a thing whose authority is B's — and reading it
reads *your copy of it*. Crossing the boundary is a separate, explicit act performed by a different
extension.

**Three consequences, and the third is the one that matters for convergence:**

1. **A reactive subgraph is always local.** It never blocks on the network, never partially fails on a
   remote timeout, and its budget is a local quantity. *This is a strength and it is why the local
   model gets a termination argument at all.*
2. **A distributed reactive graph is a chain of local graphs joined by delivery**, and the joins are
   `SUBSCRIPTION` → `INBOX` → (optionally) `CONTINUATION`. `EXTENSION-COMPUTE` §7.5 describes exactly
   this and names the payoff: *"the dependency graph IS the continuation."*
3. ⛔ **A local copy of a remote namespace is a mutable binding with no as-of.** The subgraph reading
   it cannot tell a current value from a stale one, and **nothing in the result records which it was.**
   That is §3.3.

### 2.1 ⭐ And it is why the four-way read's "local view" column exists

The four-way read found that the one answer ours alone has to *what may you say about data that is not
yours* is **you may hold and serve their namespace as a cached local view.** §2 is the mechanical
form of that answer: **the coordinate is theirs, the copy is yours, and the copy is what you compute
on.** Every other system in that comparison either has no data layer or resolves a name to *the*
authoritative host at read time — which is why none of them has this problem, and none of them has
offline derivation either.

---

## §3 The mutable/immutable boundary is the axis

| | **content** (immutable) | **tree binding** (mutable) |
|---|---|---|
| identity | the hash **is** the identity | `(peer, path)`, and the value is a hash that changes |
| authority needed to believe it | ⭐ **none.** Hash the bytes | the authoritative peer's, and it is *a claim about a moment* |
| freshness | ⭐ **not a question.** An immutable entity is never stale | ⛔ **the whole question.** A binding is only meaningful as-of |
| dedup | yes, globally | n/a |
| who may serve it | ⭐ **anyone**, and the reader verifies regardless | the authority, or a cache **whose currency is unverifiable from the bytes** |
| cross-peer comparison | O(1) by hash | O(1) **only via a Merkle root over a prefix** (§4) |
| where this document's problems live | ⛔ **none of them** | ⛔ **all of them** |

⭐⭐ **Read §9 of the four-way read through this and the glitch changes character: `d_intermediate` and
`d_final` are both perfectly good immutable entities.** Nothing is wrong with either value. What is
wrong is the **sequence of bindings** at the result path — a path that held, briefly and durably, a
value derived from a state that never existed as a whole. ⇒ **the glitch is a binding-history defect,
not a data defect, and the fix therefore belongs at the binding layer — write once per causal chain —
and must not be sought at the content layer.**

**The same lens, applied to the rest of the system, explains the shape of several decisions that are
otherwise just conventions:** content transfer is pull-based and cacheable because immutability makes
caching free; a CDN can serve chunks and cannot serve a namespace; `plain` is a sound channel binding
because nothing's authority comes from the pipe; and the per-request signature cost the four-way read
priced in §1.1 buys precisely the ability to believe a **mutable** claim that arrived by an untrusted
route.

### 3.1 Why a signature does not solve the binding side

A signed `{path, content_hash}` assertion proves *B said this*. ⛔ **It does not prove *B still says
it*.** No signature can, because the statement is about the present. That is the structural reason the
corpus has a freshness and anti-replay problem at all, and why `ENTITY-CORE-PROTOCOL` §1.12's property
table bounds replay *by what the author signed* rather than eliminating it.

⇒ ⭐ **Immutable data needs cryptography; mutable data needs cryptography AND a clock or a
round trip.** Every distributed-cascade question in §5 is a variant of that sentence.

### 3.2 The two-sided answer to the user's question, stated plainly

> **An internal subgraph converges because the stack unwinds and the content hash tells it to stop.
> A distributed one converges because each hop independently stops when its own content hash stops
> changing — and that is a per-hop local argument, not a global one.** The convergence check is doing
> *all* of the work across the boundary, and it is the only mechanism in the system that survives the
> crossing intact.

⭐ **That is a stronger position than it first appears**, because it is exactly the property Syndicate's
reviewers found missing from Syndicate: without content-addressed identity you cannot tell *converged*
from *quiet*. We can, per hop. ⚠ **What we cannot do is tell converged from quiet GLOBALLY**, and
§4 is about what the pieces for that would be.

### 3.3 ⛔⭐ The missing citation: a result that does not name its inputs

`system/compute/subgraph` (§2.5) records `root_expression_path`, `root_expression`,
`installation_grant`, `installed_by`, `result_path`, `status`. **The result written at `result_path`
is the bare value.** The dependency index knows every path the expression read; `audit_subgraph` knows
them at install; memoization deliberately refuses to key on them (§4.6 — *"expressions containing
`compute/lookup/tree` are impure and MUST NOT be memoized"*, which is correct). ⛔ **And none of that
reaches the result.**

⭐⭐ **A derived value is a join over inputs of unknown age, and it cites none of them.** Consequences,
all of which are the same consequence:

- A reader cannot tell `d_intermediate` from `d_final` by inspection — **the glitch is invisible to
  everyone except someone watching the binding sequence in real time.**
- A mirror of a derived path cannot tell whether what it holds was computed from current inputs.
- The audit-and-provenance use case the four-way read called *the strongest thing our per-request cost
  buys* stops at the request boundary: **we can prove who asked for a computation and not what it was
  computed from.**

⭐ **The fix is cheap and it is native to the system rather than bolted on:** a derived result that
carries the `(path → content_hash)` pairs it read is **self-describing provenance**, content-addressed
like everything else, and it converts every failure in §5 from *silent* to *detectable*. ⚠ **It is not
free:** it enlarges every result, it changes the result hash (so the convergence check now fires on an
input change that did not change the value — **losing early cutoff, which §8.2 of the four-way read
established is load-bearing**). ⇒ **the honest shape is a SEPARATE entity at a sibling path, or an
opt-in flag at install — not a field on the value.** That trade is the design question, and it is a
real one.

---

## §4 What a checkpoint would be — and one of them already exists

The question *"has the distributed cascade settled?"* is unanswerable, but *"is my copy of this subtree
current?"* is not. Four candidate checkpoints exist in landed text:

| candidate | what it is | cross-peer comparable? | verdict |
|---|---|---|---|
| ⭐⭐ **`system/tree/root/{prefix}`** | the tracked Merkle trie root over a prefix, maintained by the structural-summary consumer at **position 6**, *"discoverable, subscribable, and syncable"* (`EXTENSION-TREE` §3.4.1) | ⭐ **yes — O(1) hash comparison, and the trie means any prefix has one** | **the real answer, and it is already built** |
| `system/revision/head/{prefix}` | the version-DAG head, advanced by auto-version at **position 7** | yes, but it is a *version identity*, not a state digest — two peers' DAGs legitimately differ | a checkpoint for *history*, not for *currency* |
| the `previous_hash` chain | per-subscription, per-path linkage; `§5.5` gap detection reads it | per path, not per subtree | detects a **missed delivery**, never a **suppressed** one (§5.2, §5.3) |
| `ctx.clock.hlc` | a hybrid logical clock advanced on every tree event at **position 2** | yes, and it is comparable between peers that never met | ⭐ the **ordering** primitive; says nothing about *content* |

⭐⭐ **So the mechanism for distributed convergence detection exists and nothing in the reactive layer
uses it.** Position 6 computes a settled per-prefix root *after* compute has settled at that depth
(§2.2's own rationale: *"these fire after compute so the summary reflects settled derived state, not
intermediate cascade state"*) — **which means the tracked root is already a per-depth settled summary,
by design.** Two peers comparing one hash can answer *am I current on this subtree*. That is the
reconcile trigger `§5.5` tells subscribers to perform *"periodically"* with no way to know when it is
needed.

⚠ **Two honest limits.** ① **Roots are per-prefix and tracking is configured** — an untracked prefix
has no root, and the initial build is async with a `build_status`, so *"no root yet"* and *"stale
root"* are different states a consumer must distinguish (`EXTENSION-TREE` §3.4.1 says so). ② **Two
peers' roots over the *same* prefix match only if they hold the same subtree** — which is the point for
a mirror and is false for a partial view. **A partial view needs a root over the sub-prefix it
actually mirrors**, and the trie gives that for free; the design question is who declares the scope.

---

## §5 The edge cases, with what the text says

### 5.1 The diamond glitch — and the precedent where the corpus already accepts it

**The trace is in the four-way read §9.1 and is not repeated.** What is new here is that **the corpus
has already ruled on intermediate-state visibility in one place, deliberately**, and it is worth
reading before anyone treats §9 as a surprise.

`EXTENSION-REVISION`'s merge window says it outright: emit-pipeline consumers *"observe each
intermediate state. Auto-version is designed to handle this (the intermediate states are what it
captures as V_1..V_N)"*, subscribers *"observe the tracked root advancing through R_old → R_1 → … →
R_new"*, and during the window `head.root` diverges from the tracked root and then realigns — *"this
is observable and expected under per-write auto-version semantics."*

⭐⭐ **So the mechanism is identical and the MEANING is opposite.** In the merge case each intermediate
is a **real state** — binding *i* has genuinely been applied — and recording it is correct. In the
diamond case the intermediate is a **state that never existed**: a value derived from one new input
and one old one. ⇒ **the corpus accepts the first explicitly and the second silently, through the same
pipeline, with no sentence anywhere distinguishing them.** *That distinction is the finding; the trace
is just how you reach it.*

### 5.2 ⛔ Depth-8 suppression: one section, two readings, opposite cross-peer behaviour

`SYSTEM-COMPOSITION` §3.2, in the threshold table: **"Suppress same-peer notification delivery."** In
the prose directly beneath it: *"the subscription consumer stops delivering notifications for the
remainder of this cascade branch… **Remote peers will eventually learn** of the settled state through
subsequent notifications or sync."* `EXTENSION-SUBSCRIPTION` §4.1 cross-references the table's wording.

⛔ **Those are two different rules.** Reading A (*same-peer only*): cross-peer notifications keep
flowing at depth ≥ 8, so the storm the threshold exists to prevent is not prevented outward at all, and
the prose's remote-peer sentence is about nothing. Reading B (*all delivery*): remote subscribers of
any path written deeper than 8 **get nothing**, and then —

⛔⭐ **under reading B the recovery story fails silently.** `§5.5` gap detection works by comparing a
notification's `previous_hash` against the subscriber's last known hash. **A suppressed notification
produces no later notification to carry a mismatch.** With no further writes to that path, the remote
copy is **stale and no mechanism DETECTS it** — the subscriber believes it is current, because
*absence is indistinguishable from quiet.* ⚠ **It is recoverable** — a reconcile or a root comparison
(§4) fixes it the moment anything triggers one — **and nothing triggers one, which is the finding:
the subscriber has no reason to look.** ⇒ **gap detection detects missed
deliveries, never suppressed ones**, and that distinction is not drawn anywhere.

### 5.3 `sync` — the composition is reachable; nine passages address it as a surface

⚠⚠ **Revision 2. Revision 1 of this section claimed *"`sync` is cited as a recovery mechanism across
20 specifications and specified nowhere — 252 occurrences"*, and it was wrong in both the number and
the claim. The error is kept here rather than deleted, because its shape is more useful than the
finding.**

**What revision 1 did wrong.** It counted a **word stem** with an ad-hoc exclusion list, published the
count, and then **upgraded a terminology problem into a missing mechanism.** Both halves are failures
the corpus already has rules against: *publish the surface, never the count alone — a count inherits
the shape of the search and the shape is invisible in the number.* ⇒ **the number was unfalsifiable as
printed, and it was carrying a conclusion the search could not support.**

**The measurement, done properly, with every class shown:**

| class | count | what it is |
|---|---|---|
| raw `sync`-stem matches in `specs/` | **416** | the number revision 1 should have started from |
| `synchronous` / `asynchronous` / `synchroniz*` | **82** | ⛔ **a different word.** Revision 1's exclusion caught some of these and not all |
| `[sync]` trace tags · `sync hook` / `sync consumer` / `sync emit` | **27** | ⛔ **also "synchronous"** — the emit pathway's Phase-1 consumers, nothing to do with state alignment |
| **the state-alignment sense** | **≈307, across 28 documents** | real, and specified **in pieces** |

⭐ **And the conclusion inverts: state alignment between peers is REACHABLE TODAY, as a composition.**
Subscription delivers changes, inbox lands them, continuation chains them, `tree:extract` moves a
closure, `GET` re-reads, and `system/tree/root/{prefix}` (§4) answers *am I current* in one hash.
**There is no sync extension and no sync operation, and that is a design decision rather than a
hole** — alignment is a composition of landed primitives, exactly like the continuation model.

⛔ **What survives as a defect is narrow, checkable, and nine passages long.**

**(a) Five references to an owning surface that is not in the roster** — and two of them are
normative in form:

- `EXTENSION-QUORUM` §298: *"**The sync extension** and envelope-ingestion path **MUST NOT** bypass
  this routing for relevant attestation kinds."* ⛔ **A `MUST NOT` addressed to an actor that does not
  exist is unassignable** — nobody is obliged by it and no gate can check it.
- `EXTENSION-ROLE` §895: *"Works in any deployment that has **sync extension** installed; no
  additional dependency."* ⛔ **A deployment precondition naming a non-existent extension**, offered
  as the DEFAULT mechanism for assignment pickup.
- `EXTENSION-IDENTITY` §799: *"the identity's sync-policy hook (**called by sync extension** at TOFU /
  first-contact)"* — a hook with a named caller that is not there.
- `EXTENSION-QUERY` §814: *"only grant content store scope to trusted system components (GC, **sync
  engine**, admin tools)."*
- `DOMAIN-LOCAL-FILES` §875: a *"**Sync handler** access"* comment in a schema.

**(b) Three citations naming `EXTENSION-NETWORK` as the home of "sync conventions" — in a document
that contains the word zero times.** `EXTENSION-IDENTITY`'s header (*"EXTENSION-NETWORK.md (sync
conventions)"*), its §17 (*"`EXTENSION-NETWORK` — sync conventions for the audience tiers below"*),
and `EXTENSION-GROUP`'s header (*"EXTENSION-NETWORK.md — sync and bootstrap conventions"*). ⛔ **Three
readers sent to a document for a subject it does not contain** — the wrong-but-real citation, which no
gate we have can see.

**(c) And one open question, correctly marked as open:** `SDK-EXTENSION-OPERATIONS` §1292 asks
whether the SDK should offer *"pre-built compositions (e.g. `peer.sync(remote_peer, "knowledge/")`
that wires up the full chain)"* — ⭐ **which is the right place for the word to live: an SDK
convenience over a composition, not a protocol surface.**

⇒ **The fix is three small things, not a document and not an extension:** reassign (a)'s `MUST NOT`
and precondition to the actual composition, repoint (b)'s three citations, and — if the word is to
keep doing semantic work in 28 documents — **define the term once where the composition is described,
so a reader can tell which of the five assemblies a given sentence means.** ⚠ **What does NOT follow,
and revision 1 asserted it: that any recovery path is broken.** The depth-8 interaction in §5.2
stands on its own and does not need this section.

### 5.4 The lagging cascade, and what `max()` is actually for

`SYSTEM-COMPOSITION` §3.4 is the only place the distributed cascade is counted: `cascade_depth` rides
on `system/bounds`, and the receiver takes **`max(bounds.cascade_depth, tracked_depth_for_chain_id)`**
— the map existing precisely *"where the bounds cascade_depth is stale (e.g., a notification that was
delayed while a faster path already delivered a deeper cascade for the same chain_id)."*

⭐ **Read that sentence carefully and it is an admission that a distributed cascade reorders**: two
paths of one causal chain race, and the slow one arrives carrying a depth that is no longer true. The
`max()` is a *monotonic repair*, and it is the right primitive — but note what it does and does not
buy: **it bounds the cascade, and it does not order it.** A late notification is processed as if it
were current; the receiving peer's compute re-evaluates from it; **a derived value can therefore be
recomputed BACKWARDS** — from an older input than the one it already used — and the convergence check
cannot see it, because the hash differs.

⛔ **There is no tardy handling, no as-of comparison, and no record on the result (§3.3) that would
let anyone notice.** The mirroring recipe is defended against exactly this on the *binding* path —
`EXTENSION-SUBSCRIPTION` §6.3's stale-lap amplification, fixed with a CAS on `previous_hash` — ⭐⭐ **and
the derived path has no equivalent, because `§7.2`'s result write is a plain `put`, not a CAS.** *The
system already knows this failure mode by name on one path and is unguarded on the other.*

### 5.5 Mirroring a derived path collides with a landed MUST

Developed in the four-way read §9.4 and restated here because it belongs to this family: `§6.3`
property (i) caps a mirror at **`1.5 × N`** settles on the mirrored path over a drive of N external
writes; a mirrored diamond result path settles **2N**. ⚠ **Derived, not measured.** The precondition is
the checkable part: *the mirrored path is a reactive result path whose subgraph has two or more
dependencies that change in one causal chain.*

⭐ **And §5.4 makes it worse in the cross-peer case than in the local one**, because a reordered
delivery can produce a *third* settle that is a backwards recomputation.

### 5.6 A subgraph can race itself

Four-way read §12.2: `SYSTEM-COMPOSITION` §4.3 permits concurrent processing of *"independent subtrees
with no shared dependencies"* — stated over the **tree**, while the sharing that matters is in the
**dependency index**. Two unrelated subtree writes can both be dependencies of one subgraph, whose two
re-evaluations then race to a plain (non-CAS) `put` at one result path. **The invariant that is missing
is per-subgraph mutual exclusion**, which is the one Lingua Franca states about a reactor's reactions.

### 5.7 Nothing bounds how many subgraphs may depend on one path

Four-way read §12.1: subscription has per-registration limits, a rate limit, and a per-prefix capacity
with an `at_capacity` redirect; compute has a per-evaluation budget and **no cardinality anywhere**.
`SYSTEM-COMPOSITION` §6.2 calls compute's emission *"bounded by dependency count"* beside no document
bounding the dependency count. **The admission point exists — `install` already audits the graph.**

⭐ **The cross-peer form is the sharper one:** a subscription fan-out is bounded by the publisher's K
and answered with a **dissemination tree** (`§8`); a compute fan-out has no K, no tree, and no
redirect. **Two mechanisms in the same consumer class, one with a scaling story and one with none.**

### 5.8 ⛔ A local copy has no as-of, and compute reads it as though it were current

The assembly of §2.3, §3.1 and §3.3. A subgraph depending on `/{peer-B}/app/x` reads **B's binding as
cached locally**, through an interface identical to reading its own. There is no staleness signal in
the read, no as-of on the binding, and no record on the result. ⇒ **a derived value silently mixes
inputs of different ages, and the only system component that knows the age is the subscription that
delivered each one.**

⚠ **This is not an argument for blocking reads.** Blocking on the network is exactly what §2's design
refuses, and refusing it is why the local model gets a termination argument. **The argument is for
making the age legible** — §3.3's provenance entity, §4's root comparison, or a per-dependency
as-of — rather than for changing when the read happens.

---

## §6 The refinement candidates

**Ordered by what they buy divided by what they cost. None is ruled; the first three are
proposal-shaped.**

1. ⭐⭐ **Levelized propagation with the once-per-chain invariant** (four-way read §10.1). It answers
   §5.1, §5.5 and most of §5.4's local face at once, and the pieces — the dependency graph, the
   per-chain keying, the convergence check — already exist. **Costs the single-stack settle-state
   guarantee or a scheduler inside the write path, and redefines what `cascade_depth` counts.**
2. ⭐ **Nine passages, and a defined term** (§5.3). **Cheapest item on the list.** Reassign
   `QUORUM`'s `MUST NOT` and `ROLE`'s deployment precondition from a *"sync extension"* to the actual
   composition; repoint the three `EXTENSION-NETWORK` citations at a document that contains the
   subject; and **define the word once where the composition is described**, since it is doing
   semantic work in 28 documents and names at least five different assemblies. ⚠ **No new mechanism,
   no new extension, and no recovery path is broken** — that was revision 1's error.
3. ⭐ **Resolve §5.2 — depth-8 suppression is same-peer or it is not** — and whichever way it lands,
   **state that gap detection cannot see a suppressed notification.** One sentence, and without it the
   recovery story is wrong under one of the two readings.
4. ⭐ **Per-subgraph mutual exclusion, and a CAS on the result write** (§5.6, §5.4). Two cheap MUSTs,
   independent of item 1, and the second is the same guard `§6.3` already requires on the mirror path.
5. **A dependency cardinality at install, and the cross-peer fan-out question** (§5.7).
6. ⭐ **The provenance entity** (§3.3) — the highest-value *new* capability here rather than a defect
   fix, and the one that makes the rest detectable instead of silent. **Design question, not a
   correction:** sibling path or install-time flag, never a field on the value, because early cutoff
   must survive.
7. **Wire the tracked root into the reactive layer as the reconcile trigger** (§4), which turns
   `§5.5`'s *"periodically"* into *"when the roots differ."*

---

## §7 What this does not claim

- **Not a claim that the distributed model is wrong.** The absence of a settle point is the direct
  consequence of refusing a coordinator, and that refusal is load-bearing. **What is missing is the
  statement, not the design.**
- **Not a measurement.** §5.5's `2N`, §5.1's double evaluation and §5.4's backwards recomputation are
  derived from the specifications' own pseudocode. ⚠ **A reproduction harness would settle all three
  and none of them has one** — and by the corpus's own meta-rule, *a normative claim about what a path
  resolves to is not validated until a cross-impl test exercises it.*
- **Not a claim that `sync` is missing as a capability.** The primitives are landed. The claim is that
  **the word is used as if it named one of them.**
- **Not a ruling on §5.2.** Two readings exist; which one is intended is for the owning document to
  say, and the exploration's job is to show that the choice has consequences.

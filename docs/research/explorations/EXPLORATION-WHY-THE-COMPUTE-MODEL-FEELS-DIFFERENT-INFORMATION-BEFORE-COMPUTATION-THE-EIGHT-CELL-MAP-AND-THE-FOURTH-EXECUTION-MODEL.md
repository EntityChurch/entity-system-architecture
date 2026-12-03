# EXPLORATION — why the compute model feels different: information before computation, the eight-cell map, where the actor family lands, and the fourth execution model

**Status:** EXPLORATION (2026-10-17). Written to be attacked. **Nothing here is ruled.**

**The question.** *Everything seems representable in the entity system as some kind of entity
computation, but what that looks like and how it manifests is up for debate. Lingua Franca, Erlang and
the actor family all seem to align with it in some sense — and yet something about the compute model
still feels fundamentally distinct from classical computing design. Does reaching parity with those
models require many peers converging through shared parallel computation?*

⭐⭐ **The first finding is that most of this is already answered, and not in this repository.** The
paper corpus's computation paper states **three conjectures**, **two orderings**, a **compute-model
agnosticism** claim and an **eight-cell combinatorial map** that between them answer *why it feels
different*, *where the actor family lands*, and *whether another design is being missed*. ⚠ **That
corpus is another team's tree and a LEAF — never specification authority — and it is explicit that
none of it is proved: no operational semantics, no confluence proof, no minimality proof exists.**
What follows reads it, places our landed text beside it, and does the parts it does not do.

**Read for this:** the computation paper's outline (the two orderings, C1–C3, the eight cells, the
three execution models) · its tree-calculus and Synit comparative reviews · `EXTENSION-COMPUTE` §1,
§2.1, §4.6, §6.1, §7, §8, §10, §11 · `GUIDE-COMPUTE` §9.4, §10 · `SYSTEM-ARCHITECTURE` §2, §4, §5 ·
`ENTITY-CORE-PROTOCOL` §5.8's chain-construction registry.

---

## §0 The result

1. ⭐⭐⭐ **Why it feels different, in one sentence from the paper corpus that is worth the whole
   document: *the complete information tree would contain every computable function as a lookup entry,
   and computation-as-activity exists only because that tree is infinite and we must construct
   specific entries on demand.*** ⇒ **evaluation is not the primitive. Evaluation is how you come to
   HOLD a value the structure already determines.** Classical computing *produces* values; this
   *materializes* them (§2).
2. ⭐⭐ **The actor family aligns because the architecture is deliberately model-agnostic** — the paper
   corpus's claim is that *any* compute model embedded here inherits reactivity, self-description,
   versioning, persistence and addressability. ⇒ **BEAM, Lingua Franca and the incremental-computation
   family are not rivals to this model; they are embeddable, and embedding confers properties.** The
   entity system sits at the level of **BEAM-the-platform, not at the level of a language** (§3).
3. ⛔ **The actor mapping is almost exact and the two holes are precise: there is no process identity
   below the peer, and no supervision or fate-sharing.** Inbox *is* the mailbox, handler *is* the
   behaviour, peer *is* the node, continuation *is* the await. **What is missing is a scheduler** —
   no processes, no preemption, no fairness (§4).
4. ⭐⭐⭐ **The parity question answered three ways, because it is three questions.** Expressiveness:
   **already there**, and multi-peer adds nothing. Intra-node throughput: **a scheduler gap, and
   multi-peer does NOT fix it.** A capability nobody else in the comparison has: **verifiable
   redundant evaluation across peers — for which every prerequisite exists and no operation does**
   (§5). *That is what the instinct about many peers converging is actually pointing at.*
5. ⭐⭐ **The eight-cell map is the instrument for *is there another design we are missing*, and the
   answer at that altitude is no: there are eight, seven are occupied by known systems, and we are the
   eighth.** Every remaining degree of freedom is inside a cell (§6).
6. ⛔⭐ **The paper corpus challenges a reader to find a fourth execution model. Our own active draft
   already uses one** — demand-driven materialization, i.e. **laziness** — so *three execution models
   exhaust the temporal relationships* is falsified by a document in our own docket (§7).

---

## §2 Why it feels different — four framings, each true at a different depth

### 2.1 Classical computing puts computation at the bottom; this puts information at the bottom

The paper corpus states the two orderings and refuses to privilege either:

| | the ground | the build-up |
|---|---|---|
| **the Church ordering** (computation-first) | λ-calculus | λ → **+identity** (hash + emit) → **+locality** (materialize) → **+authority** (grant) |
| **the entity ordering** (information-first) | typed data with content-addressed identity | **E+I+T** (information: self-description, convergence) → **+M** (time: versioning, audit) → **+X** (agency: computation, reactivity) → **+P** (space: distribution, trust) |

⭐⭐ **The load-bearing observation is that properties the Church ordering attributes to *computation
plus identity plus state* turn out to emerge from identity and state ALONE.** Self-description is
structural — types are entities, entities have identity, a type lives at a path where it describes
itself — **and no evaluator is involved.** Convergence is the same: the same hash at the same path
means identical content, checkable by anyone, with nothing running.

⇒ **computation arrives at step five of six.** Every classical model starts at step one. *That is the
first and shallowest reason it feels alien: in this system, computation is late.*

### 2.2 The purity boundary is the structure/activity boundary

The outline puts it as sharply as it can be put: **computation-as-structure lives in the
hash-referenced eternal realm; computation-as-activity lives in the path-referenced temporal realm.**

⭐ **And that is exactly the distinction our own landed text draws for an unrelated reason.**
`EXTENSION-COMPUTE` §6.1 classifies expressions pure or impure, and the discriminator is precisely
which kind of reference they contain: `compute/lookup/hash` is pure (**immutable — nothing to react
to**, as `GUIDE-COMPUTE` §5.3 says), `compute/lookup/tree` is impure (**mutable state, registers a
dependency, needs a capability**). **The purity split was built for capability checking and it is the
calculus's structure/activity boundary.** *The same line, found twice, from two directions.*

### 2.3 ⭐⭐⭐ The deepest framing: evaluation is materialization, not production

Quoting the outline, because the sentence is the answer:

> **The complete E+I+T tree would contain every computable function as a lookup entry. The function's
> truth is implicit in its structure. Computation-as-activity (the temporal process of evaluation)
> exists because the complete tree is infinite and we must construct specific entries on demand.**

⇒ **A value is not *produced* by a computation here; it *exists at a coordinate*, and evaluation is how
a peer comes to hold it.** Four landed behaviours stop looking like design choices once this is the
frame:

- **The convergence check** — *if the result hash did not change, no write occurs and no event fires.*
  Under a production model that is an optimization. Under a materialization model **it is the
  definition of *nothing happened***.
- **Determinism as a `MUST`** (§8.1, identical input hashes → identical result hash, *regardless of
  which peer evaluates them or when*). Under a production model that is a strong requirement; here it
  is **what it means for the coordinate to denote one thing.**
- **Memoization being free, and correctly refused for impure expressions** (§4.6). A lookup table over
  a structure is not a cache; it is the structure.
- **Programs being entities** — inspectable, transferable, deduplicated by hash. *A program is not a
  description of a computation; it is a region of the same space the results live in.*

### 2.4 And the framing that falls out of ours rather than theirs: computations have equality

⭐ **A classical program's identity is its source text. An entity program's identity is its canonical
content.** Two syntactically different programs with the same canonical form **are the same program**,
and the same program evaluated twice **is one event, not two.** Classical computing has no equality
predicate on computations — which is why build systems, caches and memoizers each have to invent one.
⇒ *this system has the predicate at the bottom, and most of what it gets for free is a consequence of
having it.*

---

## §3 Where the actor family lands — and why everything "aligns"

**The reason is stated, not accidental.** The paper corpus's claim: *any compute model embedded in the
entity system inherits reactivity, self-description, versioning, persistence and addressability —
these are architectural properties, not model-specific.*

⇒ ⭐⭐ **the entity system is not a competitor to the actor model, the reactor model or the
incremental-computation model. It is a substrate that confers properties on whichever one you
embed** — which is why they all feel like they align, and why none of them feels like the same kind
of thing.

| family | its unit | our nearest construct | what embedding confers | what we lack against it |
|---|---|---|---|---|
| **actors / Erlang / BEAM** | a cheap process with a mailbox | ⭐ **a handler plus `EXTENSION-INBOX`** — *the inbox IS the mailbox, the handler IS the behaviour, the peer IS the node, dispatch IS send, continuation IS the await* | every message is a content-addressed entity; the mailbox is durable tree state; replay is exact | ⛔ **process identity below the peer · preemption · fairness · supervision trees · fate-sharing** (§4) |
| **Lingua Franca / reactors** | a reactor with declared ports, ordered by a tag | a compute subgraph with exact-path dependencies | the dependency graph is data; results are durable and verifiable | ⛔ tag ordering, hence glitch-freedom; compile-time causality-loop rejection |
| **incremental computation** (Adapton, Salsa, *Build Systems à la Carte*) | a demand-driven dependency graph with early cutoff | reactive mode, **eager**, with **early cutoff by content hash** | ⭐ the strongest form of early cutoff, free, because everything is already hashed | demand-driven evaluation (§7) |
| **dataflow / spreadsheets** | a cell with a formula | `compute/lookup/tree` returning a computed value — *the spreadsheet semantic, named as such in §2.1* | the sheet is a namespace; cells are addressable across peers | — |
| **CSP / π-calculus** | a channel, synchronous rendezvous | the session plus the channel binding — **and notably NOT the compute model** | — | ⚠ **our channel is a transport, never a synchronization primitive, by rule** |

⭐ **The last row is worth its own sentence.** In CSP the channel *is* the coordination. Here
`ENTITY-CORE-PROTOCOL` §1.12 forbids resting any property on the channel, so **coordination cannot
live in the pipe — it lives in signed data and in the tree.** *A reader coming from a channel-centric
model is looking for the coordination primitive in the place this system has deliberately emptied.*
That is the fourth reason it feels different, and it is a rule rather than an omission.

---

## §4 The concurrency gap, named precisely

**Our units of concurrency are the PEER and the SUBGRAPH. BEAM's is the process.** What that costs,
against landed text:

| BEAM has | we have | status |
|---|---|---|
| millions of processes multiplexed by a preemptive scheduler | **no process abstraction below the peer** | ⛔ absent |
| preemption on a reduction count | **a budget that exhausts and writes an error** (`EXTENSION-COMPUTE` §5) | ⚠ a *bound*, not a *scheduler*; a preemption proposal is in the docket |
| fairness across processes | **consumer order 0–8 and a depth-first cascade** | ⛔ no fairness notion exists |
| per-process heap, independent GC | per-peer store with reachability-based GC | different model, not a gap |
| supervision trees, links, monitors | ⛔ nothing | absent |
| **fate-sharing** — a dead process's assertions vanish | **bindings persist by design** | ⛔ absent, and it is the Synit review's named innovation for us to study |
| hot code reload | ⭐ **programs are entities; replacing one is a tree write** | **ours is better here, and it is not pitched** |

⭐⭐ **So the honest statement: expressiveness is not the gap — scheduling is.** The expression
language is Turing-complete up to the budget (`GUIDE-COMPUTE` §10.1), so anything BEAM can *express*
can be expressed. What BEAM does that we cannot is **run a hundred thousand independent things on one
node, fairly, with isolated failure.**

⛔ **And multi-peer fan-out does not fix it.** Crossing the boundary costs asymmetric crypto per
request, has no settle point, and reorders. *Using ten peers to recover one node's scheduler is the
most expensive way to buy fairness that exists.* ⇒ **if intra-node concurrency matters, the answer is
a scheduler, and it is a Regime II design question nobody has opened.**

---

## §5 ⭐⭐⭐ The design the parity question is actually pointing at

**The instinct — *maybe many peers converging through shared parallel computation is needed* — is
half right, and the right half is a capability nobody in the four-way comparison has.**

### 5.1 What exists today

- **Determinism is a `MUST`** (§8.1): identical input hashes → identical result hash, **regardless of
  which peer evaluates it or when.**
- **The expression is content-addressed. The result is content-addressed.**
- **Alternate engines are already admitted against a pinned boundary** (§11, `AE-1`
  materialized-boundary equivalence) — *the machinery for "two different implementations must agree on
  the observable result" is built and has admission evidence requirements.*
- **Purity is explicitly classified** (§6.1), and only pure expressions are safely relocatable.

### 5.2 ⛔ What does not exist

**There is no operation that asks another peer to evaluate an expression.** Searched `specs/` and
`guides/` for a remote-evaluation surface: nothing. `GUIDE-COMPUTE` §9.4's *"transferable compute"* is
**transfer of the PROGRAM, not of the COMPUTATION** — move the subtree, install it there, and it runs
locally under *their* authority; the closure-transfer wire is explicitly deferred. And
`ENTITY-CORE-PROTOCOL` §5.8's chain-construction registry lists **compute reactive re-evaluation as an
explicit *non-site*: local-only.**

⇒ **the only ways to make another peer compute something are to install a subgraph in their namespace
(which needs authority over it) or to dispatch an operation they already implement.**

### 5.3 The shape of the missing design, and why it is nearly free

> **`eval(expression_hash) → result_hash`.** Ask N peers. **Agreement is a hash comparison;
> disagreement is detectable and attributable.**

⭐⭐ **The determinism `MUST` that exists for cross-implementation verification is exactly the
predicate that makes outsourced evaluation checkable** — and the purity classification that exists for
capability checking is exactly the predicate for **what may be outsourced at all.** *Two mechanisms
built for other reasons compose into the one that is missing.*

**What it would buy, stated against the comparison:** iroh has no compute; Nostr has none; ATProto's
computation is an AppView you must trust; BEAM can distribute work and **cannot verify the answer**,
because without content-addressed determinism *"the peer is wrong"* and *"my copy is wrong"* are
indistinguishable. ⭐ **Verifiable redundant evaluation is a property only this architecture can
have, and it is unclaimed** — the same shape as the four-way read's *audit and provenance* finding,
one layer down.

⚠ **The open questions, which are why this is a sketch and not a proposal:**

1. **Who pays?** The requester's budget is theirs, the evaluator's work is the evaluator's. A
   fresh-budget rule like reactive re-evaluation's makes the evaluator fund a stranger's computation.
2. **Is a returned result an authority or a claim?** It must be a **claim** — an attestation that
   *this peer evaluated this expression to this hash* — because the alternative is trusting a result
   you did not derive. ⭐ **And `EXTENSION-ATTESTATION` already carries that shape**, which the bridge
   study independently found for translations.
3. **Impure expressions cannot be outsourced at all**, and the purity split already says which those
   are. *The restriction is free and it is a feature.*
4. **Replay and amplification** — a cheap request that triggers expensive evaluation is the
   dependency-cardinality problem again, now with a remote requester.
5. ⚠ **And the honest caution: N-peer agreement proves consistency, never independence.** If every
   peer runs the same engine, N agreeing answers are **one answer measured N times** — the standing
   warning about shared lineage in conformance, applied to computation. *Independent engines are what
   make the redundancy mean anything, which is why `AE-1`'s admission machinery is the load-bearing
   half of this idea rather than a detail of it.*

---

## §6 The eight-cell map — the instrument for *is there another design we are missing*

The paper corpus derives it: three extensions beyond λ-calculus — **identity** (hash + emit),
**locality** (materialize), **authority** (grant) — give `2³ = 8` coherent systems. Its table, with
the analogs it assigns, and the field placed into it here:

| cell | properties | the corpus's analog | where the field sits |
|---|---|---|---|
| **λ** | pure computation; no identity, no boundaries, no access control | — | a language runtime |
| **λ + identity** | self-identifying computation, convergence, self-description, reactive cascades | a content-addressed build system | ⭐ **Nix · Unison · iroh's blob layer** |
| **λ + locality** | separate spaces, bounded transfer, **no convergence — cannot verify two spaces match** | process isolation without content addressing | ⭐ **BEAM · Syndicate/Synit** — *and the Synit review's verdict is precisely this cell's deficit* |
| **λ + authority** | access control on a flat space; authorization by what, not who | an ACL-based single-machine system | a classical OS without processes |
| **λ + identity + locality** | convergent separated spaces; content moves with verifiable identity, **no access control** | **git across repositories** | ⭐ **IPFS · Nostr** (the author's key is identity, relays are the spaces) |
| **λ + identity + authority** | single-space capability system, content-addressed authorization | **a single-node entity system** | ⭐ **our own single-peer profile** |
| **λ + locality + authority** | separate spaces with access control, **no convergence, no verifiable identity** | **the traditional OS process model** | ⭐ **ATProto** — accounts, hosts and auth without content-addressed convergence *(arguable: their records ARE content-addressed; the authority is not)* |
| **λ + identity + locality + authority** | entity computation; all properties | — | ⭐⭐ **us, and nobody else** |

⭐⭐ **Read as an answer to the question: at this altitude there is no missing design. There are eight;
seven are occupied; we are the eighth.** And the corpus states the claim that makes it falsifiable:
**each extension is independently necessary — remove any one and lose specific named properties.**

⚠ **Two honest caveats.** ① **The analogs are a sorting, not a proof** — the ATProto row especially is
arguable, and the map's value is the *structure*, not the assignments. ② **A combinatorial map over
three predicates says nothing about the design freedom INSIDE a cell**, which is where every real
decision this repository makes actually lives — which is the three-regimes result restated: *the
degrees of freedom are Regime II, inside the cell.*

---

## §7 ⛔ The fourth execution model — the challenge is already answered, by us, unnoticed

The paper corpus lists **three execution models** — *synchronous, continuation, reactive* — claims they
**exhaust the temporal relationships**, and explicitly challenges a reader to find a fourth.

**The three, as temporal relationships between a request and its effect:**

| model | the relationship | our mechanism |
|---|---|---|
| **synchronous** | the caller waits | dispatch and response |
| **continuation** | the caller leaves a forwarding address and departs | `EXTENSION-CONTINUATION` |
| **reactive** | **there is no caller** — a change triggers the work | `EXTENSION-COMPUTE` §7 |

⭐⭐ **And the fourth: DEMAND. The work is registered and nothing happens until a consumer asks** — the
request precedes the effect by an unbounded interval, chosen by the *reader*, which is none of the
three above.

**It is not hypothetical and it is not foreign — it is in our own active docket.** The clock proposal's
**demand-driven materialization**: the clock writes a tick coordinate *"only if something is subscribed
to it — a timer wheel: cost proportional to **scheduled work**, not elapsed time, and **zero on an
idle peer**."* ⇒ **that is lazy evaluation at the tree layer**, and it is the mechanism that makes an
addressable future affordable at all.

⭐ **And the axis is already load-bearing elsewhere:** the four-way read established that reactive mode
is **eager** — a result is computed and written whether or not anyone wants it — with a real
justification (*the reader is absent; a subscription cannot notify a value that was never computed*)
and a real cost (*a high-frequency path re-evaluates per change, answered today by advice rather than
a mechanism*). **Eager-versus-demand is a genuine fourth temporal relationship with instances on both
sides inside this corpus.**

⇒ **Either the claim is corrected to four, or it is defended by arguing demand is reactive-with-a-
different-trigger** — which is the weaker reading, because the *trigger* is the thing that
distinguishes all three of the others. ⚠ **This is a finding against the paper corpus, which is
another team's artifact: it is routed as a finding, never edited here.**

---

## §8 What is owed

1. ⭐⭐ **The formal gap is the one the paper corpus names itself: no operational semantics, no
   confluence proof, no minimality proof for C1–C3.** And it names the cheapest route — **the
   comparative review of tree calculus observes that its self-interpretation is Coq-verified, and that
   expressing our bootstrap evaluator in it would make C1 provable relative to those proofs.** *That
   is a formalization-track item with a named method, and the formalization repo is a sibling.*
2. ⭐⭐ **The remote-evaluation sketch (§5.3)** — the highest-value unclaimed capability in this
   document, with five open questions and two existing mechanisms that compose into it.
3. ⭐ **The fourth execution model (§7)** — a correction owed to the paper corpus, cheap, and it
   legitimizes the laziness already drafted.
4. **The scheduler question (§4)** — unopened, Regime II, and the honest precondition for any claim of
   parity with the actor family on throughput.
5. **Fate-sharing for bindings** (§4's last row) — the Synit review's named innovation, still
   unstudied here: *when a handler dies, its bindings could retract while content persists.*
6. ⚠ **And a measurement, because §4 and §5 are both cost claims:** the arc already owes a
   cost-per-request decomposition. **Add to it the cost of the thing §5 proposes, because an
   outsourced evaluation is only worth asking for if the round trip is cheaper than the work.**

---

## §9 What this does not claim

- **Not authority.** The conjectures, the orderings and the eight-cell map are the **paper corpus's**,
  a leaf; it says plainly that none of it is proved. This document places landed text beside it and
  does not promote it.
- **Not a claim that the actor mapping is exact.** §3's table is a sorting that makes the two real
  holes visible; *inbox-is-a-mailbox* is an analogy that breaks under supervision and fate-sharing,
  which is the point of the row.
- **Not a proposal for remote evaluation.** §5 is a sketch with five unanswered questions, one of
  which (who pays) could sink it.
- **Not a claim that the scheduler gap matters yet.** Nobody has asked for intra-node concurrency.
  **The seats discover by building, and this is a map.**

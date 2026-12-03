# EXPLORATION — the four-way read: iroh, Nostr, ATProto; the performance we actually pay, the connectivity we can actually reach, why this system has no verb — and the fifth read, against the reactive family

**Status:** EXPLORATION (2026-10-16; **second pass 2026-10-17** added §7–§13). Written to be attacked.
Nothing here is ruled.

**Third in an arc.** The first compared architectures, the second designed an application, the third
presented the system as a library. **This one does the three things those left out: what performance
costs, whether the connectivity is actually reachable, and what the system looks like set against the
two systems nearest to it in function rather than in layer.**

⭐ **Second pass — the reactive axis (§7–§13).** The three systems above are all *carriers*: they
answer *whose data is this and how does it move*. **The second pass adds a family that answers a
different question entirely — *when is a derived value correct* — read from Lingua Franca's reactor
model, with Syndicate behind it, against `EXTENSION-COMPUTE` §7 and `SYSTEM-COMPOSITION` §2/§4/§5.**
It is here rather than in its own document because **it closes §4's verb problem from the other side**
(§7) and because the audit it forces is the question this work keeps returning to: *is each component
at the right level of abstraction, and does it sit on the primitive the field has already identified?*
⛔ **It also produces the first findings in this arc that look like defects in landed text rather
than gaps in the pitch** (§9, §12) — and those are proposal material, never a direct edit (`L1`).

**On coverage, stated so the negatives are checkable.** ATProto and Nostr are **not** under-read here —
our own coverage measurement counts them among the best-covered systems in the corpus, ahead of most
of the field. ⭐ **So nothing below is a first reading, and the value is not new facts about them: it
is the four-way SYNTHESIS, which has never been done, and the two genuinely unstudied questions
(§1 performance, §2 reachability).**

---

## §0 The result

1. ⭐ **Our performance story is not *"slower at the same thing"* — it is that we pay asymmetric
   crypto per request and they pay none, while our unit is cacheable and theirs is not.** At one
   interactive reader we lose by an order of magnitude; at N readers of the same bytes we win outright
   (§1).
2. ⭐ **iroh-grade connectivity is reachable, and the missing piece is smaller than we thought: the
   registry answers *name → route*, and what is absent is *id → route*.** That is one backend in a
   meta-resolver already designed for backends — not a redesign (§2).
3. ⭐⭐ **The reason this system is hard to explain is that every comparable system has a VERB and
   this one has a NOUN** — and the fix is structural rather than editorial: *it does not have one
   pitch, it has one per surface*, and the single sentence keeps failing because it is being asked to
   cover four layers at once (§4).
4. **Three use cases are unclaimed anywhere in the corpus** — checked across the specifications, the
   guides and the design register — **and one of them looks like the strongest unoccupied fit the
   system has** (§5).

**The second pass adds five, and two of them are findings against landed text:**

5. ⭐⭐ **The reason this system has no verb is that it answers TWO questions and every comparable
   system answers one** — the carriers answer *whose data*, the reactive family answers *when is a
   derived value correct*, and nothing else in either list answers both (§7).
6. ⛔⭐⭐ **Our reactive propagation is depth-first and has no notion of simultaneity, so in any
   diamond dependency an intermediate derived value is not merely observed — it is WRITTEN:**
   content-stored, history-recorded, version-DAG'd and notified to remote peers. **The final state
   converges; the trace does not, and the trace is content-addressed in three places** (§9).
   ⛔ **And it collides with a landed MUST:** `EXTENSION-SUBSCRIPTION` §6.3 bounds a mirror at
   `1.5 × N` settles, and a mirrored diamond result path settles **2N** by construction (§9.4).
7. ⭐⭐ **Every component of a Lingua Franca tag is already in our execution context and the scheduler
   reads none of them** — `chain_id` is the chain identity, `cascade_depth` is the microstep, and
   `ctx.clock.hlc` is a real hybrid logical clock advanced on **every** tree event at consumer
   position 2. **We compute a tag per event and discard it from the only decision it would improve**
   (§10).
8. ⭐ **Four level-of-abstraction verdicts, and three of the four say the design is right for reasons
   the comparison makes sharper than we had stated them** — reactivity above the tree rather than
   inside the program · exact-path dependencies as named ports · ⭐ **time priced only where a party
   is BLOCKED and work priced everywhere else, because a work bound needs no clock and the corpus
   already declares the wall clock untrusted** · eager rather than demand-driven, **because the reader
   is absent** (§11). ⛔ **The one exception is the finding: the reader on the far side of a
   notification is blocked and nothing is counting for them.**
9. ⛔ **Two further findings:** compute's dependency index has **no admission bound of any kind** where
   subscription — the same consumer class — has three plus a capacity-redirect protocol; and
   `SYSTEM-COMPOSITION` §4.3's parallelism precondition is **stated over the tree and the sharing that
   matters is in the dependency index**, leaving a subgraph able to race itself onto one result path
   (§12).

---

## §1 The performance ledger — honestly, and nothing here is measured

⚠ **Stated first, because it governs everything below: nothing in this corpus measures any of this.**
What follows is a **cost-structure** analysis — what work the specifications oblige per request and
per byte — plus order-of-magnitude reasoning from published algorithm costs. **It is derived, not
measured, and measurement is owed** (§6).

### 1.1 The per-request cost, and it is the real gap

Every authored request obliges, on the receiving side: a canonical decode · **binding every key in
the envelope's `included` map, which is a hash per entity** · a signature verification over the root ·
and **capability-chain verification, which the specification itself describes as costing O(depth)
signature verifications**, bounded by a configured maximum depth. The caller pays a signature to send
and a verification to read the answer.

**So a round trip costs roughly `2 + 2·depth` asymmetric operations plus a hash per carried entity.**

⛔ **iroh pays none of this.** After the handshake, a QUIC stream message costs a symmetric AEAD
operation and whatever parsing the application chose. **Asymmetric cryptography is in their handshake
and nowhere else; it is in our every request.** Asymmetric verification is microseconds; symmetric
AEAD is nanoseconds per byte. **For small, high-frequency requests we are an order of magnitude or
more behind, by construction, and no optimization removes it** — it is what buys a request that a
third party can verify, that can be carried by an intermediary, and whose authorization is
cryptographic rather than a property of the socket it arrived on.

**Three mitigations are already in the text, and one of them is large:**

- ⭐ **Batching is the large one.** The content get operation takes an **array** of hashes, so one
  signed request fetches many entities. **For bulk transfer the per-entity signature cost amortizes
  toward zero**, which is why the gap is a small-request gap rather than a throughput gap.
- **Chain depth is bounded and configured**, so the `2·depth` term is a number the deployment sets.
- **Signature-check caching keyed by the signature entity's hash** is recorded, and the conditions
  under which an in-session request could skip its signature entirely are recorded too — **and ruled
  a non-goal for this revision.** *The escape hatch is identified and deliberately not taken, which
  is the honest state and is different from not having noticed.*

### 1.2 The bulk path, where the intuition is mostly wrong

| Cost | Reality |
|---|---|
| **Framing overhead** — a chunk is an entity, not raw bytes | ⭐ **Noise.** A CBOR map and a type string on a chunk of about a mebibyte is on the order of **0.005%**. The intuitive worry here is simply wrong |
| **Hash algorithm** — SHA-256 default against their BLAKE3 | **Real, and the remedy is allocated rather than designed.** `BLAKE3-256` already has a format code in the agility registry; its status is *allocated, cross-implementation validation deferred*. ⇒ **the fast hash is one validation phase away, not a protocol change** |
| **Manifest round trip** — we fetch a chunk list, they start from a 32-byte root | **Real: one extra round trip before the first byte**, against which our chunking is content-defined and theirs is not (an edit re-sends one region, not the file) |
| **Head-of-line** | **Frame-granular**, since each frame's bytes are atomic on the channel; chunking makes the blocking quantum a chunk |

### 1.3 ⭐ Connection setup — and a new argument for a QUIC binding

Counting round trips to a first response:

- **Here, over TCP:** TCP handshake **(1)** · the channel exchange **(1)** · `authenticate` with the
  first request pipelined behind it, and its response **(1)** = **3 round trips.** *The session itself
  is one round trip — the responder proves itself in the flight completing the exchange — so the
  session layer is not where the cost is.*
- **iroh, over QUIC:** the QUIC/TLS handshake **(1)** · request and response **(1)** = **2.** With
  0-RTT resumption, **1** — which we refuse deliberately, because early data is replayable.

⭐ **The gap is one round trip and its cause is that TCP and the channel handshake are two separate
exchanges. A QUIC binding collapses them into one and closes it exactly.** That is a **second,
independent argument** for a QUIC binding — a latency argument, where the one already on the books is
a migration argument. **Two unrelated reasons pointing at the same document is the strongest signal
this arc has produced for it.**

### 1.4 ⭐ The reframe that matters: their unit cannot be cached

The corpus already ruled the shape of this trade — *latency for cacheability, offline operation and
replay-by-anyone*, on the grounds that **a socket cannot be cached while immutable content-addressed
chunks are ideal cache objects.** Applied to the comparison:

> **A second reader of the same bytes costs iroh a second full transfer from the origin. It costs us
> nothing new if anything anywhere already holds the chunks, and the reader verifies them regardless
> of who served them.**

⇒ **The honest performance statement is a crossover, not a ranking: at one interactive reader we lose,
and the margin is large; at N readers of the same content we win, and the margin grows with N.**
Saying *"we are slower"* without that sentence is as misleading as omitting it.

---

## §2 Can we actually reach their connectivity? — and the missing piece is smaller than assumed

Decompose what *"dial any device, it just works"* is actually made of, and check each against what we
have:

| Component | Theirs | Ours |
|---|---|---|
| **1. id → route** | signed records in DNS or on the mainline DHT, keyed by the public key | ⛔ **absent from the default path** |
| **2. punch through NAT** | folded into their transport | specified, in the signaling extension |
| **3. relay fallback** | their relay fleet, or self-hosted | specified, in the relay extension, with modes |
| **4. migration / multipath** | their forked QUIC stack | a QUIC binding would bring it (§1.3) |

### 2.1 ⭐ The refinement: we do not lack discovery, we have the wrong key

**The registry is a meta-resolver and it already answers a routing question** — it resolves a name to
a peer id, dialable endpoints, attestations, a trust anchor and a TTL. ⭐ **That is `name → route`. What
is missing is `id → route`, which is exactly the shape of a signed-record backend keyed by the public
key.** The previous document called this *cold-start dial-by-identity* and treated it as a hole; **it
is better described as one key we do not index.**

**Why the distinction is load-bearing:** *a name has to have been registered by somebody; a key
requires nothing of anybody.* That is the entire reason *"dial any device"* works with zero setup on
their side and does not on ours — **not because we lack a lookup, but because ours needs a prior act
and theirs does not.**

⭐ **And the structural advantage is real: because our resolution layer is a meta-resolver with
pluggable backends, `id → route` is a BACKEND. For iroh it could not be anything else, because their
identity *is* the key; for us it is an addition that changes nothing above it.**

### 2.2 So: yes, and the honest counterweight

**Architecturally, all four components are reachable without a core change, and three of four are
already specified.** The reason is the layering: **networking here is a component, so each piece
lands independently and any of them can be swapped.**

⚠ **The counterweight: a component you have not built is not a component you have, and four
independently-sequenced pieces are four things that can be late.** Theirs ships as one because it is
fused — which is the same fusion that stops them taking QUIC's finished half and leaving the drafts.
**The trade is consistent in both directions, and that consistency is the point rather than a
coincidence.**

---

## §3 The four-way read

### 3.1 The organizing axis: what can you say about data that is not yours?

| | the published unit | who may write it | mutability | **what you may say about someone else's data** |
|---|---|---|---|---|
| **iroh** | none — bytes | n/a | n/a | **nothing; there is no data layer** |
| **Nostr** | a signed **event** | its author, only | immutable; *replaceable* events keyed on author, kind and tag, tie-broken on an **author-controlled clock** | **nothing** — you publish only your own; relays hold everyone's |
| **ATProto** | a **repo** of signed commits | its owner, through their host | mutable repo, signed commits | **nothing inside the trust model** — aggregation happens in views that sit outside it |
| **this system** | an **entity at a path** | the path's peer is authoritative; others may be **granted** | **both, separated** — the tree binding is mutable, the content is immutable | ⭐ **you may hold and serve their namespace as a cached local view** |

⭐⭐ **The last column is the one that is ours alone, and it is also exactly why this is hard to
describe.** Every other system has a clean answer to *"who may say this?"* because the answer is
always *the author, and nobody else.* Ours is: **the authority is the peer whose namespace it is;
anyone may hold a view of it; and whether a given view is authoritative is not observable from the
endpoint you got it from.** That is strictly more powerful and strictly harder to put on a landing
page — *the corpus has already measured this as the one place our namespace genuinely departs from the
field.*

### 3.2 The schema axis — and the one place ATProto is ahead of us

iroh has a string. Nostr has integer kinds and a specification registry, and the vocabulary problem —
*your `post` and my `post` are different things* — is one the corpus has already found **solved by
nobody, and the place every decentralized system has bled.** ATProto has **Lexicon**, which that same
reading rates **the strongest governance model in deployment.**

⭐ **Lexicon and our type system are the two serious answers in the field, and they differ on where
the schema LIVES: Lexicon resolves through an authority namespace; ours is content-addressed and
travels with the data.** *Theirs is governed; ours is self-describing.*

⚠ **And the honest consequence is that self-describing is not a substitute for governed.** A
content-addressed type tells you what a producer *meant*; it does not stop two producers meaning
different things by the same name. The corpus's own count is that the field's mitigations come in
three layers and **we have one and a half.** ⇒ **governance is the axis where ATProto is ahead, and
it is not an implementation gap — it is a thing we have not designed.**

### 3.3 The reachability-economics axis — and Nostr's genuinely strongest property

**Nostr's publisher needs no infrastructure and no account: sign an event, push it to several relays,
and readers find it.** ATProto needs a host, made portable by the identity layer. iroh needs a relay.
We need a reachable peer, or a mirror.

⭐ **We have no "publish to many, let readers find it" dissemination primitive** — a publication is
served from a peer or from mirrors that must each be arranged. ⚠ **And this is a convergence worth
taking seriously: our own coverage audit independently flagged *dissemination* as one of the weakest
axes in the corpus.** Two methods, arrived at separately, pointing at the same hole.

---

## §4 ⭐⭐ Why this is hard to explain: everyone else has a verb

Line the pitches up:

| | the pitch | its grammar |
|---|---|---|
| iroh | *dial a device* | **verb** |
| Nostr | *publish a note* | **verb** |
| ATProto | *own your account* | **verb** |
| this system | *a content-addressed typed entity graph in a universal address space* | ⛔ **noun** |

⭐ **A verb implies a user and a moment. A noun implies a reader who already cares.** Every failed
attempt in this arc — including the one the previous document had to retract — was an attempt to find
a *better noun*, and a better noun was never going to work.

### 4.1 The fix is structural, not editorial

**This system does not have one pitch. It has one per surface, and the single-sentence version keeps
failing because it is being asked to carry four layers at once.** The library document found its verb
by deriving it from a pain; applying the same method per surface:

| Reading it as… | The verb | The pain it removes |
|---|---|---|
| **a p2p library** | *build a peer-to-peer app without inventing a protocol* | you are handed a socket and must invent everything above it |
| **a sync layer** | *give your devices one filesystem* | every application reinvents sync, badly |
| **a publishing system** | *publish so anyone may mirror it and nobody may alter it* | the host is the single point of failure and of control |
| **an authority layer** | *hand out revocable keys to your own data* | sharing means copying, or trusting someone's server |
| **a substrate for programs** | *let programs exchange typed data with permissions attached* | there is no data model and no authorization under tool-to-tool exchange |

⭐ **And the rule that falls out: never lead with the fourth layer. Lead with the layer the reader is
standing on.** *"It is all four"* is a second-page sentence. Leading with it is the mistake, and it is
the mistake this corpus makes every time it introduces itself.

⚠ **The standing caution, now twice-earned:** a system defined by its generality will describe itself
by its generality unless someone forces it to name a pain. **The pitch is derived from what hurts,
every time, for whoever is reading.**

---

## §5 Use cases the four-way read surfaces — three of them unclaimed

**Checked across the specifications, the guides and the design register: none of the three below is
claimed anywhere.** That is a statement about our own corpus, which is the one region where a negative
is cheap to establish.

1. ⭐⭐ **Programs exchanging typed data under delegated authority.** Typed, self-describing entities
   plus a delegable, attenuable, revocable capability model is precisely the shape this need has, and
   **not one of the other three can serve it**: iroh has neither types nor authorization, Nostr has no
   authorization and a strictly single-author model, and ATProto's authority is a hosting account
   rather than a grant. ⭐ **This looks like the strongest unoccupied fit the system has, and the
   corpus does not mention it once.**
2. ⭐ **Audit and provenance.** Every request is signed, third-party-verifiable and carriable by an
   intermediary — so *who asked for this, under whose authority, and can you prove it to someone who
   was not there* is answerable by construction. **None of the other three can answer it**; it is the
   direct product of the per-request cost §1.1 called our disadvantage. ⇒ ***the thing that makes us
   slow is the thing that makes this possible, and only one of the two is currently written down.***
3. **A personal device fleet.** The corpus already established that the fleet tier needs no content
   lookup at all, because complete membership removes the question — so **we are overbuilt for it,
   which is another way of saying we are strong at it**, and the systems occupying that space have no
   capability model whatsoever.

And two that are claimed but under-pitched: **offline-first and intermittent connectivity**
(store-and-forward is a rung on the ordinary dispatch ladder, not an add-on) and
**publish-and-be-mirrored**, which §1.4 turns into a performance argument rather than an ideological
one — *a popular object gets cheaper to serve as its readers multiply.*

---

## §6 What is worth exploring next

1. ⭐⭐ **Measure §1.** Nothing in the corpus does. The useful unit is not operations per second but
   **cost per request, decomposed** — asymmetric operations, hashes, bytes — because that is
   comparable across implementations and across systems, where a throughput number is not.
2. ⭐ **The dissemination axis** (§3.3), where two independent methods now point at the same hole.
3. **Schema governance** (§3.2) — the one axis where a comparable system is ahead by design rather
   than by maturity.
4. **The agent/program surface** (§5.1) — if it is the strongest unoccupied fit, it deserves the
   treatment the library form just got: a README, a quickstart, and an honest *use something else if*
   paragraph.

**Open, and deliberately not settled here:** whether `id → route` lands as a registry backend or
alongside it; whether the per-surface pitches (§4.1) belong in the published set or stay an internal
lens; and whether the crossover in §1.4 can be stated as a number rather than a shape, which requires
item 1 first.

---
---

# SECOND PASS — the reactive family (2026-10-17)

**What was read, and where, so the negatives are checkable.** Lingua Franca's own documentation (the
reactor model and the distributed-execution chapter) and the discussion that prompted this. Against
it: `EXTENSION-COMPUTE` §1, §2.1, §7.1–§7.5, §8, §9.3, §11 · `SYSTEM-COMPOSITION` §1.4, §2.1–§2.10,
§3, §4, §5, §6.2–§6.6 · `EXTENSION-SUBSCRIPTION` §2.4, §2.6, §2.7, §4.1, §4.5, §4.6, §5.2, §6.3 ·
`EXTENSION-CLOCK` §1–§2, §4 · `EXTENSION-CONTINUATION` §3.5a · `GUIDE-COMPUTE` §5 · **and the active
proposal docket for the clock and continuation surfaces, which corrected §11.3 after it was first
written wrong.** **Opened, not grepped** — an index answers *is there one* and nothing else.

⭐ **And the prior-art search, named by region, because a negative that cites nothing cannot be
contradicted. ① This corpus:** the design register
has **no row** for the dataflow / incremental / reactive family, and a search of `specs/` and
`guides/` for *glitch · topological · fixed point · ordering of re-evaluation* finds the convergence
classes (`SYSTEM-COMPOSITION` §5.2) and nothing on propagation order. **② The frozen pre-split
archive, full-text:** two real hits, and they matter — the **computing-landscape gap-hunt** already
registers the family by name (*the spreadsheet semantic; Adapton / self-adjusting computation; Build
Systems à la Carte; differential dataflow*) against *"what minimal recomputation needs from the
dependency graph"*, and **`EXPLORATION-REACTIVE-CASCADE-DEPTH`** is the study that produced the
shared counter. ⇒ **the FAMILY is registered and the bound was designed; the ORDER was not, and
Lingua Franca is in neither.** **③ The live paper corpus:** a **Synit review** that reaches §9's
conclusion independently, which is §11.4's second method. ⚠ **That review is a leaf, never authority:
every claim below was re-derived against our own text.**

---

## §7 ⭐⭐ Why a coordination language belongs in a read about p2p — and how it closes §4

iroh, Nostr and ATProto are **carriers**. Line up what each one actually decides:

| | the question it answers | the question it does not have |
|---|---|---|
| **iroh** | how do bytes reach a device | *what is derived from them* |
| **Nostr** | who may publish this, and where does it land | *what is derived from them* |
| **ATProto** | who owns this record and who may host it | *what is derived from them* — views sit outside the model |
| **Lingua Franca** | ⭐ **when is a derived value correct** | *whose data is it* — one program, one owner, no authority model |
| **Syndicate / SAM** | ⭐ **when is a derived value correct**, over shared state | content-addressed identity — the paper corpus's review calls this *the* gap |
| **this system** | ⭐⭐ **both** | — |

⭐⭐ **That table is §4's verb problem, stated structurally instead of editorially.** A system that
answers one question gets a verb for free, because a verb is what you call the act of answering it:
*dial · publish · own · react.* **A system that answers two has no single act to name**, which is why
every attempt produced a noun, and why the fix in §4.1 — *one pitch per surface* — is the correct
shape rather than a concession. **The reactive family is the evidence that the two questions really
are independent**: a whole research tradition answers the second while declining the first.

⚠ **And the honest reading of "both" is not a boast.** Answering two questions means carrying two
sets of invariants, and **the second pass finds that the carrier half is in much better shape than
the derivation half** — the wire is pinned to the byte, and the propagation order is unpinned (§9).

---

## §8 Lingua Franca read against `EXTENSION-COMPUTE` §7

**What LF is:** a coordination language over a target language (C, C++, Python, TypeScript, Rust). A
**reactor** holds state, **ports**, **timers**, **actions** and an ordered list of **reactions**; a
reaction **must declare every port it reads and writes**; ports are wired by **connections**. Every
event carries a **tag**, every reactor reacts in **tag order**, each port admits **at most one event
per tag**, reactions of one reactor are **mutually exclusive**, and the compiler **rejects causality
loops it cannot order at a tag**. Distributed execution splits a program into **federates** with a
**Runtime Infrastructure** that grants tag advances — or, decentralized, each federate advances on its
own clock under a **`maxwait`** bound with a **tardy handler** for anything that arrives late.

### 8.1 The mapping, term for term

| Lingua Franca | here | the gap |
|---|---|---|
| **reactor** | an installed subgraph (`system/compute/subgraph`, §3.3) | — |
| **port** | a **tree path** | ⭐ ours is *shared*: any number of subgraphs may read one path, and the path's peer is authoritative. LF's input port admits **one** writer, by construction |
| **connection** | a **dependency-index entry**, `path → (expression_uri, subgraph_path)` | LF's is **declared and static**; ours is **registered at install from a static walk** (§7.1) — nearly the same thing, and the walk's completeness is already a `[MUST]` |
| **reaction** | the root expression, re-evaluated whole | LF re-runs **one reaction**; we re-evaluate the **whole expression** and let the convergence check absorb the no-ops |
| **declared reads/writes** | `audit_subgraph` collects `read_paths`, `handler_targets`, `write_paths` at install | ⭐ **we collect exactly what LF's compiler needs and use it only for the capability audit** (§12.3) |
| **tag** = (logical time, microstep) | ⛔ **nothing** — but see §10: both components exist | **the gap this section exists to name** |
| **precedence graph / tag order** | ⛔ **nothing.** `for entry in dependency_index.match(uri)`, depth-first | §9 |
| **at most one event per port per tag** | ⛔ **nothing.** A result path may be written many times in one chain | §9 |
| **reactions of one reactor are mutually exclusive** | ⛔ **unstated** | §12.2 |
| **compile-time causality-loop rejection** | runtime: cascade depth 16 → freeze with `cascade_limit` | §12.3 |
| **deadline** (physical-time bound on a reaction) | **budget** (`operations`, `depth`) on the reaction; a **wall deadline** only where a party waits — `EXTENSION-CONTINUATION` §3.5a's `completion_deadline_ms` | ⭐ §11.3 — we have the primitive; it is attached to the waiter, never to the derivation |
| **federate** | a peer | — |
| **RTI / tag-advance grant** | ⛔ **nothing, deliberately** | §10.3 |
| **`maxwait` + tardy handler** | ⛔ **nothing.** `§5.5` gap detection answers *did I miss one*, never *is this late* | §10.3 |
| **one source compiled to five languages** | **alternate-engine admission** — `AE-1` materialized-boundary equivalence (§11) | ⭐ same problem, opposite method (§8.3) |

### 8.2 ⭐ What we have that they do not: early cutoff, and it is load-bearing

**LF is presence-triggered: a reaction fires because an event is present at a tag, whatever its
value.** Ours is **value-triggered, on a content hash** — `SYSTEM-COMPOSITION` §5.1 and
`EXTENSION-COMPUTE` §7.2: *if the new result hash equals the old, suppress the write; no event fires,
no further cascading occurs.*

⭐ **That is `early cutoff`, the central optimization of the incremental-computation literature, and
we get the strongest form of it for free because everything is already content-addressed.** The
archive's gap-hunt registered the family that names it; this is the line to draw from it.

⭐⭐ **And it is not an optimization here — it is a termination argument.** It is what makes
`SYSTEM-COMPOSITION` §5.2 class 3 (*cyclic graph over a finite lattice*) converge at all rather than
running to the depth limit, and it is the only termination mechanism that survives the peer boundary,
where the cascade counter is a cooperative hint and the real bound is a TTL. **LF has no equivalent
and does not need one, because LF has no peer boundary it did not compile.**

### 8.3 One semantics, many implementations — the same problem solved the opposite way

LF reaches cross-language agreement by **generating** every target from one source. We reach it by
**pinning an observable boundary** and admitting any engine that matches it (`EXTENSION-COMPUTE` §11:
`AE-1` materialized-boundary equivalence, `AE-2`–`AE-4` cross-engine invariants, `AE-5`/`AE-6`
admission evidence).

⭐ **Generation is strictly stronger where you control the toolchain and strictly unavailable where
you do not.** We cannot make an independent implementer use our compiler, and the whole conformance
posture (*one oracle cannot measure itself*; clean-room parallel implementations) is the position that
falls out of that. **This is the same trade as §2.2's and §1.3's, for the third time: their fusion
buys a property and forecloses a swap.** iroh fused transport with discovery; Nostr fused identity
with the event; **LF fuses the coordination semantics with the compiler.**

---

## §9 ⛔⭐⭐ The finding: our glitch is durable, and the trace is not determined

**A *glitch*, in the reactive literature, is a derived value momentarily computed from a mixture of
old and new inputs, because the propagation reached it before its inputs settled.** Every
push-based reactive system either orders propagation to prevent them or lives with them. **We live
with them — and because our derived values are written to the tree, ours do not vanish.**

### 9.1 The trace, derived from our own pseudocode

Take the diamond: `x` is read by subgraphs `A` and `B`; `A`'s result path and `B`'s result path are
both read by `D`. One external write to `x`. Then, from `EXTENSION-COMPUTE` §7.2's `on_tree_change`
(iterate the matched entries, re-evaluate, `entity_tree.put` the result when the hash differs) and
`SYSTEM-COMPOSITION` §4.1 (a consumer's write fires the **whole** consumer list at `depth + 1`,
synchronously, before the consumer continues):

```
write x                                                   depth 0
  └─ compute: match(x) = {A, B}        ← order not constrained by any document
     ├─ A re-evaluates → put(a)                           depth 1
     │    └─ compute: match(a) = {D}
     │       └─ D re-evaluates — reads a NEW, b OLD        ← the glitch
     │          └─ put(d_intermediate)                    depth 2
     │             ├─ history records it
     │             ├─ auto-version writes a version entry  (position 7)
     │             └─ subscription notifies remote peers    (position 8)
     └─ B re-evaluates → put(b)                           depth 1
          └─ compute: match(b) = {D}
             └─ D re-evaluates again → put(d_final)       depth 2
```

**Two consequences, and the second is the one that matters:**

1. **`D` is evaluated twice**, at its own fresh budget each time (§7.4). Wasted work, bounded,
   multiplicative in the width of the diamond.
2. ⛔⭐⭐ **`d_intermediate` is not a transient. It is an entity** — hashed, placed in the content
   store, bound at the result path, recorded as a history transition, **entered into the version DAG
   by auto-version at consumer position 7**, and **delivered to every remote subscriber** at position
   8. *A value computed from a state that never existed as a whole becomes a durable, content-
   addressed, cross-peer-published fact.*

### 9.2 ⭐ What is NOT violated — and the sentence that invites the misread

**No MUST is broken by the trace above, and saying otherwise would be wrong.** Precisely:

- `EXTENSION-COMPUTE` §8.1's determinism MUST is about **pure evaluation**: identical input hashes →
  identical result hashes. **It says nothing about which inputs an evaluation sees, or how many
  evaluations occur.** It is a statement about the *function*, not the *schedule*.
- `SYSTEM-COMPOSITION` §4.1's *"all tree state is current when any notification fires… no stale reads
  occur at any depth"* is **true**, and it is a **read-after-write coherence** claim: every mutation
  precedes its event, so anyone who reads the tree reads committed state.

⭐⭐ **The misread the text invites — and it is an easy one — is that the second sentence is
glitch-freedom. It is not.** *The tree is current* and *the derived value is consistent* are different
properties, and the trace satisfies the first while breaking the second. **A reader who has just been
told that no stale reads occur does not go looking for a stale input**, and the whole literature on
this failure says the distinction has to be stated or it is lost.

### 9.3 ⛔ The trace is not determined across implementations

`match(uri)` returns a set and **no document constrains the order in which its entries are
re-evaluated.** So for one input, two conformant implementations produce:

- **the same final tree state** (for the acyclic pure case — this is confluence, and it holds), and
- **different intermediate writes** ⇒ different **content-store contents**, different **history
  transitions**, different **version-DAG entries**, and different **notification streams.**

⚠ **The version DAG is the sharpest of those, because it is content-addressed and built to be
compared across peers.** Two implementations running the same inputs produce revision histories that
are not byte-identical, and nothing in the corpus says they should be. ⭐ **`EXTENSION-SUBSCRIPTION`
§5.2's within-subscription ordering MUST is well-formed and its reference order is
implementation-chosen** — *"deliveries MUST arrive in tree-change order — the order in which the
underlying tree changes were committed at the publisher"*: a subscriber may rely on seeing **a**
consistent sequence, never on seeing **the** sequence. That is defensible and it should be *said*.

⛔ **This is the cross-peer seam equivalence-collapse shape, exactly:** a claim that holds locally and
for the issuer, silently collapsing a distinction that springs apart at a cross-peer seam, **masked
because the tests assert the issuer's own convention.** A boundary-hash vector cannot see it — the
same blindness `EXTENSION-COMPUTE` §7.1 already admits for dependency registration.

### 9.4 ⛔⭐⭐ And it collides with a landed MUST

`EXTENSION-SUBSCRIPTION` §6.3 property (i), **bounded amplification, MUST**: over a drive of `N`
external writes, *each peer MUST settle at most `1.5 × N` writes on the mirrored path*, with the
multiplier explicitly *"headroom for transient races, **not** a licence to re-settle."*

⛔ **A mirrored diamond result path settles `2N` by construction.** Each external write to `x`
produces `d_intermediate` and `d_final` at `D`'s result path; both are real tree changes; both match
the subscription; both are delivered and applied. **Two settles per external write against a ceiling
of one and a half.**

**Stated with its precondition, because the precondition is what makes it checkable:** the mirrored
path is a **reactive result path** whose subgraph has **two or more dependencies that change in one
causal chain**. Mirror a *leaf* path and the bound holds; mirror a *derived* one and it does not.
⚠ **Derived, not measured** — the ring measurement behind §6.3 was driven on a different cause
(stale-lap amplification) and would not have surfaced this.

⭐ **And the fix is not to widen the bound** — widening a baseline to get green is the one move the
ratchet exists to prevent. **The invariant to state is the one LF states: a result path settles once
per causal chain.** Which needs §10.

---

## §10 ⭐⭐ The pieces are already on the wire — we compute a tag and throw it away

**LF's tag is `(logical time, microstep)`, and its scheduler's entire job is to run everything at a
tag in precedence order.** Read our execution context (`SYSTEM-COMPOSITION` §1.4) against that:

| LF | ours | status |
|---|---|---|
| **logical time** | **`chain_id`** — immutable through the cascade, *MUST NOT be regenerated mid-cascade*, carried **across the peer boundary** on `system/bounds`, and already indexed peer-locally in a `chain_id → cascade_depth` map with TTL eviction (§3.4) | **present** |
| **microstep** | **`cascade_depth`** — incremented per nesting level, decremented on return, also carried on bounds | **present** |
| a synchronized physical clock | **`ctx.clock.hlc`** — a real **hybrid logical clock**, advanced by the CLOCK consumer at **position 2 of every tree event**, single-owner-writable, readable by every later consumer | **present** |
| **the simultaneity relation over them** | ⛔ **nothing** | **the gap** |

⭐⭐ **So: we compute a tag on every tree event and the one decision it would improve never reads
it.** `ctx.clock` is read by history, for the record. It is not read by the scheduler, because there
is no scheduler — propagation is the call stack.

### 10.1 What the minimal change looks like (design space, not a ruling)

**Levelize the propagation instead of descending it.** Compute's consumer, on a tree change, would
collect the matched dependents into a **dirty set keyed by `chain_id`** and re-evaluate in
**topological order of the installed dependency graph**, deferring any subgraph until every dirty
upstream it reads has settled — then write each result **once**. Glitch-free propagation; `D`
evaluates once, from settled `a` and `b`; `d_intermediate` never exists.

⭐ **Three reasons this is smaller than it looks:**

- **The graph is already there.** The dependency index is `path → dependents`; each subgraph's
  registered dependency set is its transpose, and §7.1's static walk is already a `[MUST]` for
  completeness. **Nothing new has to be collected.**
- **The keying structure is already there, for another reason.** A per-chain dirty set is bounded by
  exactly what bounds the §3.4 `chain_id → cascade_depth` map, with the same TTL eviction.
- **Early cutoff survives it.** Levelizing changes *when* a result is compared, never whether — the
  convergence check applies unchanged, and it gets *stronger*, because a dependent compared once
  against settled inputs cuts off more often than one compared twice against mixed ones.

⚠ **And the honest costs.** It gives up the simple claim that a `tree.put` returns with the whole
cascade settled on one stack (§4.1's *settled state*) — or keeps it, at the price of a per-chain
scheduler inside the write path. It makes `cascade_depth`'s meaning *level* rather than *stack depth*,
which is a change to a number three thresholds are calibrated against. **Neither is a reason not to;
both are reasons it is a proposal and not an edit.**

### 10.2 ⭐ The accounting side arrives at the same mechanism

`EXTENSION-SUBSCRIPTION`'s answer to volume is **`rate_limit`, which DROPS** notifications without
terminating the subscription — sound, because a subscriber re-reads and recovers. ⛔ **Compute cannot
drop.** A skipped re-evaluation leaves a **stale result path with nothing recording that it is
stale** — there is no gap detection on a derived value and no reader-side correction.

⇒ ⭐⭐ **Compute's analogue of a rate limit is COALESCING, not dropping** — and coalescing a burst
into one re-evaluation is the §10.1 mechanism, reached from the cost side instead of the correctness
side. **The paper corpus's Synit review reaches it a third way**, from SAM's patch coalescing within a
turn, and says of our convergence check that it *"partially handles this"* — which §9.1 is the
worked-out version of.

### 10.3 ⛔ What cannot be fixed this way, and the first-principles reason

**§10.1 is per-peer. The cascade crosses the boundary as a notification, and the receiving peer
cannot know whether more of the chain is coming.** LF buys cross-federate determinism two ways and
**we can take neither as-is**:

- **An RTI granting tag advances.** ⛔ **A coordinator every participant must consult, that can also
  lie about time.** Rejecting it is not a preference — it is the premise of the whole system, and the
  same reason the connectivity decomposition in §2 has no equivalent of their relay fleet as a
  *requirement*.
- **`maxwait` + a tardy handler.** ⭐ **This one is actually available to us, and it is the honest
  shape of the trade: determinism bought with bounded waiting, which costs only latency.** LF's own
  framing is the useful part — `forever` is deterministic and risks deadlock on upstream failure, `0`
  is maximally available and maximally tardy, and the middle is a number the deployment picks.

⛔ **And we have no analogue of the tardy handler at all.** `EXTENSION-SUBSCRIPTION` §5.5 gap
detection answers *did I miss a notification*; nothing answers *this notification is late relative to
a value I have already derived and published.* **That is a named, well-studied primitive in a family
we have otherwise converged with, and the corpus does not have it.** ⇒ **the honest position:
glitch-freedom is reachable per-peer (§10.1) and is NOT reachable cross-peer without either a
coordinator we refuse or a waiting bound we have not designed.**

---

## §11 The level-of-abstraction audit — four verdicts

**The standing question, answered against the comparison rather than from taste.** Three of four say
the design is right, and the comparison sharpens *why* past where the corpus had stated it.

### 11.1 ⭐ Reactivity belongs above the tree, not inside the program — and LF is the proof

Our reactive layer is an **emit consumer** (position 5), so it observes *a tree change* and has no
opinion about where the change came from. **`EXTENSION-COMPUTE` §7.5 already says the consequence out
loud:** an inbox delivery writes to a path, that write triggers notification, subscriptions fire and
compute re-evaluates — *"the dependency graph IS the continuation — no special continuation type is
needed."* **One mechanism covers a local write, an inbox delivery, a sync, and a cascade, with zero
special cases.**

⭐ **LF put reactivity inside the program, and its distributed story is therefore a second mechanism
bolted underneath** — federates, an RTI, tag-advance grants, clock synchronization, `after` delays
sized against clock skew. **Every one of those exists because the coordination semantics were fixed
before the network was considered.** ⇒ **the layering is right here, and the evidence is that the
system that chose the other order had to add a coordinator to recover.**

### 11.2 ⭐ Exact-path dependencies are the named-port choice, reached independently

LF's distinguishing primitive, per its own discussion, is **named ports** — connect individual inputs
and outputs rather than whole components, so routing is precise and nothing re-runs because a sibling
moved. **`EXTENSION-COMPUTE` §7.1 made the same call: dependencies are EXACT-PATH, no prefix or
subtree matching**, and *"each watched path must be registered explicitly."*

⭐ **Same decision, same reason, and ours is cheaper to compose than the comparison suggests**, because
§7.1's first subtree pattern — *a parent entity whose data references its children, so the parent's
hash changes when any child does* — is a **content-addressing freebie**: the aggregate is a hash, so
subtree observation is one exact dependency and no new primitive. **Three compositions documented
instead of a primitive added is the right instinct and it holds up.**

### 11.3 ⭐⭐ Work is priced everywhere; time is priced only where a party is blocked

**LF prices TIME.** A `deadline` bounds physical time from tag to reaction completion; `maxwait`
bounds waiting; `after` delays are sized against measured latency plus clock skew; the runtime
synchronizes clocks and documents the precision it achieves. **We price WORK** — `operations`,
`depth`, `cascade_depth` — and every one of those is counted locally.

⭐⭐ **A work bound is verifiable by the party enforcing it, needs no clock, and cannot be gamed by
lying about time. A deadline needs a clock you trust, and `EXTENSION-CLOCK` §7.2 already declares the
wall clock untrusted.** ⇒ **the choice is forced by the threat model, not preferred**, and it is the
same reasoning that refuses 0-RTT in §1.3: *we do not accept a primitive whose safety rests on
something an adversary controls.*

⚠ **And "we have no deadline" would be false — the corpus has one, and reading it changes the
finding.** `EXTENSION-CONTINUATION` §3.5a is landed and normative: a standing join carries an opt-in
**`completion_deadline_ms`**, a per-round wall budget armed when the round opens, with an
`on_incomplete` policy of *abandon* or *fire-partial* when the deadline passes with the expected set
incomplete. A draft beside it makes a wall coordinate **addressable as a tree path**
(`system/clock/at/{ms}`), so *"wake me at a time"* becomes a subscription on a path that does not
exist yet — **the deadline arrives as reactivity above the tree, which is §11.1 holding under its own
weight**, and it materializes **on demand** (a timer wheel: cost proportional to scheduled work, zero
on an idle peer), which is §11.4's laziness used exactly where laziness is right.

⭐⭐ **So the real pattern is sharper than *budgets not deadlines*: time is priced exactly where a
party is BLOCKED — a request (bounds TTL), a join waiting on a set (§3.5a) — and work is priced
everywhere else.** That is a principled line, and it holds for everything except one party.

⛔ **The exception is the gap: a derived value has no freshness bound, and the interactive reader IS
blocked — on the far side of a subscription, where nothing is counting.** Depth 16 bounds how far a
cascade goes, never how long it takes; a result path carries no *correct-as-of*, and §10.2 established
that a skipped re-evaluation leaves nothing recording the staleness. ⇒ **the question is not whether
to adopt deadlines — we have the primitive and it is already path-addressed — but whether the blocked
party on the far side of a notification is one the model should recognize.**

### 11.4 ⛔ Eager, not demand-driven — because the reader is absent

The incremental-computation line the archive's gap-hunt registered (Adapton, self-adjusting
computation) is **demand-driven**: nothing recomputes until someone asks. Ours is **eager** — a result
is computed and written whether or not anyone wants it.

⭐ **Eager is right here, and the reason is the same one that drives mirroring and store-and-forward
everywhere else in the corpus: the reader is remote, intermittent and frequently not there.
`subscription` cannot notify a value that has not been computed, and an offline reader cannot create
demand.** *Our reactive mode is eager for exactly the reason our transfer model is cacheable* — which
is §1.4's crossover again, in the derivation layer.

⚠ **But eager without coalescing is where the choice costs**, and `SYSTEM-COMPOSITION` §6.3 names the
hazard (*a compute expression reading `system/clock/state` re-evaluates on every clock advance*) and
answers it with **advice to the author** — *scope your patterns narrowly* — rather than a mechanism.
**Advice is not an enforcement point.** ⇒ §10.2.

---

## §12 Two further findings, both against landed text

### 12.1 ⛔ Compute's dependency index has no admission bound; subscription has three and a protocol

**Both are classified identically** — `SYSTEM-COMPOSITION` §2.1, *unbounded reactive: produces tree
writes that may trigger arbitrary further cascading.* What each one carries:

| | subscription | compute |
|---|---|---|
| per-registration lifetime cap | `max_events`, `max_duration_ms` (§2.4) | **none** |
| per-registration rate cap | `rate_limit` (§2.4) | **none** |
| per-dispatch budget | `notification_budget` (§4.5) | ✓ `reactive_budget` (§7.4) |
| **capacity on the watched path** | ✓ `max_subscribers_per_prefix` (§2.7), with an **`at_capacity` redirect carrying alternatives** (§2.6) and a dissemination-tree story (§8) | ⛔ **none** |
| graceful shed under load | drops notifications without terminating (§4.6) | ⛔ **none — and must not** (§10.2) |

⛔ **Searched `specs/` and `guides/` for a dependents cap, a fan-out cap, or a dependency-index
capacity: none exists.** `SYSTEM-COMPOSITION` §6.2 says compute's emission is *"bounded by dependency
count"* — **and no document bounds the dependency count.** §9.3's recommended limits are budget,
depth and cascade depth; none of them is a cardinality.

⭐ **Why it is a real asymmetry and not a missing nicety.** §7.4 is explicit that a reactive budget is
*"fresh, independent, NOT derived from the writer's remaining budget"*, and the rationale is sound —
the installer chose the dependency, so the installer pays. ⇒ **the writer does not pay for the
reactivity they trigger, and nothing caps how many parties may attach to one path.** One cheap write
to a popular path fans out to N re-evaluations, **each individually conformant**, with the aggregate
unbounded. **That is the same shape `EXTENSION-NETWORK` §10 obligations 4–6 were written for** —
*every deposit conformant, the sum a denial of service* — and it was fixed there by bounding the
aggregate, not the member.

⭐ **And the admission point already exists:** `system/compute:install` audits the whole expression
graph (§3.3). **A cardinality check belongs where the audit already is.**

### 12.2 ⛔ §4.3's parallelism precondition is stated over the wrong graph

`SYSTEM-COMPOSITION` §4.3: *"Independent subtrees with no shared dependencies MAY be processed
concurrently… the observable outcome is equivalent to serial processing in the defined consumer
order."*

⛔ **"Subtrees" is the tree, and the sharing that matters is in the dependency index.** Two writes in
wholly unrelated subtrees can both be registered dependencies of **one** subgraph — that is the normal
case, not a corner — and then a parallelizing implementation may re-evaluate **one subgraph
concurrently with itself**, with two evaluations racing to write **one result path**. §7.2's write is
a plain `entity_tree.put`, not a CAS, so **the loser's value can be the one that survives**, and it
can be the one derived from the older input.

⭐ **LF states the invariant we do not have: *the execution of any two reactions of the same reactor
are mutually exclusive — atomic with respect to one another.*** We have no such sentence about a
subgraph. ⇒ **the missing MUST is per-subgraph serialization of re-evaluation**, it is cheap (a
per-subgraph lock, or a CAS on the result path with retry), and **it is what §4.3's own
*"equivalent to serial processing"* needs in order to be checkable** — as written, the clause is
satisfiable by an implementation that races, because the precondition it keys on is about a different
graph.

### 12.3 ⭐ The install-time cycle check is one hop from free

LF's compiler **rejects a causality loop it cannot order at a tag**. We detect the same condition at
**runtime**, at cascade depth 16, by freezing the subgraph with `cascade_limit` — and `GUIDE-COMPUTE`
§5.4 tells the author the likely cause in prose: *"usually a dependency cycle between subgraphs (A
writes to B's input, B writes to A's input). Fix the cycle, then re-install."*

⭐ **`audit_subgraph` already collects `read_paths` and `write_paths` per subgraph at install
(§7.1/§3.3), for the capability audit.** The union of those over installed subgraphs **is** the
graph; a cycle check is `O(V+E)` over a set the peer already holds under
`system/compute/processes/*`.

⚠ **And the reason it cannot be a refusal in general is worth stating, because it is the open-world
difference and it recurs:** the other half of a cycle may be installed later, by a different party,
or closed by a non-compute writer, or by a path kept current from another peer. **So the right form is
a diagnostic at install — refuse a cycle wholly within one install, report one that closes against
already-installed subgraphs — never a claim to have proven acyclicity.** *A closed-world check
reported as a guarantee is worse than no check.*

---

## §13 What the second pass leaves owed

**Ordered, and none of it is ruled here.**

1. ⛔⭐⭐ **A proposal for levelized propagation** (§10.1), carrying with it the §9.4 mirror-bound
   collision, the invariant to state (*a result path settles once per causal chain*), and the honest
   cost to `cascade_depth`'s meaning. **This is the item; everything else in §9–§12 is downstream of
   it or small.**
2. ⛔ **Two one-sentence MUSTs that are cheap and independent of item 1**: per-subgraph
   mutual exclusion (§12.2) and a dependency cardinality at install (§12.1). **Each needs a named
   enforcement point before it is worth writing** — a conformance check for the first, the install
   audit for the second.
3. ⭐ **Say in `SYSTEM-COMPOSITION` what §4.1's settled-state sentence does and does not promise**
   (§9.2). **This is a wording change with no semantic content and it prevents the misread that
   produced this whole section.**
4. **The install-time cycle diagnostic** (§12.3) — and it must be shipped as a diagnostic, with the
   open-world caveat in the text, or it will be read as a guarantee.
5. ⭐ **The question §11.3 opens — and it is not the one it looked like before the proposals were
   read.** The deadline primitive exists (`EXTENSION-CONTINUATION` §3.5a, landed; the addressable
   wall coordinate, draft), **and it is attached to every blocked party except one: the reader on the
   far side of a notification.** The open question is whether a derived value should carry a
   *correct-as-of*, and that is a design question, not a missing primitive. ⚠ **This item was
   initially written as *we have no latency bound anywhere*, which is false — the correction came
   from opening the active proposal, not from the specs index.**
6. **A tardy-notification shape** (§10.3) — *this is late relative to a value I already derived*, as
   distinct from §5.5's *I missed one*.

⚠ **And the measurement from §6 is still first in line overall**, now with a second subject: **§9's
wasted re-evaluations and duplicate writes are a cost, and the diamond width is the parameter.** A
cost-per-request decomposition that ignores the derivation layer would measure the cheap half.

**Open, and deliberately not settled:** whether a tag-ordered propagation can keep §4.1's
single-stack settled-state guarantee or has to trade it; whether `chain_id` is the right simultaneity
key or whether the HLC should be (the first is causal and already crosses the wire, the second is
comparable across peers that never met); and whether any of §12's three is urgent enough to route
ahead of the body currently accumulating, which is a cadence call and not ours.

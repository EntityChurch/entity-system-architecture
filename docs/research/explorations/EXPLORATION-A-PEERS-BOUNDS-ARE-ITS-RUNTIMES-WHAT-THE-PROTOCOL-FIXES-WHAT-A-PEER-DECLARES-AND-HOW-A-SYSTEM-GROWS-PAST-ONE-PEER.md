# EXPLORATION — a peer's bounds are its runtime's: what the protocol fixes, what a peer declares, and how a system grows past one peer

**Status:** Exploration (design record). Not a proposal, not normative. **Date:** 2026-11-20.
**Question.** Does the system bound how much a peer can hold — in memory, on a medium, in entity count, in history?
Or does whoever builds the peer choose those bounds? If the builder chooses them, how does the builder know what was
chosen, how does anyone else learn it, and what does a system do when one peer's bounds are not enough?
**Method.** Read from the text. **Regions searched:** the core specification (§1.4, §1.7, §1.10, §1.11, §3.9, §3.13,
§4.10, §6.3, §9.4, §9.5); all of `specs/` and `guides/` for residency, hydration, durability, capacity, sharding and
footprint; the design register's PS, DV, RC, IN and SB families; `docs/proposals/` and `docs/research/` (the store
proposal, the infra horizontal-scaling analysis, the compute-budget exploration, the device and storage
operational-state analysis); the pre-split archive's derivation of persistence as an emit consumer (v7.0).
**Rests on:** core §1.7, §1.10, §1.11, §4.10 · `SYSTEM-COMPOSITION` §6.7 · `EXTENSION-TREE` §3.3 ·
`PROPOSAL-AN-ANSWER-ABOUT-A-WRITE-IS-TRUE-AND-WHAT-IS-IN-MEMORY-IS-NOBODY-S-BUSINESS-ABOVE-THE-STORE` (DRAFT 3, not
folded).

---

## §1 The finding

**The protocol bounds requests. It never bounds what a peer holds.** The data model is two maps, path → hash and
hash → entity (core §1.7), and neither has a size. How a peer stores them is implementation-defined, and memory-only,
persistent and mirrored deployments are all conformant (core §1.10, §9.4). The bounds the core does require are
**admission bounds** on one request or one session: payload size, chain depth, nesting depth, pre-authentication
budgets (core §4.10). Each must be finite and declared, and **its value is the deployment's**. Nothing in the core
limits tree size, entity count, store size, history depth or body size. Large bodies are chunked (EXTENSION-CONTENT).

**So every holding limit a peer has is a choice its builder made, and every such choice is a trade-off.** A peer that
keeps everything in memory is fast and loses in-flight state on a crash. A peer that flushes every commit survives a
power cut and pays for it on every write. Neither is a defect. **A defect is an answer that misstates the choice**:
a memory-only peer that claims a write is kept, a cold read that answers *absent*, a failed read that answers *not
found*. The store proposal's §6.7.6 rules those out, whatever the peer chose.

**One landed sentence made the choice for everyone.** `SYSTEM-COMPOSITION` §6.7.4.1: *"Persistence implementations
MUST hydrate the in-memory stores at peer startup … Hydration reads both persisted content and persisted
location-index entries into memory."* A peer that obeys it holds every entity it has stored in RAM, so a durable
peer's capacity is bounded by its memory. That contradicts §6.7.5, two headings later (*"whether any given entity is
stored in memory, persisted, synthesized on demand"* is free), and core §1.10. The derivation shows how it happened.
The archive proposal that introduced persistence as an emit consumer wrote hydration as a **baseline pattern**, scoped
to *"the patterns and scales explored so far"*, over a store trait whose `iter()` existed *"for hydration"*. It was
folded as a universal MUST. **This is not a new finding.** The store proposal has carried the fix since its first
draft (§3.7): **readiness**, meaning durable state must be readable before the peer serves, from memory or from the
medium. It is unfolded because that proposal folds whole, once validated. Until then the ceiling is our text, not the
protocol. **What this pass adds is the rest of the rule's homes.** `EXTENSION-ATTESTATION` §5.7 restates the
hydration model. `EXTENSION-COMPUTE` §7.1 makes a restart scan a `MUST` where the outcome (an index that is current) is
all a caller observes. `EXTENSION-QUERY` §9.1 and the restart guide's §7 teach the scan as the default. The proposal's
first DRAFT 3 amendment carries all four, so the fold leaves no home behind.

**The document that carries the rule is a specification titled as a guide.** `SYSTEM-COMPOSITION` is headed *System
Composition Guide*, says it is *"normative for peers implementing multiple system extensions"*, and holds 26 `MUST`s.
Its declared subject is how extensions compose through the emit pathway. Where a peer keeps its state is not that
subject, so the hydration rule was outside the document's scope as well as wrong.

## §2 What the text does cost, and whether it forces it

A rule can also impose a cost that grows with something, without bounding anything. Each candidate, read against its
own section:

| text | cost grows with | forced? |
|---|---|---|
| `SYSTEM-COMPOSITION` §6.7.4.1, *"MUST hydrate … into memory"* | entity count, in RAM | **yes**, until the store proposal folds |
| `GUIDE-RESTART-AND-PERSISTENCE` §3, *"at start, the handler reads its tree entries and rebuilds"* | entity count, at boot | no (a guide), but it is the pattern taught; the store proposal §7.5 rewrites it |
| core §6.3, listing: *"MUST first filter … then apply offset and limit"*, and §3.9's total `count` | the width of **one directory**, per page | **yes.** Offset paging over a filtered set, plus a total, costs O(width) per page and O(width²/page) to page through. A cursor (*start after*) and an optional count would make a page cost O(page). The core's to change |
| `EXTENSION-REVISION`, commit as `build_trie(compute_bindings(tree, prefix))` | — | **no.** The pseudocode fixes the root, not the method. `EXTENSION-TREE` §3.3: *"same bindings produce the same trie root hash. Two implementation strategies exist"*, and incremental maintenance is one of them |
| `EXTENSION-CONTENT` §3.4, reassembly by `concatenate` | — | **no.** The section says it is *"a published algorithm reference, NOT a substrate primitive"*. Serving the chunks in order is conformant |

**Every row that forces a cost is our text. Only one is the core's, and it scales with a directory's width, not
with the size of the store.** A peer's capacity is limited by the medium it chose, and by whether its own design
keeps things in memory that the protocol does not ask it to.

## §3 The envelope — the axes a builder chooses

Call the set of choices a peer's **envelope**. Each axis below is independent, and none is the protocol's:

| axis | the range | what each end costs |
|---|---|---|
| **residency of the index and headers** | resident in memory ↔ a bounded cache over the medium | resident: count bounded by RAM, lookups never wait. Cached: count bounded by the medium, a miss costs a medium read, so every read must be able to wait (store proposal §3b) |
| **residency of bodies** | resident ↔ cached | the same, per byte. Bodies are already chunked |
| **durability: which failure an answered write survives** | none (memory-only) · process exit (the commit reached the operating system) · OS crash and power loss (the commit was flushed) · loss of the machine | each step costs more per commit: a flush, then a second copy. **The last is not a store property**: it needs another peer holding the data. One peer can promise another nothing beyond its answers, and data is safe because it is replicated (register PS-4) |
| **capacity: a hard bound** | none ↔ declared, in bytes **and** in count (separate axes) | at the bound the store refuses, `507 storage_full`, and nothing lands (store proposal §6.7.6 items 1 and 4) |
| **capacity: a soft bound** | none ↔ declared | past it the peer reclaims space, using `GUIDE-GC` §5.1's pressure trigger. Reclaiming costs latency at the moment pressure is reached |
| **restart cost** | O(configuration) ↔ O(entities) | O(configuration) when derived indexes are persisted with the data or rebuilt lazily; O(entities) when they are rebuilt by a scan. This costs boot time, never correctness, provided an index answers only once it is current (store proposal §3.7) |
| **derived state** | written in the binding's commit ↔ rebuilt from the tree | either is conformant. An index entry applied **before** a commit that can still fail is not, because the binding never lands and the index still answers for it (store proposal §6.7.6 item 1) |
| **concurrency** | a blocking store ↔ an awaitable store | the substrate decides (a browser page cannot block), not the protocol |
| **footprint floor** | code, the key, the core type floor (§9.5), per-session state, admission buffers | §4.10's figures are *recommended defaults*. A 16 MiB payload default is half the memory of a 32 MiB device, and that device declares a smaller bound and stays conformant |

**Four envelopes, to show the range. They are illustrations, not measurements:**

- **A compute peer, memory-only.** No durability, and it holds what RAM holds. A restart is a fresh peer, which
  `SYSTEM-COMPOSITION` §6.7.4 calls *"a deployment choice, not a conformance failure"*. The fastest shape there is.
- **A personal peer in a browser.** A medium-backed store with a bounded cache. Durability across a tab closing,
  under the durability setting the browser medium offers. Count is bounded by the origin's quota.
- **An archive or aggregating peer.** Flushed commits, a cached index, derived indexes persisted with the data. Count
  is bounded by disk, and a restart costs O(configuration).
- **A constrained device.** Memory-only or on flash, with small admission bounds. The restart rule's
  randomness requirement (register SB-7) is its one hard dependency.

## §4 Declaring the envelope

**Why say it.** A builder needs to know what was chosen. A holder of authority needs to know which restart branch a
peer takes, so it knows whether to re-establish after a restart. **A conformance figure needs to say which envelope it
was measured in**: a figure from a memory-resident peer says nothing about durability, and one that does not name its
envelope cannot be compared with one that does.

**Where: no new mechanism.** The system already has two sites, and each takes half:

- **The declared half is configuration.** `system/config/{concern}` (core §3.13) is open-ended, keyed by concern, and
  SHOULD-tier self-description. Core §4.10 is the precedent for its form: *a finite declared bound; the value is the
  deployment's*.
- **The measured half is operational state.** Register DV-1 ruled that store accounting (entities, bytes, reclaimable
  space) is an operational-state entity the store maintains, read through ordinary tree reads, with counts from
  QUERY and reclaimable space from `GUIDE-GC`. It is not an extension. The store proposal §3b item 8 (*"a bound that
  is not measured is not a bound"*) is the same requirement from the store's side.

**What a declaration is: a claim, never a guarantee.** Another peer may read it, and it cannot verify it (PS-4). What
a declaration buys is a stated contract against which the peer's own answers can be checked, for example by the
store proposal's §8 row *"a write survives what it was answered for"*.

**What it would carry.** A sketch, not a type: the composition (memory-only, persistent, mirrored); the failure an
answered write survives; hard bounds in bytes, count and body size; soft bounds and the response to them; whether the
index is resident or cached; the restart-cost class. **Open:** whether this is guide text that names the fields, or a
type beside core §3.13's; and its words, which pass the `coined` gate and an entry in `docs/CONFIGURATION-SPACE.md`
before any of them is used in a spec.

## §5 Past one peer

**The data model is already universal.** Every peer's data lives in one address space under that peer's namespace,
and any peer holds a local view of it (core §1.4). Data held from a remote peer is structurally identical to local
data, and the content store keeps one copy however many paths name it (core §1.7). **So "the universal tree" is the
address space, never one peer's holdings.** A peer that aggregated every other peer is permitted by the model. It is
bounded by its own envelope, by the grants it holds, and by unique content: dedup means the cost is distinct bytes,
not the number of views over them.

**The peer is the unit of partition.** The corpus already has three ways to split work:

- **by peer**: a service pool of shard-keyed members (`GUIDE-PEER-COMPOSITIONS` §5.3), a compute pool (§5.7), and a
  hub with followers (§5.4);
- **by prefix within a peer**: versioning, history and persistence are scoped by prefix (`SYSTEM-COMPOSITION`
  §6.7.3, register F-47), and compute is split spatially (register RC);
- **by a derived key with declared routing**: state placed by a key both parties can compute, with no coordinator,
  and durable placement published like an MX record (`ANALYSIS-INFRA-HORIZONTAL-SCALING-AND-STATE-COORDINATION`).

**Composing with a system built for a different envelope** puts the entity system in the control plane and something
else, a cache like Redis or an object store, in the data plane. The text already admits it. Core §1.11 permits any
internal divergence behind a conformant boundary. `SYSTEM-COMPOSITION` §6.7.3 names entities that are *"views over
external state"*, and `DOMAIN-LOCAL-FILES` is the landed instance. `GUIDE-PEER-COMPOSITIONS` §5.6's bridge states the
limit: no transaction spans both sides. Under that shape the tree holds the cache's configuration, the capabilities
that reach it, its lifecycle, and anything that must be content-addressed, signed, versioned or converged. The hot
data stays in the cache and appears in the tree as a view, or not at all. **What leaves the tree gives up what the
tree provides**: per-entity addressing, history, convergence, and capability checks on each entity (the handler is
the only gate). **The test for each datum is whether it needs addressing, signing, convergence or versioning.** If it
does, it goes through the tree.

**What is not designed yet:** composition-level conformance (`GUIDE-PEER-COMPOSITIONS` §10); moving a peer between
envelopes (entity state is independent of storage, so a tree moved by sync to a peer with a different envelope
should arrive unchanged; that claim has not been tested); traversing an aggregated view at scale.

## §5a One namespace across several machines — what the model already decides, and what is open

§5 splits work **between** peers. The harder question is one peer, one identity, whose holdings outgrow one machine.
No text designs it. The model already settles three parts of the answer, and leaves three open.

**Settled by the model:**

1. **The content store shards by hash, freely.** It is immutable and content-addressed (core §1.7), so any hash can
   live on any shard, a put is idempotent, and no write needs coordination. Dedup holds per shard. Across shards it
   holds if placement is a function of the hash.
2. **The location index shards by path prefix, and a write needs no distributed commit.** A `tree_put` binds one path
   (`SYSTEM-COMPOSITION` §1.1, core §6.10's per-binding atomicity), so it lands on the one shard that owns the path.
   Only operations that bind several paths at once (`GUIDE-TRANSACTION`, a merge) cross shards. Path-prefix placement
   also keeps a listing, a capability's path scope and a subscription's prefix on as few shards as the prefix spans.
3. **The two keys disagree, by design.** The tree's trie routes by the hash of the path (`EXTENSION-TREE` §3.3), not
   its hierarchy, while listings and scopes follow the hierarchy. So a peer sharding its index by prefix computes a
   snapshot root over a prefix that spans shards by gathering their bindings, and a peer sharding by trie bucket must
   fan a listing out to every shard. From the trie's structure, a shard that owns a bucket owns a subtrie whose root
   the parent node composes. That has not been checked against §3.3's node encoding.

**Open:**

- **Who signs.** One identity across machines means one key on several machines, or a key on one machine that the
  others reach. Each costs something different, and `GUIDE-PEER-COMPOSITIONS` §10 lists *composition identity* as open.
- **Derived state across shards.** A query, attestation or compute index over the whole peer is either partitioned
  with the data and answered by scatter-gather, or held by one shard that follows the rest. Both are standard and
  neither is written down.
- **When to split at all.** §5's composition by peer is designed, and one large peer is not. Whether a namespace
  ever needs to outgrow a machine, rather than being split into peers that each fit one, is the first question. The
  answer depends on workloads nobody has measured (§7).

## §6 What grows, and what cleans it up

Under default operation the content store only grows. In the archive's store trait there is *"no delete in normal
operation"*, a refused bind can leave unbound content behind (store proposal §6.7.6 item 1), superseded versions
remain, and data held from remote peers accumulates. **`GUIDE-GC` owns what is live and when to reclaim.** The
envelope's soft bound (§3) is its pressure trigger (`GUIDE-GC` §5.1), and DV-1's reclaimable-space figure is its
signal. A peer with no soft bound and no hard bound has declared that it grows until its medium refuses.

## §7 The peer sheet — what each implementation states about itself

**Purpose: informational, and comparable.** Anyone choosing, running or connecting to a peer should be able to learn
its architecture, its bounds and what it offers from one page, laid out the same for every implementation, the way a
network stack states which transports it supports. The form follows prior art: a **PICS** (Protocol Implementation
Conformance Statement, ISO/IEC 9646-7) is a fixed questionnaire every implementation of a protocol fills in, and an
IETF *Implementation Status* section (RFC 7942) records running code against a draft. **It is not a build order and
not a conformance claim.** If something in a returned sheet bears on the design, it goes through a proposal
like anything else.

**Rules for filling it in.** One column per configuration the implementation ships. A memory-only default and a
SQLite option are two columns. **Every cell is one of *declared*, *measured* (with how) or *unknown*.** *Unknown* is
a correct answer and a blank is not. Under the core's §1.11 nothing here is anyone else's business at the boundary,
which is why it is stated rather than tested.

| § | section | what it records |
|---|---|---|
| 1 | **Identity** | implementation, version, the configurations shipped, target platforms (native OS, browser, mobile, embedded), language and runtime |
| 2 | **Conformance** | the profile claimed (core §9.0, `core` / `full`); the latest figure in the published form (content digest, pass / warn / fail / skip); **the configuration that figure was measured in** |
| 3 | **Protocol surface** | core text version; extensions installed and their versions; SDK level; content hash formats and key types accepted |
| 4 | **Transports and channels** | transports (`tcp`, `websocket`, `quic`, `webrtc`, `http`, `http-poll`); channel bindings (`ecs`, `tls13`, `plain`); listen or dial only; reachability aids (reflection, punch, relay); platform limits (a browser cannot listen) |
| 5 | **Admission bounds** | the value of each core §4.10 bound, (a) to (h), and the frame limit |
| 6 | **Storage envelope** | the §3 axes: composition and backends; what is held in memory (index, headers, bodies) and its bound; **the failure an answered write survives**, and the medium setting behind it; hard bounds (bytes, count, body size) and the answer at each; soft bounds and the response; restart cost; how derived indexes are kept; collection |
| 7 | **Execution** | concurrency model (threads, an event loop, single-threaded); whether a store read can wait; what blocks what |
| 8 | **Measurements** | idle footprint; resident bytes per index entry; boot time at 10³, 10⁴, 10⁵, 10⁶ entities; write and read rates **at the stated durability**; the largest body served without one whole-body buffer; behaviour when the medium is full. Each with the method and the machine |
| 9 | **Known limits and non-goals** | what it does not do; open defects that bear on any row above |

**Durability is the row most likely to be answered wrong**, so it carries a test of its own. Killing the process does
not test a flush, because the operating system keeps the page cache. A host that has only killed its process knows
it survives *process exit*, and says that (the store proposal, §8).

This exploration found no such statement, and no measurement of the kind row 8 asks for, in `specs/`, `guides/`,
`docs/research/` or the register.

## §8 What this earns, and where it would land

- **The store proposal, DRAFT 3 Amendment 1 (written):** the loading rule's four further homes (§1); memory-only as a
  composition; what a deployment states about its store (`GUIDE-PERSISTENCE` §3c, the storage rows of §7); a copy that
  can be incomplete answers *have* or *don't know*, never *absent*; a read followed by a write binds on what was read.
- **The peer sheet (§7):** asked of every implementation as information. Where its template finally lives (a guide,
  or `GUIDE-CONFORMANCE`) is decided once a few sheets have come back.
- **`SYSTEM-COMPOSITION`'s title:** it is a specification and says so in its body. Retitling it is hygiene, for its
  next revision.
- **The core, by proposal in its own repository:** cursor paging and an optional count for listings (§2).
- **A guide home for §5 and §5a:** `GUIDE-PEER-COMPOSITIONS` gains a section on scale, or a guide of its own. Decided
  once §5a's open questions have an answer.
- **The register:** a row in the device and operational-state family (DV), beside DV-1.

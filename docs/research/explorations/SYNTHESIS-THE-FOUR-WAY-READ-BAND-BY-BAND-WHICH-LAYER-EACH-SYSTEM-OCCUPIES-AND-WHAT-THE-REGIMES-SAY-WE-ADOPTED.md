# SYNTHESIS — the four-way read, band by band: which layer each system actually occupies, what we adopted at each one, and what the constraint regimes say about why

**Status:** SYNTHESIS (2026-10-17). **Informative.** It consolidates the arc; it rules on nothing.

**What this is for.** The arc has produced five reads — architecture, an application, the library
form, the four-way comparison, and the reactive family — and the thing it has *not* produced is the
one the work keeps asking for: **a layer-by-layer translation.** *Given our stack — algorithms,
core protocol, channel bindings, the coordination layer, the extension roster, the SDK layers, the
L5 conventions — what does each of these systems have at each layer, what did we adopt there, and
what governed the choice?*

⭐⭐ **The organizing discovery is that the question has no system-level answer, because the three
systems do not occupy the same band of the stack.** iroh is a **transport-and-reachability** product.
Nostr is a **data model plus a dissemination convention** with no transport opinion worth the name.
ATProto is a **full stack, fused, from DNS to the app.** ⇒ *"how do we compare to them"* is four
different questions, one per band, and **asking it as one question is why every single-sentence
answer in this arc failed.** That is the same finding the verb problem produced, arrived at from the
layering instead of from the pitch.

**Instruments used, both landed and both ours:** `SYSTEM-ARCHITECTURE` §2's six-layer map (with
`L_native` and `L0` beneath it), §4's transferability classes, §5's interop ladder, §6's
(a)/(b)/(c) split inside the core, §13.1's five tiers, and §13.5a's two further axes — **constraint
regime** (I substrate · II design space · III accumulated technology) and **design divergence**
(bands A–D). The regime treatment is `EXPLORATION-THE-THREE-CONSTRAINT-REGIMES`, read before this
was written.

⚠ **On the external facts.** The iroh, Nostr and ATProto details below come from this arc's own
reads and from the corpus's existing coverage of those systems — which our coverage measurement
ranks among the best-covered in the corpus — **and were not re-verified at source for this document.**
Where a claim is load-bearing it is marked. **Our own side is cited from landed text, opened.**

---

## §0 What we learn — the consolidated answer

1. ⭐⭐ **Band it or the comparison is meaningless.** iroh sits under our §4 and in the Tier-2b network
   family; Nostr sits at our data model and L5; ATProto spans everything and fuses it. **Three of the
   four pairwise comparisons people reach for are comparing different layers** (§1).
2. ⭐⭐ **The deepest difference in the whole arc is one question: *whose signature authorizes an
   action?*** iroh: **the connection's**. ATProto: **the host's session**, over TLS. Nostr: **the
   author's — for publishing only**. Ours: **the author's, on every request, delegable and
   attenuable**. ⛔ **And we have it as a normative rule, not a preference:** `ENTITY-CORE-PROTOCOL`
   §1.12 — *"No row rests on a channel's own authentication of identity, nor on a property of the
   network."* **That rule forbids iroh's design, and the `plain` channel binding is its proof** (§2.2).
3. ⭐⭐ **The field sorts by how much Regime III it absorbs into its STRUCTURE, and we are the only one
   at zero.** ATProto absorbs the most (HTTP, DNS, web PKI *are* its structure), Nostr next (relays
   are servers, because servers work), iroh fuses it into a transport. **Our regimes study claims
   "nothing in the system has Regime III structure" — read comparatively, that claim is true of us and
   false of all three others**, and the price is exactly the four-piece sequencing risk the four-way
   read already named (§3).
4. ⭐⭐ **We are the only one of the four with an L2 — a coordination layer.** iroh has none, Nostr has
   none, ATProto's firehose-and-appview coordination **sits deliberately outside its trust model.**
   ⇒ **the reactive findings of the fifth read are the price of being the only system standing there.
   Nobody else has these bugs because nobody else has this layer** (§2.5).
5. ⭐ **Three independent convergences worth knowing**, because they are evidence rather than taste:
   content-addressed CBOR with Merkle structure (ATProto reached it separately), hash agility as an
   exposed parameter (their multiformats, our `(format_code, digest)`), and **app conventions as
   numbered community documents** (their NIPs, our `APP-CONVENTION-*`). **Band A convergence is the
   kind that means somebody is right** (§2.1, §2.6).
6. ⛔ **Three places another system is genuinely ahead, by design and not by maturity**: Lexicon's
   schema **governance**; Nostr's **publish-to-many dissemination**; iroh's reachability **shipping as
   one piece.** None is an implementation gap (§4).

---

## §1 The bands, and who is actually in them

| our layer | what lives there | iroh | Nostr | ATProto |
|---|---|---|---|---|
| **`L_native`** | evaluator, primitive I/O | n/a | n/a | n/a |
| **`L0` algorithms** | ECF CBOR, SHA-256 (+BLAKE3 allocated), Ed25519, Base58, chunking, Merkle trie | ⭐ **BLAKE3, QUIC/TLS, Ed25519** | SHA-256, secp256k1 Schnorr, JSON | ⭐ **CBOR, SHA-256, CIDs/multiformats, secp256k1/P-256** |
| **`L1` core — the channel (§4.0)** | a **binding contract** C-0…C-5; three bindings (`ecs` floor, `tls13`, `plain`) | ⭐⭐ **the whole product: QUIC+TLS, and identity IS the key** | a WebSocket to a relay; nothing rests on it | HTTPS/TLS, and the session rests on it |
| **`L1` core — the request** | signed request, `included` map, capability chain, bounds/TTL | none — bytes on a stream | a signed **event**; no request concept | HTTP + XRPC, authorized by session/JWT |
| **`L1`/`L2.5` data model** | `entity {type,data}` · `tree = path → hash` · content store · **universal address space, local-view authority** | ⛔ **none — blobs by hash** | immutable signed events; *replaceable* by author-controlled clock | **a repo of signed commits**, MST, mutable, owner-scoped |
| **`L2` coordination** | ⭐⭐ `SYSTEM-COMPOSITION` — consumer order, cascade depth, convergence classes | ⛔ none | ⛔ none | the firehose + AppViews — **outside the trust model** |
| **`L2.5` extensions** | 20+, each owning one `system/*` segment, deployment-selectable | — | NIPs serve this role informally | fixed set of services (PDS · Relay · AppView · Labeler) |
| **Tier 2b reachability** | NETWORK profiles · RELAY modes · SIGNALING · ROUTE · DISCOVERY/REGISTRY | ⭐ **fused into the transport, plus a relay fleet** | ⛔ **declined: relays are servers** | ⛔ **declined: it is the web** |
| **`L3` SDK facade** | `SDK-OPERATIONS` per language | ⭐ the SDK *is* the product | client libraries per language | `@atproto/api`, generated |
| **`L4` SDK patterns** | ⭐ patterns that **MUST produce identical entities across implementations** | n/a | n/a | ⭐ **Lexicon codegen — the nearest thing to it in the field** |
| **`L5` conventions** | `APP-CONVENTION-*` | none | ⭐ **NIPs** | ⭐ **Lexicons, in a governed namespace** |

⭐ **Read the column, not the row.** iroh is dense at `L0`/`L1`-channel and empty from the data model
up. Nostr is empty below its event and dense at `L5`. ATProto is present at every band and **fused
across them**, which is simultaneously why it has the best deployment story in the field and why its
coordination layer had to be placed outside its own trust model.

---

## §2 Band by band — what we adopted, and what governed it

### 2.1 `L0` — the algorithm floor. Regime **I** structure, Regime **II** parameters

**What we adopted:** canonical CBOR (ECF), SHA-256 with a format-code registry, Ed25519, Base58,
content-defined chunking, a Merkle trie. **Why:** these are `SYSTEM-ARCHITECTURE` §4's **Class S** —
the interop floor, *"not confusion avoidance; interoperability ground"* — and §6's category **(b)**,
concrete instantiation of a necessary structure.

⭐ **The convergence is the finding:** ATProto independently chose **content-addressed CBOR records
in a Merkle search tree**, which is our `L0` + `tree = path → hash` with different spelling. **Two
designs reaching the same floor from different motivations is Band A evidence** — it means the floor
is not a preference.

⭐ **And the parameter/structure split is visible in the field too.** Their multiformats and our
`(format_code, digest)` are the same move: *the hash must be collision-resistant (I); which hash is
arbitrary (II), so expose it as a knob.* ⛔ **iroh is the counter-example — BLAKE3 is fused in**, which
is why our own fast-hash path is *one validation phase* away while theirs is not a question they can
ask. **Their fusion is faster today and is the thing that cannot move.**

### 2.2 ⭐⭐ `L1` — the channel, and the one rule that separates us from two of the three

`ENTITY-CORE-PROTOCOL` §4.0 defines a **channel binding contract** and then says the load-bearing
sentence: *"No guarantee of this protocol rests on the binding: requests and responses verify by their
own signatures, declarations by the session proofs, and replay is bounded by what the author signed."*
Every binding provides **C-0** (a fresh binding value) and **C-5** (whole, ordered transport messages);
a *secure* binding adds **C-1…C-4**. Three bindings are registered: **`ecs`** — the floor every peer
implements, Noise-based hybrid post-quantum (X25519 + ML-KEM-768, ChaCha20-Poly1305) — **`tls13`**, and
**`plain`**.

⛔⭐⭐ **And §1.12 turns it into a rule with teeth:** a specification that relies on a security property
**cites its row**, a property with no row **is not provided**, and *"no row rests on a channel's own
authentication of identity, nor on a property of the network. No specification may make a row
conditional on a TLS connection beneath the binding, a VPN or a trusted network."*

**That is the sharpest structural statement in the whole arc. Lined up:**

| | what authorizes an action | can an intermediary carry it? | can the channel be swapped? |
|---|---|---|---|
| **iroh** | ⛔ **the connection** — identity is the QUIC/TLS key | **no** — authority is a property of the socket | **no** — it *is* the system |
| **ATProto** | ⛔ **the host session** (JWT over TLS) | no, for writes | no |
| **Nostr** | ⭐ **the author's signature** — but only for *publishing* | ⭐ **yes** — this is why relays can be dumb | ⭐ yes, and nobody cares which |
| **ours** | ⭐⭐ **the author's signature, per request, delegable and attenuable** | ⭐⭐ **yes — relay, inbox, CDN, by hand** | ⭐⭐ **yes, by name in the address, nothing negotiated** |

⭐ **`plain` is the proof of the claim rather than a convenience.** A binding with **no confidentiality
and no integrity of its own** is *sound* here — it costs confidentiality and in-window replay
protection *"and nothing else"* — and that sentence is unwritable in iroh or ATProto. **It is also the
exact mechanism of the per-request cost** the four-way read priced at `2 + 2·depth` asymmetric
operations: we pay that because we refuse to let the pipe be the authority, and what we buy is every
property in the last two columns.

⭐ **Nostr is the interesting middle and the arc had not placed it:** it agrees with us that the
signature travels with the data, which is why its relays are dumb and replaceable — **and it has no
request, no delegation and no addressing of someone else's namespace**, so it gets the carriability
without the authority model. *Same instinct, one layer, no chain.*

### 2.3 Transport and reachability — Regime **III**, four different placements

**Everyone pays the same NAT tax. The entire difference is where it is put.**

| | placement | regime read |
|---|---|---|
| **iroh** | **fused into the transport** — hole punching, relays and `id → route` ship as one piece | III absorbed into **structure**. Works on day one; cannot take QUIC's finished half and leave the drafts |
| **Nostr** | ⭐ **surrendered: don't dial.** Relays are servers; clients only make outbound connections | III absorbed into the **architecture** — and it turned into the product advantage (zero setup, works everywhere, including the browser) |
| **ATProto** | ⭐ **absorbed wholesale: it is the web.** DNS, HTTPS, CDNs, web PKI | III as structure, maximally — best deployment story in the field, weakest p2p properties |
| **ours** | ⭐⭐ **quarantined as DATA at the edge** — transport profiles are entities, not dispatcher branches; routing sits behind a resolver seam; SIGNALING is one extension the rest can ignore; the reachability classes are *rows in a table* | III as **data**, never structure — the regimes study's standing rule, holding |

⭐⭐ **This is the band where the regime lens pays, and the payment is a reframe of a sore point.**
Our network family looks more complicated than theirs **because it is the only one that refused to let
the accumulated world become structure**, and the cost of that refusal is precisely the counterweight
the four-way read stated: *four independently-sequenced pieces are four things that can be late, and
theirs ships as one because it is fused.* **The quarantine IS the cost. They are the same fact.**

⚠ **And the honest ledger entry: Nostr's surrender is not a mistake.** Declining to dial removed an
entire problem class and bought browser reach and zero setup — the properties our `http-poll` profile
and WebRTC path exist to recover. *A Regime III surrender can be a correct design decision, and the
regimes study does not currently say so.*

### 2.4 The data model — Regime **I** structure, and the one column that is ours

Ours: `entity {type, data}`, `tree = path → hash` (**not** path → entity), a deduplicating content
store, absolute paths at every layer, and a **universal address space with local-view authority**.

⭐⭐ **The distinction the arc keeps returning to, and the fifth read made mechanical:**
**content is immutable and needs no freshness; a tree binding is mutable and is only meaningful
as-of.** Nobody else separates them. Nostr has immutable events with *replaceable* ones layered on an
author-controlled clock; ATProto has a mutable repo of signed commits where authority is the hosting
account; iroh has immutable blobs and no mutable layer at all.

⇒ **Our local-view model is the direct consequence of having both halves:** *their coordinate, our
copy, and the copy is what we compute on.* **The full treatment, with the eight edge cases it
produces, is `EXPLORATION-THE-LOCAL-CASCADE-AND-THE-DISTRIBUTED-ONE`** — including the result that
matters most for this band: **the universal address space NAMES, it does not FETCH**, so every
reactive graph is local and every distributed one is a chain of local graphs joined by delivery.

### 2.5 ⭐⭐ `L2` — the layer nobody else has

`SYSTEM-COMPOSITION` specifies a total consumer order (0–8 with `run_after` constraints), a shared
cascade-depth counter with three thresholds, four convergence classes, and well-behaved-consumer
patterns. **iroh has nothing here. Nostr has nothing here.** ATProto's coordination — the firehose and
the AppViews — is real and substantial and **deliberately outside its trust model**, which the
four-way read already identified as the reason ATProto can say nothing about someone else's data
inside the model.

⭐⭐ **Two consequences, and the second is the one to carry forward:**

- **It explains why the comparison kept feeling lopsided.** We were setting a system that has an L2
  against three that do not. **The family that *does* have one is the reactive family** — which is
  precisely why the fifth read had to happen before this synthesis could be written.
- ⛔ **It explains the shape of our open findings.** Propagation order, glitch durability, per-subgraph
  atomicity, dependency cardinality, the absent distributed settle point — **every one is an L2
  question, and a system without an L2 cannot have the bug.** *Being alone in a band means the
  literature for it is in a different field, and that field is coordination languages and incremental
  computation, not p2p.*

### 2.6 `L3`/`L4`/`L5` — the SDK bands and the conventions

**`L3`** is per-language ergonomics and variation is expected. ⭐ **`L4` is the band with the unusual
requirement: patterns there MUST produce identical entities across implementations** — a cross-impl
*byte* contract on a *pattern*. iroh and Nostr have no analogue and need none. ⭐ **ATProto's Lexicon
codegen is the nearest thing in the field**, and it gets there by generating from a governed schema.

**`L5`:** our `APP-CONVENTION-*` and Nostr's **NIPs** are the same artifact — a numbered community
document fixing a content shape over a shared substrate. ⭐ **Independent convergence on the social
form, not just the technical one.** ATProto's Lexicons are the governed variant, and this is where the
four-way read's schema finding belongs: **Lexicon and our type system are the field's two serious
answers and they differ on where the schema lives** — theirs resolved through an authority namespace,
ours content-addressed and travelling with the data. ⛔ **Self-describing is not a substitute for
governed**, and this band is where that costs us.

---

## §3 The regime read of the comparison — what we adopted and why

**The regimes study classifies our own surfaces. Run across the field, it does something it has not
done before: it says which of our decisions were FORCED and which were CHOSEN, with three
counterexamples each.**

| decision | regime | what the others did | our rationale, stated |
|---|---|---|---|
| content-addressed identity | **I** | ATProto: yes (CIDs) · iroh: yes (blobs) · Nostr: no, and does not need it | Band A. *Simplifying it means being wrong* |
| canonical encoding determinism | **I** | ATProto: yes (DAG-CBOR) · others: n/a | the same hash from the same value, or nothing above it works |
| `tree = path → hash`, dedup | **I** | ATProto's MST is the nearest | Merkle/CAS results, not preferences |
| hash agility as an exposed knob | **I structure, II parameter** | multiformats: same move · iroh: fused | the knob must not re-fuse to the structure |
| ⭐ **authority in the request, never the channel** | **II — ours, and the biggest one** | all three put it somewhere else (§2.2) | buys carriability, offline verification, third-party audit; **costs `2 + 2·depth` per round trip** |
| ⭐ **mutable binding separated from immutable content** | **II** | nobody separates them | buys the local view and cacheable transfer; **creates every freshness problem we have** |
| channel as a named, swappable binding | **II structure quarantining III** | iroh: fused · ATProto: TLS assumed | `plain` is sound ⇒ the separation is real |
| an L2 coordination layer | **II** | nobody has one | the price is §2.5's findings; the payoff is one reactive mechanism for local writes, deliveries, syncs and cascades alike |
| NAT, ICE, the browser sandbox | **III** | four placements (§2.3) | *arguing that an ICE flow is too complicated is arguing with 2011* |
| transport profiles as entities | **II quarantining III** | iroh: fused · Nostr: surrendered · ATProto: absorbed | **the main landing site**, and it is holding |
| L5 convention formats | **II format, III substrate** | NIPs: same · Lexicon: governed | ours to choose; markdown and browsers are not |

**Two review questions the regimes study asks, answered against the field for the first time:**

1. **"Has a Regime III fact become Regime II structure anywhere?"** ⇒ **In our tree: no, and that is
   the quarantine working. In all three of theirs: yes, and in each case it is their central design
   decision.** ⭐ *That is the clearest one-sentence statement of what our layering buys and what it
   costs.*
2. **"Is a Regime II decision being defended as if it were Regime I?"** ⇒ ⭐ **Yes — in the field, and
   it is worth naming because it is the error this comparison most invites.** *"Identity is the key"*
   (iroh) and *"you may only publish your own data"* (Nostr) are **Regime II fusions presented as
   necessities.** Our `id → route` finding is exactly this: for iroh it genuinely cannot be a
   pluggable backend because identity *is* the key; for us it is one backend in a meta-resolver.
   **Reading their constraint as a law is how a borrowed design becomes a borrowed limitation.**

---

## §4 The ledger — what is ours, what is theirs, and what is still owed

**Ours, and not matched in the field:** per-request delegable authority · the local-view answer to
*what may you say about data that is not yours* · the mutable/immutable separation · an L2 · a
published interop ladder (`SYSTEM-ARCHITECTURE` §5) that distinguishes *mathematical coherence* from
*data interchange* from *running-program transfer* — ⭐ **nobody else publishes a ladder, and the
four-way read's own warning is the reason it matters: do not overclaim from structure alone.**

**Theirs, ahead by design:** Lexicon's schema **governance** (Band B/C — a thing we have not
designed, not an implementation gap) · Nostr's **publish-to-many dissemination** with no account and
no infrastructure, which our own coverage audit independently flagged as one of our weakest axes ·
iroh's reachability **as one shipped piece**, which is the fusion we deliberately traded away.

**Still owed, ordered, and nothing here is new to this document:**

1. ⭐⭐ **Measure the §1 cost model.** Still first. The unit is cost-per-request decomposed, and the
   fifth read added a second subject: **the derivation layer's wasted re-evaluations and duplicate
   writes.** A measurement that ignores L2 measures the cheap half.
2. ⛔⭐ **The L2 items** — levelized propagation, the nine `sync` passages, the depth-8 reading,
   per-subgraph atomicity. **All in the cascade document, all proposal-shaped, none ruled.**
3. ⭐ **The dissemination axis** (§4's second row), where two independent methods now point at the
   same hole.
4. **Schema governance** (§2.6).
5. ⭐ **`id → route` as a registry backend**, which §3's second review question just reframed: *it is a
   backend for us precisely because it could never be one for them.*

---

## §5 What this document does not claim

- **Not a scorecard.** Three of the four systems are not trying to do what this one does, and §1 is
  the reason a scored comparison would be meaningless.
- **Not a re-verification of the external systems.** Their details are from this arc's reads and the
  corpus's coverage, flagged as such at the top. ⚠ **A claim here about iroh, Nostr or ATProto is
  weaker evidence than a claim about our own text, and the two are deliberately marked differently.**
- **Not a ruling on anything in §2.5 or §4.2.** Those are the cascade document's, and they are
  proposal material.
- **Not a new lens.** The regime and band axes are landed in `SYSTEM-ARCHITECTURE` §13.5a; this
  applies them outward for the first time. ⚠ **The regimes study is explicitly not a ratified
  discipline and must not be cited as one.**

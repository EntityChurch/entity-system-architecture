# EXPLORATION — what could be removed, what a bridge cannot carry, and the order that gets to something a community can build on

**Status:** EXPLORATION (2026-10-17). Written to be attacked. **Nothing here is ruled.**

**Three questions, asked together because the answers depend on each other.** *Is there anything to
remove? Are there missing choices or alternative functional designs — another design, or a missing
setup, that we have not considered? And given how these other systems are actually USED, what order
gets us to something a community could start building on?*

⭐ **The hub thesis the first question keeps circling back to is already the corpus's own and is
worked out in detail** — `EXPLORATION-THE-BRIDGE-WHAT-IT-TAKES-TO-INTEROPERATE-WITH-ATPROTO-WILLOW-SSB-AND-MATRIX`
§0 states it, prices it, and lists what the hub must be good at. This document does not re-derive it.
**It adds the two things that study does not do: the compute half of the same argument, and the limit —
what a bridge cannot carry** (§3).

**Instruments, all landed:** `SYSTEM-ARCHITECTURE` §13.1's five tiers (*how necessary*), **§13.1b's
`Depends`-derived dependency DAG** (*what rests on what* — the actual removal instrument), §13.5a's
regime and divergence axes, and §2's layer map.

---

## §0 The result

1. ⭐⭐ **"Is there anything to remove" is the wrong shape, and discovering that is the finding.**
   Optionality is already structural — a peer *selects* its extensions, so deleting a document and a
   deployment not installing it are different acts. **The question with teeth is: *what is in the
   floor that should be optional, and what is optional that is actually in the floor?*** And there the
   audit bites: **the de facto floor is larger than the declared one** (§1).
2. ⛔ **There are four concrete removals, all prose, all cheap, and all found by this arc rather than
   by this question** — the contradictory half of a threshold, a subsection asserting a structural
   identity to something unspecified, five fossil references, three misdirected citations. ⭐ **A
   subtractive audit that returns prose is not a failed audit; prose is where this corpus accumulates**
   (§1.3).
3. ⭐⭐ **At the calculus altitude there is no alternative design being missed: there are eight, seven
   are occupied, we are the eighth.** Every real degree of freedom is *inside* a cell — which is the
   three-regimes result restated. **So the answer to *is there another design* is no; the answer to
   *are there missing choices* is six, all mechanism-level** (§2).
4. ⭐⭐⭐ **The missing "setup/context" is real and it is not a mechanism — it is a named DEPLOYMENT
   PROFILE.** Nostr's answer to *what do I run* is "a relay and a client". ATProto's is "a PDS".
   iroh's is "one binary". **Ours is twenty extensions and a selection problem**, and that is the gap
   between having the pieces and being buildable-on (§2.3).
5. ⭐⭐ **The hub thesis is right and the superset framing overstates it in exactly one place: you can
   bridge a MECHANISM; you cannot bridge a TRUST MODEL.** Four named limits, **three of which are
   deliberate refusals** — which makes *superset of data and mechanism, not of trust models* a
   defensible claim where *superset* is not (§3).
6. ⭐ **The ordering, with its rationale: profile → reachability → dissemination → the coordination-layer
   correctness debt → schema governance → verifiable remote evaluation.** *Items 1–2 are adoption
   blockers, 3 is a capability gap, 4 gets more expensive with every peer added, 5 is undesigned, and 6
   is the thing nobody else can do — and doing 6 before 1 is the classic mistake* (§4).

---

## §1 The removal audit

### 1.1 The instrument, and what it says

`SYSTEM-ARCHITECTURE` §13.1b derives the dependency DAG from each extension's `Depends:` header. Read
for *removability*, it sorts into three classes:

| class | members | what removal means |
|---|---|---|
| **Load-bearing — removal is a redesign** | V7 core · `ENTITY-NATIVE-TYPE-SYSTEM` · `EXTENSION-TREE` · `EXTENSION-CONTENT` · `EXTENSION-INBOX` · `EXTENSION-SUBSCRIPTION` · `EXTENSION-CONTINUATION` · `EXTENSION-ATTESTATION` · `SYSTEM-COMPOSITION` | each has dependents in the DAG. **INBOX carries SUBSCRIPTION and NETWORK; TREE carries REVISION and TRANSACTION; SUBSCRIPTION carries QUERY and NETWORK; ATTESTATION carries the whole identity stack** |
| **Leaves — nothing `Depends` on them** | `EXTENSION-COMPUTE` · `-HISTORY` · `-CLOCK` · `-QUERY` · `-REVISION` · `-TRANSACTION` · `-SUBSTITUTE` · the Tier-2a identity stack above ATTESTATION · the whole Tier-2b network family · every L5 convention | ⭐ **a deployment simply does not install them, and the specification stays** |
| **Contested** | `EXTENSION-REVISION` (depends on TREE *and* SYSTEM-COMPOSITION, and `TRANSACTION` treats it as optional) | the DAG's own sketch marks the cross-dependency |

⭐ **And the landed text already says the strong version out loud.** `EXTENSION-COMPUTE` §1: *"A peer
MAY implement inbox delivery and subscriptions without compute… the foundation stands on its own."*
`SYSTEM-COMPOSITION` §2.4: *"A peer implementing only the core protocol has zero synchronous
consumers."* ⇒ **a peer can be a complete, useful, conformant system with no compute, no clock, no
history, no query and no identity stack — and that is a strength the corpus states once and never
pitches.**

### 1.2 ⭐⭐ The question with teeth: the de facto floor is bigger than the declared floor

**Declared:** Tier 0 is the core's own handlers; Tier 1 is *"irreducible add-ons — a peer
fundamentally needs these"*, twelve members.

**De facto, traced through `Depends`:**

- **`EXTENSION-NETWORK` depends on INBOX + CONTINUATION + SUBSCRIPTION.** ⇒ *a peer that talks to
  other peers over a maintained connection pulls three Tier-1 extensions whether or not its
  application wants pub/sub.*
- **`ecs` is the channel binding every peer implements** (`ENTITY-CORE-PROTOCOL` §4.0a), *"and every
  peer that publishes an address publishes at least one naming it."* ⇒ post-quantum hybrid key
  exchange is in the floor. **Deliberately, and it should be said as a floor rather than discovered
  from a binding document.**
- **`EXTENSION-SUBSTITUTE` is Tier 1 and sits on CONTENT's local-miss path** — optional in principle,
  on the hot path in practice for anyone who fetches content they do not hold.

⇒ ⭐ **There are at least three honest floors and the corpus names none of them:** *a solo peer* (core
+ types + TREE + CONTENT), *a networked peer* (+ `ecs` + INBOX + CONTINUATION + SUBSCRIPTION +
NETWORK), *a participating peer* (+ identity/attestation + registry/discovery). **Naming them is §2.3's
item and it is the cheapest adoption work available.**

### 1.3 ⛔ The four concrete removals — all prose, and all found by the arc

**None of these came from asking "what can be removed". They came from reading the text for other
reasons, which is itself worth noting.**

1. **`EXTENSION-SUBSCRIPTION` §8.5, *"Sync Integration"*** — asserts that *"subscription dissemination
   and sync dissemination are structurally identical"* and recommends a shared topology for *"sync
   propagation"*. ⇒ **a structural-identity claim about a thing no document specifies. Delete the
   subsection or rewrite it as a sentence about the reconcile composition.**
2. **The contradictory half of `SYSTEM-COMPOSITION` §3.2's depth-8 rationale** — the threshold table
   says *same-peer*, the prose says remote peers will catch up later. **One of the two sentences is
   wrong and removal is the fix for whichever it is.**
3. **Five fossil references to a *"sync extension" / "sync engine" / "sync handler"*** — including a
   `MUST NOT` addressed to it, which is **unassignable**, and a deployment precondition offered as a
   default. **Reassign to the composition; delete the actor.**
4. **Three citations naming `EXTENSION-NETWORK` as the home of *"sync conventions"*, in a document
   containing the word zero times.** **Repoint or delete.**

⭐ **And one structural candidate, offered as a question rather than a finding:** if depth-8
suppression resolves to *same-peer only*, **the threshold protects against a storm the cross-peer path
does not bound anyway** — in which case the mechanism, not just its prose, is a removal candidate,
and the honest replacement is the TTL that already bounds the cross-peer case.

---

## §2 Missing choices — three altitudes, three different answers

### 2.1 The calculus altitude: nothing is missing

The paper corpus's eight-cell map (λ + subsets of {identity, locality, authority}) is the instrument,
and the compute-model exploration places the field into it. **Seven cells are occupied by real
systems; we are the eighth and the only full combination.** ⇒ **there is no undiscovered architecture
at this altitude** — and the claim is stated falsifiably: *each extension is independently necessary;
remove one and lose named properties.*

### 2.2 The mechanism altitude: six, and every one is already named somewhere

| missing choice | where it is established | status |
|---|---|---|
| ⭐ **demand-driven (lazy) execution** | the fourth execution model; already used by the clock draft's timer wheel | **in use, unnamed** |
| ⭐⭐ **verifiable remote evaluation** | every prerequisite exists, no operation does | **sketch, five open questions** |
| **a governed naming/schema tier** | the ATProto gap — *self-describing is not a substitute for governed* | **undesigned** |
| ⭐ **a dissemination primitive** (*publish to many, readers find it*) | the Nostr gap, independently flagged by our own coverage audit | **undesigned, two methods agreeing** |
| **ephemeral / fate-shared state** | the Synit review's named innovation — bindings retract when a handler dies, content persists | **unstudied here** |
| **a scheduler** (processes, preemption, fairness) | the BEAM gap | **unopened; a preemption proposal is the nearest thing** |

⚠ **Note what is NOT on that list: anything in the data model, the channel, the authority model or the
address space.** Four passes over the comparison have produced zero missing choices at those layers.
**That is the strongest positive evidence this arc has produced about the design being right** — and
it is evidence from *absence of findings*, which is weak evidence that gets stronger each time a pass
fails to find something.

### 2.3 ⭐⭐⭐ The packaging altitude: the missing artifact is a named profile

**This is the *"missing setup or context"* the question keeps reaching for, and it is not a mechanism.**

| system | *what do I run?* | *what can I do in an hour?* |
|---|---|---|
| **iroh** | one binary / one crate | move a file between two machines |
| **Nostr** | a relay and a client | post a note and read someone else's |
| **ATProto** | a PDS | own an account that a client can log into |
| **this system** | ⛔ **twenty extensions, five tiers, four regimes and a selection problem** | ⛔ **every piece exists and nothing is packaged** |

⇒ **The deliverable is three named profiles with an exact extension set, a config, and one verb each**
(§1.2 traced the sets; they are not speculative). ⭐ **And the library read already did the hard half of
this** — six concepts, a quickstart, and an honest *use something else if* paragraph. **What it did not
do is name the floor it assumes.**

⚠ **The reason this is first and not last: a profile is how a community starts.** Every one of the
three comparison systems is adoptable because there is exactly one thing to install and one thing to
do, and **a selection problem is a wall in front of both.**

---

## §3 The hub thesis — right, and overstated in exactly one place

### 3.1 What the corpus already establishes, and this document does not repeat

The bridge study's §0 is the thesis: **point-to-point integration between N systems costs N²
translators; translating into one internal representation costs N bridges**, each author learning one
foreign model instead of two.

> **The entity system is the hub. A bridge is a spoke. The value of the hub is not that it is better
> than any spoke — it is that anything reaching the hub can reach everything else.**

It also establishes the four requirements the hub must meet **and finds all four already true** (hold
anything byte-exact forever · name things stably · say who asserted what · let a component speak a
foreign language at the edge), plus the cross-cutting results: **the fidelity contract is what makes
the hub possible** · **a bridge may demote an ordering guarantee, never promote one** · **deletion is
where the systems genuinely differ** · **the keys are the interop surface, not the identifiers.**

### 3.2 ⭐⭐ The half it does not do: the same argument at the compute layer

**The hub argument is about DATA. The paper corpus's compute-model agnosticism claim is the identical
structural move about COMPUTATION** — *any compute model embedded here inherits reactivity,
self-description, versioning, persistence and addressability.* **Nobody has put the two sentences
together, and together they are the strongest form of the thesis:**

> **The hub holds foreign DATA without learning N² translations, and confers its properties on an
> embedded foreign COMPUTE MODEL without that model being rewritten.** *One structural move, two
> layers.*

⭐ And it predicts the right packaging for the compute families: **an actor runtime, a reactor graph or
an incremental engine is not a competitor to embed against — it is a model to embed, and embedding is
what gives it durable, addressable, verifiable state.**

### 3.3 ⛔⭐⭐ The limit: a mechanism bridges; a trust model does not

**Four things cannot cross a bridge, and naming them is what makes the thesis defensible.**

| what cannot be carried | why | deliberate? |
|---|---|---|
| **authority-from-connection** (iroh's model) | `ENTITY-CORE-PROTOCOL` §1.12 forbids resting any property on the channel. ⇒ **iroh is representable as a TRANSPORT and never as an AUTHORITY** | ⭐ **yes — by rule, and the rule is why `plain` is sound** |
| **governed naming** (Lexicon) | governance requires an authority namespace. We can **mirror** a Lexicon; we cannot **govern** one, because the governing act is the thing we declined | ⭐ yes, and it is the one place a comparable system is ahead by design |
| **ephemeral / fate-shared state** (Syndicate) | our bindings persist by design — *content should not disappear because a process died* | ⭐ yes, and the Synit review argues it is wrong for **operational** state |
| **preemptive fairness** (BEAM) | no scheduler exists | ⛔ **no — this one is just absent** |

⇒ ⭐⭐ **the honest claim is *a superset of DATA and MECHANISM, and not a superset of TRUST MODELS* —
because the trust models that cannot be represented are precisely the ones that were refused in order
to obtain the properties the system has.** *A bridge is lossy in a known direction, and naming the
direction per system is the deliverable.*

⛔ **CORRECTED 2026-11-21 — this paragraph was wrong when written, and the error is the one it accuses
the bridge study of.** It read: *"the bridge study's own open item is still open … what IS a bridge,
structurally, in our own terms — a handler, an extension, a peer holding two identities? Nothing in the
corpus says, and its §0 assumed 'a handler' without checking."*

**`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` answers it in its first line and had already landed a month
before this document was written:** *"A bridge is an extension, and everything that guide requires of an
extension it requires of a bridge."* Its §1 gives the three layers, §2 rules **one extension per bridge
and no umbrella**, §3 makes **direction a mode rather than a second extension**, and adds the
consequence this paragraph most needed — **half a bridge is a conformant deployment, not a partial
install.** §4 is the seven questions every bridge specification answers, which *is* the per-touchpoint
template this paragraph said was missing.

⇒ **An absence claim about our own text, published with the answer already landed** — `L4` in its inward
direction, and the correction is kept here rather than deleted because the claim shipped. **What
remains genuinely open is narrower and is in the guide itself:** §6.1, the namespace prefix, which **the
first bridge authored decides** (`OR-30e`). The scope map
`MAP-THE-MAXIMAL-SCOPE-TWO-LADDERS-NOT-ONE-AND-THE-SEAMS-THAT-DECIDE-WHAT-MOVES-INWARD` carries this
correction and the seam inventory built on §4.

---

## §4 What these systems are used for, and the order that follows

### 4.1 Practical use, honestly

⚠ **From this arc's reads and existing coverage, not re-verified at source this session.**

| system | what people actually do with it | what makes that possible |
|---|---|---|
| **iroh** | move bytes between two machines that cannot see each other | zero-setup dial by key + a relay fleet |
| **Nostr** | publish short content and read others', with no account and no server of your own | publish-to-many dissemination + dumb relays |
| **ATProto** | run a social account you can migrate | a host + a portable identity + a governed schema |

⭐ **All three practical uses are ONE VERB over a shared substrate, and each is reachable in an hour.**
The four-way read already showed our substrate can express all three — *send a file, send a message,
publish a note* — and the library read already wrote the quickstart. **The gap is not capability. It is
that no profile names what to install (§2.3).**

### 4.2 The order, with the argument for it

1. ⭐⭐⭐ **Three named profiles and one verb each** (§2.3). *Adoption blocker. The sets are already
   traced; this is naming and packaging, not design.*
2. ⭐⭐ **Cold-start reachability — `id → route` as a resolver backend.** *Adoption blocker, and the
   four-way read established it is one backend in a meta-resolver rather than a redesign, precisely
   because our identity is not our address.*
3. ⭐ **A dissemination primitive.** *Capability gap. Two independent methods point at it, and it is
   the one property of Nostr's we have no answer to.*
4. ⛔⭐ **The coordination-layer correctness debt** — levelized propagation, per-subgraph mutual
   exclusion, the result-path CAS, dependency cardinality, the nine `sync` passages, the depth-8
   reading. *Not an adoption blocker today and **the item whose cost grows with every peer added**,
   because every one of them is a cross-peer-observable divergence.*
5. **A schema-governance answer.** *Undesigned, and the only place a comparable system is ahead by
   design rather than maturity.*
6. ⭐⭐ **Verifiable remote evaluation.** *The differentiator nobody else can have — and last, because
   a differentiator with no community to use it is a paper.*

⭐ **The ordering argument in one sentence:** *items 1–2 decide whether anyone arrives, 3 decides
whether they stay, 4 decides whether what they build stays correct as it grows, 5 decides whether
their data means the same thing to each other, and 6 decides whether it was worth doing instead of
something else.* ⛔ **Doing 6 first is the classic mistake, and it is the one this corpus is most
disposed toward**, because 6 is the most interesting.

⚠ **And the standing constraint on all of it: the seats discover by building.** This is a map and an
argued order, **not a gate** — nothing here should be read as telling an implementation to hold off on
anything.

---

## §5 What this does not claim

- **Not a claim that nothing can be removed.** §1.3 lists four things that should be, and names a
  fifth as a question. The claim is that **the large structural removals the question was looking for
  are not there, because optionality is already structural.**
- **Not a re-derivation of the hub thesis.** That is the bridge study's, and §3.1 cites rather than
  restates. §3.2 and §3.3 are the additions.
- **Not a roadmap with authority.** §4.2 is an argued order from an outside-in reading. **Release
  sequencing and priority are not this document's to set**, and the practical-use column is the
  weakest evidence in it.
- **Not a claim that absence of findings proves correctness.** §2.2's closing observation — four passes
  finding nothing missing in the data model, channel, authority model or address space — **is weak
  evidence that strengthens only by repetition, and stating it as proof would be the error it is
  warning about.**

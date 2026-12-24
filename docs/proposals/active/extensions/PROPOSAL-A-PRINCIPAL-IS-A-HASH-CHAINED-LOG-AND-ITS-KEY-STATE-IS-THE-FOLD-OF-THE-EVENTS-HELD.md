# PROPOSAL — a principal is a hash-chained log, and its key state is the fold of the events held

**Status:** DRAFT 2 — 2026-11-12. **A design draft, deliberately not yet offered for implementation.** ⚠ **§9 rests on core aliases from a DECLINED core proposal (`-B`).** The log and the fold stand. §9 is rewritten so that a principal's keys reach a peer's grants through policy entries compiled from the fold, with no core change (`REVIEW-2026-11-12-WHY-THE-CORE-WORKS-HOW-ROLE-GOT-INTO-IT-AND-ROLE-ON-THE-KERNEL-WITH-NO-CORE-CHANGE` §4). DRAFT 2 moves
the consumer side (§9) onto the core's one mint: this extension is the alias source of
`PROPOSAL-POST-0.8.3.33-B-ONE-MINT-MANY-SOURCES-A-PEER-S-GRANTS-ARE-THE-UNION-OF-DECLARED-SOURCES-AND-EVERY-RECORD-NAMES-ITS-WRITER`,
and mints nothing. It is written
to be complete enough to review end to end. It is not offered for implementation until review closes its open questions (§16).
**Proposes:** a new extension, `EXTENSION-PRINCIPAL` (namespace `system/principal`), which replaces `EXTENSION-QUORUM`
and the key-lifecycle half of `EXTENSION-IDENTITY`. Consequent rewrites of `EXTENSION-IDENTITY` (to a convention over
a principal), `EXTENSION-ATTESTATION` (to signed statements without an authority walk) and `EXTENSION-GROUP` (to two
structures over a principal), and a change to `EXTENSION-ROLE`'s assignment target (§12). It rests on the core's aliases (§9), and makes no core change
of its own.
**Rests on:** core §3.5 (`system/peer`, `system/signature`, the invariant pointer, *the key is the expected signer's*,
discovery locality) · §5.1 (revocation markers, read at every link) · §5.5 *Root trust* (the local peer is always the
granter) · §5.10 (Layer 1 is a function of the chain; Layer 2 post-gates may refuse and never grant) · §6.2 *Mints at
a caller's request* · §4.10 (declared, finite bounds). Content-addressed fetch of a held hash, which needs no
discovery convention.
**Configuration space:** adds three deployment-declared values (§8.4, §9.5) and no choice that cuts reach. A peer
without this extension interoperates with every agent of every principal as a plain peer (§13).
**Derivation:** the review that returned the identity documents to Draft, and an independent implementation
review of the design sketch that audit proposed. That review found three breaks in the sketch (§15.1). This draft is
the sketch with those breaks repaired, the review's rules carried or ruled out one by one (§15.2), and the literature
re-checked at source (§17).

**Term:** principal — a stable identifier whose keys change through authorized events; the landed text has peers (one key) and quorums (a static set), neither of which rotates
**Term:** key state — the keys, thresholds and agents of a principal at a point in its log, as the fold computes it
**Term:** inception — the first event of a principal's log; its content hash is the principal's identifier
**Term:** establishment event — an inception or a rotation: the events that change who may write the log
**Term:** interaction events — events signed by the current keys that change the agent set or anchor statements, and never who may write the log
**Term:** last establishment — the most recent establishment event on a branch, which fixes the next keys a rotation is judged against
**Term:** current keys — the keys in a principal's state that sign interaction events; distinct from agents, which act and never write the log
**Term:** next keys — the keys an establishment event commits to by content hash, which alone may sign the following rotation
**Term:** next key — a key whose content hash an establishment event commits to, which alone may sign the following rotation
**Term:** pre-rotation — committing the next keys' hashes before they are needed, so a thief of the current keys cannot rotate
**Term:** recovery set — the holders of the next keys in the default custody shape
**Term:** superseding recovery — a rotation from an earlier event than the head, which voids the interaction events after its predecessor
**Term:** abandonment — a rotation with an empty next list, after which the principal accepts no event and has no current authority
**Term:** agent set — the device keys a principal authorizes to act for it; agents never write the log
**Term:** held set — the events and signatures for a principal that a reader holds; the fold is a function of it alone
**Term:** arrival order — the order in which entities reach a reader, which by §4.1 decides nothing
**Term:** current verdict — a judgement of a statement against the principal's state at the reader's head
**Term:** historical verdict — a judgement of whether a principal stood behind a statement when it was made, which needs the statement anchored in the log
**Term:** alias source — the core's term (core proposal §1a): a source allowed to say which keys act for a principal
**Term:** alias set — the aliases this peer's principal source holds for one principal: one per agent key in its fold
**Term:** member principals — K-of-N members that are themselves principals rather than keys; deferred (§16 Q4)

---

## §0 What this is, in six sentences

1. **A principal is a stable identifier whose keys change through authorized events.** A person, a K-of-N signer set,
   and a group that signs are each one.
2. **Its history is a hash-chained log** of core entities: an inception event whose content hash *is* the identifier,
   and later events that each name their predecessor by hash.
3. **Its key state is the fold of that log**, one function, and **the fold is a function of the set of events and
   signatures a reader holds, never of the order they arrived in.**
4. **Rotation is pre-committed.** Each establishment event commits the hashes of the next keys, so a thief of the
   current keys can use the principal but cannot rotate it, and the owner's recovery voids what the thief did.
5. **Nothing here enters Layer 1, and nothing here mints.** A peer grants to a principal through any source. This
   extension aliases the principal's current agent keys to it (core aliases), so the core's one mint issues to those
   keys, and a key that leaves the fold loses its alias and its tokens are marked.
6. **Forks are detected, never silently resolved.** A deterministic rule names the winning branch when one exists,
   freezes the principal when none does, and declares it dead when two do.

## §1 The question an authority system answers

*Given a statement S signed by key k, does principal P stand behind it?* A correct answer needs:

- **(i) one path** from S to P's root, found by **following hashes**, never by searching for candidates;
- **(ii) one function** for "who holds authority in P now", which every consumer calls and none re-derives;
- **(iii) removal as state.** A key that leaves is absent from that function's output. Removal is never a separate
  record that a reader must remember to look for.

The design this replaces had none of the three. Its authority edges named keys, so a parent was found by search,
and a statement of the right shape could serve as a root. It had a dozen separate procedures answering "who holds",
which disagreed. It expressed removal as revocations and unbindings that each consumer had to consult. Every defect
the review found traces to one of these three gaps (§14). This design closes them by structure, and closes the
remainder with explicit rules.

**The core already has this shape for capabilities**: parents by hash, one walker, markers read at every link. A
principal cannot reuse the core walker itself. The walker accepts only roots at the local peer, and a principal is
judged by a third party against a remote root. So it reuses the shape: hash links, one fold, and a root predicate of
its own, all at Layer 2.

## §2 Entities

### §2.1 The event

```
system/principal/event := {
  fields: {
    kind:           {type_ref: "primitive/string"}    ; "inception" | "rotation" | "interaction"
    principal:      {type_ref: "system/hash"}         ; absent at inception; P otherwise
    prev:           {type_ref: "system/hash"}         ; absent at inception; content hash of the predecessor
    seq:            {type_ref: "primitive/uint"}      ; 0 at inception; prev.seq + 1 otherwise
    ; establishment events only (inception, rotation):
    keys:           {type_ref: "array<system/hash>"}  ; content hashes of system/peer entities: the current signers
    threshold:      {type_ref: "primitive/uint"}
    next:           {type_ref: "array<system/hash>"}  ; content hashes of system/peer entities: the pre-committed next signers
    next_threshold: {type_ref: "primitive/uint"}
    agents:         {type_ref: "array<system/hash>"}  ; the FULL agent set after this event (§3 V9)
    ; interaction events only:
    add_agents:     {type_ref: "array<system/hash>"}
    remove_agents:  {type_ref: "array<system/hash>"}
    ; any event:
    anchors:        {type_ref: "array<system/hash>"}  ; content hashes of statements P stands behind (§7)
  }
}
```

- **The identifier.** `P = content_hash(E0)`, where `E0` is the inception event, **authored under the floor format**
  (core §4.5a item 1a) so that P has one form wherever it is used as a grant key. Signatures are separate entities
  (core §3.5) and are not in the hash input, so P is stable while E0's signatures accumulate.
- **Keys are `system/peer` content hashes**, in `keys`, `next` and `agents` alike. The content hash of a `system/peer`
  is a function of `(public_key, key_type)` (core §3.5), so a `next` entry hides the public key until it is used. That
  is the pre-rotation commitment, with no new digest construction.
- **No event carries a time.** No `expires_at`, no `created_at` that any rule reads. An event is not revocable and
  does not expire. Key state only moves forward (§3 V11).
- **Unknown fields are MUST-ignore**, per the core. A field this extension later adds that changes the fold is added
  with a new `kind` value, which a reader that does not know it refuses (§3 V1).

### §2.2 Signatures

Each signature on an event is a core `system/signature` whose `target` is the event's content hash, stored at the
signer's invariant pointer `/{signer}/system/signature/{event_hex}` (core §3.5). **The signer is a key, never a
principal.** A verifier locates candidates by `(signer, target)`, and verifies each under the key it expects (core
§3.5 *the key is the expected signer's*). It never takes a key from the signature entity.

### §2.3 Event classes

| class | kinds | signed by | changes |
|---|---|---|---|
| **establishment** | `inception`, `rotation` | at inception: `threshold` of its own `keys`. At rotation: `next_threshold` of the **previous** state's `next`, revealed (§3 V8) | `keys`, `threshold`, `next`, `next_threshold`, and the full `agents` set |
| **interaction** | `interaction` | `threshold` of the current `keys` | the agent set by delta; anchors |

**Rotation, recovery, membership change and retirement are one operation:** a rotation event. Recovery is a rotation
whose signers are a recovery set committed in `next`. A K-of-N membership change is a rotation of a principal whose
`keys` are the members. Retirement is **abandonment**, a rotation with an empty `next`, after which no event of any
kind is valid (§3 V10). **There is no self-signed handoff.** The current keys alone cannot move authority.

## §3 Validity — what a reader checks on every event, before it counts

An event that fails any rule below **is not an event of P**. It contributes nothing to the fold, and it is not a fork
(§5). The rules are checked by the reader, at the reader, for every event.

- **V1 — Shape.** `kind` is one of the three known values. An inception has no `principal` and no `prev`, and its
  `seq` is 0. Every other event has `principal = P` and a `prev` that resolves, by content hash, to an event of P that
  passed these rules, and its `seq` is `prev.seq + 1`. Establishment fields appear only on establishment events, and
  delta fields only on interaction events.
- **V2 — The identifier is recomputed.** A reader computes `content_hash(E0)` and compares it with P. It never takes
  P from a path, an index or a field. **A path is an index, never evidence.**
- **V3 — Signing threshold.** `1 ≤ threshold ≤ |keys|` **and `threshold > |keys| / 2`.** A strict majority means
  two conflicting events signed under one state share at least one signer, who is then provably an equivocator (§5.4).
- **V4 — Next threshold.** Either `next` is empty (abandonment), or `1 ≤ next_threshold ≤ |next|` **and
  `next_threshold > |next| / 2`.**
- **V5 — No duplicates** within `keys`, within `next`, within `agents`, and within `add_agents` ∪ `remove_agents`.
  An interaction's `remove_agents` are all current agents, and its `add_agents` are none of them.
- **V6 — Disjoint roles.** No hash is in two of `keys`, `next` and the agent set after the event. An agent key never
  writes the log. A current key is never the next key.
- **V7 — A used next key never appears again.** A key whose signature counted toward a rotation of P appears in no
  later `keys`, `next` or `agents` of P, the rotation it signed included. Unused `next` entries MAY be carried forward
  into the new `next` (partial rotation, §10.2).
- **V8 — Signatures.**
  - An **inception** is signed by at least `threshold` of its own `keys`.
  - A **rotation** is signed by at least `next_threshold` keys whose content hashes are in the previous state's `next`.
    The reader resolves each such hash to a `system/peer` entity it holds or fetches by hash, and verifies the
    signature under that key.
  - An **interaction** is signed by at least `threshold` of the previous state's `keys`.
  - **Possession: every key an event introduces signs that event.** That is every key in an establishment event's
    `keys` that was not in the previous state's `keys`, every key in its `agents` that was not already an agent, and
    every key in an interaction's `add_agents`. No log can claim a key whose holder did not consent.
  - Signatures are counted per distinct key. A signature that does not verify counts for nothing.
- **V9 — An establishment event restates the agent set.** Its `agents` field is the complete set after the event. An
  agent not listed is withdrawn. A recovery therefore removes every agent a thief added, whether or not the thief's
  events are visible to the reader (§6.2).
- **V10 — Nothing follows abandonment.** No event is valid whose `prev` state has an empty `next`. An interaction
  whose `prev` state is abandoned is invalid as well.
- **V11 — No time, no revival.** No rule reads a clock. No event is undone by a later event except through the fork
  rules (§5). A key state that has been rotated out never returns.
- **V12 — Signer non-equivocation (signer side).** A key MUST NOT sign two different events of P with the same `prev`,
  and a `next` key MUST NOT sign two different rotations of P. An implementation that signs on a user's behalf keeps a
  record of what each key has signed per `(P, prev)` and refuses the second. This is the safeguard that keeps an
  honest set from forking itself during asynchronous signature gathering (§5.4). A reader cannot enforce it. A reader
  *detects* its violation as a fork.

## §4 The fold

### §4.1 Definition

**The fold is a pure function of the set of `(event, signature)` entities the reader holds for P.** Arrival order,
batch boundaries, and the road an entity came by change nothing. Two readers that hold the same set compute the same
state. This one sentence rules out first-seen resolution, rules out *refuse once and forget*, and makes escrow
necessary (§8.3).

```
FOLD(P, held) -> {state, head, status}
  E0 := held.event_by_hash(P)
  IF E0 is absent OR NOT VALID_INCEPTION(E0, held) : RETURN {status: "unknown"}
  state := STATE_OF(E0); cur := E0
  LOOP
    children := { e ∈ held.events_of(P) : e.prev == content_hash(cur) AND VALID(e, state, held) }
    IF |children| == 0 : RETURN {state, head: cur, status: (state.next is empty ? "abandoned" : "live")}
    IF |children| == 1 : state := APPLY(state, the child); cur := the child; CONTINUE
    ; a fork at cur — §5
    winners := { c ∈ children : BRANCH_HAS_ROTATION(c, state, held) }
    IF |winners| == 1 : state := APPLY(state, the winner); cur := the winner; CONTINUE   ; §5.1 F1
    IF |winners| == 0 : RETURN {state, head: cur, status: "frozen"}                       ; §5.1 F2
    RETURN {state, head: cur, status: "dead"}                                             ; §5.1 F3
```

`BRANCH_HAS_ROTATION(c, state, held)` is true when the branch beginning at `c` contains a valid rotation event that
is reached from `c` through interaction events only. A rotation reached that way is signed under `state.next`, since
interaction events do not change `next`.

### §4.2 The state

`state = {keys, threshold, next, next_threshold, agents, anchors_by_event, last_establishment}`. **Nothing else.** In
particular, no expiry, no revocation set and no history of former keys. A key that is not in `state` has no
authority in P now.

**The status** is one of: `live` · `frozen` (at a fork point, §5.1 F2; the state is the state there) · `dead` (§5.1
F3) · `abandoned` (the head's `next` is empty: P has retired, and its keys and agents have no current authority) ·
`unknown` (the reader does not hold a valid `E0`).

### §4.3 Cost

- The fold verifies each held event once. Hash checks are linear in the log's length.
- **A reader MAY cache the folded state.** The cache is a pure function of the held set, so it is invalidated only
  when the held set for P changes. Nothing else can invalidate it, because the fold reads no clock and no other state.
- **The fold's bound is its own, not the core walker's depth limit.** A principal lives for years, so its log length
  is unbounded by design. The bounds are per arrival and per transfer (§8.4).
- A rotation signed under `state.next` commits to its whole prefix through `prev`. A reader that has verified a
  rotation's signatures has therefore verified, by hash, every event before it. That is a property to optimise
  against, not a rule.

## §5 Forks

**A fork** is two or more valid events of P with the same `prev`. Invalid events never make a fork. In particular, an
event below its signing threshold is pending (§8.3), not a branch. So no party without P's keys can fork P.

### §5.1 The rule — a function of the held set

At a fork point F, with state `s` at F:

- **F1 — Exactly one branch holds a rotation signed under `s.next`: that branch wins**, and every event on every
  other branch past F is void. Arrival order does not matter. A thief holding only the current keys cannot produce such
  a rotation, so **the owner wins every fork they take part in.**
- **F2 — No branch holds one: P is frozen at F.** The state is the state at F, and events past F on every branch count
  for nothing. It resolves by F1 when a rotation descending from F, on any branch, arrives.
- **F3 — Two or more branches hold one: P is dead past F, at this reader.** Two rotations signed under the same `next`
  are, by V4's majority, signed in part by the same key, which equivocated (§5.4). No in-band event can resolve it,
  because no key in P has more authority than `next`. The way out is a new principal (§16 Q3).

### §5.2 Superseding recovery

**A rotation's `prev` MAY name any event at or after the last establishment event**, not only the head. It forks P at
that point on purpose, and F1 voids the other branch. **This is how an owner recovers from a thief's linear history**:
the thief's interaction events are not a visible fork, so the owner rotates from the last event they trust.

- A rotation's `prev` MUST NOT be **before** the last establishment event in its own branch. That is enforced by V8:
  it would be signed under a `next` that a later rotation already used, so by V7 it is either invalid or a conflicting
  rotation under the same `next`, which is F3.
- **A rotation never supersedes a rotation.** Recovery voids interaction events only. The same rule holds in the
  literature this design takes its structure from (§17).

### §5.3 Why the third case is death and not first-seen

The systems this design learns from settle a conflict between two rotations by **first-seen**: each reader keeps the
one it saw first. This design does not, and the reason is a security property, not a preference:

- **Under first-seen, a reader can be captured permanently.** An attacker who holds a set of `next` keys and reaches a
  reader before the owner's rotation does is first-seen there. The reader then never converges, even after it receives
  the honest branch.
- **Under F3, no reader is captured once it holds the honest branch.** The worst an attacker can do to a reader that
  holds both branches is to stop P working there. **Safety outranks availability for an authority decision.**
- **The cost, stated plainly:** anyone who obtains a strict majority of a `next` set **after it was used** can kill P
  at every reader that comes to hold both branches. They can do this by signing a second rotation from before the
  owner's. They cannot take P over at any reader that holds the owner's branch. **The custody rule exists to close
  this: a key that has signed a rotation is destroyed** (§10.2). The witness layer, deferred (§16 Q2), is what would
  let a deployment prefer availability.

### §5.4 Honest forks — why the thresholds are majorities

An earlier measurement found two validly signed roots at the same sequence with no attacker involved: one keypair
on two devices. Honest forks are the common case, not the exotic one. Two rules keep
honest operation from producing a fork:

- **V3 and V4's strict majorities.** Two disjoint subsets of an honest K-of-N set with `K ≤ N/2` can each meet
  threshold on different events, which is a coordination failure and not an attack. With `K > N/2` any two quorums
  intersect (quorum intersection; §17).
- **V12, signer-side.** With intersection, the intersecting key's signer refuses the second event.
- **The custody shape (§10)** keeps the current keys off the devices that act day to day. Devices are agents, and
  agents do not write the log, so two devices cannot race on it.

### §5.5 Detection — the guarantee, stated honestly

**A reader detects a fork if and only if it comes to hold both branches.** A reader that gets P's log from one source
can be shown a consistent false history by anyone holding P's current keys, for as long as that source is its only one.
**The floor guarantees convergence after exposure, not exposure.** Two mitigations fit the floor and need no new
infrastructure:

- A peer that holds P's log **serves** it (§8.2). Ordinary sync between peers then compares heads as a side effect.
- **A reader SHOULD obtain P's log from at least one source other than the party presenting it**, before a first mint
  and at every renewal (§9.5). A party whose agent was withdrawn is precisely the party that will present a stale log.

## §6 Compromise — what each key class can and cannot do

### §6.1 The table

| an attacker holds | can | cannot |
|---|---|---|
| an **agent** key | act as that agent until it is withdrawn, under whatever caps peers minted to it | write P's log; sign as P; outlive its withdrawal (§7) |
| the **current keys** (a threshold of them) | add and withdraw agents, anchor statements as P, and fork the interaction log, which freezes P (F2) | rotate; change `next`; survive the owner's recovery (§6.2) |
| a majority of the **`next` keys, unused** | rotate P, which is capture | — this is the threat model's limit, as in every pre-rotation system |
| a majority of a **used** `next` set | kill P at readers that hold both branches (§5.3) | capture P at any reader that holds the owner's branch |

**Pre-rotation protects the principal's future, not its present.** The present is protected only by how hot the
current keys are, which is why the custody shape keeps them off day-to-day devices (§10).

### §6.2 Recovery

The owner signs a rotation with the recovery set (`next`), whose `prev` is the last event they trust (§5.2). Its
`agents` field lists the agents they want (V9). It installs fresh current keys, which sign it (V8 possession), and
commits a fresh `next`. Then, at every reader that holds it:

- every event the thief wrote after `prev` is void (F1), including the thief's anchors;
- every agent the thief added is absent (V9);
- every alias to those agents is removed on the fold change (§9.2), and their tokens are revoked by marker (core §2).

## §7 Verdicts on statements — two kinds, never conflated

A statement S is any entity P stands behind: a published encryption key, a profile, a claim about another party. Its
signer is an agent key or a current key.

- **Current verdict** — every authority decision now: a mint, a dispatch-time post-gate, a role derivation, a
  "is this P's encryption key". **Valid iff the signer is in P's fold at the reader's head**, as an agent or a current
  key, and the fold's status is `live` or `frozen` (for `frozen`, the state at the fork point, which is undisputed).
  `dead`, `abandoned` and `unknown` refuse. Any reference S carries to an older state of P is a hint for which events
  to fetch. It is never the state S is judged against.
- **Historical verdict** — "did P stand behind S when it was made?": provenance, an old document's signature. **Valid
  iff S's content hash is anchored** in an event of P that is in the fold, and the anchoring event was valid (signed
  by P's keys at its point). An unanchored statement by a key that has since left P has **no historical verdict: the
  answer is *unknown*, never *valid*.**

**Why not "judge S at the state it names":** a key withdrawn at event 9 could then sign a *new* statement naming
event 5, where it was still present, and be judged valid. Every key ever authorized would sign for P forever. That
reintroduces the defect class this design exists to remove (§14 row 1). The literature has the same direction: a
seal points from the log to the statement, and a since-revoked device's signatures count only if the chain contains
them before the revocation (§17).

**Anchoring cost.** An interaction event's `anchors` MAY hold many hashes. Batching many statements under one
anchored root is a later optimisation (§16 Q8).

## §8 Arrival, storage and discovery

### §8.1 How events reach a reader

- **In a request's `included`.** An agent of P that wants a peer to treat it as P includes P's log from `E0`, or from
  an event the peer already holds, to the head, with the signatures. **Every entity taken from `included` is bound
  by its recomputed content hash at the trust boundary.** An entity that is self-consistent under the wrong hash is a
  forgery.
- **By fetch.** Events are fetched by content hash, from the head backward via `prev`. That is content-addressed
  lookup of a held hash, which needs no discovery convention (core §3.5 *discovery locality*: exempt).
- **By sync**, from any peer that serves P's log (§8.2).

### §8.2 Storage and the head index

A peer stores P's events at `system/principal/{P_hex}/event/{event_hex}`, keyed by **the event's** hash, never by
`seq`. Two branches therefore never overwrite each other. A merge that replaced one with the other would destroy the
evidence of a fork. Signatures are at their signers' invariant pointers (§2.2).

**Finding P's heads is discovery, and it uses core §3.5 strategy (A):** the reader records, as it ingests, the events
of P whose content hash no held event names as `prev`. **The fail-closed default:** a reader that has not refreshed
P's log from a source it trusts within the deployment's log-freshness bound (§9.5) treats freshness as *not
established*, and §9.5 says what that permits.

### §8.3 Escrow — an event that cannot yet be judged is held, not refused

- **An event whose `prev` is not held, or whose signatures do not yet meet threshold, is *pending*.** It stays held.
  It is re-judged whenever an entity it depends on arrives: its `prev`, a signature that targets it, or a `system/peer`
  entity its signers resolve to. **The arrival of a signature MUST trigger re-judgement of the events it targets.**
- **An event refused once is never forgotten** because it was refused. The only states are *valid* (in the fold),
  *pending* (held, re-judged on arrival) and *invalid* (fails a §3 rule against the state of a held, valid `prev`).
  Invalid is final, because an invalid event's predecessor is already fixed.
- Pending entities are bounded (§8.4). When the bound is reached, the oldest pending entities are evicted first. **A
  pending entity is never evicted because of arrival order alone.**

### §8.4 Bounds — declared, per core §4.10

A peer declares, and refuses cleanly above:

- **`principal_pending_max`**: the pending entities it holds per principal;
- **`principal_transfer_max`**: the events it accepts in one `included` or one fetch page.

Logs a peer holds for a principal **that no local policy names are cache**, not state. They are kept only as long as
the peer chooses, and dropping them changes no verdict this peer owes anyone. That follows the core's ruling that a
store any free identity can write is bounded by lifetime, never by accounting. **A log a local policy names is state
for as long as the policy does.**

## §9 Consumers — this extension is the alias source

### §9.1 The boundary with the core — unchanged, and stated once

- **Nothing in this extension enters Layer 1.** A peer that grants to P holds that as **local policy** (core §5.5
  *Root trust*: an identity can inform the initial grant, but the local peer is always the granter).
- **It mints nothing.** Any source, the owner's policy table or ROLE among them, gives grants to P by keying its
  contribution on P. This extension is declared as the peer's **alias source** (`system/capability/sources/principal`,
  `alias: true`), and writes one alias per agent key in P's fold. The core's one mint then issues to those keys, which
  present their tokens like any other capability. A verifier checks them by core rules alone.
- An extension post-gate that consults P's fold (core §5.10 Layer 2) **refuses and never grants.**

### §9.2 The rule

**The alias set for P is a function of the fold. While P is `live`, it is exactly P's agent keys. While P is `dead`
or `abandoned`, it is empty. While P is `frozen` at F, it is the agents in the state at F.** Every change to it is a
loss or a gain for each key's issuance set, and a loss is revoked by marker (core §2).

- **A1 — On every road.** The alias set is recomputed whenever the held set for P changes: a local write, an invoked
  operation, a sync arrival, a signature arrival, an escrow release, and a fold change caused by a fork.
- **A2 — A freeze removes only the contested part.** Agents added after F lose their alias; agents in the state at F
  keep theirs. Markers are permanent and a freeze is resolvable, so a freeze must not destroy what its resolution
  would restore. `dead` removes every alias.
- **A3 — Onward delegation dies with its parent.** A token issued to agent `k_a` and delegated onward by `k_a` is
  marked with `k_a`'s, because a marker is read at every link (core §5.1). Replacing a device ends every delegation
  that device made. A long-lived downstream grant is issued by another agent, or given directly by the granting peer.

**What the core now does, which DRAFT 1 had this extension do.** Recording what was issued, revoking from that
record and never by recomputing a hash (DRAFT 1's M1), issuing before revoking so a staying agent is never stranded
(M3; the agent calls `renew`), and a later `created_at` on a re-mint (M4) are all the core's one mint (core §2). This
extension keeps only what is its own: which keys act for P.

### §9.3 Latency

A request verified a moment before the marker lands is honored. That is inherent, and it is no weaker than any core
revocation.

### §9.4 Exclusion of a principal

A consumer that excludes P (for example ROLE's exclusion, §12.4) excludes **every agent of P, present and future**.
The exclusion is keyed by P and checked against the fold, not against a list of keys copied when the exclusion was
written.

### §9.5 Freshness — the leg nothing else bounds

The core's revocation-propagation bound covers a marker reaching a peer from its source. Here the minting peer writes
its own markers. **The unbounded leg is P's log reaching the minting peer**, and withholding makes it adversarial.
So:

- **Every alias carries `expires_at` no later than the deployment's declared `principal_log_freshness_bound`**, so
  every token issued through it does too (core §1a). Renewal re-reads the fold and renews the alias.
- **Renewal refreshes P's log from a source other than the requester** (§5.5) where one is reachable. A peer that can
  reach no other source applies its own policy, and the exposure is then the bound.

This turns an unbounded Layer 2 freshness question into a Layer 1 lifetime, which every verifier evaluates
deterministically at `t`.

## §10 Custody — the default shape

### §10.1 Three key classes

| class | held | in the log as | used for |
|---|---|---|---|
| **agents** | each device, hot | `agents` | everything day to day: requests, statements |
| **current keys** | the **controller**: one warm key, encrypted at rest, or 2-of-3 across devices | `keys` | writing the log: adding and withdrawing agents, anchoring |
| **next keys** | the **recovery set**: N ≥ 3 cold keys or people, strict majority | `next` | rotation, which is recovery |

- **Routine device replacement is an interaction event**, not a rotation. The controller rotates only on compromise
  or a policy event.
- **A 1-key `next` is a documented no-recovery shape**: losing that key bricks rotation.
- **The current keys are not agents** (V6), so the key a device uses every day cannot write the log.

### §10.2 Rotation in practice

- **Partial rotation.** A rotation is signed by a majority of `next`. The unused entries MAY be carried forward into
  the new `next`. The used ones MUST NOT be (V7). Without this, every recovery burns the whole recovery set, and users
  would choose a hot `next` to avoid it, which removes the protection.
- **The signers of a rotation do not become the current keys.** A rotation lists fresh `keys` (a new controller),
  which sign it for possession (V8). The recovery set is never left as a hot key. The literature reaches the same
  effect differently, by listing the signers with zero signing weight (§17). This design does not need weights,
  because a signature is located by its signer and checked against the previous `next` directly.
- **A key that has signed a rotation is destroyed.** This is the custody half of §5.3: a used `next` set that survives
  is a kill switch for P.

### §10.3 Algorithm migration

`next` commits to the content hash of a `system/peer`, which binds `key_type`. **A rotation can move P to a new key
type** without a new principal, and the next keys are hidden behind a hash until used. Rotation authority therefore
stays protected against a break of the signature algorithm, as long as `next` is unused. **A break of the hash
function that defines P itself is not recoverable in-band** (§16 Q6).

## §11 K-of-N — a quorum is a principal whose keys are its members

- **The floor: members are keys.** A K-of-N signer set is a principal with `|keys| = N` and `threshold = K`. Its `next`
  lists each member's pre-committed next key. A membership change is a rotation, signed by a majority of `next`.
- **A member rotating their own key is a rotation of the set.** The member reveals their committed next key, and
  commits a new one, in the set's rotation. This is the tested design in the literature (group multi-signature
  identifiers, §17). It has no nesting, no cycles and no cross-log lookup.
- **What this replaces:** today's `EXTENSION-QUORUM` resolves its membership history by forward search. It allows
  expiry and revocation of an update to revive a predecessor's set. It also allows a fork that only the forking branch
  can clear. All three are gone. The fold has no time (V11), and forks follow §5.
- **Member principals** (a member is itself a principal, not a key) are deferred (§16 Q4). The cost is that a person
  holds one key per signer set they belong to.

## §12 What the other documents become

### §12.1 `EXTENSION-ATTESTATION` — signed statements, no authority

It keeps the statement entity, the core §3.5 read recipe, verification by party kind, and its indexes. Its
supersession and revocation stay available to **non-authority** consumers such as reputation and provenance. **Its
authority walk goes**, the parent search by key, which was the origin of the search defect. No authority verdict reads
an attestation. An authority verdict reads a fold (§9) or a statement's verdict (§7).

### §12.2 `EXTENSION-IDENTITY` — a convention over a principal

- **The handle is P.** Contacts are keyed by P, never by a key.
- **Agents are P's agents.** "Is `k` a device of P" is a membership test on the fold.
- **First contact is trust on first use of `E0`.** A contact records P, and the head it first held.
- **App-function keys** (an encryption key, a key an application defines) are statements P stands behind, judged by
  the current verdict (§7). They are not agents.
- **The upgrade from a single peer key to a principal** (rung 1 to rung 2): the existing peer key `k0` is listed in
  `E0.agents` and signs `E0` (V8 possession). Its signature is the statement *"the holder of `k0` is P"*, and only
  `k0` can make it. A contact that holds `k0` and receives such an `E0` **moves its record from `k0` to P.** `k0` stays
  an agent for a declared migration period. A contact that misses it re-introduces itself by trust on first use. The
  upgrade is one event, and no later agent withdrawal loses the contact.
- **Privacy is more principals.** An audience that must not link to another gets its own principal. The owner's
  knowledge that two principals are one person stays in their own private state and never goes on the wire. A
  principal retires by abandonment. **Per-relationship agent publication does not survive:** one log shows every agent
  to every reader. Anchoring only the digests of hidden agents would fail open, because a reader cannot see a
  withdrawal it was never shown.
- **Gone:** the identity certificate as an authority edge, the self-signed handoff, the controller certificate, the
  retirement statement, and every separate procedure for "who holds".

### §12.3 `EXTENSION-GROUP` — two structures, named apart

- **A group that signs** is a principal (§11): K-of-N over member keys.
- **A group that is an audience** — "every member may read this" — is a set of member **principals** that a peer
  grants to through ROLE. A role assigned to the group is compiled by ROLE into contributions keyed by each member
  principal, and the aliases carry them to every member's agents. A change to the membership is a ROLE recompile; a
  change to a member's fold is an alias change. Each is depth one. Where the membership lives is open (§16 Q5).
- The current GROUP was written against an identity schema two versions old. It is rewritten, not amended.

### §12.4 `EXTENSION-ROLE` — one change at the seam

**An assignment's target becomes a peer hash or a principal id.** ROLE compiles an assignment to P into a
contribution keyed by P (`PROPOSAL-ROLE-IS-A-SOURCE-IT-KEEPS-BUNDLES-ASSIGNMENTS-AND-EXCLUSIONS-COMPILES-THEM-INTO-CONTRIBUTIONS-AND-MINTS-NOTHING`),
and the aliases carry it to P's agents. ROLE fans out nothing and mints nothing. Exclusion of P covers every agent of P, present and future (§9.4). That makes ROLE's
"an assignee may be identity-managed" true for the first time: every capability names an agent key, which can present
it, where a capability naming a handle could be presented by no one. ROLE's own defects, which do not depend on this
design, are fixed separately.

## §13 Counterpart independence — a rule for every extension

> **An extension MAY give a counterpart that has installed it a richer verdict. It MUST NOT make an interaction fail,
> between two peers that would succeed as plain peers, because the counterpart has not installed it. Anything sent to
> a counterpart as authority MUST be verifiable by core rules alone**: a core capability, or a signature by a key under
> core §3.5.

For a principal: a peer without this extension grants to agent keys and interoperates with P's agents as plain peers.
P's side never requires the other peer to fold P's log. The rule belongs in the architecture's general text, not in
this extension. It is here because the group design it replaces was the first to violate it (§16 Q7).

## §14 What each known defect becomes

The defects in the cluster's known-defects notices, and those found in review, by what closes them:

| # | defect (outsider language) | closed by |
|---|---|---|
| 1 | a retirement statement serves as a chain root | **structure**: the only root is `E0`, reached by hash (V1, V2) |
| 2 | any key that holds a certificate can issue certificates that verify, including agent keys and app-function keys | **structure** + V6, V8: only the current keys write the log, and agents are never current keys |
| 3 | a key thief moves the stolen key's function by a self-signed handoff | **structure**: no handoff exists. Rotation needs `next` (V8), which the current keys never are (V6) |
| 4 | recovery leaves the thief's capability presentable | **V9** (rotation restates agents) + §5.2 + **§9.2** |
| 5 | a synced revocation ends no capability | **A1**: the alias set is recomputed on every road, and a loss is revoked by marker (core §2) |
| 6 | a capability outlives its certificate's expiry | **V11**: no time in the fold. Lifetime is the capability's own `expires_at` (§9.5) |
| 7 | a handoff leaves the old key's capability valid | **structure**: no handoff; the current keys are never grantees |
| 8 | a removed group member keeps their role capabilities | ROLE recompiles on the membership change and a loss is revoked by marker (core §2); a deletion is never removal |
| 9 | a quorum entity is never checked against its identifier | **V2** |
| 10 | a threshold of zero verifies an unsigned statement | **V3, V4** |
| 11 | a revocation naming a key, or a key-issued certificate of any function, acts as a grant | **structure**: no edge names a key |
| 12 | a quorum membership change silently unseats every controller the old members certified | **structure**: there are no certified controllers; a membership change is a rotation of one log |
| 13 | supersession has no capability effect | **§9.2**: a fold change removes the aliases of what left, and their tokens are revoked by marker |
| 14 | a handoff can fork undetected | **§5**: every fork is detected by a reader that holds both branches, and resolved by F1–F3 |
| 15 | statement liveness costs exponential time in a supersede chain | **ATTESTATION** keeps supersession for non-authority use. Its liveness algorithm is linear as specified, and an implementation that recurses without memoising is defective. No authority verdict depends on it (§12.1) |
| 16 | a withdrawn statement keeps counting because an index never drops it | **ATTESTATION** implementation defect, independent of this design |
| 17 | one malformed update reverts a quorum to its founding set and wedges it | **V3, V4** refuse the malformed event. It contributes nothing and is not a fork |
| 18 | a quorum fork is a permanent freeze only the forking branch can lift; expiry or revocation of a branch revives a rotated-out set | **§5** + **V11** |
| 19 | out-of-order arrival across writes is a permanent miss | **§4.1 + §8.3** |
| 20 | a statement judged at the state it names lets a removed key sign forever | **§7**: the current verdict reads the head; the historical verdict needs an anchor |

## §15 The review this draft absorbs

### §15.1 The three breaks in the sketch, and the repair

| sketch said | broke because | repair |
|---|---|---|
| a statement names the event whose key state signed it, and is judged there | a removed key signs new statements naming an old event (§14 row 20) | §7: two verdicts |
| one rule, recompute and revoke, covers recovery | the thief's agents are still in the fold after the owner's rotation | V9 + §5.2 |
| a fork freezes P until an establishment event resolves it | when the fork *is* a rotation there is no higher key to resolve it, and honest K-of-N sets fork with no attacker | §5.1 F1–F3 + §5.4 |

### §15.2 The review's rules, one by one

| rule the review asked for | disposition |
|---|---|
| two verdict kinds | **carried**, §7 |
| a rotation restates the agent set; superseding recovery back to the last establishment event | **carried**, V9, §5.2. **Narrowed**: a rotation never supersedes a rotation, which the literature states and the review did not |
| fork dominance: one branch with a rotation wins, none freezes, two is death | **carried**, §5.1. **Added**: §5.3, why death and not first-seen, and the stale-`next` kill switch the rule implies, with the custody rule that closes it |
| majority `next_threshold` | **carried and widened** to `threshold` as well (V3): honest forks of the interaction log are the common case |
| signer non-equivocation | **carried**, V12 |
| the fold is a function of the held set; bounded escrow | **carried**, §4.1, §8.3, §8.4 |
| recompute from an index of minted capabilities; issue first; later `created_at` on re-mint | **moved to the core's one mint** (DRAFT 2) |
| a freeze revokes only what was minted after the fork | **carried**, A2 |
| onward delegations die with the agent; say so | **carried**, A3 |
| no time and no revival in the fold | **carried**, V11 |
| the validity floor | **carried**, V1–V8, with **possession added** (V8): every key a log introduces signs the event |
| the fold has its own bound, not core depth 64 | **carried**, §4.3, §8.4 |
| members are keys at the floor; member principals optional, depth ≤ 2, cycle costs one slot | **floor carried** (§11). **Member principals deferred** entirely (§16 Q4), not specified as an option |
| custody: warm current keys away from agents; `next` a majority recovery set; signers install a fresh controller | **carried**, §10. **Corrected**: the literature reaches this with zero signing weights, not by leaving signers out of the new keys. This design reaches it without weights (§10.2) |
| privacy as pairwise principals; drop per-relationship agent publication | **carried**, §12.2 |
| counterpart independence as a general rule | **carried**, §13; its home is open (§16 Q7) |
| the rung-1 upgrade: `k0` in `E0.keys` | **modified**: `k0` goes in `E0.agents`, not `keys`. A peer key is a hot device key, and V6 and §10 keep hot keys out of the log-writing set. Possession (V8) gives the same proof, *"the holder of k0 is P"* |
| log freshness is not covered by the core's revocation bound | **carried**, §9.5 |
| GROUP is two structures | **carried**, §12.3 |
| ROLE's assignment becomes a principal with fan-out | **carried**, §12.4 |

## §16 Open questions — what review must close before implementation

| # | question | lean |
|---|---|---|
| **Q1** | **Withholding.** Without witnesses, a reader cannot know it holds P's newest events. Is §9.5 (a capability lifetime bounded by the declared freshness bound, plus a second source at renewal) enough for the floor? | yes for the floor. The exposure is bounded and declared, and that is the same kind of guarantee the core gives for revocation |
| **Q2** | **Witnesses.** A receipting layer would give exposure, not only convergence, and would let a deployment prefer availability in F3. When? | deferred. Reopen when a deployment needs exposure, or an implementation shows F3's kill switch is reachable in practice |
| **Q3** | **A successor for a dead principal.** F3 has no in-band way out. Can the state at the fork point, which is undisputed, introduce a successor principal, so contacts move without re-introduction? | open. A successor named by undisputed agents is attractive, but two competing successors would put contacts back to trust on first use. Needs its own analysis |
| **Q4** | **Member principals inside a K-of-N set.** | deferred until a consumer needs it. Under the analysis already done, a member judged at its current state collapses the set's history when the member rotates, and a member judged at a sealed state is the §7 backdating defect one level down |
| **Q5** | **Where an audience group's membership lives**: in the group's own log as a fold field, or as ROLE assignments at each granting peer | lean: the group's log, because several peers honour one group and membership has to agree across them. That adds a fold field, and the fold's extension rule (§2.1) must allow it |
| **Q6** | **A break of the hash that defines P.** | not recoverable in-band. Say so in the extension's security considerations, and leave it |
| **Q7** | **The home of §13's rule** | `SYSTEM-ARCHITECTURE` or `GUIDE-EXTENSION-DEVELOPMENT`, as a general rule that every extension inherits |
| **Q8** | **Anchoring at scale**: one anchor per statement grows P's log with every statement | batch under a Merkle root when a consumer anchors at volume |
| **Q9** | **Confinement and tier placement**: which agent may act where | orthogonal to the log. It is policy over agents, and it belongs to IDENTITY's convention, not to the primitive |
| **Q10** | **Weighted thresholds** | not needed. Strict majorities over equal keys cover the shapes in §10 and §11. Reopen if a consumer needs unequal members |
| **Q11** | **A bare peer key under an algorithm break.** §10.3 protects an identity that is a principal. A peer whose identity is its key alone has no committed successor, and its upgrade to a principal (§12.2) is signed by that key, so after a break anyone can forge the upgrade. Does a bare peer key need a key-level successor commitment (a key type that commits to its successor's `system/peer` hash), or is the rule *an identity meant to outlive its algorithm is a principal, created before the break*? | open. The second needs no core change and matches §10.3; the first protects identities that never upgrade. Research: `EXPLORATION-POST-QUANTUM-WHERE-THE-PROTOCOL-STANDS-WHAT-THE-FIELD-CONVERGED-ON-AND-THE-ORDER-TO-MOVE-IN` §3.3, register SE-14 |
| **Q12** | **What type the next keys and recovery sets use.** A `next` entry is only useful once its `key_type` verifies (core §7.3), and no post-quantum type does yet | lean: SLH-DSA-SHA2-128s for `next` and recovery sets: they sign rarely, its public key keeps identity form, and it rests on a different family from the keys it recovers (OD-7). Depends on the core stating its exact verification (the exploration's step 3) |

## §17 Rationale — the landscape, checked at source

The structure is not new. **Every system in the landscape that rotates keys without a trusted server uses a
hash-chained log whose fold is key state**, and every system that finds authority by search has the pathologies this
design removes.

| system | what this design takes | where this design differs, and why |
|---|---|---|
| **KERI** (Key Event Receipt Infrastructure; the Trust over IP KERI specification v1.1) | pre-rotation by committed next-key digests; establishment and interaction events; superseding recovery of interaction events from the last establishment event (its rules A0–A2: *"A non-delegated rotation may not supersede another rotation"*); partial and reserve rotation (*"the unexposed … public keys from the prior-next key list MAY be held in reserve"*); abandonment by an empty next list (*"no more key events MUST be allowed"*); seals that point from the log to external data; group multi-signature identifiers | **No first-seen** (§5.3): KERI's validators keep the first version of an event they see; this design's fold is a function of the held set. **No unanchored historical validity** (§7): KERI lets a signature on a non-key message reference an older key state without anchoring, and relies on first-seen and propagation; this design has neither, so it needs the anchor. **No weights**: KERI's custodial rotation lists the rotation signers in the new key list at weight zero; this design locates signatures by signer and needs no weights (§10.2). **Stricter validity**: the KERI specification text states no bound on thresholds and no rule against a key in both current and next lists; this design states both (V3–V7). **No delegation and no witnesses** at the floor (§16 Q2, Q3) |
| **did:plc** | a self-certifying genesis whose hash is the identifier; an operation log | did:plc's recovery window (*"a 72hr window during which a higher authority rotation key can 'rewrite' history"*) is measured by the directory server's timestamp. It works only because a trusted total order exists, which this system does not have |
| **Keybase sigchains** | validity by position in the chain: *"old links remain valid even if their signing keys are revoked later"*, and a revoked device *"can no longer sign new links"* | the same rule as §7. Keybase's statements are links in the chain itself, which is what anchoring gives here |
| **Quorum intersection** (Byzantine quorum systems) | two strict-majority quorums of one set intersect | the basis of V3, V4 and §5.4 |
| **Validator slashing protection** (Ethereum EIP-3076) | a signer-side record that refuses to sign two conflicting messages | V12 |
| **X.509 path building** (RFC 4158), SPKI, Matrix cross-signing | — the counter-examples: authority found by search over certificates, which produces non-unique paths, order-dependent verdicts and exponential walks | what §1's three requirements exist to prevent |

## §18 Requirements a check set must satisfy

This proposal states the requirements; the check set itself is written by implementers. **State: authored; not yet
exercised.** A check set for this
extension drives at least:

1. **Permutation invariance.** For a log with forks, escrowed events and late signatures, every arrival order and every
   split into writes yields the same fold state and status.
2. **Each validity rule V1–V11**, failing alone, makes its event contribute nothing and does not make a fork.
3. **F1, F2, F3**, each from a constructed fork, including F1 with the rotation arriving before and after the losing
   branch.
4. **Superseding recovery**: a thief's linear interaction history, an owner rotation from an earlier event, the thief's
   agents absent and the thief's anchors without a historical verdict.
5. **The current verdict refuses** a statement by a withdrawn agent that names an older event.
6. **A wrong identifier**: an entity bound at P's path whose content hash is not P is not P's inception.
7. **The alias set** at a second peer: tokens issued to an agent through its alias are revoked by marker, asserted by `is_revoked`,
   **never by path absence**, after withdrawal, recovery, freeze (only the contested part) and death, each arriving
   by sync.
8. **Re-mint**: a capability minted again after revocation verifies, and has a different hash.
9. **A plain peer** (no extension installed) interoperates with an agent of P.

---

## Document history

- **2026-12-20 — two open questions added, no rule moved.** Q11 (a bare peer key under an algorithm break) and Q12 (the
  next keys' type), from the post-quantum exploration. The successor commitment that register SE-14 proposed as a key
  type is this draft's §10.3 for every key type; Q11 is what §10.3 does not reach.

- **DRAFT 2 — 2026-11-12.** §9 rewritten onto the core's one mint: this extension is the alias source, and its
  minted set (DRAFT 1's M1–M6) is the core's issued record and loss marking, except the freeze rule (A2) and onward
  delegation (A3), which stay. `E0` is authored under the floor format. §12.3 and §12.4 follow: ROLE compiles to
  contributions keyed by principal and fans out nothing.

- **DRAFT 1 — 2026-11-11.** First full draft, from the sketch in the review that returned the identity documents to Draft, an independent implementation review
  of it, and a source check of the literature.

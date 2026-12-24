# PROPOSAL — APP-CONVENTION-CHAT — conversational messaging as an L5 format convention (the proof-point app)

**Status:** DRAFT 5 (2026-12-20, later: the signature grant excludes its listing address, since `p/*` admits the listing at `p/`, §6a.4) · DRAFT 4 (2026-12-20: a holder keeps each entry's signature at its author's pointer, and the read grant reaches it, §6a.3, §6a.4) · DRAFT 3 (2026-12-19: the lobby room, §6a) · DRAFT 2 2026-11-11 · DRAFT 1 2026-07-22
**Target:** `specs/applications/APP-CONVENTION-CHAT.md` (new), governed by `guides/GUIDE-APPLICATION-DEVELOPMENT.md`.
DRAFT 1 named a `CHARTER.md` Members-table row; no such file exists.
**Rests on:** §13 (the Realization section). In short:
- core tree `get` / `put` and `system/signature` `keep`;
- `EXTENSION-SUBSCRIPTION` `subscribe`;
- `EXTENSION-INBOX` `receive` + CONTINUATION, with `EXTENSION-RELAY` Mode S as the fallback;
- `EXTENSION-ROLE` / `EXTENSION-GROUP` for membership authority;
- `APP-CONVENTION-REFERENCE` §2 and `APP-CONVENTION-EMBED` §3;
- `SPECIFICATION-FORMAT` §8.9.

**Term:** head pin — a participant's signed pointer to their latest message in a conversation (§2)
**Term:** membership-op — one signed add or remove in a conversation's roster log (§3, §6)
**Term:** op-log — the append-only set of a conversation's membership-ops; the roster is its fold
**Term:** conversation-scoped — a role grant whose scope is one conversation, at `system/role/{conversation_id_hex}/`
**Term:** live signals — typing, presence, read state and call state: sent over a live connection, never stored (§7a)
**Term:** named conversation — an `open` genesis carrying only `policy` and `title`, so its id is computed from the title alone (§6a.1)
**Term:** lobby room — the named conversation titled `"lobby"`, which a host joins by default (§6a); not `EXTENSION-SIGNALING` §3.2's `lobby` rendezvous mode, which is how peers meet (§6a.1)
**Term:** roster binding — a holder's bindings of every membership-op it holds for a conversation, whatever the actor, at `/{holder}/app/chat/{conversation_id}/roster/` (§6a.3a)
**Rationale (DRAFT 2):** `SYNTHESIS-THE-L5-SOCIAL-PRIMITIVES-ONE-FLOOR-ONE-MISSING-EDGE-FAMILY-AND-WHERE-CHAT-AND-THE-FORUM-SIT` §4.
**Rationale (DRAFT 3):** `EXPLORATION-THE-TWO-LEVEL-INDEX-COORDINATE-TO-WHO-AND-THE-GATHERER-CLOSURE` §2–§5b (the coordinate,
`coordinate → who`, the closure property) and `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`
§6.2.4 (where the source set comes from, for a subject nobody owns).

> **What DRAFT 3 changes, and why.** A person who connects their peers sits in a shared lobby room by default, and
> nothing in DRAFT 2 said how a peer finds that room's id or its members. DRAFT 3 adds §6a and three format points,
> and **invents no operation**:
> 1. **A genesis may name no creator** (§2), so a lobby room's id is computed from its name. Two groups of peers that
>    start apart then find one room when they connect (§6a.1).
> 2. **`open` rests on no grant from `EXTENSION-ROLE`** (§6a.2): every one of its rules is decided from the signed ops.
> 3. **Any holder serves a member's entries, and a reader verifies them against their author** (§6a.3). This answers
>    DRAFT 2's open row, *who carries a message to a member who was offline while its author was too*, for every
>    conversation: any member that holds it. Forwarding is `EXTENSION-SUBSCRIPTION` §8's dissemination tree.
> 4. **The roster binding** (§6a.3a), the one new path: how a newcomer finds members it has never heard of.
> 5. **The boundary is a grant, never a hop count** (§6a.4).

> **What DRAFT 2 changes, and why.**
> 1. **Folds rulings C1–C3 and the signature-path call** from `ARCH-RULINGS-CONNECTIVITY-AND-CHAT-BUILDABILITY`,
>    ruled 2026-07 and never folded: the policy mapping and role names (§6), add-wins with `revokes` (§3, §6), and
>    genesis canonicalization (§2).
> 2. **The message carries its own disposition** (§3). `SPECIFICATION-FORMAT` §8.9 is a landed MUST: *a property
>    governing what a consumer may do with an entity lives on the entity, never on its container*. DRAFT 1 kept
>    *do not republish* only on the conversation. This case produced the rule.
> 3. **References are the reference atom.** `reply_to` and `attachments` are pinned references, as in FEED, not bare
>    hashes (§3).
> 4. **Edits and reactions are not new chat ops.** They are FEED's response edge
>    (`PROPOSAL-APP-CONVENTION-FEED-THE-RESPONSE-EDGE-QUOTE-REPOST-REACTION-AND-EDIT-ARE-ONE-TYPED-REFERENCE`),
>    carried on the message (§3).
> 5. **Typing, presence and read state are live signals, never records** (§7a).
> 6. **The message and the feed entry (FEED F-5)**: the message stays `app/chat/message`, sharing FEED's atoms; unifying is deferred with a trigger (§3.1).
> 7. **Prerequisites restated against today's text** (§11). DRAFT 1's *"already-Active ROLE"* was wrong; ROLE is
>    Draft.
**Provenance:** the operator ask for an "entity-chat example that shows how it all works," designed in
`docs/research/explorations/EXPLORATION-FULL-STACK-DISCOVERY-INFRA-AND-ENTITY-CHAT.md` (the five-layer pipeline)
+ `EXPLORATION-CONNECTIVITY-NAT-WEBRTC-UNIFIED-ARCHITECTURE.md` (the Connect layer). Zero precedent — no chat app
or convention exists anywhere in the ecosystem (surveyed).
**Why this is the right proof point.** A single chat message traverses **all five stack layers** (discover →
resolve → connect → message → render), the **grant/IDENTIFY trust seam**, and **every infra role** — so building
it is the integration test that the whole coherent pattern actually coheres. It is buildable **today** on the
shipping layers (mDNS + registry + INBOX/CONTINUATION + EMBED); only live low-latency P2P is a later upgrade.
**Charter compliance:** defines **format only** (§3 vocabulary + CDDL), **invents no protocol** (delivery,
transport, crypto all deferred to substrate — §5/§8, `[ASK-ARCH]` where a gap exists — §11), has a **valid floor**
(a signed append-only log — §7), **ships conformance vectors** (§10), and is **encoding-agnostic** (self-describing
`content-hash`, never a fixed width — §3).

---

## 1. Anatomy of a conversation `[read first]`

A conversation is a **distributed, append-only, content-addressed message log** — and it maps directly onto the
core's local-view authority model (V7 §1.4), which is what makes it correct without inventing anything:

- **Each participant authors their own messages** into *their own* namespace and is the authority for them
  (`/{author}/app/chat/{conversation_id}/messages/{message_hash}`). No shared-write conversation object exists —
  so there is no consensus/write-contention problem.
- **Each participant caches the others' messages** via the delivery layer (INBOX/RELAY). A participant's *view* of
  the conversation is the **union** of every participant's message entities for that `conversation_id` — complete
  for their own, cached (possibly stale) for others. This is the §1.4 "local view" applied verbatim.
- **The conversation identity is content-addressed and immutable** (§2); membership *evolves* via an append-only
  signed op-log (§6) — the growth hook that makes 1:1 and group **one model**.

Three layers, like SITE's document/embed/compute anatomy:
1. **Identity layer** — the immutable `conversation` genesis + the per-participant signed head pin (§2).
2. **Content layer** — `message` entities (body = an EMBED node), discovered by lazy `.list` + subscription (§4).
3. **Membership layer** — the `membership-op` append-only log; the roster is its fold (§6).

## 2. Conversation identity & the signed head pin `[LOCKED shape]`

The **conversation genesis** is an immutable ECF entity; its `content-hash` **is** the stable `conversation_id`,
forever. **It is hashed as canonical ECF with absent optionals omitted, never null-filled `[MUST; C3]`.** Two
implementations that encode an absent `title` differently mint two conversations. Participants agree on a conversation by agreeing on this hash (the same discipline as SITE's `site-root`).

```cbor
conversation = {                             ; type = app/chat/conversation
  ? "creator":              <peer_id>,       ; V7 §1.5 Base58 peer-id · absent only in a named conversation
  ? "created_at":           uint,            ; ms since epoch (informational; not an ordering authority — §4.3)
  "policy":                 "closed" / "invite" / "open",
  ? "initial_participants": [+ peer_id],     ; the genesis roster (1:1 = exactly 2)
  ? "title":                tstr,
  ? "purpose":              <app/embed node> ; optional rich description, reusing EMBED
}
; content_hash(conversation) == conversation_id  (stable, immutable)
```

**Two shapes `[DRAFT 3]`:**
- **A created conversation** carries `creator`, `created_at` and `initial_participants`, under any policy. This is
  every conversation DRAFT 2 described.
- **A named conversation** carries exactly `policy: "open"` and `title`, with no other field, so two hosts that agree
  on the title agree on the id (§6a.1). Its roster starts empty and grows by self-adds (§6a.2). A genesis with a third
  field is a different conversation with a different id, not a malformed named one.

The **head pin** is each participant's signed pointer, in *their own* namespace, to the latest message they have
authored in the conversation — the sync anchor a catching-up peer reads first:

```cbor
head-pin = {                                 ; type = app/chat/head  (at /{peer}/app/chat/{conversation_id}/head)
  "conversation_id": <content-hash>,
  "latest":          <content-hash>,         ; the participant's most recent message entity
  "updated_at":      uint
}
```
The head pin MUST carry a `system/signature` at the invariant-pointer path (V7 §3.5). A conversation with no head
pins is still valid — a reader falls back to a full `.list` (§4); the pin is an optimization, per the valid-floor
discipline.

## 3. The entity vocabulary & CDDL `[LOCKED shape — the cross-impl contract]`

All hashes are the **self-describing** `content-hash` `(format_code, digest)` (V7 §1.2) — **no fixed width**
(CHARTER discipline 6; the EMBED `hex33` mistake is not repeated).

```cbor
message = {                                  ; type = app/chat/message
  "conversation_id": <content-hash>,         ; binds the message to its conversation
  "author":          <peer_id>,              ; MUST equal the namespace it is authored under
  "body":            <app/embed node>,       ; rich content — the whole point of the L5 format layer
  "sent_at":         uint,                   ; author-clock ms since epoch (best-effort ordering only — §4.3)
  "disposition":     { "republish": "never" / "members" / "any" },
                                             ; REQUIRED (DRAFT 2) — SPECIFICATION-FORMAT §8.9; see below
  ? "reply_to":      <pinned-ref>,           ; APP-CONVENTION-REFERENCE §2 — a prior message (any author)
  ? "response":      { "kind": "edit" / "reaction" / "quote", "target": <pinned-ref> },
                                             ; FEED's response edge (DRAFT 2) — not a chat-specific op
  ? "attachments":   [* any-reference],      ; referenced, never inlined
  ? "prev":          <content-hash>          ; this author's previous message (per-author causal chain)
}
; signed by `author`; signature at system/signature/{hex(content_hash(message))}

membership-op = {                            ; type = app/chat/membership-op  (§6)
  "conversation_id": <content-hash>,
  "op":              "add" / "remove",
  "subject":         <peer_id>,              ; who is added/removed
  "actor":           <peer_id>,              ; who performed it (MUST be authorized per policy — §6)
  "at":              uint,
  ? "revokes":       [+ content-hash],       ; REQUIRED on "remove": the add-op(s) it removes (C2)
  ? "prev":          <content-hash>          ; the actor's previous membership-op (per-actor chain)
}
; signed by `actor`

receipt = {                                  ; type = app/chat/receipt  (OPTIONAL tier)
  "message_ref":     <content-hash>,
  "by":              <peer_id>,
  "kind":            "delivered" / "read",
  "at":              uint
}
; signed by `by`; correlates to the CONTINUATION reply at the sender's reply path
```

**Signature paths, stated once (Part 2 of the rulings).** A `message`, a `membership-op` and a `receipt` each sign at
`system/signature/{hex(content_hash(entity))}`. The `head-pin` is an invariant pointer and signs at its V7 §3.5
invariant-pointer path.

**`disposition` is on the message because the conversation does not travel with it.** A message lifted out of its
conversation, by a gatherer, a mirror or a forward, carries its own answer to *may I republish this?*:
- `never`: nowhere outside the conversation;
- `members`: to the conversation's members only;
- `any`: unrestricted.

A writer sets it from the conversation's policy (`closed` and `invite` default to `never`, `open` to `any`). A reader
that republishes **MUST** honour it. **A message without `disposition` MUST be treated as `never`.** Fail closed: an
absent disposition is the exact failure §8.9 was written about.

**Dispatch keys / paths (convention, per V7 §3.5 "paths are convention"):**
`/{author}/app/chat/{conversation_id}/messages/{message_hash}`,
`/{actor}/app/chat/{conversation_id}/membership/{op_hash}`,
`/{peer}/app/chat/{conversation_id}/head`,
`/{holder}/app/chat/{conversation_id}/roster/{op_hash}` (DRAFT 3, §6a.3a: any actor's op, bound by whoever holds it).

### 3.1 The message and the feed entry (FEED F-5) — the message stays its own type

**The research concluded that the message unifies and the container does not**
(`EXPLORATION-THE-L5-CONTENT-TAXONOMY-AND-THE-FLOOR-THAT-STOPS-THE-EXPLOSION` §5.2; the falsification test §6
against a Matrix room). DRAFT 2 first leaned the other way, because §8.9 and `disposition` answer the one argument
against unifying. **Answering an objection is not a reason to unify.** The test is necessity: does anything fail
while the two are separate? Nothing does (`SYNTHESIS-THE-FEDERATED-DATA-TIER-ONE-EXCHANGE-LOOP-UNDER-EVERY-PRODUCT-AND-WHERE-IT-WAS-DROPPED` §5.4).

> **`app/chat/message` stands.** It shares FEED's atoms (the reference, the embed body, the response edge) and its
> field names, so a host may read both with one renderer by choice. The conversation, the roster, the delivery model
> and the live signals are this convention's.

**Why not unify now:**
- **The containers differ, and the container is what a person uses.** A feed is an author's chronological stream. A
  conversation has a roster, expected delivery and members-only reading, and a missing message is a bug.
- **Unifying costs every feed reader something:** `disposition` on every entry, and a mirror that must refuse some
  entries.

**Deferred, with the trigger that would reopen it:** two hosts ship both chat and feed and report one renderer for
both. The shared field names keep that change a rename.

## 4. Discovery, ordering & history `[the conversation entity holds no message-collection — same as SITE §4.2]`

- **History discovery is lazy `.list` + reactive subscription**, never a downloaded index (SITE §4.2 pattern).
  A participant, for each other participant P, `.list`s `/{P}/app/chat/{conversation_id}/messages/` and
  **subscribes** to that prefix (EXTENSION-SUBSCRIPTION) — new messages pop into the local view; the UI reacts.
  The conversation genesis (§2) deliberately carries **no message list** — messages are found by enumerating each
  participant's namespace, not by a central mutable collection (no write-contention, per §1).
- **The prefix may be read from any peer holding a copy, not only from P (DRAFT 3).** A copy sits at P's own path in
  the holder's local view, and the reader verifies each entry against P's signature (§9), so the holder is trusted for
  nothing. §6a.3 says how a member keeps such copies and serves them on.
- **§4.3 Ordering (the honest floor — ties to the CLOCK non-goal).** There is **no total order** across authors:
  `sent_at` is an *author-clock* wall-clock stamp, and peer clocks are **not synchronized** (`EXTENSION-CLOCK.md`
  makes sync a non-goal). The v1 ordering floor is: **(a)** per-author total order via the `prev` causal chain
  (an author's own messages are strictly ordered); **(b)** cross-author *causal* order where `reply_to` links
  exist; **(c)** `sent_at` as a **display heuristic only**, never a correctness authority. Renderers MUST NOT
  assume `sent_at` gives a consistent global order across authors. *(This is the message-layer instance of the
  W7 Knob-3 clock-skew reality; it is stated once here, generally.)* A stronger causal order (vector clocks per
  `EXTENSION-CLOCK`) is an optional tier, not the floor.

## 5. Delivery — a pointer, not a mechanism `[invents no protocol]`

entity-chat defines **no** delivery machinery. A message is delivered by the shipping stack: the author EXECUTEs
the `message` write toward each other participant with `deliver_to` (the author's reply path) + `deliver_token`
(EXTENSION-INBOX/CONTINUATION); NETWORK reachability-class dispatch pushes it live, or — when a participant is
offline/NAT'd — `dispatch_fallback` stores it at that participant's inbox-relay (RELAY Mode S, resolved via the
registry MX). The recipient polls/receives; a `receipt` may ride back on the CONTINUATION correlation. **All of
this is layer-4 substrate that already ships** — entity-chat only specifies the *entities*, never their transport.

## 6. Membership & the 1:1→group growth path `[the stable-growable core]`

**1:1 and group are one model.** A 1:1 conversation is `initial_participants: [a, b]` with an empty membership-op
log. A group is the same genesis plus an append-only `membership-op` log. The **current roster** = `fold(
initial_participants, membership-op log ordered per §4.3)`. This is why the v1 model **grows into the full feature
set without a rework**: adding groups, invites, and leaves is *filling the op-log*, not changing the entities.

**Authorization is by `policy`, and the authority substrate already exists — `[ASK-ARCH-CHAT-1]` is RESOLVED
(§11): compose `EXTENSION-ROLE` + `EXTENSION-GROUP`; the chat convention invents no authority of its own.** A
membership-op's `actor` is authorized iff it holds the conversation-scoped capability grant the `policy` requires;
those grants come from the existing extensions, not a convention-layer invention:

- **`closed`** — no post-genesis membership authority is granted (pure 1:1 or a fixed group). **No ROLE/GROUP
  needed** — ships immediately.
- **`invite`** — the `add` authority is a **conversation-scoped `EXTENSION-ROLE` grant** (`system/role/{conversation_id}/...`
  — an `admin`/`member` role is a named capability-grant bundle, ROLE §1). The `actor` MUST hold the role-derived
  capability for `add`. `remove` is self-only (leave — needs no grant) **or** admin (holds the remove capability).
  For a full group-identity conversation, **`EXTENSION-GROUP`** supplies the *governance* that mints those grants
  (founder-K-of-N / admin-set / all-members, GROUP §3.2) and the `system/group:add_member`/`remove_member`
  lifecycle — the chat roster is then a projection of `system/group/member` state, or the chat's own op-log with
  GROUP/ROLE supplying authority.
- **`open`** — a broad self-`add` grant (any authenticated peer holds the add-self capability).

A `membership-op` whose `actor` is not authorized under `policy` is **invalid and MUST be ignored** by every
conformant reader (fail-closed) — so a roster fold is deterministic given the same observed op set (the same
convergent-input discipline as revocation, V7 §5.10). The **offline-first floor is preserved**: the op-log is a
signed content-addressed log (§7); ROLE/GROUP supply the *authorization predicate*, not a live-handler dependency —
a conversation is valid and syncable with no group handler online (local-view authority). 

**The policy mapping `[MUST; C1]`:**
- **`closed`**: the roster is frozen at genesis. Membership-ops after genesis are **rejected**, not folded.
- **`invite`**: a current participant may `add`. `remove` is **self (leave)**, or done by a holder of the
  conversation-scoped admin role. A non-participant's op is rejected.
- **`open`**: any peer may **self-add**, and a participant may `add` others. `remove` is **self only**: there is no
  kick in an open conversation.
- **The role names are pinned:** `chat-participant` authorizes `add` under `invite`; `chat-admin` authorizes
  `remove` of others. Both are conversation-scoped `EXTENSION-ROLE` grants at `system/role/{conversation_id_hex}/…`.
  **Role paths use ROLE's lowercase-hex form of the hash; the chat entity fields keep Base58 peer-ids.** These are
  two surfaces with two encodings, stated so that no implementation writes the wrong one.

**The fold `[MUST; C2]`, OR-Set semantics:**
- The roster is the subjects of **authorized add-ops not revoked by any observed authorized remove**.
- A `remove` names the add-ops it revokes in `revokes`, and revokes only those it causally observed.
- An `add` that a `remove` did not observe **survives**: add-wins under concurrency, so nobody is silently removed
  by a race. Re-adding after a remove takes a new add-op that causally follows the remove.
- **Deterministic over any observed op set, whatever the arrival order.** DRAFT 1 claimed this property and did not
  have it.

## 6a. The lobby room — a named open conversation, and how it travels `[DRAFT 3]`

**A person who connects their peers sits in a shared lobby room by default, and may also open named rooms.** The lobby room is
not a new kind of thing. It is an `open` conversation (§6) with a computed id, and each step below rests on a part the
substrate already specifies (§13).

### 6a.1 The coordinate — computed from the name, so peers that start apart find one room

A **named conversation** (§2) carries only `policy: "open"` and `title`, so its id is the hash of those two fields and
**any peer computes it from the name alone**, with nobody to ask.

**Why the id cannot name a creator.** A genesis naming its creator mints one conversation per creator. Two groups of
peers that each start the lobby room while apart then hold two rooms, and when the groups connect the rooms never
merge: each peer reads one id, and the other group's messages name the other. So the id must be a function of what
every peer knows beforehand, and the name is the only such thing.

- **[MUST]** The **lobby room** is the named conversation whose `title` is `"lobby"`. A host joins it by default.
- **A named room is any other named conversation**, and a person or a deployment **MAY** name one. The name is no
  secret and does not bound who is in the room; §6a.4 does.
- **The coordinate is global.** Two peers anywhere compute the same lobby room id. They share messages only if a chain of
  peers forwards between them (§6a.4).

**The same mechanism already decides how strangers meet.** `EXTENSION-SIGNALING` §3.2's `lobby` rendezvous mode is a
hash over an agreed string with a pinned default, `lobby:default`, for the reason above: *"'Per deployment' alone means
two peers pointed at the same open service still never meet."* The two compose and neither needs the other: the
rendezvous mode is how two peers **meet**, admission is whether they **connect** (`EXTENSION-DISCOVERY` §2), and the
lobby room is where connected peers **talk**. The room's title does not follow a pool's `lobby` constant: two hosts
that met through different pools would then sit in different rooms.

### 6a.2 Joining — a self-add, decided by its own signature

A peer joins by authoring a `membership-op` with `op: "add"` and `subject == actor`, in its own namespace (§3).

**Every rule of `open` is decided from the signed ops and their fold, with no grant** (§6, C1): a self-add is valid
because its actor signed it; *a participant may add another* reads participancy from the fold; *remove is self only*
compares two fields of the op. **So `open` rests on no grant from `EXTENSION-ROLE`**, and a host may ship it while ROLE is
Draft. §6's role names serve `invite` and an admin's removal of others.

### 6a.3 Travelling — any holder serves, and a peer in the middle forwards by reading

**Any peer holding a member's entry may serve it, and the reader verifies it against its author.** A message and a
membership-op are signed by their author and named by their hash. A peer that holds a copy binds it at its author's
path, `/{author}/app/chat/{conversation_id}/…`: core §1.4's cached remote data, at the same paths as the author's own.
A reader that gets an entry from any holder checks the signature and §9's author rule, and needs nothing else from
the holder. **This answers *who carries a message to a member who was offline while its author was too*, for every
conversation: any member that holds it**, as `disposition` allows (§6a.4).

**Forwarding is a member following each peer it is connected to.** For each connected peer that grants it the
conversation's read (§6a.4), a member:

1. **catches up:** lists that peer's roster binding (§6a.3a), folds the ops (§6), and for each member X lists
   `/{X}/app/chat/{conversation_id}/messages/` at that peer, fetching what it lacks;
2. **stays current:** subscribes at that peer to `/*/app/chat/{conversation_id}/messages/*` and
   `/*/app/chat/{conversation_id}/membership/*`. One pattern per kind covers every author, including members it has
   not yet heard of (core §5.4: `/*/rest` matches any peer's subtree; `EXTENSION-SUBSCRIPTION` §4.3);
3. **checks each entry it receives (§9) and stores it at its author's path, by create only** (core §6.3's `put` with
   an empty `expected_hash`), and binds each membership-op it stores into its own roster binding. **[MUST]** It keeps the
   entry's signature at the author's own pointer, `/{author}/system/signature/{hex(content_hash(entry))}`, unchanged, in
   its own view (`system/signature` `keep`; `SYSTEM-DATA-EXCHANGE` §2.2: the pointer is rooted at the signer, never
   re-qualified under the holder or the conversation). A holder that serves an entry serves its signature at that path. It does not drop a
   checked message because its author's add has not arrived: the two subscriptions are not ordered with each other
   (`EXTENSION-SUBSCRIPTION` §5.2), and a reader shows only the roster's members (§4) whatever it holds.

Step 3 is `EXTENSION-SUBSCRIPTION` §8.2's intermediate peer: the write fires the local emit, so the member's own
followers receive the entry. **A peer in the middle forwards because it reads, not because it runs a relay.**

**It converges in any topology, cycles included.**
- **Same entries, same room.** The entries form a grow-only set of signed, content-addressed entities, and union
  over them is associative, commutative and idempotent. Peers holding the same entries hold the same room, whatever
  order they met them in and whoever they met them through.
- **A ring settles.** An entry's path is keyed by its own hash and written by create only, so a copy that arrives a
  second time is refused, changes nothing and fires nothing. Each peer writes each entry once:
  `EXTENSION-SUBSCRIPTION` §6.3 property (i), at its floor.

#### 6a.3a The roster binding — how a newcomer finds members it has never heard of

A subscription reports changes, never what was already there, and a conversation's read grant (§6a.4) does not reach
a holder's tree root. So without a binding a newcomer has no way to list the authors a holder holds.

**[MUST]** A peer that grants a conversation's read to another peer binds every membership-op it holds for that
conversation, whatever the actor, at `/{holder}/app/chat/{conversation_id}/roster/{op_hash}`.

- **The bound entity is the actor's own signed op**, so the binding is a `coordinate → who` set that **can omit but
  cannot forge** (`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`
  §6.2.4). A reader folds only ops whose signatures check.
- **Two holders' bindings merge by union**, and a reader may read several.
- **It is never authority.** The roster is the fold of the ops (§6), wherever they were found.
- **It is the floor, not the only road.** A holder that runs `EXTENSION-QUERY` also answers the same question by
  `ref_filter` on the conversation id (`find`, QUERY §5.2), but a reader cannot know a holder runs it, so the binding is what
  every holder offers.

### 6a.4 The boundary — who a peer forwards to is a grant

**Forwarding is a pull, so a conversation reaches exactly as far as its members grant each other read.**
- **The grant.** A holder grants a reader `get` over `/*/app/chat/{conversation_id}/*` and `subscribe` with that
  pattern, **and `get` over `/*/system/signature/*` excluding `/*/system/signature/`**, so the reader can fetch each
  entry's signature where §6a.3 step 3 keeps it, and cannot list them. **[MUST]** A listing is a `get` addressed at the
  prefix with its trailing `/` (core §1.4), and core §5.4's `p/*` matches `p/`: the include alone admits it, and a
  listing there names every signature the holder keeps under that author, in every conversation and outside chat. The
  exclude has no `*`, so it matches the listing address exactly and no signature path below it (core §5.4, *Exact
  match*); a listing there is refused `403`. The reader reaches a signature only by its exact path, which it forms from
  an entry it already holds, and learns only whether the holder holds a signature over a hash the reader names. A resource path under another peer's id names the holder's cached copy (core §6.3, *Peers vs
  resources*). Who gets the grant is each holder's choice, made per peer, and **it is the only place a conversation is
  bounded.**
- **The lobby room's default, which is the demo's bound.** A host grants the lobby room's read to the peers it has admitted
  (`EXTENSION-DISCOVERY` §2: the decision and the grant) and follows the peers it is connected to. The lobby room then
  spans the connected component of admissions: on a LAN, the peers the people there chose to connect. It reaches
  further only along an admission someone made.
- **Why no hop limit.** A hop count is a fact about one copy's route, and a content-addressed entry has one identity
  everywhere. Putting a count on it would make two copies of one message two different entities, and break the dedup
  and the union that make §6a.3 converge. **The bound is on the edge, never on the message.**
- **A host MAY bound what it keeps**, for example the last N messages or the last day. Omission is safe: a reader
  checks what it gets, and union repairs what one holder dropped. Such a host catches up (§6a.3 step 1) by the same
  rule, or it fetches back what it dropped.
- **`disposition` still binds the holder** (§3). A holder serves a `members` or `never` message only to a reader in
  its own fold of the roster. In an `open` conversation anyone may join, so `members` there limits republication and
  confers no confidentiality (§8). A lobby room's messages default to `any`.

### 6a.5 What it costs, and where it stops

**Every member holds every entry its component wrote.** For one coordinate, the room holds the participant set and
the entries together. That is right for a LAN and for any room whose members want its whole history. It is not the
shape of a room the size of the network.

Past that, a reader wants the participant set apart from the entries, with entries fetched on demand:
`[ASK-ARCH-CHAT-2]` and the research line in `EXPLORATION-THE-TWO-LEVEL-INDEX-COORDINATE-TO-WHO-AND-THE-GATHERER-CLOSURE`.
**§6a needs no change for that:** a peer that keeps the roster binding and fetches messages only when read is
reading the same records under a different keep rule.

## 7. Tiers & the floor `[capability adds, never assumed]`

- **Floor (any peer):** a conversation is a **signed, content-addressed, append-only message log** in a tree
  namespace. With *zero* live connectivity it is readable, verifiable, and syncable via store-and-forward —
  **chat is offline-first by construction.** No live peer, no relay, no encryption is required to *have a valid
  conversation*.
- **+ Live delivery:** NETWORK direct / held-socket / (later) NAT-punch — upgrades store-and-forward to real-time.
- **+ Reactive UI:** SUBSCRIPTION — messages stream in.
- **+ Confidentiality:** §8.
- **+ Receipts / read-state:** the optional `receipt` tier.
Each tier **adds**; a peer with fewer tiers is a valid participant, not a degraded one.

## 7a. Live signals — sent while connected, never stored `[DRAFT 2]`

**Typing, presence, *read up to here*, and call state are not records.** They are messages between two running
peers over the connection they already have. They are worth nothing a minute later, and storing them would publish
a person's activity pattern into their tree for anyone with read access. So:
- **a live signal MUST NOT be written to the tree**, and a reader MUST NOT expect to find one there;
- it rides whatever live connection the two peers hold. Its format is between the two ends (a host-to-host
  message, ladder step 5 or 6), and this convention pins no format for it in DRAFT 2;
- the optional `receipt` (§3) is the stored form of *read*, for a conversation that wants the record. It is a
  different thing from a live read signal and both may exist.

**The same layering holds for streams:** what rides a live connection is between its two ends. A stream-setup extension, byte and chunk streams, and voice and video on top are a separate track, not a
prerequisite here.

## 8. Confidentiality & access `[orthogonal — do not conflate]`

**Access control and confidentiality are separate axes.** entity-chat gates *access* and defers *confidentiality*:

- **Access is gated by connectivity + trust**, not encryption: the DISCOVERY grant-prompt + IDENTIFY admission
  decides *who you talk to*; the capability model + `policy` (§6) decide *who may participate/read*. A peer that
  is not admitted and not authorized never receives the messages.
- **Confidentiality is a three-rung ladder, first two available today:**
  1. **Signed, not encrypted** — the **v1 floor** (author signature + content-addressing = authenticity +
     integrity; relay operators can see content, as with any store-and-forward).
  2. **E2E-encrypted via *base* `EXTENSION-ENCRYPTION`** (v1 peer-mode, *available now* — the `message` body is
     encrypted end-to-end; "untrusted intermediaries can't read content"). **No session extension required.**
  3. **Forward-secret via `EXTENSION-ENCRYPTED-SESSION`** (planned; Signal/MLS) — *greater* security (PFS/ratchet),
     an upgrade, **not** a prerequisite.

entity-chat's entities are **encryption-agnostic**: an encrypted `message` is the base-ENCRYPTION envelope
carrying the `app/chat/message` as plaintext; the convention is unchanged whether rung 1, 2, or 3 is in use.

## 9. Security `[gates named with owners — never deferred]`

- **Author-spoofing:** `message.author` MUST equal the namespace it is authored under AND match the signature's
  key (V7 §5.2 target-matching). *(owner: convention + core verify.)*
- **Membership forgery:** a `membership-op` with an unauthorized `actor` is fail-closed-ignored (§6). *(owner:
  the resolved authority model — the `actor` MUST hold the conversation-scoped `EXTENSION-ROLE`/`EXTENSION-GROUP`
  grant `policy` requires; §6, §11 `[ASK-ARCH-CHAT-1]` resolved.)*
- **Replay:** a relayed `message` is replayable within its delivery window — the same non-interactive-freshness
  reality as W7; mitigated by content-addressing (a replayed message is the *same* entity, deduped) + handler
  idempotency. entity-chat needs **no** anti-replay of its own (content-addressing makes a chat message naturally
  idempotent). *(owner: W7 / the substrate; noted, not reinvented.)*
- **Metadata leakage:** with rung-1/2 confidentiality, a relay sees participant peer-ids + timing. Rung-3 and
  relay-opacity narrow it. *(owner: ENCRYPTION family; stated honestly.)*
- **DoS via history:** a reader MUST bound `.list` fan-out (per-namespace page limits) — the SITE §4.1 navigation-
  safety discipline applies. *(owner: convention renderer contract.)*

## 10. Conformance vectors `[REQUIRED before ratification]`

Ships example entities + expected `content-hash`es (the CHARTER discipline-5 gate; the PRIMER meta-rule — not
validated until a cross-impl run exercises it): a genesis `conversation`; a signed `message` with an EMBED body;
a `reply_to` causal pair; a `membership-op` add + the resulting roster fold; an out-of-order-`sent_at` pair
asserting the §4.3 ordering floor (per-author `prev` order holds; cross-author `sent_at` does not); a rung-2
base-ENCRYPTION-wrapped `message` decrypting to the plaintext vector. **The best integration test the whole stack
has:** a real chat exchange between two conformant peers (discover → resolve → connect → message → render).

**The lobby room's checks (DRAFT 3, §6a).** Each is an assertion over tree state two hosts can read, so a second host's
harness can run it against the first:
- **CHAT-LOBBY-ID** — the named conversation `{policy: "open", title: "lobby"}` and its hash, computed by two hosts
  and agreed.
- **CHAT-LOBBY-LINE** — peers A–B–C, where A and C never connect: a message A writes reaches C through B, and C's fold
  of the roster holds A.
- **CHAT-LOBBY-RING** — A–B–C–A, each writing one message: every peer holds all three and wrote each entry once.
- **CHAT-LOBBY-ISLANDS** — two groups each join the lobby room apart, then one admission joins them: every peer of both
  converges to the union, under one id.
- **CHAT-LOBBY-NEWCOMER** — D connects to B only, after the others have spoken: D's catch-up through B's roster
  binding finds every member and message B holds.
- **CHAT-LOBBY-BOUND** — a peer B has not granted the lobby room's read receives nothing from B.
- **CHAT-LOBBY-SIGNED-AT-A-HOLDER** — peers A–B–C, A and C never connecting. C reads A's message from B and verifies it
  under A's key, with the signature fetched from B at `/{A}/system/signature/{hex}`. B then binds an entry at
  `/{A}/app/chat/{conversation_id}/messages/…` naming `author` A that A never signed: C does not show it. Control: the
  same read with B holding A's signature shows A's message. **Listing arm:** C, holding only the lobby grant from B,
  lists `/{A}/system/signature/` and `/{B}/system/signature/` at B: `403`, while `get` of A's signature by its exact
  path still answers. **Mutations:** a reader that shows an entry whose signature it could not fetch (an entry a peer in
  the middle wrote in a member's name is shown); the grant without its exclude (the listings answer).

## 11. Open / deferred + `[ASK-ARCH]`

- **Prerequisites, restated 2026-11-11** (rulings Part 3, against today's text):
  - `APP-CONVENTION-EMBED` is still Draft, so the message body is unpinned until its vectors land.
  - `EXTENSION-ROLE` is still Draft, so the `invite` / admin authority rests on a Draft.
  - The browser leg's WebRTC prerequisite is **met**: `EXTENSION-SIGNALING` §6.5 landed the browser signaling the
    ruling asked for.
- **`[ASK-ARCH-CHAT-1]` — group membership authorization. ✅ RESOLVED (2026-07-22): the substrate exists; no new
  primitive.** The `invite`/admin authority model (§6) composes `EXTENSION-ROLE` (Draft — DRAFT 1 said Active, wrongly)
  (conversation-scoped role = named capability-grant bundle at `system/role/{conversation_id}/...`) + `EXTENSION-GROUP`
  (governance that mints the grants — founder-K-of-N / admin-set / all-members, GROUP §3.2 — and the
  `add_member`/`remove_member` lifecycle). A membership-op is authorized iff its `actor` holds the required
  role-derived capability; fail-closed otherwise (§6). The offline-first log floor is preserved — ROLE/GROUP supply
  the *authorization predicate*, not a live-handler dependency. 1:1 + `closed`/`open` need neither and ship first.
  **What remains is a fold-time convention detail** (pin the exact `policy` → role-grant mapping in a conformance
  vector), not a substrate dependency — so this ASK no longer blocks group chat.
- **`[ASK-ARCH-CHAT-2]` — subscription fan-out at scale.** Subscribing to N participants' prefixes is fine for
  small groups; large groups want an aggregate (RELAY Mode A, deferred). Flag, don't solve. **DRAFT 3 narrows it:**
  §6a.3's pattern makes the count one subscription per connected peer, not per participant, so what remains at scale
  is §6a.5's cost, which is the holding, not the subscribing.
- **The lobby room — RESOLVED in DRAFT 3 (§6a).** How a peer finds its id: it computes it from the name (§6a.1).
  How it finds the members: from any connected holder's roster binding (§6a.3a). Whether `open` may ship while
  `EXTENSION-ROLE` is Draft: yes, it rests on no grant from ROLE (§6a.2).
- **Open (DRAFT 3): does `invite`'s add need a grant from ROLE at all?** C1 pins `chat-participant` as the grant that
  authorizes an `add` under `invite`, but the rule it enforces, *a current participant may add*, is decided by the
  fold alone, as under `open`. If nothing fails without the grant, `invite` rests on ROLE only for an admin's removal
  of others. To be settled when a host builds `invite`.
- **Open/unsolicited delivery ("message anyone") — designed at the substrate (2026-07-24).** "Receive from a
  stranger" is not a chat mechanism; it is an **INBOX open-delivery admission mode** — a published, narrow-scoped
  `deliver_token` into a rate-limited requests quarantine — specified in `PROPOSAL-INBOX-OPEN-DELIVERY-ADMISSION`
  (the delivery-layer twin of the connection node's open admission mode). Chat consumes it via a `chat-requests`
  sub-inbox + accept-to-promote; the convention itself still invents no delivery machinery (§5).
- **Deferred tiers, as of DRAFT 2:**
  - **Edits and reactions are no longer deferred.** They are FEED's response edge, on the message (§3).
  - **Deletes stay absent.** Removal is unpublication (FEED §7.5); an edit whose body says so is a retraction.
  - **Typing and presence are live signals** (§7a), not tiers of the record.
  - **Still deferred:** threads beyond `reply_to`.
- **Forward secrecy** (rung 3) rides `EXTENSION-ENCRYPTED-SESSION` when it lands.

## 13. Realization — what each rule rests on `[DRAFT 2]`

| rule | rests on |
|---|---|
| a message, a membership-op, a head pin | core tree `put` (`ENTITY-CORE-PROTOCOL` §6.2) · `system/signature` `keep` |
| history (§4) | core tree `get` on each participant's `messages/` prefix, which returns a listing (§6.3) · `system/subscription:subscribe` (§3.1) on that prefix |
| delivery (§5) | `system/inbox:receive` (`EXTENSION-INBOX` §3.1) with CONTINUATION's `deliver_to` · offline: `system/relay` `put` / `poll` (`EXTENSION-RELAY` §4, Mode S) |
| membership authority (§6) | `system/role` `assign` / `unassign` (`EXTENSION-ROLE` §4.1) · for a group-identity conversation, `system/group` `add_member` / `remove_member` (`EXTENSION-GROUP` §6.3) |
| reading only what the roster allows | core capability grants (`ENTITY-CORE-PROTOCOL` §6.2); no chat-specific gate |
| bodies and attachments | `APP-CONVENTION-EMBED` §3 · `EXTENSION-CONTENT` `get` for a pointer payload |
| a stranger's first message | `PROPOSAL-INBOX-OPEN-DELIVERY-ADMISSION` (DRAFT) |
| confidentiality, rung 2 | `EXTENSION-ENCRYPTION` §7 (`peer` mode) |
| live signals (§7a) | the live connection the peers hold; no operation and no record |
| keeping history current (§6a.3) | the data-exchange entry point with the connected peers as sources, each answering for every member; the conversation is `shared` (many writers, convergence required) — `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT` §6.0 (the one entry point), §6.5 (the authority class) · who carries a message to a member offline while its author was too: any member holding it (§6a.3) |
| verifying an entry read at a holder (§6a.3, §6a.4) | `system/signature` `keep` at the author's pointer (`ENTITY-CORE-PROTOCOL` §3.5; `SYSTEM-DATA-EXCHANGE` §2.2) · core tree `get` of that exact path at the holder, under `/*/system/signature/*` with the listing address `/*/system/signature/` excluded (§1.4, §5.4) |
| a named conversation's id (§6a.1) | the content hash (`ENTITY-CORE-PROTOCOL` §1.2) of a fixed genesis · no operation |
| joining the lobby room (§6a.2) | core tree `put` · `system/signature` `keep` · the fold (§6), with no grant |
| catching up from a holder (§6a.3 step 1) | core tree `get` on `/{holder}/app/chat/{conversation_id}/roster/` and on each member's `messages/` prefix at the holder, each returning a listing (§6.3) |
| forwarding (§6a.3 steps 2–3) | `system/subscription:subscribe` (§3.1) with the pattern `/*/app/chat/{conversation_id}/messages/*` (core §5.4, SUBSCRIPTION §4.3) · the intermediate peer, SUBSCRIPTION §8.2 · a create-only `put` (core §6.3, `expected_hash`) · SUBSCRIPTION §6.3 (i) |
| the roster binding (§6a.3a) | core tree `put` of the actor's own op at the holder's path · content-store dedup (core §1.7): one entity, two paths |
| the boundary (§6a.4) | core capability grants over `/*/app/chat/{conversation_id}/*` (core §5.4, §6.2; §6.3 *Peers vs resources*) · admission: `EXTENSION-DISCOVERY` §2 |

## 12. Provenance

- Design record: `docs/research/explorations/EXPLORATION-FULL-STACK-DISCOVERY-INFRA-AND-ENTITY-CHAT.md` (§C),
  `EXPLORATION-CONNECTIVITY-NAT-WEBRTC-UNIFIED-ARCHITECTURE.md`.
- Template + discipline: `guides/GUIDE-APPLICATION-DEVELOPMENT.md`, `specs/applications/APP-CONVENTION-SEMANTIC-CONTENT-SITE.md`.
- Substrate deferred to: EXTENSION-INBOX/CONTINUATION/RELAY (delivery), EXTENSION-NETWORK (transport),
  EXTENSION-SUBSCRIPTION (reactive history), APP-CONVENTION-EMBED (message body), EXTENSION-ENCRYPTION /
  -ENCRYPTED-SESSION (confidentiality ladder), EXTENSION-ROLE + EXTENSION-GROUP (membership authorization —
  `[ASK-ARCH-CHAT-1]` resolved, §11).
- Operator decisions folded (2026-07-22): group-capable stable-growable core (1:1 = degenerate group); signed
  floor + optional base-ENCRYPTION + SESSION-later, access gated by connectivity/trust.

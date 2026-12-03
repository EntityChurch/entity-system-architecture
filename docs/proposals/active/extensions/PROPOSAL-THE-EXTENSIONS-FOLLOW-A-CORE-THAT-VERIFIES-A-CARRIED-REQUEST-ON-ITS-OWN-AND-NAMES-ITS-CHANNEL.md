# PROPOSAL — the extensions follow a core that verifies a carried request on its own and names its channel

**Proposes:** the extension companion of core `0.8.3.27`. Three core proposals fold there, and each names homes in
this corpus that it does not edit itself:

- `PROPOSAL-POST-0.8.3.26-A-REQUEST-CARRIED-BY-ANOTHER-IS-VERIFIED-ON-ITS-OWN-AND-THE-CORE-KEEPS-NO-REQUEST-STATE`
  (the **carried-request proposal**): a session may carry a request its peer did not author, verified on its own
  signature, `audience`, capability chain and an `expires_at` its author signed; at-most-once is opt-in per request
  (`once`, core §4.2b); every response is signed and names its request's envelope (core §3.3); the wire wrapper is
  closed (core §3.1); §1.8's mechanism (b) is withdrawn.
- `PROPOSAL-POST-0.8.3.26-THE-SESSION-IS-A-CORE-CONTRACT-AND-THE-SECURE-CHANNEL-UNDER-IT-IS-A-BINDING`
  (the **channel proposal**): core §4.0 states a channel contract, §4.0a registers the bindings `ecs`, `tls13` and
  `plain`, and an address names its binding (§4.0a, `system/transport.channel`, absent meaning `ecs`).
- `PROPOSAL-POST-0.8.3.25-B-WHAT-THE-SESSION-FOLD-LEFT-OPEN` (the **close-out**): its §3 extension reconciliation,
  and the rulings whose rule is restated in this corpus (C-2, C-3, B-2, B-7).

This document does two different things and keeps them apart. **Part I** corrects every sentence in `specs/`,
`guides/` and the register that states a core fact which is false at `0.8.3.27`, and lands what the channel
proposal ruled and implementations built; it folds with the core. **Part II** is the extension redesign the carried-request
proposal hands to this companion, written from
`EXPLORATION-WHAT-THE-INBOX-THE-RELAY-AND-THE-CONTINUATION-ARE-FOR-AFTER-THE-SESSION` §5: what INBOX and RELAY are for
once the core executes a carried request itself. Part II is a DRAFT for implementations to build.

**Status:** DRAFT 0, 2026-10-16 — **a partial fold; this proposal stays active until Part II folds.** **Part I is FOLDED** with core `0.8.3.27`: `EXTENSION-RELAY` 1.7,
`EXTENSION-INBOX` 5.11, `EXTENSION-NETWORK` 1.18, `EXTENSION-ENCRYPTION` 1.3, `EXTENSION-CONTINUATION` 1.28,
`SDK-OPERATIONS` 1.15, `guides/GUIDE-MULTISIG.md`, the roadmaps and the design register. **Part II is NOT
folded, and nothing in it is built by any implementation yet:** RELAY's terminal hop forwarding the request,
INBOX dropping carried admission, the inbox-relay declaration losing `inbox` and `carried_horizon_ms`, live `http` as
a carried request, `nonce_required` renamed, NETWORK §6.6 made session-lived, the sealed round trip, and the
continuation items. **Until Part II folds, the landed text is RELAY 1.7 and INBOX 5.11 as Part I leaves them**:
the relay-authored `receive` terminal hop and carried admission stand, consistent with the core and no longer
justified by it.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Depends:** `ENTITY-CORE-PROTOCOL.md` `0.8.3.27` §1.8, §3.1, §3.2, §3.3, §3.13, §4.0, §4.0a, §4.2a, §4.2b,
§5.2, §6.2, §6.8 · the three core proposals above.
**Audience**: implementers of RELAY, INBOX, NETWORK, ENCRYPTION and CONTINUATION, the SDK, and the conformance tier.

**Requirement:**
1. No landed extension, SDK or guide text states a core rule that core `0.8.3.27` no longer has.
2. Each extension does one job (the exploration's §1): INBOX receives and keeps what is delivered; RELAY moves opaque
   signed things; CONTINUATION decides what runs when a result arrives; ENCRYPTION seals one statement. **None of
   them decides what runs under whose authority, because the core now does** (Part II).
3. A binding is named wherever an address is published.

**Origin:** the three core proposals' extension tables (carried-request §8, channel §6, close-out §3 and §4), and
the exploration named above.
**Layer:** extension, SDK and guide text; the design register.
**Overturns (Part II, when it folds):** `EXTENSION-RELAY` 1.6 §3.1.1's relay-authored terminal hop and §3.5's
`inbox` / `carried_horizon_ms`; `EXTENSION-INBOX` 5.10 §2.4 and §3.2a. **Part I overturns nothing ruled**: it
removes statements the core retracted.
**State:** Part II removes `system/inbox/admitted/`, a record of every carried request a peer admitted. It adds none.
**Removes:** `EXTENSION-ENCRYPTED-SESSION` (planned), retired by the channel proposal.

**Term:** extension companion — this document's role: the extension half of a core fold; not a term
**Term:** carried-request proposal — the first core proposal above; not a term
**Term:** carried-request — prose, as in *the carried-request proposal*; not a term
**Term:** core proposals — prose: the three named above; not a term
**Term:** design register — `docs/`'s register of settled design questions, by name; not a term
**Term:** channel proposal — the second core proposal above; not a term
**Term:** close-out — the third core proposal above; not a term
**Term:** terminal hop — `EXTENSION-RELAY` §3.1.1's term
**Term:** carried admission — `EXTENSION-INBOX` §3.2a's term, which Part II retires
**Term:** relayed request — prose: a request a relay carries; not a term
**Term:** sealed round trip — the exploration's §5.5: a sealed request carried by any medium, and its sealed, signed response; not a term
**Term:** outer TLS — the channel proposal's plain English: a TLS connection a binding runs inside as its transport, such as `wss://`; not a term
**Term:** secure binding — the channel proposal's term: a channel binding that provides confidentiality and integrity as well as the floor every binding provides
**Term:** channel binding — the channel proposal's term: a document that provides the core §4.0 contract with one concrete protocol

---

# Part I — FOLDED with core `0.8.3.27`

**The test for Part I** is one question per sentence: *is this true at `0.8.3.27`?* A sentence that is false is
corrected to the core's text and nothing more. A sentence that is still true, even if its reason was the old core,
stays, and Part II asks whether it should.

**Where the false sentences were found.** By subject, not by token, across `specs/`, `guides/`,
the design register and the three roadmaps: `not_session_author`; *"a session carries only"*; *"authored by the
session's peer"*; carried admission; `carried_horizon_ms`; `envelope_hash`; `EXTENSION-ENCRYPTED-SESSION`; *"no
plaintext mode"*, *"nothing crosses in the clear"*, *"every connection is … encrypted"*; Noise as the channel;
`nonce_required`; mechanism (b) and key-discarding; an empty `included`; an unsigned response; `request` on a
response; `request_expired`; `once`; every citation of core `0.8.3.2x`; the `Depends` floors of the five extensions
named; `system/connection` status; a handler that declares no scope.

## §1 `EXTENSION-RELAY` 1.6 → 1.7

| site | was | now |
|---|---|---|
| header `Depends` | `ENTITY-CORE-PROTOCOL.md (v7.40+)` | `ENTITY-CORE-PROTOCOL.md (0.8.3.27+)` |
| header, *Extension points consumed* | *"the terminal hop's delivery, and the only path by which a relayed request is executed"* | *"the terminal hop's delivery, and the path by which a request this extension relays or holds is executed"* |
| §3.1, the deadline | *"the `expires_at` of the `system/inbox/carried` entity its author signs"* | *"the `expires_at` its author signs inside the inner envelope …: the carried EXECUTE's own, which every request that leaves its author's session carries (`ENTITY-CORE-PROTOCOL.md` §3.2, §4.2a) `[v1.7]`, and the `system/inbox/carried` entity's"* |
| §3.1.1, after the terminal-hop bullet | *"A session carries only frames its authenticated peer authored … is refused `401 not_session_author`. The originator's request therefore crosses the last hop as content …"* | *"The core verifies a request its session's peer did not author on that request's own signature, `audience`, capability and author-signed `expires_at`, whichever session carries it (`ENTITY-CORE-PROTOCOL.md` §4.2a) `[v1.7]`. This terminal hop does not write the originator's request onto its session to the destination: the request crosses the last hop as content of a request the relay authors, and the destination executes it by carried admission."* |
| §3.1.1 | *"A destination that accepts relayed requests implements … carried admission. One that implements none receives no relayed requests"* | *"A destination that accepts requests relayed by this terminal hop implements … carried admission. One that implements none receives none by it, and is reachable directly."* |
| §6.1, §6.2, §14 | INBOX v5.9, CONTINUATION v1.20, NETWORK *Amdt 10* | v5.11, v1.28, v1.18 (the close-out's stale citations) |
| Document History | — | a v1.7 entry |

**Kept, and why:** §3.2's and §4.2's *"a receiver that executes a polled entry passes its inner envelope to its own
inbox's carried admission"*, §3.5's declaration fields and grant obligation, and §10.1's relayed-delivery row are
RELAY's own rules for the shape it still specifies. None states a core fact. Part II §5 changes them.

## §2 `EXTENSION-INBOX` 5.10 → 5.11

| site | was | now |
|---|---|---|
| header `Depends` | `(v7.8+)` | `(0.8.3.27+)` |
| header, *Used by*, CONTINUATION | *"delivery is how a suspended chain is resumed (§3.3)"* | *"a delivery advances a continuation waiting at its path (§3.3); a suspended chain resumes only by `resume` (`EXTENSION-CONTINUATION.md` §3.7)"* (the close-out §3; one sentence, two homes) |
| header, *Extension points exposed* | *"the one operation that executes a signed request delivered by a party other than its author"* | *"the operation that executes a signed request deposited in an inbox by a party other than its author (…). A request written onto a session by a party other than its author is the core's to verify, not this extension's (`ENTITY-CORE-PROTOCOL.md` §4.2a)."* |
| §2.4 prose | *"A session carries only frames its authenticated peer authored (… §4.2a, 0.8.3.26), so a carried request reaches its audience inside a `receive` …, and is executed only by carried admission"* | *"This type is how one is deposited in an inbox as content: inside a `receive` the carrier authors, executed by carried admission (§3.2a). The carried EXECUTE carries its own `expires_at`, as every request that leaves its author's session does (§3.2, §4.2a) `(v5.11)`."* |
| §3.1, §3.2a lead | *"is executed only by carried admission"*; *"A carried request is executed only here"* | *"A carried request deposited here …"*; *"A carried request deposited in an inbox is executed only here …"* |
| §3.2a step 5 | *"`verify_request` from the address gate on, skipping only the session-authorship step (it does not apply — this is the admission that replaces it)"* | *"verified as the core verifies a carried request: every step of … §5.2's `verify_request` order, its own `expires_at` and, if it carries `once`, §4.2b's at-most-once step included (v5.11). It runs under its own `capability` and never under the depositor's (… §4.2a)."* |

**Why step 5 changed and is not new design.** At `0.8.3.27` the core has no session-authorship step to skip, a
carried request MUST carry its own `expires_at` (core §4.2a), and a carried request runs under its own capability
and nothing else. Step 5 dispatches through the core's `verify_request`, which now does all three; the text says so.
A depositor's request with no `expires_at` of its own was admissible by 5.10 and is refused by the core's structure
step at 5.11, which is the core's change, not this one's.

## §3 `EXTENSION-NETWORK` 1.17 → 1.18

| site | change |
|---|---|
| header `Depends` | core `(v7.9+)` → `(0.8.3.27+)` |
| §6.1 | *"The connection entity status updates to `"closed"`"* → *"The connection entity is removed: a `system/connection` entry lives as long as its session, and none is kept for a session that has ended (`ENTITY-CORE-PROTOCOL.md` §3.13)"* (the close-out's C-2 restated) |
| §6.3 | *"Every connection is one authenticated, encrypted session"* → *"Every connection is one authenticated session over the channel binding its address names: the binding's exchange and both identity proofs run on every connection … (§4.0, §4.0a, §4.6, §4.7)"* |
| §6.5.1 MUST list | new: *"`channel` — OPTIONAL, on the profiles that carry a dial address (`quic`, `tcp`, `websocket`) `(v1.18)`: the channel binding that address uses, `"ecs"`, `"tls13"` or `"plain"`, as `system/transport.channel` names it (§3.13, §4.0a). Absent means `ecs`. A dialer speaks only the binding a profile names, and never falls back to another. `webrtc` carries no address and no `channel`."* |
| §6.5.2, §6.5.2a, §6.5.2b | each profile block gains `channel?: "ecs"` |
| §6.5.2b, after the block | *"The TLS of `wss://` is the transport's, not a channel binding `(v1.18)`. A `websocket` profile's binding runs inside it: `ecs` over `wss://` is the browser's floor, and `plain` over `wss://` is `plain` with an outer TLS, which protects the hop as far as whoever terminates it and nothing beyond (§4.0a). No property of the session rests on the outer TLS."* |
| Document History | a 1.18 entry |

**Why `channel` folds now.** The channel proposal ruled it (its §4.3, *where a dialer reads `channel`*): a binding
has to be named wherever an address is published, or every published address means `ecs`. The field is optional
and absent means today's only behavior, so a 1.17 peer is a conformant 1.18 peer. One implementation's `tcp`
profile type already carries it, `channel,omitempty` with absent meaning `ecs` (observed in that implementation's
source on 2026-10-16).

**Kept:** `nonce_required` (Part II §7) and §6.5.2c, live `http` (Part II §6). §6.5.2c had no conformant definition
at `0.8.3.26` either (the close-out's C-16); Part I does not make that worse, and Part II is its definition.

## §4 `EXTENSION-ENCRYPTION` 1.2 → 1.3

| site | change |
|---|---|
| header `Depends` | core `(v7.40+)` → `(0.8.3.27+)` |
| scope, the sibling paragraph | *"Sibling extension: `EXTENSION-ENCRYPTED-SESSION` (planned) …"* → *"No session-encryption sibling (v1.3). A direct connection's protection is the core's: the session runs over a channel binding, and a secure binding encrypts it (§4.0, §4.0a). This extension protects a statement, statelessly and in one shot, wherever it travels or rests. §20 states the boundary."* |
| scope, *OUT* | *"the core's session provides it on every connection"* → *"the core's secure channel bindings provide it (§4.0, §4.0a, §1.12 P-2). A connection over `plain` has none, and content sealed here stays confidential on it."* |
| §2 | *"The core's session … encrypts every direct connection"* → *"A secure channel binding (§4.0, §4.0a) encrypts a direct connection, and protects link-by-link only; `plain` encrypts nothing"* |
| §7.1 | *"see the future session-encryption extension"* → *"needs a ratcheted exchange, which this extension does not provide and no extension here specifies (§20)"* |
| §13.1 | *"every direct connection is one mutually authenticated, encrypted session, with no plaintext mode"* → *"… one mutually authenticated session over a channel binding, and a secure binding encrypts it … Over `plain` it protects none of them from being read."*; the relay-or-store sentence adds *"or on a `plain` connection"* |
| §13.3 | heading INBOX v5.9 → v5.11; *"per-message freshness/ordering is a session-extension concern (§20)"* → *"freshness is not a stateless single-shot concern. A sealed request is a carried request (v1.3): its `audience` and the `expires_at` its author signed bound it, and it runs at most once only where its author asked with `once` (§4.2a, §4.2b)."* (the carried-request proposal's §8 row) |
| §18 status table | the two *SIBLING EXTENSION SCOPE* rows → *OUT — not specified here*; the direct-connection row cites the secure bindings |
| §20 | rewritten whole as **§20 The boundary: this extension holds no channel state**: there is no sibling; a table of what this extension and a channel binding each protect; what no extension here specifies (a ratcheted exchange, forward secrecy across carried statements, group-PFS), and that an implementation MUST NOT encode ratchet or channel state into this extension's wrappers. §20.1–§20.5 are removed. |
| §21 | the sentence on when `ENCRYPTED-SESSION` opens is removed |

**Why §20 goes now.** The channel proposal retires the planned sibling: channel security is core §4.0 and its
bindings. §20's sub-sections described an extension that will not exist; leaving them is a promise. The one
obligation §20 carried for implementers, *do not put session state in these wrappers*, is kept.

## §5 `EXTENSION-CONTINUATION` 1.27 → 1.28

- **`Depends`** `(v7.33+)` → `(0.8.3.26+)`, the revision whose §5.1, §6.2 and §6.5 rules the text cites (the
  close-out §3). It does not cite anything new at `0.8.3.27`.
- **The header's account of INBOX**: *"delivery is how a suspended chain resumes"* → *"a delivery advances a
  continuation waiting at its path (`EXTENSION-INBOX.md` §3.3); a suspended chain resumes only by `resume` (§3.7)"*.
  §3.7 already rules this; the header contradicted it.

## §6 `SDK-OPERATIONS` 1.14 → 1.15

- **§2.2 step 1**: *"A hybrid post-quantum key exchange opens an encrypted session; nothing crosses in the clear"* →
  *"The channel binding the address names is established: `ecs`, a hybrid post-quantum key exchange and the floor,
  or `tls13`, each of which encrypts the session, or `plain`, which encrypts nothing."*
- **§8.1 step 6 and §11.4 item 2** (the close-out's B-2, restated): *"a handler that declares none receives an empty
  grant"* → *"a compiled handler that declares none receives no grant, and its absence admits nothing; an
  entity-native handler always receives its grant, empty or not (§6.2, §6.8)"*. The builder installs compiled
  handlers, so the first arm is the one it meets.
- Both Document History homes gain a v1.15 entry.

## §7 `guides/GUIDE-MULTISIG.md`

*Idempotency / at-most-once is handler logic, not cap logic* gains, before *What handlers can do*, a paragraph
*What the request can ask for*: the capability stays stateless; an author sends `once: true` with an `expires_at`
to a peer that declares `once_max_ms`; that peer records `(author, request_id)` until the deadline and refuses a
second `409 duplicate_request_id`, and a peer that does not offer it refuses `501 once_unsupported`
(`ENTITY-CORE-PROTOCOL.md` §4.2b). **`once` is the floor; the receipt pattern is the richer form**, for a cached
result, another key or another window, and the two compose. The nonce-cap aside is unchanged: it is about
capabilities, and stays true of them.

## §8 Roadmaps, roster copies and the register

- `ROADMAP-EXTENSIONS`: the five version columns; `ENCRYPTED-SESSION` leaves Stage D's planned list with one line
  saying why, and its Stage E row is removed. `ROADMAP-SDK`: `SDK-OPERATIONS` 1.15. `SYSTEM-ARCHITECTURE.md` §13's
  roster copies follow the headers (ENCRYPTION's copy was two revisions stale).
- The design register: SE-1, SE-3, SE-13 restated as the channel proposal's §6 table says; SE-5, SE-21, SE-29
  answered by the carried-request proposal; SE-30 by the channel proposal; SE-4 and SE-27 restated; SE-7 points
  here; CP-17, CP-17a and VF-1 marked superseded where mechanism (b) is withdrawn; CP-25 narrowed by B-2.

## §9 Read, and not changed

| home | why it stands |
|---|---|
| `EXTENSION-CONTENT` §6.3 `ingest`, Appendix A `hash_mismatch` | **Read for mechanism (b)**, as the carried-request proposal's §8 asks. `ingest` checks every `included` key of an envelope it holds as **content** in `params`, and refuses a mis-keyed one `400 hash_mismatch`: that is the binding mechanism, which is the one that stands. The frame's own `included` is the core's receive boundary and never reaches the handler. |
| `EXTENSION-TREE` Appendix A `put` `hash_mismatch` rows | **Read for mechanism (b).** Both rows are about a submitted entity's own `content_hash` and a CAS race, not an `included` key. |
| `EXTENSION-CONTENT` §4.1's request/response diagrams | Schematic: they omit the request's signature and capability as well as the response's. Not a statement of the response's shape. |
| `EXTENSION-REGISTRY` §3b.0 on `nonce_required` | Names the profile field as it is. Changes with Part II §7. |
| `guides/GUIDE-NETWORKING-MODEL.md`, *terminal delivery to the destination's inbox* | True of RELAY 1.7. Changes with Part II §5. |
| `specs/applications/APP-CONVENTION-SEMANTIC-CONTENT-SITE.md`, `envelope_hash` | An application field over a stored envelope, unrelated to the response's `request`. |
| every other citation of core `0.8.3.26` | Each cites a rule `0.8.3.27` keeps (revocation markers, constraint keys, mints at a caller's request). |

---

# Part II — DRAFT, for implementations to build

**The design rule** is the exploration's §1 table, and the carried-request proposal's rulings settle the two
questions the exploration left open:

- **Q-4 of the carried-request proposal: INBOX keeps no carried admission.** At-most-once is in the core (`once`,
  §4.2b), requested by the author, recorded only for requests that ask. The exploration's §5.2 asked where an
  *admit once* service lives; with `once` in core the answer is *nowhere in the extension layer*, and the
  exploration's four obligations for such a service (a bound, refuse-never-evict, a restart rule, a check) are §4.2b
  items 4, 5 and 7 and its check rows.
- **Q-8: a carrier forwards an envelope as authored.** What INBOX and RELAY store and forward is the envelope, never
  a rebuilt one: a carrier that drops, adds or alters an entry presents a different request, and its answer names
  that one (core §3.3).

## §5 RELAY: the relay is transport

**R-1. The terminal hop forwards the request.** §3.1.1's terminal-hop bullet and the paragraph after it become:

> - **Terminal hop — the relay forwards the request `[MUST, v2.0]`.** The terminal relay writes the inner envelope
>   onto its session to the destination as a frame, byte for byte as it arrived: the envelope is the request
>   (`ENTITY-CORE-PROTOCOL.md` §3.3) and the relay forwards it, never rebuilds it. The destination verifies it as a
>   carried request, on its own signature, `audience`, capability chain and `expires_at` (`ENTITY-CORE-PROTOCOL.md`
>   §4.2a); the relay's session lends it no authority. The relay envelope (`forward-request`) is consumed by the
>   terminal relay and is not delivered onward.
>
> **The destination's response returns to the relay** on the session the request arrived on, signed by the
> destination and naming the envelope it answers (`ENTITY-CORE-PROTOCOL.md` §3.3, §4.2a). The originator receives
> the result by its request's `deliver_to` (§6.2), as in every relayed exchange, and verifies it under the
> destination's identity key. `forward-result` stays the relay's immediate acknowledgement.
>
> **A destination needs neither an inbox nor a grant to the relay to receive a relayed request.**

*Why:* the exploration's §4 (b): the RELAY ≤ 1.5 shape, made conformant by the core. The destination needs no
third permission relationship (§5.1's two stand), and a peer without INBOX receives relayed requests.

**Open (R-5):** whether a relay returns the destination's signed response itself to its caller, so an originator
with no `deliver_to` can be answered through a relay. `forward-result` has no field for it today, and this draft adds
none.

**R-2. A polled Mode S entry is content until its receiver presents it.** §3.2's and §4.2's MUST becomes:

> **A receiver that executes a polled entry presents its inner envelope to its own dispatch, which verifies it as a
> carried request (`ENTITY-CORE-PROTOCOL.md` §4.2a) `[MUST, v2.0]`. An entry is otherwise content.** The store
> neither executes it nor counts executions: an entry polled and presented twice runs twice unless its author sent
> `once` (`ENTITY-CORE-PROTOCOL.md` §4.2b), or its operation is idempotent.

**R-3. The declaration says where mail is held, and nothing about execution.** §3.5's `inbox` and
`carried_horizon_ms` fields, the *Who grants the relay* paragraph and the `carried_horizon_ms` paragraph are
deleted. The declaration is `relays` and `expires_at`, the MX analogue the exploration's §5.3 names.

**R-4. The rest, by subject.** The header's *Extension points consumed* loses INBOX's carried admission; §3.1's
deadline is the carried EXECUTE's `expires_at` alone; §6.1's *Execution is INBOX's* becomes *Execution is the
destination's core*; §6.2 step 2 reads *"Charlie verifies it as a carried request"*; §9's terminal-delivery
sentence places the inner bytes as the frame, not in a `receive`'s `included`; §10.1's relayed-delivery row is
replaced by R-6's rows.

**Version:** `EXTENSION-RELAY` 2.0: a removed field and a changed terminal hop are breaking under
`SPECIFICATION-FORMAT.md` §9.1.

## §6 NETWORK: live `http` is one carried request per POST

> **2026-10-20: moved.** Ruled in `PROPOSAL-THE-CHANNEL-SET-LIVE-HTTP-IS-ONE-SIGNED-REQUEST-PER-POST-AND-A-BINDING-RUNS-INSIDE-EVERY-TRANSPORT` (N-1, and N-2 ruled *delete*). The text below is the history, not the design.

**N-1. §6.5.2c.** The carried-request proposal gives live `http` its definition (its §8 row): **a POST carries one
signed request, which the server verifies as a carried request** (`ENTITY-CORE-PROTOCOL.md` §4.2a): it is not on its
author's session, so it MUST carry `expires_at`, and it runs under its own capability. The response body is the
signed EXECUTE_RESPONSE, naming the request (`ENTITY-CORE-PROTOCOL.md` §3.3). **A POST is not a channel and runs no
session**; HTTPS protects it hop by hop and nothing in the protocol rests on that. The proposed text replaces
§6.5.2c's first paragraph's *"the normal protocol over HTTP"* with that, keeps the body-framing rule, and deletes
§6.5.2c.1's `X-Entity-Session` convention, which threads a session that does not exist. A server-originated request
is not carried on `http`; a peer that needs one is reached by a profile that runs a session, or by `deliver_to`.

## §7 NETWORK: `nonce_required` names the session

> **2026-10-20: moved.** Ruled in `PROPOSAL-THE-CHANNEL-SET-LIVE-HTTP-IS-ONE-SIGNED-REQUEST-PER-POST-AND-A-BINDING-RUNS-INSIDE-EVERY-TRANSPORT` (N-1, and N-2 ruled *delete*). The text below is the history, not the design.

**N-2.** The channel proposal renames it (its §6, for the close-out's B-7): the field names a removed mechanism.
Proposed: **`requires_session: bool`** on every profile (`true` for `quic`, `tcp`, `websocket`, `webrtc`; `false` for
`http`, `http-poll` and the static profiles), meaning *a request reaches this peer by this profile only inside a
session*. The six profile blocks, §6.5.1's MUST list and `EXTENSION-REGISTRY`'s mention change with it. *Open:*
whether the field earns its place at all, since `freshness: "live"` and the profile type already say it.

## §8 NETWORK: the held capability's record follows its session

**N-3. §6.6** (the close-out's C-3: *same rule as C-2; removed, or made session-lived*). **Recommended: removed as a
durable entity.** The record of the capability a peer holds is the peer's own private state, as `system/connection`
now is (core §3.13): written by the peer when it is granted, read at reconnect, never bound in the tree. §6.3's
optimization keeps working from that state. *Why not session-lived:* §6.3 exists to present the held capability on
the **next** session, so a record that dies with its session serves nothing. *Why not durable in the tree:* a tree
write per grant fires subscription and history events on an authentication record, and a record caused by another
peer's `authenticate` outlives the session that caused it, which is what C-2 ruled out. §6.1's *"is NOT deleted on
disconnect"* and `SDK-OPERATIONS` §2.8's restatement change with it.

## §9 INBOX: a mailbox again

**I-1. Carried admission is retired.** §2.4 (`system/inbox/carried`), §3.2a, the `system/inbox/admitted/` record, the
manifest's `put` on it (§3.1), §7.1's three carried-admission rows, §8's record row, §6.2's carried sentence and
§9.1's carried-admission row are deleted. The header's *Owned namespaces* and *Extension points exposed* lose them.

**I-2. A request left in an inbox is content.** §3.1 gains:

> **A request delivered to an inbox is content `[MUST, v6.0]`.** `receive` stores it like any message; the inbox never
> executes it. It runs only when the peer presents it to its own dispatch, which verifies it as a carried request
> (`ENTITY-CORE-PROTOCOL.md` §4.2a): by an installed continuation, by whoever administers the peer, or by an
> application. Presented twice, it runs twice unless its author sent `once` (`ENTITY-CORE-PROTOCOL.md` §4.2b).

**I-3. §1's *"This extension defines transport logic only"*** is then true again, and stands unchanged.

**I-4. INBOX's dispatch of `advance` declares itself a reactive trigger** (the close-out §3:
`EXTENSION-CONTINUATION` §3.1b classifies an advance by a deliverer-declared `reactive_trigger`, and INBOX §3.2 and
§3.3 dispatch one without it, which §3.1b reads as an administrative advance and refuses). **Open, and it blocks the
text: §3.1b does not say where `reactive_trigger` is carried**, and no other document does. That placement is
CONTINUATION's to state first (§11 C-2); INBOX §3.2's pseudocode then sets it.

**Version:** `EXTENSION-INBOX` 6.0 (a removed type and a removed record).

## §10 ENCRYPTION: the sealed round trip

**E-1. §13.3's decryption seam composes with the core.** The exploration's §5.5 steps: the author seals the request
to the recipient's encryption key; any medium carries it; **the recipient unseals it and presents the plaintext
request to its own dispatch, which verifies it as a carried request**; the response is signed by the recipient
(core §3.3) and sealed to the author's encryption key, delivered by `deliver_to`. The proposed §13.3 text states those
four steps in that order and replaces *"re-injects the plaintext inner entity into the receiving handler chain"* for
a request.

**Open, and owed before E-1 can fold:**
- which encryption key a peer publishes for receiving sealed requests, and how it rotates (§4's publication rules are
  the starting point);
- whether a sealed response needs a request-bound key so it cannot be replayed into another exchange. The response's
  `request` (core §3.3) names the envelope it answers, signed by the responder; the open question is narrower than
  it was: whether the seal must also be bound to it;
- the check rows for each step.

## §11 CONTINUATION, and the reconciliation items the close-out left unruled

- **C-1.** §6.1's *"the continuation handler's own grant is restricted to managing continuation entities"* and §3.7's
  account of what `resume` dispatches under are to be reconciled (the close-out §3). §3.7 is the newer, ruled text
  (`resume` dispatches under the resumer's capability); §6.1 is restated against it. *Proposed text owed.*
- **C-2.** §3.1b states where `reactive_trigger` travels (I-4). *Owed.*
- **B-3** (the close-out): S-15's rules 1–3 against `EXTENSION-ROLE`'s assign and derive, `EXTENSION-COMPUTE`'s
  `installation_grant` and `EXTENSION-SUBSCRIPTION`'s delivery tokens; **B-4**: subscription delivery authority;
  **B-8**: S-10's persistence rule against SUBSCRIPTION's and COMPUTE's stored grants. **Not analysed in this
  document.** None is touched by the carried-request or channel proposals, and each needs a read of its extension's
  mint and store sites against the core rule, which this companion has not done. They stay open, named here so that
  they are not lost.

## §12 What a check set must drive (Part II)

| id | requirement | item |
|---|---|---|
| X-1 | A request from A relayed by R to B, which runs no INBOX and grants R nothing, executes at B; B's signed response, naming the request, reaches A through R and verifies under B's key | R-1 |
| X-2 | The same relayed request with no `expires_at` → `400 invalid_request` at B | R-1 |
| X-3 | A relayed request whose inner envelope R altered (an entry dropped or added) → B's answer names the altered envelope, and A discards it; A's request ends `recv_timeout` | R-1, Q-8 |
| X-4 | A Mode S entry polled twice and presented twice runs twice; the same with `once` at a peer that offers it → the second `409 duplicate_request_id` | R-2 |
| X-5 | A request delivered to an inbox by `receive` is stored and not executed | I-2 |
| X-6 | A POST over `http` of one signed request with `expires_at` executes, and its response body is signed and names it; with no `expires_at` → `400 invalid_request` | N-1 |
| X-7 | A sealed request carried by a file, unsealed and presented at its audience, executes; its sealed response verifies under the recipient's key | E-1 |

## §13 Version and fold

Part II folds when two implementations have built R-1, R-2, I-1, I-2 and N-1 and X-1 to X-6 pass between them. N-2,
N-3, E-1 and §11 fold separately when their open questions are answered. **Until then the landed text is Part I's.**

## §14 Amendment 1 (DRAFT 1, 2026-10-17, not folded) — the post-merge review

**Origin:** the post-merge review of the `0.8.3.27` fold (F141), re-read against the landed text; reviewed with the
core amendment `PROPOSAL-POST-0.8.3.28-THE-FOLD-IS-CORRECTED-WHERE-IT-CONTRADICTS-ITSELF` before anything folds. Every
F141 site is in landed Part I text. **Nothing here is ruled.** Core `once` (§4.2b) stays as folded, and Part II's
reliance on it is unchanged.

### §14.1 One `once` sentence that is false as landed

ENCRYPTION §13.3 says a sealed request *"runs at most once only where its author asked with `once`"*. On the INBOX path
§3.2a's admission makes it at most once whether or not it carries `once`. Proposed: *"A sealed request is a carried
request: its `audience` and the `expires_at` its author signed bound it (`ENTITY-CORE-PROTOCOL.md` §4.2a), and it runs
at most once where its author asked with `once` (§4.2b) or where an inbox admits it (`EXTENSION-INBOX.md` §3.2a)."*

### §14.2 F141 — the landed extension text

| id | site | class | amendment |
|---|---|---|---|
| a | NETWORK §6.5.1 | wording | *"(`ENTITY-CORE-PROTOCOL.md` §4.3)"* → *"(§4.0, §4.0a)"* |
| **b** | NETWORK §6.5.2d `webrtc` | **defect** | the profile carries *"bare ECF envelopes"* with no §1.6 framing, so it runs no binding, has no C-0, and no session proof is possible. Core §4.0 already names the road: a reliable ordered WebRTC data channel **is a byte stream a binding runs over**, message boundaries carry no meaning, the receiver reassembles by its binding's lengths (as ECS §6 does for WebSocket); the DTLS beneath is the transport's and authenticates nothing for §4.6. Amendment: the *"Once open, it is ordinary"* bullet says so; §6.5.1's *"`webrtc` carries no address and no `channel`"* → *"carries no address; its `channel` names the binding run over the data channel, absent meaning `ecs`"*. **A wire change for any implementation of the bare form.** |
| c | NETWORK §6.5.2c live `http` | defect, kept deliberately by Part I | its `endpoint` is published with no `channel` (core §4.0a). A status sentence: *"This profile runs no channel binding and is not a session address; its `endpoint` MUST NOT be dialed as one."* **And Part II N-1 (*"a POST is not a channel and runs no session"*) meets core §4.0 *Scope* (*"A connection carries EXECUTEs"*)** — N-1 needs either a core sentence that a lone carried request is not a connection, or a different framing. Open before N-1 folds. |
| **d** | INBOX §3.2a steps 1–2 | open choice | runs signature before `audience`, and answers a lapsed deadline `403 capability_expired`; core §5.2 runs the address gate first and answers `request_expired`. Step 5 claims *"every step of … §5.2's order"* and steps 1–3 pre-empt it. Proposed: step 1 = structure (`400`: no `deliver_to`; the entity's `audience`/`expires_at` differing from the carried EXECUTE's; `audience` ≠ local peer; past `carried_horizon_ms`); step 2 = the entity's signature by the EXECUTE's `author` (`401`); the EXECUTE itself judged in core order, which yields `request_expired`. §7.1 rows and the §9.1 line follow. |
| **e** | INBOX §3.2a steps 3–5 | **defect** | the admission record is written **before** step 5 verifies, so a request refused at step 5 stays recorded and its re-deposit answers `409` — *"admitted"* when it was not. Proposed: 3. verify the carried EXECUTE in core order through operation-existence and, if it carries `once`, §4.2b's step, a refusal writing no record; 4. check-and-insert, one atomic step (`409 duplicate_request_id` if recorded), kept until `expires_at + S`, in place before the handler; 5. run under its own `capability`. |
| f | ENCRYPTION header | wording | *"The core's session secures every direct connection"* → *"A secure channel binding protects a direct connection, link by link (`ENTITY-CORE-PROTOCOL.md` §4.0, §4.0a); over `plain` nothing does;"* |
| g | SDK-OPERATIONS header | wording | *"Depends: `ENTITY-CORE-PROTOCOL.md` (v7.40+)"* → *"(0.8.3.27+)"* |
| §2.6 | INBOX §2.4, RELAY §3.1 | open choice | two signed deadlines, no relation stated. Proposed: the carried entity's `audience` and `expires_at` MUST equal the carried EXECUTE's own, else `400 invalid_request` (§3.2a step 1); RELAY §3.1 cites the EXECUTE's. |

**Not in this amendment:** `EXTENSION-DURABILITY` line 130 cites core §3.2 for *"`(author, request_id)` uniquely
identifies a request"*, a sentence the `0.8.3.27` fold deleted — found during this read, independent of `once`; logged
for DURABILITY's next revision.

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table, 2026-10-16 (L1 `check_permission`, L2
`check_path_permission`, L3/L4 `scope_subset`, across the four dimensions).

**No cell:** no edit in Part I or Part II changes a grant dimension or a scope-matching function. Part I corrects
statements of the core and adds an optional address field; Part II moves where a carried request is verified, and the
core verifies it with the matching functions it already has.

## Amendment log

- **Amendment 1, DRAFT 1, 2026-10-17 (not folded).** §14: the post-merge review's F141 re-read against landed Part I. Core `once` stays as folded; DRAFT 0's holding of the Part II items that rely on it is withdrawn.

- **DRAFT 0, 2026-10-16.** Written from the exploration's §5 and the carried-request proposal's Q-4 and Q-8. Part I
  folded with core `0.8.3.27`; Part II drafted.

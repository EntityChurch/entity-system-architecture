# PROPOSAL — the channel set: live `http` is one signed request per POST, and a binding runs inside every transport

**Proposes:** the extension companion of core
`PROPOSAL-POST-0.8.3.29-B-THE-CHANNEL-IS-A-KNOB-PRICED-NOT-FORBIDDEN-AND-A-REQUEST-CARRIED-ALONE-IS-NOT-A-CONNECTION`
(in `entity-core-protocol`). The core proposal makes the channel a priced choice and gives the core one sentence for a
request with no session. This one defines every transport `EXTENSION-NETWORK` publishes against that core, so that a
deployer can read off what each costs.

**Status:** *2026-11-16: until this question is reopened, live `http` is fenced at every reference implementation: a client does not dial it, and a server answers every POST `501 unsupported_operation`. The landed core runs every session over a byte-stream channel, and the profile does not say how one crosses separate POSTs. When it is reopened, the alternative to weigh first is the one this proposal set aside: the session carried over POSTs as a reconstructed stream, since the connection logic should translate.* **BANKED 2026-10-22, at DRAFT 2**, with its core half `PROPOSAL-POST-0.8.3.29-B-THE-CHANNEL-IS-A-KNOB-PRICED-NOT-FORBIDDEN-AND-A-REQUEST-CARRIED-ALONE-IS-NOT-A-CONNECTION`. Complete and reviewed; no seat builds it and none owes work on it. It comes back when a named deployment needs live HTTP. *DRAFT 2, 2026-10-21:* Answers the three reference builds' reviews of DRAFT 1. **Next:**
reconciled with the reference implementation's reading, then routed for build with the core proposal's
DRAFT 2. Folds with it. **R-7 (RELAY) stays deferred, with a RELAY review of its own.**
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: extension authors, the reference implementations, the conformance anchor.

**Takes over:** N-1 and N-2 of
`PROPOSAL-THE-EXTENSIONS-FOLLOW-A-CORE-THAT-VERIFIES-A-CARRIED-REQUEST-ON-ITS-OWN-AND-NAMES-ITS-CHANNEL` Part II
(§6, §7). They are ruled here, and that proposal's §6 and §7 point here.
**Supersedes, for live `http` only:** N-8 of `PROPOSAL-THE-NETWORK-EXTENSION-IS-POLICY-ABOVE-ONE-AUTHENTICATED-SESSION`
(a session over POST in message classes) and L-12 of `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED`
§6 (a byte stream at offsets), which was dropped without a record when that proposal was superseded. **Neither is
deleted as a design.** A session over HTTP, if a deployment ever needs one, is a transport of its own with its own
name (§2, *What this rules out*), and those two designs are where it starts.

**Origin:** `EXPLORATION-TRANSPORTS-CHANNELS-AND-THE-SECURITY-KNOB-THE-MODEL-HOLDS-AND-THE-TEXT-FORBIDS-WHAT-IT-SHOULD-PRICE`
(K-4 to K-8; its §6 surveys the HTTP-native systems).
**Term:** carried alone — as in *a request carried alone*: an EXECUTE sent by itself, one per exchange, with no binding and no session (CS-4); proposed for the spec, defined in §4.0 *Scope*.
**Term:** runs a session — a transport over which a binding and the §4.1 session run; descriptive, not a term of the spec.
**Term:** proposed text — this proposal's quoted replacement wording; not a term of the spec.
**Read at:** `EXTENSION-NETWORK` 1.18, `EXTENSION-RELAY` 1.8, `EXTENSION-REGISTRY` as of arch `dev` (2026-10-20); core
`0.8.3.29`. **DRAFT 2 re-read at core `0.8.3.30`**; the sections cited are unchanged.

---

## §0 The verdict first

| id | change | home |
|---|---|---|
| **N-1** | live `http` is one signed request per POST, with no session; `X-Entity-Session` is deleted | NETWORK §6.5.2c, §6.5.2c.1, §6.5.1b |
| **N-2** | `nonce_required` is deleted, not renamed | NETWORK §6.5.1 and every profile block; REGISTRY §3b.0 |
| **N-3** | a profile's `channel` names the binding run inside its transport, on every transport that runs a session | NETWORK §6.5.1, §6.5.2d |
| **N-4** | `webrtc` runs a binding inside its data channel | NETWORK §6.5.2d |
| **N-5** | a `plain` or `http` deployment that can have an outer TLS uses it (RECOMMENDED, priced by reference) | NETWORK §6.5.2b, §6.5.2c |
| **N-6** | the transport floor: an implementation that opens sockets dials and serves `tcp` with `ecs` | NETWORK §6.5.2a |
| **R-7** | RELAY's `put_by` is the verified author of the `put`, not the session's peer | RELAY §3.2, §4.3, §10 |

**Versions:** `EXTENSION-NETWORK` 1.18 → **2.0** (a required field and a MUST-agree header are removed);
`EXTENSION-RELAY` 1.8 → **1.9** (on a session the two readings of `put_by` coincide; §4).

## §1 The transport set, on one page

| transport | runs a session? | binding | push to the dialer | what it is for |
|---|---|---|---|---|
| `tcp` | yes | `channel`, absent = `ecs` | yes | the native default; **the transport floor** (N-6) |
| `websocket` | yes | `channel` inside the WebSocket; `wss://`'s TLS is the transport's | yes, incl. to a browser | browsers, and anything behind an HTTP-only edge that passes WebSockets |
| `webrtc` | yes | `channel` inside the data channel; DTLS is the transport's (N-4) | yes | browser to browser, NAT traversal |
| `quic` | yes | `channel` inside a QUIC stream; QUIC's TLS is the transport's | yes | aspirational; no reference implementation |
| `http` | **no** — one request per POST (N-1) | none (core CS-4) | **no** | serverless hosts, proxies, CDNs, `curl`; server-to-server where a socket cannot be held. A stranger's first grant: `system/capability:request` with no `capability` (core CS-6) |
| `http-poll` | no — a fetch | none | no | static publishing; every byte verifies by hash or signed root |

**Every implementation carries `ecs`** (core CS-2). **A native implementation carries `tcp`** (N-6). Everything
else is a deployment's choice, named in its transport set.

## §2 N-1 — live `http` is one signed request per POST

**Proposed text — §6.5.2c's opening paragraph, replaced:**

> **One signed request per POST, with no session `[MUST]`.** A POST carries one EXECUTE, alone
> (`ENTITY-CORE-PROTOCOL.md` §4.0 *Scope*). The server verifies it as a carried request (§4.2a): it MUST carry
> `expires_at` and is refused `400 invalid_request` without one; it runs under its own `capability` and nothing
> else; it carries `audience`, and a request whose `audience` is not this peer is refused as everywhere. The
> response body is the server's signed EXECUTE_RESPONSE naming that request (§3.3), and the client verifies it as it
> verifies every response: a response not signed by the peer it addressed, or not naming the request it sent, is
> discarded. **A POST is not a channel and runs no session.** Nothing is kept between POSTs, and no `connect`
> operation is served over `http`.
>
> **What it holds and what it does not.** Each request holds P-6 to P-11 (`ENTITY-CORE-PROTOCOL.md` §1.12): its
> authority, audience, deadline and, if it asks, `once`; and its response is the server's, for that request. It
> holds none of P-1 to P-5: there is no session, so nothing is confidential and a request may be presented again at
> its `audience` until its `expires_at`, unless it carries `once`. An outer TLS (`https://`) protects each POST as far
> as whoever terminates it, exactly as `ENTITY-CHANNEL-PLAIN` §6 states for `plain`, and no property rests on it.
>
> **Replay, and `once`.** Without `once`, `expires_at` bounds **how long** a request can be presented again at its
> `audience`, **not how many times**. A request carried alone MAY carry `once` with no declaration
> (`ENTITY-CORE-PROTOCOL.md` §4.2b item 7). A server offers it only if it keeps §4.2b's record atomically across every
> instance that serves the profile, and otherwise refuses `501 once_unsupported`. **A deployment that does not offer
> `once` SHOULD NOT serve over `http` an operation whose repetition matters**, and one that serves it accepts its
> repetition for the request's whole lifetime.
>
> **First contact.** A client with no grant from this peer asks for one with `system/capability:request`, carrying
> no `capability` (`ENTITY-CORE-PROTOCOL.md` §3.2), and receives what `authenticate` would deliver to its identity.
> Content the peer publishes needs no grant and is fetched by `http-poll`.
>
> **Server to client.** A POST carries no request from the server. A peer that must receive requests publishes a
> profile that runs a session, or is reached by its request's `deliver_to` (`EXTENSION-INBOX`). A peer reachable only
> by `http` is reachable as a server and never pushed to.

**Kept:** the body-framing rule (bare ECF envelope; HTTP frames it; no §1.6 length prefix), POST-only, and
§6.5.2c.1's status discipline, default path, Content-Type and hex strictness.
**Deleted:** §6.5.2c.1's `X-Entity-Session` bullet and its *"Idle-session eviction"* bullet. They thread a session
that does not exist, and a routing header that sets a peer identity is the defect class R-7 closes.
**Moved:** the `http` profile block, which today sits inside §6.5.2d after the `webrtc` text, returns to §6.5.2c. It
has no `channel` field, and the block says why in one comment (core CS-4).
**§6.5.1b's duplex row for `http`** reads: *one request per POST, no session; the server cannot push; delivery to a
peer reachable only by `http` is a POST to it.*

**Why this design, from the fundamentals.**

- **It already holds every property that does not need a channel.** Authority, audience, deadline and `once` belong
  to the request, and the response is the responder's signature over a named request. The core already verifies a
  request *"on its own signature, `audience`, capability and author-signed `expires_at`, whichever session carries
  it"*. A POST is the degenerate carrier: none.
- **It is what HTTP is for.** It is stateless and composes with proxies, CDNs, `fetch` and serverless hosts, which is
  the profile's whole reason to exist. A session threaded through POSTs needs server state, sticky routing, and a
  reassembly layer to deliver what a WebSocket already does.
- **The field converges on it.** ActivityPub (HTTP Signatures), Matrix server-to-server, ATProto service auth and
  Nostr NIP-98 each sign every request, keep no session, bound replay with a time window, and reach the other side
  by calling its endpoint. **None of them signs responses.** This design does, so it holds more without TLS than they
  hold with it; what it lacks is confidentiality, which an outer TLS supplies hop by hop (the exploration's §6).
- **It removes a defect class rather than patching it.** A session identity carried in a routing header is an
  identity nobody signed.

**What this rules out.** A session over HTTP is not `http`. If a deployment needs `ecs` across a path where neither
TCP nor WebSockets reach, that is **a transport** (core §4.0: *"another transport that provides one (`EXTENSION-NETWORK`
defines each)"*) with its own name and its own profile, and the two designs this proposal supersedes for `http` are
where it starts. The field's evidence is that this is a last resort: Tor's `meek` is the one system that tunnels a
session over HTTP polling, for censorship circumvention.

**Consequences for a built peer.** A reference build that runs a handshake over POST and keys a peer identity off
`X-Entity-Session` loses both by construction: there is no session to attribute from, every request carries
`expires_at`, and every response is verified. A check row that delivers a server-originated notification over `http`
(a subscription delivered down a POST) changes to `deliver_to` or to a session profile. **That row is a design
consequence, not a defect.**

## §3 N-2 — `nonce_required` is deleted

Part II §7 proposed renaming it `requires_session` and asked whether it earns its place. **It does not.** Whether a
profile runs a session is a fact about its transport, stated once in that transport's section (§1's table). A
per-profile boolean is a second statement of the same fact, and **a second statement is how a rule drifts**: the
field already names a mechanism the core removed (the nonce). A profile whose `transport_type` and the field
disagree would have no answer, so the field can only be redundant or wrong.

**Proposed:** delete `nonce_required` from §6.5.1's type, its MUST list, and the six profile blocks; delete
`EXTENSION-REGISTRY` §3b.0's mention. A decoder MUST ignore it if present (core §2.10: an unknown field is ignored).

## §4 R-7 — RELAY's `put_by` is the verified author of the `put`

**Today** (`EXTENSION-RELAY` §3.2): *"`put_by` MUST equal the authenticated session/connection peer … Using the
session/connection peer (not the wire-EXECUTE author) is what makes `put_by` mean placement: on a cross-peer
dispatch the two differ, and placement is the connecting peer."*

**This overturns that ruling, and says so.** The reason given was true before core `0.8.3.27`, when a session's peer
lent its authority to what it carried. **Since `0.8.3.27` a carried request runs under its own `capability` and
nothing else** (core §4.2a): the carrier exercises no authority over a `put` it carries, so recording the carrier as
the placer records a party that decided nothing. Over `plain`, that party is whoever is on the path. With no session
(N-1) there is no session peer at all.

**Proposed text — §3.2's paragraph, replaced:**

> **`put_by` is placement-identity, not authorship of the entry.** `put_by` MUST equal the verified `author` of the
> `put` EXECUTE — the identity whose capability authorized this placement. The relay sets or verifies it from that
> request and refuses a mismatch (`put_by_mismatch`, `400`, §4.3). On a session, a `put` sent by the session's peer
> has that peer as its author, so nothing changes there; a `put` carried by another, or posted alone over `http`, is
> placed by its author. It is **NOT** a claim about the entry's author: that is whoever signed the inner envelope,
> which the relay cannot read, and a poller derives it from that signature, never from `put_by`. (In §6.2.1's
> fallback the forwarding relay authors the `put` on the origin's behalf, so `put_by` is the relay, and authorship
> of the entry remains the origin's.)

§4.3's row and §10's conformance bullet read *"the verified author of the `put`"* in place of *"authenticated
session/connection peer"*. **The general rule, for every extension:** attribution reads a signed fact, never the
carrier.

## §5 N-3, N-4 — a binding runs inside every transport that runs a session

**N-3. Proposed text — §6.5.1, the `channel` bullet, replaced:**

> - `channel` — **OPTIONAL**, on every profile whose transport runs a session (`tcp`, `websocket`, `quic`,
>   `webrtc`): the channel binding run **inside** that transport, `"ecs"`, `"tls13"` or `"plain"`
>   (`ENTITY-CORE-PROTOCOL.md` §3.13, §4.0a). **Absent means `ecs`.** A transport's own security — `wss://`, QUIC's
>   TLS, WebRTC's DTLS — is beneath the binding and is never a binding. A dialer speaks only the binding a profile
>   names. `http` and `http-poll` run no session and carry no `channel`. A textual address form a tool accepts
>   (`tls13://host:port`, `plain+wss://…`) is that tool's convention; the profile's fields are the protocol's.

This closes the gap where `plain` over `wss://` was described (§6.5.2b) and no seat could dial it: the profile says
`transport_type: "websocket"`, `channel: "plain"`, and the dialer opens the WebSocket and runs `plain` inside it.

**N-4. Proposed text — §6.5.2d, *Once open, it is ordinary*, replaced:**

> - **Once open, it runs a binding like any live transport `[MUST]`.** The data channel is reliable and ordered, and
>   it is the transport (`ENTITY-CORE-PROTOCOL.md` §4.0): its messages are concatenated in order, and the binding
>   named by the profile's `channel` (absent = `ecs`) runs inside it. DTLS is the transport's and proves nothing for
>   the session proof (§4.6). The §10 dispatcher, the held capability (§6.6) and session state apply unchanged.

The `webrtc` block gains `channel?`. **This is a wire change** for a peer that sends bare envelopes on the data
channel today.

## §6 N-5, N-6 — the two deployment rules

**N-5.** §6.5.2b and §6.5.2c each gain: *"A deployment of `plain`, or of `http`, that can have an outer TLS
SHOULD use it. It protects each hop as far as whoever terminates it, and no property rests on it
(`ENTITY-CHANNEL-PLAIN` §6)."* That is a deployment recommendation; no row cites it.

**N-6. Proposed text — §6.5.2a, appended:**

> **The transport floor `[MUST]`.** An implementation that can open a TCP connection dials and serves `tcp` with
> `ecs`, so two such implementations always meet (`ENTITY-CORE-PROTOCOL.md` §4.0a's floor, carried to a transport).
> What a deployment publishes stays its own choice. An implementation that serves browsers also serves `websocket`.

*Why a MUST:* a floor binding with no common transport under it guarantees nothing. *Why only for an implementation
that can open a TCP connection:* a browser cannot, and reaches the floor over `websocket` instead.

## §7 What a check set must drive

| row | input → answer | change |
|---|---|---|
| X-1 | `http`: a POST of a signed request with no `expires_at` → `400 invalid_request` | N-1 |
| X-2 | `http`: a signed POST with `expires_at` → executes under its own capability; the body is a signed response naming it | N-1 |
| X-3 | `http`: two POSTs from one client → no state between them; a `X-Entity-Session` header is ignored | N-1 |
| X-4 | `http`: a response altered on the path → the client discards it | N-1 |
| X-5 | `websocket` with `channel: "plain"` → dialed, `plain` inside the WebSocket, recorded | N-3 |
| X-6 | `webrtc` → the named binding runs inside the data channel; bare envelopes → no session | N-4 |
| X-7 | RELAY: a `put` carried by Y and authored by X → `put_by` = X; the existing `put_by_mismatch` row holds | R-7 |
| X-8 | `http`: a POST with `once` at a server that offers it → executes, and the same POST again → `409 duplicate_request_id`; at one that does not → `501 once_unsupported`, signed | N-1 |
| X-9 | `http`: a client holding nothing → `system/capability:request` with no `capability` → a token naming it; its next POST presents that token and is authorized as a session stranger's would be | N-1 |

## §8 Not in this proposal, and where it is

- **The core half** (classical `tls13`, the floor per implementation, the dialer's opt-in, the *request carried
  alone* sentence, F169): the core proposal named at the top.
- **Stale wording against the channel model** (`nonce_required` outside NETWORK, HELLO and nonce in SIGNALING,
  `EXTENSION-ENCRYPTION`'s *"secures every direct connection"*, NETWORK §14's WebSocket-only browser, NETWORK §6.2's
  *"implicit resumption"*, three guides): one `Spec-Change: hygiene` pass, separately.
- **The design register's live-`http` entry**, which still points at the dropped byte-stream design: fixed with this
  proposal's commit.

## Amendment log

- **DRAFT 1, 2026-10-20.** From the exploration's K-4 to K-8. N-2 is ruled *delete*, not *rename*. R-7 states the
  ruling it overturns.
- **DRAFT 2, 2026-10-21.** From the three reference builds' reviews. **N-1 gains replay pricing and first contact:**
  the window bounds lifetime, not count. `once` needs no declaration on a request carried alone (core CS-7), and is
  offered only with a record every instance shares. A stranger's first grant comes from `system/capability:request`
  (core CS-6). Public content is `http-poll`'s. N-2 to N-6 are unchanged: all three builds agreed, and the one ask
  (`http-poll` in §3.13's `protocol` list) is a core change, made in core DRAFT 2's CS-5. **Supersession note,
  from the reference implementation's review:** live `http` went missing for six revisions because a superseded
  proposal's undelivered design was dropped without a record. This proposal names both designs it supersedes, and
  carries the general rule to the process review.

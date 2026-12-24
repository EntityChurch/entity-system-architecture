# PROPOSAL — the network extension is policy above one authenticated session

> **2026-10-20 — N-8 (live `http` as a session over POST) is superseded for `http` by `PROPOSAL-THE-CHANNEL-SET-LIVE-HTTP-IS-ONE-SIGNED-REQUEST-PER-POST-AND-A-BINDING-RUNS-INSIDE-EVERY-TRANSPORT`.** The design is kept as the starting point for a separate session-over-HTTP transport, if one is ever needed. Its successor L-12 (the byte stream at offsets, `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` §6) was dropped without a record at that proposal's supersession; it is recorded there now.

**Proposes:** `EXTENSION-NETWORK`, `EXTENSION-SIGNALING`, `EXTENSION-RELAY` and `GUIDE-CAPABILITIES` revisions that remove the dial-direction authority model and add in-session capability renewal.
**Status:** DRAFT, revision 3 — 2026-11-25. **Revision 4 — 2026-12-11 (§6): N-16, §9.2's `connect/close` EXECUTE retires; a connection closes by core §4.0 *Close*; for build.** **N-5 is for build now** (§5); the other items are unchanged from revision 2. Revision 3 rebases N-5 onto the core text its companion landed as (`ENTITY-CORE-PROTOCOL` 0.8.3.26): both ends grant by one rule, *floor ∪ the granter's policy entry*, so revision 2's *"no floor"* is withdrawn, and N-5 now says what the responder does with the dialer's grant (§5). Revision 2 (2026-10-06) took the seats' reviews of the core companion's revision 1 (core §8) into the extension layer: the tie-break's bytes, the `http` binding as a message-class transport, KN-4's trigger, the `EXTENSION-ENCRYPTION` boundary, and the extension homes of the core's new threat model and signing rule (§4).
**Target:** `EXTENSION-NETWORK` §1.1, §5.0, §5.4, §6.1, §6.3, §6.5, §6.5.1a, §6.6, §9.2, §10, §10.3 · `EXTENSION-SIGNALING`
§6.5 (b), §7.4, §11.1 · `EXTENSION-RELAY` (forward and response carriage, relay trust) · `EXTENSION-ENCRYPTION`
(scope, §13.1, §20) · `EXTENSION-IDENTITY` §8 · `SDK-IDENTITY-INFRASTRUCTURE` §8.3 · `SYSTEM-ARCHITECTURE.md` ·
`GUIDE-CAPABILITIES` §4a · `GUIDE-IDENTITY-SDK` §7.1 · `GUIDE-MULTISIG` §5 · `GUIDE-REFERENCE-DEPLOYMENT`.
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
(S-1 the session, S-4 both directions, S-5 freshness, S-6 renewal). This proposal is that one's consequences in the
extension layer and lands with it.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: every implementer that dials or serves over these bindings.

> **Amended (2026-10-06), read before building:** N-5, N-8 and N-13 are amended by `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` §6 — the initiator has a floor in both roles; **`http` is a byte-stream binding with offset-addressed bodies, not a message-oriented class** (core revision 3 has one transport class); NETWORK's own "session" is renamed *relationship*. KN-5 and KN-7 are restated there.

---

## §0 What the audit found

The connectivity model ties **authority to which end dialed**. A responder may not call back over the connection it
accepted (core §4.1's leg-3 prohibition), so a peer that needs to call another dials it itself: two handshakes, two
connections, two records that collide in `system/connection/{peer_id}`. To make reverse calls work anyway the corpus
grew four sources of back-direction authority with three lifetimes — core's deferred leg 3, NETWORK §6.6's session
capability, SIGNALING §6.5 (b)'s connection-scoped reciprocal grant (*"the connection-scoped grant wins"*), and
per-flow `deliver_token` — and a gate (§5.0) that opens only when *"the initiator has shown it serves inbound requests
… by sending a `connect:ping` of its own … No other evidence opens the gate"*, which is core handshake semantics
defined in an extension. Every measured implementation runs two connections per pair by default and reuses the inbound one only when the
target has no transport profile.

**Capability refresh does not exist.** `capability:request` cannot outlive the caller's capability; core §4.2 forbids
a new token on reconnect while §6.6 says *"Grants change → mint fresh"* and every measured implementation re-mints; an expired capability
is `403 capability_denied`, so §6.3/§10's *"If the receiver rejects the cap (403), the sender falls back to a full
handshake"* re-handshakes on every scope denial too. §6.3's zero-RTT path sends EXECUTEs on a fresh connection with no
handshake at all, which core §4.2 forbids and which skips negotiation.

**The principle every comparable protocol shares** (QUIC, libp2p, SSH, WebSocket; TLS session tickets, Kerberos
renewal): *authenticate the session once, both identities; then direction of dial is a transport accident, and either
side may open work on the one connection, authorized per request. Credentials are renewed in-band on the live session,
with an expiry signal of their own; reconnect is recovery, not renewal.* Core now has that session (its S-1, S-2,
S-4, S-6). What remains here is to delete what the old model needed and keep what is genuinely policy.

## §1 The changes

| id | change |
|---|---|
| **N-1** | **Scope.** §1.1: NETWORK owns *when and how to reach a peer* — dialing, maintaining, keepalive, the reconnect and fallback ladder, punch, relay fallback, reachability, renewal scheduling. Core owns the session, the handshake and authority. Nothing here defines handshake semantics |
| **N-2** | **One session per peer pair by default.** Dial only when no live session to that peer exists; an accepted session is used for outbound calls exactly like a dialed one (§6.5.1b's *"inbound-connection reuse is an impl-detail optimization"* becomes the rule). Two sessions opened at once: both sides keep the one whose initiator's canonical `system/peer-id` string is lower, compared byte-exact (rev 2 — `EXTENSION-SIGNALING` §6.5's glare order, so the corpus has one ordering; it compares *authenticated* identities, never transport data). On the other, each side stops originating at once and drains it by core §4.0 *Close*: a request still outstanding when the close arrives was not admitted and is resent, same `request_id`, on the kept session — one deterministic answer at both ends |
| **N-3** | **Keepalive (§5.0).** Delete the accepting-end gate and the *"client-style initiator"* protection: core S-4 makes every peer demultiplex, so a ping to a peer that serves nothing is answered `501`, which already counts as liveness. Either end MAY run the loop; the jitter rule stays. §9.2's *"detects connection loss via keepalive failure"* reads *"via keepalive failure or transport failure"* |
| **N-4** | **Delete §6.3 zero-RTT reconnection.** Every connection is a session (core §4.0); sending on a fresh connection without one skips the responder's authentication and the negotiation. Fast reconnect is a property of the session handshake's cost (one round trip and two messages), not an exemption from it |
| **N-5** | **Reverse authority is a grant the other end gave (§6.6, SIGNALING §6.5 (b)).** The capability a peer holds to call the other end is the one that end granted — in the authenticate exchange (core §4.4: **both ends grant floor ∪ the granter's policy entry for that identity**; a peer that serves nothing has an empty floor and grants nothing; *revision 3, replacing revision 2's "no floor"*) or later by `capability:request` — whichever end dialed. §6.6's *"NOT a reverse-delivery cap … fails closed"* for back-direction dispatch is deleted, and **SIGNALING §6.5 (b)'s connection-scoped reciprocal grant, its ledger and its grant-received wait bound are removed**: the authenticate grant is the same thing, delivered in the handshake, identity-bound like every capability |
| **N-6** | **Held capabilities and renewal (§6.1, §6.6).** `held_capability` persists per peer identity. A peer renews a capability that end delivered by handshake or renewal with `connect:renew` before `expires_at` (RECOMMENDED at 80 % of the lifetime), and on `403 capability_expired` for that capability, then retries once. An expired **delegated** link is renewed with its delegator, not here; `403 capability_not_yet_valid` waits; any other `403` is not retried and never triggers a re-handshake. *"A re-dial returns the same cap"* becomes core S-6's rule: the current grant, which MAY be the same unexpired, unrevoked token |
| **N-7** | **§10 outbound dispatch.** Every outbound EXECUTE is signed and carries the held capability whichever session carries it; the pseudocode's step 1 (`return send(connection, execute)` before step 2 attaches the capability) is reordered so no path sends without it. The ladder is otherwise unchanged: live session → dial → `establish_live` → `dispatch_fallback` (RELAY) → queue / `502` |
| **N-8** | **Bindings carry the session (§6.5).** `tcp`, `websocket` (one session message per binary message), `webrtc` (reliable ordered data channel) and `quic` (a stream) carry core §4.0's message stream directly, both directions on it. **`http`** is core §4.0's **message-oriented class** (rev 2). The first POST carries `offer ‖ M1`; its response carries the responder's flight and, when the responder continues, a routing key in `X-Entity-Session` of at least 128 random bits — it authenticates nothing, the AEAD does. Thereafter each body carries session messages with their sequence numbers; the receiver keeps the replay window and **drops** a message that fails to decrypt, repeats or falls below the window, without closing, so an injected or retried POST cannot end the session; a server-originated EXECUTE rides the long-poll response. **Delivery:** each side acknowledges the highest contiguous sequence it has received **inside** its next session message, and retransmits every unacknowledged message **as its identical ciphertext**, never re-encrypted (core §4.0). A long-poll that anyone with the routing key opens therefore steals nothing: a message it consumes is retransmitted until the genuine client acknowledges it under the session. A receiver buffers at most 64 out-of-order messages, and a gap unfilled for 30 s (RECOMMENDED) or a session idle past its stated bound ends the session as truncated — on `http` the empty close can be dropped, so truncation is detected only by that bound. **`http-poll` is not a session** and is unchanged: it carries no EXECUTE, and what it fetches is self-verifying by content hash (core §4.0 *Scope*). §6.5's `nonce_required` profile field (five profiles) is removed with the nonce |
| **N-9** | **RELAY carriage (core S-5).** A forwarded EXECUTE names its destination in its signed `audience`, so a relay cannot redirect it to another peer, and is subject to the destination's freshness and repeat rules, so re-delivery executes it once. Its response is **signed by the destination** — which decides this itself, because the request's author is not the relay session's peer — and names the request by hash; the originator verifies both. A store-and-forward sender (RELAY Mode S, NETWORK §10's queue) sets `expires_at` to the delivery horizon it needs, within the destination's `W_max`, so a delayed request is not stale on arrival |
| **N-11** | **Every other home of the removed nonce and hello fields.** `EXTENSION-ENCRYPTION`'s *"Transport-level frame encryption"* bullet and *"Frame-level"* paragraph (they cite the hello `encryption` field: transport encryption is now the core session's) · `EXTENSION-SIGNALING` §7.4 and its §11.1 conformance row (*"nonce plus identity binding"* → the session proof) · NETWORK §10.3 obligation 3, which cites SIGNALING §7.4's nonce check |
| **N-10** | **`GUIDE-CAPABILITIES` §4a.** *"Establishment symmetry"* and *"a dial-by-address is asymmetric … nothing entitles the server to reach back"* are rewritten: a peer may call another on any session between them when it holds a capability that peer granted; which end dialed confers nothing. A guide change binds implementers as much as a spec change does, and lands with it |

## §2 Version and fold

`EXTENSION-NETWORK`, `EXTENSION-SIGNALING` and `EXTENSION-RELAY` take a minor bump each, landed with the core
companion after implementations report. `GUIDE-CAPABILITIES` is edited in the same fold.

## §3 What the check set must drive

| id | requirement | item |
|---|---|---|
| KN-1 | Peer A connects to B; B calls A on the same session under the grant A delivered in `authenticate`; no second connection is opened | N-2, N-5 |
| KN-2 | Two simultaneous dials between A and B leave exactly one session, the one whose initiator has the lower `peer_id` | N-2 |
| KN-3 | A ping to a peer that serves nothing gets a correlated `501` and counts as liveness | N-3 |
| KN-4 | A call answered `403 capability_expired` is followed by `connect:renew` and one retry, which succeeds; a `403 capability_denied` triggers neither a renewal nor a re-handshake (rev 2: the 80 % timer is a RECOMMENDED schedule and is not driven) | N-6 |
| KN-5 | Over `http`, a server-originated EXECUTE arrives on the long-poll and its response is correlated; an injected garbage POST is dropped and the session survives | N-8 |
| KN-7 | Over `http`: a lost response is retransmitted as the identical ciphertext and delivered once; a long-poll opened with a stolen routing key does not cost the client the message; a 30 s gap ends the session and fails in-flight requests `connection_broken` | N-8 |
| KN-6 | A relay delivering one forwarded EXECUTE twice → the destination executes it once; to a different peer → `400 invalid_request`; a relay-altered response → the originator rejects it | N-9 |

## §4 Revision 2 — the extension homes of the core's threat model, and two boundaries

| id | change |
|---|---|
| **N-12** | **`EXTENSION-ENCRYPTION` states the boundary.** Its out-of-scope bullet (*"Transport-level frame encryption … not yet specified"*), its scope table's row (*"OUT — the core's concern … no mechanism is specified yet"*) and §13.1 (*"Frame-level … selected through V7 §4.5's `encryption` negotiation field"*; *"Frame-level disabled is acceptable when transport is already encrypted (TLS at the transport layer below)"*) are replaced by one statement: **the core session protects every hop, always** (core §1.12 P-1…P-5) — there is no frame-level choice to disable; **this extension protects the object** — an entity encrypted to a recipient stays confidential at rest, through every carrier, and when published — and the two are complements: a relay reads every request it carries unless its content is encrypted here |
| **N-13** | **The planned sibling is renamed for what it is.** `EXTENSION-ENCRYPTION` §20's planned `ENCRYPTED-SESSION` — ratcheting and group sessions between identities, through carriers — becomes **`EXTENSION-END-TO-END-MESSAGING`** (planned), so that "session" names one thing in the corpus, the core's. Its scope, the shared substrate and the MLS lean are unchanged |
| **N-14** | **Every extension sentence that relies on a channel property cites its core row** (core §1.12): NETWORK §6.5.1a D7's *"the handshake … gate[s]"* (P-1); `GUIDE-REFERENCE-DEPLOYMENT`'s *"direct, transport-encrypted link"* (P-2, whatever the punch's own transport adds); RELAY's relay-trust *"worst he can do is drop or delay"* — true only with core S-5, so it cites P-7 and P-8; `SYSTEM-ARCHITECTURE.md`'s ENCRYPTION row *"At-rest and in-transit confidentiality"* reads *"confidentiality of entities at rest and through carriers"* |
| **N-15** | **No signer is handed a bare hash** (core §7.3, rev 2). `SDK-IDENTITY-INFRASTRUCTURE` §8.3 `RequestSignature(constituent_id, request_entity_hash)` and `GUIDE-IDENTITY-SDK` §7.1 `constituent.sign(req.request_entity_hash)` carry the **entity**; the constituent decodes it, recomputes its hash, checks its type and shows what it signs before signing. `EXTENSION-IDENTITY` §8's async gathering and `GUIDE-MULTISIG` §5 state the same, and that the authority-bearing types (a `session-proof`, an EXECUTE, an EXECUTE_RESPONSE, a capability) are never signed on request. *(A compromised coordinator otherwise substitutes the hash of a recovery naming its own key — permanent identity takeover at the moment recovery is used, when the controller is the thing compromised.)* |

**Check rows (rev 2):** KN-8 — every signing operation an extension exposes refuses the four authority-bearing types and
refuses a bare hash (the extension half of core K-16).

## §5 Revision 3 — N-5 against the landed core

**What landed, and where N-5 now stands.** The core companion folded at `ENTITY-CORE-PROTOCOL` 0.8.3.26. Core §4.4:
*"Both ends grant by one rule: floor ∪ the granter's policy entry for that identity. `authenticate` MAY carry `grant`
… A serving peer that dials sends `grant` with at least its floor."* Core §4.2a: *"a request whose `author` is the
session's peer runs under that session's grant on every binding."* The responder's first frame carries its `hello`,
its `system/peer` and its session proof (core §4), so the dialer knows whom it grants before it sends `authenticate`.
**SIGNALING §6.5 (b)'s premise, that the dialer *"cannot"* grant in the handshake because it learns the acceptor only
in the response, is false against that text.** Everything N-5 removes from SIGNALING is a workaround for that premise.

**N-5, restated for build.**

> **N-5a — the dialer's grant is the session's grant in the responder's direction `[MUST]`.** A serving peer that dials
> sends `grant` in `authenticate` (core §4.4), on **every** road it dials by: a direct dial, a pooled or reconnecting
> dial, a punch, a relay's next-hop dial. The capability system has no exempt connection. The responder verifies the
> grant (granter = the peer it authenticated on this session, grantee = itself, the granter's signature) and holds it
> as the authority for requests **it** authors to the dialer on this session (core §4.2a). It is session-scoped: it
> is not written to `system/peer/session/{peer}` and does not outlive the session. A grant that does not verify is
> ignored, and the session proceeds without it.
>
> **N-5b — what it may carry is decided by the granter's policy, never by which end dialed `[MUST]`.** The grant is
> exactly the dialer's assembly for that identity: its floor ∪ its policy entry, advertisement-filtered. **A peer
> reached by dialing it gains no more and no less than the same identity would gain by dialing in.** SIGNALING's
> asymmetric rule (*"a peer reached by dial-by-address must not gain originating authority into the dialer"*, the
> *"Not generic back-direction dispatch"* bullet) is withdrawn: a deployment that wants a dialed peer to have nothing
> gives that identity an entry that grants nothing, in the one policy table.
>
> **N-5c — the dialer serves what it granted `[MUST]`.** A peer that sends `grant` dispatches inbound requests on the
> connections it dialed (core §6.11 (b)). Minting the grant is the visible half; serving it is the half a
> single-implementation run cannot see.

**Why this is safe.** The authority comes from the granter's own policy table, the same entry that governs that
identity when it dials in. Dial direction is a transport accident (§0): it says nothing about trust, and a rule keyed
to it gives two answers for one identity. The floor is the granter's declared posture for any authenticated peer,
and a peer that serves nothing has none. Nothing here lets the responder act beyond what the dialer signed, and each
request it sends is verified against that grant at the dialer like any other (core §5.2).

**What SIGNALING keeps, and what it loses.** Removed: the post-handshake reciprocal frame, its ledger, its resolution
caution, its grant-received wait bound, the rendezvous-key discriminator, and the *"Not generic back-direction
dispatch"* bullet. **Kept, and moved:** the advertisement filter's matching rule (an assembled entry is retained iff
the advertised served scope covers it under the four-axis `scope_subset` relation; an uncovered entry is dropped, not
narrowed). It governs the core §4.4 assembly at both ends and today has no core home. **It stays in SIGNALING,
re-headed as the rule for that assembly, until a core proposal carries it, and the fold of this proposal does not
delete it.**

**Check rows (rev 3).**

| id | requirement | item |
|---|---|---|
| KN-1 | as revision 2, now buildable: B calls A on the same session under the grant A sent in `authenticate`; no second connection | N-5a |
| KN-9 | a serving dialer's `authenticate` carries a grant it signed for the identity it dialed, on every dial road the harness can trigger; a dial with no grant fails the row | N-5a |
| KN-10 | the responder's request within the dialer's grant is served; one outside it is refused `403`; the grant is the dialer's floor ∪ its entry for that identity, the same set that identity receives dialing in | N-5b |

A row that asserts a dialed peer receives **nothing** from a serving dialer asserts the withdrawn rule and is re-taken
as KN-10.

## §6 Revision 4 — 2026-12-11: N-16, a connection closes by core's *Close*

**Origin.** Two kernels, each building core §4.0's closing side, found that `EXTENSION-NETWORK` closes a connection with
an EXECUTE that nothing serves.

**Landed:** `EXTENSION-NETWORK` §9.2 and §4.4's `handle_close` send `EXECUTE system/protocol/connect` `close` with a
`reason`, best effort, and §9.1 gives each reason a subscription behaviour at the responder. Core's
`system/protocol/connect` declares no `close` operation, so a conformant responder answers it `501`, and no
implementation serves one. Core §4.0 *Close* now says how a session ends: stop admitting (`503 session_closing`), answer
what was admitted, send `CLOSE`, and what a received `CLOSE` proves on each binding.

| id | change |
|---|---|
| **N-16** | **§9.2's EXECUTE retires.** NETWORK's `close` (§4.4) closes the session by core §4.0 *Close* and then updates `system/connection/{peer_id}` as it does today; `handle_close` loses its `execute_remote` call, and §9.2's flow diagram and implementation note are replaced by one sentence citing core §4.0. **§9.1's reasons stay as the value NETWORK records locally**, and lose their responder column: the responder is not told a reason, and treats every close as it treats a lost connection today (subscriptions preserved with a timeout). A peer that wants its subscriptions at the other end gone ends them through `EXTENSION-SUBSCRIPTION`'s own cancel before it closes. Ending a subscription is that extension's act, under its authority, and a close message was never authority for it. N-3's sentence (*"via keepalive failure or transport failure"*) reads *"via core §4.0 *Close*, keepalive failure, or transport failure"* |

**Why not declare `close` on `connect` instead.** It would duplicate §4.0's mechanism with a second one that proves less.
An EXECUTE answered `200` says nothing about which requests were admitted, and §4.0's drain does. The one thing the
EXECUTE carried that §4.0 does not, the reason, decided only a subscription deletion, and that is another extension's act.

*Rows.* **NET-CLOSE-1:** NETWORK `close` on a session with one request admitted and unanswered → that request is
answered, then `CLOSE` is sent, and no `system/protocol/connect` `close` EXECUTE is sent.

**NET-CLOSE-1 at the dialing end (2026-12-11, from a kernel's build).** Core §4.0's drain is the closing end's, whichever
end dialed. On a session this peer dialed, requests the other end sends back over it are admitted by the dialer's reader,
and one kernel's dialer-side reader neither refused `503 session_closing` while draining nor counted what it admitted, so
`CLOSE` went out over requests still running. The row as written drives only a closer that was dialed to. **It gains a
second arm:** this peer dials B, B sends a request back over that session and it is admitted, then this peer runs NETWORK
`close` → B's request is answered, a request B sends after the drain began is answered `503 session_closing`, then
`CLOSE` is sent. Each kernel checks its dialer side against this arm.

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table (134 live cells) at (2026-10-05) `2026-10-06` — the
capability scope algebra (L1–L4) across the four grant dimensions.

**No cell:** every item here is connection management, capability delivery or carriage. Who holds which capability
changes; how a held capability's scope is evaluated does not.

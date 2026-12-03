# EXPLORATION — transports, channels and the security knob: the model holds, and the text forbids what it should price

**Status:** EXPLORATION (2026-10-20). A foundation audit of the surface between a peer and the network:
transports, channel bindings, and what a deployer chooses. Nothing here is ruled. §4's positions are
argued from the property register and await proposals (§7).

**The question.** Security in this system is layered. Identity signatures, signed responses, capability
chains, content addressing and sealed objects each hold on their own, and a secure channel adds
confidentiality on top of them. A deployer should be able to turn the channel down — a public peer, an
HTTP-only host, a stack without post-quantum TLS — and know exactly what they gave up. **Does the text
let them, or has it specified whole deployment classes out of existence?**

**Method.** Every claim below is read from landed text: core §1.12, §4.0, §4.0a, the three channel
documents, `EXTENSION-NETWORK` 1.18 §6.5, and the proposals named in §5. The prior studies this rests on
are `EXPLORATION-THE-SESSION-AND-ITS-LAYERS-AUDITED-AGAINST-THE-PROTOCOLS-THAT-ALREADY-SOLVED-THEM`,
`ANALYSIS-CONNECTIVITY-LIBP2P-COMPARATIVE-AUDIT-AND-LANDSCAPE`, the iroh re-read, and
`SYNTHESIS-THE-FOUR-WAY-READ-BAND-BY-BAND-WHICH-LAYER-EACH-SYSTEM-OCCUPIES-AND-WHAT-THE-REGIMES-SAY-WE-ADOPTED`.
§6 adds the HTTP-native systems those studies did not cover.

---

## §0 The short version

1. **The model is right, and it is already the knob.** Core §4.0: *"No guarantee of this protocol rests
   on the binding."* Eight of §1.12's eleven properties hold on every binding. Only confidentiality (P-2),
   stream integrity (P-3) and key isolation (P-5) need a secure one, and §4.0a prices that: *"Over
   `plain`, §1.12's P-2, P-3 and P-5 do not hold … Each end's identity, the declarations, authority and
   responses do not rest on the channel and hold unchanged."*
2. **Four places forbid where they should price.** There is no classical-secure setting (K-1). A peer
   that does not publish `ecs` has no class (K-2). "Never a fallback" has no opt-in (K-3). Live `http`
   has no definition at all (K-4). Outer TLS is already priced correctly (K-6), and that paragraph is the
   model for the rest.
3. **Live `http` has had three designs and no definition.** A session over POST in message classes, a
   byte stream at offsets, and one signed request per POST. The second was dropped when the proposal
   carrying it was superseded, the first is still marked active with a banner pointing at it, and the third is
   active and unbuilt. The design register still records the second as the answer. **The third is the
   one that fits the model** (§4, K-4).
4. **`webrtc` runs no binding** under the text as written (K-5). Identity is attributed from the
   session in one extension where it should come from the signed author (K-7). How a WebSocket address
   names a binding other than `ecs` is unstated (K-8).
5. Everything else is stale wording against the channel model, listed for one hygiene pass (§5).

## §1 The model as written

**Three layers, each holding alone.**

| layer | what it gives | holds on | home |
|---|---|---|---|
| the signed object | who said it, under what authority, for whom, until when; that a response came from the peer asked, for the request sent; at-most-once when asked | **every binding**, and with no session at all | core §3.2, §3.3, §4.2a, §4.2b, §5 (P-6 – P-11) |
| the content address | that bytes are the bytes named | anywhere, including a static file host | core §1.7; `EXTENSION-NETWORK` §6.5.3 |
| the session | each end's identity key, proven over a fresh binding value; the declarations | **every binding** | core §4.6, §4.7 (P-1, P-4) |
| the secure channel | confidentiality, order and no replay within the session, key isolation | `ecs`, `tls13` | core §4.0 C-1 – C-4 (P-2, P-3, P-5) |
| the sealed object | confidentiality from carriers, at rest, when published | wherever the object goes | `EXTENSION-ENCRYPTION` |

**The knob today.** A binding is named by the address, never negotiated (§4.0a). `plain` is
*"never chosen except by name"*, accepted only by the responder's configuration, recorded in both
proofs, and paid for by `expires_at` on every request and signed responses (`ENTITY-CHANNEL-PLAIN` §4).
Its document lists what it is for, and the proposal that introduced it says *"How a deployment uses
it, for debugging, behind a tunnel it trusts for confidentiality, or on a constrained device, is the
deployment's business."* **That is the posture the system wants: explicit, recorded, priced.**

**The invariant that makes the knob safe.** §4.0: *"no core value is a bearer secret (a delivered
token is bound to its grantee), so losing confidentiality never loses authority."* Every relaxation in
§4 is checked against it.

## §2 What a deployer can choose, and what each choice costs

| deployment | binding | P-1 identity | P-2 confidentiality | P-3 stream integrity | P-6 – P-11 | what else |
|---|---|---|---|---|---|---|
| peer to peer over TCP | `ecs` | ✓ | ✓ incl. future quantum | ✓ | ✓ | the floor |
| browser to peer over `wss://` | `ecs` inside the WebSocket | ✓ | ✓ | ✓ | ✓ | the outer TLS is the transport's |
| platform TLS stack with the hybrid group | `tls13` | ✓ | ✓ | ✓ | ✓ | stack must expose the exporter and the group |
| **platform TLS stack without the hybrid group** | **none available** | — | — | — | — | **K-1: only `plain` is left** |
| public peer, debugging, trusted tunnel | `plain` | ✓ (a path party gains *"a seat … and no identity"*) | ✗ | ✗ (replay within `expires_at`) | ✓ | needs a trustworthy clock |
| `plain` inside `wss://` or behind a TLS proxy | `plain` | ✓ | ✗ in the register; hop-protected as far as the terminator | ✗ | ✓ | stated: `ENTITY-CHANNEL-PLAIN` §6 |
| **HTTP-only host, request/response** | **undefined** | — | — | — | — | **K-4** |
| static publisher | none — *"not a connection"* (§4.0 *Scope*) | n/a | ✗ | n/a | content-hash and signed-root verified | the fetch is self-verifying |
| browser to browser | `webrtc` data channel | **K-5** | | | | |

## §3 The corners

**K-1 — there is no classical-secure binding.** `ENTITY-CHANNEL-TLS13` §2: *"no classical-only group is
offered … ends the connection if it is not the hybrid group."* `ENTITY-CHANNEL-ECS` §2: *"There is no
classical-only suite: one that existed would be every downgrade's target."* `ecs` is pure software and any
implementation can carry it, so this does not bind implementations. It binds **deployments that must use
a particular TLS stack** — a vetted or certified module, an older pinned library, an embedded stack —
that runs TLS 1.3 and exposes the exporter but has no `X25519MLKEM768`. Such a deployment has no secure
binding it may use, so the text pushes it to `plain`. *(How many such deployments exist is not measured
here. The argument does not depend on the number.)* **The rule meant to keep deployments strong makes this one weaker.** And
the reason given does not reach a separately named binding: §4.0a already makes a downgrade *"need a
forged address"*, because no bytes are exchanged to choose a binding. The reason is sound **inside**
`ecs`, whose suites are chosen by offer; it does not apply across names.

**K-2 — a peer off the floor has no class.** §4.0a: *"a peer that publishes any address publishes at
least one whose binding is `ecs`. A peer that offers `plain` and not `ecs` is not floor-conformant, and
this document names no class for it."* The floor exists so two conformant peers always share a secure
binding. That is a property of **implementations**, and it holds if every implementation can dial and
serve `ecs`. Requiring every **deployment** to publish `ecs` goes further: it makes a public peer that
chooses to speak only `plain` non-conformant, rather than a peer with a stated reachability cost.

**K-3 — "never a fallback" has no opt-in.** `ENTITY-CHANNEL-PLAIN` §4 rule 2: *"A dialer whose `ecs` or
`tls13` connection fails never redials with `plain`."* As a default this is right: a fallback is
triggered by whoever can break the secure attempt, so an active party chooses the outcome. As an absolute
it removes a deployer's choice to reach a peer that published both, accepting that an active attacker can
force the weaker one.

**K-4 — live `http` has no definition.** `EXTENSION-NETWORK` §6.5.2c still describes a pre-session
protocol: a bare envelope per POST, a server-allocated `X-Entity-Session` header that *"threads V7's
session identity"*, and *"a client re-handshakes on eviction"*. It names no binding and carries no
`channel`, so under §4.0a's absent-means-`ecs` rule its address reads as one it does not serve. Yet
`EXTENSION-NETWORK` §6.3 says *"Every connection is one authenticated session over the channel binding its
address names"*, and §6.5.1a, §6.5.1b and §10 treat `http` as a dial target. The core's own record
(`PROPOSAL-POST-0.8.3.25-B-WHAT-THE-SESSION-FOLD-LEFT-OPEN`, C-16) says so: *"live `http` is a bare
plaintext POST and has no conformant definition … The NETWORK companion writes it."* It has not. §5
traces the three attempts.

**K-5 — `webrtc` runs no binding.** §6.5.2d: *"The channel carries bare ECF envelopes like any live
transport; framing is the data channel's own message boundaries."* Core §4.0 names *"a reliable ordered
WebRTC data channel"* as a transport a binding runs over, with message boundaries carrying no meaning.
The extension text predates that and was found in an amendment that never folded
(`PROPOSAL-THE-EXTENSIONS-FOLLOW-A-CORE-THAT-VERIFIES-A-CARRIED-REQUEST-ON-ITS-OWN-AND-NAMES-ITS-CHANNEL`,
Amendment 1, item b).

**K-6 — outer TLS: not a corner. It is the model done right.** §1.12 forbids any row resting on *"a
TLS connection beneath the binding"*, because a terminator reads the plaintext and a WebPKI certificate
names a host, not a `peer_id`. `ENTITY-CHANNEL-PLAIN` §6 then prices the deployment exactly: *"The outer
TLS gives confidentiality on its hop, as far as whoever terminates it … The terminator therefore stands
exactly where a party on the path stands for bare `plain`."* That is the shape every relaxation in §4
should take: what it gives, what it does not, and who stands where. *(An inventory pass reported this
as a gap. It was false, and was caught by opening the section.)*

**K-7 — an extension attributes from the session where the signed author is the fact.**
`EXTENSION-RELAY` §3.2: *"`put_by` MUST equal the authenticated session/connection peer."* On a session
the two coincide, because the put is a request authored and signed by that peer. With no session (K-4's
resolution) there is no session peer, and the signed author is the only identity there is. The rule
should read the fact that holds everywhere.

**K-8 — a WebSocket address naming another binding has no dial grammar.** `EXTENSION-NETWORK` §6.5.2b:
*"`plain` over `wss://` is `plain` with an outer TLS"*, and the `websocket` profile carries `channel`.
The text does not say how a dialer composes a WebSocket URL with a non-`ecs` binding, and the
reference builds' textual forms (`plain://`, `tls13://`) only compose with TCP. Both ends of the
combination the text describes are unbuildable as written.

## §4 Positions — each argued from the register

**K-1 → a second TLS name, classical, secure.** Register `tls13` under a second name for TLS 1.3 with a
classical group. It provides C-0 – C-5, so it is a secure binding. **It costs exactly one clause of
P-2**: confidentiality against A1's *future quantum computer* (record now, decrypt later). §1.12 splits
P-2's row so a deployment can cite *"P-2 except against a future quantum adversary"*. Named, never
negotiated, so §4.0a's downgrade argument holds unchanged. `ecs` stays post-quantum only: its suites
are chosen by offer, and there the downgrade argument does apply. **Check against the invariant:** a
classical channel loses confidentiality to a future adversary and no authority, because no core value is
a bearer secret.

**K-2 → the floor is per implementation; publishing is posture.** Every implementation dials and serves
`ecs`, so any two conformant implementations can always meet securely. A **deployment** may publish only
other bindings. It is then a named class — *a peer off the floor* — reachable by exactly the dialers that
speak what it publishes, and it says so in its transport set. The floor's purpose survives, because it
was never about a particular deployment.

**K-3 → keep the rule as the default and add one explicit opt-in.** A dialer MAY be configured, per peer
or wholesale, to dial a peer's published `plain` address after its secure addresses fail. The setting is
off by default and is the dialer's own consent, given by configuration, as rule 3 makes publishing the responder's. Both
proofs and the connection record say `plain` as they already must, and the cost is stated: against an
active party, this dialer's sessions with that peer are `plain`. **Nothing silent:** a peer that has not
opted in never ends up on `plain`, so the protocol-level guarantee stands.

**K-4 → live `http` is one signed request per POST, with no session.** This is the third design
(`PROPOSAL-THE-EXTENSIONS-FOLLOW-A-CORE-THAT-VERIFIES-A-CARRIED-REQUEST-ON-ITS-OWN-AND-NAMES-ITS-CHANNEL`
Part II, N-1): *"a POST carries one signed request, which the server verifies as a carried request … it
is not on its author's session, so it MUST carry `expires_at`, and it runs under its own capability. The
response body is the signed EXECUTE_RESPONSE, naming the request … A POST is not a channel and runs no
session; HTTPS protects it hop by hop and nothing in the protocol rests on that."* It is the right one,
for four reasons:

- **It already holds every property that does not need a channel.** Authority, audience, deadline and
  `once` are the request's; the response is the responder's signature over a named request (P-6 – P-11).
  The core already verifies a request *"on its own signature, `audience`, capability and author-signed
  `expires_at`, whichever session carries it"* (§4.2a). A POST is the degenerate carrier: none.
- **It is what HTTP is for.** It is stateless and composes with proxies, CDNs, `fetch`, `curl` and
  serverless hosts — the reason the profile exists (§6.5.2c: *"the browser-and-ecosystem reachability
  that is the `http` profile's entire reason to exist"*). A session threaded through POSTs by a header
  needs server state, sticky routing, and a reassembly layer to deliver what a WebSocket already does.
- **It prices exactly like `plain`, which is how the deployer should read it.** It costs confidentiality
  without outer TLS, replay within `expires_at` for requests without `once`, and server-originated
  requests on this profile. A peer that must receive one publishes a profile that runs a session, or is
  reached through `deliver_to`.
- **It removes the defect class instead of patching it.** A header-threaded session attributes identity
  from a routing token, and that is the shape of K-7.

**What it needs from the core: one sentence.** §4.0 *Scope* says *"A connection carries EXECUTEs"*, and
the amendment recorded the conflict as open. The sentence: *a request carried alone, one per exchange with
no session, is verified as a carried request (§4.2a) and is not a connection.* That extends §4.0 *Scope*'s
existing carve-out for self-verifying fetches to self-verifying requests. **It adds no fourth place where
the core reads whether a binding is secure:** a request with no session is unprotected by §4.2a's
existing predicate. That is the check §4.0 requires of any change to that list.

**What it rules out, deliberately.** A session over HTTP — the byte stream at offsets — is not part of
`http`. If a deployment ever needs `ecs` across an HTTP-only path where WebSockets cannot reach, that
is **a transport** for §4.0's sentence *"another transport that provides one (`EXTENSION-NETWORK`
defines each)"*, with its own name. The design exists (§5) and can be revived on demand. Nothing in
`http` should pretend to be it.

**K-5 → a binding runs inside the data channel.** As over a WebSocket: the data channel is the
transport, `channel` names the binding (absent means `ecs`), and DTLS is the transport's, proving
nothing for §4.6. This is a wire change for the bare-envelope form.

**K-6 → reuse it.** `http` (K-4) gets the same paragraph by reference, and one RECOMMENDED: a `plain`
or `http` deployment that can have an outer TLS uses it. That is a deployment recommendation, and no row
cites it.

**K-7 → attribute from the signed author.** RELAY's `put_by` equals the verified `author` of the `put`
request. On a session that is the session's peer, so nothing changes there. With no session it is still
defined. **The general rule for every extension:** attribution reads a signed fact, never the carrier.

**K-8 → one sentence in NETWORK, by reference.** A profile's `channel` names the binding run inside its
transport, whatever the transport. A tool's textual address forms are its own (§4.0a already says so),
and the profile's fields are the protocol's. The reference builds' prefix forms are conventions and are
not where this is decided.

## §5 How live `http` lost its definition — the design trail

| when | document | design | fate |
|---|---|---|---|
| 2026-10-06 | `PROPOSAL-THE-NETWORK-EXTENSION-IS-POLICY-ABOVE-ONE-AUTHENTICATED-SESSION` N-8 | a session in message classes: first POST carries the offer, long-poll carries the server's direction, sequence numbers, retransmission as identical ciphertext | marked amended by the next row; still `active/`; never built |
| 2026-10-07 | `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` §6, L-12 | a byte stream at explicit offsets (`X-Entity-Offset`, `X-Entity-Ack`), long-poll, idle bound | **superseded 2026-10-12 with *"the rest is not carried forward"*** — dropped with no record |
| at the `0.8.3.27` fold | `PROPOSAL-THE-EXTENSIONS-FOLLOW-A-CORE-THAT-VERIFIES-A-CARRIED-REQUEST-ON-ITS-OWN-AND-NAMES-ITS-CHANNEL` Part II N-1 | one signed request per POST, no session | active; unbuilt; one open core sentence |

The design register's entry still records the second design as the answer. **Three lessons, recorded
for the ratchet** rather than argued here: a supersession that does not carry content forward has to
say where each piece went; a register row citing a superseded proposal is a broken pointer; and a
proposal whose amendment banner points at a dead document is itself stale.

## §6 The landscape — HTTP-native systems

The prior studies covered session protocols (TLS, Noise, WireGuard, libp2p, iroh) and publishing
systems. This pass covers the systems that already carry signed requests over HTTP. Sources are the
primary specifications; each quote is from the document named.

| system | request | replay | response | TLS | server reaches client | session |
|---|---|---|---|---|---|---|
| ActivityPub + HTTP Signatures (Mastodon's profile; RFC 9421) | signed per request: target, host, date, body digest | date window (*"within the past 12 hours"*) | not signed | *"SHOULD use HTTPS"* | POST to the receiver's inbox | none |
| Matrix, server to server | signed per request: *"The request method, target and body are signed"* | none; transaction-id idempotence | *"authenticated by the TLS server certificate"* | **MUST** | PUT to the receiver's endpoint | none |
| Matrix, client to server | bearer access token | — | TLS | recommended | **long-poll** (`/sync`) | token session |
| ATProto service auth | signed short-lived JWT per request: `aud`, `exp` (*"60 seconds is a good token lifetime"*), `lxm`, `jti` | `exp`, optional `jti` | not signed; data self-certifying | *"Only HTTPS should be used"* | WebSocket streams | per request |
| Nostr NIP-98 | signed event per request: URL, method, optional body hash | `created_at` within ~60 s | not specified | not specified | relay WebSockets | none |
| libp2p over HTTP | a peer-id handshake, then a bearer token | — | handshake only | **MUST NOT plaintext**; MITM protection *"through Web PKI"* | none | token |
| IPFS trustless gateway | none | — | **verified by content hash** | not relied on | none | none |

**Convergence.** Four of the five systems that authenticate requests over HTTP authenticate **each request** by the
author's signature, keep **no session**, bound replay by a **time window**, and reach the other side by
**calling its endpoint**. This is N-1's shape: `audience` and `expires_at` are the window, `deliver_to` is
the callback. **When a client has no endpoint, the field uses long-poll or a WebSocket.** Here a peer that
cannot listen polls its inbox with signed requests (`EXTENSION-RELAY` Mode S) or holds a WebSocket session.

**Where this design is ahead of the field.** **None of them signs responses.** Each leans on TLS for the
responder's authenticity (Matrix says so outright) or on self-certifying data. Here every response is
signed and names its request (P-8), on every binding. **So a sessionless `http` holds more without TLS
than any surveyed system holds with it** — what it lacks is confidentiality, which is exactly what K-6's
outer TLS supplies hop by hop.

**A session tunnelled over request/response is a last resort in the field.** Only Tor's `meek` runs an
encrypted byte stream over HTTPS polling, for censorship circumvention, at the cost of server-side
session state. BOSH, which emulates a stream over HTTP, calls an in-band TLS inside it *"NOT
RECOMMENDED"*. libp2p never tunnels its secure channel over HTTP: when a browser needs a session it uses
WebTransport, a real stream. Oblivious HTTP seals each exchange and **rejects** sessions by design. This
is the field's evidence for K-4's last paragraph: `http` is sessionless, and a session over HTTP, if
ever needed, is its own transport.

**Not surveyed:** Solid, Keybase.

## §7 What this becomes

| item | kind | home |
|---|---|---|
| K-4: live `http` per N-1, `X-Entity-Session` deleted, the profile's `channel` absent with a stated reason | proposal (revive Part II N-1, N-2) | `EXTENSION-NETWORK` §6.5.2c, §6.5.1, §10 |
| K-4: the *Scope* sentence for a request carried alone | core proposal | core §4.0 *Scope* |
| K-1: a classical TLS binding name; P-2's row split | core proposal | §4.0a, §1.12, `ENTITY-CHANNEL-TLS13` |
| K-2: the floor per implementation; *a peer off the floor* named | core proposal | §4.0a |
| K-3: the dialer's opt-in | core proposal | `ENTITY-CHANNEL-PLAIN` §4 |
| K-5: a binding inside the data channel | extension proposal | `EXTENSION-NETWORK` §6.5.2d |
| K-6, K-8: a RECOMMENDED for outer TLS, and the profile `channel` sentence | wording | `ENTITY-CHANNEL-PLAIN` §6, `EXTENSION-NETWORK` §6.5.1, §6.5.2c |
| K-7: attribution from the signed author | extension proposal | `EXTENSION-RELAY` §3.2, §4.3 |
| §5's stale wording: `nonce_required`, HELLO and nonce in SIGNALING, ENCRYPTION's *"secures every direct connection"*, NETWORK §14's WebSocket-only browser, guides | hygiene | as listed in the audit's drift map |

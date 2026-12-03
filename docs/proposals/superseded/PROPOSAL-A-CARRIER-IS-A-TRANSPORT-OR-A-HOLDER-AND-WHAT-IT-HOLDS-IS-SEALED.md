# PROPOSAL — a carrier is a transport or a holder, never a speaker, and what it holds is sealed

**Proposes:** revisions to `EXTENSION-RELAY`, `EXTENSION-INBOX`, `EXTENSION-ENCRYPTION`, `EXTENSION-CONTINUATION`,
`EXTENSION-SIGNALING` and `EXTENSION-DISCOVERY`, and amendments to four companion drafts, so that each layer above
the core has one security job, no layer relies on a property another does not provide, and nothing a carrier handles
is either attributed to it or readable by it.
**Status:** SUPERSEDED 2026-10-12 by `PROPOSAL-A-RELAYED-REQUEST-IS-DELIVERED-TO-AN-INBOX-AND-ADMITTED-ONCE`, which carries C-1, C-8 and G-4/G-5 rebased on core revision 14. Written against core revision 4; the rest is not carried forward. Was: DRAFT, revision 2 — 2026-10-07. Never built.

> **2026-10-20 — where §6 went.** §6 (L-12, live `http` as a byte stream at explicit offsets) was **dropped, not carried**, by the line above. For `http` it is superseded by `PROPOSAL-THE-CHANNEL-SET-LIVE-HTTP-IS-ONE-SIGNED-REQUEST-PER-POST-AND-A-BINDING-RUNS-INSIDE-EVERY-TRANSPORT` (one signed request per POST). As a design it is kept here, as the starting point for a separate session-over-HTTP transport.
**Target:** `EXTENSION-RELAY` §1, §2, §3.1, §3.1.1, §3.4, §5.1, §6.2, §6.6, §9, §10, §11.1 · `EXTENSION-INBOX` §1,
§2.1, §3.1, §3.2, §4.1, §5.2, §6.2 · `EXTENSION-ENCRYPTION` §1, §2, §4.4, §5.2, §7, §8, §11.1, §13.1, §13.3, §13.5, §14,
§15, §18, §20 · `EXTENSION-CONTINUATION` §2.2, §3.1b, §3.4, §3.6, §4.2 · `EXTENSION-SIGNALING` §1, §6.5, §7.4, §8.4,
§11.1 · `EXTENSION-DISCOVERY` §2.2, §5.3, §10.
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
revision 4 (§1.12's register; S-1's byte-stream session; S-5; S-7; S-9; S-10; S-12) ·
`EXPLORATION-THE-SESSION-AND-ITS-LAYERS-AUDITED-AGAINST-THE-PROTOCOLS-THAT-ALREADY-SOLVED-THEM` (the comparative audit
and the responsibility map this proposal acts on).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of the extensions named above.

---

## §0 What the map found, and the one rule behind every item

A map of every security property each extension claims, against the layer that would have to provide it, found the
channel's failure repeated one layer up. **Confidentiality of a carried request has no provider**: the core's register
sends it to `EXTENSION-ENCRYPTION`, `EXTENSION-RELAY` §5.1 and §6.6 send it to `EXTENSION-ENCRYPTION`, and
`EXTENSION-ENCRYPTION` encrypts one entity and defines no seal for a request, an envelope or a response (searched:
`specs/` and `guides/`, no construction). **A relay's terminal hop makes the relay a speaker**: it writes a stranger's
envelope into its own session with the destination, which then authenticates the stranger's bytes as the relay's.
**Peer authentication has four homes** — the core, `EXTENSION-SIGNALING` §7.4's *"nonce plus identity binding"* (no
mechanism), §6.5's DTLS fingerprint, and `EXTENSION-DISCOVERY`'s `IDENTIFY` (defined nowhere) — and they point at one
another. And the key a sender seals to can be chosen by whoever serves the directory.

**The rule.** A carrier is one of two things, and never a third:

- **a transport** — it moves bytes it cannot read between two endpoints that run their own session through it; or
- **a holder** — it keeps a sealed statement it cannot read until the statement's recipient takes it.

**It is never a speaker**: nothing it carries is attributed to it, and nothing it carries is readable by it. Content
that is meant to be read by anyone — published, signed state — is not carried; it is served, and it is cache until its
owner's signature anchors it (`PROPOSAL-WHAT-A-CARRIER-SERVES-IS-CACHE-UNTIL-ITS-OWNER-SIGNED-IT`).

### §0.1 One job per layer

| layer | its one job | provides (cites) | never claims |
|---|---|---|---|
| **Core session** | protect the hop between two authenticated peers | §1.12 P-1…P-5, P-9 | anything about a carrier, or about whom a caller meant to reach |
| **Core signed request** | authority, audience, lifetime, once-only, a bound answer | P-6, P-7, P-8 | confidentiality from a carrier |
| **Core keys and statements** | when a key or a signed statement counts | P-10, P-11, P-12 | continuity of an identity across keys |
| **`EXTENSION-ENCRYPTION`** | seal objects and statements to a recipient; authentic recipient keys | confidentiality at rest, when published, and from carriers (A4) — **for sealed content only** | hop security; freshness; authorship (that is the inner signature's) |
| **`EXTENSION-RELAY`** | carriage: a **circuit** (transport) or a **store** (holder of sealed statements) | its own admission, quotas and limits | authenticity, freshness or confidentiality of what it carries |
| **`EXTENSION-INBOX`** | the return address, and admission of carried statements | idempotent delivery keyed by request hash; delivery-to-request binding | replay protection (P-7) |
| **`EXTENSION-CONTINUATION`** | deferred dispatch under a pre-authorized capability | per-hop return binding; at-most-once advance | revocation (core S-7) |
| **`EXTENSION-NETWORK`** | when and how to reach a peer | the byte-stream binding of each transport; validity of its own records (citing core §7.8); reachability bounds | peer identity (P-1), authority (P-6) |
| **SIGNALING / DISCOVERY / ROUTE** | introduce, find, suggest a next hop | signed hints, verified against a named signer | authentication or authorization of the session that results |
| **`EXTENSION-IDENTITY`** | bind keys to a person, and decide when a key is no longer theirs | a signed, sequenced head; certs; the decision that the core enforces (core S-9) | anything the core's verification does not read |
| **`EXTENSION-END-TO-END-MESSAGING`** (planned) | conversations among identities through carriers | MLS (RFC 9420) | a new ratchet or group key schedule |

**The sweep `[MUST]` at fold.** Every sentence in `specs/` and `guides/` that relies on a security property cites its
core row (`P-n`) or this table's provider. The sentences the drafts do not already name are listed in §9.

## §1 Relay — a transport or a holder

### C-1 — the raw terminal hop is deleted `[MUST]`

**The text.** `EXTENSION-RELAY` §3.1.1: *"The relay **writes the inner envelope's raw bytes verbatim into the
destination's inbound frame** and dispatches them as a normal inbound message."* §9 forbids decoding the inner,
*"including at terminal-hop delivery"*, so the relay cannot know whether it is writing an EXECUTE, a response, or
ciphertext.

**The defect.** Under the core session, the relay's session with the destination authenticates whatever crosses it as
the relay's. A forged response, carried to a destination with a request outstanding to that relay, arrives on the
right session from the right peer; an encrypted inner (*"The inner envelope MAY be encrypted"*, §3.1) is written into
the frame stream as bytes that are not a frame. Core revision 3 S-12 now forbids it: a session carries only frames its
peer authored.

**Edit, §3.1.1 *Terminal hop*.** *"The terminal relay delivers the inner envelope as the **content** of a
`system/inbox:receive` request it authors, under its own deliver capability, to the destination's declared inbox
(§3.5). The inner envelope's bytes travel unaltered in that request's `included` map, keyed by `envelope_inner`; the
relay never decodes them. The destination verifies the inner on its own signature, as a carried statement (core S-12,
§5.2), never on the relay's session."* **Byte-identity survives** — it is a property of the inner bytes, which travel
unopened. **What does not survive is §3.1.1's *"MUST NOT need the RELAY extension installed merely to receive"***: it
promised that a carried envelope would be indistinguishable from a direct one, and that indistinguishability is the
defect. It becomes: *"A destination that accepts carried statements implements `EXTENSION-INBOX`'s carried admission
(C-8). A peer that implements none receives no carried statements, and is reachable directly."* A core-only peer loses
nothing it had: no one could route to it through a relay without its own inbox-relay declaration (§3.5).

**Edit, §1 and §5.1.** *"Bob cannot forge Alice's signature; cannot escalate; worst he can do is drop or delay"* gains:
*"— and read, unless what Alice sends is sealed (C-3), and know that Alice wrote to Dave, which no seal hides (core
§1.12)."*

### C-2 — Mode C, the circuit, is the interactive path `[MUST]`

**The hypothesis tested.** Every deployed system that relays interactive traffic without reading it runs the
endpoints' own secure channel through the relay: libp2p Circuit Relay v2 (Noise or TLS end-to-end over the relayed
stream), Tailscale DERP (WireGuard end-to-end), Syncthing relays (TLS end-to-end over a spliced session), Secure
Scuttlebutt rooms and Hyperswarm's blind relay (their handshakes end-to-end), Tor (onion layers), and WebRTC over TURN
(DTLS end-to-end). It holds here: the relay is demoted from a carrier that holds signed requests (A4) to a party on the
path (A2), which the core session already defends against.

**Edit, §3.4 and §11.1.** Mode C is specified (the deferral's condition fired: a listener-less browser peer cannot be
reached by Mode S). Its normative text is `PROPOSAL-RELAY-COMPLETE-THE-MODE-SET`'s, amended to these constraints:

1. **A circuit is a byte stream, and the endpoints run the core session over it.** The dialer dials the target's
   `peer_id`; core S-2's check that the responder *is* the dialed peer is what authenticates the target. The relay
   sees the session's ciphertext and nothing else.
2. **A circuit is its own transport connection at each end, spliced by the relay** — the shape of TURN and Syncthing's
   relay, not a channel multiplexed inside the relay's session. The core has no stream multiplexing and gains none. A
   listener-less destination can always open a connection outward: it opened one to the relay to reserve.
3. **Reservation.** The reachable-via-relay peer reserves a slot on its own session with the relay, under a relay
   capability (`relay-reserve`); the relay advertises its limits (§4.1). When a dialer asks the relay for that
   `peer_id` (`relay-dial`), the relay sends the reserving peer an unguessable one-time circuit token on their
   session; each end opens a new connection to the relay whose first bytes are the token, and the relay splices the two
   streams. The core session's flight 1 follows immediately.
4. **Limits.** Each circuit has a declared maximum duration and byte count; a circuit the relay ends is **truncation**
   to the end-to-end session (core §4.0 *Close*), never a close. Handshakes through a circuit count against core
   §4.10(h) per relayed source, not per relay address.
5. **The relay's statement of who is dialing is advisory.** Authority, grants and policy use only the identity the
   end-to-end session authenticated (the lesson of an intermediary's metadata read as authenticated — Matrix 2022).
6. **One relay per circuit at the originator's level.** Relays that forward among themselves are below the end-to-end
   session and invisible to it.
7. **The relay learns metadata**: both `peer_id`s, timing, volume. §5.1 says so.

### C-3 — everything a store holds is sealed `[MUST]`

**Edit, §3.2 (Mode S), §3.1 (Mode F when no circuit), §6.2, and `EXTENSION-INBOX` §4.1.** A request, a response, or a
delivery that travels through a holder — a relay's store, a Mode F forward to a destination with no live circuit, an
inbox, a NETWORK queue — travels **sealed to its recipient** (C-4), with only a routing header outside the seal. A
holder MUST NOT accept, and a sender MUST NOT send, unsealed carriage of a request, response or delivery. **A
destination that accepts carried statements MUST publish a sealing key** (C-5) — so the seal is never something a
party on the path can switch off by hiding a key: a sender that cannot find an authentic key does not send.

The routing header is `{destination, expires_at, ttl_hops}`, **unsigned** (revision 2, §10.1), and it is a **routing hint**: the only audience with authority is the inner request's `audience` (core S-5).

## §2 Encryption — the seal, the key, and the author

### C-4 — the sealed envelope `[MUST]`

**Edit, `EXTENSION-ENCRYPTION`, new mode `sealed-envelope`** (and the job statement of §1):

> **What this extension is for.** Confidentiality and recipient binding for anything that rests or travels without a
> live session to its reader: an entity at rest (self mode), an entity published to a fixed set (group mode), and a
> **sealed statement** (this mode). The hop is the core session's; conversations are
> `EXTENSION-END-TO-END-MESSAGING`'s. Authorship is never this extension's: it is the core signature inside the seal.

```
seal(envelope E, recipient B):
  require: E is a complete system/envelope {root, included} whose root is
           - an EXECUTE with author A, signed (core §5.2), audience = B, issued_at, request_id (core S-5), or
           - an EXECUTE_RESPONSE signed by its audience, naming its request (core S-5), or
           - any entity accompanied by a signed system/encryption/sealed-statement (C-6)
  pk_B  = the key C-5 selects for B
  ct    = HPKE.SealBase(pk_B, info = "entity-core/sealed-envelope/1",
                        aad = ECF{suite, commitment}, pt = pad(ECF(E)))
  outer = system/encrypted { mode: "sealed-envelope", suite, enc, commitment, ciphertext }

open(outer) at B:
  E = HPKE.OpenBase(...), unpad, decode — over each of B's current sealing keys whose commitment matches
  verify E as a carried statement: core S-12 / §5.2 (signature, chain, audience == B, freshness, record) or §7.8
  attribute it ONLY to its inner signer; nothing outside the ciphertext is evidence of anything
```

- **HPKE (RFC 9180) base mode**, not a construction of our own and not auth mode. Auth mode would put the sender's
  static key in the clear, and RFC 9180 §9.1.1 notes that a stolen recipient key then forges auth-mode messages from
  any sender; the sender's authenticity is the inner signature, which also keeps a carried request transferable.
- **The suite is post-quantum hybrid**, for the core's reason (a sealed statement held in a store is exactly what a
  recording adversary keeps): the KEM is X25519 combined with ML-KEM-768 by the X-Wing combiner, with HKDF-SHA256 and
  ChaCha20-Poly1305. It replaces §3.1's `0x04` concatenation, which is withdrawn. If the combiner's specification
  moves before the fold, the amendment pins its final form; the seats' exchanged vectors pin the bytes.
- **The whole envelope is sealed**, not the root: sealing only the root would leave the author, the capability chain
  (a social graph) and a signature over the plaintext's hash — which confirms a guess at a low-entropy request — in
  clear.
- **No outer signature — on the envelope or its routing header (§10.1) — and no `recipient_key` in clear by default.** An outer signature names the sender to every
  holder and is the attribution a careless reader trusts (C-6). The recipient tries its few current keys; the
  `commitment` (an HPKE export over the derived key) makes the right one identifiable and the AEAD key-committing, so
  trial decryption is not a partitioning oracle.
- **Padding** inside the AEAD to the buckets of §19.2.
- **The answer** is an EXECUTE_RESPONSE signed by the audience, sealed to the author's key, delivered to the author's
  inbox (C-8).

### C-5 — the key a sender seals to is the recipient's, by signature `[MUST]`

**The defects.** Tier B key selection verifies no signature (`EXTENSION-ATTESTATION` §4.3: *"Signature validation is
not part of liveness"*), so whoever serves the sender's read of the recipient's attestations chooses the key every
sender encrypts to — the shape of a directory server choosing the key (a messaging network's homeserver in 2022, a
platform's key directory before key transparency). Separately, §4.4 and §11.1 kill a candidate on **any** revocation
targeting its hash, with no signature check, and a tier that is wholly dead does not end the walk: an injected
revocation drives the walk down from Tier C to a tier where an injected key is selected. And a device whose agent key
is stolen and retired at Tier C still resolves at Tier A, where the thief signs a fresh key.

**Edit, §4.4, replacing `PROPOSAL-A-SIGNED-STATEMENT-COUNTS-ONLY-WHEN-ITS-SIGNATURE-DOES` E-1:**

> A sender uses a key for recipient B only if it has verified a signature chain from **the anchor it already holds
> for B** to the key's carrier — at Tiers A and B the anchor is B's `peer_id` (the carrier's signer's `system/peer`
> satisfies `peer_id_of(·) = B`, core §7.4); at Tier C it is B's pinned quorum, through `EXTENSION-IDENTITY`'s chain.
> A revocation counts only when it is a signed statement (core §7.8) by a party entitled to revoke that key. **Once a
> sender has resolved B at a tier it does not fall back to a lower tier for B.** A retired or revoked agent (core S-9)
> kills every key anchored on that agent's `peer_id`, at every tier. Every carrier has a finite `expires_at` (≤ 90 days),
> which bounds a withheld revocation. Presence at a path, the server it was read from, and fields its writer chose
> are never evidence.

### C-6 — the author is inside the seal `[MUST]`

**The defect.** Peer mode signs the **ciphertext**, after encryption (§7.3–§7.4), and names the sender nowhere inside
it; group mode signs the outer entity once (§8.2). Anyone who sees a sealed entity — any holder — re-signs its content
hash with their own key, delivers it, and the recipient attributes Alice's message to them (the classic
encrypt-then-sign failure; the first half of a 2016 attack on a deployed messenger). `PROPOSAL-A-SIGNED-STATEMENT-COUNTS-ONLY-WHEN-ITS-SIGNATURE-DOES`
E-2's fix has two defects of its own: putting the sender in the AAD and the HKDF `info` forces the sender into the clear
header, and *"signs the inner entity's content hash together with `recipient_key`"* is a signature over a bare
concatenation, which core S-11 forbids.

**Edit, §7 and §8, replacing E-2:** **sign, then seal.** For a request or response, the inner core signature already
names the recipient (`audience`, core S-5) — nothing is added. For any other entity, the sender signs a
`system/encryption/sealed-statement {inner: hash, recipients: [hash] (sorted, the full recipient set, each the
content hash of a recipient's `system/peer`), sender: system/hash, created, expires_at}` — `expires_at` required
(companion rev 2, L-23(b)) — and seals it with the entity. The receiver attributes **only** to that inner signer, and
**accepts the statement only if `recipients` contains it**: base mode cannot show a recipient the set the seal was made
for, but a re-seal of Alice's signed statement to a set it does not name is refused by every recipient outside it. **The outer signature is removed** from peer and group modes.

### C-7 — the remaining encryption defects

- **Peer mode is HPKE base mode** (C-4's construction for a single entity), replacing §7.3's derivation; the
  hand-built KDF has no proof and no standard vectors, and is not key-committing.
- **§13.5's *"same plaintext + same key + same chunking → same ciphertext → dedup"* is deleted**: §5.3's nonce is
  random. It is not made true by convergent encryption, which confirms a guessed file.
- **The decryption bridge (§13.3)** dispatches a decrypted envelope under its **inner** author's authority only, as a
  carried statement; a view (§13.4) decrypts only for a caller authorized for the plaintext's path; errors returned to
  a remote party do not distinguish *no such key* from *failed to open*.
- **§13.1 and §18** lose *"Frame-level … via V7 §4.5's `encryption` negotiation"* and *"acceptable when transport is
  already encrypted (TLS)"*: the hop is the core session's, always, and no row rests on TLS.
- **§20's planned `ENCRYPTED-SESSION`** becomes `EXTENSION-END-TO-END-MESSAGING` (C-10).

## §3 Inbox and continuation — the return path

### C-8 — carried admission, idempotent and bound `[MUST]`

**Edit, `EXTENSION-INBOX` §3.1, §4.1, §5.2, §6.2.**

1. **`receive` admits carried statements.** A `system/encrypted` of mode `sealed-envelope` delivered to `receive` is
   opened (C-4) and its inner verified as a carried statement (core S-12, §5.2). A request inside is executed under
   the receiver's normal policy; an EXECUTE_RESPONSE inside is matched in the receiver's caller-wide table (core S-5).
2. **Idempotent by request hash.** A delivery is stored keyed by the **content hash** of what it carries, never by a
   `request_id` string, so a second delivery never overwrites the first; a repeat of a carried request is the core's
   `409 duplicate_request_id`, and where the receiver implements durable requests its preserved response is delivered
   again **to the author**, sealed (core S-5) — never to the party that re-presented it.
3. **The horizon.** The inbox declares how long after `issued_at` it admits a carried request (≤ the receiver's
   `W_max`); the core's per-session clamp to `W` for unknown authors does not apply to carried admission, and a
   receiver that admits carried requests **persists its replay records**. Its per-author and total bounds still apply.
4. **A delivery names what it answers.** A result delivery carries the `request` hash it answers (core S-5), and the
   receiver accepts it only from the expected deliverer — **the deliver token's `grantee`**, which is the request's
   `audience` for a direct dispatch and the delegate or continuation host otherwise (correcting
   `PROPOSAL-WHAT-A-CARRIER-SERVES-IS-CACHE-UNTIL-ITS-OWNER-SIGNED-IT` D-8). §3.5's *"Cross-chain contamination is
   prevented by `expected_hash` (CAS)"* is deleted: CAS orders writers and identifies none.
5. **The deliver token** names exactly one inbox path; *"MUST NOT be broader than `system/inbox/*`"* becomes *"MUST be
   exactly the inbox path"*. §6.2's *"Replay by a different peer fails grantee validation"* is replaced by a citation of
   core P-7.
6. **Open admission** (`PROPOSAL-INBOX-OPEN-DELIVERY-ADMISSION`): a bearer token is not expressible — the core requires
   a capability's `grantee` to resolve — so that proposal's option (a) is withdrawn; admission of strangers is the
   horizon and bounds of item 3 plus its own rate limits.

### C-9 — continuation: the hop names its audience, and the return is bound `[MUST]`

**Edit, `EXTENSION-CONTINUATION`.** (1) §3.6 sets each dispatched EXECUTE's `audience` from its **final** `uri`, after
any `target_extract`, with `issued_at` and a random `request_id` (core S-5) — the host signs each hop itself (§4.2), so
nothing else is needed per hop. (2) **The return is bound:** at dispatch the continuation records the dispatched
request's hash and the expected deliverer (C-8 item 4), and `advance` accepts a result only with both;
`advance-request` gains `request` and `deliverer`. (3) A **non-local** trigger may drive `target_extract`,
`operation_extract` or `resource_extract` only through that binding (§2.2). (4) `remaining_executions` is decremented
by compare-and-swap **before** dispatch, and the completing write of §3.5 carries `expected_hash`. (5) A reply-path
continuation has a deadline. (6) §3.1b's citation of the continuation's *"own `bounds`"*, which continuation entities do
not have, is corrected, and *"Revocation is handled automatically"* cites core S-7.

## §4 Who authenticates a peer — one home

### C-11 — every peer-authentication sentence cites core P-1 `[MUST]`

- **`EXTENSION-SIGNALING` §7.4, §11.1** and **`EXTENSION-NETWORK` §10.3 obligation 3**: *"nonce plus identity binding"*
  becomes *"core P-1, with **the expected peer = the verified signer of the counterpart's signed coordination entity
  (§6.3)**"* — without that sentence the session authenticates *a* peer, not *the* counterparty.
- **`EXTENSION-SIGNALING` §6.5**: for WebRTC, the core session runs end-to-end inside the reliable ordered data
  channel; the signed SDP's DTLS fingerprint is defense in depth and discharges nothing (core §1.12's rule).
- **`EXTENSION-SIGNALING` §1 and §8.4**: *"never learns who met whom beyond a hash"* and *"cannot read"* are false today
  — blobs are signed, not encrypted, and `secret`-mode's derived key travels in clear. The blobs are sealed to the
  counterpart where its key is known (C-4), and the sentences say what a carrier does see.
- **`EXTENSION-DISCOVERY` §2.2, §5.3, §10**: *"IDENTIFY"* — defined nowhere — becomes the core's **discovery dial**
  (core S-2), and the `identity_hint` comparison runs on the key S-2 proved.

## §5 The planned messaging extension

### C-10 — adopt MLS, with the identity layer as its authentication service

**`EXTENSION-END-TO-END-MESSAGING`** (planned; not written by this proposal) adopts **RFC 9420 unmodified**. Each device
holds a **separate MLS signature key**, certified by an `EXTENSION-IDENTITY` cert with `function = "mls-signature"`;
the core identity key never signs MLS structures (they fall outside core S-11's permitted forms). The credential is the
identity cert chain; **the MLS Authentication Service is the identity layer's cert verification**, walking to the pinned
quorum; the Delivery Service is RELAY and INBOX, untrusted as MLS assumes; an identity revocation or retirement obliges
members to remove the leaf, and short leaf lifetimes bound a withheld one. Group mode stays for **objects** published
to a set; it is not a conversation protocol.

## §6 Amendments to the companion drafts

| draft | item | amendment |
|---|---|---|
| `PROPOSAL-THE-NETWORK-EXTENSION-IS-POLICY-ABOVE-ONE-AUTHENTICATED-SESSION` | N-5 | *"an initiator grants from its policy only, with no floor"* → **floor ∪ policy in both roles; a serving peer that dials sends `grant` with at least its floor** (core S-4) |
| same | N-8 | **`http` is a byte-stream binding** (core revision 3 has one transport class). The first POST carries `offer ‖ M1`; its response the responder's flight and a routing key in `X-Entity-Session`, which authenticates nothing. Thereafter each POST body carries the client's next stream bytes **at an explicit byte offset**, and each response (or long-poll) the server's next bytes at an offset; a POST that is retried carries the same offset and bytes, and the receiver takes each offset once. **(rev 2, L-12)** `X-Entity-Offset` and `X-Entity-Ack` (u64, decimal) on every request and response; the sender retains `[ack, head)` up to a declared bound; a declared receive window; the same offset with different bytes, or an offset past the window, ends the session; a declared idle bound (RECOMMENDED 60 s). Reliability is the binding's, **beneath** the session: retransmitted bytes are the same ciphertext because they are the same stream bytes, never a re-encryption. An unknown routing key is HTTP `404`, which the client treats as truncation. Availability on `http` falls to anyone who holds the routing key, as TCP's does to anyone who can inject a reset. The message-oriented class, its window, acknowledgements and gap bound are withdrawn. **KN-5 and KN-7 are rewritten:** KN-5 *"a POST at a conflicting offset ends the session; integrity holds"*; KN-7 *"past the idle bound the session ends"* |
| same | N-13 | NETWORK's own *"session"* (§1.2, `system/peer/session/{peer_id}`) is renamed **relationship**, so that "session" means the core's alone |
| `PROPOSAL-A-SIGNED-STATEMENT-COUNTS-ONLY-WHEN-ITS-SIGNATURE-DOES` | E-1, E-2 | superseded by C-5 and C-6; its A-1 and I-1 cite core §7.8 |
| `PROPOSAL-WHAT-A-CARRIER-SERVES-IS-CACHE-UNTIL-ITS-OWNER-SIGNED-IT` | D-2 | `published-root` carries `seq` as well as `expires_at` (core §7.8) |
| same | D-8 | the expected deliverer is the deliver token's `grantee` (C-8 item 4) |
| same | D-9, D-10, D-15 | restated against C-3 and C-8: carried deliveries are sealed; the relayed response returns sealed through the author's inbox |
| same | D-14 | **withdrawn** (§10.1): the outer header is unsigned, a hint; authority is the inner `audience` and the deadline the inner `expires_at` |
| `PROPOSAL-A-STALE-SIGNED-STATEMENT-FAILS-AUTHENTICATION-AND-A-CREATE-NEVER-DESTROYS` | R-1 | the registry's window and seen-set use the core's freshness clock and replay record (core S-5) and restate neither |

## §7 What the check set must drive

| id | requirement | item |
|---|---|---|
| KC-1 | A relayed request reaches the destination as the content of an `inbox:receive` the relay authored; a frame on the relay's session authored by anyone else is `401 not_session_author` | C-1 |
| KC-2 | Two peers behind relays run the core session through a circuit; a capture at the relay contains no ECF of any request; the relay ending the circuit is truncation at both ends | C-2 |
| KC-3 | A holder refuses an unsealed request, response or delivery; a sender with no authentic key for the recipient does not send | C-3, C-5 |
| KC-4 | A sealed request re-signed outside the seal by another key is attributed to its inner author; a group statement re-sealed to a different set is refused | C-6 |
| KC-5 | An unsigned attestation for an attacker's key is not selected; an unsigned revocation of the genuine key does not move selection to a lower tier | C-5 |
| KC-6 | Two deliveries with the same `request_id` and different requests are both kept; a delivery from a party other than the deliver token's grantee is refused | C-8 |
| KC-7 | A continuation result naming a request the continuation did not dispatch does not advance it | C-9 |

## §8 What is not decided here

- **Mode C's wire text** is `PROPOSAL-RELAY-COMPLETE-THE-MODE-SET`'s; this proposal fixes its constraints.
- **A sealed sender from the first relay.** A Mode F or Mode C request to the first relay is made under its sender's
  identity; hiding the sender from that relay (anonymous postage) is not provided and is stated so.
- **Key transparency** for first contact at Tier C — the eventual answer to a directory that lies to a newcomer — is an
  open question for `EXTENSION-IDENTITY`.

## §9 The sentences no draft names yet (the sweep's starting list)

`EXTENSION-NETWORK` §1.2, §6.2, §6.3 (*"self-authenticating"*, zero-RTT), §6.5.2c.1 (a routing key secret only under
TLS), §8.2 (a one-hour queue against a five-minute window), §8.3, §10.2 · `EXTENSION-SIGNALING` §1, §8.4 ·
`EXTENSION-IDENTITY` §12.3 (*"visible to all peers"*) · `GUIDE-IDENTITY` §5.2 and `GUIDE-IDENTITY-SDK` §6.2 (a verifier
that consults identity, which core verification does not) · `EXTENSION-INBOX` §6.1 (a citation of an IDENTITY section
about something else), §6.2 · `EXTENSION-CONTINUATION` §3.1b, §3.6 · `EXTENSION-ENCRYPTION` §2 (*"secure wherever it
lives … in transit"*), §13.5 · `GUIDE-REFERENCE-DEPLOYMENT` (*"transport-encrypted link"*).

## §10 Revision 2 — the seats' findings ruled (2026-10-07)

**Intake.** Two implementers' reviews of revision 1: thirty rows where the extensions meet core revision 3 (G-1…G-31),
and two on the `http` binding and the seal (L-12, L-23). **Every row was opened at its cited section before it was
ruled, including the ones its reviewer had not.** All thirty hold at the current text; six hold only in part, and where
a row's suggested fix collided with other text, the collision is ruled too. Core revision 4 rules the core-tier rows (G-13–G-15, G-18).

### §10.1 Two corrections to this proposal's own text

- **The routing header is unsigned (L-23(a)).** C-4 says *"no outer signature"*, and C-3 kept an originator-signed
  header from D-14 — which names the sender to every holder, the exact attribution C-4 removes. D-14 signed it so that
  a relay could not extend the deadline or `ttl_hops`. But the deadline that has authority is the inner request's
  `expires_at`, which is sealed and checked at the destination (core S-5), so a relay that extends the outer one gains
  nothing past the holder's own storage. And `ttl_hops` is loop control: a relay that resets it could equally loop the
  traffic itself. **So: the header is `{destination, expires_at, ttl_hops}`, unsigned, a hint; each hop decrements
  `ttl_hops` in the forward it authors; the sender sets `expires_at` to the inner deadline; a holder discards past
  it.** D-14's signature and its RLY-HDR-1 vector are withdrawn. The first relay still knows the sender (§8).
- **One return path (G-21).** A response to a carried request is an EXECUTE_RESPONSE **signed by the audience** (core
  S-5) and **sealed to the author** (C-4). It travels as the content of a `system/inbox:receive` that its deliverer
  authors to the author's declared inbox. That is INBOX §4.1's deliverer-authored EXECUTE, and RELAY §6.2's
  `deliver_to` delivery, with a sealed response inside instead of a plaintext result. The deliverer is checked
  against the deliver token (C-8 item 4) and the response against its inner signature. NETWORK N-9/KN-6's *"a
  relay-altered response is rejected"* stays true: alteration fails the seal or the signature.

### §10.2 Rulings

| row | ruling | home |
|---|---|---|
| **G-1** COMPUTE cross-peer | The **host** authors the cross-peer frame, under a capability the target granted the host (CONTINUATION §4.2(iii)'s shape; V7 §6.8). COMPUTE §4.1's MUST to *"propagate … author"* is rewritten to apply to local dispatch context only. The site is §5.3, not §5.2 | `EXTENSION-COMPUTE` §4.1, §5.3, conformance list |
| **G-2** CONTINUATION resume | Resume is host-authored under the `dispatch_capability` the suspended entity names, as §3.6 dispatch is. §3.7 and §3.9 join the targets; §2.4's *"§3.8"* is corrected to §3.9 | `EXTENSION-CONTINUATION` §2.4, §3.7, §3.9 |
| G-3 REVISION push | The handler's peer authors `integrate` under its own capability at the remote. §6.3 is already covered through CONTINUATION | `EXTENSION-REVISION` §4.4.9 |
| G-4 Mode S pickup | A sealed entry taken by poll is admitted exactly as one delivered to `receive` (C-8): opened, verified as a carried statement, horizon and record applied | `EXTENSION-RELAY` §4.2 |
| **G-5** the terminal relay's deliver capability | **The destination grants it.** A peer that lists a relay in its inbox-relay declaration (RELAY §3.5) grants that relay, by policy, `system/inbox:receive` on exactly the declared inbox path; the relay receives it in its session's grant (core S-4). No open default (C-8 item 6) | `EXTENSION-RELAY` §3.5, `EXTENSION-INBOX` §2.3 |
| G-6 NETWORK queue | The queue is the **author's own outbox**, not a holder, and leaves C-3's list. A queued request is **re-signed at drain** with a fresh `issued_at` and the **same** `request_id`: if the first copy was admitted the resend is `409`, otherwise it executes. This settles C-3, N-9's *"within `W_max`"* and the unknown-author clamp together | `EXTENSION-NETWORK` §8.2–§8.4, C-3 |
| G-7 DURABILITY | Its delivery rule is **superseded** by core S-5 (*"delivered only to the request's author"*); the document declares itself inactive, so it is marked, not restated | `EXTENSION-DURABILITY` header |
| G-8, **G-9** the horizon | `system/peer/inbox-relay` gains `carried_horizon_ms` (≤ the receiver's `W_max`). A carried request's deadline is `min(expires_at, issued_at + carried_horizon_ms)`. C-4's `require:` adds `expires_at`: a sender through a holder MUST set it | `EXTENSION-RELAY` §3.5, C-4, C-8 item 3 |
| G-10 store ceiling | A holder discards an entry past its header `expires_at` (§10.1), never past `relay_store_retention`. Past the deadline, the author re-signs | `EXTENSION-RELAY` §8.1 |
| G-11 Tier C | A sealed request's key is resolved for its **`audience` `peer_id`**. Tier C picks the agent, the request names that agent as audience, and the key is anchored on it | `EXTENSION-ENCRYPTION` §4.4, C-5 |
| G-12 subscription retry | A retry within `W` keeps `request_id`; after it, a new request | `EXTENSION-SUBSCRIPTION` §11.4 |
| **G-16** the sealing KEM | `EXTENSION-ENCRYPTION` §3.1 allocates an `enc_key_type` for X-Wing keys. The sealed-envelope suite is named by its **RFC 9180 triple**: X-Wing's KEM id as its specification assigns it, HKDF-SHA256 (`0x0001`), ChaCha20-Poly1305 (`0x0003`). These are HPKE's ids, not ENCRYPTION's AEAD table, so the table's *"peer mode only"* note does not apply. §19.3's `eph_pub ‖ ct_pq` sketch is withdrawn. Vectors: X-Wing's published set and RFC 9180's for the parts; two seats' exchange for the composition, as for the session suite | `EXTENSION-ENCRYPTION` §3.1, §19.3, C-4 |
| G-17 the tier walk | C-5's no-fallback stands. §4.4's *"a wholly dead tier does NOT terminate the walk"*, step 1a→1b's fall-through and the worked example that does it are **deleted**. One pin per recipient — its tier and anchor — replaced only by a statement signed at that tier | `EXTENSION-ENCRYPTION` §4.4 |
| G-19, L-23(b) sealed statements | `sealed-statement` gains `expires_at`, required. `recipients` lists the content hashes of each recipient's `system/peer`. **A recipient accepts only a statement whose `recipients` contains it** — base mode cannot show a recipient the set the seal was made for, but a re-seal to a set the statement does not name is refused by every recipient outside it. A non-request sealed statement is data: a repeat is idempotent by inner hash (C-8 item 2), and supersession is core §7.8's | C-6 |
| G-20 dedup key | The **inner** envelope's content hash — HPKE is randomized | C-8 item 2 |
| G-22 the header | §10.1: initial `ttl_hops`, no signature, `route` not signed (table-routed forwarding carries none) | C-3, `EXTENSION-RELAY` §3.1 |
| G-23 REGISTRY | (a) `409 duplicate_request_id` (core); `replay_detected` leaves R-1's table and CR-1. (b) The register-request gains `audience` (the registry's `peer_id`), so a captured request cannot be used at another registry | `PROPOSAL-A-STALE-SIGNED-STATEMENT…` R-1, `EXTENSION-REGISTRY` §6a.9 |
| G-24 IDENTIFY | One home: the core's discovery dial (core S-2). C-11's list grows to DISCOVERY §2.2.1, §3.2, §5.5.2 and its header, `EXTENSION-REGISTRY` §5.1, and `GUIDE-RESOLUTION` §9 | C-11 |
| **G-25** revoke by removal | Every revoking operation writes a marker (core S-7), and ROLE's cascade code becomes `403` (core L-18). **ATTESTATION §4.3's predecessor revival is withdrawn**, with its vectors TV-A4a–d: a revoked attestation's predecessor does not return, it is re-issued, because revival contradicts the `seq` floor (core §7.8). ROLE §6.5's *"storage-path semantics"* is restated: the path is an index. IDENTITY decides that a key is no longer someone's by writing a deny entry or delivering the key's escrowed revocation | `EXTENSION-ROLE` §5.5, §6.4.1, §6.5 · `EXTENSION-IDENTITY` §6.4 · `EXTENSION-GROUP` §6.6 · `EXTENSION-ATTESTATION` §4.3 |
| G-26 merge | Grow-only is enforced at every bind (core S-7, rev 4). TREE §5.4 counts a refused binding in `skipped`, with a reason, so `applied + skipped == len(bindings)` still holds. REVISION MUST-excludes `system/capability/revocations/`, `system/capability/withdrawals/` and `system/peer/revocations/` | `EXTENSION-TREE` §5.4, `EXTENSION-REVISION` §6.1 |
| G-27 floors | SUBSTITUTE keys its floor per (source key, type, subject), durably. IDENTITY and QUORUM key theirs on the group definition (core §7.8 (c)). **ROUTE entries are local configuration, not cross-peer statements**, so §7.8 does not apply to them, and ROUTE says so | `EXTENSION-SUBSTITUTE` §7.2, `EXTENSION-IDENTITY`, `EXTENSION-QUORUM`, `EXTENSION-ROUTE` §2 |
| G-28 | QUORUM §6.2 and ATTESTATION §6.1 hand constituents the **entity**, never its hash (core S-11). SUBSCRIPTION §4.2 is **not** an S-11 case — it signs an entity it built. Its delivery EXECUTE takes core S-5's fields, and its key type from the signer's `system/peer`, not a literal `"ed25519"` | the three |
| G-29 | IDENTITY §9.3's future-dated rule is core S-8's predicate, with `S` | `EXTENSION-IDENTITY` §9.3 |
| G-30 TRANSACTION | `begin` records its author; only that author stages, commits or rolls back; `transaction_id` is 128 random bits | `EXTENSION-TRANSACTION` §2.6, §5 |
| G-31 Mode C | The wire text is still owed. The operations are `system/relay:reserve-circuit` and `dial-circuit`, the names RELAY already reserves; C-2's `relay-reserve`/`relay-dial` are withdrawn. Relay-to-relay splicing is not provided in this revision | C-2 |
| **L-12** `http` | N-8 gains: `X-Entity-Offset` and `X-Entity-Ack` (u64, decimal) on every request and response; the sender retains `[ack, head)` up to a declared bound; a declared receive window; the same offset with different bytes, or an offset past the window, ends the session; a declared idle bound (RECOMMENDED 60 s). **Stated:** availability on `http` falls to anyone who holds the routing key, as TCP's does to anyone who can inject a reset. KN-5 and KN-7 are **rewritten**, not restated: KN-5 *"a POST at a conflicting offset ends the session; integrity holds"*, KN-7 *"past the idle bound the session ends"* | `PROPOSAL-THE-NETWORK-EXTENSION…` N-8 |
| L-23(c) MLS | Owed when the messaging extension is drafted: name the post-quantum MLS suite draft and a migration path; a Remove is required on a member's identity revocation **or expiry**, and any member that learns of it commits it | C-10 |
| F-1 | REGISTRY §6a.9's proof is at the **requester's** slot, `/{target_peer_id}/system/signature/…` (V7 §3.5). Corrected in place, since core leaves no other reading | `EXTENSION-REGISTRY` §6a.9 |
| F-2 | The guide names the shape: a local re-sign *"to reproduce"* a signature is a signing oracle | `GUIDE-EXTENSION-DEVELOPMENT` |

**Withdrawn from §8:** the multi-granter question is ruled — core revision 4 binds a group root to one `audience`.

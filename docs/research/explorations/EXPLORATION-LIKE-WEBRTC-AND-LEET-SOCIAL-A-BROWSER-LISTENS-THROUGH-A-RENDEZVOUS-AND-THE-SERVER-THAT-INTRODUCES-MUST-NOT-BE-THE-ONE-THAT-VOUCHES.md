# EXPLORATION — like-webrtc and Leet Social: a browser "listens" through a rendezvous, and the server that introduces must not be the one that vouches

**Status:** Exploration (comparison + audit). Not a proposal, not normative. **Date:** 2026-11-11.
**Subjects:** `like-webrtc` 1.1.4 (MIT, <https://github.com/lukks/like-webrtc>, tag `1.1.4`) and the
application built on it, **Leet Social** (<https://web.leet.ar>, described by its author as *"a P2P Discord clone
built in 48 hours"*).
**Our side, read against it:** `EXTENSION-SIGNALING` 1.3 · `EXTENSION-NETWORK` §6.5.2d, §10.3, §14 ·
`EXTENSION-DISCOVERY` §3.4, §5.5 · `EXTENSION-REGISTRY` §3b · `APP-CONVENTION-FEED` · the CHAT proposal
(`PROPOSAL-APP-CONVENTION-CHAT`, DRAFT) · the forum reading in
`EXPLORATION-THE-SECOND-FALSIFICATION-THE-WIKI-THE-FORUM-THE-MARKETPLACE-AND-THE-COLLABORATIVE-DOCUMENT` §3.
**Matrix rows:** `REFERENCE-PRIOR-ART-FEDERATED-AND-P2P-PUBLISHING-SYSTEMS-BY-AXIS` §1 and §5.

---

## §0 What was read, and how hard each claim is

| Source | How it was read | Strength of claims |
|---|---|---|
| `like-webrtc` 1.1.4 | **the whole library source** — `index.js`, `signaling.js`, `client.js`, `server.js`, `lib/party.js` (the signaling server), `lib/peer.js`, `lib/peer-session.js`, and the test names | **strong**: every claim below names the function it was read in |
| Leet Social | the **deployed, minified** Next.js bundle, read by targeted extraction around its message-type literals and its sign/verify calls | **medium**: shapes and checks are read from code, but what happens downstream of an emitted event was not traced. Claims at that depth are marked *(not established)* |
| our corpus | landed specs read at the sections cited; proposals and explorations read where named | strong where a section is quoted |

**Not done:** we did not run either system, and we measured nothing. Every statement is about the code or the text.

**A correction made while writing, kept because it is the usual failure.** The first draft of LW-3 called the
stranger-reachable listener *a hole on our side*. It had been searched for in the landed SIGNALING text only.
Searching the connectivity explorations, RELAY, and the folded `PROPOSAL-PEER-TRANSPORT-SET` turned up the Mode-F
road and T11, which had named the missing mode and its costs in August. **The regions searched for every
negative below:** the landed extensions (SIGNALING, NETWORK, RELAY, DISCOVERY, REGISTRY) · the guides · the
proposal corpus (active, implemented and superseded) · the explorations · the design register.

---

## §1 What like-webrtc is

It is a thin layer over the browser's own `RTCPeerConnection`, built around one central service:

- **One signaling server** (`lib/party.js`, the *party*, by default at `wss://party.leet.ar:41337`). Every client opens a
  WebSocket to it and runs a **Noise handshake** over that socket (`@hyperswarm/secret-stream`) using the client's
  ed25519 key pair. That gives the server the client's public key.
- **"Listening"** (`server.listen(keyPair)`) means sending an `announce` signed with that key. The server checks that the
  signed key equals the handshake key, then records *this key is reachable on this socket* for 30 minutes.
- **Connecting** (`rtc.connect(publicKey)`): the client picks a random 32-byte token and asks the server to pair it
  with the announced key. From then on, SDP offers and answers, trickled ICE candidates and ACKs go **through the
  server**, which forwards each one to the other socket and **stamps it with the sender's handshake key as
  `remotePublicKey`**.
- **Topics** (`announce(topic)` / `lookup(topic)` / `join(topic)`): a signed `(topic, timestamp)` announcement is
  accepted within ±5 minutes and kept 30 minutes. A lookup is **unauthenticated** and returns every key announced
  under the topic. `join` combines announce, a periodic lookup and a connect to every result, retrying closed peers
  after 1 s, 5 s, 15 s and then every 10 minutes.
- **ICE:** three STUN servers (the author's, Google's, Cloudflare's) and one TURN server, over UDP and TCP. **The TURN
  username and password are constants in the published source**, so the relay is open to anyone who reads it.
- **Engineering that is good and worth noting:** W3C perfect negotiation, with the polite peer chosen by comparing
  public keys. Unacknowledged signaling messages are **replayed after a signaling reconnect** and deduplicated by
  message id. ICE restarts. A connection deadline runs until DTLS completes. A listener **firewall**, either a list of
  allowed keys or a predicate, is checked before a peer object is created. The tests cover glare, a reconnect during
  glare, candidate reordering and listener hand-off (44 tests).

---

## §2 "Listen for peer connections anywhere, even in the browser": how it works, and what we said

**Nothing in a browser opens an inbound socket. That part of our corpus is right and stays right.** like-webrtc's
*listen* means **"be reachable by negotiation"**:

1. the browser holds an **outbound** WebSocket to the rendezvous;
2. it registers *"I am key K, on this socket"*;
3. a caller asks the rendezvous for K; the two exchange SDP and ICE **through** it;
4. ICE (STUN for hole punching, TURN when punching fails) builds the real path, and the data channel is direct or
   relayed.

**So this is the same architecture as ours: a rendezvous for the handshake, then a direct WebRTC path.** Two things
differ, and both matter:

**(a) Our corpus holds both answers, and one of them is stale.** `EXTENSION-NETWORK` §14 (informative) says *"Browser
peers are always connection initiators. They cannot accept inbound connections."* §6.5.2d, landed later, says *"A peer
with no listening socket MAY also publish"* an **endpoint-less** profile that *"advertises reachability by negotiation
rather than an address to dial"*, consumed by §10.3's `establish_live`. **§6.5.2d is the design, and it is exactly
like-webrtc's *listen*.** §14's table was never reconciled with it. *(Filed: LW-2.)*

**(b) Reaching a browser you do not already know: the road exists, and its two missing pieces were already
named.** There are two roads.

- **Through a relay the browser holds open.** `EXTENSION-SIGNALING` lists *RELAY Mode-F* as *"an alternate
  carrier"* for the same signed messages. `EXTENSION-RELAY` §6.2.1 delivers a forward to a NAT'd or browser
  destination by pushing it *"down the already-open socket the destination holds to the relay"*. **That is
  like-webrtc's *listen* exactly**, with one difference that matters: our relay carries signed entities and vouches
  for nothing (§4, LR-1).
- **At a rendezvous bucket.** The four modes of SIGNALING §3.2 cannot express it. `pair` needs the listener to
  know the caller in advance, and `tag` and `lobby` are public. **`PROPOSAL-PEER-TRANSPORT-SET` T11 names the
  missing mode as *"genuinely owed"***: a fifth mode, `peer`, keyed on the listener's own peer-id. It also names its
  costs: opt-in, presence disclosure, a DoS surface.

**Either way, a stranger holding only a peer-id must first learn *which* relay or pool the browser stands at.**
`GUIDE-NETWORKING-MODEL` §4a.2 states it: *"From a `peer_id` alone, none of the three has an answer."* The fix is
named as well. It is intermediary locators on the signed `system/peer/transport-set`, tracked as **R-25**. The
transport-set itself landed in NETWORK §6.5.1c; the locators did not.

**So like-webrtc did not solve the problem we have left open. It removed it by having exactly one server.** A
hardcoded rendezvous needs no locator, because everyone already knows where it is. Our design lets anyone run the
rendezvous, and the price of that is the locator. *(Re-confirmed, with one new constraint: LW-3.)*

**On the infrastructure question itself:** like-webrtc does not avoid running servers. It runs **two**, a signaling
server and a STUN/TURN server, and hardcodes them into every client. That is the same infrastructure our design
names (a signaling pool, reflectors, a data relay), with the choice of who runs them removed.

---

## §3 The connectivity axis, side by side

| Concern | like-webrtc 1.1.4 | Ours (landed text) |
|---|---|---|
| Rendezvous | one hardcoded server; WebSocket + Noise | a pool of signaling peers found through signed `service-advertisement` (REGISTRY §3b); wrapped (capability-gated) or unwrapped (open, rate-limited) surface (SIGNALING §2.2) |
| **Who vouches for the remote identity** | **the server** — it stamps `remotePublicKey` from its own handshake | **the peer** — every offer, answer and candidate is a `signed-blob` bound to the bucket (SIGNALING §6.3); the peer-id is *derived and compared* from the key |
| **DTLS fingerprint bound to identity** | **no** — the SDP goes unsigned through the server | **yes** — §6.5 *Channel-identity binding* `[security — MUST]`: verify the entity, then pass exactly its SDP to `setRemoteDescription` |
| Carrier reads the handshake | yes | **yes as well** — the blobs are signed, not encrypted (§6.4: *"anyone who can `collect` the bucket can read it"*). §8.4's table says otherwise *(LW-1)* |
| Presence / listening | announce, 30 min TTL, refreshed | none; buckets are reaped after 60 s; endpoint-less profile (NETWORK §6.5.2d) |
| Dial by key, stranger | ✅ (one known server) | the road exists (RELAY Mode F to a held session; T11's `peer` mode), but the **locator** a stranger needs is R-25, unbuilt *(LW-3)* |
| Topic discovery | signed announce, open lookup | `tag` / `secret` / `lobby` as DISCOVERY `rendezvous` candidates (DISCOVERY §5.5); the provider sees only the derived key, never the topic string |
| Glare | perfect negotiation, polite = larger key | perfect negotiation, impolite = lower `peer_id` (§6.5); `pair` pre-assigns |
| Signaling reconnect | ACK + replay of unacknowledged messages | idempotent buckets: non-destructive `collect`, *MUST be prepared to re-`offer`* (§5 pins 1, 3) |
| ICE restart / consent freshness | implemented | glare rule covers it; the mechanics are left to RFC 8445 §7 / RFC 7675 at build (§7.4.1) |
| STUN | three public servers by default | *"Anyone's STUN server works"*; a node MAY serve unauthenticated STUN (§9.3); reflectors advertised in REGISTRY §3b |
| TURN credentials | **static, published** | **none at all**: *"`policy: open` is the only interoperable data-relay deployment"* (REGISTRY §3b.0a); ephemeral credentials are open in `PROPOSAL-SIGNALING-ICE-PROVISIONING-LIFETIME` |
| Relay-only (hide addresses) | `iceTransportPolicy` option | `ice_policy?: "relay"` (NETWORK §6.5.2d) |
| Authentication inside the channel | none beyond DTLS | specified for native connections (§7.4 nonce + identity); on WebRTC the channel carries bare envelopes and the session binding is an open item (the channel companion's §14.2 row b) |
| Admission | key allowlist (`firewall`) | capability grants; DISCOVERY's `decide` draft for admission decisions |

---

## §4 like-webrtc's security posture, analysed

These are findings about a system we do not own. They are recorded so that **we do not repeat them**, not to be
routed anywhere.

**LR-1 ⛔ The rendezvous is the identity authority, so it can impersonate anyone.** `party._relay` writes
`remotePublicKey: rpc.stream.remotePublicKey` into every forwarded message, and the receiving `Signaling._getPeer` /
`_acceptPeer` take that as the caller's identity. That includes the `firewall` check. Nothing signs the SDP, and
nothing binds the DTLS fingerprint to a key. A malicious or compromised server can therefore:

- answer a `connect(K)` itself and terminate DTLS with its own certificate;
- open a second leg to the real K;
- relay between the two.

That is a full man-in-the-middle, and it passes every allowlist. The README's *"Identities. Shareable cryptographic
addresses instead of IP addresses"* holds **only as long as the server is honest**. Its own *Ideas* section lists
*"RPC relay messages must be E2E encrypted between peers"* and *"More cryptographic safety around verifying
announcement signatures locally"* as future work.

**This is the property our SIGNALING §6.5 MUST exists to hold, and it is the clearest lesson in the comparison:**
*a server that introduces two peers must never be the one that vouches for who they are.* Our text gets it right.
The cost of getting it wrong is visible in code that otherwise looks careful.

**LR-2 The client never authenticates the server.** `Signaling._setup` constructs `new SecretStream(true, rawStream,
{ keyPair })` with no expected remote key, and the server also listens on **plaintext `ws://` port 41336**
(`party.js`). The README's *"E2E noise encryption: meaning HTTPS/WSS is redundant"* is therefore false. Without TLS,
an attacker on the network path can stand in for the server, and LR-1 then gives them everything.

**LR-3 The TURN relay is open.** The credentials are constants in `index.js`. Anyone can relay traffic through it, and
its cost falls on whoever runs it. The author's own *Ideas* list names *"Make deploying TURN servers easy … allow app
creators to pay for bandwidth"*. The standard remedy is time-limited HMAC credentials issued per session.

**LR-4 What the server learns.** It sees every topic in plaintext (lookup is unauthenticated and returns every key
under a topic), every pairing, and every SDP and candidate. Through the candidates it learns LAN addresses unless the
browser masks them with mDNS.

**LR-5 Replays and stale presence, minor.** The topic `announce` and `unannounce` signatures cover
`(topic, timestamp)` with a ±5-minute window and no nonce, so a captured message can be replayed within that window.
The README says that an announcement survives an abrupt disconnect for up to its TTL, so a lookup can return a peer
that is offline.

---

## §5 Our stack, audited against the comparison: findings filed

Each finding below is a defect or hole in **our own text**, or a known open item re-confirmed. They are filed in the
open-items ledger. **None of them is worked here.** A ruling is given where fundamentals settle it.

**LW-1 ⛔ privacy: `EXTENSION-SIGNALING` §8.4 claims a confidentiality property the mechanism does not provide.** The
threat-model row *Carrier* says the messages *"are opaque to the carrier and signed end-to-end … The carrier can drop
or delay … but cannot read or forge."* Nothing in the extension encrypts anything. §6.4 itself says *"anyone who can
`collect` the bucket can read it."*

**Ruling, from fundamentals.**

- **Integrity, the security-critical half, holds.** §6.3 signs the deposits and §6.5 binds the fingerprint, so no
  carrier and no observer can substitute a channel. LR-1 does not apply to us.
- **Confidentiality is absent, and the exposure is wider than the carrier.** On the unwrapped surface `collect` is
  unauthenticated, and a `pair` key derives from two **public** peer-ids. So **any third party who knows two
  identities can watch their pair bucket**, learn *that* they are connecting and *when*, and read their
  server-reflexive candidates, which carry **their public IP addresses**. That is a location disclosure about a named
  identity to an arbitrary observer. It is bounded by rate limits and the 60 s window, but it is not bounded by trust
  in the carrier.
- **Two remedies, in two lanes.**
  - ① **Correct the threat-table row now.** The row should say *can read, cannot forge*, and name the third-party
    reader. A false security claim is a defect in its own right, because an implementer relies on it. The edit is
    wording-only: it changes no obligation.
  - ② **Seal the deposits to the counterpart wherever the counterpart's key is known**: `pair` mode, and LW-3's
    listener mode. In `tag` and `lobby` modes the first offer *cannot* be sealed, because the counterpart is not
    known yet. The table must say that, and point to `ice_policy: "relay"` as the mitigation.
  - ② is normative, so it goes **proposal-first**. A sealing design was already drafted in the superseded carrier
    proposal and was not carried forward.
- **Severity:** a privacy property, not an authentication property. It sits below the authentication findings and
  above cosmetic text.

**LW-2 `EXTENSION-NETWORK` §14 says browsers are *always connection initiators*, and §6.5.2d says a browser MAY
publish an endpoint-less, reachable-by-negotiation profile.** The informative table contradicts the normative
section. `EXTENSION-SIGNALING` §6.5 trigger (b) (*"a browser publishes nothing"*) states it as an observation about
one implementation, and reads as a rule.

**Ruling:** §6.5.2d is the design. §14's table should say *cannot accept a socket; reachable by negotiation through a
rendezvous* (wording-only, informative). SIGNALING §6.5's parenthetical should read as the default, not a
prohibition.

**LW-3 Re-confirmed, with one new constraint: the stranger-reachable listener.** Its two pieces are already named:
T11's `peer` rendezvous mode and R-25's intermediary locators (§2 (b)). **T11's constraints stand.** What the
comparison adds is the one T11 does not list:

- **The callers are disclosed, not only the listener.** T11 names that *"presence at a peer-id-keyed bucket
  discloses that P is online."* A public bucket also shows any watcher **every caller's signed identity and
  server-reflexive address**, which is a list of who is trying to reach P, and from where.
- **Ruling:** a deposit in `peer` mode **MUST be sealed to P's key**. The caller always holds that key, because it
  is dialing it. Sealing leaves the watcher only *that someone called*. The same applies to a Mode-F-carried offer,
  where the relay is the watcher. This is the LW-1 ② remedy applied where it is cheapest and most needed.
- **Admission stays with the listener's grants** (DISCOVERY §2, the `decide` draft), never with the rendezvous.
  like-webrtc's `firewall` is the right idea placed at the wrong party.

**LW-7 Stale: `GUIDE-NETWORKING-MODEL` §4a.3** still introduces `PROPOSAL-PEER-TRANSPORT-SET` as *"DRAFT, not
ruled"*. Its record landed in `EXTENSION-NETWORK` §6.5.1c; what remains open is R-25. Wording-only, but this is the
page a reader opens to find out what to build against.

**LW-4 Re-confirmed, already open: TURN has no credential mechanism.** In practice our *"`policy: open` only"* and
like-webrtc's published static credentials are **the same deployment**: an open relay. The fix is RFC 8489's
long-term credential with time-limited HMAC credentials, minted by the party that pays for the relay. It already has
its home, `PROPOSAL-SIGNALING-ICE-PROVISIONING-LIFETIME` §1.2a. **What the comparison adds:** a working system
shipped without this and published its key, so *"open is the only interoperable deployment"* is not an edge case. It
is where every deployment starts.

**LW-5 Re-confirmed, already open: no core session runs inside a WebRTC channel.** NETWORK §6.5.2d carries bare
envelopes, and the channel companion's §14.2 row b records it. Today the identity binding on the browser leg rests
entirely on §6.5's signed SDP. That is sound against the carrier, but it means **the peer is authenticated once, at
setup, by the signaling exchange, and never inside the channel.** like-webrtc has the same shape with a weaker setup.
No new action; the comparison raises its priority.

**LW-6 Stale: `EXTENSION-DISCOVERY` §10** still calls the WebRTC transport *"currently a DRAFT proposal"*. The same
document's §3.4 now says the landed rendezvous backend reaches browsers. Wording-only.

**Not findings, and the reason:**

- *ACK/replay of signaling messages.* Our idempotent buckets make re-offering safe without a per-message ACK
  protocol. That is a design difference, not a gap.
- *Default public STUN servers.* Naming third-party servers in a spec puts a company into the protocol. A deployment
  advertises its reflectors (REGISTRY §3b). Correct as it stands.

---

## §6 Leet Social, the application

### §6.1 What it is, read from its bundle

- **Identity:** one key pair per browser, kept in browser storage. No multi-device identity *(read: `localStorage` /
  IndexedDB use; key handling downstream not traced)*. A rich self-asserted profile (picture, age, gender, country,
  languages, MBTI type).
- **Transport:** a full mesh of direct WebRTC data channels, one per pair of peers, capped at 500 sessions. Everything
  rides one channel as JSON messages with a `type` field (≈ 50 types).
- **Direct messages** and **private groups.** A group's id is a **public key**. The group **owner holds the secret
  key** and signs every **state revision**: name, members, `mutedChat`, `mutedAudio`, `kicked`, `banned`, picture.
  The highest valid revision wins.
- **Public rooms**, Clubhouse-style: owner-signed state with a welcome message, *seats*, *raise hand*, seat approvals.
  **A public-room directory is gossiped peer to peer** (`public-room-directory-request` / `-update`), with no server.
- **Messages** are **signed by their author** over `(roomId, authorId, id, text, kind, replyTo, quoteId, createdAt)`
  with a domain tag (`leet-room-text-v1`). So **replies and quotes** are signed references.
- **Fan-out:** a receiver forwards a message to each connected member not yet in its `forwardedTo` list, which is a
  flood with a seen set. Each member verifies the author's signature.
- **Reactions, edits and deletes** (`room-action`) are **not signed**. They are accepted only from a **directly
  connected** member who is not banned, kicked or chat-muted, and they are **not forwarded**. *(Whether the UI checks
  that the actor of an edit or delete is the message's author: not established.)*
- **History:** in a private group, history is accepted **only from the owner**, pushed over the channel message by
  message. *(Whether historical messages are re-verified against their authors' signatures on that path: not
  established.)*
- **Attachments and profile pictures** are chunked over the data channel, with pause, resume and abort.
- **Calls:** voice, camera and screen share as WebRTC media tracks on the same peer connection. Also a soundboard,
  per-member mute, and file-audio streaming.
- **Presence and typing indicators** are live messages, never stored.

### §6.2 Against our corpus

The CHAT proposal is a DRAFT. FEED is our one landed social convention. What each Leet feature rests on, or would
rest on:

| Leet feature | Our status | Rests on, or the hole |
|---|---|---|
| Direct message | drafted (CHAT §2–§6) | each author writes under their own prefix; readers form the union; SUBSCRIPTION for live updates (ladder step 2) |
| Signed message | drafted (CHAT §3) | `system/signature`; already stronger than Leet's, because the message is a content-addressed entity |
| Reply | **landed** for feeds (FEED §2.3, pinned refs); drafted for chat (`reply_to`) | — |
| Quote | **open** (FEED §12 F-9, *"expressible two ways and assigned neither"*) | a reference variant; step 4 |
| Repost / boost / forward | **absent** in both | FEED §6 mirror is republication, not a boost; step 4 |
| Reaction | **absent** (CHAT §11 defers it) | step 4; see §7 (a) |
| Edit | **landed** for feeds (FEED §7.5: a new entry referencing the old); deferred for chat | — |
| Delete | **deliberately absent**: FEED-R21, *removal is unpublication and MUST NOT be presented as deletion* | Leet's unsigned *delete* promises what no P2P system can enforce; ours is the honest form |
| Group membership / moderation | drafted (CHAT §6 membership-op log); kick and the role names ruled in `ARCH-RULINGS-CONNECTIVITY-AND-CHAT-BUILDABILITY` C1–C3, **not yet folded into the draft** | GROUP / ROLE; exclusion is ROLE §6 |
| Mute (chat / audio) | absent | step 4 (a role or exclusion scope) or step 6 (local only) |
| Owner-held group key | ENCRYPTION §8 *group (static key-wrap)*, best-effort; *"Sessions / chat / multi-peer key-agreement are OUT"* | the hardest stage, deliberately last |
| Public-room directory | absent | the forum's open navigation problem (social-tier roadmap stage 3); topic-as-hash |
| Fan-out | pull per author plus subscription; aggregation (RELAY Mode A) deferred | same scaling class as Leet's mesh |
| History sync | readers pull each author's prefix and anchor on a `head-pin` | needs no owner. Leet's owner push makes the owner a single point of truth *and* of forgery |
| Typing / presence | absent (CHAT §11 deferred) | live-only; step 5 or 6, never a stored record |
| Attachments | `EXTENSION-CONTENT` blobs and chunks; references in CHAT / FEED | resume is substrate behavior, not a convention |
| Profile / avatar | ruled (a live-addressed FEED §5 collection: `cover` = avatar, `title` = name), **not written** | step 4 |
| Calls / screen share | **out of scope** by the interaction landscape's ruling | see §8 Q2 |

---

## §7 What we can learn, and what we should not copy

**Adopt (each one names its rung):**

- **(a) One signed *response* family for feed and chat together.** Leet hand-rolls reply, quote, reaction, edit and
  delete as five message types, two of them unsigned. In our model every one of them is **a signed entry that
  references another entry**: FEED §2.3 already does this for reply and §7.5 for edit. Quote (F-9), reaction and
  repost are the same shape with a different relation. **One format serves feeds, chat and the forum**, and FEED and
  CHAT stop diverging (CHAT's F-5 question). Ladder step 4. **This is the single highest-value piece of work the
  comparison surfaces for the app tier.**
- **(b) Keep the owner model as a degenerate group, not a second mechanism.** Leet's owner-signed revisions are
  simple, and for a small private group they are what people expect. In our terms that is a GROUP whose governance is
  1-of-1. Leet's *highest revision wins* also lets an owner sign two different revisions with the same number and
  show each half of the room a different membership. A `predecessor` chain makes that detectable. **The owner is
  ours already. The equivocation is theirs.**
- **(c) Live-only signals stay live.** Typing, presence, *raise hand* and call state are messages over the open
  channel, never stored records (step 5 or 6). Leet does this right. CHAT §11 should say so rather than defer it as a
  tier.
- **(d) Signaling robustness as conformance material.** Leet's test list (glare during a reconnect, candidates that
  arrive before the offer, a media offer ignored during glare and replayed) is a good list of **adversarial schedules
  for the §11.5 gates**. Ours specify outcomes; these are the schedules that break outcomes.

**Do not copy:**

- a rendezvous that vouches for identity (LR-1);
- unsigned actions accepted on the strength of who your direct neighbour is (they cannot be forwarded, and so they
  cannot reach anyone the actor is not directly connected to);
- history accepted from a single authority with no per-message proof;
- *delete* as a promise;
- static or published relay credentials.

---

## §8 What fundamentals do not settle: the open decisions

- **Q1. Open the stranger-reachable listener track (T11's `peer` mode + R-25's locators + LW-3's sealing)?** It
  is the one thing like-webrtc offers that we cannot do yet. Its design is already argued; only the sealing
  constraint is new. It touches SIGNALING and NETWORK, both landed, so it goes proposal-first and needs a
  round of independent implementations.
- **Q2. Do real-time calls enter scope?** The substrate cost is small. Once the `RTCPeerConnection` exists, a media
  track is one transceiver and one renegotiation. **But each renegotiation goes back through the rendezvous** unless
  renegotiation is carried **in-band over the established data channel**. That is a design question worth answering
  for data too: after the first connection the server would never be needed again. The interaction landscape ruled
  real-time media out. This comparison does not overturn that; it prices it.
- **Q3. Chat's place in the order.** The social-tier roadmap ranks *feed → reply/thread → forum → private groups*.
  Leet shows what a chat product needs, and most of it is (a) above plus the CHAT draft's unfolded rulings. The
  response family (a) serves all three, so it is the natural first piece of work whichever comes next.

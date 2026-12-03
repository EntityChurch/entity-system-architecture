# PROPOSAL — `EXTENSION-SIGNALING`: the carrier can read the handshake, so seal it and say so

**Status:** DRAFT 1 (2026-11-11)
**Proposes:**
- **① correct three sentences** in `EXTENSION-SIGNALING` that claim the carrier cannot read the exchange;
- **② seal every coordination deposit to the counterpart once its key is known**, using `EXTENSION-ENCRYPTION`'s
  existing `peer` mode, and carry the sender's encryption key in its first deposit so the reply can be sealed;
- **③ reconcile four stale passages** that say a browser peer cannot be reached.

**Target:**
- `specs/extensions/EXTENSION-SIGNALING.md` 1.3 → 1.4: §1 (the *never learns* sentence), §6 preamble, §6.2–§6.4
  (the sealed form and how a bucket is read), §6.5 (trigger (b)'s parenthetical), §8.4 (the *Carrier* and *service*
  rows), §8.5.
- Wording only, version per `SPECIFICATION-FORMAT` §9.2 at the fold: `EXTENSION-NETWORK` §14,
  `EXTENSION-RELAY` §6.2.1, `EXTENSION-DISCOVERY` §10, `guides/GUIDE-NETWORKING-MODEL.md` §4a.3.

No core change. No new operation, type, capability or error code. **One optional field**, `enc_key`, on the
`webrtc/offer`, `webrtc/answer` and §6.1 coordination entities. `EXTENSION-ENCRYPTION` §4.4 gains one resolution
source (O-4).

**Rests on:**
- `EXTENSION-SIGNALING` §3.2 (`pair` derives from two public peer-ids), §5 (non-destructive `collect`), §6.3 (the
  `signed-blob`), §6.4 (*"anyone who can `collect` the bucket can read it"*), §6.5 (the channel-identity binding and
  the trickle-under-a-settled-`session_id` gate), §8.1 (wrapped vs unwrapped surface);
- `EXTENSION-ENCRYPTION` §4.1 and §4.4 (the `system/encryption-pubkey` entity and how a sender finds it), §7 (mode
  `peer`: non-interactive hybrid encryption to one recipient), §7.4 (sender authentication);
- `EXTENSION-NETWORK` §6.5.2d (the endpoint-less, reachable-by-negotiation profile), §10.3 (`establish_live`);
- `EXTENSION-RELAY` §3.1 (Mode F), §6.2.1 (delivery down a held session).

**Term:** seal — encrypt to one recipient with `EXTENSION-ENCRYPTION` §7 `peer` mode; ENCRYPTION names the mode, not the act on a bucket deposit
**Term:** sealed deposit — a bucket deposit whose content is a `peer`-mode encrypted entity addressed to the counterpart, with the `signed-blob` inside it
**Term:** unsealed — a deposit that is a bare §6.3 `signed-blob`, as every deposit is today
**Term:** counterpart key — the counterpart's `system/encryption-pubkey` (ENCRYPTION §4.1), never its signing key
**Term:** first deposit — the first entity a peer posts under a `session_id`; SIGNALING has no word for the one that must carry `enc_key`
**Term:** first offer — a first deposit that is a `webrtc/offer` or a §6.1 offer
**Configuration space:** none. Whether to seal is not a choice: it follows from whether the sender holds the key.
**Rationale:** `EXPLORATION-LIKE-WEBRTC-AND-LEET-SOCIAL-A-BROWSER-LISTENS-THROUGH-A-RENDEZVOUS-AND-THE-SERVER-THAT-INTRODUCES-MUST-NOT-BE-THE-ONE-THAT-VOUCHES`
§5 (LW-1, LW-2, LW-6, LW-7) · register `CN-20`.

---

## 0. The defect

`EXTENSION-SIGNALING` says three times that the carrier cannot read the exchange:

- §1: *"It never decodes an entity payload and never learns who met whom beyond a hash."*
- §6 preamble: *"ordinary signed entities, opaque to the carrier"*.
- §8.4 *Carrier*: *"Messages are opaque to the carrier … The carrier can drop or delay … but cannot read or forge."*

**Nothing in the extension encrypts anything.** A deposit is a `signed-blob` (§6.3), and §6.4 says it directly:
*"anyone who can `collect` the bucket can read it."*

**The integrity half is right and stays.** §6.3 signs every deposit and §6.5 applies only verified SDP, so no carrier
and no observer can substitute a channel. A rendezvous that vouches for identity, as in the system the rationale
studied, can intercept every connection; this one cannot.

**The confidentiality half is false, and the exposure is wider than the carrier.**

- On the unwrapped surface `collect` is unauthenticated (§8.1).
- A `pair` key derives from two **public** peer-ids (§3.2).
- So **anyone who knows two identities can derive their bucket and read it.** That tells them *that* the two are
  connecting and *when*. It also gives them the server-reflexive candidates, **which carry both peers' public IP
  addresses.**
- §1's *"never learns who met whom beyond a hash"* fails for the same reason. The hash is a deterministic function of
  public inputs, so any party can test a candidate pair against it. §8.4's own *service* row already admits this
  (*"It learns that two peer-ids are pairing"*).

**Severity:** a privacy property, not an authentication property. It discloses the location of a named identity to
an arbitrary observer, bounded by §4's rate limits and the 60 s TTL, **but not bounded by any trust in the carrier.**
**A false security sentence is a defect in its own right**, because an implementer reasons from it.

---

## 1. ① The sentences, corrected

| Where | Now | Becomes |
|---|---|---|
| §1 | *"never learns who met whom beyond a hash"* | *learns which pair is meeting whenever the pair is known to it, because a `pair` key is a deterministic function of two public peer-ids; for `tag` / `secret` / `lobby` it sees only the derived key* |
| §6 preamble | *"ordinary signed entities, opaque to the carrier"* | *ordinary signed entities, **sealed to the counterpart once its key is known** (§6.2a); a deposit made before that is readable by anyone who can `collect` the bucket* |
| §8.4 *Carrier* | *"cannot read or forge"* | *cannot forge (§6.3, §6.5). It — and anyone who can `collect` — can read an unsealed deposit; §6.2a seals every deposit made once the counterpart key is known. Choose a carrier you trust as a carrier.* |
| §8.4 *service* | unchanged in substance | add: *a `pair` key is testable by anyone holding two peer-ids* |

---

## 2. ② The seal: new §6.2a

**Rule `[cross-peer seam — MUST]`.** A peer that holds the counterpart's `system/encryption-pubkey` (`EXTENSION-ENCRYPTION`
§4.1) **MUST** deposit the `signed-blob` sealed to it: an `EXTENSION-ENCRYPTION` §7 `peer`-mode encrypted entity
whose plaintext is the §6.3 `signed-blob`, unchanged. A receiver **MUST** accept both sealed and unsealed deposits.
On a sealed deposit it decrypts, then verifies the inner `signed-blob` exactly as §6.3 and §6.4 already require,
**and a deposit that fails either step MUST NOT be read as anything** (the §6.3 no-fallback rule, extended one layer
out).

**The sender carries its own key.** A peer's **first** deposit under a `session_id` **MUST** carry its
`system/encryption-pubkey` entity in `enc_key`, inside the signed content. That is ENCRYPTION's **Tier A** key
(§4.1): the peer's own key, authenticated here by the §6.3 signature instead of by the invariant-pointer
signature, and with the same authority, because both are the peer's V7 key signing the same entity. From then on
the counterpart holds it, and every deposit after the first is sealable in both directions.

**This rests on Tier A alone, deliberately.** ENCRYPTION's Tier C is resolved through `EXTENSION-IDENTITY`, and a
signaling handshake must not depend on an identity layer to protect a connection the core authenticates without one.

**What that gives, mode by mode.**

| Mode | Counterpart key known before the first deposit? | What a `collect`-er can read |
|---|---|---|
| `pair` | usually: a known contact's key is held from prior contact or a registry binding (ENCRYPTION §4.4) | nothing but sizes and timing once both sides hold keys; the first offer only if the key was not held |
| `tag` / `secret` / `lobby` | no; the counterpart is unknown until it is collected | **the first offer only**, never a candidate (below) |

**Why no candidate is ever readable on the WebRTC leg.** §6.5 already forbids a peer to post a `webrtc/candidate`
under a `session_id` it has not settled on, meaning it has answered or had its own offer answered. By then each side
has collected the other's first deposit, so each holds the other's key. **So every candidate, the entities that
carry IP addresses, is sealed. In every mode, with no new gate.** The residual exposure in `tag` / `secret` /
`lobby` is the first offer's SDP: a DTLS fingerprint, which is useless without the private key, and ICE credentials.

**On the native leg (§7)**, candidates are not gated on settlement. The rule is the same (seal when the key is held),
and the residual exposure is any candidate posted before the first deposit is collected. **Open item O-1** below.

**Placement: the signature is inside the seal.** Sealing a signed blob, rather than signing a sealed one, keeps the
sender's identity out of the bucket. That matters wherever the caller's identity is not already implied by the key.

---

## 3. ③ The browser passages, reconciled

`EXTENSION-NETWORK` §6.5.2d is the design: *"A peer with no listening socket MAY also publish"* an endpoint-less
profile that *"advertises reachability by negotiation"*. Four passages still say otherwise.

| Where | Now | Becomes |
|---|---|---|
| NETWORK §14 table, *Inbound connections* | *"Cannot accept — browser sandbox prevents listening"* | *Cannot accept a socket; **reachable by negotiation** through a rendezvous or a relay it holds open (§6.5.2d; `EXTENSION-RELAY` §6.2.1)* |
| NETWORK §14, *Initiation asymmetry* | *"Browser peers are always connection initiators. They cannot accept inbound connections."* | *A browser peer initiates every **transport** connection; it can still be **reached** by a peer that negotiates through an intermediary it holds a session with* |
| SIGNALING §6.5 trigger (b) | *"(both browsers — a browser publishes nothing …)"* | *(… a browser that publishes no `webrtc` profile — the default, and the case this trigger serves)* |
| RELAY §6.2.1 opening | *"browser peers are always connection initiators and cannot accept inbound connections"* | *a browser peer holds no listening socket; the rule below is how it is reached* |
| DISCOVERY §10 | *"WebRTC transport. Currently a DRAFT proposal"* | removed; §3.4 already states the landed rendezvous backend is browser-reachable |
| GUIDE-NETWORKING-MODEL §4a.3 | *"`PROPOSAL-PEER-TRANSPORT-SET` (DRAFT, not ruled)"* | *its record landed in `EXTENSION-NETWORK` §6.5.1c; the intermediary locators (R-25) did not* |

**None of these changes an obligation.** They remove text that contradicts the normative section beside it, and a
reader who meets the contradiction first builds to it.

---

## 4. Open items

- **O-1 Native candidates before key exchange.** §7's symmetric punch posts candidates without waiting for
  settlement. There are two options:
  - (a) accept the residual and state it in §8.4;
  - (b) gate native candidates on holding the counterpart key, at the cost of one round trip.
  - **Lean (a) for `pair`**, where the key is normally held from prior contact, so the residual is rare and the
    round trip is not.
- **O-2 Where a sender finds a known contact's encryption key without a connection.** ENCRYPTION §4.4's discovery
  reads the recipient's tree, which needs a connection. A cached key from prior contact covers the common case. The
  general answer is the same record R-25 is about: a peer-id-keyed, self-authenticating statement any party may
  serve. **Not designed here;** a sender without the key falls back to an unsealed first offer, which §2 already
  allows.
- **O-4 ENCRYPTION §4.4 gains a source.** A key carried in a verified signaling deposit is a resolution source §4.4
  does not list today. It is valid **for that session's counterpart only**. It is a Tier A key reached by a
  different road, and it is never cached as *the* recipient's key over a published one. ENCRYPTION's authors
  should rule that last clause. This proposal leans **session-scoped, never cached**: a cached key would outlive a
  rotation the recipient published.
- **O-3 The first offer's SDP in `tag` / `lobby`.** Its ICE credentials let an observer craft connectivity checks.
  The DTLS fingerprint binding still prevents any channel being taken, so the remaining effect is noise. State it;
  do not design around it.

---

## 5. Conformance

The fold adds checks to the SIGNALING check set's requirements (`GUIDE-EXTENSION-DEVELOPMENT` §7). Arch owns the
requirements, not the vectors:

- **S-SEAL-1** a deposit made while holding the counterpart key is sealed, and an observer that collects the bucket
  cannot recover any candidate;
- **S-SEAL-2** a sealed deposit whose inner `signed-blob` fails §6.3 is not read as anything;
- **S-SEAL-3** a receiver accepts an unsealed first offer and seals its answer;
- **S-SEAL-4** on the WebRTC leg, in `lobby` mode, no `webrtc/candidate` is collectable in readable form.

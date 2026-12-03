# EXPLORATION — the session and its layers, audited against the protocols that already solved them

**Question.** The core is getting a mandatory, mutually authenticated, encrypted session. Before it is built, three
things have to be true, and none can be assumed: **the session is right** — it has every property the established
secure-channel protocols learned to need, usually by being attacked; **the core is secure standing alone** — a peer
that implements only the core can verify an identity, authorize a request and keep a conversation confidential, with
nothing above it; and **each extension has one security job** — no layer relies on a property another layer does not
provide.
**Method.** The design under review (the core session proposal's second revision, its extension companions, and the
landed extensions) was compared, mechanism by mechanism, against four families of established systems, each read
against a fixed checklist; every finding was stated as a concrete attack or interoperability failure against quoted
text; every claimed absence was checked by a named search before it was stated. A fifth pass mapped every security
property each extension claims or relies on against the layer that would have to provide it. The results changed the
design; this document records what was compared, what was found, and what was decided, so the reasoning does not
have to be rebuilt.
**Status:** exploration — the findings are acted on by the core session proposal's third revision and
`PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED`.
**Kind**: exploration · **Authority**: none; the proposals and, after the fold, the specifications are.

---

## §1 First principles — what the core must give on its own

A protocol whose core is small and whose capabilities are extensions has one obligation the extensions cannot carry
for it: **whatever a peer needs in order to trust anything at all must be in the core**, because a peer that adopts
only the core has nothing else. Working from what an entity protocol is for — peers that hold signed, addressed
state and grant one another capabilities over it — the core must guarantee, alone:

1. **Who is at the other end.** Each end of a connection knows the other's key, and the caller knows it is the key of
   the peer it meant to reach.
2. **That nobody else read or changed what crossed.** Confidentiality and integrity of everything after the
   exchange, and detection of truncation.
3. **That a request carries authority its author holds** — through a chain none of whose links has been withdrawn.
4. **That a request is for this receiver, now, once.** A signed request is a statement that can outlive its
   connection; without an audience, a lifetime and a repeat refused, every copy of it is a live request.
5. **That an answer answers the question asked, from the peer asked.**
6. **That a key, a statement or a signature means only what its holder decided.** A key that can be made to sign
   something its holder did not decide on is a key whose every signature is in doubt.
7. **That trust can be withdrawn** — from a capability, and from a key.

Each is either provided by the core or not provided at all; an extension that "adds" one of these is adding it only
for peers that install it, and a property that holds only between peers that both opted in is not a property of the
protocol. Everything else — reaching a peer, carrying a message for someone, keeping a message private from whoever
carries it, binding keys to a person — is a capability built on these seven, and belongs to an extension.

**Seven principles fell out of the comparison**, each with the system that taught it:

| principle | taught by |
|---|---|
| A protection that can be negotiated off is removed by whoever is on the path | STARTTLS stripping; export-cipher downgrades; a peer-to-peer system whose encryption flag was never set |
| A channel's authentication is a statement about its peer, never about what the peer forwards | TLS-terminating proxies; Tor's link versus relay cells; a federation server's injected metadata |
| Reliability belongs below encryption, unless you are prepared to build QUIC | TLS over TCP; QUIC's packet/stream split. (DTLS 1.3 acknowledges only its handshake, and WebRTC runs its reliability *above* DTLS, so DTLS is not evidence either way — see *Corrections*) |
| MUST-ignore is right for extensibility and wrong for restriction | macaroons, Biscuit, X.509 critical extensions, JOSE `crit` |
| A revocation is a fact that only accumulates, and it must be the one thing the verifier reads | certificate revocation lists; UCAN; the soft-fail history of OCSP |
| The only party that can speak for a key without a third party is the key itself | OpenPGP's self-signed revocation |
| A signer decides on a decoded statement, never on a hash it was handed | clear signing in hardware wallets; a 2025 multisignature loss in which every signer was honest and blind |

## §2 The channel — TLS 1.3, DTLS 1.3, QUIC, SSH, IKEv2/ESP

**The shape holds.** An ephemeral-only Noise `NN` exchange with each identity bound by a signature over the final
handshake hash is the construction of TLS 1.3's `CertificateVerify` and of SIGMA, IKEv2's ancestor. It gives forward
secrecy, key confirmation (each proof arrives under keys only the two ends hold), no unknown-key share or misbinding
(the hash covers both ephemerals), and — because no static Diffie-Hellman key exists — no key-compromise
impersonation. Identities travel encrypted in SIGMA-I order: the initiator is hidden from an active attacker; the
responder, as in TLS, is revealed to whoever dials it.

**Against the named attacks** of the last fifteen years:

| attack | mechanism | the design |
|---|---|---|
| Renegotiation, triple handshake | splicing a handshake onto a session; secrets not bound to the transcript | prevented — no renegotiation, no resumption; proofs bind the full hash |
| Lucky13, POODLE | CBC padding and timing oracles | prevented — AEAD only; a failed decryption ends the session silently |
| FREAK, Logjam, version fallback | downgrade to a weaker group or version | prevented — the offer is in the hash; an initiator never narrows its offer after a failure |
| Raccoon | timing on stripped leading zeros of a DH secret | prevented — fixed-length X25519 output |
| ALPACA | a key accepted by another protocol | mostly prevented — the protocol label is in the hash, proofs are typed; **a protocol identifier on the wire was missing** |
| SLOTH | transcript collisions on weak hashes | prevented — SHA-256 |
| Selfie / reflection | one key in both directions | prevented — directional cipher states; `role` in the proof |
| SMACK, CCS injection | a state machine that accepts skipped messages | prevented in text — a strict flight grammar; the remaining risk is implementation, which the active-adversary harness tests |
| Terrapin (SSH, 2023) | unauthenticated handshake-phase messages and sequence numbers that survive the key exchange | prevented — Noise nonces start at zero at `Split()`, and the flight grammar admits nothing else |
| Nonce reuse | re-encrypting on retransmission | prevented — but see the first finding below |

**What it was missing** (each now ruled in the core proposal's third revision):

1. **The second transport class was wrong in a way a type byte cannot fix.** On transports that drop or reorder,
   the design used one sequence number as both the AEAD nonce and the delivery order, and retransmitted identical
   ciphertext. An acknowledgement then had no place — an empty message was the close — and an acknowledgement-only
   message either has to be acknowledged itself (an endless loop on an idle connection) or, lost, is a permanent gap.
   QUIC solves this with a reliability layer inside the session (packet numbers are never reused; data is resent in
   new packets; delivery order is a separate offset; acknowledgements are never acknowledged). **TLS solves it by
   having no reliability layer at all**: the transport beneath it is reliable. *Decided:* one transport class, an
   ordered byte stream; the one binding that is not natively a stream (HTTP) provides one beneath the session.
2. **No byte format for transport messages, and no record type.** Decided: a two-byte length and the ciphertext; inside,
   a TLS 1.3–style plaintext — body, a type byte (data, close), zero padding.
3. **Close was one-directional.** Decided: two phases, as TLS's `close_notify` and SSH's channel close — drain (refuse
   new requests with a code), send close, read until the other side's close; a transport that ends otherwise was
   truncated.
4. **The retry check was at the wrong end.** Under `NN` the prologue enters only the handshake hash; a forged offer or
   retry is caught by the initiator when `M2`'s tag fails, not by the responder. Decided: the initiator decrypts and
   aborts; a fresh ephemeral after a retry, as TLS requires a new key share.
5. **No pre-authentication bounds.** No handshake deadline, no bound on half-open sessions, and a sixteen-megabyte
   frame bound applied to an unauthenticated sender. Decided: four MUST bounds (unestablished sessions, deadline,
   pre-establishment size, handshake rate), from SSH's `MaxStartups` and `LoginGraceTime` and IKEv2's half-open
   threshold.
6. **No post-quantum protection.** TLS and SSH both ship hybrid exchanges by default; an `X25519`-only session recorded
   today is readable by a future quantum computer. Decided: the only suite is a hybrid — the Noise hybrid
   forward-secrecy extension with ML-KEM-768.
7. **Three round trips to an authenticated session**, where TLS 1.3 needs one. The responder's proof covered the
   initiator's hello, which forced the second round trip; once every declaration travels inside the authenticated
   session, the proof needs only the handshake hash. Decided: the responder proves itself in the flight that
   completes the exchange.

## §3 Peer-to-peer channels and relays — Noise, WireGuard, libp2p, SSB, Syncthing, DERP, Tor, Hypercore, Matrix, Radicle

**Identity binding.** Noise binds identity through static Diffie-Hellman; this design's identities are signature keys,
so it binds by signature over the handshake hash — a justified divergence that avoids converting a signing key to a
Diffie-Hellman key (as Secure Scuttlebutt does) and keeps key agility. libp2p signs its static key once and reuses the
signature across sessions; this design signs per session, which is non-deniable and is recorded as such.

**Negotiation.** libp2p's plaintext, unauthenticated negotiation of the security protocol is a downgrade surface; this
design's offer is in the hash and is never narrowed. **A deployed peer-to-peer system disclosed in 2026** that its
traffic after a working handshake had always been sent in clear — a flag that meant *handshake complete* in one layer
was read as *stop encrypting* in another — and that the handshake never proved possession of the key a node claimed.
It was found because an independent implementation could not interoperate, and **it could not be fixed in place,
because the protocol had no version negotiation.** Each lesson is taken: no plaintext mode to forget to leave; identity
bound to proven possession and checked against the dialed peer; a suite selector and a protocol version byte from the
first byte; and a conformance harness that sits on the path, because **an honest-peer probe cannot see that
encryption is off.**

**Relays — the hypothesis tested: a relay is a transport, not a party.** Every system here that relays interactive
traffic without reading it runs the endpoints' own channel through the relay: libp2p's Circuit Relay v2, Tailscale's
DERP, Syncthing's relays, SSB rooms, Hyperswarm's blind relay, Tor's circuits. **The design did the opposite at one
point**: its relay's last hop wrote the carried envelope into the relay's own connection to the destination, which then
could not tell it from something the relay wrote — so the new session would have authenticated a stranger's bytes as
the relay's, and a forged response carried to a destination with a request outstanding to that relay would have
arrived on the right connection from the right peer. Tor separates link cells from relay cells; DERP labels each packet
with its source; libp2p hands the endpoints a stream. *Decided:* a session carries only frames its peer authored;
carried material is the content of a frame the carrier authored; interactive relaying is a byte-stream circuit the
endpoints run their session through; store-and-forward carries sealed statements.

**What else this family taught.** WireGuard re-runs its handshake every two minutes, which heals a leaked session
key; a deterministic `Rekey()` does not heal. Decided: a fresh exchange within 24 hours (MUST), one hour recommended.
WireGuard and SSB answer nobody who does not already know whom they are dialing; that stealth is recorded as a
future suite, not a property of this revision. A relay's assertion of who is dialing is metadata, never authority — the
lesson of a federation server's injected device lists (2022). And a relay learns who talks to whom; the register says
so.

## §4 Messages and objects — Signal, MLS, HPKE, COSE/JOSE, DIDComm, OpenPGP, age, Olm/Megolm, Nostr

**The job split holds against every system surveyed.** Each separates the hop (TLS, Noise) from the message or object
(the Signal Protocol, MLS's `PrivateMessage`, DIDComm, OpenPGP, age, Nostr's gift wrap), and each object layer assumes
an untrusted carrier. **The core session protects the hop; the encryption extension protects what rests or travels
without a live session to its reader; conversations among identities are a third thing**, and every system that does
them well uses a ratchet or a group key schedule — MLS is the standard one.

**What was missing:**

1. **No sealed request.** The core's register assigned confidentiality from carriers to the encryption extension; the
   relay extension did the same; the encryption extension encrypted one entity and had no construction for a request,
   an envelope or a response. *Decided:* seal the **whole signed envelope** with HPKE base mode — sign, then encrypt,
   the recipient named inside the signature (the request's `audience`), the sender inside the ciphertext, which is the
   fix for Davis's surreptitious forwarding and the order MLS, JOSE's guidance and DIDComm use. Base mode, not auth
   mode: auth mode puts the sender's key in the clear and, by RFC 9180's own analysis, lets a stolen recipient key
   forge messages from anyone. A post-quantum hybrid KEM, because a sealed statement held in a store is exactly what a
   recording adversary keeps.
2. **The key a sender sealed to could be chosen by whoever served the directory** — one tier of key selection checked
   no signature at all. That is the failure behind a messaging network's 2022 injected-device attack and a platform's
   key directory before key transparency. *Decided:* a key is used only through a signature chain from the anchor the
   sender already holds for the recipient; a sender never falls back to a weaker tier for a recipient it has resolved;
   a revocation counts only when signed.
3. **Attribution could be stolen.** The design signed the *ciphertext*, after encryption, and named the sender nowhere
   inside it: anyone holding the ciphertext could re-sign it and be credited with it — the classic encrypt-then-sign
   failure, and the first half of a 2016 attack on a deployed messenger. *Decided:* sign, then seal; the outer
   signature is removed; a group statement binds its full recipient set.
4. **A hand-built KEM-DEM** where HPKE exists, and a deduplication claim made false by random nonces. *Decided:* HPKE;
   the claim deleted.
5. **End-to-end messaging.** *Decided:* adopt MLS (RFC 9420), with a post-quantum suite once one is specified (RFC 9420's suites are classical — see *Corrections*); a separate per-device MLS signature key
   certified by the identity layer, which acts as MLS's authentication service; never sign MLS structures with the
   core identity key.

## §5 Authorization, freshness and revocation — Kerberos, DPoP, SigV4, JWT, macaroons, SPKI, UCAN, ZCAP, Biscuit, X.509, TUF, Roughtime

**The design's centre holds**: capabilities bound to their holder, the verifier as the root of trust, a bounded window
with a replay record (Kerberos's authenticator cache, DPoP's `jti`), an audience inside the signature (DPoP's `htu`,
SigV4's credential scope), and revocation at every link (X.509 path validation, UCAN, Biscuit). One property is
stronger than any certificate system's: **the root peer is the only verifier of a chain rooted at it**, so a revocation
has exactly one place it must reach, and there is no remote responder to soft-fail.

**What was missing:**

1. **The clock.** A non-decreasing clock persisted across restarts freezes forever after one bad forward step; a
   receiver that did not persist it could admit an old request again after restarting with its clock set back —
   Kerberos's restart rule assumes the clock does not go backward. *Decided:* a durable high-water lease required of
   every receiver; a monotonic clock that does not adopt a large step; a re-anchor by the peer's administrator that discards every record.
   Every arm fails closed.
2. **Four expiry inequalities.** *Decided:* one predicate, `start < end ∧ start − S ≤ now < end + S`, with a skew
   bounded by a protocol constant.
3. **A delegator could not revoke what it granted** — the verifier required a revoke capability it had never given.
   *Decided:* UCAN's rule; any granter on a chain may revoke its link.
4. **Restrictions failed open.** Unknown delegation caveats were *"not enforced by peers that do not understand them"*.
   *Decided:* a restriction not understood denies; only allowances are ignorable.
5. **Three local soft-fails** — a revocation opt-out that still answered success, a cached "not revoked", and
   revocation by unbinding a path that rebinding undoes. *Decided:* all three removed; markers are the only revocation
   authority and only grow.
6. **No way to stop trusting a key.** *Decided:* a key's own signed revocation, accepted from anywhere and kept
   forever, and a local deny entry, both checked wherever the key is verified.
7. **Signed statements with seven freshness rules.** TUF's attack list — arbitrary data, freeze, rollback,
   fast-forward, mix-and-match — read against every superseding signed record. *Decided:* one rule — a statement
   counts only if it verifies against a signer entitled to make it; a superseding type carries a sequence number and an
   expiry, and a consumer persists the highest it has seen. Separately, a signature is verified before it is stored, so
   a junk signature cannot squat the slot a genuine one needs.
8. **Multi-signer issuance.** A signing rule strict enough to stop a signer being handed a hash also forbade the
   core's own K-of-N capabilities. *Decided:* a constituent co-signs only for a group it defines locally — checking
   only "my key is in the signer set" lets a coordinator pad the set with its own keys.

## §6 Who is responsible for what — the map before and after

**Before** (landed text plus the second revision): **zero providers** for confidentiality of carried requests,
revocation of a peer key, a general rule for signed-statement freshness, metadata privacy, relay-circuit credentials and
a handshake rate bound; **four** claimed providers of peer authentication that pointed at one another (one of them a
handshake defined nowhere); **two** of replay protection and of audience; the core's own response-authenticity row
leaning on an extension that did not provide it; and several extensions relying on TLS beneath them.

**After** (the third revision and its companion): each property has one home —

| property | home |
|---|---|
| hop confidentiality, integrity, truncation, authorship of every frame | core session |
| peer authentication | core session — every extension sentence cites it, with the expected peer named |
| request authority, audience, freshness, at-most-once, bound answer | core signed request |
| capability and key revocation; signed-statement validity; signing discipline | core |
| confidentiality from carriers, at rest, when published; authentic recipient keys | encryption extension — for sealed content only; unsealed carriage is stated as readable |
| carriage | relay (circuit or store) and inbox (admission, return path) — never authenticity, freshness or confidentiality |
| reaching a peer; each transport's byte stream | network extension |
| binding keys to a person; deciding a key is no longer theirs | identity extension — the core enforces |
| conversations | a planned messaging extension on MLS |
| metadata privacy | **nobody** — stated as not provided |

## §7 What the design got right

No plaintext mode and nothing to negotiate it. The offer bound into the hash and never narrowed. The active-adversary
conformance harness. `NN` with identity signatures. No resumption, no zero-round-trip data, no renegotiation — whole
classes of attack absent by construction. Authenticated refusals. An audience inside the signed request. A random
128-bit request identifier. "A receiver never evicts a live record — eviction is the replay." Every-link revocation, and
a revocation set that only grows. Typed signatures with the type inside the hash. The refusal to sign a bare hash. A
threat model with a register, which is what made every finding above expressible as a missing row.

## §8 What remains open

- **A formal model of the composition** — the hybrid `NN` exchange with signatures over the hash, the retry, the
  rekey, the two-phase close, and the request lifecycle under clock steps and restarts. The informal analysis here and
  the implementers' agrees with the published analyses of each part; no published proof covers this composition.
- **Vectors for the full suite.** Noise's classical patterns and ML-KEM have published vectors; **the hybrid tokens do
  not** (see *Corrections*). The suite's vectors are produced by two independent implementations and exchanged before
  they are pinned.
- **The hybrid KEM for sealing** follows the X-Wing combiner; if its specification moves before the fold, the final
  form is pinned then.
- **Mode C's wire text**, key transparency for first contact, anonymous postage to a first relay, and whether a
  multi-granter capability is valid at every signer peer (a reading not yet measured).
- **Outside review.** This audit is the instrument the project has: a comparison against the systems that were attacked
  first, a formal model, an on-path adversary harness and independent implementations. An independent cryptographic
  review would add a reader who designed none of it.

## §9 What was compared, and where the search stopped

Read in full for the comparison: the core proposal's second and third revisions; `EXTENSION-NETWORK`,
`EXTENSION-RELAY`, `EXTENSION-INBOX`, `EXTENSION-ENCRYPTION`, `EXTENSION-CONTINUATION`, `EXTENSION-SIGNALING`,
`EXTENSION-IDENTITY`, and their companion drafts; the landed core. Searched, not read in full: `EXTENSION-ROUTE`,
`EXTENSION-DISCOVERY`, `EXTENSION-SUBSCRIPTION`, `EXTENSION-ATTESTATION`, and the guides, by the terms each finding names.
Outside standards are cited from their published text; section numbers not confirmed against the source during the
audit are given by mechanism rather than number in the proposals.

## Corrections (2026-10-07)

An independent review of this audit checked its claims about other protocols against their sources. Most held. These
did not:

- **"The Noise and ML-KEM parts have published vectors."** Wrong for the hybrid part. The Noise hybrid forward secrecy
  extension (`noise_hfs.md`) is revision 1, from 2018, marked *unofficial/unstable*. It names no KEM, fixes no name
  spelling, and publishes no vectors. The only seeded hybrid vectors found anywhere are for a different pattern
  (`XXhfs`), whose different protocol name changes every hash. The session proposal now defines the two KEM tokens'
  processing itself, and cites the hybrid document as their origin, not their authority.
- **The 2026 disclosure and this design's carriage rule.** The disclosed system's failures were a reused proxy
  condition and unauthenticated empty handshake payloads, not carried frames. Calling the carriage rule "the same seam"
  overstated it. The empty-payload case does match this suite's shape, and a check now targets it.
- **DTLS as evidence for "reliability below encryption."** DTLS 1.3 acknowledges only its handshake, and WebRTC runs
  its reliability layer above DTLS. The conclusion rests on TLS over TCP and on QUIC, and it stands; the citation did
  not support it.
- **MLS "unmodified" under a hybrid-only posture.** RFC 9420's cipher suites are classical, and post-quantum MLS suites
  exist only as drafts. And "short leaf lifetimes bound a withheld revocation" is not RFC 9420's: an expired
  credential does not remove a member, so a Remove has to be required and someone has to commit it.
- **Hybrid authenticated mode.** The reason given for rejecting HPKE's authenticated mode — that it puts the sender in
  the clear — is moot: it carries no sender key on the wire. The decision stands for the other reason given (a stolen
  recipient key forges authenticated-mode messages from any sender), and post-quantum HPKE KEMs have no authenticated
  mode at all.
- **Roughtime** was listed and never engaged. It answers the clock question this audit left open. The session proposal
  now judges validity on the wall clock, and guards discarded state with a durable floor that only an authenticated
  time source — Roughtime or NTS — or an administrator may move quickly.
- **Counts.** The system list here (36) and in the session proposal's header (24) differ because the header names a
  selection; it now says so, and this list is the complete one. "Every finding ruled" left one question held, and
  "seven items the core lacked" counted three amended items as new.
- **Credit for the first finding under *What it was missing*.** That the second transport class had no place for an
  acknowledgement was raised by an implementer's review of the proposal's second revision before this audit ran. The
  audit confirmed it and traced it to its cause; it did not find it.

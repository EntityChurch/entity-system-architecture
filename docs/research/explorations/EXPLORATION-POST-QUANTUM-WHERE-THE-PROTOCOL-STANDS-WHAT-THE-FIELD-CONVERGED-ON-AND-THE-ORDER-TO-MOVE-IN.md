# EXPLORATION — post-quantum: where the protocol stands, what the field converged on, and the order to move in

**Status:** Exploration (design record). Not a proposal, not normative. Written 2026-12-20; revised the same day
(§1.3–§1.5, §3, §4) to read four earlier analyses the first version missed and to say which layer owns each surface.

**What this is for.** A reader of `ENTITY-CORE-PROTOCOL` §1.5 sees one production key type, Ed25519, and a 32-byte key
pair, and may conclude that peer identities are tied to Ed25519. They are not. Identity is agile by `key_type`, and a
second identity type, Ed448, already runs end to end and interoperates with Ed25519. What does not exist yet is a
*post-quantum* identity a peer can verify. This document says what the protocol holds, what has been exercised and
what has not, what the field converged on by December 2026, and where each remaining piece of work lives. It proposes
nothing on its own. Each step it names is, or will be, a proposal.

**Read with:** `ENTITY-CORE-PROTOCOL` §1.2a (the floor), §1.5 (key types), §1.12 (the security properties and what is
*not provided*), §4.0a (the channel bindings), §5.8 (what a chain carries), §7.3 (signatures);
`ENTITY-CHANNEL-ECS` §2 (the suite); `EXTENSION-ENCRYPTION` §3.1 (the encryption key types); the identity redesign
`PROPOSAL-A-PRINCIPAL-IS-A-HASH-CHAINED-LOG-AND-ITS-KEY-STATE-IS-THE-FOLD-OF-THE-EVENTS-HELD` §2.1, §10.3, §12.2; the
banked `PROPOSAL-IDENTITY-CROSS-ALGORITHM-MIGRATION`; and `DESIGN-REGISTER` rows SE-4, SE-11, SE-13, SE-14, OD-7 and
LB-6 (§1.3).

**Its standing.** The state of the protocol in §1 was read from the landed text on the date above. The field in §2 is
from the public sources in §7, most of them secondary reports of very recent events. Where a claim rests on unnamed
sources, it says so.

---

## 1. Where the protocol stands

Two jobs use public-key cryptography, and they face the quantum threat differently.

- **Key establishment and encryption** protect confidentiality. They are exposed **today**: an adversary who records
  ciphertext now can decrypt it once a quantum computer exists (*harvest now, decrypt later*). The protocol names this
  adversary (§1.12, A1).
- **Signatures** protect authenticity. A forged signature needs the computer to exist **at the time of forgery**. But
  here every peer's identity *is* its public key (§1.5), so a break of the identity algorithm is not one forged message.
  It is every identity on that algorithm, every capability chain rooted in one, and the meaning of every signature
  already made.

| surface | which layer owns it | what it uses | post-quantum today? |
|---|---|---|---|
| **The channel** (`ecs`, the floor; `tls13`, optional) | the core and its channel bindings (§4.0a) | hybrid X25519 + ML-KEM-768 key exchange; `tls13` is restricted to the `X25519MLKEM768` group | **Yes.** §1.12 P-2: confidentiality over a secure binding holds against A1's future quantum computer |
| **Sealed statements at rest** | **`EXTENSION-ENCRYPTION`**, not the core. The core says only that confidentiality of a stored statement is the statement's own, sealed by that extension (§1.12 *Not provided*) | `enc_key_type` `0x01` X25519 is the extension's floor and its only production type. `0x03` ML-KEM-768 and `0x04` X25519+ML-KEM-768 are allocated, not in production | **No.** A sealed statement captured from a store is exposed to A1. An open core proposal adds that to §1.12's *Not provided*, so the threat model says it |
| **Identity signatures** | the core (§1.5, §7.3); an identity that spans keys is the identity extensions' | Ed25519 production, Ed448 validated. ML-DSA-65 (`0x03`) allocated; SLH-DSA, ML-DSA-44/-87, FALCON-512 reserved | **No.** §7.3 admits a key type only once its exact verification is stated, and no post-quantum type's is, so no peer verifies one. §1.12 lists *post-quantum authentication* as not provided |
| **Content hashes** | the core (§1.2) | SHA-256 floor; SHA-384 validated | **Yes**, in the sense that matters: Grover's algorithm halves a hash's preimage strength, and a 256-bit hash keeps 128 bits |

**The floor is a reach guarantee, not a lock-in.** §1.2a: every peer verifies Ed25519, and *a floor peer's identity
key is Ed25519*. Those two sentences are what make any two floor peers able to reach each other: `hello` admits a peer
only if its `key_type` is one the other side verifies (§4.5), and Ed25519 is the one type every peer is guaranteed to
verify. They bind nothing else. §1.2a says in the same breath that a peer **may** omit Ed25519 and remain conformant;
what it gives up is reach. A deployment may run its identities on any type its counterparts verify, and the network as
a whole may converge on a different identity type over time. The floor changes when implementations verify a new
type, not before. So the real dependency for a post-quantum identity is the same as for any new type: **its reach is the
set of peers that verify it**, and full reach comes when the floor includes it (§4).

### 1.1 What a key pair looks like for each key type

§1.5 writes the key pair as `private_key: bytes[32]`, `public_key: bytes[32]`. That is Ed25519's form, and the floor's.
The other allocated and reserved types differ:

| `key_type` | algorithm | private key (canonical form) | public key | signature | canonical peer-id form |
|---|---|---|---|---|---|
| `0x01` | Ed25519 | 32 B seed (RFC 8032) | 32 B | 64 B | identity |
| `0x02` | Ed448 | 57 B seed (RFC 8032) | 57 B | 114 B | SHA-256 |
| `0x03` | ML-DSA-65 | 32 B seed ξ (FIPS 204; expanded key 4,032 B) | 1,952 B | 3,309 B | SHA-256 |
| `0x05` | ML-DSA-44 | 32 B seed ξ (expanded 2,560 B) | 1,312 B | 2,420 B | SHA-256 |
| `0x06` | ML-DSA-87 | 32 B seed ξ (expanded 4,896 B) | 2,592 B | 4,627 B | SHA-256 |
| `0x04` | SLH-DSA-SHA2-128s | 64 B (FIPS 205) | 32 B | 7,856 B | identity |
| `0x08` | SLH-DSA-SHA2-192s | 96 B | 48 B | 16,224 B | SHA-256 |
| `0x07` | FALCON-512 | 1,281 B | 897 B | about 666 B (variable) | SHA-256 |
| `0x09` | secp256k1 | 32 B | 33 B (compressed) | 64 B | identity |
| `0x0A` | P-256 | 32 B | 33 B (compressed) | 64 B | identity |

**Where a large key costs, and where it does not.** The peer-id stays small whatever the key: hashing the public key
into a SHA-256-form id keeps it at 34 bytes, which is why every type above 33 bytes was given that form when the
agility tables were drawn. The key itself is stated once, in the peer's `system/peer` entity, and the id commits to it.
But a delegated capability carries its whole chain, **including each granter's and grantee's identity entity and each
link's signature**, and the receiver reads the chain from nothing else (§5.8). So the hash-form id saves the address,
not the carriage. A link whose granter is a distinct ML-DSA-65 identity carries about 5.4 KB of key and signature,
against about 0.1 KB for Ed25519, and every request carries its author's signature. **The cost of a post-quantum
identity is in signatures and in carried identities**, not in peer-ids.

### 1.2 Two inconsistencies found in §1.5 while reading it

1. **The size cutoff contradicts the table.** §1.5 says future allocations take identity form where *the raw public key
   is at most 32 bytes*. But the table already fixes identity form for secp256k1 and P-256, whose compressed keys are
   33 bytes. Ed448's rationale cites *the 46-Base58 informative floor* as a ceiling, while §5.4 describes 46 as the
   **shortest** peer-id. Both codes are reserved, so nothing built is affected, but the rule a future allocation reads
   disagrees with the forms it fixed in advance.
2. **`hash_type` `0x01` is SHA-256 for every key type.** A category-5 key (ML-DSA-87, as CNSA 2.0 requires) therefore
   has its identity bound at SHA-256's second-preimage strength, about 128 bits against a quantum adversary. That is
   enough at categories 1–3, but CNSA 2.0 also requires SHA-384 or stronger. Whether a SHA-384 peer-id form is needed
   is a question for whoever allocates category-5 identities, not a defect today.

### 1.3 What this corpus already decided

The design register and the open drafts hold the answers to most of this subject. This document reads them rather
than starting over.

- **SE-4: post-quantum key exchange now, and only.** A recording made today cannot be protected later, and with no
  installed base a classical-only suite would only be a downgrade target. That is why the channel is already hybrid.
- **SE-13: agility by name, never by fallback.** A key type, a hash format, a binding and a suite are each chosen by
  the name that carries them. A breakable suite is removed, never kept. §3.1 says what that means for the channel.
- **SE-11 and LB-6: the signature cost was analysed, and its escape hatches were named and not taken.** Every
  authored request costs a canonical decode, a hash per carried entity, a signature verification and O(depth) chain
  verifications. Three mitigations are recorded. **Batching** is the large one: one signed `get` fetches many entities,
  so for bulk transfer the per-entity signature cost goes toward zero, and the gap is a small-request gap. **Chain depth**
  is a bound the deployment sets. **Signature checks may be cached keyed by the signature entity's hash**, and the
  conditions under which a request inside a session could go unsigned are stated: its author is the session's peer,
  it executes locally, and it is never forwarded. Unsigned in-session requests were **ruled a non-goal**, because they
  would make a request that cannot be carried, stored or shown as evidence. A post-quantum signature budget starts
  from these, not from zero.
- **SE-14: what survives a broken signature algorithm.** Not authentication. *"The one real lock-in is that an
  identity is one key"*: if its algorithm falls, every identity on it is forgeable, including the statement that would
  hand it to a successor. The first answer was a key type, **`ed25519-next`**, an Ed25519 key that **commits to its
  successor's `peer_id` inside the key**. It was withdrawn from the proposal it was drafted in, to be proposed on its
  own analysis, and has not been proposed since. The same design pass **declined composite Ed25519 + ML-DSA keys** for
  their cost: about 3.3 KB of signature on every request, against an adversary that did not yet exist.
- **The identity redesign generalizes SE-14 to every key type.** In the principal draft, an identity is a hash-chained
  log whose establishment events list the current keys and **pre-commit the next keys by the content hash of their
  `system/peer` entities**. That hash binds the `key_type`, so the next key can be of any type, post-quantum included,
  and its public key stays hidden until it is used (§2.1). **A rotation can move an identity to a new key type, and
  rotation authority survives a break of the signature algorithm while the next keys are unused** (§10.3). This is the
  successor commitment SE-14 wanted, at the layer that owns identities that span keys.
- **OD-7: an identity under a broken algorithm.** Agility lets *a peer* choose a key type, and says nothing about a
  shared identity whose recovery set may sit on the broken algorithm too. The principal draft's §10.3 answers it, and
  a break of the hash that defines the identity is its stated limit (§16 Q6).

**What has changed since those rows were written** is §2: the deprecation date became final, the resource estimates
for elliptic curves fell below RSA's, and a classical weakness in deployed elliptic-curve mathematics was disclosed
without naming the curves. §3 weighs the decisions above against that.

### 1.4 What has been exercised, and what has not

| claim | state |
|---|---|
| Identity is agile across key types | **Exercised.** Ed448 identities run end to end at each of three independent implementations, through the handshake in both directions against Ed25519 peers. The cross-key and cross-hash matrix (Ed448 ↔ Ed25519; SHA-384 ↔ SHA-256; Ed448 + SHA-384 ↔ Ed25519 + SHA-256) is byte-pinned across them in the crypto-agility vector set |
| A post-quantum key type verifies | **Not exercised.** ML-DSA-65's sign/verify vector and its matrix rows are designed and deferred. They include capability chains of depth 3 or more, chosen to surface post-quantum size accumulation (§1.1). No exact verification is stated, so no peer may advertise it (§7.3) |
| The channel is post-quantum | **Specified, and the floor.** The hybrid suite is the one `ecs` suite every peer implements; its full-suite vectors are owed by two implementations |
| Sealed statements are post-quantum | **Not exercised.** The hybrid `enc_key_type` is allocated, its combiner is not stated, and no implementation ships it |
| An identity survives an algorithm break | **Designed, not built.** The principal draft's pre-committed next keys (§1.3). It is held from implementation while the identity cluster is redesigned |

This is the list to answer from when someone asks whether we have thought about post-quantum: the agility is proven
on a second classical type, and each post-quantum piece has a named home and a named state.

---

## 2. What the field converged on (December 2026)

**Standards.** ML-KEM (FIPS 203), ML-DSA (FIPS 204) and SLH-DSA (FIPS 205) have been final since August 2024. FN-DSA
(FALCON, FIPS 206) is still not published, even as a draft, and implementations made before it may not be
compatible with it. HQC was chosen as a second, non-lattice KEM. The IETF published **composite ML-DSA as RFC 10073**:
one key and one signature pairing ML-DSA with a classical algorithm, including `MLDSA44-Ed25519-SHA512` and
`MLDSA65-Ed25519-SHA512`. ML-DSA in TLS 1.3 is in the RFC Editor's queue.

**Timelines.** NIST IR 8547, finalized in October 2026, **deprecates every quantum-vulnerable signature algorithm,
Ed25519 included, after 2030, and disallows them after 2035**. The draft had kept 128-bit curves until 2035. US federal
policy (Executive Order 14412) requires post-quantum signatures on high-value systems by the end of 2031.

**Key exchange is done; signatures are not.** Hybrid X25519 + ML-KEM-768 is the default in the major browsers, in
OpenSSL 3.5, and in OpenSSH. ML-KEM-768 is the parameter set the field settled on. ML-KEM-1024 is what CNSA 2.0
requires, and ML-KEM-512 is rarely deployed. For signatures the field is split by size. Chrome will not admit X.509
certificates carrying post-quantum signatures to its root store, because a chain of them is about seven times a
P-256 chain, and it backs Merkle Tree Certificates instead. OpenSSH turned on a hybrid ML-DSA-44 + Ed25519 signature
in 2026. Go's standard library and Windows' certificate services ship ML-DSA.

**Why it accelerated.** Three things, close together.

1. **Resource estimates for breaking 256-bit elliptic curves fell** to about 1,200–1,450 logical qubits (Google,
   March 2026), below RSA-2048's. **Elliptic curves are now expected to fall first.** No quantum computer has broken
   a real key: the largest public elliptic-curve key recovered on hardware is 15 bits.
2. **A theoretical quantum algorithm against structured lattices** (the Module-LWE problem under ML-KEM and ML-DSA) was
   published on 30 November 2026. It does not reach the parameter sizes in use: the review group's assessment puts its
   cost for the smallest parameter sets beyond 2^1000 quantum operations. Its authors still rate ML-KEM and ML-DSA
   among the strongest public-key algorithms available. **SLH-DSA, which rests only on hash functions, is untouched.**
   The review group asked standards bodies to prioritize schemes on different mathematics.
3. **A weakness in deployed elliptic-curve mathematics was disclosed to the US government** by two AI developers on
   5 December 2026. They say it does not affect NIST's post-quantum standards and is not an immediate threat. **Which
   curves it affects has not been stated.** Press reports from unnamed sources place it in elliptic-curve
   cryptography, and say it is a classical attack, not a quantum one, on a weaker variant. One elliptic curve used in
   zero-knowledge systems (BN254) has since been declared insecure against classical attackers by its users. No
   advisory has named Curve25519 or Ed25519.

The NSA's advisory of 2 December 2026 told national-security systems to accelerate the transition *immediately*, and
nine large technology companies endorsed moving to the NIST standards as soon as possible.

**What the field advises.** The common advice now: pair a lattice scheme with a classical one, so that one break
does not suffice; and for long-lived signing keys (firmware, code signing, roots of trust), consider SLH-DSA, whose
security rests on nothing but its hash.

---

## 3. What this means for this protocol

### 3.1 The channel needs nothing now, and moves by name when it must

Its key exchange is already the hybrid the field converged on, and it hedges both ways: against a quantum computer,
and against a structural break of either lattices or curves. **Its agility has two levels, and neither is a
negotiation an attacker can steer.**

- **Within `ecs`, by suite name.** The initiator's offer lists suites by name, and the offer enters the handshake
  transcript, so an altered offer fails the handshake. A new KEM, cipher or hash is a new suite name. A suite judged
  breakable is removed, never kept as a fallback (`ENTITY-CHANNEL-ECS` §2).
- **Across bindings, by address.** A binding is a document and a row in §4.0a's registry. A new one, such as a
  successor to `ecs`, is a further document and a further row, and changes no rule above the channel. An address names
  its binding, and a peer declares the bindings it serves by the addresses it publishes. No bytes are exchanged to
  choose a binding.

So if the channel's cryptography has to change, a new suite or a new binding is written and slotted in, peers say which
they serve, and the floor moves when every peer serves the new one.

### 3.2 Sealed data at rest is the encryption extension's, and it is the one surface exposed today

The core does not encrypt data at rest. It says that confidentiality of a stored statement is the statement's own,
sealed by `EXTENSION-ENCRYPTION`, and an open core proposal adds a sentence saying that this sealing is classical
today. **The work is in the extension.** Its hybrid type (`enc_key_type` `0x04`, X25519 + ML-KEM-768) is allocated;
it needs a stated combiner (the field's is X-Wing), vectors and two implementations, and then the extension's floor
moves to it. Of everything here, this is the only surface a recording made today can defeat later.

### 3.3 Identity: continuity is the identity cluster's, and authentication is the key types'

An identity is the longest-lived key in the system, so two separate things are needed.

- **Continuity: a successor committed before the break.** After a break, a rotation signed by the old key proves
  nothing, so the commitment has to exist first. **The principal draft already provides it for any key type**: its
  next keys are committed by hash, they can be post-quantum, and they stay hidden until used (§1.3). SLH-DSA is the
  natural type for those next keys and for recovery sets: they sign rarely, so its 7,856-byte signature and slow
  signing do not matter; its 32-byte public key keeps identity form; and it rests on a different family from the keys
  it recovers, which is the diversity OD-7 asks for. **What the draft does not cover** is a bare peer key, an identity
  with no principal. Its upgrade to a principal is signed by that peer key, so it must happen *before* the algorithm
  falls; after a break, anyone can forge it. Whether a bare peer key needs a commitment of its own (SE-14's key-level
  form), or whether the answer is that *an identity meant to outlive its algorithm is a principal*, is an open question
  of the identity redesign. That is where SE-14 now lives.
- **Authentication: a post-quantum key type that verifies.** The machinery is proven (§1.4), so a post-quantum type
  changes the algorithm and the sizes, not the protocol. What it needs is its exact verification stated (§7.3), its
  vectors, and a measured size budget. **Two candidates.** Pure ML-DSA-65 is what most libraries ship. A composite
  ML-DSA-65 + Ed25519 key (RFC 10073) stays unforgeable while either half holds, which hedges the fresh lattice result
  and the elliptic-curve report together; RFC 10073 fixes its combiner, labels and context string, which is the
  exact verification §7.3 asks for. It costs a 1,984-byte public key and a 3,373-byte signature. **Taking the composite
  reverses SE-14's cost ruling**, and should be done only on a measured budget (§5 item 1).

### 3.4 What must exist before a break is the commitment, not the rotation

A successor commitment moves the deadline: an identity must have been *created* committing to its successor before
the break, and the hand-over can happen after it. Identities without one need the migration ceremony (the banked
cross-algorithm proposal) to run while their algorithm still means something. That is why the identity cluster is the
part of this work that should move soonest after the release: an identity created before it has no successor to move
to, and a long-running peer created then would need an export and re-introduction later.

---

## 4. Where each piece lives, and the order

Each step is a proposal of its own, in the home named. None blocks the release.

| step | what | home | why in this order |
|---|---|---|---|
| **0** | The text stops implying a lock-in: the key pair is its key type's, Ed25519's form is the floor's, the floor's identity sentence says it is a reach guarantee, §1.4's example says whose tree it is, and §1.2's inconsistencies are reconciled | the core (wording) | It is wording, and it removes the misreading this document began from |
| **1** | **Sealed statements on the hybrid `enc_key_type` `0x04`**: combiner stated, vectors, then the extension's floor | `EXTENSION-ENCRYPTION` | The only surface exposed today to recorded-traffic attacks |
| **2** | **Successor commitment in the identity redesign**: next keys of any type, SLH-DSA for next keys and recovery sets, and the bare-peer-key question settled | the identity cluster (the principal draft) | Continuity is the one property that cannot be added after a break |
| **3** | **A post-quantum key type that verifies**: state SLH-DSA's and ML-DSA-65's exact verification, run the deferred ML-DSA vectors and matrix rows (chain depth ≥ 3), measure the signature budget from SE-11 and LB-6, then decide the composite | the core §1.5, §7.3; the crypto-agility vector set | Step 2's next keys are only useful once their type verifies; the budget decides the composite |
| **4** | Two independent implementations cross-verify; the types become Validated, and **the verification floor includes them** | implementations; the core §1.2a | A new identity type has full reach only when every peer verifies it (§1) |
| **5** | **Migration**: unbank the cross-algorithm identity proposal; identities move to the new type through their committed next keys | `EXTENSION-IDENTITY` and the principal extension | OD-7's recovery path must not rest on the broken algorithm |
| **6** | New identities default to a committed successor, or to the composite if step 3 takes it; plain Ed25519 identities deprecated on a dated schedule no later than the field's (after 2030) | the core §1.2a | The field's timeline, made possible by step 4 |

**What not to do.** Do not wait for FN-DSA. Its standard is unpublished, and its signature size advantage is not worth
a key type whose bytes may change. Do not make pure ML-DSA alone the identity floor while the structured-lattice result
is fresh: the composite costs 64 bytes more per signature than pure ML-DSA-65 and removes the single point of failure.

---

## 5. Open questions

1. **The signature budget.** A composite signature is about 3.4 KB on every request, capability link and response,
   and a carried ML-DSA identity adds about 2 KB per distinct signer in a chain. Measure it against the batching
   amortization and the recorded caching rule (SE-11, LB-6) and against a binding's largest message, before ruling
   the composite.
2. **The bare peer key** (§3.3): a key-level successor commitment, or *an identity meant to outlive its algorithm is a
   principal*. The identity redesign rules it.
3. **Deterministic signing.** §7.3 requires deterministic Ed25519 so that honest peers' copies are equal. FIPS 204
   allows both hedged and deterministic ML-DSA, and recommends hedged against side channels. The composite needs a
   ruling.
4. **A SHA-384 peer-id form** for category-5 deployments (§1.2 item 2).
5. **The 33-byte cutoff** (§1.2 item 1): restate the rule to match the table, or move secp256k1 and P-256 to SHA-256
   form. Either is consistent, and the identity form keeps the key recoverable from the id.

---

## 6. Glossary for this document

- **KEM** (key encapsulation mechanism): how two parties agree a secret key. ML-KEM is one. It does not sign.
- **Hybrid / composite**: two algorithms combined so that breaking one is not enough. In key exchange, the two secrets
  are combined. In signatures, both signatures must verify.
- **Pre-rotation / successor commitment**: an identity names the hash of its next key before it needs it, so a later
  hand-over can be checked against a commitment that predates any break.
- **Category 1 / 3 / 5**: NIST's security levels, roughly AES-128, AES-192 and AES-256 against the best known attack.

---

## 7. Sources

- NIST, FIPS 203, 204, 205 (August 2024); NIST IR 8547, final, October 2026 — secondary summaries:
  <https://brandefense.io/pqc/standards/nist-ir-8547/>,
  <https://labs.cloudsecurityalliance.org/research/csa-research-note-nist-ir8547-pqc-transition-20261030-csa-st/>
- FN-DSA status: <https://brandefense.io/pqc/standards/fips-206-fn-dsa/>,
  <https://quantumsecuritydefence.com/insights/fips-206-fn-dsa/>
- RFC 10073, composite ML-DSA: <https://github.com/rfc-editor-drafts/FinalReview-rfc10073>,
  <https://datatracker.ietf.org/doc/draft-ietf-lamps-pq-composite-sigs/>
- Chrome's quantum-resistant root policy and Merkle Tree Certificates:
  <https://postquantum.com/security-pqc/chrome-quantum-root-program-merkle-tree-certificates/>,
  <https://www.cryptotimes.io/2026/12/04/google-chrome-sets-march-15-2027-deadline-for-ecdsa-p-256-certificate-authority-changes/>
- Elliptic-curve resource estimates: <https://thequantuminsider.com/2026/09/08/ionq-estimates-20000-qubit-machine-could-break-bitcoin-secp256k1-26-days/>,
  <https://postquantum.com/security-pqc/algorithm-quantum-ecc/>
- The structured-lattice result and its assessment: <https://pqshield.com/publications/did-anthropic-break-pqc-no-far-from-it-and-here-is-why/>,
  <https://www.encryptionconsulting.com/anthropic-ai-lattice-cryptography-attack-ml-kem-ml-dsa/>
- The elliptic-curve disclosure: <https://postquantum.com/security-pqc/anthropic-openai-cryptography-weaknesses/>,
  <https://www.theblock.co/news/web3/2026-12-08-anthropic-openai-weakness-elliptic-curve-cryptography-nyt-451185>,
  <https://www.bleepingcomputer.com/news/security/anthropic-blocks-ai-assisted-cryptanalysis-amid-fears-of-ecc-weakness/>
- The NSA advisory: <https://www.securitymagazine.com/articles/102759-nsa-urges-immediate-transition-to-post-quantum-cryptography>,
  <https://www.theregister.com/security/2026/12/02/nsa-pushes-post-quantum-cryptography-but-quantum-computers-not-the-cause/5314095>

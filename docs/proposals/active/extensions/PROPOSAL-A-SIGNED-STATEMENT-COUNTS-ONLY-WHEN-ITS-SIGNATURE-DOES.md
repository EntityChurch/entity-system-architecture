# PROPOSAL — a signed statement counts only when its signature does, from the authority entitled to make it

**Proposes:** revisions to `EXTENSION-ATTESTATION`, `EXTENSION-ENCRYPTION`, `EXTENSION-IDENTITY`, `EXTENSION-GROUP`,
`EXTENSION-CLOCK` and `EXTENSION-REGISTRY` that close eleven verified defects where a statement is acted on without its
signature, its signer, or its freshness being established.
**Status:** DRAFT — 2026-10-06. Not yet built.
**Target:** `EXTENSION-ATTESTATION` §4.3 · `EXTENSION-ENCRYPTION` §4.1, §4.4, §7.3, §7.4, §7.5, §8.5, §9.2, §9.4, §10.1,
§10.2, §11.1 · `EXTENSION-IDENTITY` §5.2, §9.6 · `EXTENSION-GROUP` §3.5, §6.3, §6.6, §9.2 · `EXTENSION-CLOCK` §5.2–§5.5,
§7.2 · `EXTENSION-REGISTRY` §6a.4.
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
(its §1.12 threat model, whose adversaries A2–A4 this proposal is written against; its §7.3 signing rule) ·
`PROPOSAL-THE-NETWORK-EXTENSION-IS-POLICY-ABOVE-ONE-AUTHENTICATED-SESSION` (N-15, the SDK half of the signing rule).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of the six extensions named above.

> **Amended (2026-11-06):** A-1 is folded, as items 15–18 of the proposal below, into `EXTENSION-ATTESTATION` 1.6 §4.3 and §5.1 and `EXTENSION-IDENTITY` 3.12 §3.6. Nothing else here is.
>
> **Amended (2026-10-25), read before building:** **A-1 moved** to `PROPOSAL-A-READER-THAT-DOES-NOT-FIND-A-SIGNATURE-ASKS-FOR-IT-AND-THE-VERIFIER-IS-THE-SIGNER-S-KEY-TYPE` items 15–18 (DRAFT 3), widened to `EXTENSION-ATTESTATION` §5.1's chain walk and `EXTENSION-IDENTITY` §3.6 step 3, and folds with it. Build A-1 from there; its row ATT-LIVE-SIG-1 is that proposal's §4. The other items here are unchanged.
>
> **Amended (2026-10-06), read before building:** **E-1 and E-2 are superseded** by `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` C-5 (recipient keys, no tier downgrade, signed revocations only) and C-6 (sign, then seal; no outer signature; E-2's sender-in-AAD and bare-concatenation signature are withdrawn). A-1 and I-1 cite core §7.6 (core revision 3 S-10).

---

## §0 What was found, and the one principle

Arch's audit of every security property the corpus claims, beyond the channel (2026-10-06): one pass enumerating, then
an adversarial pass that read each cited section in full and tried to refute it. Eleven of twelve findings in this
family held, wholly or in part; one was refuted (§3). **The session protects the hop; it does nothing for a statement
that reaches a verifier from a cache, a mirror, a relay or a replica** — the core threat model's carriers (A4) — and
on every path below the verifier acts on the statement's **presence**, not its **proof**.

**The principle.** A signed statement is evidence only of what its signature covers, only when the signature has been
verified, and only against a signer entitled to make that statement. Presence in an index, a matching field the
writer chose, or a timestamp the holder chose is not evidence. And a statement that supersedes another must be
newer by something the holder cannot choose.

## §1 The items

| id | finding | verified | severity |
|---|---|---|---|
| **A-1** | `is_attestation_live` counts **unsigned** descendants and revocations | ATT-1, partly — mitigated inside IDENTITY's hooked subtrees, not elsewhere | high |
| **E-1** | ENCRYPTION Tier B key selection checks **no signature** | ENC-5, confirmed (new in verification) | **critical** |
| **E-2** | Peer-mode sender attribution can be stripped and replaced | ENC-1, confirmed | high |
| **E-3** | Key selection by a holder-chosen `created`; revocation withholding unbounded | ENC-3, partly | medium |
| **E-4** | Tier-A rotation requires signatures from keys that cannot sign | ENC-2, confirmed | medium |
| **E-5** | The passphrase-wrapped key backup replicates to every replica holder | ENC-4, partly | medium-low |
| **I-1** | Contacts pull revocations with no signed head or freshness | IDN-3, confirmed | medium-high |
| **G-1** | Group removal deletes; nothing is revoked | GRP-2, confirmed | medium-high |
| **C-1** | Clock merge is unbounded and accepts third-party entries | CLOCK-1, confirmed | medium |
| **R-1** | Registry resolver has no sequence check | REG-1, partly — conceded and TTL-bounded | low-medium |

### A-1 — liveness counts only verified statements `[MUST]`

`EXTENSION-ATTESTATION` §4.3: *"Signature validation is not part of liveness"*; `has_live_transitive_descendant`
counts any non-expired entity carrying `supersedes: X`, and self-revocation compares `rev.attesting == att.attesting`
— a field its writer chooses. **Any party that gets an entity into a verifier's index kills a certificate, or forges
the self-revocation of a successor and, through the normative predecessor-revival rule, brings a rotated-away key back
to life.** IDENTITY's `process_attestation` hook validates arrivals in three subtrees and unbinds failures; every other
consumer (QUORUM, GROUP, ENCRYPTION Tier B, any future one) inherits the primitive unmitigated.

**Edit, §4.3.** `is_attestation_live` takes a consumer-supplied `admissible(entity) → bool`, and a descendant or a
revocation **counts toward liveness only if `admissible` holds for it**. `admissible` MUST at least verify the
entity's signature against its `attesting`; a consumer adds who may supersede or revoke (the same chain authority, or
a revoker it authorizes). *"Signature validation is not part of liveness"* and TV-A8's *"substrate is
signature-agnostic"* are replaced: **the substrate does not choose the policy; it never counts an unverified
statement.** TV-A8 becomes the vector *an unsigned `supersedes` does not kill; an unsigned self-revocation does not
revive.*

### E-1 — Tier B selection verifies the carrier's signature `[MUST]`

§4.4's *"Live"* item 1: Tier A verifies the pubkey's `system/signature` against the recipient's `peer_id`; **Tier B is
`is_attestation_live` alone.** So whoever serves the sender's view of the recipient's `system/encryption/attestation/`
— today anyone on the path; after the core session, any cache, mirror or relay — inserts an unsigned `encryption-key`
attestation for a key it holds, and **senders encrypt to it.**

**Edit, §4.4 item 1:** *"Tier B: the attestation's signature verifies against its `attesting`, and `attesting` is the
recipient's `peer_id` (or a key the recipient's Tier-B chain authorizes); then `is_attestation_live` with that
predicate (A-1)."* Check: **ENC-SELECT-SIG-1** — an unsigned or foreign-signed Tier-B carrier is never selected.

### E-2 — the sender is inside the encryption `[MUST]`

§7.3 derives the key from an ephemeral to the recipient and binds only `recipient_pubkey_hash` into the KDF and the
AAD; §7.4 signs the **ciphertext**, and signatures are stored per `(target, signer)`. **Mallory takes Alice's
ciphertext from a relay, signs it, and delivers it; Bob decrypts Alice's plaintext and attributes it to Mallory, and
§13.3's bridge re-injects it under Mallory's authority.**

**From first principles:** a signature over a ciphertext proves who *forwarded* bytes, not who *wrote* them; the
sender must be bound inside what the recipient decrypts. **Edit, §7.3–§7.5:** the sender's `peer_id` is a field of the
AAD and of the HKDF `info`, and the sender signs the **inner** entity's content hash together with
`recipient_key` (sign-then-encrypt with the recipient bound, so the signature cannot be lifted to another
recipient). The receiver resolves **exactly** the sender the AAD names, verifies that signature after decrypting, and
attributes nothing otherwise. Check: **ENC-SENDER-BIND-1** — a re-signed ciphertext fails to decrypt under the
substituted sender; a signature lifted to another recipient fails.

### E-3 — newer is something the holder cannot choose `[MUST]`

§4.4 orders candidates by the pubkey's `created`, which the holder authors with no bound; anyone who can publish one
valid carrier (a compromised sub-controller, §4.2.c) wins every sender permanently with a far-future `created`.
Revocations are learned by enumeration, so a withheld one reads as none. **Edit:** a sender drops a candidate whose
`created > now + S` (core S-5's skew); every carrier carries a finite `expires_at` (RECOMMENDED ≤ 90 days), so a
withheld revocation has a ceiling — the same answer `EXTENSION-REGISTRY` already gives (§6a.1a: *"the TTL is the only
bound on a withheld revocation"*).

### E-4 — rotation is authorized by the identity, not by the encryption key

§10.1–§10.2 require signatures *"by both the old encryption-pubkey holder AND the new"*. X25519, X448 and ML-KEM keys
cannot sign, and at Tier A both holders are one peer, so the two signatures collapse into one slot and *"protects
against an attacker with one key"* protects nothing. **Edit:** rotation is signed by the identity authority of the
tier (the peer key at Tier A, the attesting key at Tier B, the IDENTITY chain at Tier C). Where possession of the new
private key matters, it is proved by decapsulating a challenge, never by a signature.

### E-5 — a passphrase backup goes only to its custodians

§9.2: the Argon2id-wrapped backup *"is a normal tree entity; it is replicated"*. Reads are capability-scoped, so it
is not public, but **every replica holder can guess offline without limit**, and §9.4's *"Compromise of Tier 2 alone
does not yield the private key without the passphrase"* holds only for a strong passphrase. **Edit:** the backup is
non-replicating except to named custodians; §9.4 states the offline-guessing model; the passphrase MUST meet a stated
minimum entropy, or the backup is wrapped under a high-entropy recovery key instead.

### I-1 — revocation has a signed, sequenced, bounded head `[MUST]`

`EXTENSION-IDENTITY` §5.2: contacts pull the public and quorum subtrees from the identity's own peers, with no signed
head, sequence or maximum age; §9.6 concedes latency only. **A compromised agent that contacts pull from withholds a
retirement or a recovery indefinitely** — the scenario recovery exists for. **Edit:** the quorum signs a sequenced
head over both subtrees; a contact rejects a head with a lower sequence than one it has seen, and treats a head older
than a stated maximum age as unknown, not as current. Certificates carry finite `expires_at` as the backstop.

### G-1 — removal publishes a revocation `[MUST]`

`EXTENSION-GROUP` §6.3 `remove_member` *"Deletes the member entry"*; §6.6 removes acting-on-behalf attestations from the
group's tree; §3.5 tells recipients to check *"not … superseded or revoked or expired"*, but nothing is revoked and
`expires_at` is optional. **A removed member presents its signed copy to any recipient that does not sync the group
tree, and it verifies indefinitely.** Deletion is not revocation in a content-addressed system: every copy survives.
**Edit:** removal publishes a signed ATTESTATION `revocation` of the member entry and of each acting-on-behalf
attestation; member and acting-on-behalf entries carry finite `expires_at`.

### C-1 — a clock accepts only what its writer is entitled to say `[MUST]`

`EXTENSION-CLOCK` §5.2 merges `max(local, remote)` with no bound; §5.3 copies vector entries for any `peer_id`; §5.4's
HLC pseudocode has no clamp, contradicting §10.1's drift MUST; §7.2's *"only affects ordering decisions that include
that peer's events"* is false — an inflated counter propagates transitively, and 1,024 forged entries evict honest
ones. **Edit:** a peer accepts a vector entry only for the sending peer's own `peer_id`, or signed by that peer;
counters and HLC beyond `MAX_HLC_DRIFT_MS` are **rejected, not merged**; §7.2's sentence is corrected; and a
self-reported clock is never the last-writer-wins authority between writers that do not trust each other.

### R-1 — the registry closes its conceded window

§6a.4's resolver has no sequence check; §6a.1a concedes it and bounds it by the mandatory TTL. **Edit:** rebinding
publishes a signed revocation of the predecessor binding, and the resolver refuses a binding that has one; §6a.7's
sequenced manifest stays the full answer, still deferred.

## §2 Version and fold

A minor bump on each named extension, landed after implementations report. E-2 changes the peer-mode AAD and KDF
inputs, so peer-mode ciphertexts before and after it do not interoperate: no installed base, no dual mode.

## §3 Verified and not taken

- **GRP-1 — "group removal does not rekey" — refuted.** `EXTENSION-GROUP` has no shared encryption key;
  `EXTENSION-ENCRYPTION` §8.5's removal path **does** rekey. What remains is that a member added to an entity's
  existing `group_aead_key` reads that entity's earlier revisions, which is the intended semantics of *adding a
  reader to this entity*; a publisher who needs otherwise re-encrypts on add. A sentence saying so is added to §8.5.

## §4 What the check set must drive

| id | requirement | item |
|---|---|---|
| ATT-LIVE-SIG-1 | An unsigned `supersedes` does not kill; an unsigned or foreign self-revocation does not revive; a signed one by the chain authority does | A-1 |
| ENC-SELECT-SIG-1 | An unsigned or foreign-signed Tier-B carrier is never selected | E-1 |
| ENC-SENDER-BIND-1 | A ciphertext re-signed by another sender fails; a signature lifted to another recipient fails | E-2 |
| ENC-SELECT-FUTURE-1 | A candidate with `created > now + S` is dropped | E-3 |
| IDN-HEAD-1 | A head with a lower sequence than one seen is refused; a head past its maximum age is unknown | I-1 |
| GRP-REVOKE-1 | After removal, the member's signed entry fails verification at a recipient that holds a copy | G-1 |
| CLK-BOUND-1 | A vector entry for a third party, unsigned by it, is refused; a counter past the drift bound is rejected | C-1 |

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table at (2026-10-05) `2026-10-06` — the capability scope algebra
(L1–L4) across the four grant dimensions.

**No cell:** every item is the validity of a statement (attestation, key carrier, encrypted entity, clock, binding)
before any capability is evaluated. No scope evaluation changes.

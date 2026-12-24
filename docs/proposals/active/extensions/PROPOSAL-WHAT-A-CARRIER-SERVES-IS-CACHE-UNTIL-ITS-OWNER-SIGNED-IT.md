# PROPOSAL — what a carrier serves about another namespace is cache until its owner signed it, and a delivery names what it answers

**Proposes:** revisions to `EXTENSION-NETWORK`, `EXTENSION-TREE`, `EXTENSION-REVISION`, `EXTENSION-SUBSCRIPTION`,
`EXTENSION-RELAY`, `EXTENSION-INBOX`, `EXTENSION-DISCOVERY`, `EXTENSION-ROUTE`, `EXTENSION-CONTENT`,
`EXTENSION-SIGNALING` and three guides, closing twenty verified defects on the data plane — the bindings, heads,
listings, declarations, deliveries and subscriptions that travel outside a request.
**Status:** DRAFT — 2026-10-06. Not yet built.
**Target:** `EXTENSION-NETWORK` §6.5.1a (D7), §6.5.1c, §6.5.3, §6.5.3.1, §10 · `EXTENSION-TREE` §3.3a, §3.7.2 ·
`EXTENSION-REVISION` §4.4.6, §4.4.8, §8.7.2 · `EXTENSION-SUBSCRIPTION` §2.2, §3.1, §7.3, §8 · `EXTENSION-RELAY` §3.1.1,
§3.5, §5.2, §8.1 · `EXTENSION-INBOX` §2.1, §3.2, §3.5, §4.1, §5.2, §6.2 · `EXTENSION-DISCOVERY` §2.2 ·
`EXTENSION-ROUTE` §2, §3 · `EXTENSION-CONTENT` §6.2 · `EXTENSION-SIGNALING` §6.3, §6.4, §8.4 · `GUIDE-SERVING-MODE` §3 ·
`GUIDE-OPERATIONAL-STATE` §5 · `GUIDE-CROSS-PEER-MESSAGING` §3A.
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
(§1.12's carrier adversary A4; S-2's responder proof; S-5's freshness, audience and relayed-response carriage) ·
`PROPOSAL-THE-NETWORK-EXTENSION-IS-POLICY-ABOVE-ONE-AUTHENTICATED-SESSION`.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of the extensions named above.

> **Amended (2026-10-06), read before building:** D-2, D-8, D-9, D-10, D-14 and D-15 are amended by `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` §6 — `published-root` carries `seq`; the expected deliverer is the deliver token's `grantee`; carried deliveries are sealed; the outer header is a routing hint only.

---

## §0 What was found, and the two principles

Arch's audit beyond the channel (2026-10-06), each finding read in full by an adversarial second pass: thirteen held,
nine held in part, none was refuted. **The core session and S-5 secure the hop and the request; they do nothing for
the data plane**, and the corpus repeatedly treats a content hash as if it proved authorship. It proves bytes. Who
bound those bytes to a path, which head is current, which result answers which request — none of that is in a hash.

**Principle 1 — authority over a namespace's state is its owner's signature, anchored.** Data about `/B/…` that
arrives from anyone but B over a session with B — a cache, a CDN, a mirror, an intermediate subscriber, a third peer —
is **cache**: usable, never authoritative, never merged or applied as B's state, until it is anchored to a statement B
signed (a `published-root`, a signed head) and walked from that anchor by hash. **Principle 2 — a delivery names what
it answers**, and its receiver checks the name: a result is accepted only for the request, continuation and deliverer
it was expected from.

## §1 The anchoring cluster

| id | finding | change |
|---|---|---|
| **D-1** | NET-02 — `http-poll`'s `TREE_GET` leaf and listings are unsigned; *"the consumer trusts the math, not the host"* is true only for `CONTENT_GET` | §6.5.3.1: a `TREE_GET` or listing answer is authoritative **only** when walked from a verified `published-root` by hash `[MUST]`; otherwise it is cache. §6.5.3 step 5's unanchored lookup is labelled cache. `GUIDE-SERVING-MODE` §3's *"integrity-safe … Zero forgery"* is scoped to `CONTENT_GET` |
| **D-2** | NET-06 — `published-root` has no `expires_at`, so an origin hides a revocation behind an older signed root | `expires_at` REQUIRED on `published-root`; a consumer rejects an expired root, as it already rejects an expired transport-set |
| **D-3** | CORE-1 / REV-1 — a foreign head (`fetch-result.head`) is unsigned and REVISION §8.7.2 aggregates `/{peer}/` from several sources; `pull` merges whatever head is supplied; TREE §3.7.2 *"trust the sender"* | A foreign head is merged as the owner's history only when anchored to that owner's signed `published-root` or signed head `[MUST]`; an unanchored one is merged, if at all, as the supplier's. TREE §3.7.2 says the same for extract/merge |
| **D-4** | SUB-1 — an intermediate subscriber re-emits origin content signed only by itself; §2.2's mirror writes it under the origin's prefix | Intermediates forward the origin's signed root with inclusion proofs; a mirror applies only anchored state under the origin's prefix |
| **D-5** | NET-01 — §10 `resolve_profiles` reads `system/peer/transport/{peer_id}/*` with no provenance; `GUIDE-OPERATIONAL-STATE` §5 records unverified handshake-announced profiles, against D7's *"MUST NOT record or republish"* | The dial table is fed only from D7's three authority routes (own-path read, signed root, verified transport-set); the guide is aligned. D7's *"the handshake … gate[s]"* cites core §1.12 P-1, true once core S-2 lands |
| **D-6** | NET-05 — transport-set and `published-root` are verified *"against the key derived locally from `peer_id`"*, impossible for a SHA-256-form `peer_id` | Take the key from the signature's `signer` `system/peer` entity and bind it by core §1.5's derive-and-compare — as `EXTENSION-SIGNALING` §6.3 already does |
| **D-7** | RLY-1 — the inbox-relay declaration has no sequence, and *"null = until superseded"* defines no supersession; a holder serves a stale declaration naming an abandoned relay. Its cited design record resolves to nothing in this repository | The transport-set's discipline: a `seq` floor keyed on `peer_id` and a REQUIRED `expires_at`. The citation is replaced by the archive index's row |

## §2 Deliveries and subscriptions

| id | finding | change |
|---|---|---|
| **D-8** | INB-1 — `system/inbox/delivery` carries only an `original_request_id` string, `receive` checks the capability and nothing else, and §5.2 permits a `system/inbox/*` token; any holder injects a result into another chain's continuation, which then acts on it. *"Contamination is prevented by `expected_hash` (CAS)"* is false: CAS orders writers, it does not identify them | A delivery names the request it answers by **hash** (core S-5's `request`); a continuation records the request hash and the expected deliverer (the request's `audience`), and `advance` refuses a delivery that does not match them, signed by that deliverer `[MUST]`. A deliver token's resource is the exact delivery path, never a wildcard. §3.5's sentence is corrected |
| **D-9** | INB-2 — *"Replay by a different peer fails grantee validation"* is false for a byte-exact replay; `construct_delivery` sets no `audience` or `issued_at` | `construct_delivery` sets both; core S-5's freshness, audience and once-only rules then apply. §6.2's sentence is corrected |
| **D-10** | RLY-3 — a relay consumes its envelope at the terminal hop and Mode S has no response, so core S-5's signed relayed response had no carriage | The signed response travels as an INBOX delivery to the caller (core S-5, rev 2), under D-8's binding |
| **D-11** | SUB-2 — read authorization for a payload-bearing subscription is checked once, at subscribe; only the subscriber-controlled `deliver_token` is re-checked | The subscription records the caller's capability hash; each delivery re-verifies its expiry and revocation (core S-7, S-8), and a subscription's lifetime is clamped to it `[MUST]` |

## §3 The rest

| id | finding | change |
|---|---|---|
| **D-12** | NET-03 — DISCOVERY §2.2 step 4 relies on *"IDENTIFY (`EXTENSION-NETWORK`)"*, defined nowhere; an mDNS spoof claims a victim's identity against an unproven handshake | Replaced by core S-2's responder proof; the `identity_hint` / trust-on-first-use comparison runs on the **proven** key, and a discovery-found peer is a core *discovery dial* |
| **D-13** | NET-04 — ROUTE §2's routes are *"SIGNED by the configuring authority"*, and nothing verifies it | The read path verifies the signer against a declared route-authority set, or the claim is deleted and the write capability is stated as the authority. Arch rules **verify**: a learned route is written by a party other than the configurer, so the signature is the only thing that distinguishes them |
| **D-14** | RLY-2 — `ttl_hops`, `destination` and the deadline are rewritten at every hop; *"MUST NOT extend a deadline"* is uncheckable downstream | An originator-signed outer header carries destination, deadline and initial `ttl_hops`; each relay enforces a local maximum. (A rewritten destination is already refused by core S-5's `audience`) |
| **D-15** | RLY-4/5 — stored mail is plaintext and §5.2's example *"relay-poll: include all (open read)"* exposes every namespace's mail; the storage ceiling is a MAY while no-eviction is a MUST, which §8 itself calls *"not landable alone"* | Store-and-forward mail is encrypted to its destination by default (`EXTENSION-ENCRYPTION` peer mode); the open-read example is removed; the ceiling is a MUST wherever §8.2 applies |
| **D-16** | TRE-2 — CONTENT §6.2's `handle_get` pseudocode is the unscoped single-trust-domain form, while §6.4.1 says multi-party deployments MUST scope | §6.2's pseudocode becomes the namespace-scoped probe; the unscoped form is the labelled opt-in — a rule stated in prose and contradicted by the pseudocode beside it is implemented from the pseudocode |
| **D-17** | SIG-1 — §8.4 *"Messages are opaque to the carrier … cannot read or forge"*; the blobs are signed, not encrypted, so the carrier reads LAN addresses, ICE credentials and DTLS fingerprints | The blob is encrypted to the counterparty (a key from the rendezvous or the pair); until then §8.4 says *"cannot forge"* and not *"cannot read"* |
| **D-18** | SIG-2 / SIG-3 — the signer is checked only against the entity's own fields; same-bucket replay of a stale blob | When the counterparty is known, the verified signer MUST equal it; `issued_at` joins the signing input and stale blobs are refused |
| **D-19** | `GUIDE-CROSS-PEER-MESSAGING` §3A's store-and-forward example sets no `expires_at`, so under core S-5's default window a delayed delivery is refused `stale_request` | The example sets `expires_at` to its delivery horizon (core S-5; companion N-9) |

## §4 Version and fold

Minor bumps on each named extension and the guides edited in the same fold, landed after implementations report and
with the core companion.

## §5 What the check set must drive

| id | requirement | item |
|---|---|---|
| NET-ANCHOR-1 | A `TREE_GET` binding or listing not reachable from a verified `published-root` is not applied as the publisher's state; an expired root is rejected | D-1, D-2 |
| REV-ANCHOR-1 | `pull` of a foreign head not anchored to its owner's signature does not merge it as the owner's history | D-3 |
| INB-BIND-1 | A delivery naming another request hash, or signed by a peer other than the expected deliverer, does not advance the continuation | D-8 |
| SUB-REVOKE-1 | Revoking the subscriber's read capability stops payload delivery at the next event | D-11 |
| DISC-PROVEN-1 | A discovery announcement for peer X answered by a key that is not X's is never pooled or trusted | D-12 |
| RLY-HDR-1 | A relay that extends the originator-signed deadline or `ttl_hops` is detected and the forward refused | D-14 |

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table at (2026-10-05) `2026-10-06` — the capability scope algebra
(L1–L4) across the four grant dimensions.

**No cell, except D-8.** D-8 narrows the scope a deliver token may carry (no wildcard resource) — a constraint on what
a granter mints, not on how a scope is evaluated, so no cell's evaluation changes; the anchor's owner should confirm
that reading. Every other item is the authority of data or a statement before any capability is evaluated.

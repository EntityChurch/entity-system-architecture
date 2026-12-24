# Quorum: User Guide

**Version**: 1.0
**Status**: Draft
**Audience:** Application developers and consumer-extension authors who need K-of-N entity authorization. Assumes familiarity with V7 (peers, signatures, the tree), GUIDE-ATTESTATION (the attestation substrate), and GUIDE-CAPABILITIES.
**Spec reference:** `EXTENSION-QUORUM.md` v1.3.
**Related guides:** GUIDE-ATTESTATION.md (the substrate this composes with), GUIDE-IDENTITY.md (the largest current consumer), GUIDE-MULTISIG.md (cap-layer K-of-N — different layer; see §8 arbiter rule for when to use which).

---

> ⚠ **DRAFT — UNDER REDESIGN — KNOWN SECURITY DEFECTS. Do not rely on this guide for authority decisions.**
> It is part of the identity cluster (`EXTENSION-IDENTITY`, `EXTENSION-QUORUM`, `EXTENSION-ATTESTATION`,
> `EXTENSION-GROUP`, and `EXTENSION-ROLE` where it consumes IDENTITY). A review of the cluster found defects that a
> remote party who holds, or once held, a key can exploit. They have one structural source: authority is found by
> search rather than followed by hash, no single function says who holds authority now, and a removal is a separate
> record that each reader must find. They are not being corrected one at a time; the cluster is being redesigned.
> **The core protocol is unaffected:** no extension changes a capability verdict (`ENTITY-CORE-PROTOCOL.md` §5.10), and
> a peer without the cluster grants to keys and interoperates.
>
> This guide teaches the cluster as specified. Each specification's own notice lists the defects known in it.

## 1. What a quorum is

A `system/quorum` is the **K-of-N node primitive** — a special node in the signed graph whose "signature" is K signatures from N constituent peers, rather than a single keypair's signature.

```
system/quorum := {
  signers:           [<peer_hash>, ...]      ; N constituents
  threshold:         <K>                     ; K-of-N
  signer_resolution: "concrete" | "identity-resolved" | <custom>?
                                             ; default "concrete" — entries are
                                             ; specific peer hashes
                                             ; "identity-resolved" — entries are
                                             ; references to identities; resolver
                                             ; looks up the current controller
  name:              <string>?               ; optional
  metadata:          <any>?                  ; optional
}
```

Stored at `system/quorum/{quorum_id_hex}` (where `quorum_id` is the entity's own content_hash). The quorum entity is structural and not itself signed — authorization for the quorum's role flows from its constituents collectively K-of-N-signing other entities (top-level identity certs, quorum-update events, cluster votes, transaction approvals, etc.).

**Why a substrate primitive.** Identity, group, cluster, transaction, governance, and any K-of-N-needing extension all needed the same machinery: a roster + threshold; a K-of-N validator over an entity hash; a way to walk the chain of membership changes; a way to publish current state for off-peer consumers. EXTENSION-QUORUM provides those once. Identity is the largest current consumer (its recovery quorum); group consumes via `identity-resolved` mode; cluster will consume.

**Quorum vs cap-layer multi-sig.** Don't confuse the two. The cap-layer multi-sig primitive (V7 + GUIDE-MULTISIG) provides K-of-N at the **capability-issuance layer** — joint authority where each participant's cap stays locally rooted. EXTENSION-QUORUM provides K-of-N at the **entity layer** — non-cap entities (attestations, votes, snapshots) signed K-of-N. They never mix; see §8 for the arbiter rule on which to use when.

## 2. Creating a quorum

```
EXECUTE
  resource: system/quorum/{quorum_id_hex}
  operation: system/quorum:create
  params: {
    signers:           [<peer_a_hash>, <peer_b_hash>, <peer_c_hash>]
    threshold:         2                       ; 2-of-3
    signer_resolution: "concrete"              ; default; can omit
    name:              "alice-recovery-quorum"
  }
  ; result: {quorum_id: <hash>}
```

**Path-as-resource is MUST.** The resource targets the canonical storage path. Calling `:create` without a resource returns **`400 path_required`** (authority: `GUIDE-EXTENSION-DEVELOPMENT.md` §171).

**The quorum entity is structural and not signed.** Authorization for `:create` is per Coherent Capability — application-level grants cover `system/quorum:create`, not raw `tree:put` to `system/quorum/...`.

## 3. Choosing a signer-resolution mode

**`concrete` mode (default).** Each entry in `signers` is a specific peer-identity hash. K-of-N verification matches against those exact identities. If a constituent rotates their keypair (their peer hash changes), their slot is **invalidated** until an explicit `quorum-update` swaps the new hash in.

**`identity-resolved` mode.** Each entry is an identity reference. The resolver (registered by EXTENSION-IDENTITY) looks up the identity's **controller** at the validation moment (or at `as_of` for time-travel), and that controller's peer hash participates in the K-of-N count. Constituent key rotation is **transparent** — the quorum's signer slot keeps pointing at the same identity; identity's internal cert chain handles rotation.

**Which to choose** (lifted from `GUIDE-MULTISIG.md` §6.1, updated for v3.3 vocabulary — same trade-off applies at the entity-layer K-of-N):

> **Trade-off: identity-resolved vs concrete in cross-quorum contexts.** Identity-resolved buys transparent rotation: a constituent's keypair rotation is invisible to the quorum (resolver picks up the identity's current controller at issuance). The cost: the quorum's constituency is coupled to each constituent's identity continuity. If a constituent loses their identity (quorum-below-threshold; identity dies), this quorum has lost a member — even though the constituent's recovery process is independent. Concrete buys isolation: the quorum points at specific keypairs, independent of constituents' identity flows. The cost: each constituent's keypair rotation requires an explicit `quorum-update` to swap the new hash in.
>
> **Recommendation:** identity-resolved for federations and dynamic-membership groups (constituents rotate keys frequently; explicit quorum-update friction outweighs coupling risk); concrete for high-stakes recovery quorums (deliberate update on rotation is acceptable; isolation from constituents' identity flows is desired). Identity's own recovery quorum uses `concrete`.

**Other modes.** Extensions can register custom modes via `system/quorum:register_resolver(mode_name, resolver_handler)`. The resolver is `(signer_ref, ctx, as_of?) → resolved_peer_hash`; deterministic and side-effect-free. Bounded recursion: `max_resolver_depth = 8` (per spec §5.2) with cycle detection, the bound carried across every hop of one top-level call. A member whose resolution cycles, runs too deep or resolves to nothing contributes no signer, and the rest of the set still resolves; `identity_resolver_cycle` and `identity_resolver_max_depth_exceeded` are that slot's diagnostics, never the set's answer, so one member cannot veto its quorum.

## 4. Updating a quorum

`system/quorum:update` produces a `quorum-update` attestation — the substrate edge that records "the quorum's membership changes to this":

```
EXECUTE
  resource: system/quorum/{hex(Q)}                 ; the quorum's path, never the event's
  operation: system/quorum:update
  params: {
    quorum_id:      <Q>
    new_signers:    [<peer_d>, <peer_b>, <peer_c>]   ; replacing peer_a with peer_d
    new_threshold:  2
    supersedes:     <prev_quorum_update_hash>?       ; or null on first update
  }
  ; result: {update_hash: <hash>}
  ; signatures: K-of-N from the set the superseded update puts in effect
  ; (the quorum entity's own set for a first update; NOT from new_signers).
  ; Carried in included, they are kept by the operation; signed later, they
  ; are kept by whoever receives them, and the update takes effect then.
```

**What the resource names.** The event's path contains the hash of an attestation the handler has not authored yet, so the caller names the quorum's path, `system/quorum/{hex(Q)}`, and a resource naming any other quorum is `400 invalid_request`. The handler derives the event path, and that path is your access too (core §6.8 row 1): a grant that covers `system/quorum/{hex(Q)}` and not its `event/` subtree admits the dispatch and is refused at the bind with `403`. Grant both.

**An update counts only once it verifies.** `:update` binds the update whether or not it is signed. `current_signer_set` counts it only when K of the set its predecessor puts in effect have signed it, and a signature kept after the binding makes it take effect at the next call, with no other write. An unsigned update, or one bound by a plain `tree:put` without its signatures, changes nothing.

A `quorum-update` is a `system/attestation` per `EXTENSION-ATTESTATION` with `properties.kind = "quorum-update"`. Stored at `system/quorum/{q}/event/{hash_hex}`. Per-quorum supersedes chain — the new update supersedes the previous quorum-update (or carries `supersedes: null` for the initial one). The effective signer set after a `quorum-update` is `(new_signers, new_threshold)`.

**Identity is a consumer, not a definer.** When an identity's quorum membership changes, identity's controller (or a tool acting on its behalf) calls `system/quorum:update` on the identity's `trusts_quorum`. Identity does NOT define its own quorum-update kind. Same for group, cluster, etc. — all consumers route through the substrate ops.

## 5. Publishing quorum state for contact-side discovery

`system/quorum:publish` produces a `quorum-publish` attestation — a contact-visible snapshot of current quorum state used by external peers as a trust anchor (e.g., for compromise-recovery validation):

```
EXECUTE
  resource: system/quorum/{hex(Q)}                 ; the quorum's path, as for :update
  operation: system/quorum:publish
  params: {
    quorum_id:        <Q>
    signers:          [<peer_a>, <peer_b>, <peer_c>]
    threshold:        2
    published_handle: <peer_a_hash>?              ; consumer-extension hook
                                                  ; (identity sets to controller's
                                                  ;  key in 3-key default)
    supersedes:       <prev_publish_hash>?
  }
```

**The snapshot names keys.** A publish's `signers` are the resolved peer hashes `current_signer_set` returned at publication, and nobody resolves them again — that is what lets a contact use a cached publish as an anchor without knowing the quorum's mode or any member's controller. The initial publish must name the current set, compared as a set with the same threshold (order and repetition do not matter); a mismatch is `400`, and a forked chain is `409 quorum_chain_forked`.

**What a publish verifies by (normative, spec §3.3).** A publish verifies when **either** (1) its `signers` and `threshold` equal the reader's current set C and K of C sign it, **or** (2) it supersedes a publish that verifies and is not revoked, and K of that predecessor's snapshot, as written, sign it. A first publish verifies only by (1). Clause (2) pins the supersedes chain to cached prior state — a contact who cached `publish_v1` can validate `publish_v2 supersedes publish_v1` against the snapshot they have, independent of intervening `quorum-update` events.

**The head.** A reader that relies on the chain uses its head: the verifying, unrevoked publish that no verifying publish supersedes. Two heads are a fork and determine nothing. After a `quorum-update`, no publish agrees with C until you publish again, so republish with a successor signed by the previous snapshot **and** by the current set; then it verifies both at a contact that cached the old snapshot and at a reader that holds the update.

This is generic, not identity-specific. Any consumer that caches prior `quorum-publish` state externally (federations, public registries, etc.) needs the cryptographic continuity to validate successor publishes.

**`published_handle` and other extra `properties` keys are consumer-extension hooks.** EXTENSION-QUORUM doesn't interpret them. Identity sets `published_handle` to the contact-side handle (the controller's key in 3-key default; the identifier's key in 4-key advanced). Other consumers may set their own keys for their own purposes.

## 6. Validating K-of-N over an entity

```
QUORUM.verify_k_of_n_signatures(entity_hash, signer_set, threshold, ctx) → bool
```

Counts valid signatures from `signer_set` over `entity_hash`. Returns true once `threshold` valid signatures are counted. Composes substrate-level `find_signature_by_signer` + `verify_signature` (per `EXTENSION-ATTESTATION` §4.0).

You typically don't call this directly — you call `current_signer_set(quorum_id, ctx)` first to get `(signers, threshold)`, then pass that to the verifier. **The set it returns is already resolved: do not resolve it again**, or under `identity-resolved` you ask for the controller of a controller and every slot drops. Or you call `system/quorum:verify`, the helper-wrapping op:

```
EXECUTE
  operation: system/quorum:verify                  ; no resource: it binds nothing
  params: {entity_hash: <h>, quorum_id: <Q>}
  ; result: {valid: bool, signed_by: [<hash>, ...], reason?: string}
```

`:verify` answers a read: when no set is determined it returns `200 {valid: false, signed_by: [], reason}`, with `reason` `"quorum_chain_forked"` or `"quorum_resolver_unavailable"`. Branch on `reason` — a fork needs a lifecycle action, and too few signatures does not. A `quorum_id` that names no quorum is `404 quorum_not_found`.

**Every reader judges a quorum's statement K-of-N by default.** EXTENSION-QUORUM registers a verifier with EXTENSION-ATTESTATION at install (spec §4.4), so `attestation:verify` and every liveness check verify an attestation whose `attesting` is a quorum K-of-N, its revocations included, with nothing passed by the caller.

## 7. Walking the signer set with `current_signer_set`

`current_signer_set(quorum_id, ctx, as_of?)` returns `(signers, threshold)` at a moment in time. The walk:

1. Reads `system/quorum/{q}` for initial signers + threshold.
2. Starts at the quorum entity and steps forward through `quorum-update`s, counting an update only if K of the set its predecessor puts in effect have signed it (the entity's own set for a first update). Presence in the tree counts for nothing.
3. At each step follows the one verified successor that heads a branch (per `as_of` if provided) — a revoked or expired update with a live update above it is passed through. **Two such successors of one event are a fork:** `current_signer_set` returns `quorum_chain_forked` and nothing verifies as the quorum; it never picks a branch.
4. Applies the signer-resolution mode once: `concrete` returns hashes as-is; `identity-resolved` calls the registered resolver per signer (resolver receives `as_of` — historical resolution required).

**A quorum's revocation of its own update hands control back.** K of the set that update installed can revoke it, which restores the set before it; the set it replaced cannot. That revocation is final: nothing reverses it, and the set that then holds the quorum moves on by signing a successor.

**Time-travel matters for cap chain validation.** A cap signed under `quorum_v1` should remain validatable after `quorum_v2` lands. Pass `as_of = cap_issuance_timestamp`; the resolver returns the controller live at that time. Without `as_of` propagation, identity-resolved quorums break in mid-flight signing across rotations (this is exactly the bug the v3.3 cross-impl batch closed).

**Caching is optional** (spec §4.2.1, normative): a cached answer MUST be what a fresh walk returns at that call. Cache the **unresolved** `(signers, threshold)` and resolve at every call — a cached resolution keeps counting a member controller its own quorum has revoked. An implementation that caches invalidates or re-checks on:

| Trigger | Invalidate or re-check? |
|---|---|
| Any binding under `system/quorum/{q}/event/` — a local op, a sync, or a plain `tree:put` | YES |
| Any signature over one of those events becoming findable (a late-signed update) | YES |
| Any revocation that targets one of those events | YES |
| Nothing changed | Permitted |
| Activity on a different `quorum_id` | Not required |

Examples of conformant mechanisms (spec §4.2.1): a hook on each trigger; routing every such write through one op that invalidates; or caching the verified prefix of the chain and re-checking the unverified updates at every call.

Cross-impl conformance checks answers via TV-QF12–TV-QF15 and TV-QF14a, so an implementation with no cache passes them too.

**Synced updates and their signatures.** Signatures are not in `system/quorum/`, so a sync of that subtree does not bring them. The receiving side keeps each synced statement's entitled signatures, resolved by the quorum's mode (under `identity-resolved`, the members' controllers), through `system/signature:keep`, **before** any reader can see the statement (spec §4.2.2). It selects what to keep from what the same write binds, whatever the bind order.

## 8. Identifying a quorum: `is_quorum_id`

```
QUORUM.is_quorum_id(hash, ctx) → bool
```

Returns true iff `hash` refers to a `system/quorum` entity bound at `system/quorum/{hex(hash)}` on the local tree. **Path-based lookup, not content-store-only** — a quorum is "known" only if it's bound at its canonical path locally.

Used by identity's chain-walk terminate predicate (`identity_is_quorum_link`) and topology dispatch. **Race during bootstrap:** if `is_quorum_id` is called before the relevant quorum entity has been written (sync catch-up; bootstrap ordering), it returns false and dispatch falls through. Cert validation surfaces an appropriate failure (e.g., `chain_to_quorum_not_found`); implementations MAY retry validation after observing the relevant write but MUST NOT cache "not a quorum" status across writes. The primitive is stateless.

## 9. When to use entity-layer quorum vs cap-layer multi-sig (arbiter rule)

Both provide K-of-N, but at different layers. Pick by use case:

| Use case | Pick |
|---|---|
| Joint account (two parties co-sign every transfer) | **Cap-level multi-sig** — see GUIDE-MULTISIG §4.1 |
| Escrow / dual control (M-of-N humans approve a release) | **Cap-level multi-sig** — GUIDE-MULTISIG §4.2 |
| Threshold approval (board votes on funds movement) | **Cap-level multi-sig** — GUIDE-MULTISIG §4.4 |
| Login / per-operation approval (short-TTL fresh issuance) | **Cap-level multi-sig** — GUIDE-MULTISIG §4.6 |
| Recovery cluster (deployed identity-installed) | **Entity-layer quorum** — this guide; identity composes |
| Recovery cluster (V7-only, no identity) | **Cap-level multi-sig** under Architecture A1 — GUIDE-MULTISIG §4.3 |
| Identity attestation: certify a controller or agent | **Entity-layer quorum** — identity uses K-of-N over `identity-cert` attestations |
| Identity rotation-recovery (compromise-driven) | **Entity-layer quorum** — identity uses K-of-N over the recovery attestation |
| Quorum membership change | **Entity-layer quorum** — `system/quorum:update` (this guide) |
| Group governance (federation, admin-set, all-members) | **Entity-layer quorum** — group uses K-of-N over governance attestations |
| Cluster vote (planned) | **Entity-layer quorum** — cluster will use K-of-N over vote attestations |

**Two heuristics:**

- **Are you signing a capability token?** → cap-layer (V7 + GUIDE-MULTISIG). The local-peer-in-signers rule applies.
- **Are you signing a non-cap entity (attestation, snapshot, vote)?** → entity-layer (this guide). No local-peer-in-signers rule.

The two never mix in the same chain. Identity's recovery quorum is entity-layer; if Alice also wants per-transaction co-sign on funds movement, that's a separate cap-layer multi-sig cap.

## 10. Pitfalls

- **Don't validate quorum entities via `verify_capability_chain`.** Three-parallel-mechanisms invariant: `system/quorum` entities have their own validator (`verify_k_of_n_signatures` over their self-events). Quorum entities never enter cap-chain verification.
- **Don't grant raw `tree:put` to `system/quorum/...`.** Bypasses the handler's structural checks. Grant `system/quorum:create` / `:update` / `:publish` instead (Coherent Capability principle). A raw put gains nothing a reader counts, though: an update counts only if it verifies, however it was bound.
- **Don't name the event path as the resource of `:update` or `:publish`.** Name the quorum's path, and hold a grant over its `event/` subtree as well.
- **Don't skip `as_of` when validating historical signatures.** A cap-chain link signed under a prior quorum must validate against THAT quorum's signer set (identity-resolved mode resolves the controller live AT issuance, not now). Pass `as_of`.
- **Don't fall back from unknown `signer_resolution` to `concrete`.** Fail-closed required (spec §5.3.1). A typo'd or future mode name with no resolver MUST return `quorum_resolver_unavailable`, not silently re-interpret identity references as peer references.
- **Don't sign a superseding `quorum-publish` with the previous snapshot alone after the set has changed.** The previous snapshot's signatures are what a contact that cached it checks; a reader that holds the update chain checks the current set's. Sign with both.
- **Don't resolve a publish's `signers`, or a set `current_signer_set` returned.** Both are already peer hashes.
- **Don't break a fork's tie.** Two verified successors of one event determine no set; members should not sign two successors of one event.
- **Don't rely on `is_quorum_id` returning true during sync catch-up.** It's stateless and path-based. If the quorum entity hasn't synced yet, `is_quorum_id` returns false; consumers retry after the relevant write.

## 11. Reference

**Helpers (spec §4):**
- `verify_k_of_n_signatures(entity_hash, signer_set, threshold, ctx)` — K-of-N count over an entity hash.
- `current_signer_set(quorum_id, ctx, as_of?)` — walk the chain; returns `(signers, threshold)`. Time-travel via `as_of`.
- `is_quorum_id(hash, ctx)` — path-based lookup at `system/quorum/{hex(hash)}`.

**Resolver hook (spec §5.2):**
- `system/quorum:register_resolver(mode_name, resolver_handler)` — register a custom signer-resolution mode. Handler is `(signer_ref, ctx, as_of?) → peer_hash`. Bounded by `max_resolver_depth = 8` with cycle detection.
- Built-in mode: `concrete` (default; signers ARE peer hashes).
- Identity-registered mode: `identity-resolved` (signers are identity references; resolves to current controller).

**Handler operations (spec §6, all path-as-resource MUST):**
- `system/quorum:create` — instantiate a `system/quorum` entity.
- `system/quorum:update` — issue a `quorum-update` attestation; signed K-of-N by the set the superseded update puts in effect. Resource: the quorum's path.
- `system/quorum:publish` — issue a `quorum-publish` attestation; verifies when anchored at the current set and signed by it, or when it continues a verifying chain signed by the previous snapshot as written. Resource: the quorum's path.
- `system/quorum:verify` — convenience wrapper: `current_signer_set` + `verify_k_of_n_signatures`; no resource; `reason` when no set is determined.

**Error codes (spec §6.6):** `400 quorum_resolver_unavailable`, `404 quorum_not_found`, `409 quorum_chain_forked`; every other refusal carries its status's default code.

**Path layout (spec §7):**
```
system/quorum/
   {quorum_id_hex}                    ← quorum entity (structural; not signed)
   {quorum_id_hex}/event/{hash_hex}   ← quorum-update + quorum-publish attestations
                                        (kind-discriminated; same path subtree)
```

**Cross-impl test vectors:**
- TV-Q1–TV-Q5 (signer-resolution mode dispatch + fail-closed)
- TV-Q6–TV-Q9 (`is_quorum_id` semantics)
- TV-QF12–TV-QF15, TV-QF14a (the cache answers as a fresh walk)
- TV-Q-V16a–c (historical-state resolution with `as_of`)
- TV-Q-V-IDENTITY-2 + cycle and slot vectors (a failing member voids its own slot)

All in `VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md`. Implementations MUST pass every vector for conformance.

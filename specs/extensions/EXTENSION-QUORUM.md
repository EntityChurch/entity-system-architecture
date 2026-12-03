# Quorum Extension — Normative Specification

**Version**: 1.6
**Status**: Draft
**Depends**: ENTITY-CORE-PROTOCOL.md (0.8.3.31+); EXTENSION-ATTESTATION.md (v1.6+)
**Related**: EXTENSION-IDENTITY.md (consumes; identity quorums use the `concrete` mode by default; identity registers `identity-resolved` mode for group-style consumers); future consumers — group, cluster, transaction, governance, multi-sig committee

**The dependency contract** (per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3 — *"an implementer scanning
the spec should be able to answer 'what does installing this extension touch' from the header
alone"*). Every entry below is derived from this document's own sections, cited beside it.

**Used by (informative):**
- `EXTENSION-IDENTITY` — identity quorums use the built-in `concrete` mode by default, **and
  identity registers the `identity-resolved` mode** against this extension's §5.2 hook for
  group-style consumers.
- Named future consumers: group, cluster, transaction, governance, multi-sig committee.

**Owned namespaces:**
- `system/quorum/` **(closed)** — §7. Occupants: `system/quorum/{quorum_id_hex}`, the quorum entity
  itself (**structural; not signed**), and `system/quorum/{quorum_id_hex}/event/{hash_hex}`, the
  self-event attestations. **This subtree is the canonical location `current_signer_set` walks.**
- **Both hash segments are `[hold-and-fetch]` — format-free** (§7, normative). A consumer reaches
  this subtree already holding the hash. **Use them verbatim at whatever width their own format byte
  implies**; do not re-derive under the local format and do not assume a width. A quorum running a
  non-floor home format addresses its own events in its own space, coherently.

**Owned `properties.kind` values** — two, both namespaced per `EXTENSION-ATTESTATION.md` §3.2:
- **`"quorum-update"`** (§3) — signer-set change.
- **`"quorum-publish"`** (§3) — the K-of-N-signed, supersede-chained binding of the quorum to its
  current handle.
- `"revocation"` is **not** ours; it is the universal substrate kind owned by
  `EXTENSION-ATTESTATION`.

**Owned handler ops** — handler at pattern `system/quorum` (§6):
- `system/quorum:create` · `:update` · `:publish` · `:verify` (§6).
- `system/quorum:register_resolver` (§5.2) — the extension point below. There is no `register` operation.
- **Serve bound:** the handler declares `max_scope` covering `system/quorum/*` and
  `system/quorum/*/event/*` for `create`, `update` and `publish` (§6; `ENTITY-CORE-PROTOCOL.md` §6.8).

**Error codes:** §6.6.

**Extension points exposed:**
- **The pluggable signer-resolution hook (§5.2) — the load-bearing one.**
  `system/quorum:register_resolver(mode_name, resolver_handler)` makes `mode_name` a valid
  `signer_resolution` value. **The resolver handler MUST be deterministic and side-effect-free**;
  `current_signer_set` invokes it once per signer and returns the resolved set, and its output
  participates in the K-of-N count exactly as a `concrete` signer would. **It takes an optional
  `as_of`** — when set, the resolver MUST return the signer that was live at that time, not the
  current one.
- **Multi-registration is a refusal, not a merge (§5.2, normative).** Registering an already-
  registered `mode_name` **MUST** return `resolver_already_registered`. Implementations **MUST NOT**
  silently replace, override or stack handlers. Idempotent re-registration of the *same* handler is
  implementation-defined and SHOULD be a no-op for hot reload. **There is no
  `unregister_resolver`** — replacing a handler requires explicit unregistration, which is out of
  scope for v2 because no consumer needs it.
- **The built-in `concrete` mode requires no other extension** (§5.1) — this extension is usable
  standalone, and rotation of a constituent's keypair invalidates that slot until an explicit
  `quorum-update` swaps the hash.

**Extension points consumed:**
- **`EXTENSION-ATTESTATION` (v1.6+) — a hard dependency.** Quorum self-events *are* attestations;
  this extension supplies only the storage convention, per `EXTENSION-ATTESTATION.md` §7's rule that
  the primitive mandates no path.
- **`EXTENSION-ATTESTATION`'s attesting-party verifier hook** (`EXTENSION-ATTESTATION.md` §4.0,
  `system/attestation:register_attesting_verifier`) — this extension registers one at install (§4.4).
- **The core signature handler, `system/signature:keep`** (`ENTITY-CORE-PROTOCOL.md` §6.2) — the
  operations that create a quorum statement, and the receiving side of a sync, keep the signatures of
  its entitled signers through it (§4.2.2, §9.1). This extension declares no scope under any
  `system/signature/` path.
- **The `system/quorum:*` operations are the authorized path** for instantiating quorum entities;
  direct `tree:put` bypasses the handler's structural checks (§8), the same Coherent Capability
  position attestation takes. It confers nothing a reader counts: the walk counts only verified
  updates (§4.2).
**Synthesis**: SYSTEM-IDENTITY-COMPOSITION.md (single-entry-point overview of the three-extension layering); EXPLORATION-IDENTITY-LENSES-AND-CONVERGENCE.md §4a.11–§4a.15 (the design path)

---

> **Path notation.** Paths in this document use peer-relative notation (without leading `/{peer_id}/`). All peer-relative paths resolve to the local peer's namespace. See `ENTITY-CORE-PROTOCOL.md` §1.4 for the path model.

---

> ⚠ **DRAFT — UNDER REDESIGN — KNOWN SECURITY DEFECTS. Do not rely on this extension for authority decisions.**
> It is part of the identity cluster (`EXTENSION-IDENTITY`, `EXTENSION-QUORUM`, `EXTENSION-ATTESTATION`,
> `EXTENSION-GROUP`, and `EXTENSION-ROLE` where it consumes IDENTITY). A review of the cluster found defects that a
> remote party who holds, or once held, a key can exploit. They have one structural source: authority is found by
> search rather than followed by hash, no single function says who holds authority now, and a removal is a separate
> record that each reader must find. They are not being corrected one at a time; the cluster is being redesigned.
> **The core protocol is unaffected:** no extension changes a capability verdict (`ENTITY-CORE-PROTOCOL.md` §5.10), and
> a peer without the cluster grants to keys and interoperates.
>
> **Known in this document:**
> - the entity bound at `system/quorum/{hex(q)}` is never compared with `q`, so whoever can bind that path replaces the signer set every K-of-N verdict for `q` rests on (§4.2, §4.3)
> - the threshold range is checked only by `:update` (§6.2); `verify_k_of_n_signatures` accepts `threshold: 0`, which verifies a statement with no signatures (§4.1)
> - under `identity-resolved`, a member's key rotation changes the set that judged an earlier update, so the walk can return to a retired set (§4.2)
> - a fork of the update chain leaves no current set, and K keys of a retired set can create one (§4.2)

## 1. Overview

K-of-N consensus over an entity is a **primitive authorization pattern**, not an identity-specific feature. EXTENSION-QUORUM defines the K-of-N node type in the system's signed-graph substrate.

This extension defines:
1. The `system/quorum` entity (the K-of-N node — a signer roster + threshold).
2. The K-of-N validation primitive (`verify_k_of_n_signatures`) callable on any entity.
3. The current-signer-set resolver (`current_signer_set`) that walks quorum-update attestations to determine the live signer set.
4. Conventions for quorum self-events (`quorum-update`, `quorum-publish`) as `system/attestation` entities per `EXTENSION-ATTESTATION.md`.
5. A pluggable signer-resolution interface (`concrete` built in; consumers MAY register additional modes such as `identity-resolved`).
6. Four handler operations: `system/quorum:create`, `:update`, `:publish`, `:verify`.

The quorum primitive is genuinely thin: one entity type, two helpers, two attestation conventions, pluggable signer-resolution. Identity, group, cluster, transaction, governance, and any K-of-N-needing extension consume it directly.

This extension does **not** define:
- Identity semantics (lives in `EXTENSION-IDENTITY.md`).
- The cap-layer multi-sig primitive (lives in V7 / `PROPOSAL-MULTISIG-CORE-PRIMITIVE.md`; separate K-of-N at the cap-issuance layer).
- Trust framework semantics (deferred).

---

## 2. The principle

The `system/quorum` entity is a **special node in the signed graph** — it doesn't have a single keypair; its "signature" is K signatures from N constituent peers. The validator (`verify_k_of_n_signatures`) is the only mechanism that distinguishes quorum from a regular peer node.

**Quorum self-events (update, publish) are attestations.** A `quorum-update` is an attestation by the quorum about itself ("the quorum's membership changes to this"); a `quorum-publish` is an attestation by the quorum about itself ("the quorum's current state is this"). Both fit the attestation primitive's data shape; their `properties.kind` distinguishes them; their K-of-N signature topology is applied by quorum's validator.

---

## 3. Type definitions

### 3.1 `system/quorum`

The K-of-N signing node entity.

```
system/quorum := {
  fields: {
    signers:           {array_of: {type_ref: "system/hash"}}
                                                  ; constituent peer identity hashes
                                                  ; (or, in identity-resolved mode,
                                                  ; references to public identities)
    threshold:         {type_ref: "primitive/uint"}
                                                  ; K
    signer_resolution: {type_ref: "primitive/string", optional: true}
                                                  ; resolver-mode identifier; "concrete" (default)
                                                  ; or any mode registered by another extension
                                                  ; via the resolver-registration hook (§5.2)
    name:              {type_ref: "primitive/string", optional: true}
    metadata:          {type_ref: "primitive/any", optional: true}
  }
}
```

Stored at: `system/quorum/{quorum_id_hex}` (where `quorum_id` is the entity's content hash).

The quorum entity is structural and is not itself signed. Authorization for the quorum's role flows from its constituents collectively K-of-N-signing other entities (top-level identity certs; quorum-update attestations; quorum-publish attestations; cluster votes; transaction approvals; etc.).

### 3.2 The `quorum-update` attestation convention

**`"quorum-update"` is a `properties.kind` value owned by THIS extension** (EXTENSION-QUORUM). Per the kind-ownership table in `EXTENSION-ATTESTATION.md` §3.2.

Consumers (identity, group, cluster, etc.) that need to update a quorum's membership do so by calling EXTENSION-QUORUM's operations on the relevant `quorum_id`, NOT by minting their own quorum-update-shaped attestations. Within `system/quorum/{q}/event/...` paths the kind name MUST be unambiguous so quorum's validators dispatch correctly.

A `quorum-update` is a `system/attestation` entity (per `EXTENSION-ATTESTATION.md`) with this shape:

```
system/attestation {
  attesting:  <quorum_id>                          ; self-attestation: the quorum
  attested:   <quorum_id>                          ; self-attestation: same value
  properties: {
    kind:           "quorum-update",
    new_signers:    [<peer_hash>, ...],            ; new constituent set
    new_threshold:  <K>,                            ; new K
  }
  supersedes: <previous_quorum_update_hash>?      ; per-quorum supersedes chain
  not_before: ...?
  expires_at: ...?
}
```

**Signed K-of-N by the set the superseded update puts in effect**, read from that update's own `new_signers` and `new_threshold`; a first `quorum-update` (`supersedes: null`) is signed K-of-N over the quorum entity's own `signers` and `threshold`. Members are resolved as §4.2's historical-state rule says. The judging set is never `current_signer_set` at the reader's `as_of`: that answer depends on whether the statement being judged counts (§4.4). These are the update's **entitled signers**: the signatures its creating operation and a keeper keep (§4.2.2, §6.2).

Stored at: `system/quorum/{quorum_id_hex}/event/{hash_hex}` per §7.

The supersedes chain is per-quorum: a `quorum-update` supersedes the previous `quorum-update` for the same quorum (or carries `supersedes: null` as the initial entry). The effective signer set after a `quorum-update` is `(new_signers, new_threshold)`, once the update counts (§4.2).

### 3.3 The `quorum-publish` attestation convention

**`"quorum-publish"` is a `properties.kind` value owned by THIS extension** (EXTENSION-QUORUM). Per kind-ownership rules in `EXTENSION-ATTESTATION.md` §3.2.

A `quorum-publish` is a `system/attestation` entity with this shape:

```
system/attestation {
  attesting:  <quorum_id>                          ; self-attestation: the quorum
  attested:   <quorum_id>                          ; self-attestation: same value
  properties: {
    kind:               "quorum-publish",
    signers:            [<peer_hash>, ...],        ; snapshot of current effective signers,
                                                    ; as resolved peer hashes (never resolved again)
    threshold:          <K>,                        ; current K
    published_handle:   <peer_hash>?,              ; optional; consumer-extension hook
                                                    ; for publishing a primary peer-hash that
                                                    ; consumers' clients cache as the consumer's
                                                    ; published handle. Substrate-neutral —
                                                    ; consumer extensions define semantics within
                                                    ; their own framework.
    ...                                            ; additional consumer-extension keys
                                                    ; (extensible per consumer needs)
  }
  supersedes: <previous_quorum_publish_hash>?
  not_before: ...?
  expires_at: ...?
}
```

**The snapshot names keys, and nothing resolves it (normative).** A `quorum-publish`'s `signers` are peer hashes: the set `current_signer_set` returns at publication, resolved by the quorum's mode (§4.2, §5). **No reader resolves a publish's `signers` again.** §4.2's historical-state resolution applies to a `quorum-update`'s `new_signers` and to the quorum entity's `signers`, never to a publish's. A reader that holds the publish and not the update chain needs no resolution mode and no member's controller state to use it as an anchor, because it holds keys. Under `concrete` nothing is resolved in any case. After a member's controller rotates under `identity-resolved`, the snapshot names the old controller until the next publish, which the previous snapshot's set signs.

**What judges a publish (normative).** Let C be `current_signer_set(quorum_id)` at the reader's `as_of`. Publishes are not in that walk (§4.2 walks `quorum-update` only), so computing C never reaches this rule. A publish P verifies as the quorum's when one of these holds, and in no other case:

1. **P is anchored.** Its `signers`, as a set, and its `threshold` equal C's, and K of C sign it. This holds for a first publish and a superseding one alike.
2. **P continues a verifying chain.** P supersedes a publish that verifies and that the quorum has not revoked (§4.4), and K of that predecessor's `signers` and `threshold`, as written, sign it (the pinning below).

A first publish (no `supersedes`) verifies only under (1). The recursion in (2) is bounded, because `supersedes` is a content hash; it is computed under §5.2's bound, with C taken once per top-level call. A publish is never judged by the set in effect when it was made: a set the chain has replaced can sign a statement claiming any moment and any chain position.

**"Previous quorum" pinning (normative).** For clause (2), the K-of-N validation MUST use the prior publish's `properties.signers` snapshot directly, as written — NOT `current_signer_set` resolved at the time of the prior publish. Concretely: to validate `publish_v2 supersedes publish_v1` under (2), the verifier reads `publish_v1.properties.signers` and `publish_v1.properties.threshold` and verifies K-of-N over `publish_v2.content_hash` against that exact snapshot. This pins the supersede chain to cached prior state and is independent of intervening `quorum-update` events.

**The head (normative).** The head of a quorum's publish chain is a verifying publish that the quorum has not revoked (§4.4) and that no verifying publish supersedes. A reader that relies on the publish chain uses the head. **More than one head is a fork of the publish chain, and it determines nothing**, whether or not the heads name the same set and whether or not they are first publishes (§4.2 rules the same for updates). A revoked publish is not a head: a publish superseded by a revoked one stays superseded and does not become the head again; if the only candidate is revoked, the chain has no head; and a later publish that continues the revoked one's predecessor is the head, not a fork.

**Republishing.** After a `quorum-update`, a threshold change, or a member's controller rotation under `identity-resolved`, no publish agrees with C until the quorum publishes again, and a reader that holds the chain has no head until then; a consumer that cached a publish is unaffected. The republish is a successor signed K-of-N by the previous snapshot, and for readers that hold the update chain it is also signed by the current set. Where the previous snapshot's keys are gone, a fresh first publish signed by the current set anchors at every reader that holds the update chain. A reader that holds no `quorum-update` takes the quorum entity's set as C and verifies from the first publish: first-contact trust in whatever state reached it, as for the update chain.

**Entitled signers.** A publish's entitled signers, whose signatures its creating operation and a keeper keep (§4.2.2, §6.3), are: for a superseding publish, the predecessor's `signers` as written; and for any publish that names C, C's as well.

Stored at: `system/quorum/{quorum_id_hex}/event/{hash_hex}` per §7.

The pinning rule is generic (not identity-specific): any consumer that caches prior `quorum-publish` state externally needs the cryptographic continuity to validate successor publishes.

The `published_handle` and other extra `properties` keys are consumer-extension hooks. EXTENSION-QUORUM doesn't interpret them; consumer extensions define semantics within their own framework (e.g., a consumer may use `published_handle` to record a primary peer-hash that consumers' clients cache as the consumer's published handle). Substrate stays neutral on the field's meaning.

### 3.4 Closed-namespace ownership (normative)

The `system/quorum/...` subtree is owned by EXTENSION-QUORUM. Quorum entities bind at `system/quorum/{quorum_id_hex}`; quorum self-events (`quorum-update`, `quorum-publish` per §3.2 / §3.3) bind at `system/quorum/{quorum_id_hex}/event/{hash_hex}` per §7. Other extensions MUST NOT bind paths inside `system/quorum/...`. Extensions consuming a quorum (e.g., EXTENSION-HISTORY tracking transitions for a quorum, EXTENSION-ROLE referencing a quorum's authority) MUST use their own top-level namespace (`system/history/...`, `system/role/...`, etc.), NOT nest under `system/quorum/{q}/`. Mirrors the closed-namespace invariant in EXTENSION-ATTESTATION.md §7.

---

## 4. Validation helpers

### 4.1 `verify_k_of_n_signatures`

```
verify_k_of_n_signatures(entity_hash, signer_set, threshold, ctx) → bool
  ; signer_set is a RESOLVED set (current_signer_set's output, or a publish's
  ; signers as written); this function resolves nothing.
  ; For each candidate signer in signer_set, find a signature over entity_hash
  ; that verifies under the signer's key, dispatched from the signer's key_type
  ; (ATTESTATION find_signature_by_signer / verify_signature).
  ; Return true once threshold valid signatures have been counted.

  signed = empty set
  for candidate in signer_set:
    if candidate in signed: continue                       ; each signer counts once
    sig = find_signature_by_signer(entity_hash, candidate, ctx)
    if sig is null: continue                               ; not found
    candidate_peer = resolve_peer(candidate, ctx)
    if candidate_peer is null: continue
    if verify_signature(sig, candidate_peer, entity_hash):
      signed.add(candidate)
      if len(signed) >= threshold: return true
  return len(signed) >= threshold
```

`find_signature_by_signer`, `resolve_peer`, and `verify_signature` are defined in `EXTENSION-ATTESTATION.md` §4.0. `find_signature_by_signer` returns a candidate, from the request's `included` and then the invariant pointer, only if its bytes verify over `entity_hash` under the signer's key (`ENTITY-CORE-PROTOCOL.md` §3.5's read recipe); `resolve_peer` returns the `system/peer` entity (V7's peer-keypair entity, NOT EXTENSION-IDENTITY's identity layer) for a given peer hash; `verify_signature` verifies over the hash asked about, never over the signature entity's `target`, dispatched from the signer's `key_type`. A signature not found by that lookup is not counted.

**A signer set is resolved once (normative).** `verify_k_of_n_signatures` takes a resolved set and resolves nothing. A caller that hands it `current_signer_set`'s output MUST NOT resolve the set again: under `identity-resolved` a second resolution asks for the controller of a controller and drops every slot.

This is the K-of-N validator. Consumers (including `EXTENSION-IDENTITY.md` for top-level certs and EXTENSION-QUORUM itself for `quorum-update` / `quorum-publish` attestations) call this when their topology rule is "K of N must sign."

### 4.2 `current_signer_set`

```
current_signer_set(quorum_id, ctx, as_of?: uint) → (signers, threshold) or error
  ; Walk the verified quorum-update chain forward from the quorum entity to
  ; determine the effective signer set + threshold at as_of, then resolve it once.
  ; Default behavior (as_of unset): return the current state at the current time.
  ; Historical behavior (as_of specified): return the state that was live at as_of.

  quorum = ctx.entity_tree.get("system/quorum/" + hex(quorum_id))
  if quorum is null or quorum.type != "system/quorum":
    return error("quorum_not_found")                         ; §6.6

  head = walk_update_chain(quorum_id, quorum, ctx, as_of)
  if head is error: return head                               ; quorum_chain_forked
  (signers, threshold) = set_in_effect(head, quorum)          ; unresolved
  return (resolve_set(signers, quorum, ctx, as_of), threshold)

set_in_effect(event, quorum) → (signers, threshold)
  ; The UNRESOLVED set an event puts in effect, read from its own fields.
  if event is null:                                ; the quorum entity itself
    return (quorum.data.signers, quorum.data.threshold)
  if event.properties.kind == "quorum-update":
    return (event.properties.new_signers, event.properties.new_threshold)
  if event.properties.kind == "quorum-publish":    ; keys as written; never resolved (§3.3)
    return (event.properties.signers, event.properties.threshold)

resolve_set(signers, quorum, ctx, as_of) → [peer_hash] or error
  ; Resolution-mode dispatch (§5.1, §5.2): the resolver runs once per signer,
  ; at every call (§4.2.1), under ctx's resolution bound (§5.2).
  mode = quorum.data.signer_resolution or "concrete"
  if mode == "concrete": return signers
  resolver = lookup_resolver(mode)
  if resolver is null:
    return error("quorum_resolver_unavailable", ...)          ; §5.3.1, §6.6
  resolved = []
  for s in signers:
    r = resolver(s, ctx, as_of=as_of)
    if r is a peer hash: resolved.append(r)                   ; a failing slot contributes
  return resolved                                             ; no signer (§5.2)

is_update_link(u, prev, quorum_id, quorum, ctx, as_of) → bool
  ; prev: the update u supersedes, or null for a first update (supersedes: null).
  ; Entitlement before the math: a field comparison can exclude, never admit.
  if u.attesting != quorum_id or u.properties.get("kind") != "quorum-update": return false
  (s, k) = set_in_effect(prev, quorum)
  resolved = resolve_set(s, quorum, ctx, as_of)
  if resolved is error: return false
  return verify_k_of_n_signatures(u.content_hash, resolved, k, ctx)

walk_update_chain(quorum_id, quorum, ctx, as_of) → update or null or error
  ; find_live_head (EXTENSION-ATTESTATION.md §5.3) started at the quorum entity,
  ; with is_update_link as each link's admissible, and its ambiguity case
  ; resolved as a fork. Liveness uses the default admissible, which for a
  ; statement whose attesting is this quorum is §4.4's verifier.
  current = null                                              ; the quorum entity
  loop:
    if current is null:
      candidates = EXTENSION_ATTESTATION.find_attestations_targeting(
        quorum_id,
        predicate=lambda a, _: a.properties.get("kind") == "quorum-update"
                               and a.supersedes is null,
        ctx=ctx)
    else:
      candidates = [a for a in EXTENSION_ATTESTATION.find_attestations_with_supersedes(
                                 current.content_hash, ctx)
                    if a.properties.get("kind") == "quorum-update"]   ; 1.4
    successors = [u for u in candidates
                  if is_update_link(u, current, quorum_id, quorum, ctx, as_of)
                  and heads_a_branch(u, ctx, as_of)]           ; §5.3
    if len(successors) > 1:
      return error("quorum_chain_forked", quorum_id=quorum_id,
                   fork_point=(current.content_hash if current is not null
                               else quorum_id))
    if len(successors) == 1:
      current = successors[0]
      continue
    if current is not null and is_attestation_live(current, ctx, as_of):
      return current
    return null                                               ; the entity's set
```

**The walk counts only a verified update (normative).** `current_signer_set` counts a `quorum-update` only if it is verified K-of-N over the set its predecessor puts in effect (§3.2), forward from the quorum entity. **The walk reads only `quorum-update` statements `[MUST]` (1.4)**: `walk_update_chain`'s candidates are filtered by kind before any verifier runs, so no statement of another kind — whatever its `supersedes` names — is verified during the walk. An update that does not verify is not a link: it changes no set and supersedes nothing. A signature the walk does not find by `EXTENSION-ATTESTATION.md` §4.0's lookup is not counted, and the walk does not fetch. **Presence in the tree or an index validates nothing (`ENTITY-CORE-PROTOCOL.md` §3.5), and the cache (§4.2.1) is what makes the walk cheap.** A correctly signed update counts however it was bound, a plain `tree:put` included. `system/quorum:update` binds an unsigned update and leaves gathering to the caller (§6.2), so signing after the binding is the ordinary road: **an update takes effect at the first call after its K-th entitled signature is findable**, with no other write.

**Branches (normative).** Every successor the walk considers heads a branch (`EXTENSION-ATTESTATION.md` §5.3, `heads_a_branch`): a revoked or expired update with a live branch above it is passed through. With no successor that is a link and heads a branch, the walk ends at the current update if it is live, and otherwise at the quorum entity's set.

**A forked chain determines no set (normative).** If more than one verified update heads a branch from the same event at `as_of`, two first updates included, `current_signer_set` returns `error: quorum_chain_forked`, carrying `quorum_id` and the fork point, and nothing verifies as the quorum at that `as_of`. A revoked or expired update whose branch has no live attestation is not a branch. The wire answer is §6.6's. `EXTENSION-ATTESTATION.md` §5.3's default for the ambiguity case, the larger `(not_before, content_hash)`, is **not** used for a quorum: both values are chosen by whoever signs, so the default would hand the quorum to whichever branch picked the larger value. Members SHOULD NOT sign two successors of one event.

**A quorum's revocation of its own update (normative).** A revocation by the quorum of one of its own `quorum-update`s counts when K of the set **that update installed** sign it (§4.4), and predecessor revival (`EXTENSION-ATTESTATION.md` §4.3) then restores the set before it. **The set an update replaced cannot revoke it.** While a later update heads a branch above the revoked one, the walk passes through it, so a revocation by a set that no longer holds the quorum changes nothing until every later set has handed control back past it. Such a revocation is final (§4.4). A set that wants a particular earlier set in effect signs a successor naming it.

**Historical-state resolution (normative).** Implementations MUST fully implement historical-state resolution. When `as_of` is specified, `current_signer_set` MUST return the signer set + threshold the walk above determines with every liveness evaluated at `as_of` (or the quorum entity's initial signers if no update is in effect at `as_of`). The resolver hook MUST honor `as_of` correspondingly: in `identity-resolved` mode, the resolver returns the controller live at `as_of`, not the current controller. `find_live_head` already takes `as_of` (per `EXTENSION-ATTESTATION.md` §5.3); the historical walk reuses its existing semantics. A judging set's members (§3.2) are resolved by this rule.

The use case: group quorums in `identity-resolved` mode with mid-flight signing across a controller rotation. A `quorum-update` signed by an identity's prior controller would fail K-of-N validation after that identity rotates, unless the validator resolves the constituent at the timestamp of the update being validated. Without `as_of` propagation, this is a hidden invariant break.

#### 4.2.1 Cache invalidation contract (normative)

**An implementation MAY cache `current_signer_set`; a cached answer MUST be what a fresh walk returns at that call.** A cache is not observable, and an implementation with none satisfies this section. The cache is per-peer (cross-peer sync invalidations apply at the receiving peer's cache, not the sender's).

**The cache holds the unresolved set, and resolution is not cached (MUST).** A cache entry is the `(signers, threshold)` that the quorum entity and its live `quorum-update` head give, before §5's resolver runs; `current_signer_set` applies the resolver at every call. A resolver's output depends on state these triggers cannot see, an `identity-resolved` member's controller, so a cached resolution would keep counting a controller its own quorum has revoked or rotated away.

**Invalidation triggers (MUST, for an implementation that caches).** An implementation MUST invalidate or re-check the entry for `quorum_id`:

1. on any binding under `system/quorum/{quorum_id_hex}/event/`;
2. on any signature over one of those events becoming findable;
3. on any revocation that targets one of those events.

Invalidating when nothing changed is permitted. Activity on another quorum need not invalidate the entry for `quorum_id` (MAY).

**Mechanism is implementation-defined.** The contract is on answers, not on implementation. Examples, each conformant:

- **(A) Hook pattern.** A hook fires on each trigger above and invalidates the entry, independent of the path that caused it (a local handler op, a sync, a `system/signature:keep`, a plain `tree:put`).
- **(B) Routing pattern.** Every path that causes a trigger routes through a handler op that invalidates the entry.
- **(C) Verified prefix.** The cache holds the verified prefix of the chain, and the unverified updates are re-checked at every call.

Cross-impl wire conformance does not depend on the choice.

**Cross-impl test vectors:**

| Vector | Setup | Action | Expected behavior |
|---|---|---|---|
| TV-QF12 | `current_signer_set(quorum_id)` answered | Successful `system/quorum:update` for `quorum_id`, with K signatures of the set in effect carried | The next call returns the update's set |
| TV-QF13 | `current_signer_set(quorum_id)` answered | Cross-peer sync delivers a valid `quorum-update` for `quorum_id`; it passes K-of-N | The next call returns its set |
| TV-QF14 | `current_signer_set(quorum_id)` answered | Cross-peer sync delivers a `quorum-update` for `quorum_id` that FAILS K-of-N (wrong signer set) | The set is unchanged |
| TV-QF14a | TV-QF14's state, with an update short of its K-th entitled signature | That signature is kept afterwards (`system/signature:keep`), with no other write | The next call returns the update's set |
| TV-QF15 | `current_signer_set` answered for both `quorum_id_A` and `quorum_id_B` | Successful `system/quorum:update` for `quorum_id_A` only | `quorum_id_A`'s answer changes; `quorum_id_B`'s is unchanged |

These vectors live in `VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md` Category Q.

#### 4.2.2 Signatures of a synced statement (normative)

**A synced quorum statement's entitled signers' signatures are kept by the side that receives it `[MUST]`.** This extension's sync surface is `system/quorum/`; it is **not** widened to other peers' signature paths. Instead, for each synced statement it relies on, the receiving side obtains its entitled signers' signatures and their identities (carried with the sync, or a `get` at the signer's invariant pointer on the peer it synced from) and keeps them through `system/signature:keep` (`ENTITY-CORE-PROTOCOL.md` §6.2, §6.5 *who keeps a signature*).

**No reader sees a synced statement before its entitled signers' signatures are kept `[MUST]`.** A target that only the `keep` request carries is not held, so the receiving side holds the synced statement under a retention, keeps its signatures, and then binds it, which ends the retention: retain, keep, bind, release. **The mechanism is the implementation's:** a keeper that runs in the write path before the sync's binding commits, or a sync that delivers the statement out of readers' reach and lets this extension bind it after keeping. A merge that applies every binding and then selects and keeps, within one invocation, satisfies this only if nothing reads this peer's tree between the first of those bindings and the keep: no suspension point, and **no hook the bindings trigger that reads a bound statement** (for example `EXTENSION-IDENTITY.md` §6.3's `process_attestation`, a subscription's delivery, or an emit a reader can see). A hook that runs on a binding is a reader.

**What is kept.** The signatures of the set in effect for the statement (§3.2, §3.3, §4.4), **resolved by the quorum's mode**: under `identity-resolved`, the members' controllers, resolved as §4.2's historical-state rule says, not the member references. For a publish, §3.3's entitled signers, whose keys are written in the publish and its predecessor. A keeper that keeps for the unresolved set keeps nothing a reader counts.

**What a keeper keeps does not depend on the order one write binds in `[MUST]`.** A keeper selects the entitled set from the bound state together with **the entities the same write binds**; the order in which one write binds its bindings MUST NOT change what is kept (a `tree:merge` can carry a quorum with its update, or an update with its predecessor, in no fixed order). **Binds, not carries:** an entity the write carries and does not bind is not selected from. This is selection only: `keep` still verifies every signature, and every reader still judges over bound state.

### 4.3 `is_quorum_id` — quorum identification (normative)

Identity (and other consumers) call `is_quorum_id(hash, ctx)` to test whether a given hash refers to a `system/quorum` entity. Identity uses this in chain-walk terminate predicates and topology dispatch (per `EXTENSION-IDENTITY.md` §3.6).

```
is_quorum_id(hash, ctx) → bool
  ; Returns true iff `hash` refers to a system/quorum entity locally known to ctx.

  ; Path-based lookup at the canonical quorum path.
  q = ctx.entity_tree.get("system/quorum/" + hex(hash))
  if q is null: return false
  if q.type != "system/quorum": return false
  return true
```

**Algorithm pinned (normative):**

- The lookup is **path-based at `system/quorum/{hex(hash)}`** (the canonical storage path per §7), NOT a content-store-only lookup. This pins the relationship between the entity's content_hash and its storage location for identification purposes: a quorum is "known" only if it is bound at its canonical path on the local tree.
- `hex(hash)` is the lowercase hex encoding of the full `system/hash` byte sequence (algorithm-byte prefix + digest), per §7's hash-segment encoding.
- The lookup returns `false` if the entity is absent, if it is bound at the path but is of a different type, or if the hash is malformed.

**Cross-peer scope.** The lookup queries the local peer's tree. Cross-peer quorum references (e.g., a group quorum whose constituents in `identity-resolved` mode reference identities living on remote peers) are resolved through the resolver hook (§5.2), NOT through `is_quorum_id` directly. `is_quorum_id` is the local-tree primitive; consumer extensions handle cross-peer resolution by their own conventions.

**Race semantics during bootstrap / sync catch-up.** If a cert validation runs before the relevant quorum entity has been written to the local tree (bootstrap ordering; sync catch-up where the cert arrives before its quorum), `is_quorum_id` returns `false` and dispatch falls through accordingly. For identity-context dispatch (per `EXTENSION-IDENTITY.md` §3.6), this means a candidate top-level controller cert is treated as a sub-controller cert candidate (single-sig from `attesting`), which subsequently fails because `attesting` is the not-yet-known quorum_id and no live cert authorizes it. The validator returns the appropriate failure (e.g., `chain_to_quorum_not_found`). Implementations MAY retry validation after observing a `system/quorum` write to the relevant path, but MUST NOT cache "not a quorum" status across writes — `is_quorum_id` is stateless and re-evaluates at each call.

**Cross-impl test vectors:**

| Vector | Setup | Input | Expected output |
|---|---|---|---|
| TV-Q6 | Quorum entity Q stored at `system/quorum/{hex(Q.hash)}` | hash = Q.hash | true |
| TV-Q7 | No entity at `system/quorum/{hex(H)}` | hash = H | false |
| TV-Q8 | Entity at `system/quorum/{hex(H)}` of type `system/identity/peer-config` (path-name collision; pathologically malformed tree) | hash = H | false (type mismatch) |
| TV-Q9 | Cert validation runs for top-level controller cert before Q is written to tree | hash = Q.hash | false at first call; true after Q is written and validation re-runs |

These vectors live in `VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md` Category Q.

### 4.4 The verifier registered with ATTESTATION (normative)

**A quorum's statement is verified as the quorum's, at every reader `[MUST]`.** `EXTENSION-ATTESTATION.md` §4.1's `verify_attestation_signature` verifies a statement as its `attesting` party's by that party's kind, through a verifier registered for it (`EXTENSION-ATTESTATION.md` §4.0, `system/attestation:register_attesting_verifier(name, claims, verify)`). **This extension registers one at install**, before any extension that depends on it is installed, so no reader of a dependent extension meets a quorum that no verifier yet claims. A reader that passes no `admissible` of its own therefore judges a quorum's statement, its revocations included, K-of-N.

```
quorum_claims(attesting_hash, ctx) → bool
  return is_quorum_id(attesting_hash, ctx)                    ; §4.3

quorum_verify(att, ctx, as_of?) → bool
  ; Deterministic and side-effect-free; runs under ctx's resolution bound (§5.2).
  q      = att.attesting
  quorum = ctx.entity_tree.get("system/quorum/" + hex(q))
  kind   = att.properties.get("kind")
  about  = att.attested if kind == "revocation" else att.supersedes
  e      = ctx.content_store.get(about) if about is not null else null

  ; 1. A statement about the quorum's own revocation of its own event: final.
  if e is not null and is_own_revocation(e, q, ctx): return false
  ; 2. A publish: §3.3's rule, never the set rule below.
  if kind == "quorum-publish": return publish_verifies(att, q, quorum, ctx, as_of)
  ; 3. A successor or revocation of one of the quorum's own events E:
  ;    the set E puts in effect, read from E's fields — never current_signer_set.
  ;    Only a quorum-update succeeds an event; a statement of any other kind
  ;    whose supersedes names an own event is judged by case 5 (1.4).
  if e is not null and is_own_event(e, q)
     and (kind == "revocation" or kind == "quorum-update"):
    (s, k) = set_in_effect(e, quorum)                         ; §4.2
    if e.properties.kind == "quorum-update":
      s = resolve_set(s, quorum, ctx, as_of)                  ; a publish's keys: as written
      if s is error: return false
    return verify_k_of_n_signatures(att.content_hash, s, k, ctx)
  ; 4. A first quorum-update: the quorum entity's own set.
  if kind == "quorum-update" and att.supersedes is null:
    return is_update_link(att, null, q, quorum, ctx, as_of)   ; §4.2
  ; 5. Any other statement by the quorum: its current set.
  C = current_signer_set(q, ctx, as_of)
  if C is error: return false                                 ; fork; resolver unavailable
  return verify_k_of_n_signatures(att.content_hash, C.signers, C.threshold, ctx)

is_own_event(e, q) = e.attesting == q and e.attested == q
                     and e.properties.get("kind") in {"quorum-update", "quorum-publish"}
is_own_revocation(e, q, ctx) = e.attesting == q and e.properties.get("kind") == "revocation"
                               and is_own_event(ctx.content_store.get(e.attested), q)

publish_verifies(p, q, quorum, ctx, as_of) → bool
  ; §3.3: (1) anchored at the reader's current set C, signed by C; or
  ;       (2) continues a verifying, unrevoked publish, signed by its snapshot as written.
  C = current_signer_set(q, ctx, as_of)                       ; once per top-level call
  if C is not error
     and set(p.properties.signers) == set(C.signers)
     and p.properties.threshold == C.threshold
     and verify_k_of_n_signatures(p.content_hash, C.signers, C.threshold, ctx):
    return true
  if p.supersedes is null: return false                       ; a first publish: (1) only
  prev = ctx.content_store.get(p.supersedes)
  if prev is null or not is_own_event(prev, q)
     or prev.properties.kind != "quorum-publish": return false
  if revoked_by_quorum(prev, q, ctx, as_of): return false
  if not publish_verifies(prev, q, quorum, ctx, as_of): return false
  return verify_k_of_n_signatures(p.content_hash,
                                  prev.properties.signers, prev.properties.threshold, ctx)
```

`revoked_by_quorum(e, q, ctx, as_of)` holds when a revocation of `e` whose `attesting` is `q` verifies by case 3 and is in force at `as_of` by its own `not_before` and `expires_at` (`EXTENSION-ATTESTATION.md` §5.6 finds the candidates).

- **The set that judges a statement about one of the quorum's own events is the set that event puts in effect** (case 3): a `quorum-update`'s `new_signers` and `new_threshold`, members resolved as §4.2's historical-state rule says; a `quorum-publish`'s `signers` and `threshold`, as written (§3.3). A first `quorum-update` is judged over the quorum entity's own set (case 4). The judging set is never `current_signer_set` at the reader's `as_of`, whose answer depends on whether the statement being judged counts. **A verifier that judges such a successor over `current_signer_set` does not conform:** it recurses into the walk in progress (§4.2), and it answers `attestation:verify` of a quorum's own event differently from the walk. **Only a `quorum-update` naming E in `supersedes`, or a revocation naming E in `attested`, is judged by E's set `[MUST]` (1.4).** Any other statement is the quorum's current statement and is judged by its current set (case 5), whatever its `supersedes` names. Otherwise a retired set that an old update put in effect signs any statement as the quorum by naming that update in `supersedes`. Keeper selection (§4.2.2) is not case 3: it still admits a `quorum-publish`, which is routed to case 2 before case 3 is reached.
- **A quorum's revocation of its own event is final** (case 1). A revocation R by the quorum of one of its own events, verified over that event's set, counts by its own fields alone, its `not_before` and `expires_at`. No statement about R counts, neither a revocation of R nor a successor of R, and no K-of-N check runs for one: the quorum moves only by a statement of the set that holds it, and the set that holds it after R reaches any set it wants by a successor.
- **Entitlement is tested before the math.** A successor or a revocation whose `attesting` is not the party entitled to make it (`EXTENSION-ATTESTATION.md` §4.3) is not a candidate, and no verifier runs for it. A field comparison can exclude a statement and never admits one. A successor is verified once, as the entitled party's statement.
- **A publish's `supersedes` names a publish of the same quorum** (§3.3). One whose `supersedes` names anything else continues no publish chain.
- **`quorum_claims` is disjoint from a peer** by construction: a hash names one entity, and `is_quorum_id` requires a `system/quorum` one. A party `resolve_peer` resolves is verified single-sig, and no verifier's `claims` is consulted for it (`EXTENSION-ATTESTATION.md` §4.0).
- **`EXTENSION-ATTESTATION` gains no dependency on this extension.** This extension registers into ATTESTATION as IDENTITY registers into this one (§5.2), and the three-parallel-mechanisms invariant (§10) holds: the dispatch reaches this extension's validator and merges it with no other.

---

## 5. Pluggable signer resolution

### 5.1 Built-in `concrete` mode

When `signer_resolution = "concrete"` (or absent — `concrete` is the default), each entry in `signers` is a specific peer-identity hash. Signature verification matches against that exact identity. Rotation of a constituent's keypair invalidates that constituent's slot until an explicit `quorum-update` swaps in the new hash.

This mode requires no other extension. EXTENSION-QUORUM provides it built in. Identity quorums (where the signers are typically cold-stored backup keys) and most general use cases fit this profile.

### 5.2 Resolver registration hook

Other extensions MAY register additional resolution modes via:

```
system/quorum:register_resolver(mode_name, resolver_handler) → ()
  ; mode_name: string, becomes a valid value for system/quorum.signer_resolution
  ; resolver_handler: (signer_ref, ctx, as_of?: uint) → resolved_peer_hash
  ;   When as_of is specified, the resolver MUST return the signer that was
  ;   live at as_of (e.g., for identity-resolved mode, the controller at that
  ;   timestamp). When as_of is unset, returns current.
```

The resolver handler MUST be deterministic and side-effect-free. **`current_signer_set` invokes the handler once per signer in the quorum's `signers` array, and returns the resolved set** (§4.2); `verify_k_of_n_signatures` takes that set and resolves nothing (§4.1). The output is a peer hash that participates in the K-of-N count exactly as a `concrete` signer would.

**Multi-registration semantics (normative).** Calling `system/quorum:register_resolver(mode_name, ...)` for a `mode_name` that has already been registered MUST return `error: resolver_already_registered`. Implementations MUST NOT silently replace, override, or stack handlers. Re-registration of the SAME handler (idempotent) is implementation-defined; SHOULD be permitted as a no-op for hot-reload scenarios. Replacement of a previously-registered handler with a different handler requires explicit unregistration first; an `unregister_resolver(mode_name)` op is OUT OF SCOPE for v2 (no current consumer needs it).

**EXTENSION-IDENTITY registers `identity-resolved` mode** via this hook. Each entry in `signers` is a reference to a public identity; the resolver looks up the identity's controller (live at `as_of`, or current if `as_of` is unset) and returns that controller's peer hash. Used by group quorums whose constituents are themselves identity-bearing peers.

**Resolves the cyclic-dependency risk.** EXTENSION-QUORUM does not depend on EXTENSION-IDENTITY. EXTENSION-IDENTITY depends on EXTENSION-QUORUM (and EXTENSION-ATTESTATION). The `identity-resolved` mode is registered by identity at install time; if identity is not installed, that mode is unavailable.

**Recursion bound (normative).** Resolver handlers MAY recursively look up downstream identities (e.g., `identity-resolved` mode resolves an identity reference to its current controller, which itself may live in another identity). To prevent unbounded recursion and cycles in identity-resolved chains, the resolver registration interface enforces a maximum depth.

**Default bound:** `max_resolver_depth = 8`. The default applies when a resolver-mode does not declare its own bound.

**The bound spans every hop (MUST).** The resolution depth and the set of resolutions **in progress** are carried in `ctx` through every registered verifier (§4.4), resolver and liveness check reached within one top-level call of the reader's operation, not per `current_signer_set` invocation. A resolution that meets a resolution in progress is a cycle. *Visited* means **in progress**: a resolution reached again after it finished is not a cycle. A finished resolution MAY be reused within the same top-level call, unless a slot in it was voided by meeting a resolution in progress.

**A member whose resolution fails contributes no signer (MUST).** A member slot whose resolution meets a resolution in progress (a cycle), exceeds `max_resolver_depth`, or resolves to nothing counts no signature, and the rest of the set resolves; `current_signer_set` returns the set without that slot. `identity_resolver_cycle` and `identity_resolver_max_depth_exceeded` remain the slot's codes, MAY be reported as diagnostics, and are not `current_signer_set`'s answer. A member can always withhold its signature, so a void slot gives it nothing it lacks; an error at the set would give one member a veto over the whole quorum, including the `quorum-update` that would remove it.

**Cross-impl test vectors:**

| Vector | Setup | Expected |
|---|---|---|
| TV-Q-V-IDENTITY-2 | Group quorum Q_a uses `identity-resolved` mode; signers reference identities A, B, K = 2; A's controller reference recurses through 9 nested identity-resolved quorums | A's slot is void after 8 levels; nothing verifies as Q_a |
| TV-Q-V-IDENTITY-2-cycle | Identity A's controller resolves to identity B; B's controller resolves to A | Over a quorum whose only signer is `identity-resolved: A`, A's slot is void; nothing verifies as the quorum |
| TV-Q-V-IDENTITY-2-slot | `identity-resolved` quorum `[A, B]`, K = 1; A's resolution is cyclic | B's statement verifies as the quorum's |

### 5.3 Resolver lookup ordering

`lookup_resolver(mode_name)` returns the registered resolver for `mode_name`, or null if no resolver is registered. The default `concrete` mode is implicit and bypasses the lookup.

### 5.3.1 Fail-closed observable cases (normative)

Validation behavior for `signer_resolution` modes is one of four observable cases. Implementations MUST handle each case as specified for cross-impl behavior parity:

| Case | Setup | Required behavior |
|---|---|---|
| **C1: mode known + resolver registered** | quorum specifies a known mode (e.g., `"identity-resolved"` with EXTENSION-IDENTITY installed) | Resolve each `signers[i]` through the resolver; verify K-of-N against resolved peer hashes. Validation proceeds normally. |
| **C2: mode known + resolver registers later** | quorum specifies `"identity-resolved"`; verifier evaluates BEFORE EXTENSION-IDENTITY's `configure` has registered the resolver (e.g., during early-boot ordering) | MUST return error `quorum_resolver_unavailable`. Implementations MAY recheck on a subsequent validation attempt (after registration completes), but MUST NOT cache "resolver missing" status across registration events. |
| **C3: mode known + resolver never registered** | quorum specifies `"identity-resolved"` but EXTENSION-IDENTITY is not installed on this peer | MUST return error `quorum_resolver_unavailable`. The verifier MUST NOT silently fall back to `concrete` mode (which would mis-interpret identity references as peer references). |
| **C4: mode unknown** | quorum specifies a mode string that no extension has registered (typo, future mode, malicious) | MUST return error `quorum_resolver_unavailable`. Same fail-closed semantics as C3. |

**Error envelope.** The `quorum_resolver_unavailable` error MUST include:
- `quorum_id`: the quorum entity hash
- `mode_name`: the requested `signer_resolution` value
- `available_modes`: array of currently-registered mode names (for diagnostic clarity)

This lets callers distinguish "I need to install another extension" (C3) from "the quorum entity has bad data" (C4) at runtime. On the wire an operation that needs the set answers it `400 quorum_resolver_unavailable`, and `system/quorum:verify` answers it as a read (§6.4, §6.6).

**Cross-impl test vectors:**

| Vector | Setup | Action | Expected result |
|---|---|---|---|
| TV-Q1 | Quorum with `signer_resolution = "concrete"` | Validate K-of-N against this quorum | Validation proceeds (concrete is built-in) |
| TV-Q2 | Quorum with `signer_resolution = "identity-resolved"`; EXTENSION-IDENTITY installed and configured | Validate K-of-N | Resolution succeeds; validation proceeds |
| TV-Q3 | Quorum with `signer_resolution = "identity-resolved"`; EXTENSION-IDENTITY NOT installed | Validate K-of-N | Error `quorum_resolver_unavailable` with `mode_name="identity-resolved"` and `available_modes=["concrete"]` |
| TV-Q4 | Quorum with `signer_resolution = "future-mode-xyz"` | Validate K-of-N | Error `quorum_resolver_unavailable` |
| TV-Q5 | Quorum at boot before EXTENSION-IDENTITY's configure has run | Validate K-of-N referencing identity-resolved mode | Error C2 path; subsequent retry after configure succeeds |

---

## 6. Handler operations

**Path-as-resource (MUST).** The handler operations follow path-as-resource per `ENTITY-CORE-PROTOCOL.md` §3.2 (architectural-side MUST); the params carry the operation fields. **An operation's resource names a path the caller can compute before the call.** Where the binding path contains the content hash of an entity the handler authors, the resource names the subject the operation acts on, the handler derives the binding path, and **the derived path is the caller's access**: `ENTITY-CORE-PROTOCOL.md` §6.8 row 1, checked by `check_caller_path` against the serve bound, in this extension's frame (`system/quorum`, under the operation invoked; `ENTITY-CORE-PROTOCOL.md` §6.3).

- **`:create`.** The resource is `system/quorum/{hex(quorum_id)}`, the entity's binding location.
- **`:update` and `:publish`.** The resource's single effective target is the quorum's path, `system/quorum/{hex(params.quorum_id)}`; any other path is **`400 invalid_request`**. `ENTITY-CORE-PROTOCOL.md` §3.3's cardinality rules apply as written. The event binds at §7's `system/quorum/{hex(quorum_id)}/event/{hex(att)}`, checked under the operation invoked, in the frame `system/quorum`. A grant that names only the quorum's path admits the dispatch and not the event, so a caller that updates or publishes holds the event subtree as well.
- **`:verify`** needs no resource: it takes both operands in `params` and binds nothing.

Calling `system/quorum:create` (or `:update` / `:publish`) without a resource MUST return **`400 path_required`** (`GUIDE-EXTENSION-DEVELOPMENT.md` §171 is the authority for this code). **This extension declares `max_scope`** covering `system/quorum/*` and `system/quorum/*/event/*` for `create`, `update` and `publish`, because its caller-serving reach exceeds its own grant (`ENTITY-CORE-PROTOCOL.md` §6.8); without it row 1 admits nothing. Content-store-only writes use the V7 kernel's `tree:put` operation directly with a content-store-only flag, NOT the substrate's handler ops.

### 6.1 `system/quorum:create`

Instantiate a quorum entity.

**Params:** `{signers: [hash], threshold: uint, signer_resolution?: string, name?: string, metadata?: any}`
**Result:** `{quorum_id: hash}`

Writes the `system/quorum` entity at `system/quorum/{quorum_id_hex}`. The quorum entity is structural (not signed), so `:create` keeps no signature. Authorization for `:create` is per coherent-capability §8. **A `:create` reached by composition, from another extension's operation in service of that operation's caller, is checked in this extension's frame:** `system/quorum` `create` at `system/quorum/{hex(quorum_id)}`, never as the composing extension's operation (`ENTITY-CORE-PROTOCOL.md` §6.3, §6.8 row 1); the composing surface is a route to this extension's authority, not a second grant of it.

### 6.2 `system/quorum:update`

Produce a `quorum-update` attestation per §3.2.

**Params:** `{quorum_id: hash, new_signers: [hash], new_threshold: uint, supersedes?: hash}`
**Result:** `{update_hash: hash}`

Validates structural invariants (`new_threshold ≥ 1`; `new_threshold ≤ |new_signers|`); a violation is `400` with its default code (§6.6). A `quorum_id` that resolves to no `system/quorum` entity is **`404 quorum_not_found`**. Delegates to `EXTENSION-ATTESTATION:create` with the quorum-update properties shape:

```
EXTENSION_ATTESTATION.create({
  attesting:  quorum_id,
  attested:   quorum_id,
  properties: {
    kind:           "quorum-update",
    new_signers:    new_signers,
    new_threshold:  new_threshold
  },
  supersedes: supersedes
})
```

Returns the attestation hash. **The operation keeps, as its own effect, the signatures of the update's entitled signers carried with it** — K-of-N from the set the superseded update puts in effect (§3.2), resolved by the quorum's mode — through `system/signature:keep` (`ENTITY-CORE-PROTOCOL.md` §6.2), and nothing else from `included`, before the binding that makes the update reachable. It binds the update whether or not it is signed, and does not refuse it for lacking signatures: a signature gathered after the operation is kept by the party that receives it, and the update takes effect at the first `current_signer_set` call after its K-th entitled signature is findable (§4.2).

### 6.3 `system/quorum:publish`

Produce a `quorum-publish` attestation per §3.3.

**Params:** `{quorum_id: hash, signers: [hash], threshold: uint, published_handle?: hash, properties?: map, supersedes?: hash}`
**Result:** `{publish_hash: hash}`

**The initial publish** (no `supersedes`): `signers` and `threshold` MUST match `current_signer_set(quorum_id)`'s resolved answer — the same signers as a set, and the same threshold. Order and repetition carry nothing, because K-of-N counts each signer once (§4.1). A mismatch is `400` with its default code (§6.6). A forked chain is **`409 quorum_chain_forked`**, which comes first, because no set is determined to compare with; a resolver that is not available is **`400 quorum_resolver_unavailable`**; a `quorum_id` that resolves to no `system/quorum` entity is **`404 quorum_not_found`**. Delegates to `EXTENSION-ATTESTATION:create` with the quorum-publish properties shape (merging `published_handle` and consumer-supplied `properties` into the attestation's properties map):

```
EXTENSION_ATTESTATION.create({
  attesting:  quorum_id,
  attested:   quorum_id,
  properties: merge({
    kind:               "quorum-publish",
    signers:            signers,
    threshold:          threshold,
    published_handle:   published_handle  ; if provided
  }, consumer_properties),
  supersedes: supersedes
})
```

What a publish must be signed by to verify is §3.3's rule. The operation keeps, as its own effect, the signatures of the publish's entitled signers carried with it (§3.3) through `system/signature:keep`, and nothing else from `included`, before the binding that makes the publish reachable.

### 6.4 `system/quorum:verify`

Validate K-of-N signatures against a quorum (helper-wrapping op).

**Params:** `{entity_hash: hash, quorum_id: hash}`
**Result:** `{valid: bool, signed_by: [hash], reason?: string}` — `signed_by` is the set of constituents whose signatures were verified; `reason` is present when no set is determined

Wraps `current_signer_set` + `verify_k_of_n_signatures` for callers that don't want to call the helpers directly. **It answers a read, not a refusal:** where `current_signer_set` determines no set, it answers `200 {valid: false, signed_by: [], reason: <code>}`, with `reason` one of two values: **`"quorum_chain_forked"`** (§4.2) and **`"quorum_resolver_unavailable"`** (§5.3.1). A fork is the one state a caller must tell apart from *too few signatures*, because only a fork needs a lifecycle action. A `quorum_id` that resolves to no `system/quorum` entity is **`404 quorum_not_found`**.

### 6.5 Who calls quorum operations? (consumer-extension boundary)

Quorum operations are NOT identity-specific. Any consumer extension that needs to manage a quorum calls EXTENSION-QUORUM's operations directly. Specifically:

- **Identity** (per `EXTENSION-IDENTITY.md`): when an identity's quorum membership changes (e.g., the user adds a new backup key or rotates an existing one), the identity's controller (or a tool acting on the identity's behalf) calls `system/quorum:update` on the identity's `trusts_quorum`. Identity does NOT define its own quorum-update kind.
- **Group** (per `EXTENSION-GROUP`): when a group's quorum membership changes (e.g., admins add a new admin or remove a departing one), the group's controller calls `system/quorum:update` on the group's quorum. Same operation; same kind.
- **Cluster** (planned): when a cluster's voter set changes, calls `system/quorum:update` on the cluster's quorum.
- **Standalone use** (e.g., a multi-sig committee with no identity wrapper): the committee's authorized caller invokes `system/quorum:update` directly.

In all cases, the K-of-N authorization rule is the same (the set the superseded update puts in effect must sign K-of-N over the new quorum-update attestation, §3.2). The CALLER varies; the OPERATION and the KIND are uniform.

**For constituent key rotation specifically:**
- In `concrete` resolution mode (default): a constituent's slot is pinned to a specific peer hash. If that peer rotates their keypair (their peer hash changes), the slot is invalidated. To recover: do a `system/quorum:update` swapping the old peer hash for the new one.
- In `identity-resolved` resolution mode (typical for group quorums): a constituent's slot is pinned to an identity reference. The identity's underlying controller rotation is absorbed transparently by the resolver (per §5.2). No quorum-update needed for constituent key rotation.

Choice of mode is per-quorum (set on the `signer_resolution` field at quorum creation).

### 6.6 Error codes (normative)

`ENTITY-CORE-PROTOCOL.md` §3.3's default-code force binds this extension: a code is in an operation's set only when this table names it, and every other refusal a `system/quorum:*` operation answers carries its status's default code. A code named in pseudocode with no status (§4.2's `error: quorum_not_found`) puts that spelling on the wire only through this table.

| Status | Code | Raised by | Condition |
|---|---|---|---|
| 400 | `quorum_resolver_unavailable` | an operation that needs the quorum's set (`:publish`'s initial check, §6.3) | the quorum's `signer_resolution` mode has no registered resolver (§5.3.1); carries §5.3.1's envelope. `:verify` answers it as a read (§6.4) |
| 404 | `quorum_not_found` | `:update`, `:publish`, `:verify` | `quorum_id` resolves to no `system/quorum` entity |
| 409 | `quorum_chain_forked` | an operation that needs the quorum's set and finds the chain forked (`:publish`'s initial check, §6.3) | §4.2's fork; carries `quorum_id` and the fork point. `:verify` answers it as a read (§6.4) |

This extension's 400 slot is `invalid_request` (the default, including a resource that names another quorum, §6), `quorum_resolver_unavailable`, and `ENTITY-CORE-PROTOCOL.md` §3.3's 400 row (`path_required` among them). A 404 raised inside this handler carries `quorum_not_found`, never core's `handler_not_found`, which names a missing handler (`ENTITY-CORE-PROTOCOL.md` §3.3's 404 row).

---

## 7. Storage

```
system/quorum/
   {quorum_id_hex}                          ← quorum entity (structural; not signed)
   {quorum_id_hex}/event/{hash_hex}         ← quorum-update + quorum-publish
                                              attestations under this quorum
                                              (per EXTENSION-ATTESTATION; this is
                                               EXTENSION-QUORUM's storage convention)
```

**Hash-segment encoding.** All hash-typed segments encode as the lowercase hex string of the full `system/hash` byte sequence (algorithm-byte prefix + digest).

**Hash-segment disposition (`SPECIFICATION-FORMAT.md` §8.4.6, `[normative]`).** Both segments above are **`[hold-and-fetch]` — format-free.** `{quorum_id_hex}` is the quorum entity's own `content_hash` and `{hash_hex}` is the attestation's; a consumer reaches this subtree holding the hash already (from `peer-config.trusts_quorum`, from the attestation that arrived, or from the entity it just fetched). **Use them verbatim at whatever width their own format byte implies** — do not re-derive either under the local format, and do not state or assume a width. Neither is a value two parties compute independently, so neither is pinned: a quorum running a non-floor home format addresses its own events in its own space, coherently.

Consumer extensions reference `system/quorum/{quorum_id_hex}` directly when they need to point at a quorum (e.g., identity's `peer-config.trusts_quorum` field).

The `system/quorum/{quorum_id_hex}/event/...` subtree holds the quorum's self-event attestations. EXTENSION-QUORUM's storage convention (per the principle in `EXTENSION-ATTESTATION.md` §7 that consumers choose paths). This subtree is the canonical location for `current_signer_set` to walk.

---

## 8. Coherent capability

`system/quorum:create` / `:update` / `:publish` are the proper authorized path for instantiating and updating quorum entities. Direct `tree:put` to `system/quorum/...` paths is permitted but bypasses the quorum handler's structural checks (§6.2, §6.3). It confers nothing a reader counts: where a statement came from confers nothing, so the walk counts an update only if it verifies (§4.2), and a correctly signed update counts however it was bound. Application-level capability grants SHOULD cover the `system/quorum:*` operations rather than raw `tree:put`. Follows the Coherent Capability principle.

---

## 9. Conformance

### 9.1 MUST

- Implementations MUST provide the `system/quorum` type per §3.1.
- Implementations MUST provide `verify_k_of_n_signatures` and `current_signer_set` per §4.
- Implementations MUST treat `quorum-update` and `quorum-publish` as `system/attestation` entities with the conventions in §3.2 and §3.3 (NOT as separate entity types).
- Implementations MUST provide the `concrete` signer-resolution mode per §5.1.
- Implementations MUST provide the resolver-registration hook per §5.2.
- Implementations MUST fail-closed (reject with `quorum_resolver_unavailable`) when a quorum specifies a `signer_resolution` mode for which no resolver is registered, per §5.3.1, and pass cross-impl test vectors TV-Q1 through TV-Q5.
- Implementations MUST store quorum entities and self-event attestations at the paths defined in §7.
- Implementations MUST NOT route quorum entities through V7's `verify_capability_chain` machinery — quorum entities are non-cap entities.
- Implementations MUST maintain an index for `quorum-update` / `quorum-publish` attestation lookup (per `current_signer_set`'s walk via `find_attestations_targeting`). Per `EXTENSION-ATTESTATION.md` §9.1, the `attested` and `properties.kind` indexes provide this.
- `current_signer_set` MUST count only a verified `quorum-update`, forward from the quorum entity, each judged over the set its predecessor puts in effect, following a successor that heads a branch, and MUST return `quorum_chain_forked` for a forked chain (§4.2).
- An implementation MAY cache `current_signer_set`; a cached answer MUST be what a fresh walk returns at that call, a cache entry MUST hold the unresolved set, and an implementation that caches MUST invalidate or re-check on §4.2.1's triggers. MUST pass cross-impl test vectors TV-QF12 through TV-QF15 and TV-QF14a, which are stated on answers and so hold for an implementation with no cache.
- Implementations MUST provide `is_quorum_id(hash, ctx)` per §4.3 with path-based lookup at `system/quorum/{hex(hash)}`. MUST pass cross-impl test vectors TV-Q6 through TV-Q9.
- Implementations MUST fully implement historical-state resolution per §4.2: `current_signer_set(quorum_id, ctx, as_of)` MUST return the signer set + threshold live at the `as_of` timestamp; the resolver hook MUST honor `as_of` correspondingly. MUST pass cross-impl test vectors TV-Q-V16a through TV-Q-V16c.
- Implementations MUST enforce `max_resolver_depth = 8` and cycle detection on resolver handlers per §5.2, with the bound carried across every verifier, resolver and liveness check reached within one top-level call. A member slot that exceeds the depth, meets a resolution in progress, or resolves to nothing contributes no signer; `identity_resolver_max_depth_exceeded` and `identity_resolver_cycle` are the slot's codes and are not `current_signer_set`'s answer. MUST pass TV-Q-V-IDENTITY-2, TV-Q-V-IDENTITY-2-cycle and TV-Q-V-IDENTITY-2-slot.
- Implementations MUST register §4.4's verifier with `EXTENSION-ATTESTATION` (§4.0's `register_attesting_verifier`) at install, before any extension that depends on this one is installed, so that a quorum's statement verifies K-of-N at every reader.
- A `quorum-publish` MUST verify only under §3.3's two clauses, and its `signers` MUST NOT be resolved again; a reader that relies on the publish chain uses its head (§3.3).
- All `system/quorum:*` handler ops follow path-as-resource (ENTITY-CORE-PROTOCOL.md §3.2 MUST); `:create` / `:update` / `:publish` without a resource target MUST return **`400 path_required`** (authority: `GUIDE-EXTENSION-DEVELOPMENT.md` §171). `:update` and `:publish` name the quorum's path, and the event path they derive is checked as the caller's access, in the frame `system/quorum` (§6); the handler declares `max_scope` per §6.
- Every refusal a `system/quorum:*` operation answers MUST carry §6.6's code where §6.6 names one, and its status's default code otherwise (`ENTITY-CORE-PROTOCOL.md` §3.3). `:verify` MUST answer a fork or an unavailable resolver as a read, `200 {valid: false, signed_by: [], reason}` (§6.4).
- **Handler-op type registration:** the four `system/quorum:*` ops register `input_type` / `output_type` per ENTITY-CORE-PROTOCOL.md §3.7 convention (`{handler-path}/{op-name}-request` / `-result`). Type definitions MUST be installed at `system/type/{type_name}` during handler installation.
- **Who keeps a signature:** the operations that create a quorum statement (`system/quorum:update`, `:publish`) keep the signatures of the statement's entitled signers (§3.2, §3.3) through `system/signature:keep` (`ENTITY-CORE-PROTOCOL.md` §6.2) as part of their effect, and nothing else from `included`. The receiving side of a sync keeps a synced statement's entitled signatures before any reader can see the statement (§4.2.2). Any other reader carries the signature or fetches it (`EXTENSION-ATTESTATION.md` §4.0). `verify_k_of_n_signatures` MUST find signatures via the standard `find_signature_by_signer` lookup; no quorum-specific ingestion surface is required. This extension declares no scope that writes under any `system/signature/` path.

### 9.2 SHOULD

- Implementations SHOULD expose all four handler operations per §6.

### 9.3 MAY

- Implementations MAY accept additional `metadata` fields on quorum entities per §3.1.
- Implementations MAY accept additional `properties` keys on `quorum-update` / `quorum-publish` attestations beyond the conventions in §3.2 / §3.3 (consumer-extension hooks).

---

## 10. Cross-extension invariants

- **Three-parallel-mechanisms invariant (normative).** Three structurally distinct entity-validation classes — V7 capability tokens (validated by `verify_capability_chain`), `system/attestation` entities (validated per `EXTENSION-ATTESTATION.md` §4 + consumer rules), `system/quorum` entities (validated per this spec's §4). Cap-chain verification MAY read attestation state via the `IdentityBindingChecker` hook (read-only; for grantee-binding lookup); cap-chain verification MUST NOT validate attestations as caps. Attestation validation MUST NOT call `verify_capability_chain`. Quorum validation MUST NOT call `verify_capability_chain`. No shared validator across the three classes. See `SYSTEM-IDENTITY-COMPOSITION.md` §5.
- **Quorum self-events are attestations.** `quorum-update` and `quorum-publish` are NOT independent entity types; they are `system/attestation` entities with kind-discriminated semantics per §3.2 and §3.3.
- **No cyclic dependency on identity.** EXTENSION-QUORUM has no compile-time dependency on EXTENSION-IDENTITY. Identity-resolved mode is registered at runtime via §5.2.

---

## 11. Document history

| Version | Date | Notes |
|---|---|---|
| 1.6 | — | Status returns to Draft, and a notice before §1 names the known defects. No algorithm, type, path, operation or error code changes |
| 1.5 | — | Header: the resolver registration is `register_resolver` (§5.2); the header also named a `register` that no section defines. §6.5's group example cites `EXTENSION-GROUP`, which has landed. Restatements corrected to their authority |
| 1.4 | — | §4.4 case 3 judges a statement by an own event's set only when it is that event's successor (a `quorum-update`) or its revocation; any other statement whose `supersedes` names an own event is judged by the current set (case 5). A retired set could otherwise sign any statement as the quorum by naming the update that put it in effect. §4.2 — the update walk's kind filter is a MUST at every link, so case 5 cannot re-enter the walk. A revocation is judged by `attested`, never by `supersedes`. With `ENTITY-CORE-PROTOCOL` 0.8.3.32. |
| 1.3 | — | Every reader applies the core's read recipe (`ENTITY-CORE-PROTOCOL.md` §3.5, 0.8.3.31). §4.1 — signatures are found by `find_signature_by_signer` and verified over the asked hash, dispatched from the signer's `key_type`; `verify_k_of_n_signatures` takes a resolved set. §4.4 (new) — this extension registers a verifier with `EXTENSION-ATTESTATION` §4.0, so a quorum's statement verifies K-of-N at every reader; a statement about the quorum's own event is judged over the set that event puts in effect, and a quorum's revocation of its own event is final. §3.2, §6.2, §6.5 — an update is signed by the set its predecessor puts in effect. §3.3 — a publish's `signers` are keys and are never resolved again; a publish verifies when anchored at the reader's current set and signed by it, or when it continues a verifying, unrevoked chain; the head is defined, two heads are a fork, and a revoked publish is not a head. §4.2 — the walk starts at the quorum entity, counts only verified updates, follows a successor that heads a branch, and returns `quorum_chain_forked` for a fork; the trust-on-arrival and cold-start paragraphs are removed. §4.2.1 — a cache is optional, holds the unresolved set, and must answer as a fresh walk; its triggers and TV-QF12–TV-QF15 are restated on answers, and TV-QF14a is added. §4.2.2 (new) — the receiving side of a sync keeps a synced statement's entitled signatures, resolved by the quorum's mode, before any reader sees it, selecting from what the same write binds. §5.2 — the resolution bound spans every hop of one top-level call, and a failing member voids its own slot rather than the set; TV-Q-V-IDENTITY-2 and its cycle vector are restated, and a slot vector is added. §6 — `:update` and `:publish` name the quorum's path and the derived event path is the caller's access; `max_scope` is declared; `:update` and `:publish` keep their entitled signers' carried signatures; `:verify`'s result gains `reason`. §6.6 (new) — the error-code table: `400 quorum_resolver_unavailable`, `404 quorum_not_found`, `409 quorum_chain_forked`. §8, §9.1 follow. The core floor is `0.8.3.31`; the ATTESTATION floor is v1.6. |
| 1.2 | — | Substrate cleanup pass per `proposals/implemented/PROPOSAL-SYSTEM-PEER-RENAME-AND-SUBSTRATE-CLEANUP.md` (Revision 3). **PR-4** §3.3: `published_handle` prose abstracted — drops the "identity-layer" residue (was: "consumer-extension hook (e.g., identity sets to controller's key in 3-key default or identifier's key in 4-key advanced)"); now reads as a generic consumer-extension hook for publishing a primary peer-hash, with substrate neutrality on field semantics (each consumer extension defines what `published_handle` means within its own framework). Future consumers (group, cluster, VC) use the field with their own semantics without inheriting identity's connotations. **PR-5** §3.4 added: "Closed-namespace ownership" normative paragraph — the `system/quorum/...` subtree is owned by EXTENSION-QUORUM; quorum entities + self-events bind there; consuming extensions (history tracking transitions, role referencing authority) MUST use their own top-level namespace, NOT nest inside `system/quorum/{q}/`. Mirrors EXTENSION-ATTESTATION §7. Closes R-7' (the surfaced namespace collision). **PR-6** §5.2 added: "Multi-registration semantics" — `register_resolver(mode_name, ...)` for an already-registered `mode_name` MUST return `error: resolver_already_registered`; no silent override or stack; idempotent same-handler re-registration is impl-defined; replacement requires explicit unregistration first; `unregister_resolver` is OUT OF SCOPE for v2. Pins fail-closed semantics consistent with §5.3.1 cases C2/C3/C4. Companion: V7 v7.40 (PR-1 V7 type rename + PR-8 cap-resource); EXTENSION-ATTESTATION v1.2 (substrate cleanup PR-2/PR-3/PR-7). No wire-format change. |
| 1.1 (Amendment 1) | — | Per `proposals/implemented/PROPOSAL-IDENTITY-V3.2-MIGRATION-FIXES.md` Amendment 1 (second-round cross-impl feedback). §9.1 conformance gains two pointer lines: handler-op type registration per V7 §3.7 convention (SPEC-24); signature ingestion delegated to V7 §6.5 dispatcher-level (SPEC-25) — `verify_k_of_n_signatures` finds ingested signatures via standard `find_signature_by_signer`. Substantive normative text lives in V7 v7.37. No version bump. |
| 1.1 | — | Cross-impl-feedback batch (`proposals/implemented/PROPOSAL-IDENTITY-V3.2-MIGRATION-FIXES.md`). Items: SI-6 (§4.2.1 mechanism options — sync-hook OR routing; both produce equivalent post-state); SI-7/SI-22 (§6 path-as-resource MUST); SI-12 (§3.3 `quorum-publish` "previous" pinning — prior snapshot, not resolved); SI-15 (§4.2 trust model: validate-once-on-arrival; cold-start posture); SI-16 (§4.2 + §5.2 `as_of` parameter; full historical-state resolution MUST); SI-17 (`ctx.resolve_identity` → `resolve_peer_pubkey` rename in §4.1); SI-21 (§10 three-parallel-mechanisms wording tightened); IDENTITY-2 (§5.2 `max_resolver_depth = 8` + cycle detection). Conformance: TV-Q-V16a–c, TV-Q-V-IDENTITY-2, TV-Q-V-IDENTITY-2-cycle added. No wire-format change. |
| 1.0 (Amendment 1) | — | **Amendment absorbing Go team round-2 landed-review feedback** (`entity-core-go/docs/reviews/FEEDBACK-IDENTITY-FOUNDATIONS-LANDED-REVIEW.md` §2.1, §2.3). Two HIGH/MEDIUM items: **§4.2.1 cache invalidation contract** added — invalidation MUST happen on successful local op completion AND on validated attestation arrival; MUST NOT happen on failed validation or raw `tree:put` bypass; cross-impl test vectors TV-QF12–TV-QF15. **§4.3 `is_quorum_id` defined** — path-based lookup at `system/quorum/{hex(hash)}` with cross-peer scope, race semantics during bootstrap/sync catch-up; cross-impl test vectors TV-Q6–TV-Q9. Both items fill spec gaps that EXTENSION-IDENTITY §3.6 and §4.2 referenced without defining. No version bump (v1.0 absorbs); spec just landed and no impl has shipped against it. |
| 1.0 | — | Initial spec, promoted from `PROPOSAL-EXTRACT-QUORUM-PRIMITIVE.md`. Standalone primitive for K-of-N node + validator + lifecycle attestation conventions; consumed by EXTENSION-IDENTITY and future K-of-N consumers. |

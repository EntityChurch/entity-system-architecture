# Attestation Extension — Normative Specification

**Version**: 1.10

**Status**: Draft
**Depends**: ENTITY-CORE-PROTOCOL.md (0.8.3.31+) — the read recipe (§3.5) and the signature handler's `system/signature:keep` (§6.2), through which `:create`, `:supersede` and `:revoke` keep the signatures they carry (§6.1)
**Related**: EXTENSION-QUORUM.md (consumes; quorum self-events are attestations); EXTENSION-IDENTITY.md (consumes; identity certs are attestations); future consumers — group, VC, reputation, provenance, cluster, transaction, governance, audit

**The dependency contract** (per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3 — *"an implementer scanning
the spec should be able to answer 'what does installing this extension touch' from the header
alone"*). Every entry below is derived from this document's own sections, cited beside it.

**Used by (informative):**
- `EXTENSION-QUORUM` — quorum self-events are attestations (§7).
- `EXTENSION-IDENTITY` — identity certs are attestations; it defines four kinds of its own (§4).
- Named future consumers: group, VC, reputation, provenance, cluster, transaction, governance, audit.

**Owned namespaces: NONE, and that is a design decision rather than an omission (§7).** ***"The
attestation primitive does NOT mandate a storage path. Consumer extensions choose where attestations
of their domain live."*** Identity stores under `system/identity/…` per audience tier, quorum under
`system/quorum/{q}/event/{h}`, a future VC issuer under `system/vc/issued/{h}`. **The primitive
provides the entity TYPE; the consumer provides the storage CONVENTION.** Forcing one canonical path
would either constrain consumers or duplicate every write.

- What this extension *does* own is the **entity type `system/attestation`** and the **handler at
  pattern `system/attestation`** — not a subtree of bindings.
- **Graph operations work regardless of storage path** because they index by entity *field*
  (`attesting`, `attested`, `properties.kind`), not by location (§5, §10).

**Owned `properties.kind` values:**
- **`"revocation"` — and only this one.** It is **the universal substrate kind** and is the single
  deliberate exception to the namespacing rule below: it stays unnamespaced because it is generic
  across all consumers (§3.2). **All other kinds belong to consumer extensions.**

**Owned handler ops** — handler at pattern `system/attestation` (§6):
- `system/attestation:create` · `:supersede` · `:revoke` (§6) — **the proper authorized path for
  instantiating attestation entities.** Direct `tree:put` to an attestation path is permitted (the
  kernel exposes `tree:put` by design) but **bypasses this handler's validation**; application
  grants SHOULD cover `system/attestation:*` rather than raw `tree:put` (§8).
- `system/attestation:verify` (§6.4). **No `get` or `list` operation is defined**: an attestation is read with `tree:get`, and §9.3 lets an implementation add convenience operations beyond §6.

**Extension points exposed** — this extension is mostly extension points; that is what a primitive is:
- **The `properties.kind` convention and the kind-ownership table (§3.2).** A consumer registering a
  kind **MUST namespace it with the extension domain** — `"identity-cert"` not `"cert"`,
  `"quorum-update"` not `"update"` — and **unnamespaced kinds MUST be rejected at registration**,
  the one exception being `"revocation"`. Within-extension internal kinds not in the table MAY be
  unnamespaced. **There is no central kind registry**; consumers coordinate by convention and
  path-scoping is the actual correctness mechanism.
- **Closed-namespace ownership (§7, normative), which governs the WHOLE family and is stated here.**
  When a consumer chooses paths under its own subtree, that subtree is **owned** by it, and other
  extensions **MUST NOT** bind inside it. An extension tracking state derived from a quorum or
  identity **MUST use its own top-level namespace**, never nest inside the source consumer's.
- **The parameterized graph operations (§5)** and the **consumer-supplied authority predicate for
  revocation (§4.4)** — the primitive does the lookup (`find_revocations_for`); the consumer applies
  its own authority rule.
- **The attesting-verifier hook (§4.0)** — `system/attestation:register_attesting_verifier`, through
  which an extension that defines a party other than a `system/peer` makes that party's statements
  verify as its own (`EXTENSION-QUORUM` registers one for a quorum).
- **The `IdentityBindingChecker` hook (§10)** — read-only, for grantee-binding lookup by a Layer 2
  post-gate that runs after capability-chain verification and never changes its verdict
  (`ENTITY-CORE-PROTOCOL.md` §5.10).

**Extension points consumed:** none. This is a substrate primitive over the core protocol.

**Core handler consumed:** `system/signature:keep` (`ENTITY-CORE-PROTOCOL.md` §6.2), the only way this
extension stores a signature at an invariant pointer. It declares no scope under any `system/signature/` path.

**Signatures relied on after the request** (`GUIDE-EXTENSION-DEVELOPMENT.md` §3.6): an attestation's, by its
entitled signers. **Who keeps it:** the operation that creates the attestation (§6.1), or the operation that
receives a signature gathered later; each signer may also keep its own at its own invariant pointer. **Over which
target:** the attestation, so a kept signature lasts while the attestation is held. **How a reader that does not
hold it finds it:** carried in the request's `included`, or fetched from the signer's invariant pointer (§4.0).

> **The three-parallel-mechanisms invariant (§10, normative) is the constraint an installer is most
> likely to violate.** V7 capability tokens, `system/attestation` entities and `system/quorum`
> entities are three structurally distinct validation classes with **no shared validator**.
> Cap-chain verification **MUST NOT** validate attestations as caps; attestation validation and
> quorum validation **MUST NOT** call `verify_capability_chain`.
**Synthesis**: SYSTEM-IDENTITY-COMPOSITION.md (single-entry-point overview of the three-extension layering); EXPLORATION-IDENTITY-LENSES-AND-CONVERGENCE.md §4a.13–§4a.15 (the design path)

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
> - `default_find_authorizing` is kind-agnostic, so any statement attested to a key is a candidate grant for it (§5.1)
> - liveness depends on which supersession and revocation edges a reader holds, with no propagation bound (§4.3, §5)
> - `find_live_head` breaks a tie by values the signer chooses (§5.3)

## 1. Overview

The attestation primitive — "Peer A asserts that B has property X" — is the **edge type in the system's signed graph**. Hash-addressable entities form nodes; signed claims (attestations) form edges. Generic graph operations (signature validation by the `attesting` party's kind, supersedes walking, liveness checks, revocation lookups, attesting-chain walks with consumer-supplied terminate predicates) live in this primitive. Consumer extensions add semantic interpretation via `properties.kind` conventions, topology rules, storage paths, and lifecycle semantics.

This extension defines:

- One entity type: `system/attestation` (the edge in the signed graph).
- Two signature-validation helpers: `verify_attestation_signature` (verifies a statement as its `attesting` party's, by that party's kind), `verify_specific_signer` (consumers compose for multi-sig topologies).
- One verifier registration hook: `register_attesting_verifier`, for a party that is not a `system/peer` (§4.0).
- One composite liveness check: `is_attestation_live` (expiration + supersession + self-revocation, counting only statements that `admissible` holds for; `as_of?` parameter for time-traveling validation).
- Six graph operations (parameterized): `walk_attesting_chain` (with normative `default_find_authorizing`), `walk_supersedes_chain`, `find_live_head`, `find_attestations_targeting`, `find_attestations_by`, `find_revocations_for`.
- Four handler operations: `system/attestation:create`, `:supersede`, `:revoke`, `:verify`.
- One universal `properties.kind` value: `"revocation"`. All other kinds belong to consumer extensions.
- Index invariants on `attesting`, `attested`, and `properties.kind` fields.

This extension does **not** define:
- Storage path conventions (consumers choose).
- K-of-N multi-sig validation (lives in `EXTENSION-QUORUM.md`, which registers it through §4.0's hook).
- Cap-layer multi-sig validation (lives in V7's `verify_capability_chain` via `system/capability/multi-granter`).
- Authority-revocation rules (consumer-specific; primitive provides the lookup; consumer applies the rule).
- Trust framework semantics (deferred; concrete demand has not emerged).

---

## 2. The principle

The system is fundamentally a **signed-graph substrate**. Hash-addressable entities form nodes; signed claims form edges. K-of-N consensus (quorum) is a special node type. Identity, group, VC, reputation, provenance, cluster, transaction, governance, audit — all are conventions for using this substrate.

**Attestations form the edge type.** A `system/attestation` entity is an edge from `attesting` (signer) to `attested` (subject) with a `properties` payload describing the claim. The data shape is universal; the semantic interpretation is consumer-specific.

**Generic graph operations live in this primitive.** Walking via `attesting`, walking via `supersedes`, finding revocations, checking liveness — these are mechanical operations any consumer needs. By providing them as parameterized operations (predicate-supplied where interpretation matters), the primitive stays unopinionated while being rich enough that consumers don't reimplement.

**Consumer extensions add semantic interpretation.** They define their own `properties.kind` values, their own validation rules (topology requirements, authority rules), their own storage paths, their own lifecycle semantics. They call into the attestation primitive's helpers for the mechanics.

### 2.1 Layering against multi-sig (informative)

Three structurally distinct entity-validation paths exist in the system; they share signature-counting at a low level but maintain type-level distinction:

- **Multi-sig core (cap layer):** K-of-N at the cap-issuance layer; root caps with polymorphic `granter` of `system/capability/multi-granter` shape; lives inside V7's `verify_capability_chain`.
- **EXTENSION-QUORUM (entity layer):** K-of-N over an attestation entity's `content_hash`; lives in EXTENSION-QUORUM's `verify_k_of_n_signatures`.
- **EXTENSION-ATTESTATION (this primitive):** the substrate that supports both — provides `verify_specific_signer` (used by quorum to count K-of-N over an attestation entity) and the data shape (`system/attestation`) that quorum's self-events use.

**Three-parallel-mechanisms invariant.** Three structurally distinct entity types — V7 capability tokens (validated by `verify_capability_chain`, includes multi-sig caps), `system/attestation` entities (validated by helpers in §4 + consumer rules), `system/quorum` entities (validated by `verify_k_of_n_signatures`). No shared validator. The attesting-verifier dispatch (§4.0) reaches the one validator registered for a party and merges it with no other. Implementations MUST NOT attempt to unify multi-sig cap validation with quorum's K-of-N validation at the spec layer; future refactor opportunity exists for sharing the underlying signature-counting helper, but the type-level distinction MUST be preserved.

---

## 3. Type definition

### 3.1 `system/attestation`

The signed-claim entity. The edge in the system's signed graph.

```
system/attestation := {
  fields: {
    attesting:   {type_ref: "system/hash"}
                                                  ; who's making the claim (peer hash;
                                                  ; or quorum hash for K-of-N attestations
                                                  ; — verified by the verifier the consumer
                                                  ; registers, §4.0)
    attested:    {type_ref: "system/hash"}
                                                  ; what's being claimed about (any
                                                  ; hash-addressable entity: peer, quorum,
                                                  ; content, service, software binary, ...)
    properties:  {map_of: {type_ref: "primitive/any"}}
                                                  ; claim payload; consumer-defined shape
                                                  ; (recommended: include `kind` key for
                                                  ; consumer dispatch — see §3.2)
    supersedes:  {type_ref: "system/hash", optional: true}
                                                  ; previous attestation this one supersedes
                                                  ; (forms a chain; per-consumer keying rules)
    not_before:  {type_ref: "primitive/uint", optional: true}
                                                  ; epoch ms; attestation invalid before
    expires_at:  {type_ref: "primitive/uint", optional: true}
                                                  ; epoch ms; attestation invalid after
  }
}
```

The attestation entity is signed by its `attesting` party, and it counts as that party's statement only when verified as that party's by the party's kind (§4.1): single-sig for a `system/peer`, by the registered verifier otherwise (K-of-N for a quorum). Consumer rules MAY require further signers (see §4).

### 3.2 The `properties` map and `kind` convention

`properties` is a consumer-extensible map. The attestation primitive doesn't interpret keys.

**Strongly recommended convention: include a `kind` key** that consumers use to dispatch interpretation.

**`properties.kind` is an OPEN VOCABULARY.** EXTENSION-ATTESTATION does not enumerate valid `kind` values. Each consumer extension defines its own set of kinds in its own spec, along with:

- The required `properties` shape for each kind it defines
- The signature topology that kind requires (single-sig, K-of-N, dual-sig, etc.)
- The storage path convention for attestations of that kind
- The handler operations to produce attestations of that kind

The only kind EXTENSION-ATTESTATION defines itself is `"revocation"` (per §3.3) — it's the universal mechanism for revoking an attestation, generic enough to live in the primitive. All other kinds belong to consumer extensions.

**Kind ownership table (current and known-future consumers):**

| Kind | Owned by | Spec section |
|---|---|---|
| `"revocation"` | EXTENSION-ATTESTATION | This spec §3.3 |
| `"quorum-update"` | EXTENSION-QUORUM | EXTENSION-QUORUM.md §3.2 |
| `"quorum-publish"` | EXTENSION-QUORUM | EXTENSION-QUORUM.md §3.3 |
| `"identity-cert"` | EXTENSION-IDENTITY | EXTENSION-IDENTITY.md §4.2 |
| `"identity-rotation-handoff"` | EXTENSION-IDENTITY | EXTENSION-IDENTITY.md §4.3 |
| `"identity-rotation-recovery"` | EXTENSION-IDENTITY | EXTENSION-IDENTITY.md §4.4 |
| `"identity-retirement"` | EXTENSION-IDENTITY | EXTENSION-IDENTITY.md §4.5 |

Future extensions (VC, reputation, provenance, cluster, transaction, governance, audit) define their own kinds in their own specs.

**Within an extension's storage paths, kinds MUST be unambiguous** (the extension's validator dispatches on kind for entities at its own paths; ambiguity would break dispatch).

**Across extensions, kinds MAY collide.** Disambiguation comes from storage path (each consumer's entities live under its own path subtree) and from each consumer's validator only processing entities at its own paths. If a future extension wants `"retirement"` for its own lifecycle (different shape, different topology, stored at its own paths), the path scoping prevents conflict — the other extension's validator only sees its own retirements.

**MUST use namespaced kind names when registering in the kind-ownership table (normative).** Generic tooling (graph explorers, cross-extension dashboards, global queries) that scans `system/attestation` entities across multiple paths needs kind names that uniquely identify the owning extension. Convention: prefix the kind with the extension domain (e.g., `"identity-cert"` not `"cert"`; `"quorum-update"` not `"update"`). Kinds registered in the kind-ownership table without a namespace prefix MUST be rejected at registration. The single exception is `"revocation"` — the universal substrate kind that intentionally stays unnamespaced because it is generic across all consumers. Existing kinds in this spec stack already follow this convention.

Within-extension internal kinds (not in the kind-ownership table; not intended for cross-extension visibility) MAY use unnamespaced names. Kinds intended for cross-extension visibility — in particular kinds that consumer extensions or generic tooling outside the owning extension may dispatch on — MUST be namespaced.

**No central kind registry.** The protocol does not enforce a global kind table. Consumers coordinate naming via spec convention and by checking the kind-ownership table (above) when defining new kinds. Path-scoping is the actual correctness mechanism.

Consumers that don't follow the `kind` convention can still use the primitive (the `properties` map is unconstrained); the convention exists so consumer-internal validators can dispatch and so generic tooling can dispatch optionally.

### 3.3 Revocation as attestation

A revocation IS an attestation. There is NO separate `system/attestation-revocation` type. To revoke attestation X, produce an attestation:

```
{
  attesting:  <revoker peer hash>
  attested:   <X's content hash>
  properties: {kind: "revocation", reason: "..."}
  ...
}
```

A revocation counts only when it is verified as its `attesting` party's statement (§4.1, §4.3). Whether the revoker has authority to revoke X is consumer-specific (see §4.4).

---

## 4. Validation helpers

### 4.0 Operations the validators need (normative interface contract)

The validators in §4 and graph operations in §5 are specified as pseudocode against an abstract context `ctx`. The context is a contract surface, not a binding shape — implementations satisfy it through whatever language-specific structure fits (a context object passing references; separate parameters; a global registry; etc.). The cross-impl test vectors are keyed on tree state and inputs, not on context shape.

The contract surface is:

| Operation | Signature | Behavior |
|---|---|---|
| `ctx.content_store.get(hash)` | `hash → entity or null` | Returns the entity stored at `hash` in the content store, or null if absent. |
| `ctx.entity_tree.get(path)` | `path → entity or null` | Returns the entity bound at `path` in the local peer's tree, or null if absent. |
| `ctx.query.find_entities_by_field(type, field, value)` | `(type_name, field_name, value) → [entity]` | Returns all entities of the given type whose field matches the value, using the impl's index (per §9.1 invariants). |
| `ctx.included` | `→ [entity]` | The entities the request's `included` carries, for that dispatch alone; empty outside a request. |
| `resolve_peer(peer_hash, ctx)` | `peer_hash → peer_entity or null` | Returns the `system/peer` entity (V7's peer-keypair entity, NOT EXTENSION-IDENTITY's identity layer) for the given peer_hash, or null if absent. |
| `find_signature_by_signer(target_hash, signer_hash, ctx)` | `(target_hash, signer_hash, ctx) → signature_entity or null` | Returns the first candidate, from `included` and then the invariant pointer, whose bytes verify over `target_hash` under the signer's key; behavior pinned below. |
| `verify_signature(sig_entity, peer_entity, target_hash)` | `(signature, peer, hash) → bool` | Verifies `sig_entity.signature` over `target_hash` under the peer's key, dispatched from the peer's `key_type`; behavior pinned below. |
| `register_attesting_verifier(name, claims, verify)` | `(string, function, function) → ()` | Registers the verifier for a kind of `attesting` party that is not a `system/peer`; behavior pinned below. |

Implementations MAY expose these as a single context object (Python-style) or as separate parameters (Go-style) or via global registries (Rust-style); the contract is on input/output behavior, not on the binding shape.

**`ctx` is the request's view, and the fields locate while the math judges `[MUST]`.** When a validator runs inside a request, every lookup above resolves through the request's view — the store plus what the request's `included` carries, for that dispatch alone (ENTITY-CORE-PROTOCOL.md §6.5). A carried signature or `system/peer` is found there, and being carried writes nothing to the store or the tree. Every reader of a signed statement applies the core's read recipe (ENTITY-CORE-PROTOCOL.md §3.5, 0.8.3.31): **a candidate counts as signer S's signature over H iff its bytes verify over H under S's key, dispatched from S's `key_type`**, and no field of the signature entity decides it. A reader finds candidates in the request's `included` (a `system/signature` whose `target` and `signer` name H and S, and nothing else carried), then at S's invariant pointer for H, then by asking S or a peer that holds S's tree for the same pointer, an ordinary `get` whose answer is verified the same way. **A candidate that does not verify is *not found here*, never a finding that S did not sign.** If none verifies, S's signature was not found, and the reader's own operation says whether that is a refusal or a fetch; it never falls back to the local peer, a default frame, or another signer. A signed entity counts as its signer's statement only when its signature verifies and the signer is one the attested type's specification entitles; presence in a tree or index is neither (ENTITY-CORE-PROTOCOL.md §3.5).

**A statement that changes whether another statement counts is itself a signed statement, and is read the same way `[MUST]`.** A revocation, a successor, an authorizing link: each counts only when verified as the statement of a party entitled to make it (§4.3, §5.1, §5.3). **Liveness is not validity:** a reader that relies on a statement it found by a lookup verifies that statement itself, not only the statements that change whether it is live.

**Naming disambiguation (informative).** The `system/peer` entity referenced here is V7's peer-keypair entity (the entity holding a peer's public key, defined in ENTITY-CORE-PROTOCOL.md §3.5). It is distinct from `EXTENSION-IDENTITY` (the identity-layer handler extension). The substrate has no dependency on EXTENSION-IDENTITY; signature verification operates against V7-level peer entities only.

`find_signature_by_signer` and `verify_signature` are NOT optional helpers — they are the substrate-level signature primitives that single-sig validation, dual-sig validation, and K-of-N validation all reduce to. Implementations MUST provide both with the behavior below.

```
find_signature_by_signer(target_hash, signer_hash, ctx) → signature_entity or null
  ; ENTITY-CORE-PROTOCOL.md §3.5's read recipe. Returns the first candidate whose
  ; bytes verify over target_hash under the signer's key, dispatched from the
  ; signer's key_type; null ("not found") if none does. Candidates, in order:
  ;   1. in the request's `included`: a system/signature whose `target` is
  ;      target_hash and whose `signer` is signer_hash; nothing else carried
  ;      is a candidate;
  ;   2. the entity at the invariant pointer
  ;        /{signer_peer_id}/system/signature/{hex(target_hash)}
  ;      where NO field of the entity is compared, its `type` included: the
  ;      path already names the signer and the target.
  ; signer_peer_id is DERIVED from the system/peer entity at signer_hash (via
  ; resolve_peer) with ENTITY-CORE-PROTOCOL.md §7.4's peer_id_of. A system/peer
  ; carries no peer_id field.
  ; The lookup does not fetch: a caller whose operation fetches asks the signer,
  ; or a peer that holds the signer's tree, for the same pointer (§4.0).

  signer_peer = resolve_peer(signer_hash, ctx)
  if signer_peer is null: return null
  for c in ctx.included:
    if c.type == "system/signature" and c.target == target_hash
       and c.signer == signer_hash
       and verify_signature(c, signer_peer, target_hash):
      return c
  signer_peer_id = peer_id_of(signer_peer)          ; ENTITY-CORE-PROTOCOL.md §7.4
  if signer_peer_id is null: return null            ; unallocated key_type
  path = "/" + signer_peer_id + "/system/signature/" + hex(target_hash)
  c = ctx.entity_tree.get(path)
  if c is not null and verify_signature(c, signer_peer, target_hash): return c
  return null

verify_signature(sig_entity, peer_entity, target_hash) → bool
  ; Returns true iff sig_entity.signature verifies over target_hash (the hash
  ; the caller asks about, NEVER sig_entity.target) under the key in
  ; peer_entity.public_key, with the verifier dispatched from
  ; peer_entity.key_type (ENTITY-CORE-PROTOCOL.md §7.3, strict verification).
  ; No other field of sig_entity is read. A system/signature carries no
  ; `algorithm` (ENTITY-CORE-PROTOCOL.md §3.5).
  ;
  ; Returns false if sig_entity carries no signature bytes, or if
  ; peer_entity.key_type is not one this peer verifies (ENTITY-CORE-PROTOCOL.md §7.3).

  verifier = verifier_for_key_type(peer_entity.key_type)  ; ENTITY-CORE-PROTOCOL.md §7.3
  if verifier is null: return false
  if sig_entity.signature is null: return false
  return verifier(
    public_key = peer_entity.public_key,
    message    = target_hash,
    signature  = sig_entity.signature
  )
```

**What the lookup finds `[MUST]`.** P's genuine signature over X, placed at P's invariant pointer for T (by a caller with a write there, or by a `merge`), is *not found* there for T: its bytes do not verify over T. A relabel of P's signature over T at P's pointer for T (its `signer` or `target` rewritten) **is** P's signature over T, because no field is compared at the pointer. A relabel carried in `included` is not a candidate, because `included` is located by its fields. Every caller of the lookup inherits this: §4.1, §4.2, `EXTENSION-QUORUM` §4.1, and every consumer that reaches them.

**The attesting-verifier hook `[MUST]`.** A statement whose `attesting` is not a `system/peer` is verified by the verifier registered for its party:

```
system/attestation:register_attesting_verifier(name, claims, verify) → ()
  ; claims(attesting_hash, ctx) → bool         ; does this verifier own the party?
  ; verify(att, ctx, as_of?) → bool            ; is att that party's statement?
  ; Both are deterministic and side-effect-free.
  ; Registering a name already registered → error: verifier_already_registered
```

- **A peer is judged by its key.** A party `resolve_peer` resolves is verified single-sig (§4.1), and **no verifier's `claims` is consulted for it**: a verifier cannot take over a peer's statements.
- **Exactly one claimant.** A party that no verifier claims is not verified. A party that two or more verifiers claim is **undecidable**: the reader does not pick, and nothing whose authority traces to it verifies — its own statements do not verify, so no chain terminates at it and no statement it attests is relied on.
- **A verifier is registered at install**, before any extension that depends on it is installed, so no reader of a dependent extension meets a party that no verifier yet claims. Only an installed extension registers a verifier, so an ambiguous claim is the peer's own configuration, never a statement's.
- **This extension gains no dependency on the registrant.** A consumer registers into this extension as `EXTENSION-IDENTITY` registers a resolver into `EXTENSION-QUORUM` (`EXTENSION-QUORUM` §5.2). `EXTENSION-QUORUM` registers the verifier for a quorum (`EXTENSION-QUORUM` §4.4): it claims a party for which `is_quorum_id` holds and verifies K-of-N (`EXTENSION-QUORUM` §4.1) over the signer set in effect for the statement.

### 4.1 `verify_attestation_signature` — verified as its `attesting` party's

```
verify_attestation_signature(att, ctx, as_of?: uint) → bool
  ; Verifies att as the statement of its attesting party, by that party's kind
  ; (§4.0, the attesting-verifier hook).

  attesting_peer = resolve_peer(att.attesting, ctx)
  if attesting_peer is not null:
    ; A system/peer is verified single-sig; no verifier's claims is consulted.
    return find_signature_by_signer(att.content_hash, att.attesting, ctx) is not null

  claimants = [v for v in registered_attesting_verifiers
               if v.claims(att.attesting, ctx)]
  if len(claimants) != 1: return false     ; none claims it, or undecidable
  return claimants[0].verify(att, ctx, as_of)
```

**A quorum's statement is verified as the quorum's, at every reader `[MUST]`.** This is the default verifier every reader of this extension uses (§4.3's default `admissible`, §6.4), so a reader that passes nothing verifies a quorum's statement K-of-N through the verifier `EXTENSION-QUORUM` registers (`EXTENSION-QUORUM` §4.4). A statement whose party no verifier claims is not verified. Consumers whose kind requires further signers (dual-sig, for example) compose §4.2 on top.

### 4.2 `verify_specific_signer` — verify a specific signer signed

```
verify_specific_signer(att, expected_signer, ctx) → bool
  ; Verify att has a valid signature from expected_signer specifically.
  ; Used by consumers for multi-sig topologies (dual-sig, etc.) without
  ; baking multi-sig semantics into the primitive.

  ; find_signature_by_signer returns only a candidate that verifies (§4.0).

  return find_signature_by_signer(att.content_hash, expected_signer, ctx) is not null
```

Identity uses this for `identity-rotation-handoff` (calls twice, once per signer in the dual-sig pair). Consumers needing K-of-N call `EXTENSION-QUORUM.verify_k_of_n_signatures` instead (which is essentially "verify K of N specific signers each signed").

### 4.3 `is_attestation_live` — composite liveness check

```
is_attestation_live(att, ctx, as_of?: uint, admissible?: function) → bool
  ; Composite check: not expired; not superseded (transitive); not self-revoked.
  ; Optional as_of parameter (epoch ms) for time-traveling validation;
  ; defaults to current time.
  ; A successor or a revocation counts toward liveness only if admissible
  ; holds for it. Default: admissible(x) = verify_attestation_signature(x, ctx, now).

  now = as_of or current_time()
  admissible = admissible or (lambda x: verify_attestation_signature(x, ctx, now))

  ; Expiration check
  if att.expires_at is not null and now >= att.expires_at: return false
  if att.not_before is not null and now < att.not_before: return false

  ; Supersession check (transitive)
  ; att is superseded iff any admissible, non-revoked, non-expired transitive
  ; descendant (any node reachable forward through the supersedes graph) exists.
  ; Implementations walk forward through the entire forward DAG; the bound is
  ; max_chain_depth (informative default: 256).
  if has_live_transitive_descendant(att, ctx, now, admissible): return false

  ; Self-revocation check
  if is_self_revoked(att, ctx, now, admissible): return false

  return true

has_live_transitive_descendant(att, ctx, as_of, admissible) → bool
  ; Forward walk: returns true iff any counted descendant of att in the
  ; supersedes graph is non-revoked AND non-expired AT as_of. Walks all
  ; branches (BFS or DFS); cycle-safe via a visited-set on content_hash.
  ; A successor counts only if its attesting is the party entitled to
  ; supersede its predecessor (by default the predecessor's own attesting)
  ; AND admissible holds for it. A successor that does not count is not a
  ; link: it supersedes nothing, and the walk does not continue through it.

  visited = {}
  frontier = [(s, att) for s in find_attestations_with_supersedes(att.content_hash, ctx)]
  while frontier is not empty:
    (next, pred) = pop(frontier)
    if next.content_hash in visited: continue
    visited.add(next.content_hash)
    if next.attesting != pred.attesting: continue   ; default entitlement; excludes, never admits
    if not admissible(next): continue
    ; Liveness check on this descendant restricted to expiration + self-revocation
    ; (NOT recursive supersession to avoid the bistable bug).
    if not_expired(next, as_of) and not is_self_revoked(next, ctx, as_of, admissible):
      return true
    frontier.extend([(s, next) for s in
                     find_attestations_with_supersedes(next.content_hash, ctx)])
  return false

is_self_revoked(att, ctx, as_of, admissible) → bool
  ; att is self-revoked iff a live revocation targeting att is verified as
  ; att.attesting's statement. rev.attesting == att.attesting is a field
  ; comparison: it excludes a revocation, and decides nothing on its own.

  for rev in find_revocations_for(att.content_hash, ctx):
    if rev.attesting != att.attesting: continue
    if admissible(rev) and is_attestation_live(rev, ctx, as_of, admissible):
      return true
  return false
```

**Liveness counts only verified statements `[MUST]`.** A successor or a revocation counts toward liveness only if `admissible` holds for it. The default `admissible` is `verify_attestation_signature` (§4.1), which verifies the statement as its `attesting` party's by that party's kind. A consumer MAY add requirements to `admissible`; it MUST NOT count a statement that is not verified as its `attesting` party's. In addition, at every caller:

- **a successor counts only if it is verified as the statement of the party entitled to supersede**: by default the superseded attestation's own `attesting`, as `:supersede` already requires (§6.2); a consumer's specification names any other (`EXTENSION-QUORUM` §3.3's previous signer set);
- **a self-revocation counts only if it is verified as `att.attesting`'s**; `rev.attesting == att.attesting` is a field comparison and decides nothing on its own.

**The substrate does not choose the authority policy, and it never counts an unverified statement.** `has_live_transitive_descendant` and `is_self_revoked` take the same `admissible` as the `is_attestation_live` call that reaches them, and every caller of liveness in §5 passes its `admissible` through.

**Self-revocation only** in the primitive's liveness check. Authority-revocation (where a non-self peer revokes the attestation) is consumer-specific — consumers apply their own authority rules via `find_revocations_for` + their own revoker-authority predicate, and count only a revocation verified as its `attesting` party's (§4.4).

**Liveness is not validity.** `is_attestation_live` decides whether a statement is current, counting only verified statements that change it; it does not verify the statement itself. A reader that relies on an attestation verifies it as well (§4.1, or the consumer's topology rules on top — identity's `identity_verify_cert`, `EXTENSION-IDENTITY.md` §3.6, is the canonical example). K-of-N validation is in `EXTENSION-QUORUM.md` §4.1.

**Predecessor-revival semantics (normative).** The transitive supersession check has a designed consequence: revoking the only descendant of an attestation in a supersedes chain restores the predecessor to live state. Concretely, for chain `a0 → a1` (a1 supersedes a0): if a1 is revoked and no other descendant exists, a0 becomes live again. This is intentional. The semantics of "live" is "current authoritative version"; if the rotation that replaced a0 is itself revoked, a0 is the current authoritative version. Revocation and supersession are orthogonal signals: revocation says "this attestation is invalid"; supersession says "there's a newer version." An attestation is live iff (no live descendant supersedes it) AND (no live revocation targets it). Consumers wanting "once-superseded-stays-dead" semantics issue an explicit revocation against the predecessor at supersession time, OR use a retirement-style kind that itself stays live in the chain (identity's `identity-retirement` is the canonical example). Only a revocation verified as the successor's `attesting` party's counts, so only the party entitled to revoke the successor can revive its predecessor.

### 4.4 Authority-revocation pattern (for consumers)

Consumers that need authority-revocation rules layer on top:

```
# Pseudocode for a consumer:
def consumer_check_authority_revocations(att, ctx):
    revocations = ATTESTATION.find_revocations_for(att.content_hash, ctx)
    for rev in revocations:
        if not ATTESTATION.verify_attestation_signature(rev, ctx):
            continue                      # an unverified revocation counts for nothing
        if not ATTESTATION.is_attestation_live(rev, ctx):
            continue
        if consumer_revoker_has_authority(rev.attesting, att, ctx):
            return REVOKED
    return OK
```

Identity accepts a quorum's revocation only from the reader's own anchor for the target (`EXTENSION-IDENTITY.md` §3.6); reputation might say "self-revocation only"; etc. The primitive provides the lookup; the consumer applies the rules. `consumer_revoker_has_authority` decides who is entitled; it never stands in for verifying the revocation.

---

## 5. Graph operations (parameterized)

### 5.1 `walk_attesting_chain` — chain-walk with consumer-supplied terminate predicate

```
walk_attesting_chain(
    start,
    terminate_predicate,
    ctx,
    find_authorizing_fn?: function = default_find_authorizing,
    max_depth: uint = 32,
    as_of?: uint,
    admissible?: function
) → chain or null
  ; Walks back via attesting until terminate_predicate matches.
  ; Returns the chain [start, ..., terminating_attestation] or null if no chain
  ; terminates. Existential: the walk tries every candidate find_authorizing_fn
  ; returns, in the order it returns them, depth-first, and returns the FIRST
  ; chain that reaches terminate_predicate. A chain is valid if one exists.
  ; max_depth and a visited set on content_hash bound the walk: an attestation
  ; is explored again only when a path reaches it at a smaller depth than any
  ; earlier one (normative: §9.1). A node that failed with more steps remaining cannot succeed
  ; with fewer, so the bound loses no chain, and the walk expands each
  ; attestation at most max_depth times (cycle safety included).

  visited = {}                                    ; content_hash -> smallest depth explored

  walk_from(chain, depth):
    current = chain[-1]
    if visited.get(current.content_hash, max_depth + 1) <= depth: return null
    visited[current.content_hash] = depth
    if depth >= max_depth: return null            ; max_depth exceeded
    if terminate_predicate(current, ctx): return chain

    ; Find the attestations that grant authority to current.attesting.
    ; The chain link is: current is signed by current.attesting; we look up
    ; the attestations that authorize current.attesting itself.
    for parent in find_authorizing_fn(current.attesting, ctx, as_of, admissible):
      result = walk_from(chain + [parent], depth + 1)
      if result is not null: return result
    return null                                   ; no candidate terminates

  return walk_from([start], 0)
```

**The terminate_predicate is consumer-supplied.** Identity passes "is this attesting a quorum_id?"; reputation passes "is this in my trust root set?"; provenance passes "is this the original creator?". The primitive provides the walk mechanics; the consumer provides the termination condition.

**Termination semantics (normative).** When `terminate_predicate(current, ctx)` returns true, the chain terminates with `current` included as the last element. Concretely: `chain[-1]` IS the cert at which the predicate matched; `chain[-1].attesting` is the predicate's target value (e.g., the `quorum_id` for identity's `identity_is_quorum_link` predicate). The walker does NOT advance one further step after the predicate matches.

**The walk is existential `[MUST]`.** The walk does not get to pick a candidate that cannot terminate: a candidate whose chain does not reach `terminate_predicate` is passed over, and the walk tries the next. `as_of` and `admissible` are passed to `find_authorizing_fn` at every step, so the walk traverses only links the consumer's `admissible` accepts.

**The default `find_authorizing_fn` is normative.** Implementations MUST provide this default behavior; consumers MAY pass `find_authorizing_fn` to override for non-standard authorization graphs (e.g., reputation systems with transitive trust).

```
default_find_authorizing(peer_hash, ctx, as_of?, admissible?) → [attestation]
  ; Returns every attestation that grants authority to peer_hash within the
  ; attestation graph, in ascending content_hash order; empty if none exists.
  ;
  ; Algorithm (normative):
  ; 1. Find all attestations where attested == peer_hash (via the
  ;    `attested` index per §9.1).
  ; 2. Keep those for which admissible holds (default: §4.1's
  ;    verify_attestation_signature) and that are live (per
  ;    is_attestation_live, with the same as_of and admissible).
  ; 3. Resolve each to the live head of its supersedes chain (via
  ;    find_live_head, with the same as_of and admissible).
  ; 4. Return every distinct head, in ascending content_hash order.

  now = as_of or current_time()
  admissible = admissible or (lambda x: verify_attestation_signature(x, ctx, now))
  candidates = ATTESTATION.find_attestations_targeting(
    peer_hash,
    predicate=lambda a, _: true,
    ctx=ctx
  )
  live = [a for a in candidates
          if admissible(a) and is_attestation_live(a, ctx, now, admissible)]

  ; Resolve to live head per supersedes-chain semantics
  heads = []
  for a in live:
    head = find_live_head(a, ctx, now, admissible)
    if head is not null and head not in heads:
      heads.append(head)

  return sorted(heads, key=lambda a: a.content_hash)
```

This default matches the cert-chain pattern (find the cert where `attested` is this peer); it's the right default for identity, group, VC issuance, and most consumers. Cross-impl behavior is pinned by the vectors below.

Consumers with non-standard graphs (transitive trust, multi-party authorization patterns) override via `find_authorizing_fn`.

**Multi-context peers note (informative).** A peer P may be a controller in identity A AND an agent in identity B simultaneously — two unrelated live attestations target P (`A_quorum_id → P` as controller cert; `B_controller → P` as agent cert). Because the walk is existential, a chain-walk starting from a downstream cert through P that first tries the other identity's attestation does not terminate there, and the walk moves to the next candidate. A consumer MAY still pass a `find_authorizing_fn` that filters by its own context (storage-path prefix, `properties.kind`) to narrow the search.

**Cross-impl test vectors (normative).** Implementations MUST pass the following vectors for `default_find_authorizing` and the walk it drives. *null* means no candidate (an empty result); *the attestation* means the one candidate.

| Vector | Setup | Input | Expected output |
|---|---|---|---|
| TV-A1 | Single live attestation at peer P | peer_hash = P | The attestation |
| TV-A2 | No attestations targeting P | peer_hash = P | null |
| TV-A3 | Three live attestations targeting P, all in distinct supersedes chains | walk through P | The chain through the lowest-content_hash candidate **that terminates** |
| TV-A4 | Three attestations forming a supersedes chain (A → A' → A''), all live | peer_hash = P (A.attested) | A'' (live head, walked via find_live_head) |
| TV-A5 | Two distinct supersedes chains: {A, A'} (A' supersedes A) and {B} | walk through P (both target P) | The chain through the lower-content_hash of A' and B **that terminates** |
| TV-A6 | Attestation A targets P; A is expired (expires_at < now) | peer_hash = P | null (A is not live) |
| TV-A7 | Attestation A targets P; self-revocation R targets A; both signed correctly | peer_hash = P | null (A is self-revoked) |
| TV-A8 | Attestation A targets P; A's signature does not verify (raw `tree:put` bypassed `:create`) | peer_hash = P | null (an attestation whose signature does not verify is not a candidate) |
| TV-A9 | `as_of` parameter set to a timestamp before A's `not_before` | peer_hash = P | null (A not yet effective) |
| TV-A10 | Attestation A targets P with `properties.kind = "reputation"` (not authorization-conferring) | peer_hash = P | A (default behavior is kind-agnostic; consumer's `find_authorizing_fn` override would filter by kind if needed) |
| TV-A11 | Multi-context peer P: live attestation A1 (`attesting=A_quorum_id`, kind=`identity-cert`, function=`controller`, stored under identity A's path) AND live attestation B1 (`attesting=B_controller_keypair`, kind=`identity-cert`, function=`agent`, stored under identity B's path); both target P | walk from a cert attested by P with identity A's terminate predicate; default `find_authorizing_fn` | The chain that reaches the expected quorum (A_quorum_id), under the default: the candidate through identity B does not terminate, and the walk moves to the next |

These vectors live in `VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md` (architecture-team-owned); each impl's test suite MUST include them.

### 5.2 `walk_supersedes_chain`

```
walk_supersedes_chain(start, ctx) → chain
  ; Walks supersedes back to oldest version.
  ; Returns chain [start, prev, prev_prev, ..., original].

  chain = [start]
  current = start
  while current.supersedes is not null:
    prev = ctx.entity_tree.get(current.supersedes)
    if prev is null: break  ; chain broken; return what we have
    chain.append(prev)
    current = prev
  return chain
```

### 5.3 `find_live_head`

```
find_live_head(start, ctx, as_of?: uint, admissible?: function) → attestation or null
  ; Walks supersedes chain forward to find current live head.
  ; "Forward" means finding attestations that supersede this one.
  ; Follows a successor that HEADS A BRANCH: one that is live, or that has a
  ; live transitive descendant. A revoked or expired link with a live branch
  ; above it is passed through, as §4.3's has_live_transitive_descendant does.
  ; as_of and admissible are passed to every liveness call.

  now = as_of or current_time()
  admissible = admissible or (lambda x: verify_attestation_signature(x, ctx, now))

  heads_a_branch(s) = is_attestation_live(s, ctx, now, admissible)
                      or has_live_transitive_descendant(s, ctx, now, admissible)

  current = start
  while True:
    successors = [s for s in find_attestations_with_supersedes(current.content_hash, ctx)
                  if s.attesting == current.attesting    ; default entitlement (§4.3)
                  and admissible(s) and heads_a_branch(s)]
    if len(successors) == 0:
      return current if is_attestation_live(current, ctx, now, admissible) else null
    if len(successors) > 1:
      ; More than one successor heads a branch — ambiguity; consumer-defined
      ; resolution (EXTENSION-QUORUM §4.2 resolves it as a fork that determines
      ; no set). Default: most recent by not_before (or by content_hash for determinism)
      current = max(successors, key=lambda s: (s.not_before or 0, s.content_hash))
    else:
      current = successors[0]
```

**`find_live_head` follows a successor that heads a branch `[MUST]`.** A successor that has a live successor of its own is never live (§4.3's transitive check), so a filter on liveness alone would drop every link but the last; following a successor that heads a branch gives §4.3 and §5.3 one answer. A successor counts only as §4.3 says: entitled, and `admissible`.

**A consumer whose `admissible` is K-of-N over a set the walk computes judges each successor over its predecessor's set, never over the walk's own answer (`EXTENSION-QUORUM` §4.2).** A verifier that judged such a successor over the set the walk is computing would recurse into the walk in progress.

### 5.4 `find_attestations_targeting`

```
find_attestations_targeting(entity_hash, predicate, ctx) → [attestation]
  ; Returns all attestations where attested == entity_hash matching predicate.
  ; Predicate is consumer-supplied for filtering by properties.kind, etc.

  candidates = ctx.query.find_entities_by_field(
    type="system/attestation",
    field="attested",
    value=entity_hash
  )
  return [a for a in candidates if predicate(a, ctx)]
```

Implementation-defined how to find candidates efficiently; impls MUST maintain an index on `attested` for performance per §9.1.

### 5.5 `find_attestations_by`

```
find_attestations_by(peer_hash, predicate, ctx) → [attestation]
  ; Returns all attestations where attesting == peer_hash matching predicate.
  ; Used by consumers to find all claims a particular peer has made.

  ; Same shape as find_attestations_targeting; field is "attesting" instead.
```

### 5.6 `find_revocations_for`

```
find_revocations_for(attestation_hash, ctx) → [attestation]
  ; Returns all attestations with properties.kind == "revocation"
  ; targeting this attestation_hash.
  ; Consumer applies its own authority rules to determine which
  ; revocations are valid.

  return find_attestations_targeting(
    attestation_hash,
    predicate=lambda a, _: a.properties.get("kind") == "revocation",
    ctx=ctx
  )
```

Convenience wrapper over `find_attestations_targeting` for the common revocation-lookup case.

### 5.6a `find_attestations_with_supersedes`

```
find_attestations_with_supersedes(predecessor_hash, ctx) → [attestation]
  ; Returns all live or non-live attestations whose `supersedes` field equals
  ; predecessor_hash. Used by liveness checks and forward-chain walks
  ; (find_live_head, is_attestation_live).
  ;
  ; This is the inverse of the supersedes pointer — given an attestation,
  ; find its successors. Implemented as an indexed lookup on the
  ; `supersedes` field.

  return ctx.query.find_entities_by_field(
    type="system/attestation",
    field="supersedes",
    value=predecessor_hash
  )
```

Implementations MUST maintain an index on the `supersedes` field per §9.1 to make this lookup efficient (it's invoked recursively from `is_attestation_live`).

### 5.6b `find_attestations_with_kind`

```
find_attestations_with_kind(kind_value, ctx) → [attestation]
  ; Returns all attestations whose `properties.kind` equals kind_value.
  ; Used by generic tooling and consumers querying by kind across paths.
  ;
  ; Implemented as an indexed lookup on `properties.kind` (per §9.1).
  ; Attestations without a `kind` key are NOT returned (per I5).

  return ctx.query.find_entities_by_field(
    type="system/attestation",
    field="properties.kind",
    value=kind_value
  )
```

Convenience wrapper over the `properties.kind` index. Equivalent to scanning all `system/attestation` entities and filtering by `properties.kind == kind_value`, but uses the required index for efficiency.

### 5.7 Index invariants (normative)

Implementations MUST maintain indexes on `attesting`, `attested`, `properties.kind`, and `supersedes` per §9.1. The indexes have observable semantics that the cross-impl test suite verifies:

**I1 (Index entry presence after write).** When `system/attestation:create` (or `:supersede`, `:revoke`, or any operation that writes a `system/attestation` entity to the tree) completes successfully, the entity MUST appear in the `attesting`, `attested`, `properties.kind`, and `supersedes` indexes (the latter only when the attestation has a non-null `supersedes` field) before the next `find_attestations_*` call from the same handler invocation can return. Within a single handler invocation, write-then-read consistency is REQUIRED.

**I2 (Atomicity with handler completion).** Index updates MUST be atomic with the handler's tree write. If the handler fails (returns an error), the entity MUST NOT appear in any index. Partial-index states (entity in one index but not another) are NOT permitted.

**I3 (Cross-handler consistency).** After a handler invocation that writes an attestation completes successfully, all subsequent handler invocations on the same peer MUST see the entity in all relevant indexes. Multi-peer sync consistency is governed by V7's sync semantics, not by this primitive.

**I4 (Index entry retention after revocation).** When an attestation is revoked (via a revocation attestation per §3.3) or superseded (via a successor in its supersedes chain), the entity itself remains in the tree and in the indexes. `find_attestations_*` continues to return the entity; consumers use `is_attestation_live` to determine current liveness. Indexes do NOT filter by liveness.

**I5 (`properties.kind` index entry per attestation).** Each `system/attestation` entity has at most ONE entry in the `properties.kind` index (the value of its `properties.kind` key). Attestations without a `kind` key MUST NOT appear in the `properties.kind` index; such attestations are still indexed by `attesting` and `attested`.

**Cross-impl test vectors (normative):**

| Vector | Setup | Action | Expected observable behavior |
|---|---|---|---|
| TV-I1 | Empty tree | `:create` attestation A; immediately `find_attestations_targeting(A.attested)` | A is returned |
| TV-I2 | Empty tree | `:create` attestation A that fails validation | A NOT in any index; `find_attestations_*` returns empty |
| TV-I3 | Two attestations A, B with same `attesting` but different `attested` | `find_attestations_by(A.attesting)` | Returns both A and B |
| TV-I4 | Attestation A; revocation R targets A | `find_attestations_targeting(A.attested)` | Returns A (revocation does NOT remove A from index); `is_attestation_live(A)` returns false |
| TV-I5 | Attestation A with `properties.kind = "foo"`; B with `properties.kind = "foo"`; C with no `kind` key | `find_attestations_with_kind("foo")` | Returns A, B; C not included |

Implementations MAY use any indexing strategy (in-memory map, on-disk B-tree, etc.) that satisfies these invariants.

**Relationship to EXTENSION-QUERY (informative).** The required indexes on `attesting`, `attested`, `properties.kind`, and `supersedes` are substrate-level requirements — they serve attestation's own helper operations (`find_attestations_by`, `find_attestations_targeting`, etc.) and consumer extensions that depend on attestation (identity, quorum, group, future VC / reputation / provenance / cluster / transaction / governance / audit). The substrate primitive must function independently of any higher-layer extension; this is why attestation mandates the indexes itself rather than declaring them as an EXTENSION-QUERY dependency.

EXTENSION-QUERY provides a general-purpose field-indexing framework for application-level queries on arbitrary entity types and fields. The two are complementary, not redundant: ATTESTATION's four required indexes are a fixed minimal substrate commitment; QUERY's configured field indexes are an app-level extensibility surface. When EXTENSION-QUERY is installed, implementations MAY satisfy ATTESTATION's required indexes by registering them as configured field indexes inside QUERY's framework — the I1–I5 observable contract is identical regardless of mechanism.

**Persistence and rebuild (informative).** The required indexes are derived state: they are functions of the authoritative tree state, not independently authoritative. Implementations MUST guarantee that index lookups are consistent with current tree state across process restarts, peer-state imports, and any other event that invalidates in-memory state. Per `SYSTEM-COMPOSITION.md` §6.7.4.1 (Startup readiness), a peer's durable state is readable before it serves, and derived state — including ATTESTATION's required indexes — answers only once it is current. The mechanism is implementation-defined: persist indexes alongside tree state and reload (with verify-or-rebuild on startup); rebuild by walking `system/attestation` entities in the tree; or any equivalent. Implementations MUST NOT permit indexes to drift from tree state in observable ways: any `find_attestations_*` call MUST return a result consistent with the tree state at the moment of the call.

---

## 6. Handler operations

**Path-as-resource (MUST).** All four handler operations follow path-as-resource per `ENTITY-CORE-PROTOCOL.md` §3.2 (architectural-side MUST). The operation's resource targets the tree binding location for the attestation entity; the params carry the attestation fields. Calling `system/attestation:create` (or `:supersede` / `:revoke`) without a resource MUST return **`400 path_required`** (`GUIDE-EXTENSION-DEVELOPMENT.md` §171 is the authority for this code). Content-store-only writes (rare; use cases include test fixtures and staging-without-tree-binding) use the V7 kernel's `tree:put` operation directly with a content-store-only flag, NOT the substrate's `:create` operation.

### 6.1 `system/attestation:create`

Produce an attestation entity.

**Params:** `{attesting: hash, attested: hash, properties: map, supersedes?: hash, not_before?: uint, expires_at?: uint}`
**Result:** `{attestation_hash: hash}`

Validates structural invariants (`attesting` and `attested` are valid hashes; `properties` is a map; `supersedes` if present points to a `system/attestation` entity). Returns the attestation hash.

**`:create` keeps the signatures of the attestation's entitled signers carried with it, and nothing else `[MUST]`.** As part of its effect, it keeps each such signature that the request's `included` carries (located as §4.0 says) through `system/signature:keep` (ENTITY-CORE-PROTOCOL.md §6.2), supplying the identity the signature's `signer` names, obtained where the signature was (carried with it, or a `get` of the signer's identity). The entitled signers are the set in effect for the statement: its `attesting` peer, or, when `attesting` is a party a registered verifier claims (§4.0), the signers that party's specification says validate this statement; a consumer kind whose rules require further signers names them in its own specification. The caller cannot add signers, and no other carried signature is kept. **It keeps before it binds:** it holds the attestation under a retention, keeps the signatures, then binds the attestation, and the binding ends the retention (retain, keep, bind, release; `GUIDE-EXTENSION-DEVELOPMENT.md` §3.6), so the statement is not reachable before it is verifiable. A signature gathered after create is kept by the operation that receives it; each signer may also keep its own at its own invariant pointer.

The handler does NOT validate the signature — that's `verify_attestation_signature`: a create is not refused for lacking one, and a carried signature that does not verify is not kept. The handler does NOT validate authority — that's the consumer's domain. This describes this handler's own create; a consumer operation that creates an attestation of its own kind keeps the binding the same way and may answer a verdict on it (`EXTENSION-IDENTITY.md` §6 does).

### 6.2 `system/attestation:supersede`

Produce an attestation that supersedes a previous one. Convenience wrapper over `:create`.

**Params:** `{previous_hash: hash, properties: map, expires_at?: uint, ...}`
**Result:** `{attestation_hash: hash}`

Looks up `previous_hash`; copies its `attesting` and `attested` (must match the new attestation's `attesting`/`attested`); sets `supersedes = previous_hash`. New `properties` replace previous; new `expires_at` if provided. Keeps the entitled signers' carried signatures as `:create` does (§6.1).

### 6.3 `system/attestation:revoke`

Produce a revocation attestation. Convenience wrapper over `:create` for the common revocation case.

**Params:** `{target_hash: hash, reason?: string, attesting: hash}`
**Result:** `{revocation_hash: hash}`

Equivalent to:
```
:create({
  attesting: <revoker peer hash>,
  attested: target_hash,
  properties: {kind: "revocation", reason: reason}
})
```

Provided as a convenience for the common pattern; consumers MAY also use `:create` directly with the revocation properties shape. Keeps the entitled signers' carried signatures as `:create` does (§6.1).

### 6.4 `system/attestation:verify`

Orchestration helper that wraps signature + liveness checks.

**Params:** `{attestation_hash: hash, as_of?: uint}`
**Result:** `{valid: bool, reason?: string}`

Returns `{valid: true}` if the attestation is verified as its `attesting` party's statement (§4.1, by that party's kind: K-of-N for a quorum, through the verifier `EXTENSION-QUORUM` registers (`EXTENSION-QUORUM` §4.4)) AND is live per `is_attestation_live` with the default `admissible` (§4.3), both at `as_of`. Otherwise returns `{valid: false, reason: <reason>}`.

Does NOT validate consumer-specific authority rules (topology, function-specific, authority-revocation) — those are the consumer's responsibility. Use this as the first gate; layer consumer-specific validation on top.

---

## 7. Storage

**The attestation primitive does NOT mandate a storage path.** Consumer extensions choose where attestations of their domain live.

Examples:
- Identity stores its attestations under `system/identity/internal/cert/{h}`, `system/identity/public/cert/{h}`, `system/identity/relationships/{c}/cert/{h}` per audience tier.
- Quorum stores its self-event attestations under `system/quorum/{q}/event/{h}`.
- A VC issuer extension might store under `system/vc/issued/{h}`.
- Cluster might store under `system/cluster/{c}/votes/{h}`.
- Provenance might store under `system/provenance/by-creator/{creator_h}/{h}`.

The attestation primitive provides the entity TYPE; the consumer provides the storage CONVENTION.

**Closed-namespace ownership (normative).** When a consumer extension chooses paths under its own subtree (e.g., EXTENSION-IDENTITY chooses `system/identity/...`; EXTENSION-QUORUM chooses `system/quorum/...`; future EXTENSION-VC may choose `system/vc/...`), that subtree is OWNED by the consumer. Other extensions MUST NOT bind paths inside another consumer's subtree. Extensions that need to track state derived from a quorum, identity, or other consumer-owned entity MUST use their own top-level namespace (`system/history/...`, `system/role/...`, etc.), NOT nest inside the source consumer's subtree. Path-scoping is the correctness mechanism for kind disambiguation (per §3.2); namespace ownership extends the same principle to the path tree itself.

**Why no mandatory path:** different consumers want different access patterns. Identity wants per-audience-tier paths for sync scoping. Quorum wants per-quorum paths for self-event grouping. VC ecosystems might want per-issuer or per-subject indexes. Forcing a single canonical path would either constrain consumers or duplicate writes (each consumer storing at both the canonical and their preferred path).

**Lookup helpers (§5.4, §5.5)** assume implementations maintain indexes on `attesting` and `attested` fields regardless of storage path. This makes graph operations efficient even when attestations are scattered across many consumer-defined paths.

---

## 8. Coherent capability

`system/attestation:create` / `:supersede` / `:revoke` are the proper authorized path for instantiating attestation entities. Direct `tree:put` to attestation paths is permitted (V7 kernel exposes `tree:put` by design) but bypasses the attestation handler's validation. Application-level capability grants SHOULD cover the `system/attestation:*` operations rather than raw `tree:put`. Follows the Coherent Capability principle (`PROPOSAL-COHERENT-CAPABILITY-AUTHORITY.md` §2 R0).

---

## 9. Conformance

### 9.1 MUST

- Implementations MUST provide the `system/attestation` entity type per §3.
- Implementations MUST provide the validation helpers per §4 (signature, specific-signer, liveness with `as_of` and `admissible`). `find_signature_by_signer` and `verify_signature` apply ENTITY-CORE-PROTOCOL.md §3.5's read recipe: a candidate counts only when its bytes verify over the asked hash under the signer's key, dispatched from the signer's `key_type`; no field is compared at the pointer (§4.0).
- Implementations MUST provide `register_attesting_verifier` per §4.0, and `verify_attestation_signature` MUST verify a statement by its `attesting` party's kind: a `system/peer` single-sig with no verifier consulted, any other party by the one verifier that claims it, and a party no verifier or more than one verifier claims as not verified (§4.0, §4.1).
- Liveness MUST count a successor or a revocation only when `admissible` holds for it and, for a successor, when it is the entitled party's statement (§4.3); `default_find_authorizing`, `walk_attesting_chain` and `find_live_head` pass `as_of` and `admissible` to every liveness call (§5.1, §5.3).
- `walk_attesting_chain` MUST be existential: it tries every candidate `default_find_authorizing` returns, in ascending `content_hash` order, depth-first, and returns the first chain that reaches `terminate_predicate` (§5.1). `find_live_head` MUST follow a successor that heads a branch (§5.3).
- Implementations MUST provide the graph operations per §5 (chain walks, lookups, revocation search, `find_attestations_with_supersedes`, `find_attestations_with_kind`) with consumer-supplied predicate parameters where applicable.
- Implementations MUST provide `default_find_authorizing` per §5.1 and pass the cross-impl test vectors TV-A1 through TV-A11, including the transitive-supersession vectors TV-A4a through TV-A4d (per `VALIDATION-MATRIX-IDENTITY-FOUNDATIONS.md` Category A).
- Implementations MUST treat revocation as `properties.kind == "revocation"` attestations (not a separate entity type).
- Implementations MUST provide handler operations per §6. All `system/attestation:*` ops follow path-as-resource (ENTITY-CORE-PROTOCOL.md §3.2 MUST); `:create` / `:supersede` / `:revoke` without a resource target MUST return **`400 path_required`** (authority: `GUIDE-EXTENSION-DEVELOPMENT.md` §171).
- **Handler-op type registration:** the four `system/attestation:*` ops register `input_type` / `output_type` per ENTITY-CORE-PROTOCOL.md §3.7 convention (`{handler-path}/{op-name}-request` / `-result`). Type definitions MUST be installed at `system/type/{type_name}` during handler installation.
- **Signatures:** `system/attestation:create` (and `:supersede`, `:revoke`) keeps the signatures of the statement's entitled signers (ENTITY-CORE-PROTOCOL.md §6.2, `system/signature:keep`) as part of its effect, before it binds the attestation (§6.1). Any other reader carries the signature or fetches it (§4.0). This extension stores a signature at an invariant pointer only through `system/signature:keep`, and declares no scope that writes under any `system/signature/` path.
- Implementations MUST maintain indexes on `attesting`, `attested`, `properties.kind`, and `supersedes` fields for `find_attestations_*` performance and `properties.kind` dispatch performance. Identity v3.2 dispatches on `properties.kind` for every attestation it processes; without an index this is a full-scan per validation. The `supersedes` index supports forward-chain walks (`find_live_head`) and recursive liveness (`is_attestation_live`).
- Implementations MUST satisfy the index invariants I1–I5 per §5.7 and pass the cross-impl test vectors TV-I1 through TV-I5.
- Implementations MUST support the `as_of` parameter on liveness checks for time-traveling validation (used by consumers that judge a statement against historical state; capability-chain verification reads no attestation state, `ENTITY-CORE-PROTOCOL.md` §5.10).
- **The chain walk is bounded `[MUST]` (1.7).** `walk_attesting_chain` accepts a chain of at most `max_depth` attestations, the starting one included — a terminator at most `max_depth − 1` links from the start (default `max_depth: 32`: a 32-attestation chain is accepted, a 33-attestation chain is not). An implementation MAY lower `max_depth`, and MUST NOT raise it above 32.
- **The walk's work is bounded `[MUST]` (1.7):** an attestation is explored again only when a path reaches it at a smaller depth than any earlier path (§5.1), so each attestation is explored at most `max_depth` times. A global visited set, which refuses a chain that exists, and a path-local one, whose work is exponential in depth, are both non-conformant.
- Implementations MUST NOT route attestation entities through V7's `verify_capability_chain` machinery — attestations are non-cap entities validated by the helpers in §4.
- The primitive MUST NOT impose a canonical storage path for attestation entities; consumer extensions choose their own paths.

### 9.2 SHOULD

*(Empty since 1.7: the chain-walk bound it held is a MUST, §9.1.)*

### 9.3 MAY

- Implementations MAY provide additional convenience operations (e.g., `system/attestation:list_by_kind`, `system/attestation:get_chain`) beyond §6's required set.
- Consumers MAY define their own validation orchestration layered on top of `system/attestation:verify`.

---

## 10. Cross-extension invariants

- **Three-parallel-mechanisms invariant (normative).** Three structurally distinct entity-validation classes — V7 capability tokens (validated by `verify_capability_chain`), `system/attestation` entities (validated by EXTENSION-ATTESTATION helpers + consumer rules), `system/quorum` entities (validated by EXTENSION-QUORUM's `verify_k_of_n_signatures`). Cap-chain verification MAY read attestation state via the `IdentityBindingChecker` hook (read-only; for grantee-binding lookup); cap-chain verification MUST NOT validate attestations as caps. Attestation validation MUST NOT call `verify_capability_chain`. Quorum validation MUST NOT call `verify_capability_chain`. No shared validator across the three classes; the attesting-verifier dispatch (§4.0) reaches the one validator registered for a party and merges it with no other. See §2.1 and `SYSTEM-IDENTITY-COMPOSITION.md` §5.
- **No path mandate.** This primitive does not mandate paths; consumers choose. Generic graph operations work regardless of storage path because they index by entity field (`attesting`, `attested`, `properties.kind`).
- **Authority-revocation is consumer-supplied.** The primitive does the lookup (`find_revocations_for`); consumers apply their own authority predicate per §4.4.

---

## 11. Document history

| Version | Notes |
|---|---|
| 1.10 | §5.7, *Persistence and rebuild*: the restart model is `SYSTEM-COMPOSITION` §6.7.4.1's startup readiness, not hydration into memory. The indexes' obligation (consistent with tree state at every call) is unchanged; how they become current stays the implementation's |
| 1.9 | Status returns to Draft, and a notice before §1 names the known defects. The header and §9.1 placed the binding hook inside capability-chain verification; it is a Layer 2 post-gate (`ENTITY-CORE-PROTOCOL.md` §5.10). No algorithm, type, path, operation or error code changes |
| 1.8 | Header: `:get` and `:list` are removed from the owned operations — §6 defines `create`, `supersede`, `revoke` and `verify`, and the header named two operations no section defines |
| 1.7 | §9.1 — the chain walk's depth bound and its work bound are MUSTs, stated in prose: at most `max_depth` attestations, the start included (default 32; a 33-attestation chain is refused), lowerable and never raised above 32; an attestation is explored again only at a smaller depth. Implementations disagreed by one step about where a terminator may sit. §9.2's SHOULD is withdrawn into it. With `ENTITY-CORE-PROTOCOL` 0.8.3.32. |
| 1.6 | Every reader applies the core's read recipe (`ENTITY-CORE-PROTOCOL.md` §3.5, 0.8.3.31). §4.0 — `find_signature_by_signer` returns the first candidate, from `included` (located by `target` and `signer`) and then the invariant pointer (no field compared), whose bytes verify over the asked hash; `verify_signature` takes that hash and dispatches from the signer's `key_type`, and `algorithm` is gone; a signature not found is not a finding that the signer did not sign. §4.0 gains `register_attesting_verifier`, and §4.1 verifies a statement by its `attesting` party's kind, so a quorum's statement verifies K-of-N at every reader; a party two verifiers claim is undecidable. §4.3 — liveness counts a successor or a revocation only when `admissible` holds for it, by default §4.1; `is_self_revoked` is defined. §5.1 — the walk is existential: `default_find_authorizing` returns every admissible live head in ascending `content_hash` order and the walk returns the first chain that terminates; TV-A3, TV-A5, TV-A8 and TV-A11 are restated. §5.3 — `find_live_head` follows a successor that heads a branch. §6.1–§6.3 — `:create`, `:supersede` and `:revoke` keep their entitled signers' carried signatures through `system/signature:keep` before binding; §6.4 passes the default `admissible`. §9.1 follows. The core floor is `0.8.3.31`. |
| 1.5 | §4.0: `ctx` is the request's view — a carried signature or `system/peer` is found there and persists nothing; a failed lookup is a refusal, never a fallback; a signature counts only once verified, and presence in a tree or index is not a statement (`ENTITY-CORE-PROTOCOL.md` §3.5, §6.5, 0.8.3.26). |
| 1.2 | Substrate cleanup pass per the system-peer-rename / substrate-cleanup work (Revision 3). **PR-2** §4.0/§4.1/§4.2/§5.1: `resolve_peer_pubkey(peer_hash, ctx)` → `resolve_peer(peer_hash, ctx)`; return-value description tightened (returns `system/peer` entity, V7's peer-keypair entity, NOT EXTENSION-IDENTITY's identity layer); function name now matches return-type semantics post-V7 rename. **PR-3** §7 added "Closed-namespace ownership" normative paragraph: when a consumer extension chooses paths under its own subtree (e.g., `system/identity/...`, `system/quorum/...`, `system/vc/...`), that subtree is OWNED by the consumer; cross-extension path-injection is not the supported pattern. Closes the R-7' class of namespace collisions. **PR-7** §3.2 promoted "namespaced kind names" from SHOULD to MUST when registering kinds in the kind-ownership table; kinds intended for cross-extension visibility MUST be namespaced; `revocation` stays unnamespaced as the universal substrate kind. Within-extension internal kinds MAY use unnamespaced names. Companion: V7 v7.40 (the V7 type rename PR-1 + PR-8 cap-resource); EXTENSION-QUORUM v1.2 (substrate cleanup PR-4/PR-5/PR-6). No wire-format change. |
| 1.1 (Amendment 1) | Per the IDENTITY v3.2 migration-fixes Amendment 1 (second-round cross-impl feedback). §9.1 conformance gains two pointer lines: handler-op type registration per V7 §3.7 convention (SPEC-24); signature ingestion delegated to V7 §6.5 dispatcher-level (SPEC-25). Substantive normative text lives in V7 v7.37; this spec inherits via pointers. **Supplementary clarifications** also added to §5.7: relationship to EXTENSION-QUERY (substrate-level required indexes vs app-level configured indexes; complementary not redundant; impls MAY satisfy MUSTs via QUERY's framework when installed); persistence + rebuild posture (indexes are derived state; rebuild via SYSTEM-COMPOSITION §6.7.4 startup hydration; mechanism implementation-defined). No version bump (v1.1 absorbs Amendment 1; spec just landed and no impl has shipped against v1.1 final). |
| 1.1 | Cross-impl-feedback batch (IDENTITY v3.2 migration fixes). Items: SI-1 (substrate stays signature-agnostic; §4.3 + §5.1 informative notes; TV-A8 expected = "A"); SI-2 (transitive supersession ratified; predecessor-revival semantics documented); SI-3 (§4.0 abstract operations contract); SI-4 (§4.0 inline `find_signature_by_signer` + `verify_signature` pseudocode); SI-7 (§6 path-as-resource MUST; `:create` / `:supersede` / `:revoke` without resource MUST return `path_required`); SI-8 (§5.1 `chain[-1]` termination semantics added); SI-17 (`ctx.resolve_identity` → `resolve_peer_pubkey` rename in §4.1, §4.2); SI-21 (§10 three-parallel-mechanisms wording tightened — cap-chain MAY read attestation state via hook; MUST NOT validate as caps). Conformance: TV-A4a–TV-A4d added (transitive supersession scenarios incl. predecessor-revival); TV-A8 expected output revised. No wire-format change. |
| 1.0 (Amendment 1) | **Amendment absorbing Go team round-2 landed-review feedback and architecture-team review pass**. (a) Added §5.1 "Multi-context peers note" — consumers expecting peers with multiple unrelated authorizing attestations (e.g., a peer that is a controller in identity A and an agent in identity B) SHOULD provide a custom `find_authorizing_fn` filtering by consumer-specific kind/path scoping. Added TV-A11. (b) Added §5.6a `find_attestations_with_supersedes` and §5.6b `find_attestations_with_kind` definitions — both were referenced from §4.3 (`is_attestation_live`), §5.3 (`find_live_head`), and TV-I5 but never specified. (c) Promoted `supersedes` to a MUST-indexed field per §5.7 / §9.1; updated I1 invariant to include the new index. (d) Conformance §9.1 line updated `TV-A1 through TV-A10` → `TV-A1 through TV-A11`. No version bump (v1.0 absorbs); spec just landed and no impl has shipped against it. |
| 1.0 | Initial spec, promoted from the attestation-primitive extraction proposal. Substrate primitive for the signed-graph; consumed by EXTENSION-QUORUM and EXTENSION-IDENTITY. |

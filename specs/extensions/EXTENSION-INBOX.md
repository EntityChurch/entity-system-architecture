# Inbox Extension — Normative Specification

**Version**: 5.13

**Status**: Active
**Depends**: ENTITY-CORE-PROTOCOL.md (0.8.3.31+)
**Supersedes**: EXTENSION-CALLBACK.md v4.0

**The dependency contract** (per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3 — *"an implementer scanning
the spec should be able to answer 'what does installing this extension touch' from the header
alone"*). Every entry below is derived from this document's own sections, cited beside it.

**Used by (informative)** — this is one of the most widely consumed extensions in the family,
because it is the answer to *"where does an async result go":*
- `EXTENSION-CONTINUATION` — a delivery advances a continuation waiting at its path (§3.3); a
  suspended chain resumes only by `resume` (`EXTENSION-CONTINUATION.md` §3.7).
- `EXTENSION-SUBSCRIPTION` — notifications are delivered as `system/subscription/notification`
  payloads to an inbox URI (§2.2; that type is canonical in subscription, not here).
- `EXTENSION-CONTENT` — large payload delivery by content reference rather than inline params.
- `EXTENSION-COMPUTE` · `EXTENSION-NETWORK` · `EXTENSION-RELAY` · `EXTENSION-SIGNALING` ·
  `EXTENSION-ENCRYPTION` · `EXTENSION-ROLE` · `EXTENSION-DURABILITY` — each routes async results or
  events to an inbox path.

**Owned namespaces:**
- `system/inbox/` **(closed)** — the whole subtree. Occupants: `system/inbox/delivery` (§2.1) ·
  `system/inbox/carried` (§2.4) · the admission record `system/inbox/admitted/` (§3.2a) ·
  `system/inbox/watch` · `system/inbox/work` · and the per-destination paths
  `system/inbox/{path}` / `system/inbox/{chain_id}` that callers name in `deliver_to`.
- **Dispatch resolves ANY URI under `system/inbox/` to this handler by longest-prefix match**
  (`ENTITY-CORE-PROTOCOL.md` §6.6; §3.1). **That is the reason the namespace must be closed** — a
  second extension binding a handler inside this subtree would silently capture deliveries.

**Owned `properties.kind` values:** none. This extension defines no `kind` and claims no row in the
kind-ownership table (`EXTENSION-ATTESTATION.md` §3.2). **The discriminator here is the entity
TYPE, not a `kind`** — §3.1 is explicit that the single `receive` operation accepts any typed
entity and the type carries the semantics.

**Owned handler ops** — handler entity at pattern path `system/inbox` (§3.1):
- `system/inbox:receive` (§3.1) — **one operation, `input_type: primitive/any`.**

**Extension points exposed:**
- **The `deliver_to` destination surface.** Any handler, in any extension, may deliver an async
  result to a `system/inbox/…` URI; nothing registers with this extension to do so. §1.1 is the
  flow, §4.1 the construction algorithm.
- **`system/inbox/delivery` (§2.1) as the envelope type** other extensions construct.
- **Carried admission (§3.2a)** — the operation that executes a signed request deposited in an inbox
  by a party other than its author (`EXTENSION-RELAY`'s terminal hop and Mode S). A request written
  onto a session by a party other than its author is the core's to verify, not this extension's
  (`ENTITY-CORE-PROTOCOL.md` §4.2a).

**Extension points consumed:**
- **The core protocol's `deliver_to` field on EXECUTE** (`ENTITY-CORE-PROTOCOL.md` §3.2) — the
  trigger for the whole extension.
- **The `deliver_token` extension field on EXECUTE** (§2.3) — a `system/hash` naming a
  `system/capability/token` that authorizes the handler peer to deliver to the inbox URI. **This is
  the field that makes there be no unsolicited inbox:** `deliver_to` present without
  `deliver_token` MUST be rejected 400 `missing_deliver_token`. **Revocation needs nothing
  inbox-specific** — dispatch-layer verification (`ENTITY-CORE-PROTOCOL.md` §5.2 step 4) fails a
  revoked token when the handler re-dispatches.
- **The emit pathway's per-path write serialization** (§3.4) — relied on for concurrency; no
  locking, CAS resolves conflicts.
**Proposal**: PROPOSAL-CONTINUATION-SPEC-AMENDMENT.md (A1), PROPOSAL-DELIVERY-AND-INBOX-RENAME.md (D3, D4, D7, D8)

---

> **Path notation.** Paths in this document use peer-relative notation (without leading `/{peer_id}/`). All peer-relative paths resolve to the local peer's namespace: `system/tree` means `/{local_peer_id}/system/tree`. Every path in the entity tree is absolute at rest — rooted at a peer identity. See ENTITY-CORE-PROTOCOL.md §1.4 for the path model. Cross-peer examples use absolute paths with explicit peer identities.

## 1. Overview

The inbox extension enables asynchronous result delivery. When an EXECUTE includes a `deliver_to` field (ENTITY-CORE-PROTOCOL.md §3.2), the handler delivers results as an authenticated EXECUTE to the delivery URI rather than returning them on the connection.

The `system/delivery-spec` type referenced by this extension is defined in ENTITY-CORE-PROTOCOL.md §3.11.

This extension defines transport logic only:

- Inbox delivery and notification types
- `deliver_token` extension field on EXECUTE
- Inbox handler (receive)
- Delivery construction algorithm
- Deliver token scoping
- Write-ahead inbox processing

This extension is independent of EXTENSION-CONTINUATION.md. When EXTENSION-CONTINUATION is also installed, the inbox handler delegates to the continuation handler's `advance` operation for paths that have a continuation entity. When EXTENSION-CONTINUATION is not installed, the inbox handler stores deliveries in the tree.

### 1.1 Async Request-Response Flow

```
Caller                                      Handler Peer
  |                                           |
  |  1. Write continuation entity at          |
  |     inbox path (optional)                 |
  |                                           |
  |  2. Create deliver token:                 |
  |     grants: deliver to inbox URI          |
  |     grantee: handler peer                 |
  |                                           |
  +- 3. EXECUTE {deliver_to, deliver_token} ->|
  |                                           |
  |<-- 4. EXECUTE_RESPONSE {status: 202} -----|  Acknowledged
  |                                           |
  |  (Connection may close)                   +- 5. Process request
  |                                           |
  |<-- 6. EXECUTE {                           |  Delivery
  |       uri: inbox_uri,                     |
  |       operation: "receive",               |
  |       params: {                           |
  |         original_request_id,              |
  |         status, result                    |
  |       }                                   |
  |      } -----------------------------------|
  |                                           |
  +- 7. Inbox handler:                        |
  |     a. Store in tree (write-ahead)        |
  |     b. If continuation installed and      |
  |        continuation entity exists:        |
  |        delegate to continuation handler   |
  |     c. Clean up stored delivery on        |
  |        successful advancement             |
  |     d. Otherwise: message stays in tree   |
  |                                           |
  +- 8. EXECUTE_RESPONSE {status: 200} ------>|  Delivery acknowledged
  |                                           |
```

Step 7 is the key integration point. The inbox handler uses write-ahead processing: store first, process second, clean up on success. If EXTENSION-CONTINUATION is installed and a continuation entity exists at the inbox path, the handler delegates to the continuation handler's `advance` operation. If no continuation entity exists or EXTENSION-CONTINUATION is not installed, the delivery stays in the tree (the inbox is a persistent mailbox).

---

## 2. Type Definitions

### 2.1 Inbox Delivery

> **RATIFIED 2026-08-10 — the rename stands.** This type was renamed from `system/protocol/inbox/delivery`
> (strip the mis-homing `protocol/` prefix, `SPECIFICATION-FORMAT.md` §8.4.2). The `SPECIFICATION-FORMAT.md`
> §8.4.4 data-at-rest test was applied and **passes**:
>
> - **Condition 2 — no.** No `delivery` `content_hash` is referenced by anything. **This is the leg on which
>   `system/encrypted` failed** (`recipient_key` *is* `content_hash(pubkey)`, so its rename would have broken
>   every published key), and it is what makes the two rulings consistent rather than contradictory — the
>   encryption revert is not precedent for reverting this one.
> - **Condition 1 — durable by design, factually empty.** §7 / §2 above make the inbox a **persistent mailbox**
>   and `EXTENSION-DURABILITY.md` §108 reads *stored* deliveries. Under §8.4.4's clarification, that is a
>   question of fact about data that exists, and in a no-installed-base ecosystem the answer is no. What it
>   does change is *how the rename lands*:
>
> > **Coordinated cohort cut `[MUST]` — one round, two strings.** All implementations change this string
> > **and `system/subscription/notification`** (`EXTENSION-SUBSCRIPTION.md` §2.2, ratified the same day) in
> > **one round**; there is no dual-kind acceptance window for either (`AGENTS.md`: no back-compat, no
> > migration windows). A peer holding undelivered mail at cut time MUST drain it first — a delivery written
> > under the old string is not matched by an upgraded handler and stalls its continuation **silently** (the
> > §3.2 silent-drop class, no loud error).
>
> **Why the cohort's convergence on the old name does not save it.** All three implementations ship
> `system/protocol/inbox/delivery` — but they converged there *because the mis-homing prefix misled them*, which
> is the defect §8.4.2 exists to correct; convergence on a defect is not a reason to keep it. The sibling
> `notification` re-homed to `EXTENSION-SUBSCRIPTION` on identical grounds and is **ratified alongside this one**
> (`EXTENSION-SUBSCRIPTION.md` §2.2 — its provisional banner outlived its ruling by one packet; see the
> correction recorded there). Leaving either behind would strand the corpus half-corrected on a rule that
> admits no exception.

```
system/inbox/delivery := {
  fields: {
    original_request_id: {type_ref: "primitive/string"}
    status:              {type_ref: "primitive/uint"}
    result:              {type_ref: "core/entity"}
  }
}
```

The `result` field is typed as `core/entity` (the materialized form `{type, data, content_hash}`, see ENTITY-NATIVE-TYPE-SYSTEM.md §8.1) because the delivery mechanism is type-agnostic — it carries whatever the handler produced. The value is a full inline entity, not a raw data payload. See §4.1.

### 2.2 Subscription Notification (a received payload type — canonical in EXTENSION-SUBSCRIPTION)

`receive` handles this type as one of its payloads; the shape is reproduced here for reading
convenience. **Canonical owner: `EXTENSION-SUBSCRIPTION.md` §2.2** — re-homed there 2026-08-02 from
`system/protocol/inbox/notification` (a subscription event belongs to the subscription spec;
owner-not-problem-domain, `SPECIFICATION-FORMAT.md` §8.4.2). Its sibling `system/inbox/delivery`
(§2.1 above) correctly stays INBOX-owned. **Change the type in SUBSCRIPTION; update this reproduction.**

```
; REPRODUCED — canonical in EXTENSION-SUBSCRIPTION.md §2.2.
system/subscription/notification := {
  fields: {
    subscription_id: {type_ref: "primitive/string"}
    event:           {type_ref: "primitive/string"}
    uri:             {type_ref: "system/tree/path"}
    hash:            {type_ref: "system/hash", optional: true}
    previous_hash:   {type_ref: "system/hash", optional: true}
  }
}
```

The `uri` field is the bare tree path (e.g., `system/foo/bar`), not a full entity URI. Receivers needing a URI form construct it from the delivery envelope's peer identity.

### 2.3 Extension Field on EXECUTE

```
deliver_token: {type_ref: "system/hash", optional: true}
```

**Extends**: `system/protocol/execute`

When present, the value is the content hash of a `system/capability/token` entity authorizing the handler peer to deliver to the inbox URI. The token entity MUST be in the envelope's `included` map. `deliver_token` MUST only be present when `deliver_to` is also present. When `deliver_to` is present without `deliver_token`, the handler MUST reject with status 400 (`missing_deliver_token`).

**Revocation.** Revocation of `deliver_token` is handled automatically by dispatch-layer verification per ENTITY-CORE-PROTOCOL.md §5.2 step 4 (integrated `is_revoked` check, per PROPOSAL-COMPUTE-AMENDMENTS-V3 C2). A revoked `deliver_token` fails verification when the handler attempts to re-dispatch the delivery — no inbox-specific revocation check is required.

### 2.4 Carried Request

```
system/inbox/carried := {
  fields: {
    audience:   {type_ref: "system/peer-id"}       ; the peer the request is for
    expires_at: {type_ref: "primitive/uint"}       ; ms since epoch; required
    request:    {type_ref: "system/hash"}          ; the carried EXECUTE, in `included`
  }
}
; SIGNED by the carried EXECUTE's `author` (ENTITY-CORE-PROTOCOL.md §5.2). The author
; decides how long a relayed request may be executed; no carrier sets or extends it.
```

A **carried request** is a signed request delivered by a party other than its author. This type is how one is deposited in an inbox as content: inside a `receive` the carrier authors, executed by carried admission (§3.2a). The carried EXECUTE carries its own `expires_at`, as every request that leaves its author's session does (ENTITY-CORE-PROTOCOL.md §3.2, §4.2a) `(v5.11)`. `audience` repeats the carried EXECUTE's own `audience` (ENTITY-CORE-PROTOCOL.md §3.2).

---

## 3. Handlers

### 3.1 Inbox Handler

```
system/handler := {
  pattern:    "system/inbox"
  name:       "inbox"
  operations: {
    receive: {input_type: "primitive/any"}
  }
}
```

Handler entity at pattern path `system/inbox`. Dispatch resolves any URI under `system/inbox/` to this handler via longest-prefix match (ENTITY-CORE-PROTOCOL.md §6.6).

Single `receive` operation accepts any typed entity. The entity's type carries the semantic information — `system/inbox/delivery` for async operation results, `system/subscription/notification` for subscription events, `system/inbox/carried` for a carried request (§3.2a), `system/protocol/execute` for raw deferred dispatch, or any domain-specific message type. A carried request deposited here — a signed EXECUTE delivered by a party other than its author — is executed only by carried admission (§3.2a).

The inbox handler's manifest declares `put` on `system/inbox/admitted/*` (§3.2a step 4).

### 3.2 Write-Ahead Processing

On receiving a `receive` EXECUTE at an inbox path:

1. Validate capability through standard verification chain (ENTITY-CORE-PROTOCOL.md §5.2)
2. Store delivery in tree (write-ahead)
3. Check for continuation entity at inbox path
4. If EXTENSION-CONTINUATION is installed and a continuation entity exists at the path: delegate to continuation handler (§3.3)
5. If advancement succeeds: clean up stored delivery
6. If no continuation entity exists or EXTENSION-CONTINUATION is not installed: delivery stays in tree (persistent mailbox)
7. Return EXECUTE_RESPONSE — status 200 on success, appropriate error on failure

```
receive(inbox_path, message_entity, ctx):
  ; 0. Capability validation (standard verification chain, §3.2 step 1)
  ;    Already performed by dispatch layer before handler invocation.
  ;    The deliver token on the EXECUTE grants receive on this inbox path.

  ; 1. Store in tree (write-ahead)
  store_path = inbox_path + "/" + generate_id()
  entity_tree.put(store_path, message_entity)

  ; 2. Check for continuation
  continuation = entity_tree.get(inbox_path)
  if continuation is not null and continuation.type in ["system/continuation", "system/continuation/join"]:
    ; 3. Attempt advancement
    ; Extract result and status based on message type.
    ; For inbox/delivery: use .result and .status fields (result may be null).
    ; For other types: use entire .data as result, status 200.
    if message_entity.type == "system/inbox/delivery":
      extracted_result = message_entity.data.result    ; may be null — that's valid
      extracted_status = message_entity.data.status or 200
    else:
      extracted_result = message_entity.data
      extracted_status = 200

    result = dispatch({
      uri:       "system/continuation"
      operation: "advance"
      resource:  {targets: [inbox_path]}
      params:    {
        type: "system/continuation/advance-request"
        data: {
          result: extracted_result
          status: extracted_status
        }
      }
    })
    if result.advanced:
      ; 4. Clean up stored delivery on success
      entity_tree.put(store_path, null)
    ; else: leave stored — continuation exhausted, error, etc.
  ; else: no continuation, message stays in tree (inbox)

  return {status: 200}
```

Crash at any point leaves consistent state:
- Crash after step 1: message stored, no advancement. Retry-safe.
- Crash after step 3: message stored, continuation advanced. Cleanup on recovery.
- Crash after step 4: complete. Nothing to recover.

### 3.2a Carried Admission

**A carried request deposited in an inbox is executed only here: once, at its audience, before a deadline its author signed `[MUST]` (v5.10).** The deposit, and the admission record it causes, are authorized by the depositor's `receive` capability; the carried request's execution by its own capability, verified as on a direct request.

`receive` given a `system/inbox/carried` entity:

1. Verify its signature by the carried EXECUTE's `author`, and the EXECUTE's own signature. A carried EXECUTE with no `deliver_to` → **400 `invalid_request`**: its result has nowhere to go. Either `audience` or the EXECUTE's `audience` ≠ `local_peer_id` → **400 `invalid_request`**.
2. `now ≥ expires_at + S` (ENTITY-CORE-PROTOCOL.md §5.5's `now` and `S`, 0.8.3.26) → **403 `request_expired`**: this `expires_at` is the author's deadline (§2.4), the fact ENTITY-CORE-PROTOCOL.md §3.2 gives that code, and never a capability's lifetime (v5.13). `expires_at` later than now plus the inbox's declared `carried_horizon_ms` → **400 `invalid_request`**.
3. The carried entity's content hash already in the admission record → **409 `duplicate_request_id`**.
4. Write the record, `system/inbox/admitted/{hex(hash)}`, kept until `expires_at + S`.
5. Dispatch the EXECUTE as its author's, verified as the core verifies a carried request: every step of ENTITY-CORE-PROTOCOL.md §5.2's `verify_request` order, its own `expires_at` and, if it carries `once`, ENTITY-CORE-PROTOCOL.md §4.2b's at-most-once step included (v5.11). It runs under its own `capability` and never under the depositor's (ENTITY-CORE-PROTOCOL.md §4.2a). Its response is delivered by the EXECUTE's `deliver_to`, never on the depositor's session, **and a refusal is a response `[MUST]`** (v5.13): a step of `verify_request` that refuses the EXECUTE is delivered once, as a `system/inbox/delivery` whose `status` is the refusal's and whose `result` is its `system/protocol/error` (ENTITY-CORE-PROTOCOL.md §4.2a *The response to a carried request*: the author receives it *"by `deliver_to`"*). Steps 1–4 answer the depositor and deliver nothing; they run before the EXECUTE is authenticated as its author's, so nothing they refuse can choose where a delivery goes.

**`carried_horizon_ms`** is declared in the inbox-relay declaration (`EXTENSION-RELAY.md` §3.5). It bounds how long a record is kept, and with the depositor's grant, how many exist.

**A clock set back** past a discarded record's `expires_at + S` re-opens that request's window, as it does for every deadline-bounded replay record; a receiver that cannot rule it out keeps records longer.

### 3.3 Continuation Behavior

When EXTENSION-CONTINUATION is installed, the inbox handler checks for continuation entities before falling back to pure storage.

**Three scenarios**:

| Continuation installed | Entity at path | Behavior |
|----------------------|----------------|----------|
| Yes | `system/continuation` or `system/continuation/join` child path | Delegate to `system/continuation` handler `advance` operation |
| Yes | No continuation entity | Store in tree (write-ahead, §3.2) |
| No | N/A | Store in tree (write-ahead, §3.2) |

**Delegation**: The inbox handler dispatches an EXECUTE to the continuation handler:

```
delegate_to_continuation(inbox_path, message_entity):
  ; Extract result and status from the message (same logic as §3.2)
  if message_entity.type == "system/inbox/delivery":
    extracted_result = message_entity.data.result    ; may be null
    extracted_status = message_entity.data.status or 200
  else:
    extracted_result = message_entity.data
    extracted_status = 200

  advance_params = {
    type: "system/continuation/advance-request"
    data: {
      result: extracted_result
      status: extracted_status
    }
  }

  dispatch({
    uri:       "system/continuation"
    operation: "advance"
    resource:  {targets: [inbox_path]}
    params:    advance_params
  })
```

If the continuation handler's `advance` operation returns `{advanced: false}` (no continuation entity at path), the inbox handler leaves the message in tree storage.

### 3.4 Concurrency

Concurrent deliveries to the same inbox path are handled by CAS (`expected_hash`) on tree writes:

- **Standing continuations** (`remaining_executions: null`): Read-only continuation, concurrent dispatches succeed independently.
- **One-shot continuations** (`remaining_executions: 1`): First delivery advances, second finds continuation consumed, falls back to tree storage.
- **Counted continuations**: CAS retry on decrement.
- **Join continuations**: CAS retry on slot accumulation.

No locking required. The emit pathway serializes writes per path. CAS detects and resolves conflicts.

### 3.5 Path Identity

Inbox paths SHOULD include unique identifiers:

```
system/inbox/{chain_id}                          ; chain root inbox
system/inbox/{chain_id}/step-2                   ; chain step
system/inbox/watch/{subscription_id}             ; subscription target
system/inbox/work/{queue_name}/{job_id}          ; work queue job
```

Cross-chain contamination is prevented by `expected_hash` (CAS) and `chain_id` on bounds. UUIDs in paths are operational hygiene; CAS is structural correctness.

### 3.6 Delivery observability invariant

Every `receive` EXECUTE accepted by the dispatch layer MUST produce one of:

1. **A write-ahead entity** at `system/inbox/{path}/{id}` per §3.2 step 1, OR
2. **A chain-error marker** under `system/runtime/chain-errors/` per EXTENSION-CONTINUATION.md §3.10.1, OR
3. **A synchronous non-2xx `EXECUTE_RESPONSE`** to the dispatching peer.

Absence of all three is a §9 #8 anomaly signal (per `GUIDE-INSPECTABILITY.md` v1.1 §9 #8). `validate-peer` SHOULD include this as a `CAT-CHAIN-COMPLETION` conformance category check: for each `receive` EXECUTE arriving at the inbox dispatcher, verify within bounded time that one of the three terminal states is observable. NEITHER = conformance failure (silent drop).

This invariant closes the dispatch-routing-side silent-drop class — when an inbox handler short-circuits before the write-ahead store, or the dispatcher routes a `receive` to a non-existent inbox path, no entity appears AND no marker binds AND no sync error returns. F-CIMP-2's failure mode (subscription `deliver_async` wrappers dispatching but the dispatcher not reaching the configured inbox handler) is exactly this class.

The invariant is observability-only — no new handler behavior, no new entity type, no new wire-format change. It pins the implicit completion contract that already exists in the three-path structure of §3.2/§3.3 so inspect tooling and validate-peer can mechanically check it.

When the chain-error marker is bound (option 2), `{reason}` follows EXTENSION-CONTINUATION.md §3.10.5 — it IS the response's `result.data.code` verbatim. For the canonical F-CIMP-2 class (dispatcher routes to a `receive` operation but no handler is registered at the path), the marker `{reason}` is `not_found` (matching ENTITY-CORE-PROTOCOL.md §6.12 transport-code vocabulary), bound at `system/runtime/chain-errors/lost/{chain_id}/{subscription_id_or_request_id}/not_found/{marker_hash}`. Inspect tooling SHOULD find this canonical path when diagnosing "the dispatcher accepted the EXECUTE but no inbox processing happened" cases.

---

## 4. Delivery Construction

When a handler processes an EXECUTE with a `deliver_to` field, it delivers results as follows.

### 4.1 Construction Algorithm

**The accepting handler stores the delivery authority `[MUST]`.** A delivery is constructed after the original request has ended, and that request's `included` ends with it: carrying the token persisted nothing. So a handler that accepts an EXECUTE with `deliver_to` (§4.5) stores, as its own effect at accept, the `deliver_token`, every link of its chain and their signatures: it retains the token and its links, and keeps each link's signature with its granter's identity through `system/signature:keep` (`ENTITY-CORE-PROTOCOL.md` §6.2, §6.5 *who keeps a signature*). `construct_delivery` reads what accept stored. The retention serves the accepted delivery and **ends** when the delivery is constructed and sent, or when it fails (§4.4); the release follows that event, and a link another stored authority still relies on stays held.

```
construct_delivery(original_execute, result_status, result_data, local_identity):
  delivery_params = {
    original_request_id: original_execute.data.request_id
    status:              result_status
    result:              result_data
  }

  deliver_to = original_execute.data.deliver_to
  ; what accept stored (above) — never the original request's included, which has ended
  deliver_token = stored_delivery_token(original_execute.data.deliver_token)
  chain = stored_delivery_chain(deliver_token)   ; links + their kept signatures + granters' identities

  delivery_execute = {
    type: "system/protocol/execute"
    data: {
      request_id: generate_id()
      uri:        deliver_to.uri
      operation:  "receive"
      resource:   {targets: [deliver_to.uri]}
      params:     delivery_params
      author:     local_identity.content_hash
      capability: deliver_token.content_hash
    }
  }

  signature_entity = sign(delivery_execute, local_identity)

  return envelope(delivery_execute, included: [local_identity, signature_entity, deliver_token, ...chain])
```

The operation is always `"receive"` — the message type carries the semantics.

**Result format.** The `result` field in `system/inbox/delivery` carries the handler's result as a full inline entity `{type, data, content_hash}`, preserving entity identity through the delivery chain. This is consistent with EXECUTE_RESPONSE (ENTITY-CORE-PROTOCOL.md §3.4), where `result` is an entity, not raw data.

The result entity is encoded as an inline CBOR value — a map within the delivery params map. It MUST NOT be byte-string wrapped (CBOR major type 2). Byte-string wrapping produces a different wire format that requires an additional decode step on the receiving end, breaking interop with implementations that expect inline encoding.

When a handler's EXECUTE_RESPONSE provides the result for delivery construction, the full result entity (including its `type` and `content_hash` fields) is placed into the delivery's `result` field without modification. Stripping fields makes the delivery lossy and prevents downstream handlers from reconstructing the entity.

**ECF ordering.** When the inline entity map passes through a decode/reencode cycle (delivery chain, continuation transforms), the ECF key ordering MUST be preserved. Implementations MUST use deterministic CBOR encoding (ECF per ENTITY-CBOR-ENCODING.md) for all entity maps, including inline entities in delivery results. Non-deterministic CBOR encoders could produce different key orderings, changing the entity's content_hash.

### 4.2 Bounds Propagation

Delivery inherits bounds from the originating EXECUTE's context per ENTITY-CORE-PROTOCOL.md §5.9. The dispatch layer manages bounds on the delivery EXECUTE — the handler constructs the delivery, the dispatch layer attaches bounds.

### 4.3 Routing

The constructed EXECUTE routes through standard outbound dispatch. If the delivery URI targets a local path, delivery is dispatched locally. For same-peer dispatch, the capability used MAY be the server's own handler grant for the inbox handler rather than the caller's deliver token.

**Symmetric semantics for handler-initiated sub-dispatch.** A handler that invokes a sub-dispatch (e.g., via the implementation's `hctx.Execute(uri, op, params, deliver_to: X)` equivalent) — whether the target URI is local or remote — MUST follow the same async-spawning semantics as a wire-entry EXECUTE with `deliver_to`. The sub-dispatch handler runs asynchronously and routes its result via inbox delivery at `X`; the synchronous return from the sub-dispatch is the 202 acknowledgement, not the operation result. Implementations MUST NOT silently drop `deliver_to` on sub-dispatches to local handlers; doing so breaks continuation chains whose middle steps target local URIs.

### 4.4 Delivery Failure

If the delivery EXECUTE cannot be delivered:

- The handler SHOULD queue the delivery for retry
- Retry policy is implementation-defined
- If the deliver token expires before successful delivery, the handler MUST discard the queued delivery
- A delivery that is discarded has failed: the retention accept declared for its token and chain ends (§4.1)

### 4.5 Immediate vs Deferred

A handler receiving an EXECUTE with a deliver_to field:

- MUST NOT return the operation result as EXECUTE_RESPONSE on the connection
- SHOULD return EXECUTE_RESPONSE with status 202 and `result: null` to acknowledge receipt
- MUST deliver the operation result via inbox when processing completes

---

## 5. Token Scoping

### 5.1 Requirements

```
deliver_token := system/capability/token where {
  grants: [{
    handlers:   {include: ["system/inbox"]}
    resources:  {include: [inbox_uri]}
    operations: {include: ["receive"]}
  }]
  grantee: delivery_peer_identity_hash
}
```

### 5.2 Scoping Rules

- **Resource**: SHOULD be the exact inbox path. MUST NOT be broader than `system/inbox/*`.
- **Operations**: SHOULD be `"receive"`.
- **Grantee**: MUST be the identity of the peer that will deliver.
- **TTL**: SHOULD be bounded.
- **Delegation**: Deliver tokens SHOULD carry `no_delegation` in `delegation_caveats` unless cross-peer forwarding is intended.

---

## 6. Security Considerations

### 6.1 Stale Dispatch Capabilities

When EXTENSION-CONTINUATION is installed, dispatch capability tokens on continuation entities may expire between continuation creation and delivery arrival. The dispatch layer validates capabilities at dispatch time — expired tokens produce authorization failures. The inbox handler falls back to tree storage (no continuation advancement).

Sender rotation between send and receive falls into the rotation visibility window per EXTENSION-IDENTITY.md §9.3 — receive-time `verify_request` rejects messages whose sender's runtime peer was retired before the message arrived. Once stored, advancement uses the captured signature and is unaffected by subsequent sender rotation.

### 6.2 Deliver Token Replay

Deliver tokens are scoped to specific inbox URIs and grantees. Replay by a different peer fails grantee validation. Replay to a different path fails resource scope validation. TTL bounds the replay window; a carried request's replay window is bounded by its signed `expires_at` and its admission record (§3.2a).

---

## 7. Constants

### 7.1 Status Codes

| Code | Meaning |
|------|---------|
| 202 | Accepted (async acknowledgement) |
| 400 `invalid_request` | Carried admission: no `deliver_to`, an `audience` that is not this peer, or `expires_at` beyond `carried_horizon_ms` (§3.2a) |
| 403 `request_expired` | Carried admission: `now ≥ expires_at + S`, the author's deadline (§3.2a) |
| 409 `duplicate_request_id` | Carried admission: the carried entity is already in the admission record (§3.2a) |

### 7.2 Standard Operations

| Operation | Handler | Description |
|-----------|---------|-------------|
| `receive` | `system/inbox` | Receive a message at an inbox path |

---

## 8. Write Authorization

All inbox handler tree writes are to the handler's managed namespace (`system/inbox/*`). The handler's own grant authorizes all writes.

| Operation | Write target | Authorization | Capability recorded |
|-----------|-------------|---------------|-------------------|
| receive (store) | `system/inbox/{chain_id}/{id}` | Handler grant | Handler grant |
| receive (cleanup) | `system/inbox/{chain_id}/{id}` (delete) | Handler grant | Handler grant |
| receive (carried admission record) | `system/inbox/admitted/{hex(hash)}` | Depositor's `receive` capability | Handler grant |

The caller's `deliver_token` authorizes *delivery to the inbox* (validated at §3.2 step 1). The tree write that stores the delivery at an inbox path is authorized by the handler's own grant — the handler manages its namespace.

See ENTITY-CORE-PROTOCOL.md §6.8 for the general write authorization model.

---

## 9. Conformance

### 9.1 MUST Implement

- `deliver_token` field on EXECUTE when `deliver_to` is present (§2.3)
- Rejection of EXECUTE with `deliver_to` but without `deliver_token` (§2.3)
- Delivery construction with operation `"receive"` (§4.1) when processing EXECUTE with deliver_to field
- At accept, the handler retains the `deliver_token` and its chain and keeps each link's signature through `system/signature:keep`; `construct_delivery` reads what accept stored, and the retention ends when the delivery is sent or fails (§4.1, §4.4)
- Delivery result carries full inline entity `{type, data, content_hash}` (§4.1)
- Delivery result encoded as inline CBOR, not byte-string wrapped (§4.1)
- Bounds propagation from originating context to delivery (§4.2)
- Standard capability verification on incoming inbox deliveries (§3.2)
- Deliver token grantee validation — delivery peer identity MUST match token grantee
- Inbox handler at `system/inbox` with `receive` operation (§3.1)
- Write-ahead processing: store delivery before continuation advancement (§3.2)
- When EXTENSION-CONTINUATION is installed: delegation to continuation handler's `advance` operation for paths with continuation entities (§3.3)
- When EXTENSION-CONTINUATION is not installed: store delivery in tree (§3.2)
- Backward-compatible storage when no continuation entity exists at inbox path (§3.2)
- Carried admission (§3.2a): the same carried entity delivered twice, by one carrier or two → the second `409 duplicate_request_id`; an `audience` naming another peer → `400 invalid_request`; past `expires_at` → `403 request_expired`; beyond the horizon → `400 invalid_request`; a carried entity signed by anyone but the author → refused; a carried EXECUTE with no `deliver_to` → `400 invalid_request`; a carried EXECUTE refused at dispatch (step 5) → its refusal delivered at `deliver_to` as a `system/inbox/delivery` carrying the status and `code`, and not executed — a carried EXECUTE with no `expires_at` of its own `400 invalid_request`, one past its own `expires_at` `403 request_expired`, a second dispatch of a `once` EXECUTE `409 duplicate_request_id` (v5.13)
- Handler-initiated sub-dispatches with `deliver_to` MUST follow the same async-spawning semantics as wire-entry EXECUTEs with `deliver_to`, regardless of whether the target URI is local or remote (§4.3)

### 9.2 SHOULD Implement

- 202 acknowledgement for async operations (§4.5)
- Retry on delivery failure (§4.4)
- Narrow deliver token scoping (§5.2)
- `no_delegation` on deliver tokens (§5.2)
- UUID-based inbox paths (§3.5)
- `expected_hash` (CAS) on inbox write operations (§3.4)
- Default `operation` to `"receive"` when omitted from `system/delivery-spec`

### 9.3 MAY Implement

- Local dispatch optimization for same-peer deliveries (§4.3)
- Backpressure: reject deliveries above inbox depth threshold (429)
- Push-to-pull model switch for high-volume inboxes

### 9.4 Implementation-Defined

- Retry policy for delivery failure (backoff strategy, maximum retries, queue limits)
- Internal deliver token generation for same-peer chain dispatch
- Continuation entity detection mechanism (tree read vs handler registry check)
- Inbox depth limits for backpressure

---

## 11. Privacy + cross-peer observability

Per `GUIDE-INSPECTABILITY.md` v1.2 §9 #4: write-ahead entities at `system/inbox/*`, `system/inbox/delivery` results, and `system/subscription/notification` params are **capability-controlled** — bodies carry application-defined delivery payloads + identity references. Payloads MAY carry hash references to **sensitive** types (e.g., `deliver_token` referencing `system/capability/token` per ENTITY-CORE-PROTOCOL.md §5); transitive classification applies — the hash reference itself is `capability-controlled` (reveals "a capability of this hash authorizes delivery here") but a hash without the entity is not bearer.

Per §9 #7:
- **Transport-only** for the arrival hop — a `receive` EXECUTE arrives FROM a remote peer per §3.1; the cross-peer hop IS the propagation surface for the arrival event.
- **Local-namespace** for stored write-ahead entities at `system/inbox/*` after arrival. Subscription-based propagation of `system/inbox/*` MUST be refused at the subscription handler unless the caller's scope explicitly enumerates a per-recipient narrower path with operator-class authority (the "secondary inbox aggregator" pattern, application-defined). The default subscription posture for `system/inbox/*` is refusal — a subscription on the broad inbox prefix would let a third party harvest all inbound traffic.

Chain-error markers bound on inbox dispatch failures per §3.6 are themselves **local-namespace** per EXTENSION-CONTINUATION.md §6.5 (the canonical home for chain-error marker locality).

## 10. Durability Contract — extracted

Durability was extracted from this spec into a separate optional extension. See `EXTENSION-DURABILITY.md` (exploratory, optional). The previously-published §10.1–§10.8 content is preserved verbatim in that file. See the v5.9 changelog entry for rationale.

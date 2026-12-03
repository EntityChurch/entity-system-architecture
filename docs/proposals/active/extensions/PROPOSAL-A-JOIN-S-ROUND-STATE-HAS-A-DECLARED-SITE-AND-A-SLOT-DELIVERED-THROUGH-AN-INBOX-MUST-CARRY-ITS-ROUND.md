# PROPOSAL — a join's round state has a declared site, and a slot delivered through an inbox must carry its round

**Status:** DRAFT 1 — 2026-11-25. **§2.1 and §2.2 are for build. §2.3 and §3 are for review, not build**: it states an open design question
and its candidate shapes, and the implementations' measurements decide it.
**Tier:** extension.
**Proposes:** edits to `specs/extensions/EXTENSION-CONTINUATION.md` §2.3 (the join type), §2.5 (`advance-request`),
§3.5 and §3.5a; and, depending on §3's answer, to `specs/extensions/EXTENSION-INBOX.md` §3.2.
**Configuration space:** adds none.
**Rests on:** CONTINUATION §3.5a (the completion policy, the straggler guard), §3.5 (`advance_join_slot`), §2.5
(`advance-request`) · INBOX §3.2 (`receive` builds the advance from a delivery) and §2.1 (`system/inbox/delivery`) ·
core §3.2 (`system/delivery-spec`).

## 1. The problem

§3.5a makes three things normative that the types give no place to:

1. **The slot's round tag.** *"Every slot advance is tagged with the `round_id` it targets"*, and §3.5's guard reads
   `result.targeted_round`. **`advance-request` carries only `result` and `status`.** Every implementation reads a
   `round_id` from the advance's params anyway, so they agree on a field the type block does not declare.
2. **The round's start.** *"Each round has a wall budget, armed when the round opens."* The sweep must compare that
   instant with the clock on every continuation operation, across restarts, so it is durable state. No site is named.
   Implementations store it on the join entity under two different names (`round_started_ms`, `round_started_at_ms`),
   and one also keeps a per-slot status map (`received_status`) that no type declares.
3. ⚠ **A slot delivered through an inbox carries no round at all.** INBOX §3.2 builds the advance from a
   `system/inbox/delivery` with `result` and `status` only, and the delivery itself carries `original_request_id`,
   `status` and `result`. **Delivery is how slots normally arrive** (*results arrive at `{join_path}/{slot_name}`*,
   §2.3). So the straggler guard that §3.5a makes a MUST can fire only for a caller that advances the join directly.
   On the normal road, a straggler from an abandoned round lands in the next round, which is exactly what §3.5a
   exists to prevent: *a round stitched from two generations, producing a boundary hash that is wrong yet
   deterministic-looking*.

**Item 3 is the defect. Items 1 and 2, and the per-slot status of §2.3, are missing sites: a MUST that names a value
must name where it lives.**
Fixing item 1 alone does not touch item 3.

## 2. The change — for build

**2.1 `advance-request` gains `round_id`.**

```
system/continuation/advance-request := {
  fields: {
    result:   {type_ref: "primitive/any", optional: true}
    status:   {type_ref: "primitive/uint", optional: true}
    round_id: {type_ref: "primitive/uint", optional: true}   ; the round this slot targets (§3.5a)
  }
}
```

§3.5's `result.targeted_round` reads `params.round_id`. A slot advance without `round_id` at a join that carries one
is admitted to the current round, as today. **That is the gap §3 closes, and this field does not close it.**

**2.2 The round's start is declared on the join.**

```
    round_started_ms: {type_ref: "primitive/uint", optional: true}
                      ; ms timestamp at which the current round opened (§3.5a). Present exactly when
                      ; completion_deadline_ms is; set at install and at every reset/fire.
```

The sweep reaps a round when `now ≥ round_started_ms + completion_deadline_ms` with `received ⊊ expected`.
**The name follows the existing `*_ms` fields on this type.** Whether it should instead read `*_at_ms` is a naming
question for `STYLE-NAMING-CONVENTIONS`, decided before build.

**2.3 Per-slot status: a site is owed, and two readings are built.** §3.5a's *delivered-error slots* rule says *"the
`received` map MUST **preserve each slot's status**"*, and that a target requiring all-good slots *"MUST reject on
any error slot"*. `received` holds results only, so no field carries the status, and the rule is built two ways:

- **a sparse map on the join** (`received_status`, slot → status, present only for a non-2xx slot), which is two
  implementations' reading;
- **a `join_error_slot` marker bound when the slot is received**, with nothing kept on the join, which is the third's.

**The rule fixes what the site must do: the target reads the status when the join fires, because that is when it
must reject.** A marker in the `lost` sink is observable, but the target is never handed it. A map on the join reaches
the target only if the fired params carry it. **The proposal pins one site, decided by that requirement, in the
review round.** The leaning is the sparse map, carried in the fired params only when non-empty, so an all-good round's
bytes are unchanged. *Attack it if the target can read the status any other way.*

## 3. The open question — for review, not build: how does a delivered slot carry its round?

Any answer needs one of two things. **Either the party that dispatches the slot's work knows the round, or the join
learns which request answers which round.** Three shapes, each resting on something that exists:

| | shape | rests on | what it costs |
|---|---|---|---|
| **R1** | **the round is in the address.** A round's slots deliver to an address that names the round, and a delivery to a past round's address is a straggler | the tree's addressing (§2.3: a slot *is* a path) and §3.6a's one-path token | the slot's address changes every round, so the dispatcher must know the round. `slot_name = last_segment(path)` needs a defined shape for the round segment |
| **R2** | **the join correlates by request id.** The round's opener records which `request_id`s it dispatched for the round; INBOX passes the delivery's `original_request_id` into the advance; an id outside the current round is a straggler | `original_request_id`, already signed into every delivery (INBOX §2.1) | the opener has to be the dispatcher, or learn the ids. One `advance-request` field (`request_id`) and one INBOX §3.2 line |
| **R3** | **the dispatcher tags, and the delivery echoes.** `delivery-spec` gains an opaque tag that the delivery carries back, and INBOX copies it into `round_id` | nothing existing: two new fields, one of them in core | a general correlation mechanism added to core in order to fix one extension's guard |

**The leaning, stated so it can be attacked:** R2 or R1. Both rest on existing state. R3 adds a core field for an
extension's need, and the core's design contract argues against it. **Between R1 and R2 the deciding fact is who
dispatches a round's slots in practice:** if the round's opener does (a fan-out the join's own host runs), R2 costs
nothing new. If many independent parties do, only R1 lets each of them carry the round without reaching back to the
join.

**What the implementations are asked for:** build the guard on the road you have, and report who dispatches the
slots in your tests and in your applications. That fact decides §3. **Nothing here asks a seat to hold off building.**

## 4. The checks this moves

| row | today | under §2 |
|---|---|---|
| a direct advance with `round_id` of a past round, at a join with completion policy | dropped `stale_round` (field undeclared) | **unchanged**, field declared |
| a join with `completion_deadline_ms` reloaded after restart, deadline passed | reaped, from an undeclared field | reaped from `round_started_ms` |
| ⚠ **a slot delivered through an inbox after its round was abandoned** | **admitted to the next round** | **unchanged under §2.** §3 decides it |

## 5. Review — the eight questions

1. **Rules added and removed.** §2.1 and §2.2 declare sites for values §3.5a already requires. That adds a type field
   each and reverses nothing. §2.3 will declare one more. §3 adds no rule yet.
2. **Remove-one.** Without §2.1, a check set cannot drive the guard by type. Without §2.2, the sweep's input has two
   names.
3. **Derivation.** §2 uses the existing type system. §3's R1 and R2 are derived from existing addressing and existing
   ids.
4. **Defect first.** Item 3 is shown in text (INBOX §3.2, §2.1; CONTINUATION §3.5a).
5. **Ledger.** +2 type fields, +1 sentence; §2.3 pins one more site in review. §3 is open.
6. **Reduction.** None found that removes a rule. Searched: CONTINUATION, INBOX, CLOCK §2.8 (*tick.sequence* is the deferred
   tick-driven binding, §3.5a, not built), the design register, and the active proposals on joins. None was found
   carrying a round through a delivery.
7. **Band and regime.** §2 is Band A (state a rule requires). §3 has real degrees of freedom, so it is measured before
   it is ruled.
8. **Rests on** `advance` and `receive` (CONTINUATION, INBOX), the parameters `round_id` and `original_request_id`,
   and no new grant. Every term belongs to CONTINUATION or INBOX.

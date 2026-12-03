# PROPOSAL — a forward step's own failure reaches its `on_error`, and a marker binds only when nothing handles it

**Status:** DRAFT 2 — 2026-11-25 (DRAFT 1 the same day). For build. It folds when two implementations have built it and a check drives rows
1–4 of §5, each with a mutation that turns it red. **DRAFT 2** takes what the first three builds found. It changes no
rule for a forward step: the delivery's type is part of what row 1 asserts (§5); an `on_error` written only to silence a
marker now receives deliveries (*What does change for an existing graph*); the delivery's authority is the step's
`dispatch_capability` and nothing else, and an `on_error` delivery that is answered ≥ 400 has failed (§4). **It widens
the rule to a join's terminal dispatch (§2a)**, which the text left with no surface at all. **Build state:** two implementations have built it, and row 1 is driven
on the wire at both. Rows 2 and 3 are unit rows at one of them and are not yet on the wire. A third has built rows 1–4 at unit level.
Rows 6–8 are new in DRAFT 2 and built nowhere on the wire.
**Tier:** extension.
**Proposes:** `specs/extensions/EXTENSION-CONTINUATION.md` 1.32 → 1.33: §3.4's forward path (pseudocode and the v1.10
*Forward-dispatch outcome classification* paragraph), the *bind obligation* paragraph, §3.5's terminal dispatch
(DRAFT 2, §2a), and the two §8.1 rows that restate them.
**Configuration space:** adds none.
**Rests on:** CONTINUATION §3.4 — the inbound error path (`is_error` with `on_error`), the permanent-failure route to
`on_error`, the v1.10 classification (a delivered non-2xx is a completed dispatch: decrement, `{advanced: true}`), the
handled-loop MUST and its fix (*"give the loop an `on_error` that re-arms it"*), the A.1 marker (`on_error` dispatch
failed) and the v1.13 marker (no `on_error`, forward non-2xx) · CONTINUATION §3.9 (chain depth bounds error routing) ·
core §6.8 (a sub-dispatch runs on the dispatching authority, here `dispatch_capability`). **It adds no type, field, code
or marker.** It moves one delivery onto a road §3.4 already has.

## 1. The problem

A forward continuation **with** `on_error`, whose own forward dispatch is delivered and answered non-2xx (a `403` from
the target, say), gets **neither** an `on_error` dispatch **nor** a marker:

- `on_error` is dispatched on an **inbound** error (`is_error`), and on a **permanent dispatch failure**
  (`dispatch_result.error.permanent`). A delivered non-2xx is neither: v1.10 classes it a completed dispatch.
- The v1.13 marker is bound only when the step has **no** `on_error`.

So the text reads *has `on_error`* as *handled*, and nothing handles it. The failure has no observable surface at all,
which is the one outcome §3.4's markers exist to prevent.

**It also makes §3.4's own prescription inoperative.** The handled-loop MUST tells a retry loop to *"give the loop an
`on_error` that re-arms it"*. A loop whose forward step fails non-2xx never reaches that `on_error`, so it cannot re-arm.
It falls silent instead.

## 2. The rule

> **A forward step's own failure reaches its `on_error` `[MUST]`.** When a forward dispatch is delivered and answered
> with a handler-level status ≥ 400, and the continuation carries `on_error`, the engine dispatches `on_error` with that
> status and result, best-effort, exactly as it does for a permanent dispatch failure. The v1.10 classification is
> unchanged: `remaining_executions` is decremented, and the step returns `{advanced: true}`.
>
> **A forward failure is observed once.** It reaches `on_error` when the step has one; a marker is bound when it has
> none (v1.13), or when the `on_error` dispatch itself fails (A.1). Never both, and never neither.

**What does not change.** A transient dispatch failure still suspends. A permanent one still routes to `on_error` and
is not decremented. An inbound error with `on_error` is still routed without forwarding. The no-`on_error` marker, the
A.1 marker and the merge-mode marker are bound exactly as today. The handled-loop MUST stands, and is now satisfiable.

**What does change for an existing graph.** Before this rule, an `on_error` set on a forward step was never dispatched
for that step's own non-2xx, so a graph could name one only to stop the v1.13 marker. **That `on_error` now receives a
delivery on every such failure.** If it names an operation that acts on receipt, for instance an `advance` of a retry
loop that is meant to wait before it redials, the loop now acts at once and skips its wait. Such a graph names an
operation that re-arms the paced retry, which is what the handled-loop MUST prescribes.

## 2a. A join's terminal dispatch is a step's own dispatch (DRAFT 2)

§3.5 dispatches a join when its slots are filled. On `dispatch_result.error` it suspends (transient) or returns the
error (permanent). It never reads the join's `on_error`, which the join type carries (§2.3), and the v1.10
classification, the v1.13 marker and this proposal's rule all say *forward*. **So a join whose terminal target answers
`403` gets no delivery and no marker, with or without `on_error`.** That is §1's failure again, one section over.

> **A join's terminal dispatch is observed as a forward step's own dispatch is `[MUST]`.** Its outcome is classified by
> v1.10: a delivered handler-level non-2xx is a completed dispatch. A permanent dispatch failure, or a delivered
> non-2xx, reaches the join's `on_error` when it has one, and binds the v1.13 marker when it has none; a failed
> `on_error` dispatch binds A.1. A transient failure still suspends. The round's own lifecycle after the dispatch is
> unchanged.

*Why one rule and not two:* §3.4's markers are a backstop for a failure nothing handles, and *which continuation type
dispatched* is not part of that fact. A rule that names one type leaves the other with no surface.

## 3. Why this rule, and not the other two

Three readings were put by one reference kernel, which built two of them:

| | rule | verdict |
|---|---|---|
| **(a)** | a forward non-2xx is delivered to `on_error` | **this proposal** |
| (b) | the marker is bound whether or not `on_error` is set | contradicts the handled-loop MUST: a retry loop mints a marker per expected failure again, the defect v1.13's MUST was written against. Measured: building it put one marker per failed redial in a reconnect loop |
| (c) | keep the text: `on_error` is a marker opt-out | leaves a failure with no surface, and makes the prescribed fix for retry loops impossible to apply |

**From the invariant, not the count.** §3.4's markers are a backstop for a failure *nothing handles*. Under (c), the
only party that can handle the failure, the author's `on_error`, is never told. Under (b), a handled failure is also
reported as unhandled. (a) is the only rule under which *handled* means *the handler ran*.

**It is also the rule §3.4 already applies one branch over.** A permanent dispatch failure routes to `on_error`. A
`403` from the target is the same fact for the author, *the step did not do what it was installed to do*, reached by a
different road. Two roads to one fact with two answers is the divergence v1.10 was written to remove.

## 4. Authority, loops and exposure

- **Authority.** The `on_error` dispatch uses the same mechanics as every continuation dispatch: the same resource
  resolution and the same `dispatch_capability` (§3.4's error-path comment). Nothing new is authorized. **The delivery
  runs under the step's `dispatch_capability` and nothing else `[MUST]` (DRAFT 2).** Delivering it under the
  continuation handler's own grant, which reaches every inbox on the peer, lets an installer name any local inbox as
  `on_error` and have the peer's authority write into it, and an inbox delivery advances whatever waits at that path.
  That is the confused deputy core §6.8 forbids, and §3.6a closes the same road for `deliver_to`. An `on_error` the
  `dispatch_capability` does not cover receives nothing, and its failure binds A.1.
- **What counts as a failed `on_error` dispatch (DRAFT 2).** It was not delivered, or it was delivered and answered
  ≥ 400. Either binds A.1. Counting only a delivery failure leaves a sink that answers `404` neither delivered to nor
  marked, which is *never neither* broken.
- **Loops.** The forward path runs only when there was no inbound error routed to `on_error`, so this delivery never
  follows an inbound-error delivery for the same step: §3.4's *only route when the original delivery was not itself an
  error* holds by construction. An `on_error` target that is itself a continuation receives an inbound error and follows
  its own `on_error`, or binds its own marker. Chain depth (§3.9) bounds any chain of them, as it does today.
- **What the sink learns.** The `on_error` delivery carries the target's status and result. That response answers a
  request made under `dispatch_capability`, the installer's authority, and is delivered to a sink the installer named,
  as `deliver_to` receives a success. No party learns a response to a request it could not have made.
- **The sentence it amends.** v1.10's *"the dispatched response is not threaded back (in the success path either)"*
  means the response is not returned to the continuation's caller. It still is not. A non-2xx response is now
  delivered to `on_error`, which is a dispatch, not a return.

## 5. What a check set must drive — requirements, not vectors

1. A step with `on_error` whose forward target answers `403`: `on_error` receives one delivery carrying `status: 403`
   and the target's `result`; no marker is bound under `chain-errors/lost/`; `remaining_executions` is decremented.
   **The row asserts the delivery's type**, `system/inbox/delivery`, as well as its status. A receiver reads the status
   only from that typed entity, so a bare result delivered in its place reads as a success at an inbox sink, and a
   continuation waiting there advances as if the step had succeeded.
2. The same, with an `on_error` whose own dispatch fails: one A.1 marker (`on_error_dispatch_failed`), and no
   `capability_denied` marker.
3. A retry loop whose `on_error` re-arms it, against a target that refuses `N` times: `N` `on_error` deliveries and zero
   markers.
4. Control: the same step with no `on_error` binds the v1.13 marker under `{result.data.code}`, as today.
5. Controls, unchanged: an inbound error with `on_error` is routed and not forwarded; a permanent dispatch failure with
   `on_error` is routed and not decremented.
6. **Authority (DRAFT 2).** A step whose `on_error` names a local inbox its `dispatch_capability` does not cover, with
   a forward target that answers `403`: nothing lands at that inbox, and one A.1 marker is bound. Control: the same
   step with a covered sink receives the delivery.
7. **An answered failure is a failure (DRAFT 2).** A step whose `on_error` sink answers `404`: one A.1 marker.
8. **The join (DRAFT 2, §2a).** A join whose terminal target answers `403`: with `on_error`, one delivery and no
   marker; without it, the v1.13 marker. Row 8 with nothing observed is what the text says today.

Row 1 with the `on_error` delivery deleted is what the text says today; row 3 with markers expected is reading (b);
row 6 with the handler's own grant restored is the confused deputy. Each mutation must turn its row red.

## 6. Proposed text

**§3.4, the forward path pseudocode.** After the `dispatch_result.error` branch and before *"Lifecycle — only on
successful dispatch"*, insert:

```
  ; A delivered handler-level non-2xx (v1.10: a completed dispatch). It
  ; reaches the step's on_error, best-effort, as a permanent failure does;
  ; the marker binds only when nothing handles it (v1.13, A.1). (v1.33)
  if dispatch_result.status >= 400:
    if continuation.data.on_error != null:
      error_delivery_spec = continuation.data.on_error
      dispatch({
        uri:       error_delivery_spec.uri
        operation: error_delivery_spec.operation or "receive"
        resource:  {targets: [error_delivery_spec.uri]}
        params:    {
          type: "system/inbox/delivery"
          data: {original_request_id: context.request_id, status: dispatch_result.status, result: dispatch_result.result}
        }
      })                                  ; if this dispatch fails: the A.1 marker
    else:
      bind_lost_marker(reason: dispatch_result.result.data.code)   ; v1.13
  ; falls through: decrement, {advanced: true} (v1.10)
```

**§3.4, the v1.10 classification paragraph.** Replace *"and the dispatched response is not threaded back (in the
success path either)"* with *"and the dispatched response is not returned to the continuation's caller, in either path;
a non-2xx response is delivered to the step's `on_error` when it has one (v1.33)"*.

**§3.4, the bind obligation.** After *"The marker is a backstop, not a log."* add: *"A forward step's own non-2xx
reaches its `on_error` `[MUST]` (v1.33), so a loop that has one is told of every failure, and a marker is bound only
when the step has none or the `on_error` dispatch fails. A forward failure is observed once: never by both, never by
neither."*

**§8.1.** In *"Lost-error markers are `MUST`-bind for all three §3.4 cases"*, after *"no-`on_error` forward non-2xx"*
add *"(a forward non-2xx at a step **with** `on_error` is delivered to it instead, v1.33)"*. Add a row: *"A forward
step's own non-2xx is delivered to its `on_error`, best-effort, decremented and advanced (§3.4, v1.33)."*

**§3.5, the terminal dispatch (DRAFT 2).** Replace the join's *"Handle dispatch result"* block with the forward path's
classification: a transient `dispatch_result.error` suspends as today; a permanent one, or a delivered
`dispatch_result.status >= 400`, dispatches the join's `on_error` under its `dispatch_capability` when it has one, and
binds the v1.13 marker when it has none; a failed `on_error` dispatch binds A.1. Add to §3.5's prose: *"A join's
terminal dispatch is observed as a forward step's own dispatch is (§3.4, v1.33)."*

**§3.4, the error-path comment (DRAFT 2).** *"the same dispatch_capability"* becomes *"under the step's
`dispatch_capability` and nothing else `[MUST]`; never the continuation handler's own grant (§6.8). A delivery not
made, or answered ≥ 400, is a failed `on_error` dispatch and binds A.1."*

**Version.** 1.32 → 1.33.

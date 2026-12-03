# EXTENSION-ONCE — Normative Specification

**Version**: 0.1
**Status**: Draft
**Kind**: normative-spec
**Authority**: binding
**Depends**: ENTITY-CORE-PROTOCOL.md (0.8.3.40+)
**Related**: EXTENSION-INBOX.md — its carried admission (§3.2a) is at-most-once for a request deposited in an inbox,
keyed on the carried entity's bytes. This extension is at-most-once for any request, keyed on its author's intent.

**The dependency contract** (per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3). Every entry below is derived from this
document's own sections, cited beside it.

**Used by (informative):** none. **Nothing in the corpus depends on this extension, and no profile requires it.** It
records a complete design for at-most-once execution so that a deployment that needs it starts from an analysed rule.
A peer that does not install it is conformant to everything else.

**Owned namespaces:**
- `system/once/` **(closed)** — `system/once/offer` (§2.2) and the params/result pair of `execute` (§2.1, §2.3).

**Owned `properties.kind` values:** none.

**Owned handler ops** — handler at pattern `system/once`, index entry at `system/handler/system/once`, grant at
`system/capability/grants/system/once` (§3):
- `system/once:execute` — run one signed request at most once (§4).

**Extension points exposed:** none.

**Extension points consumed:** the core's verification of a carried request (ENTITY-CORE-PROTOCOL.md §4.2a, §5.2)
and its dispatch chain (§6.5), as `EXTENSION-INBOX` §3.2a consumes them.

---

> **Path notation.** Paths in this document use peer-relative notation (without leading `/{peer_id}/`). All
> peer-relative paths resolve to the local peer's namespace. See ENTITY-CORE-PROTOCOL.md §1.4 for the path model.

## 1. Overview

### 1.1 What this provides

**A request handed to `system/once:execute` runs at most once at this peer before its `expires_at` plus `S`, or is
refused.** This holds however the request arrives: on its author's own session, carried by another party, or resent
after a lost connection.

### 1.2 Why it is an extension

The core keeps no record of requests (ENTITY-CORE-PROTOCOL.md §4.2a). Within its `expires_at` a request may be
presented again at its `audience`, and an operation whose repetition matters is written to be idempotent. **That is
the floor, and for most operations it is enough.** At-most-once costs a peer state per request, a bound on that
state, a rule for restarts and a dependency on its clock. Only a deployment that needs it should pay for it.

**It fails closed without any core support.** The author sends the request to this extension's handler, never as a
flag on the request itself. A peer that does not install this extension has no handler at `system/once`, and refuses
**`404 handler_not_found`** (ENTITY-CORE-PROTOCOL.md §6.5) before the request runs. A flag on the request would be an
unknown member to such a peer, ignored (§2.10), and the request would run with no guarantee.

### 1.3 What this does NOT provide

- **Exactly-once.** A request admitted and then failed in its handler stays recorded (§4.3).
- **At-most-once across several instances of one identity** that do not share the record.
- **At-most-once for a request not sent through `system/once:execute`.** The same request sent directly is an ordinary
  request.
- **Correct lifetimes under a wrong clock.** Records are kept until `expires_at` plus `S` on this peer's clock, and
  §4.5 states what a restart may and may not assume about it.

## 2. Type Definitions

### 2.1 Params

```
system/once/request := {
  fields: {
    request: {type_ref: "system/hash"}   ; the author's EXECUTE, in `included`
  }
}
```

The EXECUTE named by `request` is the **inner request**. It is signed by its `author` and carries its own `capability`,
`audience` and `expires_at`, as any authored request does (ENTITY-CORE-PROTOCOL.md §3.2).

### 2.2 The offer

```
system/once/offer := {
  fields: {
    max_ms:       {type_ref: "primitive/uint"}                  ; longest lifetime accepted, ms
    record_bound: {type_ref: "primitive/uint", optional: true}  ; records held at most; absent: undeclared
  }
}
```

Bound at `system/once/offer` and readable as any tree entity. **An author reads it to learn the longest `expires_at`
this peer accepts.** Its absence means the extension is not installed, and §1.2's `404` follows.

### 2.3 Result

The result of `execute` is the inner request's `EXECUTE_RESPONSE` (ENTITY-CORE-PROTOCOL.md §3.3), in `included`. Its
`request` names the inner request, and its signature is this peer's. **The author verifies it as the response to its
own request**, whoever carried it.

## 3. Handler

```
system/handler := {
  pattern:    "system/once"
  name:       "once"
  operations: ["execute"]
}
```

`execute` is authorized like any operation: the caller's capability must cover `system/once`, operation `execute`.
**That authority admits the inner request to the record and nothing else.** The inner request runs under its own
`capability`, never under the caller's (ENTITY-CORE-PROTOCOL.md §4.2a).

## 4. Algorithms

### 4.1 `execute`

Given a `system/once/request`:

1. **Structure.** The inner request has no `author`, no `expires_at`, or an `audience` other than `local_peer_id`:
   **`400 invalid_request`**. Its `expires_at` later than now plus the offer's `max_ms`: **`400 invalid_request`**.
2. **Verify the inner request as the core verifies a carried request**: every step of ENTITY-CORE-PROTOCOL.md §5.2's
   `verify_request` order, its own signature, its own `expires_at` and its own capability chain. A refusal is
   returned as the inner request's response (§2.3), and **nothing is recorded**.
3. **Check and insert `(author, request_id)`, as one atomic step across every session.** Already recorded:
   **`409 duplicate_request_id`**, and the inner request is not dispatched. The record full: **`503 once_record_full`**.
   In a quiet period (§4.5): **`503 once_record_full`**.
4. **Dispatch the inner request as its author's**, through the core's dispatch chain (ENTITY-CORE-PROTOCOL.md §6.5).
   Its response, success or refusal, is the result (§2.3).

**The record is in place before the inner request is dispatched.** A second `execute` of the same
`(author, request_id)` that arrives while the first is running is refused `409`.

### 4.2 The record

**`(author, request_id)` is kept until the inner request's `expires_at` plus `S`** (ENTITY-CORE-PROTOCOL.md §5.5).
After that the inner request is refused as expired at step 2, so no record is needed.

**`request_id` is load-bearing here.** An author chooses it unique among its own requests within their lifetimes, and
unpredictable, so that no other party can fill the author's key before the author uses it.

### 4.3 The record is admission, not outcome

A request admitted at step 3 stays recorded whatever its dispatch returns. **A refusal at step 4** — no handler, no
permission, no such operation — **is an outcome like any other, and the record stands.** `409` therefore means *"an
earlier `execute` of this key was admitted"*, never *"it succeeded"*. An author that needs the result of the first
attempt reads it from the operation's own state, not from the record.

### 4.4 Bounds

**Full means refuse, never evict.** Evicting a live record reopens the replay it was written to stop. A peer bounds
its records, and MAY bound them per author, so that one author cannot fill the record for every other.

### 4.5 Across a restart

**One of two `[MUST]`.**

- **Either every record the peer admitted survives the restart**, or
- **the peer refuses every `execute` `503 once_record_full` for a quiet period after it starts.** The period is
  `(1 + ρ)(L + 3S)`, measured on a clock that does not step, where:
  - **`L` is the largest `max_ms` the peer has ever declared.** It is configuration the peer keeps in its own store,
    never a record and never a file outside the store. The declaration of the run that ended is not enough: a run
    that lowered `max_ms` and then restarted again would compute a period too short for records the earlier run
    admitted.
  - **`3S` covers the wall clock.** A record admitted when this peer's clock read up to `S` fast, and judged after a
    restart when it reads up to `S` slow, expired up to `2S` later than the reading suggests; one more `S` covers
    expiry itself.
  - **`ρ` is the most the measuring clock can run fast**, as a fraction. A clock that runs fast ends the period early
    by `ρ(L + 3S)`; one that runs slow only lengthens it. `ρ` is the peer's own bound and has no wire form.

**A peer whose wall clock can be off by more than `S` across a restart takes the first branch `[MUST]`.** A quiet
period covers a bounded movement of the clock and nothing more.

### 4.6 What the author does

**After a lost connection, or a refusal that says the request was not admitted** (`503 once_record_full`, a
`503 session_closing`): resend **the same inner request**, or the same intent re-signed under **the same
`request_id` and the same `expires_at`**. `409 duplicate_request_id` means an earlier one was admitted; any other
answer is the first admission's.

**A resend never carries a later `expires_at`.** The record lapses at the first deadline, so a resend with a new one,
after that deadline, finds no record and runs again. After `expires_at` plus `S` the resend is refused as expired, and
the author learns the outcome from the operation.

## 5. Constants

| `code` | `status` | Trigger |
|---|---|---|
| `invalid_request` | 400 | §4.1 step 1 |
| `duplicate_request_id` | 409 | `(author, request_id)` already recorded (§4.1 step 3) |
| `once_record_full` | 503 | the record at its bound (§4.4), or a quiet period (§4.5) |

`409 duplicate_request_id` means what it means in `EXTENSION-INBOX` §3.2a: *already admitted here*. Each extension
emits it for its own record (ENTITY-CORE-PROTOCOL.md §3.3, per-component scoping).

## 6. Security considerations

**The property.** A request admitted through `system/once:execute` executes at most once at its `audience` before its
`expires_at` plus `S`, or is refused. It holds against a party that presents the request again (a replay, a carrier,
a resend), and against the peer's own restart within §4.5's clock bound.

**It does not hold** across instances of one identity that do not share the record, or under a clock that moves by
more than `S` across a restart at a peer that took the second branch (§1.3).

**The caller's authority is never lent.** A carrier that holds `system/once` authority admits a request to the
record; it does not authorize the request (§3).

## 7. Conformance

**Requirement id prefix:** `ONCE`

### 7.1 Requirements

| id | Requirement | Level | § |
|---|---|---|---|
| `ONCE-R1` | Refuse an inner request with no `author` or no `expires_at` `400 invalid_request` | MUST | §4.1 |
| `ONCE-R2` | Refuse an inner request whose `audience` is not this peer `400 invalid_request` | MUST | §4.1 |
| `ONCE-R3` | Refuse an inner request whose `expires_at` exceeds now plus `max_ms` `400 invalid_request` | MUST | §4.1 |
| `ONCE-R4` | Verify the inner request as a carried request, under its own capability | MUST | §4.1, §3 |
| `ONCE-R5` | Record nothing for an inner request refused at verification | MUST NOT | §4.1 |
| `ONCE-R6` | Check and insert `(author, request_id)` atomically across every session, before dispatch | MUST | §4.1 |
| `ONCE-R7` | Refuse a recorded `(author, request_id)` `409 duplicate_request_id`, without dispatching it | MUST | §4.1 |
| `ONCE-R8` | Keep each record until its `expires_at` plus `S` | MUST | §4.2 |
| `ONCE-R9` | Evict a live record | MUST NOT | §4.4 |
| `ONCE-R10` | At the record bound, refuse `503 once_record_full` | MUST | §4.4 |
| `ONCE-R11` | Across a restart, keep every admitted record or refuse through §4.5's quiet period | MUST | §4.5 |
| `ONCE-R12` | Take the first branch when the wall clock can be off by more than `S` across a restart | MUST | §4.5 |
| `ONCE-R13` | Bind `system/once/offer` while the extension is installed | MUST | §2.2 |
| `ONCE-R14` | Return the inner request's response, signed by this peer, as the result | MUST | §2.3 |

### 7.2 Types Installed

`system/once/request` · `system/once/offer`.

### 7.3 Handler Registered

`system/once`, operation `execute` (§3).

**Not yet exercised.** No check set drives these requirements.

## 8. Document History

- **v0.1:** written from the at-most-once rule `ENTITY-CORE-PROTOCOL` carried through 0.8.3.39, restated as a handler so that a peer without it refuses before the request runs, and with its restart rule carrying the bound on the declared ceiling and the measuring clock's rate.

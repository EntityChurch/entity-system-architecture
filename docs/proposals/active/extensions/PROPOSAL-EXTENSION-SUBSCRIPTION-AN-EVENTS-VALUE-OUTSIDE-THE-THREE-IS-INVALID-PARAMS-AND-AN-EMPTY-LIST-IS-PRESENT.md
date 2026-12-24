# PROPOSAL — `EXTENSION-SUBSCRIPTION`: an `events` value outside §9.1's three is `400 invalid_params`, and an empty `events` is a present value

**Status:** DRAFT 1 — 2026-12-21. **Folds as `EXTENSION-SUBSCRIPTION` 3.25 when `SUB-EVENTS-1` runs red under its
mutation at two kernels.** Nothing here is new law. The core already decides both inputs, and this extension's text
says otherwise in one pseudocode line and one comment.

## 1. The input, and what each kernel does with it

`subscribe` takes `events`, an array of strings (§2.3). §9.1 names three event types: `created`,
`updated`, `deleted`. The engine fires a subscription for a change when the change's type is in `events` (§4.2).

- **A value outside the three** (`"modified"`, `"put"`, a typo). All three kernels accept it, store it and never fire
  for it. The subscriber is told it subscribed, and no peer will ever deliver what it asked for. Both SDKs that guard
  the call refuse it before sending, so the wire is the only place it gets through.
- **An empty array.** §4's pseudocode reads `events = params.events or ["created", "updated", "deleted"]`, which
  treats `[]` as absent, and all three kernels do the same. The request type's comment says the default applies *"if
  events is absent"*.

## 2. What the core already says

`ENTITY-CORE-PROTOCOL` §1.3, on the fields of an entity's `data`:

- *"A zero value — `0`, the empty string, an empty array or map, `false` — is a present value `[MUST]`: it is never read
  as absent, and a default stated for an absent field does not apply to it."*
- *"A field whose definition enumerates its values, given a value outside that set (the empty string included), holds a
  value the field does not define `[MUST]`: in a request's `params` it is `400 invalid_params` (§5.2, the handler's to
  judge)."*

`events` is such a field, because §9.1 enumerates its values. So the core answers the first input `400
invalid_params`, and it forbids reading the second as absent. §4's `or` contradicts the second rule.

**Why refuse rather than ignore.** MUST-ignore is for something a receiver can skip and still do what it was asked.
Here, the unknown value *is* the request. A subscription is a promise to deliver, and accepting a name the peer cannot
deliver makes a promise nothing on either side will ever report as broken. That is the silent cross-peer failure §2.3
already closes for `include_payload`. A newer client asking an older peer for an event type the older peer lacks is
told so at `subscribe`. It does not hold a subscription that never fires.

## 3. The change

### 3.1 Every value of `events` is one of §9.1's `[MUST]`

`subscribe` refuses a request whose `events` holds any value that is not one of §9.1's three, with `400
invalid_params`, and creates nothing. The request is refused whole. A list that mixes known and unknown values is
refused, because accepting the known part would leave the unknown part as the same silent failure.

### 3.2 An empty `events` names no event, and is refused `[MUST]`

`[]` is present (core §1.3), so the default does not apply to it. Read literally, it is a subscription to no change:
one that can never fire, the same broken promise as §3.1. `subscribe` refuses it with `400 invalid_params`. Only an
**absent** `events` takes the default of all three.

### 3.3 Text

- §2.3, the request type's comment: *"If events is absent, defaults to [...]"* gains *"An empty array is present and is
  refused (§3.1 step 4a)."*
- §3.1's `subscribe` pseudocode, before step 4:

  ```
  ; 4a. events: absent takes the default; present must name §9.1's values (core §1.3)
  if params.events is absent:
    events = ["created", "updated", "deleted"]
  else:
    if params.events is empty: return error(400, "invalid_params", "events names no event type")
    for e in params.events:
      if e not in EVENT_TYPES:  ; §9.1
        return error(400, "invalid_params", "unknown event type: " + e)
    events = params.events
  ```

  and step 4's `events = params.events or [...]` is removed.
- §11.1, MUST implement: *"`events` validated against §9.1; an absent `events` defaults to all three (§3.1)."*

### 3.4 Row

**`SUB-EVENTS-1`** `subscribe` with `events: ["created", "modified"]` answers `400 invalid_params` and creates no
subscription entity. `events: []` answers the same. *Control:* `events` absent creates a subscription that fires on a
`created`, an `updated` and a `deleted` change. **Mutation:** the handler stores `events` unvalidated (the first two
arms answer `200`).

## 4. Rests on

Core §1.3 (a zero value is present; an enumerated field's undefined value is `400 invalid_params` in `params`), core §3.3
(`invalid_params` is enumerated), core §5.2 (the handler judges its own `params`), and this extension's §9.1 and §4.2.
**No operation, field, type or code is added.** One pseudocode step states what the core already requires.

## 5. Not in this proposal

- **New event types.** Adding one is a revision of §9.1. Under §3.1 an older peer refuses it, which is the intended
  answer.
- **The SDK errors.** The rust SDK's `invalid_event_type` and the py SDK's `invalid_events` are local errors that no
  specification defines. A caller that reaches the wire gets `invalid_params`.

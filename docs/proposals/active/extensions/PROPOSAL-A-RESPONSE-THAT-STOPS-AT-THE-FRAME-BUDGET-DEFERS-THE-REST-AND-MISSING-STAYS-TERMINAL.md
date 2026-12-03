# PROPOSAL — a response that stops at the frame budget defers the rest, and `missing` stays terminal

**Status:** DRAFT 3 — 2026-11-27 (DRAFT 2 2026-11-26, DRAFT 1 the same day; §8 and §9 list what each review changed). **A prototype specification: build against it, and it is refined by amendment as
implementations build.** It folds once two implementations each serve a `fetch-entities` and a content `get-request`
whose ideal response exceeds the connection's frame budget, and each one's caller completes the transfer from the
other by re-asking only for what was deferred.

**Target:** `EXTENSION-CONTENT` §4.2, §6.2 (the frame-budget paragraph, the result type, the partial-sync sidecar),
§7.4 · `EXTENSION-REVISION` §4.4.7 and the `system/revision/fetch-entities-result` type. Each takes its next revision
at the fold.

**Tier:** `extensions/`.

**Configuration space:** no change. The frame budget is already the connection's (`EXTENSION-CONTENT` §6.2, core §1.6
and §4.10 (a)). Nothing here picks a number. Which end's number it is, and how the other end reads it, is core
`PROPOSAL-POST-0.8.3.38-C-A-RECEIVER-DECLARES-ITS-FRAME-MAXIMUM-AND-A-SENDER-READS-IT`.

**Term:** deferred — a requested hash the responder can serve and did not include because the response reached the
connection's frame budget; the caller asks for it again.

---

## §1 The defect: one list carries two answers with opposite remedies

`EXTENSION-CONTENT` §4.2 and §6.2 say a response that would exceed the frame budget includes what fits and **moves the
remainder to `missing`**, and *"the requester retries with the missing hashes."* The same section's partial-sync
sidecar then says a hash in `missing` and not in `pending` is **terminal** (`404 blob_not_found`), and that with
`pending` absent *"caller treats all `missing` as terminal."* A responder that spills and does not advertise sync
state therefore tells its caller that content it holds will never arrive. Two rules in one section contradict each
other, and a caller cannot obey both.

`EXTENSION-REVISION` §4.4.7 has the other half of the problem. `fetch-entities` states no frame budget at all, and its
result type defines `missing` as *"not found in content store (GC'd or invalid)"*. An implementation that bounds the
response, which core §4.10 (a) requires of the receiving end anyway, has nowhere correct to put what did not fit. An
implementation that does not bound it sends a response the receiver refuses with `413`, and the transfer cannot
complete.

**The two answers have opposite remedies:** *not here* means stop asking this responder, and *not sent* means ask again
now. A caller that cannot tell them apart either gives up on bytes it can get or retries forever for bytes that do not
exist. A list cannot carry both meanings, so this proposal adds a second list.

## §2 The rule

### D-1 — what did not fit is `deferred`, never `missing` `[MUST]`

The result of `system/content` `get`, of every handler's `get-request` (`EXTENSION-CONTENT` §4.2), and of
`system/revision` `fetch-entities` gains one optional field:

```
deferred: {array_of: {type_ref: "system/hash"}, optional: true}
          ; requested hashes this responder serves and did not include, because the
          ; response reached the connection's frame budget. Ask for them again.
```

- **A responder MUST respect the connection's configured frame budget** when it builds the response. This is
  `EXTENSION-CONTENT`'s existing rule, now stated for `fetch-entities` too.
- **It includes requested entities in request order while they fit, and lists each remaining servable hash in
  `deferred`.** It MAY include a later, smaller entity that still fits. Whatever it does not include, it lists in
  `deferred`.
- **`missing` keeps one meaning: this responder does not serve that hash for this request.** The hash is not held,
  not admissible (`APP-CONVENTION-FILES` A5-1, core *Readable*), not in the named snapshot's trie, or one entity that
  alone exceeds the budget and so cannot be carried on this connection (D-5). The caller does not ask this responder
  for it again with the same request.
- **Every requested hash appears in exactly one of `found`, `missing` or `deferred`.** A hash in none of the three is
  a responder defect, and a caller MAY treat it as deferred.
- **An inline closure is not a request.** The chunks a handler serves beside a requested blob (`EXTENSION-CONTENT`
  §4.3) are not requested hashes, so they appear in none of the three lists, and a caller asks for one it still lacks
  by name. **A responder that sends part of an inline closure sends a prefix of it in the blob's own chunk order
  `[SHOULD]`.** Otherwise two identical requests carry different chunks, and a caller resuming from what it holds can
  receive again what it already has instead of the next gap.

### D-2 — a response makes progress `[MUST]`

A response to a request that names at least one hash places at least one of those hashes in `found` or in `missing`. A
responder whose first entity does not fit places that entity in `missing` (D-1, the entity that alone exceeds the
budget). **So a caller that re-asks only for `deferred` always finishes**, and the number of round trips is bounded by
the number of hashes.

### D-3 — the partial-sync sidecar is unchanged and reads only `missing`

`pending` stays a subset of `missing`, and its meaning is unchanged: `503 blob_pending_sync`, retry on the next sync
event. **`deferred` is not `pending`.** A deferred hash is held now and is asked for again now. A pending hash is not
held yet and is asked for again when the sync delivers it. The sentence *"caller treats all `missing` as terminal"*
becomes true without exception, because nothing the responder holds is in `missing` any more.

### D-4 — the caller re-asks for `deferred`

A caller that wants the whole set re-issues the request for the `deferred` hashes, with the same `blob_hash`,
`snapshot` or resource the first request named. `pull` (`EXTENSION-REVISION` §4.4.8) does this inside its
`fetch-entities` loop. It does not report a hash as unavailable because it was deferred.

### D-5 — *too large for this connection* is said, and is not retried on it `[MUST]`

The result gains a second optional sidecar beside `pending`:

```
too_large: {array_of: {type_ref: "system/hash"}, optional: true}
           ; subset of missing: entities this responder holds and may serve, each larger
           ; by itself than the connection's frame budget
```

- **A responder lists in `too_large` every `missing` hash it left out only because the entity alone exceeds the
  budget.** It is terminal on this connection, and `pending` never names it.
- **A caller does not ask for a `too_large` hash again on the same connection.** It may ask on a connection with a
  larger budget. A host that cannot get the file says why: *too large to fetch over this connection*, never *missing*.
- **The responder answers it inside a successful response, never as an error status `[MUST]`.** A hash in
  `too_large` is an answer about one entity. A status would answer the whole request, and a caller that retries a
  failed request would ask for the entity again, which is the loop this rule ends.
- **An operation that fails as a whole because an entity it needs is `too_large` answers `502 entity_too_large`
  `[MUST]`.** `pull` (`EXTENSION-REVISION` §4.4.8) is one, and so is a content-closure fetch (§7.4). The code is
  distinct from every code a caller retries, because it is not retried on this connection. `502`, because the
  operation's own caller sent nothing wrong: the entity could not be brought over the connection to the remote.
  It is not `413`, which tells a caller that its own frame was refused.
- **A caller working through independent items reports `too_large` per item and goes on.** The code is an
  operation's answer to its own caller. It does not govern a loop over files, each fetched on its own
  (`APP-CONVENTION-FILES` A10-1: one file's failure does not stop the rest). There, *too large to fetch over this
  connection* is that file's state, reported beside the files that arrived, and it is not counted as work a later
  run on the same connection could do.
- *Rare by construction:* a chunk is far below a default budget (`EXTENSION-CONTENT` §3.5). It is reached by a
  connection configured with a small budget, or an entity that is not a chunk.

## §3 From first principles

- **The receiver sets the bound, and the responder must stay under it.** Core §4.10 (a) requires every peer to refuse
  an inbound message above a finite maximum, and EXTENSION-CONTENT already names the connection's frame budget as the
  number a responder reads. A responder that ignores the budget produces a response the receiver is required to
  refuse. **So bounding `fetch-entities` is not a choice.** What was missing was a place to put the rest.
- **The remedy decides the representation.** *Ask again now* and *do not ask again* are different instructions to the
  caller, so they are different fields. Folding them into one list and annotating the terminal half (`pending`'s
  shape) or the retryable half would make every caller interpret one list two ways, which is exactly what failed.
- **An implicit remainder (asked minus `found` minus `missing`) was considered and not taken.** It needs no field, but
  it makes a responder that silently drops a hash look the same as one that deferred it. With the field, every hash
  has an explicit answer, and a hash with no answer is a detectable defect (D-1, last bullet).
- **Progress is what makes re-asking safe.** Without D-2, a responder that defers everything sends its caller round
  the loop for ever. With it, the loop terminates by construction.

## §4 Realization

No operation is added. Each rule rests on an operation the corpus already specifies.

| rule | rests on |
|---|---|
| D-1 the budget | the connection's configured frame budget (`EXTENSION-CONTENT` §6.2; core §1.6, §4.10 (a)) |
| D-1 at a handler | `EXTENSION-CONTENT` §4.2 `get-request`, including `app/files` (`APP-CONVENTION-FILES` A5-1) and `local/files` |
| D-1 at REVISION | `system/revision` `fetch-entities` (§4.4.7) |
| D-4 the caller | `system/revision` `pull` (§4.4.8) and every `system/content` `get` caller (§7.1, §7.4) |

## §5 What changes in the text

- **`EXTENSION-CONTENT` §4.2 and §6.2, the frame-budget paragraph:** *"move the remainder to `missing`. The requester
  retries with the missing hashes"* becomes *"list the remainder in `deferred` (D-1). The requester asks again for the
  `deferred` hashes"*. D-2 is added after it.
- **`EXTENSION-CONTENT` §6.2, the result type:** gains `deferred`. The `missing` comment reads *"hashes this responder
  does not serve for this request"*.
- **`EXTENSION-CONTENT` §6.2, the partial-sync sidecar:** D-3's *"`deferred` is not `pending`"*, and D-5's `too_large` beside `pending`, disjoint from it. `EXTENSION-REVISION`'s result type gains `too_large` too.
- **`EXTENSION-CONTENT` §7.4:** the receiver-side sentence cites D-1.
- **`EXTENSION-REVISION` §4.4.8:** `pull`'s errors gain `502 entity_too_large` (D-5).
- **`EXTENSION-CONTENT` §4.3:** the inline-closure prefix SHOULD (D-1).
- **`EXTENSION-REVISION` §4.4.7:** the handler's step 4 says the response respects the frame budget (D-1). The example
  and the result type gain `deferred`. `missing`'s comment becomes *"not served for this request: not held, or not in
  the snapshot's trie"*. The client walk says that steps 3 to 5 re-ask for `deferred`.

## §6 What a check set must drive — requirements, not vectors

| id | requirement | mode |
|---|---|---|
| `DEFER-CONTENT` | a `system/content` `get` whose ideal response exceeds the connection's frame budget returns a partial `found`, the rest in `deferred`, and nothing held in `missing`; re-asking for `deferred` completes the set | two peers. **Replaces** `system/content/frame-limit-respected`'s *"the rest in `missing`"* |
| `DEFER-HANDLER` | the same, through a handler's `get-request` (`app/files` where the peer registers it) | two peers |
| `DEFER-FETCH-ENTITIES` | the same, through `fetch-entities`, and a `pull` over a prefix whose closure exceeds the budget completes | two peers. **The falsifier for D-1 at REVISION** |
| `DEFER-TERMINAL` | a hash the responder does not hold is in `missing`, never in `deferred`, at every budget | one peer |
| `DEFER-PROGRESS` | a request whose first entity alone exceeds the budget gets that entity in `missing` and makes progress on the rest | one peer. **The falsifier for D-2** |
| `DEFER-TOO-LARGE` | that same entity is in `too_large` inside a `200`, and a `pull` that needs it answers `502 entity_too_large` without asking for it again on that connection | one peer. **The falsifier for D-5** |

**How a check set reaches `DEFER-PROGRESS` and `DEFER-TOO-LARGE`.** Both need an entity the peer holds that is larger
by itself than the budget of the session it is asked for on. The check set ingests the entity under the peer's own
maximum, then asks for it on a session where it declared a smaller one (core
`PROPOSAL-POST-0.8.3.38-C-A-RECEIVER-DECLARES-ITS-FRAME-MAXIMUM-AND-A-SENDER-READS-IT`, rows C-a, C-b). There is no
test-only control: the declaration is the road any constrained receiver takes. **Until a seat builds that declaration,
the two rows are authored and not yet exercised over the wire.** A seat's in-process rows are its evidence for its own
build, and they are reported as in-process, never as these rows. This draft's fold does not wait for them: its fold
criterion is the transfer that completes.

## §7 Who builds against this draft, and in what order

Every responder that bounds a response today moves the spill from `missing` to `deferred`: a peer's `system/content`
`get`, a `local/files` bridge's `get-request`, and every `app/files` handler. Every responder that does not yet bound one
starts doing so: `fetch-entities`, and any `app/files` handler that inlines the whole chunk set.
Callers re-ask for `deferred`.

**The order is a rule, because the change is not safe in any other order `[MUST]`:**
1. **Callers first.** Every caller that keys on the result lists, and in particular every `pull`'s `fetch-entities`
   loop, re-asks for `deferred` (D-4) and honours `too_large` (D-5). This is harmless while no responder defers. A
   caller that re-asks by what its own store still lacks is already safe.
2. **Then responders.** `fetch-entities` gains the budget, and every spill moves out of `missing`. A bounded
   `fetch-entities` meeting a `pull` that does not re-ask leaves the merge short of entities, which is why step 1
   goes first. Today `fetch-entities` is unbounded, so no `pull` has ever needed to re-ask.
3. **The check moves with the responder.** `system/content/frame-limit-respected` becomes `DEFER-CONTENT` in the same
   change as the responder it measures.

## §8 What changed from DRAFT 1

From an implementation's review of DRAFT 1:
- **D-5 added.** DRAFT 1 put an entity too large for the connection in `missing` with no reason, so a sweep that is
  the retry (`APP-CONVENTION-FILES` A10-1) asked for it on every run and never told the person why.
- **§7's rollout order added.** DRAFT 1 said who builds and not in what order. A caller that does not read
  `deferred` ignores it, so responders first would stall every `pull`.
- §6 gains `DEFER-TOO-LARGE`.

## §9 What changed from DRAFT 2

From three kernels' and one host's builds of step 1:
- **D-5 names the caller's code: `502 entity_too_large`.** DRAFT 2 said the host *says why* and named no code, and
  three kernels answered three ways (`too_large`, `remote_fetch_failed`, `entity_too_large`). A code a retrying caller
  cannot tell from a transient one reintroduces the loop D-5 ends. The name follows the core's `payload_too_large`.
- **D-5 says the responder never answers it as an error status, and that a per-item loop reports it per item.** A
  host's byte leg showed both: its client retries any error status, and A10-1 forbids one file failing a run.
- **D-1 says an inline closure is not a request**, and gains the prefix SHOULD, from a host whose responder sent a
  different part of the closure to two identical requests.
- **§6 says how `DEFER-PROGRESS` and `DEFER-TOO-LARGE` are reached:** no check set could set a peer's budget, because
  no peer could read the other's. That is a core gap, and the core proposal named in §6 fills it.

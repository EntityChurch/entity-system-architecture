# PROPOSAL — concurrent `maintain-peer` calls answer as one at a time, and a relationship begins when it is established

**Status:** **IMPLEMENTED — FOLDED 2026-12-01** into `EXTENSION-NETWORK` 1.22 (§4.1, §12.1), with core `ENTITY-CORE-PROTOCOL` `0.8.3.42` (`-41-B` G14). What the fold rests on, and the homes read at it: §7. It is now a design record. **Was:** DRAFT 1 — 2026-12-01. For build. **Not a security fix.** In the next release, with
`PROPOSAL-POST-0.8.3.41-B-THE-ROWS-FOLLOW-THEIR-HOMES-AND-SIX-INPUTS-GET-ONE-ANSWER` G14 (DRAFT 10), whose check found
it: G14 says what a dispatch that waited on a failed establishment answers when its operation's contract is *connect
now*; this proposal says what `maintain-peer` answers when it is not.

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever implements `EXTENSION-NETWORK` `maintain-peer`, and whoever calls it.
**Tier:** extensions.

**Requirement:** a `maintain-result` names a relationship (`session_id`, `chain_id`, `subscriptions`), so a `200` is a
claim that the relationship exists and its graph is installed. That claim has to be true whatever else is running.

**Proposes:** M1–M3, stated in `EXTENSION-NETWORK` §4.1: when a relationship begins, what a call answers on a failed
connect, and that concurrent calls for one `peer_id` answer as one-at-a-time calls would.

**Rests on:** `EXTENSION-NETWORK` §4.1 (the steps and the pseudocode), §4.1.1 (the standing backoff continuation),
§4.2 (`release-peer`), §11 (the managed namespace), §10.3 obligation 5 (one establishment per peer, and callers wait on
it), §2.2 (retry forever by default), and `ENTITY-CORE-PROTOCOL` §4.10(i) as `-41-B` G14 adds it. It folds the half of
`PROPOSAL-NETWORK-LIVENESS-REACTIVE-BUILDOUT` §A6.1a that never reached §4.1. Nothing new is coined: no operation,
field, code or grant.

---

## §1 What the text says, and what was built from it

**§4.1's pseudocode** answers `502 connection_failed` on any failed connect and installs the graph only after a
connect succeeds. **§A6.1a**, ratified with Amendment 12 and recorded as folded, says the opposite for a relationship
with `reconnect` on: *"200 when the relationship is armed, regardless of the initial connect outcome"*, and also that
*"200 means established and armed."* Its two sentences disagree for a first call to a peer that cannot be reached. **None
of §A6.1a is in §4.1.** The glossary has no meaning for `maintain-peer`; the text never states one.

**Three ground-up implementations built the same reconciliation:** a first call that fails to connect answers `502` and
leaves nothing; a call on an existing relationship with `reconnect` on answers `200` and keeps the retry armed. **All
three tell the two apart by whether an in-memory record for the peer exists, and a first call creates that record
before its dial ends.** That is a check followed by an act, with another call able to run between them. Two things
follow, both reachable in ordinary use:

- **(a) A waiter on a failed first establishment answers `200`** (measured by G14-a at all three, at both formats).
  The first call answers `502` and drops its record. The calls that coalesced onto its dial (§10.3 obligation 5) find
  that record, take the re-entry branch, and answer `200` naming a `session_id` and `chain_id` already dropped, with no
  graph and no subscriptions. Two of the three also bind the backoff continuation in §11's managed namespace, where a
  later call or a restart reads it as a relationship. The caller is told *connection failed* and *maintained* in one
  instant, for one peer.
- **(b) Calls that succeed together each install the graph** (read in the source at all three; not measured). Each
  reads *no graph installed* before any of them sets it, and each creates lifecycle subscriptions. One set is recorded.
  The others stay live and untracked: each delivers a disconnect to `on-disconnect`, and each delivery re-enters
  `maintain-peer`.

Neither hangs anything. Every establishment is still one bounded dial per peer, and no lock is held across it. What
is wrong is the state an answer claims, and the state left behind.

## §2 The rules

- **M1 — a relationship begins when it is established.** A relationship with a peer exists from the first
  `maintain-peer` call that connects and installs §4.1's graph (steps 2–4), until `release-peer` (§4.2). A graph that
  survives a restart in the tree is a relationship. **A call on an existing relationship installs nothing new** and
  answers that relationship's `session_id`, `chain_id` and `subscriptions`.
- **M2 — the answer to a failed connect.** On a call with `reconnect` on, where a relationship exists, a failed connect
  answers **`200`** and the retry stays armed (§A6.1a, as §4.1.1's re-entry needs: a `502` there would make the
  backoff continuation's own dispatch a failure). **Otherwise a failed connect answers `502 connection_failed`, and the
  call installs nothing and leaves nothing bound.** So a first call to a peer that cannot be reached answers `502`.
  §A6.1a's *"regardless of the initial connect outcome"* is narrowed to its own *"established and armed"*: before one
  establishment nothing says the address reaches that `peer_id`, and a mistyped address would become a standing
  retry, forever by default (§2.2), answered `200`. Retrying forever is for a relationship that was reached.
- **M3 — concurrent calls answer as one-at-a-time calls.** For one `peer_id`, every answer, and the state the calls
  leave, is what some order of the same calls run one at a time produces. Two consequences, stated because both were
  built otherwise:
  - a call that waited on another's failed first establishment answers `502` and leaves nothing (M2; core §4.10(i):
    a waiter answers as its own dial would have);
  - calls that succeed together install one graph and one set of lifecycle subscriptions, and answer the same
    `session_id` and `chain_id`.

  How an implementation gets this (a per-peer gate around the call, a shared outcome) is its own choice, as §10.3
  obligation 5 leaves its mechanism.

**What this does not settle:** a call on an existing relationship whose parameters differ from the ones that
established it. No implementation was found to depend on either answer, and nothing here moves it.

## §3 The change to `EXTENSION-NETWORK` §4.1

After the numbered steps, before the pseudocode:

> **A relationship begins when it is established** `[MUST]`. A relationship with a peer exists from the first
> `maintain-peer` call that connects and installs steps 2–4, until `release-peer` (§4.2); a graph that survives a
> restart in the tree is one. A call on an existing relationship installs nothing new and answers that relationship's
> `session_id`, `chain_id` and `subscriptions`.
>
> **A failed connect** `[MUST]`. On a call with `reconnect` on, where a relationship exists, it answers `200` and the
> retry stays armed (§4.1.1): `maintain-peer` maintains, and a peer unreachable this instant is what it maintains
> against. Otherwise it answers `502 connection_failed`, and the call installs nothing and leaves nothing bound. A
> `200` means *established and armed*, not *connected*: `system/peer/status/{peer_id}` says which.
>
> **Concurrent calls** `[MUST]`. For one `peer_id`, every answer and the state the calls leave are what some order of
> the same calls run one at a time produces. A call that waited on another's failed first establishment answers `502`
> (`ENTITY-CORE-PROTOCOL` §4.10(i)); calls that succeed together install one graph and answer one `session_id`.

The pseudocode's step 1 becomes:

```
  relationship = existing_relationship(peer_id)        ; M1: the graph is installed, in memory or in the tree
  current_status = ctx.entity_tree.get("system/peer/status/" + peer_id)
  if current_status is null or current_status.data.status != "connected":
    connect_result = connect(peer_id, params.address or resolve_address(peer_id))
    if not connect_result.ok:
      if relationship is not null and params.reconnect != false:
        arm_retry(relationship)                         ; M2, §4.1.1
        return {status: 200, result: relationship.result}
      return error(502, "connection_failed")           ; nothing installed, nothing left bound
  if relationship is not null:
    return {status: 200, result: relationship.result}  ; M1: nothing new installed
```

with a comment at the handler's head: *calls for one `peer_id` run as if one at a time (M3).* §12.1's `maintain-peer`
bullet gains *"concurrent calls for one peer answer as one-at-a-time calls (§4.1)"*. The document's version moves by
one minor step.

## §4 Checks

| row | drive | expected |
|---|---|---|
| N-a | from the peer under test, three `maintain-peer` calls at once for one `peer_id`, `reconnect` left at its default, to a counterpart the check set runs that accepts the connection and never writes | all three `502 connection_failed` within the peer's declared bound (core §4.10(i)) plus the check set's margin. Afterwards nothing is bound under `system/network/peers/{peer_id}/` or `system/inbox/network/{peer_id}/`. **Control:** a fourth call, after the three, to the same silent counterpart → `502` (no relationship was left behind) |
| N-b | three `maintain-peer` calls at once for one `peer_id`, to a counterpart the check set runs that completes the handshake | all three `200` with one `session_id` and one `chain_id`. **Where the check set can read them:** one lifecycle subscription per kind for the peer |
| N-c | a relationship established by one call; the counterpart then accepts and never writes; one more `maintain-peer`, `reconnect` at its default | `200` within the bound, with the relationship's `session_id`; nothing new bound |

`-41-B`'s G14-a is this proposal's sibling: the same counterpart with `reconnect: false`, where every waiter answers
`502` under core §4.10(i) alone.

## §5 Consumers

Every implementation of `EXTENSION-NETWORK` `maintain-peer`; every check set that drives it; and every caller that
reads its answer. A caller that sends overlapping calls for one peer and read the waiters' `200` as *maintained* now
gets `502` for a relationship that was never established, which is what the first call already got. **No other
document restates §4.1's answer:** `GUIDE-SDK-PATTERNS` shows the call and its graph, not its answer to a failed
connect.

## §6 Fold conditions

M1–M3 fold into §4.1 when two ground-up implementations pass N-a, N-b and N-c at both hash formats. For this release,
the fold rests on the ground-up implementations' passes and on a pass over generated implementations, as `-41-B` §7
says of its own; a second, independent check set's run follows the release, and the fold says so.

## §7 Fold record

**Folded 2026-12-01**, with `PROPOSAL-POST-0.8.3.41-B-THE-ROWS-FOLLOW-THEIR-HOMES-AND-SIX-INPUTS-GET-ONE-ANSWER` G14, into
core `ENTITY-CORE-PROTOCOL` `0.8.3.42`.

**What it rests on.** §6's condition. The three ground-up reference implementations pass N-a, N-b and N-c, and G14-a
beside them, at 0 failures at both hash formats. A pass over the generated implementations passes every row that applies
to them at 0 failures; those implementations share one generation lineage, so that pass shows them consistent with one another, not
independent convergence, and none of them hosts `EXTENSION-NETWORK`, so N-a to N-c are not applicable there. **The second,
independent check set's run has not yet run;** it follows the release.

**What moved.** §3's three paragraphs, verbatim, after §4.1's numbered steps; its pseudocode for step 1, with the
handler-head comment; and §12.1's `maintain-peer` bullet, which now names the three rules. `EXTENSION-NETWORK` 1.21 →
1.22. Core floor `0.8.3.42`, for §4.10(i).

**Homes read and left as they are.** §4.1.1 (the standing backoff continuation) and §4.2 (`release-peer`) agree with
M1–M3 and say nothing of a first call's answer. No other document in `specs/` or `guides/` restates §4.1's answer to a
failed connect, as §5 says: `GUIDE-SDK-PATTERNS` shows the call and its graph, and `SDK-EXTENSION-OPERATIONS`' `maintain_peer` summary names the graph it creates.

**Not moved: a pointer from §10's dial to core §4.10(i).** `-41-B` §5 names §10's dial as a reader of the establishment
bound G14 adds, and neither `-41-B` nor this proposal moves a rule into §10. §10.3's *"`ctx` carries a deadline and is
cancellable"* bounds the traversal seam, which is one way an establishment is tried; a sentence in §10 that the
establishment as a whole, address resolution included, is bounded by core §4.10(i) would be a pointer to the core, and
is left for a proposal that places it.

**Left open, as §2 leaves it:** a call on an existing relationship whose parameters differ from the ones that
established it.

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table, 2026-12-01 (146 cells; 12 collapsed; 134 live), whose cells
are the scope matchers `check_permission`, `check_path_permission` and `scope_subset`.

**No cell:** M1–M3 say what `maintain-peer` answers and what state it leaves; no scope evaluation moves.


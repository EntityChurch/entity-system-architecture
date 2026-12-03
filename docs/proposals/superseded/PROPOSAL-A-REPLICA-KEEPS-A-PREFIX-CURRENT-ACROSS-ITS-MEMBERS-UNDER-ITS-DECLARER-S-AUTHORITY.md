# PROPOSAL — a replica keeps a prefix current across its members, under its declarer's authority

**Proposes:** a new extension, **`EXTENSION-REPLICA` 0.1** (`system/replica`). A peer handler keeps one local versioned
prefix current with that prefix's copies at a small set of known peers, records and bytes, with no host loop. It also
proposes one sentence in `DOMAIN-LOCAL-FILES` §5.3, so that a mounted file is written when its bytes arrive.
**Status:** SUPERSEDED — 2026-11-26, by `APP-CONVENTION-FILES` Amendment 10, the same day it was drafted. Its author and the implementation whose design it restated both withdrew it: the loop two hosts already run does the job, and a peer with no application runs the same loop. The name is withdrawn with it. Kept as input to a later design round. *Was:* DRAFT, **for review, not for build.** An input to moving folder sync into the peer. That move starts
from the sync implementations already run, a records `pull` followed by a byte sweep over `app/files` `get-request`, and
this draft is reviewed against them before anything is built.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of a peer that keeps a person's data in step across their devices or a small group.
**Rests on:** `EXTENSION-REVISION` 3.18 (`pull` with `pull-params`, `frontier`, `content_fields` and `keep`; bytes by
hop; the kept set; records before bytes: `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
H-7, H-12, §3i) · `EXTENSION-SUBSCRIPTION` §5.5, §5.6 (a notification is best-effort, and a gap is healed by a read) ·
`EXTENSION-INBOX` (a notification's road into the peer) · core §6.8 and the capability rules (whose authority a write
is made under).
**Configuration space:** new choices, each a declared bound: intents per peer, sources per intent, the local sweep's
floor and ceiling, and the re-dial back-off's floor and ceiling. **None is reach-cutting:** each is local to one peer, and two peers choosing differently still converge with each other.

---

## §0 Why this is its own extension

**Sync is an operation pattern over REVISION**, and REVISION deliberately decides neither *when* versions move nor *to
whom* (`EXTENSION-REVISION` §6.3). Something has to decide that for a prefix a person wants kept in step. Today every
host builds its own loop for it, and every host builds it differently. Those loops share the same holes: nothing
records what follows what, nothing resumes at start-up, nothing retries missing bytes without waiting for an edit,
and nothing gives a state that a surface can show.

**The replica is the smallest handler that closes those holes.** It is the composition over REVISION, SUBSCRIPTION and
INBOX that the pattern describes, made a handler so that it runs in the peer and survives restarts. It reads no
application type. A convention supplies its parameters: the record that carries the merge rule, the fields that carry
bytes, and the device's choice of what to keep.

**What it is not.** It is not a general data-exchange layer for public feeds, where readers are many and unknown to the
publisher. That problem has different actors and different constraints: no timer-driven dialing of an unknown
publisher, a signed root, discovery. **A replica's members are few and known to each other, and every write is under
the authority of the person who declared it.** A general layer may later describe the replica as one instance of
itself, once both are built.

## §1 Records

```
system/replica/intent := {                ; at system/replica/intents/{prefix-key}; one per local prefix
  fields: {
    prefix:         {type_ref: "system/tree/path"}        ; the local subject, absolute; never taken from a remote
    sources:        {type_ref: "array_of", element: "system/replica/source"}
    rule_path:      {type_ref: "system/tree/path", optional: true}    ; prefix-relative path of the record carrying the merge rule
    default_rule:   {type_ref: "system/revision/pull-params", optional: true}  ; applied when the two heads' rule records differ
    content_fields: {type_ref: "array_of", element: "primitive/string", optional: true}  ; REVISION §3i.1
    keep:           {type_ref: "system/revision/keep-selector", optional: true}           ; absent: all
    authority:      {type_ref: "system/capability/token"}  ; the declarer's capability; every write is under it
    paused:         {type_ref: "primitive/bool", optional: true}
  }
}

system/replica/source := {
  fields: {
    peer:   {type_ref: "system/peer-id"}
    prefix: {type_ref: "system/tree/path"}                  ; the subject's prefix at that peer
  }
}

system/replica/position := {              ; at system/replica/positions/{prefix-key}; droppable
  fields: {
    resumed_at:    {type_ref: "primitive/uint"}             ; when this peer's start-up pass for the intent ran
    last_pass:     {type_ref: "system/replica/pass"}        ; started, ended, outcome, per-source outcome
    subscriptions: {type_ref: "map_of", key: "system/peer-id", value: "primitive/string"}  ; the head subscription per source
    counts:        {type_ref: "system/replica/counts"}      ; admitted · kept · absent · excluded
    absent:        {type_ref: "array_of", element: "system/replica/member"}  ; paged within the frame
  }
}

system/replica/member := {
  fields: {
    path:   {type_ref: "system/tree/path"}
    hash:   {type_ref: "system/hash"}
    state:  {type_ref: "primitive/string"}                  ; "absent" | "failing" | "pending"
    reason: {type_ref: "primitive/string"}                  ; REVISION's not_held / deferred / pending, or a transport outcome
  }
}
```

- **The intent is keyed by its local prefix.** A second `declare` for the same prefix replaces the first, so one
  subject cannot be followed twice from one peer. Its sources are a list, so a folder on five devices takes five
  intents, one on each device, not one per pair.
- **The position is droppable.** A peer that loses every position record **MUST** still converge (§3).
- **Advancing the position never changes the intent's bytes.**

## §2 Operations `[MUST]`

| op | does |
|---|---|
| `declare` | writes or replaces the intent for `prefix`, then runs one pass. **The caller MUST hold `system/revision` `pull` and `system/tree` `put` on `prefix`**, and the capability it presents becomes the intent's `authority`. Otherwise the answer is `403`, and nothing is written |
| `withdraw` | removes the intent and its position, and **cancels every head subscription the position records**. Nothing already held is deleted |
| `reconcile` | runs one pass of one intent now and returns its result. Every trigger in §4 calls it |
| `explain` | given up to a declared number of paths, answers each one *kept*, *absent* (with the member's state and reason), *excluded* (by `keep`), or *not in the head* |

State is read with `system/tree` `get` on the two records, and with `explain` for individual paths. **A surface never
evaluates the selector itself**, so two hosts never disagree about whether one path is kept.

**Authority.** Every write a pass makes, into the local tree and into the kept set, is made **under the intent's
`authority`**, never under the peer's own. When that capability expires or is revoked, no further pass writes. The
outcome is `unauthorized` with the reason, and the intent stays visible, so a person can see why their copy stopped
moving. *A follow whose authorization lapsed looks exactly like a working one unless the state says so.*

## §3 The pass `[MUST]`

1. **Read the rule.** When `rule_path` is set, read the record there at this peer's head and at each source's head.
   **When they differ, `default_rule` applies**, and the pass reports the disagreement. When they differ and there is
   no default, the pass ends `declined`.
2. **Pull the records** from each reachable source: `pull` with the rule's `strategy` and `deletion_resolution`, and
   with `content_fields` and `keep` from the intent. **The diff base is what this peer holds**, never a source's
   previous head, so a missed notification is healed by the next pass. For a prefix with more than two members, the
   merge **MUST** use REVISION §7.2's `deterministic` order, so that two members merging the same pair of heads produce
   one version.
3. **Fetch the bytes.** Compute the members `keep` admits **at this peer's head**, minus the kept set, and request each
   one by hop (REVISION §3i.1) from any reachable source. A member answered `not_held` or `pending` at one source is
   asked at the next.
4. **Write the position**: per-source outcomes, counts, and the absent members with their reasons.
5. **Return** one of `current` · `records-current, bytes-pending` · `updated` · `updated, bytes-pending` ·
   `unavailable` · `declined` · `unauthorized`. **Records and bytes are reported apart.** A pass that merged the
   records but could not reach the bytes is never reported as plain `updated`.

**Step 3 recomputes from the head and the kept set every pass.** Nothing the pass needs in order to converge lives
only in the position. Drop the position, crash between step 2 and step 4, or widen `keep`: the next pass finds the same
work.

## §4 Triggers `[MUST]`

| trigger | |
|---|---|
| **start-up** | every unpaused intent is reconciled, and `resumed_at` is written |
| **`declare`** | one pass |
| **connection** to a source | reconcile |
| **head notification** | the handler subscribes to each source's head, and records the subscription in the position. **The payload is ignored. A notification is a trigger, never a work item.** Each intent has at most **one pass running and one pending**; a notification during a pass marks the pending one |
| **local sweep** | on a cadence with a declared floor and ceiling. **It never dials.** It runs §3's steps 3–5 against sessions already open, and it otherwise verifies the head's admitted members against the kept set. *It is the backstop for the last notification before a source goes quiet, which no comparison can detect.* **SHOULD:** the resting interval is at least 100 times the measured cost of a sweep, so that a large prefix does not sweep back to back |
| **re-dial** | a source that is unreachable is dialed again on a back-off with a declared floor and ceiling. **The declared intent is what justifies the dial:** the person asked for this prefix to be kept in step with these peers |

## §5 The grant a source gives `[MUST]`

A source grants each member that replicates from it, on its own copy of the prefix:
- the versions grant, which covers `fetch` and `fetch-entities` (including hops);
- `system/tree` `get`. Without it, a notification for a version already merged from another member is refused, and
  every such notification is lost;
- subscription on the head.

A convention may add its own roads to this set. It names how a person gives the grant.

## §6 Sizes `[MUST]`

Every bound is finite and declared (core §4.10's contract). The values are the implementation's.

| | bound |
|---|---|
| intents per peer | declared; `declare` above it is `503` |
| sources per intent | declared; above it, `400` |
| passes per intent | one running, one pending |
| `absent` in one position page | within the frame budget; further pages by `explain` |
| `explain` paths per call | declared; above it, `400` |
| `keep` patterns | REVISION §3i.4 |
| sweep, re-dial | each a declared floor and ceiling |
| a pass that makes no progress | ends; its members are `failing` until the next trigger. There is no fixed round count |

## §7 The mount — `DOMAIN-LOCAL-FILES` §5.3 `[MUST]`

`DOMAIN-LOCAL-FILES` §5.3 currently says that a reverse write blocked on missing chunks *"completes when subsequent
chunk arrivals fill the gap and the subscription fires again."* **A blob that enters the kept set on a later pass
binds nothing in the tree, so no subscription fires, and the file never reaches the disk.** The sentence becomes:

> The reverse write completes when the missing blob **enters the prefix's kept set** (`EXTENSION-REVISION` §3i.2). A
> mounted prefix's reverse write MUST run for each mounted record naming a blob, when that blob enters the kept set.

The edge points down: the local-files domain watches REVISION's kept set. **A record whose bytes are absent is not
written to the disk, and no placeholder is written.** A placeholder is a second file format that no reader of the disk
knows, and opening one offline hangs.

## §8 Conformance requirements

| id | requirement |
|---|---|
| RP-1 | `declare`, then restart the peer: the intent is reconciled at start-up with no host call, and `resumed_at` is after the restart |
| RP-2 | `declare` by a caller lacking `tree put` on `prefix` → `403`, and no intent is written |
| RP-3 | the declarer's capability expires: the next pass writes nothing and reports `unauthorized`; the intent remains |
| RP-4 | drop three head notifications at the source, then deliver one more: the replica converges on all four edits |
| RP-5 | 2,000 files written at the source in one burst: the replica converges, and no more than one pass ran concurrently for the intent |
| RP-6 | **the tail:** the source's last head notification is dropped and the source then stays quiet with the session open → the sweep converges without a dial |
| RP-7 | a blob unavailable at the source, then made available with the head unmoved: it arrives on the next sweep or connection |
| RP-8 | **droppable:** delete the position between two passes while some blobs are absent → the next pass fetches them |
| RP-9 | **widening:** converge under `keep: none`, then declare `keep: all` → every blob arrives with no change at the source |
| RP-10 | **mixed holding:** three members, one excluding a path → a member that keeps all obtains that path's blob from the third |
| RP-11 | `explain` on a kept path, an excluded path and an absent path answers each correctly; no host-side glob evaluation is needed |
| RP-12 | a source offline at the replica's start-up and back after a minute → the re-dial reaches it, and the replica converges |
| RP-13 | five members, each replicating from the other four, one edit at each → at quiescence every member holds one head |
| RP-14 | two members whose rule records differ: `default_rule` is applied and the disagreement is reported |
| RP-15 | `withdraw`: no further pass runs; every recorded subscription is cancelled at its source; nothing held is deleted |
| RP-16 | a mounted prefix, a blob arriving on a later pass: the file is written to the disk then, and no placeholder ever exists |

## §9 Not in 0.1, named so nobody assumes it was considered

- **The last copy.** 0.1 evicts nothing, and the device that wrote a file holds it. A file is lost only when its
  writing device is lost while every other member's `keep` excludes it. A copy-count floor arrives with eviction, as a
  count that is a property of the data, not of one peer.
- **Discovery of members.** The sources are declared. Finding them is a convention's or a person's act.
- **Public or unknown-reader exchange.** That is a different problem (§0).

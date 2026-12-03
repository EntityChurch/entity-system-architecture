# PROPOSAL — a stale signed statement fails authentication, a create never destroys, and a classification is not a code

**Proposes:** status rows and codes for four extension refusals — `EXTENSION-REGISTRY` replay and staleness, `EXTENSION-REVISION` branch create, `SYSTEM-COMPOSITION`'s cascade bound — and the retirement of `network_error` as a code in `EXTENSION-SUBSTITUTE`.
**Status:** DRAFT — 2026-10-06. Not yet built.
**Target:** `EXTENSION-REGISTRY` §6a.9 (replay and freshness refusals) · `EXTENSION-REVISION` §4.4.9, §4.4.11
(push status, branch create) · `SYSTEM-COMPOSITION` §3.2 (the depth-32 refusal) · `EXTENSION-SUBSTITUTE` §6, §7.1,
§7.3, §9 (`network_error`).
**Depends:** core `PROPOSAL-POST-0.8.3.25-A-CONNECTION-IS-ONE-MUTUALLY-AUTHENTICATED-ENCRYPTED-SESSION-AND-EVERY-STATUS-IS-DECLARED`
(its Y-1 `502` row, which S-1 below uses; its S-5 freshness rule, which R-1 matches).
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of the four extensions named above.

**Intake:** raised by implementers building the core revision before this one, and measured in three independent
implementations' source on 2026-10-06.

> **Amended (2026-10-06), read before building:** R-1's window and seen-set use the core's freshness clock and replay record (core revision 3 S-5) and restate neither — `PROPOSAL-A-CARRIER-IS-A-TRANSPORT-OR-A-HOLDER-AND-WHAT-IT-HOLDS-IS-SEALED` §6.

---

## §0 The items

| id | change | the principle it follows from | who changes code |
|---|---|---|---|
| **R-1** | A replayed registry request is `409 replay_detected`; an out-of-window one is `401 stale_request` | A repeat is a fact the registry recorded; staleness is a statement it cannot show is current | all three measured implementations, each on at least one arm |
| **V-1** | `branch` create refuses an existing branch: `409 branch_exists` | A create that overwrites destroys state the caller never named | every measured implementation (all answer `409 conflict` today; the text overwrites) |
| **V-2** | `push` answers `200` with a `push-result` in all five outcomes | A result value already carries the caller's branch | none expected |
| **C-1** | The depth-32 cascade refusal is `409 cascade_depth_exceeded` | A refusal with no code has no conformant spelling | every implementation that enforces the bound |
| **S-1** | `network_error` is a fetch-outcome class, not a wire code; an upstream fetch failure answered over the wire is `502` | A code is something a peer emits; a classification is something a consumer decides | one measured implementation (moved this arm to `503` because §3.3 had no `502` row) |

## §1 The changes

### R-1 — a repeat conflicts with what was recorded; a stale statement fails authentication `[MUST]`

**The defect.** §6a.9.2's discriminator: *"a replayed request is rejected"*, and `REG-REGISTER-REPLAY-1`: *"seen
nonce → rejected"*. Neither names a status or a code, and §6a.9's statuses table has no row for either. Three
implementations answer a seen nonce `409 replay_detected`, `403 replay_detected` and `409 replay`; out of the
`issued_at` window, one answers `409 replay_detected` and two `403 stale_request`. Three spellings, two statuses, on
one input.

**From first principles.** A registry request is a **signed statement**, and two different facts can make the
registry refuse a valid signature on one:

- **It has seen this nonce from this requester inside the window.** That is a fact the registry **recorded**: the
  statement was already processed, and processing it again would repeat a non-idempotent effect. It conflicts with
  state — **`409`** — exactly as core's repeated `(author, request_id)` is `409 duplicate_request_id`. It is not an
  authorization verdict (`403`): no capability was evaluated.
- **Its `issued_at` is outside the window.** The registry keeps nonces only inside the window, so it **cannot show**
  the statement is current. A signature over a statement that cannot be shown current does not authenticate a current
  request — **`401`**, beside §6a.9's `401 signature_invalid` for the same statement. Core's own signed requests take
  the same rule (the core proposal this one depends on, its S-5: `401 stale_request`).

The window check comes first, because outside it the replay question has no answer. Two codes, because the remedies
differ: `replay_detected` says *mint a fresh nonce*; `stale_request` says *your `issued_at` is outside the window* —
most often a clock.

**Edit, §6a.9's statuses table.** Add two rows after `signature_invalid`:

> | a request whose `issued_at` lies outside the registry's window | **401** | `stale_request` |
> | a request whose `nonce` this registry has already seen for this requester within the window | **409** | `replay_detected` |

**Edit, §6a.9.2's replay discriminator.** Replace *"a replayed request is rejected"* with *"a request outside the
window is refused `401 stale_request`, and a replayed one inside it `409 replay_detected` (§6a.9)"*. **Edit, the
vector line:** `REG-REGISTER-REPLAY-1` (seen nonce → `409 replay_detected`); add `REG-REGISTER-STALE-1` (`issued_at`
outside the window → `401 stale_request`).

### V-1 — a create never destroys `[MUST]`

**The defect.** §4.4.11's `handle_branch_create` does an unconditional `tree.put` of the branch pointer. Creating a
branch whose name exists **moves** it, and every version reachable only from the old pointer becomes unreachable
from any ref. The caller asked to create, named no existing state, and lost some. §4.4.13 already refuses the same
shape for tags (`409 tag_exists`, §11.2 *"Tags are immutable — create MUST fail if tag already exists"*). All three
measured implementations refuse an existing branch today, with the generic `409 conflict` — so the text is the
outlier, and the implementations had no code to use.

**Edit, §4.4.11, `handle_branch_create`.** Before *"; Store branch pointer"* add:

```
  if tree.get("system/revision/" + prefix_hash + "/branches/" + name) is not null:
    return error(409, "branch_exists", "Branch '" + name + "' already exists")
```

**Edit, §11.2.** Add the row: *"Branch create MUST fail if the branch already exists (`409 branch_exists`); moving a
branch is checkout and commit, never create | MUST"*.

### V-2 — `push` answers `200` in every outcome `[MUST]` (pins the landed design)

`push-result.status` has five values — `up_to_date`, `pushed`, `behind`, `diverged`, `nothing_to_push` (§4.5) — and
the caller branches on it. `behind` and `diverged` are not missing codes: they are results, and the push-result is
the carrier. What is missing is the status line, which §4.4.9 never states. **Edit, §4.4.9, after the push
pseudocode:** *"Every outcome above is a `200` with a `system/revision/push-result`. `behind` and `diverged` are
outcomes the caller acts on (pull, then push), not failures of the operation, and MUST NOT be reported with an error
status."*

### C-1 — the depth-32 refusal has a code `[MUST]`

`SYSTEM-COMPOSITION` §3.2: *"The refused write returns an error to the consumer that attempted it."* No status, no
code — so under core §3.3's default-code force there is no conformant answer. The write is well-formed and
authorized; it cannot be performed because of the state of the cascade it belongs to. That is `409`. **Edit, §3.2's
threshold-32 paragraph:** replace the last sentence with *"The refused write returns **`409 cascade_depth_exceeded`**
to the consumer that attempted it."* And add the code to the document's code list.

### S-1 — `network_error` is a classification, not a code

`EXTENSION-SUBSTITUTE` §3.2's *"Error codes owned by this extension"* omits `network_error`, and every use of it is a
**consumer's** classification of a fetch outcome — *advance to the next entry* (§7.1, §7.3, `TV-CDN-PUB-1`). Its one
pairing with a status (§6, *"answering `502 network_error`"*) describes a divergence §6 itself rules out. A
classification a consumer makes locally is not a token a peer puts on the wire.

**Edit, §7.1, §7.3 and §9.** Replace *"`network_error`"* with *"a transient fetch failure"* (the class: a transport
failure, a `5xx` from the substitute, or a `404` for a hash a valid manifest references). **Edit, §6:** replace
*"answering `502 network_error`"* with *"answering with a fetch failure"*. **Add to §3.2:** *"When a substitute
handler answers an EXECUTE because the chain yielded nothing usable, it answers with this section's owned codes; an
upstream failure it reports instead is **`502`** (core §3.3), whose default is `bad_gateway`."*
**`EXTENSION-NETWORK` §6.5.4**'s *"(`network_error` if endpoint unreachable…)"* takes the same replacement.

## §2 Version and fold

`EXTENSION-REGISTRY`, `EXTENSION-REVISION`, `EXTENSION-SUBSTITUTE`, `EXTENSION-NETWORK` and `SYSTEM-COMPOSITION` each
take a minor bump when this lands, after implementations report. S-1 depends on the core `502` row and folds with it.

## §3 What the check set must drive

| id | requirement |
|---|---|
| CR-1 | Register twice with one `nonce` → second is `409 replay_detected`; `issued_at` outside the window → `401 stale_request` |
| CV-1 | `branch` create on an existing name → `409 branch_exists`, and the existing pointer is unchanged |
| CV-2 | `push` against a diverged remote → `200`, `push-result.status = "diverged"`, nothing sent |
| CC-1 | A write at cascade depth 32 → `409 cascade_depth_exceeded` (drivable only where a peer exposes reactive consumers; otherwise a source audit) |

## Cell disclosure

**Read from:** the conformance anchor's scope-cell table (134 live cells) at `0230f0c5` `2026-10-06` — the
capability scope algebra (L1–L4) across the four grant dimensions.

**No cell:** R-1 (a registry handler's freshness refusal), V-1 and V-2 (REVISION handler outcomes), C-1 (a cascade
bound), S-1 (a code vocabulary). None is a scope evaluation, so none crosses a cell.

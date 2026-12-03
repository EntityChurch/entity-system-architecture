# PROPOSAL — a binding admits only what its caller supplied or could already read

**Proposes:** ⛔ **a security fix to landed text.** A binding primitive written at a caller's request binds a hash only
when the caller supplied that hash's entity in the operation, the target already binds it, or the caller may already read
it at a path the operation names (B-1). Every operation that answers about a caller-named hash answers *not held* alike for
"not held" and "held but not yours" (B-4). The instances in `EXTENSION-TREE`, `EXTENSION-REVISION` and `EXTENSION-CONTENT`
are each brought under the one rule (B-1…B-5).
**Status:** DRAFT 1 — 2026-11-07. ⛔ **FAILED its independent review the same day — do not build** (§9). The principle and
the direction stand; the mechanism is rewritten in DRAFT 2.
**Target:** `EXTENSION-TREE` §5.1, §5.2, §5.4, new §5.4a, §12.1, Appendix A (4.15 → 4.16) · `EXTENSION-REVISION` §4.4.5,
§4.4.19, §5 (the strategy result), new cross-reference in §8.6a when that section lands (3.17 → 3.18) · `EXTENSION-CONTENT`
§6.4.2 (one sentence).
**Depends:** none. **Required by:** `PROPOSAL-A-KEPT-VERSION-KEEPS-EVERY-BYTE-IT-NAMES-AND-A-CONFIG-DELETE-NAMES-ITS-PREFIX`
items H-3 and H-4, and `PROPOSAL-APP-CONVENTION-FILES` item F-6, which are rewritten on this rule once it is validated.
**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: implementers of `EXTENSION-TREE` merge, and of every `EXTENSION-REVISION` operation that binds.
**Terms:** admitted, binding admission — a binding a primitive may write at a caller's request (§5.4a)
**Terms:** supplied — an entity whose bytes arrived in the operation that binds it (§5.4a road 1)
**Terms:** already read, could already read — readable by the principal at a path the operation names (§5.4a road 3)
**Terms:** caller-named, caller-named hash — a hash that arrives in a request's params rather than being computed by the peer
**Terms:** independent review — a review by a party that did not write the draft, traced from the landed text rather than from the draft's own list
**Terms:** principal — the party whose authority the operation runs under: the caller, or for a chained operation the
party whose capability the chain carries (`ENTITY-CORE-PROTOCOL` §6.8 row 1); reused, not coined.
**Configuration space:** none. No choice is added; one reading (merge binds any hash) is removed.

**Intake:** found by an independent review of the delivery rule in the REVISION proposal named above (its §2.3), which
traced every primitive that can create a binding and found the floor that rule stood on missing. Read in one reference
implementation's merge handler: the same, no check on what is bound. **Not driven at any implementation.**

---

## §0 The items

| id | change | where |
|---|---|---|
| **B-1** | binding admission: supplied, already bound there, or readable by the principal at a path the operation names | `EXTENSION-TREE` new §5.4a; §5.4 calls it |
| **B-2** | a merge from a stored snapshot (`source`) answers `404 snapshot_not_found` alike when the snapshot is not held and when a binding it would write is not admitted | `EXTENSION-TREE` §5.4 |
| **B-3** | a merge conflict reports `existing_hash` only where the principal may `get` the target path | `EXTENSION-TREE` §5.1, §5.4 |
| **B-4** | an operation that takes a caller-named hash answers *not held* alike for "not held" and "held, not readable" | `EXTENSION-TREE` §5.4a (rule), `EXTENSION-REVISION` §4.4.5, §4.4.19 (instances) |
| **B-5** | every `EXTENSION-REVISION` binding at a caller's request, a strategy's `additional_bindings` included, is admitted by §5.4a; a namespace binding is a binding | `EXTENSION-REVISION` §5, §8.6a · `EXTENSION-CONTENT` §6.4.2 |
| **B-6** *(added 2026-11-09, for DRAFT 2)* | `source_envelope` is unwrapped only from a `system/envelope`, and its root is a `system/tree/snapshot`; any other value is `400 invalid_params` | `EXTENSION-TREE` §5.4, Appendix A |

## §1 The defect

`EXTENSION-TREE` §5.4 checks one thing per binding before it writes: that the caller may `put` at the target path. It then
binds every hash in the source trie — *"no entity resolution needed, only hash bindings"*. Under `source_envelope` the
caller writes that trie itself, and under `source` the caller names any snapshot the peer holds. So **a caller with `put`
on any prefix binds, at a path it holds, the hash of an entity this peer holds for someone else — and then reads it with
`tree:get`.** Where the peer serves a blob's chunks through a bound blob, the bytes follow.

The same shape recurs wherever a caller names a hash and the peer binds it:

| site | what it checks today | the road |
|---|---|---|
| `EXTENSION-TREE` §5.4 `merge`, `source_envelope` | `put` at each target | a trie naming a hash the envelope does not include |
| `EXTENSION-TREE` §5.4 `merge`, `source` | `put` at each target; the snapshot exists | any held snapshot, including one computed for another principal |
| `EXTENSION-REVISION` §4.4.5 `resolve` | `content_store.has(resolved)` | any held hash, bound at the conflict path |
| `EXTENSION-REVISION` §5 strategy `additional_bindings` | none of its own | a remote hash bound beside the conflict |
| `EXTENSION-REVISION` §4.4.19 `fetch-diff` → `tree:merge` | as `merge` | a counterpart's diff naming a hash it never sent |
| `EXTENSION-CONTENT` §6.4.2, a merge into a namespace | as `merge` | binding `{namespace}/{hex(H)}` makes `system/content:get` serve H |

And three answers confirm whether the peer holds an arbitrary hash: `merge`'s `404 snapshot_not_found`, `resolve`'s `404
resolved_not_found`, and `fetch-diff`'s `404 base_not_found` against `400 base_not_a_version`.

**Core `system/tree:put` is not a site.** It carries the entity it binds (`ENTITY-CORE-PROTOCOL` §6.3, `put` admission), so
what it binds is supplied by construction. No core change follows from this proposal.

## §2 The rule, from first principles

**A binding makes the bound entity readable at the target path to everyone who may `get` it.** So writing a binding is a
claim about bytes, and the party asking for it may only make claims about bytes it holds. It holds an entity in exactly
two ways: **it sent it**, or **it can already read it**. Anything else lets a write grant become a read grant on
whatever the peer holds — the "must have both the hash and a valid capability" rule (`EXTENSION-CONTENT` §6.5) undone by
one merge.

**Readable must be decidable without a search.** "Bound at some path the principal may read" needs a reverse index the
text does not require. So the path is **named by the operation**: merge names it with `source_prefix`, resolve names the
conflict's own paths. The cost, stated: a merge from a stored snapshot with no `source_prefix` admits only bindings the
target already holds, and a caller with new content sends it.

**An answer about a hash is safe exactly when the principal could already compute it** — the same rule the core states
for `keep`. Refusing a non-admitted binding with a different answer from "not held" turns the check itself into an oracle,
so the two answers are one.

**What it does not change:** who may `put` into a prefix; a peer's own bindings (an extension's effect, a sync hook running
as the peer); the content store; deduplication of storage.

## §3 The edits — `EXTENSION-TREE` (4.15 → 4.16)

### §3.1 New §5.4a *Binding admission* `[MUST]`

> **A binding written at a caller's request is admitted only when one of the following holds** for its hash H and target
> path T, judged for the operation's principal C:
>
> 1. **Supplied.** H's entity arrived in this operation: in `source_envelope` (its `included` or its root), in a
>    `put-request`, or fetched and hash-verified in the operation's own course from the party the operation names as its
>    source.
> 2. **Already bound there.** T already binds H. Nothing becomes readable that was not.
> 3. **Readable at a named path.** The operation names a path S for the binding (§5.4: `source_prefix` + the relative
>    path; `EXTENSION-REVISION` §4.4.5: the conflict's paths), S binds H in the tree the operation reads, and a
>    `system/tree:get` of S by C would pass `check_caller_path` (`ENTITY-CORE-PROTOCOL` §6.3) — C's capability and this
>    handler's serve bound.
>
> **Nothing else admits a binding.** In particular, holding H's bytes in the content store does not.
>
> **The trie nodes a merge walks are not bindings**, and they are admitted with the snapshot: supplied in the envelope, or,
> for `source`, every binding the snapshot yields is admitted, in which case C could compute every node itself.
>
> **An operation that takes a caller-named hash answers alike for "not held" and "held, and not admitted or not readable
> by C" `[MUST]`**, with the operation's not-found answer. A peer's own bindings — an extension's effect, a hook running as
> the peer — are not at a caller's request and are not judged here.

### §3.2 §5.4 — the algorithm

**B-6 (added 2026-11-09; DRAFT 2 carries it).** §5.4 unwraps `source_envelope` when it has a `type` and a `data`, so a
`system/protocol/error` is unwrapped like an envelope. A chain step with no `on_error` forwards an error result
(`EXTENSION-CONTINUATION` §3.4). A refused extract therefore reaches merge as a "snapshot" and surfaces as
`404 snapshot_not_found`, which hides the refusal that caused it. The unwrap becomes typed: a raw `{root, included}`
envelope, or an entity of type `system/envelope`, is accepted, and its `root` MUST decode as a `system/tree/snapshot`.
Anything else is **`400 invalid_params`** (`ENTITY-CORE-PROTOCOL` §3.3's more-specific 400), checked before anything is
ingested. Appendix A gains the row. The rule concerns what a parameter is, not what may be bound, so it is independent
of B-1 and does not wait for B-1's rewrite.

After the existing put pre-check, and before any write, add the admission pre-check, which is atomic with it:

```
  ; Admission pre-check (§5.4a): atomic — any binding not admitted, nothing is written.
  supplied = hashes of envelope.included and envelope.root    ; empty for `source`
  for (relative_path, hash) in bindings:
    target_path = apply_prefix(relative_path, source_prefix, target_prefix)
    if hash in supplied:                                   continue   ; road 1
    if hash_equals(target_tree.index.get(target_path), hash): continue ; road 2
    if source_prefix is not null:
      source_path = source_prefix + relative_path
      if hash_equals(target_tree.index.get(source_path), hash)
         and check_caller_path("get", source_path, capability, ceiling,
                               "system/tree", local_peer_id) == ALLOW:
        continue                                                     ; road 3
    if params.source is not null:
      return error("snapshot_not_found", 404)    ; B-2: as if not held
    return error("capability_denied", 403)
```

and the `source` arm's existing lookup returns `404 snapshot_not_found` when the snapshot is not held — **the same answer**
(B-2). The `source_envelope` arm's refusal is `403 capability_denied`: under road 1 it does not depend on what the peer
holds, so it confirms nothing.

Replace the comment *"This is below the protocol get/put level — no entity resolution needed, only hash bindings from the
snapshot"* with: *"No entity is resolved, but every binding is admitted first (§5.4a): a binding is a claim about bytes."*

### §3.3 §5.1, §5.4 — a conflict reports what the principal may read (B-3)

`existing_hash` becomes optional. **A conflict reports `existing_hash` only when a `system/tree:get` of the target path by
the principal would pass `check_caller_path` `[MUST]`**; otherwise the conflict carries `incoming_hash` and `resolution`
only. A grant to write a path is not a grant to learn what it holds.

### §3.4 §12.1, Appendix A

§12.1 gains: *"`merge` admits each binding by §5.4a before writing any, and answers `404 snapshot_not_found` alike for a
snapshot not held and one whose bindings are not admitted."* Appendix A's `snapshot_not_found` row gains *"or its bindings
are not admitted (§5.4a)"*.

## §4 The edits — `EXTENSION-REVISION` (3.17 → 3.18)

- **§4.4.5 `resolve`.** Replace *"Verify resolved entity exists in content store"* and its check with: **`resolved` is
  admitted only when it is bound at the conflict's original path or at its conflict path, and the principal may `get`
  that path** (§5.4a road 3); otherwise `404 resolved_not_found`, alike for not held. **New content is written first**,
  with `system/tree:put` at the original path, and then resolved with its hash. The numbered summary's step 2 changes to
  match.
- **§4.4.19 `fetch-diff`.** **`base` is answered only when it is a version this prefix's history holds and the principal may
  read that history**; otherwise `404 base_not_found`, alike for a hash not held and a held entity that is not a version.
  `base_not_a_version` is retired from §4.4.19's error table. The chained `tree:merge` is admitted by `EXTENSION-TREE`
  §5.4a, under the authority the chain carries.
- **§5, the strategy result.** *"Every binding a strategy returns — `hash` and each of `additional_bindings` — is written
  through `EXTENSION-TREE` §5.4a: a strategy chooses among hashes the operation was supplied or the principal may read, and
  cannot widen them."*
- **§8.6a, when the delivery section lands** (the REVISION proposal named in the header, H-3/H-4): its road 1 (*"a binding
  delivers the entity bound"*) cites §5.4a as the guarantee it rests on. H-4's fetch from the version's supplier is §5.4a
  road 1.

## §5 The edit — `EXTENSION-CONTENT` §6.4.2

After *"Ingest binds at the canonical path"*, add: *"A binding under a namespace is a tree binding. **A merge into a
namespace admits each binding by `EXTENSION-TREE` §5.4a**, so no caller binds `{namespace}/{hex(H)}` for bytes it did not
supply or could not already read."* No version change beyond the editorial.

## §6 Conformance — the requirements a check set must satisfy

Requirements, not vectors. **Nothing here has been exchanged between two implementations.** Rig: principal C holds `put`
and `get` on `/{P}/c/` only; the peer binds entity X (bytes C never received) at `/{P}/other/x`.

| row | drive | correct |
|---|---|---|
| merge, envelope, hash not included | trie `{x: H(X)}`, `included` without X, `target_prefix /{P}/c/` | `403 capability_denied`; nothing bound |
| merge, envelope, included | the same with X in `included` | 200, `applied: 1` |
| merge, source, not held vs not admitted | `source` = a snapshot hash the peer does not hold; then one it holds whose binding names H(X) | `404 snapshot_not_found` **both**, byte-identical bodies |
| merge, source, readable | `source_prefix /{P}/c/a/` where C may `get` and the tree binds H | 200 |
| merge, already bound | an incremental snapshot whose unchanged bindings equal the target's | 200; `skipped` counts them |
| conflict, write-only | C holds `put`, not `get`, on the target; conflict on `no-overwrite` | no `existing_hash` in the conflict |
| resolve | `resolved` = H(X) | `404 resolved_not_found`, same body as an unheld hash |
| fetch-diff | `base` = H(X), then an unheld hash | `404 base_not_found` both |
| namespace | merge `{ns}/{hex(H(X))}` without X | `403`; `system/content:get` H(X) under `{ns}` stays 404 |
| atomicity | one admitted and one not | nothing bound |

## §7 Before routing

- **An independent review is owed**, traced from every primitive that writes a binding (not from this document's list):
  core `put`, `EXTENSION-TREE` merge, every `EXTENSION-REVISION` binding operation, `EXTENSION-LOCAL-FILES` bridge writes,
  and any extension that binds on a caller's behalf. The REVISION delivery rule failed review twice for ruling at the
  layer where the symptom showed.
- **Read at the other implementations.** Measured at one, read not run; the impact is unmeasured elsewhere.

## §8 Not in this proposal

- **H-3, H-4, F-6** — rewritten on B-1 once it is validated.
- **A put-only caller's confirmation oracle**: a `put` with `expected_hash`, and a `merge` `dry_run`'s `skipped` count,
  each confirm whether a write-only path binds a guessed hash. It is inherent in compare-and-set on a path the caller may
  write, it reveals no hash, and it is shared with the core; recorded for the core backlog, not closed here.
- `extract`'s `since` root and `diff`'s `base` / `target` take caller-named hashes and are **not yet checked** against
  B-4; the review (§7) checks them.

## §9 ⛔ The independent review — DRAFT 1 does not close the class

The review traced every primitive from the landed text rather than from §1's list, and found six blockers. **The rule
sits at the layer where the symptom showed** — the binding — while the class is wider: **any server that dereferences a
caller-named hash** — binds it, serves it, or follows a reference to it — is a road.

| # | blocker | where | what DRAFT 2 must do |
|---|---|---|---|
| R-1 | a hash-only binding outside merge | `EXTENSION-TRANSACTION` §5.1 `execute` binds `binding.hash` after a `put` check; its CAS miss returns `actual_hash` to a put-only caller | bring every hash-only binding under the rule; withhold the current hash |
| R-2 | the "peer's own bindings" carve-out launders a caller-named version | `EXTENSION-REVISION` branch create (`from`), tag (`version`), §7.3 import, `checkout` / `cherry-pick` / `revert` / `merge` by version — all under the handler grant (§9.5) | key the carve-out on **who supplied the hash**, never on who writes; a version-taking op requires the version reachable from a ref the principal may read |
| R-3 | **the bound entity's references** | core `put` supplies an entity that names foreign hashes; reference-following servers then serve them: `EXTENSION-CONTENT` §4.4 handler-mediated get (landed), `DOMAIN-LOCAL-FILES` reverse write (landed), NETWORK's published-set closure | the rule applies **at every dereference**, not only at binding — the shape the LOCAL-FILES v1.6 proposal §3.2 item 3 already uses (*the handler's own record, never merely the `content` of whatever is bound*) |
| R-4 | a write by caller-named blob hash | landed `DOMAIN-LOCAL-FILES` write (`params.content`) | already closed in the v1.6 proposal (bare hash refused); its 404 merged with "not readable" |
| R-5 | road 1 trusted the `included` map's keys | a nested `source_envelope` is not covered by §1.8's frame-level key binding | *supplied* is the hash the peer **computes**; a mis-keyed entry is refused |
| R-6 | road 1's fetch arm reduces to "held", and fetches with the peer's authority | `pull` skips held hashes (§4.4.8); `fetch-params.remote_prefix` reads under the peer's session capability | *fetched* means **received in this operation**, under a read the principal is authorized for at the source |

**And eight more, to be closed in the same draft:** B-2's single answer is not reached (the put pre-check's 403,
`incomplete_walk` and malformed-path answers come first, and "alike" needs **byte-identical bodies** including chain-error
markers) · `dry_run` must run admission identically · legitimate flows break as drafted (pull and push integration, the
`fetch-diff` follow omitting unchanged trie nodes, a three-way merge's synthesized entity) · missed disclosures
(`EXTENSION-TREE` §4.2 `diff` has no path-level authorization; REVISION `diff`; `cherry-pick`'s parent ladder; HISTORY
rollback's `not_in_history`) · `included` is stored before any check (`EXTENSION-TREE` §5.4) · road 3's tree and path
canonicalization are ambiguous · road 2 is a snapshot-equality oracle for a put-only caller · a chain's authority must be
cited from the §6.8 table, and *supplied* means supplied **by the principal**.

**Direction for DRAFT 2, ruled:** state the invariant once, at the dereference — **a caller-named hash is admitted, served
or followed only when the principal supplied it in the operation or may already read it** — and make each site (binding,
serving, reference-following, answering) an instance of that one rule. §8's *"extract's `since`"* is stale (withdrawn at
TREE 3.15) and is dropped.


# PROPOSAL — a trie key is routed by its own bytes, and no peer normalizes it

**Status:** **IMPLEMENTED — folded at `EXTENSION-TREE` 4.19 (2026-12-09; §6).** Was: DRAFT 1 — 2026-12-08. For build. It folds when two implementations, one of which normalized before, compute
one root for the §4 fixtures.
**Tier:** extension.
**Proposes:** `EXTENSION-TREE` §3.1 (four sites), §3.4.2 pseudocode, §3.7.1's precondition and §12.1's parameter list: the
term `canonical-normalize` leaves, and the routing input is the key's UTF-8 bytes as bound. Minor: a `MUST` is restated
without the undefined term.
**Configuration space:** adds none.
**Rests on:** `ENTITY-CORE-PROTOCOL` §1.4 (a path segment, with no Unicode normalization in it) · `EXTENSION-TREE` §3.1
(routing by `SHA-256` of the relative key), §3.7.1 (a subset's root, rebuilt the same by every implementation).
**Origin:** an application seat's bundle-name implementation, which routed raw keys, found that one reference
implementation applies NFC before routing and the other two do not. Read in each implementation's trie source.
**Term:** none new. One undefined term leaves.

---

## §0 The verdict

| id | change | home |
|---|---|---|
| **K1** | **The routing input is `UTF-8-bytes(relative_key)`, exactly as bound `[MUST]`.** No peer normalizes, case-folds or otherwise rewrites a key before routing, storing or comparing it | TREE §3.1, §3.4.2, §3.7.1, §12.1 |
| **K2** | **A convention that wants one spelling per name pins it at its own prefix**, before the bind. The tree never does | TREE §3.1 (a sentence) |

## §1 The defect

`EXTENSION-TREE` routes a key by `SHA-256(UTF-8-bytes(canonical-normalize(relative_key)))` at seven sites, and says
*"canonical-normalize follows the existing rules in the spec (see §5.4 and `ENTITY-CORE-PROTOCOL` §5.4)"*. **Neither
§5.4 defines a normalization**: TREE §5.4 is the merge algorithm, and core §5.4 is pattern matching. So the term has
no definition, and the implementations read it two ways:

| reading | routing input | where read |
|---|---|---|
| identity | the key's bytes as bound | two kernels' trie source: the function is documented as a pass-through *"because paths are already canonical upstream"* |
| NFC | `unicodedata.normalize("NFC", key)` | the third kernel's trie source, citing *"core protocol §5.4"* |

For every key already in NFC — all ASCII keys among them — the two readings agree, which is why no conformance run has
seen it. **For a key holding a decomposed character they route differently, so the two trees have different roots for
the same bindings.** Every root built over such a key diverges: a version root, a held bundle's name, a §3.7.1 subset
root. This is the cross-peer seam collapse in its usual form: each implementation is consistent with itself.

## §2 The design

**Identity, not NFC, for three reasons.**

1. **The core does not normalize a path** (§1.4). A tree that routes by a normalized key while binding the raw one
   treats two distinct paths, composed and decomposed, as one routing key and two bindings. That is not wrong, but it
   is a second notion of path equality that nothing else in the system has.
2. **NFC is not a fixed function.** Unicode's stability policy fixes the normalization of assigned characters only. A
   key holding a code point unassigned in one implementation's Unicode tables and assigned in another's can normalize
   differently, so two correct implementations can disagree on a root. The identity has no tables.
3. **The layer that has a reason to normalize already does it.** A convention that keeps a person's names pins NFC at
   its own prefix (`APP-CONVENTION-FILE-BUNDLE` §2 permits this, and the person's-files convention does it), and the
   file-bundle convention forbids its producers to normalize so a bundle holding both spellings keeps two entries. Both
   are decisions about names, made above the tree.

**What this costs.** Nothing that was correct changes: for NFC keys the root is unchanged. One implementation's roots
change for non-NFC keys, and none of its conformance vectors holds one.

## §3 Proposed text

**TREE §3.1, the parameter bullet:**

> - Hash function: SHA-256, input is `UTF-8-bytes(relative_key)` per §3.3, **the key exactly as bound `[MUST]`**. No
>   implementation normalizes, case-folds or otherwise rewrites a key before routing it, storing it or comparing it. A
>   convention that wants one spelling per name rewrites the name before it binds, at its own prefix.

**TREE §3.1, the routing sentence of the node paragraph, the fixture #2 sentence, and the *relative_key, not the absolute
path* paragraph:** replace `UTF-8-bytes(canonical-normalize(relative_key))` with `UTF-8-bytes(relative_key)`, and in the
last replace *"Canonical-normalize
follows the existing rules in the spec (see §5.4 and `ENTITY-CORE-PROTOCOL` §5.4)"* with *"The key is not normalized
(§3.1)."*

**TREE §3.4.2 pseudocode, step 1:** `hash_bytes = SHA-256(UTF-8-bytes(relative_key))`.

**TREE §3.7.1, the precondition:**

> **Precondition:** all peers reconstructing R_{S'} use the keys exactly as bound (§3.1), both for routing and for
> filtering by prefix. A peer that rewrote a key would filter to a different subset and reconstruct a different root.

**TREE §12.1, the parameter bullet:** `hash input = UTF-8-bytes(relative_key)`, the key exactly as bound.

## §4 The checks this moves

| row | setup | before | after |
|---|---|---|---|
| **TK-1** | one binding at a key holding `e` + U+0301 (decomposed), at the empty prefix | two roots across the kernels | **one root**, routed by the decomposed bytes |
| **TK-2** | two bindings, at the composed key (U+00E9) and the decomposed key, to different entities | two roots | one root; **two bindings**; each `get` returns its own entity |
| **TK-3** (control) | the same as TK-1 with an ASCII key | one root | one root, unchanged |
| **TK-4** | a §3.7.1 subset root over TK-2's bindings filtered by a prefix the decomposed key is under | two roots | one root |

## §5 Open, for the attack

1. **Bucket order.** Within a bucket, entries are ordered by key. That order must also be over the bound bytes; the
   fold checks each implementation's bucket sort against TK-2.
2. **Other readers of a key.** Any operation that compares keys (prefix filtering, `list`, a grant pattern's match) is
   reached by K1. A fold enumerates them by subject, never by the token.

## §6 Folded — 2026-12-09

**K1 and K2 fold at `EXTENSION-TREE` 4.19**, in the cut that folds `EXTENSION-CONTENT` 3.9.

| item | site |
|---|---|
| K1 | §3.1 (the node paragraph's routing sentence, the hash-function parameter, fixture #2's sentence, the *relative_key* paragraph), §3.4.2 step 1, §3.7.1's precondition, §12.1's parameter bullet |
| K2 | §3.1's hash-function parameter: *a convention that wants one spelling per name rewrites the name before it binds* |
| §5 item 1 (bucket order) | §3.1's bucket-sort invariant: **bytewise over the key's UTF-8 bytes exactly as bound** |

**The fold condition, as met:** py, the implementation that applied NFC, stopped normalizing and passes TK-1…TK-4;
go and rust, which never normalized, pass them too. **Go's TK-2 adds a key, `"f48"`, that shares the decomposed key's
level-0 bucket** (go R-T3): the composed and decomposed spellings never share one, so TK-2 as drafted could not judge
bucket order. Py reports its old test passed an NFC sort inside a bucket that only `"f48"` catches. **Accepted into the
row.**

**§5 item 2, the other readers of a key, by subject:** prefix filtering (§3.7.1, now stated), and a grant pattern's match,
which is the core's pattern matching over paths (`ENTITY-CORE-PROTOCOL` §5.4) and normalizes nothing (§1.4).

**What the fold carries that no kernel has built:** nothing.

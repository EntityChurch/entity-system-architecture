# System Revision Extension

**Version**: 3.23
**Status**: Active
**Depends**: ENTITY-CORE-PROTOCOL.md (0.8.4.15+), EXTENSION-TREE.md (v3.3+), SYSTEM-COMPOSITION.md (v1.5+)
**Optional**: EXTENSION-HISTORY.md (v1.0+) — enriches versioning with per-path detail
**Optional**: EXTENSION-SUBSCRIPTION.md (v3.4+) — cross-peer version following (see §6.3)
**Optional**: EXTENSION-CONTINUATION.md (v1.2+) — cross-peer version following (see §6.3)

**The dependency contract** (per `GUIDE-EXTENSION-DEVELOPMENT.md` §3.3 — *"an implementer scanning
the spec should be able to answer 'what does installing this extension touch' from the header
alone"*). Every entry below is derived from this document's own sections, cited beside it.

**Used by (informative)** — eleven other extension specs cite this one:
- `EXTENSION-TRANSACTION` — §7.3, and it is the interaction most likely to surprise: **a transaction
  with N bindings produces N intermediate version entries**, because auto-version fires per write.
- `EXTENSION-CLOCK` — with HLC the `lww` merge strategy (§5) becomes causally meaningful rather than
  wall-clock dependent.
- `EXTENSION-HISTORY` — the complement, not a competitor: **between two revision entries, history
  shows every individual write.**
- `EXTENSION-TREE` · `EXTENSION-CONTENT` · `EXTENSION-RELAY` · `EXTENSION-REGISTRY` ·
  `EXTENSION-NETWORK` · `EXTENSION-SUBSCRIPTION` · `EXTENSION-CONTINUATION` ·
  `EXTENSION-ENCRYPTION`.

**Owned namespaces:**
- `system/revision/` **(closed)** — the largest occupancy in the family. `entry` (the version
  entity) · `head` and `{prefix_hash}/head` · `branches` and `active-branch` · `config` ·
  `conflict` / `conflicts` · `merge-config` · `merge-request` / `merge-response` ·
  `cascade-warning` · `status` · plus a params/result pair for each of the nineteen §4 operations.

**Owned `properties.kind` values:** none. This extension defines no `kind` and claims no row in the
kind-ownership table (`EXTENSION-ATTESTATION.md` §3.2).

**Owned handler ops** — handler at pattern `system/revision` (§4), nineteen operations:
`commit` · `log` · `status` · `diff` · `checkout` · `branch` · `tag` · `merge` · `merge-config` ·
`revert` · `cherry-pick` · `resolve` · `find-ancestor` · `config` · `fetch` · `fetch-diff` ·
`fetch-entities` · `push` · `pull`.

**Extension points exposed:**
- **The merge-strategy framework (§5)** — strategies are pluggable; `lww` is the built-in whose
  quality depends on which clock is installed.
- **The external-system bridge (§10)** and the transfer protocol (§7).

**Extension points consumed:**
- **`EXTENSION-TREE` (v3.3+) and `SYSTEM-COMPOSITION` (v1.5+) — both hard dependencies.** §6.1's
  efficient path SHOULD use TREE §5's trie-diff primitive: the `removed` set is exactly the
  deletion-marker candidate set, at O(changes × depth) rather than O(paths in scope).
- **The emit pathway at POSITION 7, as auto-version, under the stable consumer name
  `"revision/auto-version"`** (§6.1, §6.3; `SYSTEM-COMPOSITION.md` §2.7A). **The name is normative** —
  implementations MUST use it in cascade-halt responses and peer audit.
- **The cascade-halt contract, and its consequence is the one to design against (§6.3).** On
  persistent infrastructure failure the auto-version consumer returns non-200, which **halts the
  containing cascade**: subsequent Phase 1 consumers are skipped, **the binding update is NOT
  reversed**, and the originating `tree:put` returns **207** with a `system/tree/partial-result`
  naming the halting consumer. That is a deliberate consistency-over-availability trade.

> **What an observer sees during a merge (§4.4.4, §6.1).** A merge, a `pull`, a `cherry-pick`, a
> `revert` and a push integration are each one act and record one version: their bindings land with
> auto-version suppressed for their own prefix, and head advances once, after the last binding. A
> subscriber on `system/revision/{H}/head` sees one advance per act.
**Encoding**: ENTITY-CBOR-ENCODING.md (ECF)

---

> **Path notation.** Paths in this document use peer-relative notation (without leading `/{peer_id}/`). All peer-relative paths resolve to the local peer's namespace: `system/tree` means `/{local_peer_id}/system/tree`. Every path in the entity tree is absolute at rest — rooted at a peer identity. See ENTITY-CORE-PROTOCOL.md §1.4 for the path model. Cross-peer examples use absolute paths with explicit peer identities.
>
> **Prefix convention.** The `prefix` field in revision config entities stores absolute paths (e.g., `/{peerA}/project/`). All revision operations that accept a `prefix` parameter resolve it to absolute via standard path resolution (V7 §5.4) before computing the prefix hash: a prefix without a leading `/` resolves to the local peer's namespace; a prefix with a leading `/` is used as-is. To operate on any prefix outside the local peer's namespace, callers MUST provide the full absolute path. Peer-relative notation in this document is a documentation convenience; stored and hashed prefixes are always absolute.

## 1. Overview

This extension provides versioning, merge, and peer-to-peer synchronization for entity trees. It builds on the tree extension's structural primitives (snapshot, diff, merge, extract) and adds version semantics: a directed acyclic graph (DAG) of versions, a merge strategy framework, and a sync protocol for coordinating state between peers.

### 1.1 Scope

This extension covers:

- **Versions** — content-addressed trie roots with parent lineage
- **Version DAG** — history traversal, common ancestor finding, divergence detection
- **Merge framework** — per-path configurable merge strategies with handler delegation
- **Conflict representation** — conflicts as entities, not blocking state
- **Sync protocol** — version negotiation, delta transfer, integration between peers
- **Auto-versioning** — automatic version creation on writes to configured prefixes

This extension does **not** cover:

- Per-path transition recording (history extension)
- Content chunking for large entities (content extension)
- Real-time collaborative editing (application-level, uses merge framework)
- Working copy / filesystem integration (implementation-specific)

### 1.2 Design Principles

**Build from entity primitives.** Versions are entities. The version DAG is entities referencing entities by hash. Snapshots are tree extension entities. No new primitives — only new entity types and a handler.

**Snapshot-based, not patch-based.** Each version references a complete trie root (tree state). Diffs are computed, not stored. This matches the entity tree's architecture (bindings are current state, not change logs).

**Conflicts as side-channel metadata.** When merge cannot resolve a path, the local entity stays at the path and a conflict entity is stored at a system path (`system/revision/conflicts/`). The document never disappears — handlers reading the path get the real entity, not conflict metadata. Resolution replaces the entity at the path and removes the conflict entry.

**Prefix-scoped versioning.** Versions cover a subtree prefix, not the entire tree. Different prefixes have independent version histories. You version what matters.

**Three-way merge as default.** The most widely understood merge algorithm. CRDT and custom merge strategies plug into the same framework.

**CRDT is a merge algorithm, not a storage format.** Entities are regular entities. CRDT logic is invoked during merge to resolve conflicts. No persistent CRDT metadata.

**Metadata is tree content.** The version entry is purely structural — trie root + sorted parents. Commit metadata (author, timestamp, message) is stored as entities at paths in the tree, managed by application convention. The version system is agnostic to what's in the trie.

**Immutable once shared.** Local versions can be rewritten (creates a new version). Once a version has been synced to another peer, it's effectively immutable — the version hash has been observed externally.

### 1.3 Relationship to Tree Extension

The revision extension uses four tree extension operations:

| Tree Operation | Version Usage |
|----------------|-----------|
| `snapshot` / `build_trie` | Captures tree state as a trie root — the version's content reference |
| `diff` | Computes what changed between two versions' trie roots |
| `extract` | Bundles entities for transfer between peers |
| `merge` | Applies incoming trie content into the local tree |

The version workflow: `build_trie → (version entity) → diff → extract → merge`

View trees (tree extension §8) provide capability-scoped versioning: a peer sees only what their capability allows them to see.

---

## 2. Types

### 2.1 Version Entity

The fundamental unit of the version DAG:

```
system/revision/entry := {
  fields: {
    root:    {type_ref: "system/hash"}
              ; Content hash of the trie root node (system/tree/snapshot/node)
    parents: {array_of: {type_ref: "system/hash"}}
              ; Parent version hashes, sorted by hash value.
              ; 0 = initial. 1 = linear. 2+ = merge.
  }
}
```

Two fields. The version entry is the minimal structural DAG node: what's in the tree (trie root) + what came before (parents).

**Content-addressed.** The version's `content_hash` is computed per ENTITY-CORE-PROTOCOL.md §1.2 using the peer's configured `content_hash_format` over the canonical encoding of `{type: "system/revision/entry", data: ...}`. Parents are in data, so they're included in the hash. The version DAG has cryptographic integrity — a version's ancestors cannot be altered without changing its hash. With only two fields — both deterministic — two peers using the same `content_hash_format` and performing the same merge produce the exact same version entry hash (two peers on different formats produce different hashes for the same logical version — the v7.66 §5.3 expectation, not a bug).

**Location-independent.** The version entry contains no prefix, author, timestamp, or message. The same content at different mount points (`A/data/project/` and `B/projects/myproject/`) shares version entries and version history. The prefix lives externally in the head pointer (see §3.1). This is the git model — the commit hash does not include the working directory path.

**Metadata is tree content.** Commit metadata (author, timestamp, message) is stored as entities at paths in the tree, managed by application convention. The version system is agnostic to what's in the trie. See §1.2.

**Sorted parents.** The `parents` array MUST be sorted by hash value (lexicographic comparison of binary hash representation). Without sorting, parent order reflects which side was "local" vs "remote" — a per-peer distinction that would produce different hashes for the same merge. The sort is deterministic, simple, and consistent with CBOR array encoding.

**Parent semantics:**

| Parents | Meaning |
|---------|---------|
| `[]` (empty) | Initial version — first commit |
| `[V]` (one) | Linear update — no sorting needed (one element) |
| `[V_a, V_b]` (two, sorted) | Merge — reconciling two divergent branches |
| `[V_a, V_b, V_c, ...]` (n, sorted) | N-way merge — reconciling multiple branches |

### 2.2 Conflict Entity

Stored at a **system path** when merge cannot automatically resolve divergence. The entity at the conflicting path is NOT replaced — the document stays visible.

```
system/revision/conflict := {
  fields: {
    path:     {type_ref: "system/tree/path"}
               ; Trie-relative path within the prefix where the conflict exists
    base:     {type_ref: "system/hash", optional: true}
               ; Common ancestor entity hash (absent for create/create conflicts)
    local:    {type_ref: "system/hash", optional: true}
               ; The side bound at the path: at an edit against an edit,
               ; `low` by §4.4.4's order at a path (under `deterministic`, the
               ; smaller content hash); at a delete against an edit, the edit
    remote:   {type_ref: "system/hash", optional: true}
               ; The other side's entity. Absent when that side deleted the path.
    strategy: {type_ref: "primitive/string"}
               ; The merge strategy that was attempted
    caller_side: {type_ref: "primitive/string"}
               ; "local" or "remote": which side the head of the peer that
               ; ran the merge binds at the path
    version_local:  {type_ref: "system/hash"}
                     ; The head whose side is `local`
    version_remote: {type_ref: "system/hash"}
                     ; The head whose side is `remote`
    supersedes: {type_ref: "system/hash", optional: true}
                 ; Content hash of the conflict entity this replaces.
                 ; Present when a new merge produces a conflict at a path
                 ; that already has an unresolved conflict. The prior
                 ; conflict entity remains in the content store.
  }
}
```

**Side-channel storage.** Conflict entities are stored at `system/revision/{H}/conflicts/{relative_path}` (where `{H}` is the prefix hash per §3.1), NOT at the conflicting path itself. **The entity at the path is the `local` side, which is the caller's side only when `caller_side` is `local`. Both sides stay reachable: the other through `remote` and through history.** Under `deterministic` the side bound is chosen from the two entities alone (§4.4.4, *The order at a path*), so every peer that meets the same two entities binds the same one, whichever pair of heads and whichever order of merges brought them together, and never by which peer ran the merge; `caller_side` tells the reader which side is theirs `[MUST]`. The conflict entity is peer-local, so naming the caller's side changes no version hash.

```
; Before merge:
project/config.toml                              → hash_of_local_config

; After merge with conflict:
project/config.toml                              → hash_of_local_config  (unchanged!)
system/revision/{H}/conflicts/config.toml             → hash_of_conflict_entity
```

Handlers reading `project/config.toml` get the config entity — they work normally. Only version-aware handlers/UIs check `system/revision/{H}/conflicts/` to discover and present unresolved conflicts.

**Resolution.** Put the resolved entity at the path (`project/config.toml`), then remove the conflict entry from `system/revision/{H}/conflicts/`. The resolve operation (§4.4.5) handles both steps atomically.

**Conflicts are peer-local.** Conflict entities at `system/revision/conflicts/` are stored under the `system/` prefix, outside the version's prefix scope. They are NOT included in version snapshots and are NOT synced to other peers. Conflicts are local working state — the version DAG records the merge (with both parents), but the conflict metadata is for local resolution only. If a peer receives a merge version, it gets the merged snapshot (with the `local` side at conflicted paths) but not the conflict entities, and records its own, per §4.4.4's fast-forward rule.

**Stacking conflicts.** When a merge produces a conflict at a path that already has an unresolved conflict (from a prior merge), the new conflict supersedes the old one. The `supersedes` field links the new conflict to the old conflict entity (which remains in the content store). The conflict at the system path always reflects the most recent merge's divergence. Prior conflict entities are reachable via the `supersedes` chain.

### 2.3 Merge Configuration

Per-path-pattern configuration for merge strategies:

```
system/revision/merge-config := {
  fields: {
    pattern:              {type_ref: "system/tree/path"}
                           ; Path pattern (glob)
    strategy:             {type_ref: "primitive/string"}
                           ; Strategy name — the §2.3 built-in table:
                           ;   "three-way", "source-wins", "target-wins",
                           ;   "lww", "keep-both", "manual", or "handler"
                           ;   (custom dispatch: sentinel + the `handler` field
                           ;    below; NOT a bare path — corrected v3.9)
    handler:              {type_ref: "system/tree/path", optional: true}
                           ; Custom merge handler path (for strategy = handler path)
    deletion_resolution:  {type_ref: "primitive/string", optional: true}
                           ; Deletion-vs-entity resolution strategy (v3.1, A4).
                           ; Default "preserve-on-conflict"; also "deletion-wins",
                           ;   "three-way-fallthrough", "deterministic", or a handler path.
                           ; "lww" and "keep-both" MUST be rejected at config-write time.
  }
}
```

Stored at `system/revision/config/merge/path/{name}` (per-path) or `system/revision/config/merge/type/{type_name}` (per-type). See §5.1 for the merge resolution cascade. See §3.1.1 for the complete path inventory.

**Built-in strategies:**

| Strategy | Behavior |
|----------|---------|
| `three-way` | Diff3 with common ancestor. Auto-merge non-overlapping changes. Conflict on overlap. |
| `source-wins` | Take the `remote` side for conflicting paths: under `deterministic`, `high` (§4.4.4, *The order at a path*); under `caller-perspective`, the incoming version |
| `target-wins` | Take the `local` side for conflicting paths: under `deterministic`, `low`; under `caller-perspective`, the caller's own version |
| `lww` | Last-write-wins — compare version timestamps, take the newer one |
| `keep-both` | Merge the two entities field by field as `three-way` does. Where that leaves a conflict on a field named in `keep_both_fields` (default: every field), bind one side at the path and the other beside it. Which side keeps the path is decided by `keep_both_order` when given, and otherwise by the deterministic order (§2.4) |
| `manual` | Always create a conflict entity, even for auto-resolvable changes |

**`lww` is accepted and MUST NOT resolve `[ruled 2026-08-14, v3.10]`.** Routed by `entity-core-go` while
building v3.9's write-time validation, who observed that `lww` and `handler` are offered by this table
and dispatched by no implementation. Splitting their pair, because the two are not the same kind of gap:

| Row | Kind of gap | Ruling |
|---|---|---|
| `lww` | **spec gap.** §5.2's arm read `lww_resolve(local_hash, remote_hash)` — a helper **defined nowhere in this corpus** — over a comparison basis this document's own `deletion_resolution` rejection says is unavailable: *"real LWW requires commit-metadata not currently spec'd."* The table therefore offered a strategy the spec elsewhere says it cannot support | **Stays in the vocabulary; MUST degrade to a conflict entity.** An operator may write it and `400 invalid_strategy` does not fire, so the pinned rejection contract does not churn. **Waits on:** a specified comparison basis. Deliberately **not invented here** — a guessed basis is a per-implementation convergence bug, and application-layer LWW is available today through `handler` |
| `handler` | **implementation gap, not a spec gap.** §5.3 fully specifies the delegation (`merge-request` → `merge-response`) and §5.2 has always carried a working dispatch arm for it. Nothing has built it | **No spec change.** It is dispatchable as written; the cohort owes the build |

- **An accepted-but-unresolvable strategy MUST degrade to a conflict entity `[MUST]`.** It MUST NOT
  auto-resolve on an unspecified basis, and it MUST NOT be swept into an unknown-strategy default arm.
  Whether a peer writes a conflict entity or silently picks a side is directly cross-peer-observable,
  and it is the difference between a recorded divergence and lost data.
- **The named arm is the point, and it is not a style preference.** v3.9's defect survived because a
  config carrying this spec's own documented default reached a silent `default` arm; a strategy that
  falls into `default` is indistinguishable from a strategy nobody has heard of. *(Argument routed by
  `entity-core-go` and adopted; the `lww`/`handler` split above is arch's, and it means their `handler`
  arm can dispatch rather than degrade whenever they build §5.3.)*

**KeepBoth path naming.** The `keep-both` strategy creates a second binding beside the path. Its last segment is `{stem}.keep-both-{hex8}{ext}`, where `{ext}` is the segment's final `.`-suffix, if it has one, and `{stem}` is the rest of the segment; a segment with no `.`, or whose only `.` is its first character, is followed by `.keep-both-{hex8}` (`notes.txt` → `notes.keep-both-{hex8}.txt`; `.profile` → `.profile.keep-both-{hex8}`; `Makefile` → `Makefile.keep-both-{hex8}`). **`hex8` is the first 8 lowercase hex characters of the content hash digest (the bytes after its format code) of the entity that does not keep the path `[MUST]`.** It provides a deterministic, unique suffix independent of peer identity and of hash format. Under deterministic merge ordering, "local" and "remote" are assigned by hash comparison, not by peer — using peer IDs in the path name would be misleading. The `.keep-both-` infix distinguishes these entries from conflict entities (which use `system/revision/conflicts/`). KeepBoth only applies to edit-vs-edit conflicts (both sides non-null). **A deletion marker is never ranked, never copied, and never bound at a path while an edit of that path is kept `[MUST]`**: a delete against an edit that `three-way-fallthrough` sends to `keep-both` binds the edit at the path, keeps nothing beside it, and writes no conflict entity (§5.1). The only content in a delete against an edit is the edit.

**KeepBoth bindings are versioned.** The additional binding at the `.keep-both-` path falls under the prefix and is included in the version snapshot. Subsequent merges see it as a normal binding. If a future merge also produces keep-both at the same original path, a new `.keep-both-{different_hash_prefix}` binding is created — keep-both paths accumulate until manually cleaned up or until a different strategy resolves the divergence.

**KeepBoth's field merge and order `[MUST]`.** Two fields decide `keep-both`, each given per call (`merge-params`, `pull-params`) or by the merge base's rule record (§2.3a), in §5.1's precedence:

- **`keep_both_fields`** (`array_of: primitive/string`) names the fields whose conflict keeps both. An empty list, or one holding an entry that is not a `primitive/string`, is read as absent: every field. Where the field merge leaves conflicts and none is on a named field, **one entity is bound at the path**: each conflicting field from the side that would keep the path, every other field as the field merge decided. Nothing is kept beside it.
- **`keep_both_order`** (`primitive/string`, a field name). The entity whose rank carries the greater unsigned value in that field keeps the path. When either side lacks the field, the values are equal, or a value is not a `primitive/uint`, the deterministic order decides: **`low` keeps the path and `high` goes beside it (§4.4.4, *The order at a path*), whatever a peer's own `merge_order` setting says.**
- **`keep_both_order_beside`** (`primitive/string`). When given, the rank of the entity a side binds at the path is read from that side's head: the entity bound at the smallest key, compared as bytes, under `{prefix}{keep_both_order_beside}{entity_hex}/`, where `{entity_hex}` is the colliding entity's content hash in the floor format, as a derive-to-meet segment (`SPECIFICATION-FORMAT` §8.4.6). Its `data`'s `keep_both_order` field is the rank. When it is not given, the field is read from the colliding entity's own `data`. The value is a path relative to the prefix, ending in `/`, with no empty, `.` or `..` segment and no leading `/`; any other value is read as absent, so the read never leaves the prefix. Nothing under the beside path is merged differently: it is ordinary tree content, merged by the same call's rules, and the read happens against each side's head before that content is bound.

**Custom strategies `[corrected v3.9]`.** `strategy: "handler"` — the sentinel — with the handler path in the companion **`handler`** field (e.g. `{strategy: "handler", handler: "app/merge/text-handler"}`). The revision handler delegates content-level merge to that handler, which receives base, local, and remote entities and returns a merged entity or conflict.

**The sentinel without its companion path MUST be refused at config-write `[v3.11]`.** A config carrying `strategy: "handler"` with the `handler` field absent or empty MUST be rejected with **`400 invalid_strategy`**, and no binding may land. The enforcement site is the §4.4.18 `merge-config` operation — the same write-time site as the `lww` / `keep-both` rejections above, and for the same reason: a config naming the sentinel with no path can never dispatch, and read-time validation can only collapse it silently, never reject it. See §4.4.18 for the pseudocode and the conformance vector.

> **This paragraph previously read *"when `strategy` is a handler path"*, and that reading is retracted.** Two encodings of custom dispatch were live in this document at once: a *closed enumeration plus a `handler` path field*, and *any path string as the strategy value*. §5.2's `apply_strategy(strategy, …, handler_path)` takes the two as separate arguments and branches on `strategy == "handler"`, so the sentinel is the one the algorithm implements — and it is the only one compatible with §2.3's **write-time strategy-rejection contract** (`400 invalid_strategy`), which cannot exist over a value set that admits any path string. The open-value reading is the leg that goes.

> **The merge-strategy vocabulary is the built-in table above, and it disagreed with itself in three places `[ruled 2026-08-14]`.** Found by the corpus coherence gate, not by review. The table names `three-way` / `manual`; §5.2's dispatch branched on `field-level` and had no `manual` arm; the per-type config block declared `"field-level" | … | "handler"` and omitted both `three-way` and `manual`. **`field-level` is the name of the algorithm §5.2 runs, not of a strategy an operator may select** — so a config carrying `strategy: "three-way"`, this spec's own documented default and the value used in its own §4.4.18 and merge-params examples, reached the dispatch's `else` arm and silently degraded to a conflict entity. All three sites now read from the table. Because `400 invalid_strategy` is pinned at config-write time, the disagreement was directly cross-impl-observable: which values a peer rejects depended on which of the three lists its implementer read.

**Deletion-vs-entity resolution (v3.1, Amendment 4).** When the three-way merge classifies a (local, remote) pair as "both changed differently" and exactly one side is a deletion-marker binding (per §4.4.4 and ENTITY-NATIVE-TYPE-SYSTEM.md §4.9 `system/deletion-marker`), the `deletion_resolution` strategy applies. Default is `preserve-on-conflict`. Strategies:

| `deletion_resolution` | Behavior |
|---|---|
| `preserve-on-conflict` (default) | The entity supersedes the deletion marker; the delete is silently discarded; no conflict entity written. Recommended for collaborative-edit workflows where edit preservation is the priority. |
| `deletion-wins` | The deletion marker supersedes the entity; sticky delete; no conflict entity written. Recommended for security-sensitive workflows where delete intent MUST be respected (access-control revocation, etc.). |
| `three-way-fallthrough` | Falls through to the path's strategy. Where that leaves the delete against the edit open, **the edit stays at the path `[MUST]`**, and a conflict entity is written at `system/revision/{H}/conflicts/{path}` whose `local` is the edit and whose `remote` is absent, recording the base, the strategy attempted, and the version inputs (§2.2); the delete is a one-step answer to it (`resolve` with the deletion). Under `keep-both` the edit holds the path and no conflict entity is written (*KeepBoth path naming*). For workflows that want explicit conflict signaling. |
| `deterministic` | Content-hash ordering between the entity hash and `CANONICAL_DELETION_MARKER_HASH`. **Direction (v3.3):** the **lower** of `entity_hash` and `CANONICAL_DELETION_MARKER_HASH` under byte-wise lexicographic comparison wins. Convergent but arbitrary — the winner depends on byte-ordering, not semantics. No conflict entity written. |
| Custom handler path | Application-defined. Same framework as the `strategy` field. |

**Honest framing.** Neither `preserve-on-conflict` nor `deletion-wins` is "lossless" — both silently drop one operator's signal in concurrent edit-vs-delete: `preserve-on-conflict` drops the DELETE signal (the delete vanishes after the concurrent edit syncs back); `deletion-wins` drops the EDIT signal (the edit vanishes after the concurrent delete syncs in). The default is chosen for collaborative-edit workloads (users actively editing; surprise edit-loss is more disruptive than surprise resurrection). Operators with different priorities pick a different strategy explicitly.

**Rejected values.** `keep-both` is NOT a valid value for `deletion_resolution`. Per §193 of this spec, KeepBoth only applies to edit-vs-edit conflicts; delete-vs-edit falls through to conflict entities — "keeping both" when one side is a deletion is not meaningful. Implementations encountering `deletion_resolution: keep-both` MUST reject with `invalid_strategy` at config-write time. `three-way-fallthrough` provides the conflict-entity semantic operators might have wanted from `keep-both`.

`lww` is NOT a valid value for `deletion_resolution`. Real LWW requires commit-metadata not currently spec'd; canonical deletion markers (ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) cannot carry timestamps without breaking the DAG convergence property. Implementations encountering `deletion_resolution: lww` MUST reject with `invalid_strategy` at config-write time. Application-layer LWW remains available via custom-handler.

**Deletion-vs-deletion at the same path is not a divergent case** — both sides produce the same canonical hash (the marker is canonical); the three-way classification is "same on both sides," not "both changed differently."

**Handler-owned namespace (v3.3, D1).** `system/revision/config/merge/{path,type}/*` is a **handler-owned namespace**. The canonical write path is the `merge-config` handler operation (§4.4.18) — that's where the strategy-rejection contract above (`lww` / `keep-both` rejected at config-write time with `400 invalid_strategy`) is enforced, where field-shape validation runs, and where audit / future-evolution hooks live. Operator capabilities granting `system/tree:put` on this namespace are a **deployment misconfiguration** rather than a protocol-supported write path — they bypass the handler op and therefore bypass the strategy-rejection contract, allowing invalid persisted values that read-time defensive validation can only collapse (silently dropping the operator's intent) rather than reject (returning a clear error). Default operator-capability scopes SHOULD NOT include `system/tree:put` on this namespace; see `GUIDE-CAPABILITIES.md` §8.1 ("Broad `tree:put` on a system handler namespace") and §5 ("Per-extension coherent capability checklist") for the deployment posture. This declaration anchors the existing guide guidance to a specific spec namespace.

### 2.3a The Rule Record `[MUST]`

A prefix that more than one peer merges needs one rule for its conflicting paths, and peer-local configuration (§2.3's per-path and per-type entries, §2.4) is never synced, so two peers configured differently would merge one pair of heads two ways. **A prefix carries its rule inside itself**, in a record every peer holding its history holds:

```
system/revision/merge-rule := {
  fields: {
    rules:                  {array_of: "system/revision/merge-config"}
                             ; each entry as §2.3: pattern (trie-relative), strategy,
                             ; handler, deletion_resolution. First match wins
    keep_both_fields:       {array_of: "primitive/string", optional: true}   ; §2.3
    keep_both_order:        {type_ref: "primitive/string", optional: true}   ; §2.3
    keep_both_order_beside: {type_ref: "primitive/string", optional: true}   ; §2.3
  }
}
```

- **Where it binds.** A prefix carries one by binding it at the **trie-relative path `.merge-rule`, at the prefix's top level only**. A `.merge-rule` in a directory inside the prefix (`notes/.merge-rule`) is an ordinary path and is never read as a rule. The name is reserved by this extension; a convention that projects the prefix as files lists no binding at that path and refuses a file of that name there.
- **Which version supplies it.** A merge reads the record **from the merge base (§3.3), never from either head** (§5.1 step 0). Both peers compute the same merge base, so both read one rule with no coordination. A change to the record takes effect at the first merge whose base contains it.
- **What counts.** The record is written by an ordinary tree `put` and arrives inside another peer's versions, so no write-time check can be relied on: **the merge validates it when it reads it.** An entity at `.merge-rule` whose type is not `system/revision/merge-rule` is no rule record. A deletion marker bound there is no rule record. An entry that §2.3's rejection contract would refuse is skipped, and so is an entry whose `strategy` is absent or not one §2.3 names. A record whose `rules` is malformed is still a record, and every path takes the default three-way. A `keep_both_*` value of the wrong type, or a `keep_both_order_beside` that §2.3 would read as absent, is read as absent. A skipped entry decides nothing, and the path goes on to the next entry. Every peer skips the same entries, so skipping does not split a merge.
- **An entry that matches the path and names no `deletion_resolution`** decides the path, and a delete-against-edit takes §2.3's default. A later entry is never consulted for a missing field.
- ⛔ **A rule record never names a handler.** An entry with `strategy: "handler"`, an entry carrying a `handler` member whatever its `strategy`, or a `deletion_resolution` that is a handler path, is skipped. The record is data another party wrote into a shared history; a handler path in it would be resolved at the follower and dispatched under the follower's authority, with entity hashes the remote chose. Which handler code runs on a peer is that peer's own configuration (§5.1 steps 1 and 2).
- **Who may write it: whoever may write the prefix.** That is no new power: such a party can already rewrite every path in the prefix. The rule chooses only among deterministic built-in strategies and deletion resolutions, for paths both sides changed, in a merge the follower chose to make (§6.3).

### 2.4 Version Configuration

Per-prefix version behavior:

```
system/revision/config := {
  fields: {
    prefix:       {type_ref: "system/tree/path"}
                   ; Absolute tree path of the subtree to version.
                   ; Peer-relative input is resolved to absolute on config
                   ; write via standard path resolution (V7 §5.4).
    exclude:      {array_of: {type_ref: "primitive/string"}, optional: true}
                   ; Glob-style path patterns relative to `prefix`.
                   ; Examples: `ephemeral/*`, `*.cache`.
    exclude_types: {array_of: {type_ref: "primitive/string"}, optional: true}
                   ; Entity types to exclude from versioned tries and transfer.
                   ; E.g., ["app/temp/scratch", "system/protocol/*"].
                   ; NOTE: `exclude_types` filters entities stored at tracked tree
                   ; paths. It does NOT prevent reentrancy from the revision
                   ; extension's own metadata writes — reentrancy is addressed by
                   ; path-pattern `exclude` (see §6.1 "Reentrancy"). Setting
                   ; `exclude_types: ["system/revision/entry"]` has no effect,
                   ; because version entries are stored in the content store and
                   ; referenced by hash from `system/revision/head/*`, not bound
                   ; at tracked paths.
    auto_version: {type_ref: "primitive/bool", optional: true}
                   ; Create versions automatically on writes. Default: false.
    merge_order:  {type_ref: "primitive/string", optional: true}
                   ; "deterministic" (default) | "caller-perspective"
                   ; Controls which side is `local` at a path a merge chooses
                   ; between (§4.4.4, *The order at a path*).
                   ; "deterministic" produces convergent DAGs across peers without
                   ; coordination — required for p2p auto-versioning and the default
                   ; for all new configurations. "caller-perspective" preserves
                   ; git-style caller-centric history; appropriate for
                   ; single-authority deployments or when history from one peer's
                   ; perspective is more important than cross-peer convergence.
                   ; Under "caller-perspective", two peers that keep merging each
                   ; other's merges can make a new version each round (§4.4.4).
  }
}
```

**Overlapping prefixes.** When a tree write matches multiple revision configs (e.g., a nested prefix within a broader one), auto-version fires **once per matching config**, producing one version entry in each config's DAG (one head per config, see §3.1). Each DAG is independent; the operator sees parallel version histories at different granularities. If this is not the desired behavior, operators SHOULD configure non-overlapping prefixes.

Rationale: firing once per config is the only option that preserves each config's stated contract ("every write under this prefix produces a version"). Picking a single "winning" prefix would silently drop versions from other configs' DAGs. Operators who want single-DAG coverage should use a single prefix; operators who want multi-granularity coverage should accept the per-config firing. Cross-config merge strategy and exclude composition are each config-scoped — the inner config's settings apply to its DAG, the outer's to its DAG.

Stored at `system/revision/{H}/config` where `{H}` is the prefix hash (§3.1). See §3.1.1 for the complete path inventory.

**`glob_match` is a domain-local matcher for this document's `exclude` fields, and it is NOT the
protocol's pattern rule.** The protocol's pattern rule is `ENTITY-CORE-PROTOCOL.md` §5.4
`matches_pattern`: `pattern/*` is a **subtree prefix match** that crosses `/` (`path starts with
prefix`), bare `*` matches everything, and the only segment-scoped wildcard in the protocol is the
`/*/` peer-id strip. That rule governs capability scopes, subscription patterns, dispatch and tree
paths, and it is not re-decided here.

**Consequences for this document, normative:**

1. §6.1's Reentrancy exclusion is satisfied by `system/revision/*` under §5.4 — a subtree match already
   reaches `system/revision/head/{prefix_hash}/…` at any depth. **No second wildcard token is required
   for it**, and implementations MUST NOT infer one from the examples below.
2. The one thing §5.4's vocabulary genuinely cannot express is **matching by filename or extension at
   arbitrary depth** (`*.cache`) — a narrow, revision-local need arising from `exclude` being an
   ignore-list over a versioned prefix. An extension MAY define a matcher for its own domain-specific
   need; this is that case.
3. **That matcher is scoped to three fields in this document and nowhere else:** `exclude`,
   `exclude_types`, and §2.3's **merge-config `pattern`** (§5.1 step 2). It confers no reading on `*`
   anywhere in the protocol, and a `*` appearing outside these three fields — including elsewhere in
   this spec — is §5.4's `*`.

> **Why `pattern` is in the list, corrected `[v3.12]`.** This clause previously named two fields and
> said *"nowhere else."* §5.1's own resolution pseudocode has always called `glob_match(config.data.
> pattern, path)`, so the document contradicted itself the moment the clause was written — and the
> contradiction is not cosmetic, because the two candidate matchers disagree on exactly the case §5.1
> exists to serve. §5.1 motivates per-path config with *"all `.lock` files use source-wins"*: a
> **suffix** match, which is form 3 — the one form §5.4 cannot express. Reading `pattern` as §5.4's
> `matches_pattern` would therefore have made this document's own worked example unexpressible.
> **The scoping clause was derived from a census of `*`-bearing patterns, and a pattern census cannot
> see a call site.** That is the whole mechanism of the error; it is recorded because the same method
> will be used again.

**`glob_match` semantics (normative, and hash-determining — the pattern grammar is CLOSED).** The matcher
used by `exclude`, `exclude_types`, §2.3's merge-config `pattern` and auto-version dispatch has **exactly
four forms and no others.** It is
pinned here because it decides trie membership, membership decides the version `root`, and `root` is the
version entry's identity — two peers reading a pattern differently would produce **different version hashes
for identical content, with nothing failing anywhere.** That is the reason to pin it, not a reason to defer.

`subject` is the **prefix-relative path** (§6.1) for `exclude`, the **entity type name** for
`exclude_types`, and the **trie-relative path** (§5.1) for merge-config `pattern`. Forms are tested in this
order:

```
glob_match(pattern, subject):
  ; 1. MATCH-ALL
  if pattern == "*":
      return true

  ; 2. SUBTREE PREFIX — identical to ENTITY-CORE-PROTOCOL §5.4 `matches_pattern`.
  ;    The `*` crosses `/`. This is the protocol's rule, not a revision-local one.
  if pattern ends with "/*":
      return starts_with(subject, pattern without trailing "*")   ; the "/" is retained

  ; 3. TRAILING LITERAL — a byte-suffix comparison over the WHOLE subject.
  ;    `/` is NOT special here. This is the one form beyond §5.4's vocabulary.
  if pattern starts with "*":
      return ends_with(subject, pattern without leading "*")

  ; 4. EXACT
  return subject == pattern
```

| Form | Example | Matches | Does NOT match |
|---|---|---|---|
| `*` | `*` | everything | — |
| `<literal>/*` | `system/revision/*` | `system/revision/head/{H}/deep` — **any depth** | `system/revisionary` |
| `*<literal>` | `*.cache` | `a/b/foo.cache`, `.cache` | `a/cache/b`, `foo.cache.tmp` |
| `<literal>` | `docs` | `docs` | `docs/x` |

**There is no `**`, and there is no segment-scoped `*`.** Form 2 is the protocol's own subtree match, which
already reaches any depth — so §6.1's Reentrancy exclusion is satisfied by `system/revision/*`, and no
second wildcard token is needed for it or for anything else in this document. Form 3 is the **only**
addition to §5.4's vocabulary, it exists because an ignore-list over a versioned prefix genuinely wants
match-by-extension, and it is scoped to this document's three matcher fields.

**Any pattern outside the four forms is INVALID and MUST be rejected at config write** — at **§4.4.17 V6**
for `exclude` / `exclude_types`, and at **§4.4.18 V7** for merge-config `pattern` `[v3.12]`. This is what
makes the matcher deterministic rather than merely specified. A valid pattern contains **at most one
`*`**, and that `*` is either the whole pattern, the final character preceded by `/`, or the first
character. **`**`, `a/**/b`, `a*b` and `*a*` are all rejected `400 config/invalid-exclude-pattern`.**
Implementations MUST NOT fall back to a standard-library glob for any form, and MUST NOT accept a pattern
they cannot evaluate under the four rules above.

*No infix form is provided.* Excluding "anything containing a `cache` segment" is not expressible and is
deliberately not supported: put ephemeral state under a known prefix and exclude the prefix, or adopt a
filename suffix. If a real use case ever requires infix matching it gets added deliberately, with vectors.

**Conformance vectors (REQUIRED — this surface is hash-determining, so it is not validated by prose).**

| Vector | Config | Assert |
|---|---|---|
| `REV-GLOB-PREFIX-1` | `exclude: ["system/revision/*"]`, write at `system/revision/head/{H}/deep/x` | **excluded** — form 2 crosses `/` at any depth; this is the §6.1 Reentrancy case and it needs no second wildcard |
| `REV-GLOB-PREFIX-2` | `exclude: ["system/revision/*"]`, write at `system/revisionary/x` | **not excluded** — the retained `/` prevents the sibling-prefix false positive |
| `REV-GLOB-SUFFIX-1` | `exclude: ["*.cache"]`, writes at `a/b/foo.cache` and `.cache` | **both excluded** — form 3 is a whole-subject byte suffix |
| `REV-GLOB-SUFFIX-2` | `exclude: ["*.cache"]`, writes at `a/cache/b` and `foo.cache.tmp` | **neither excluded** — `/` is not special and the suffix must terminate the subject |
| `REV-GLOB-EXACT-1` | `exclude: ["docs"]`, writes at `docs` and `docs/x` | `docs` **excluded**, `docs/x` **not** — form 4 is exact, not a prefix |
| `REV-GLOB-ALL-1` | `exclude: ["*"]` | every write excluded |
| `REV-GLOB-REJECT-1` | `exclude: ["**"]` | `400 config/invalid-exclude-pattern` — **the vector that keeps the token out** |
| `REV-GLOB-REJECT-2` | `exclude: ["a/**/b"]`, `["a*b"]`, `["*a*"]` | each `400 config/invalid-exclude-pattern` |
| `REV-GLOB-TYPES-1` | `exclude_types: ["app/*"]` vs `["*-draft"]` | the same four forms apply to the type-name subject |

**`REV-GLOB-REJECT-1` is the load-bearing one.** A matcher that merely *omits* `**` from its spec and a
matcher that *rejects* it are indistinguishable until a config carries one — and the divergence this whole
surface risks is only closed by rejecting at write time, not by silence.

**Exclude patterns.** When computing bindings for a version, paths matching any `exclude` pattern are omitted. When syncing, excluded paths are not transferred. This is the entity equivalent of `.gitignore` — but stored as typed configuration, not a text file.

```
; Example: version a project, excluding ephemeral artifacts
; Example: version a project (H = prefix_hash("/{peerA}/project/"))
system/revision/{H}/config := {
  type: "system/revision/config"
  data: {
    prefix:       "/{peerA}/project/"
    exclude:      ["ephemeral/*", "*.cache"]
    exclude_types: ["app/temp/scratch"]
    auto_version: false
  }
}
```

**Type-based exclude.** `exclude_types` filters by entity type rather than path. When computing bindings, entities whose type matches any `exclude_types` pattern are omitted regardless of path. This handles transient entity types that shouldn't be versioned regardless of where they appear.

**Version metadata exclude.** When `auto_version` is enabled for a prefix that encompasses the revision extension's metadata paths (`system/revision/*`), `exclude` MUST include `"system/revision/*"` along with the other required excludes enumerated in §6.1 "Reentrancy". The `revision/config` operation (§4.4.17) rejects invalid configs before writing — see §4.4.17 V2 for the exclude-validation rule.

**Config writes go through the handler.** Prefix config writes (`system/revision/{H}/config`) MUST go through the `revision/config` operation (§4.4.17), not direct tree.put. The operation validates the config entity (§4.4.17 V1-V5), resolves the prefix to absolute, computes the prefix hash, and coordinates tracking-config writes (§6.1) within a single handler invocation. Direct tree.put to `system/revision/*/config` from external callers is gated by capability — the revision handler's grant holds write access; external callers do not. See §4.3.

**Trie root exclude.** When a versioned prefix encompasses `system/tree/root/`, the exclude patterns SHOULD include `system/tree/root/*`. Trie root hashes are derived state — including them in versioned bindings creates a circular dependency (the trie root hash depends on all bindings under the prefix, including itself). The version entry's `root` field already captures the trie root at each commit point, making the tracked root path redundant for version purposes. See EXTENSION-TREE.md §3.4.1 for the full rationale.

**Exclude applies to trie building — on EVERY path that emits a version, not only `commit`.** The `compute_versioned_bindings` call applies the exclude filters; §6.1's auto-version path performs the identical computation (see §6.1). A version entry's `root` is exclude-filtered regardless of which path emitted it:

```
compute_versioned_bindings(tree, prefix, config):
  bindings = {}
  for (path, hash) in tree:
    if path starts with prefix:
      relative = path[len(prefix):]
      if any(glob_match(pattern, relative) for pattern in config.exclude):
        continue    ; excluded by path
      if config.exclude_types:
        entity = content_store.get(hash)
        if any(glob_match(pattern, entity.type) for pattern in config.exclude_types):
          continue  ; excluded by type
      bindings[relative] = hash
  return sorted(bindings.items())
```

### 2.5 Version Status

Current version state for a prefix:

```
system/revision/status := {
  fields: {
    prefix:   {type_ref: "system/tree/path"}
    head:     {type_ref: "system/hash", optional: true}
               ; Current local version hash. Absent if no versions exist.
    remotes:  {map_of: {type_ref: "system/hash"}, optional: true}
               ; Remote peer ID → their last known version hash
    conflicts: {type_ref: "primitive/uint"}
               ; Number of unresolved conflict entities in the tree
    pending:   {type_ref: "primitive/uint"}
               ; Number of path changes since last version (if history extension present)
  }
}
```

---

## 3. Version DAG

### 3.1 Storage

Version entities are stored in the content store (content-addressed, immutable). All per-prefix metadata is stored under a hash-addressed subtree:

```
system/revision/{prefix_hash}/...
```

Where `prefix_hash` is the hex-encoded ECF content hash of the absolute prefix path:

```
prefix_hash(prefix) = hex(content_hash(type="system/tree/path", data=prefix))
```

**`prefix_hash` is a `[derive-to-meet]` value and is therefore pinned to the ECFv1-SHA-256 floor (`0x00`) — it does NOT follow the deriving peer's home format** (`SPECIFICATION-FORMAT.md` §8.4.6). Both sides of a REVISION fetch compute `{H}` independently from the same prefix string, so a home-format derivation would have two conformant peers construct different paths for the same prefix and never meet, with nothing failing loudly. This produces a **66-character** lowercase hex string (2 chars `00` format code + 64 chars SHA-256 digest) **on every peer, whatever its home format** — matching the signature storage invariant pointer convention (ENTITY-CORE-PROTOCOL.md §7.4). *(This is a pinned **format**, from which the width follows; it is not a §8.4.5 width lock — see that section's closing note.)* The hash segment is structurally distinct from metadata names — no collision is possible (see §3.1.1).

Version heads, branches, tags, conflicts, remotes, and config all live under the same prefix subtree:

```
system/revision/{H}/head                →  hash of current version entity
system/revision/{H}/active-branch       →  branch name (e.g., "main")
system/revision/{H}/branches/{name}     →  hash of branch version entity
system/revision/{H}/tags/{name}         →  hash of tag version entity
system/revision/{H}/conflicts/{path}    →  conflict entity hash
system/revision/{H}/remotes/{peer_id}   →  the remote pointer: the last version taken from that peer
system/revision/{H}/config              →  revision config entity
```

Where `{H}` is `prefix_hash(prefix)` throughout.

All version entities referenced by the DAG must be in the content store for traversal.

**The remote pointer `[MUST]`.** `system/revision/{H}/remotes/{peer_id}` is written by `fetch` in client mode (§4.4.6) and by the `pull` that wraps it, from the answer this peer admitted, and by `push` only after the remote has answered that it holds the pushed head (§4.4.9). **It is written only on evidence that the remote holds the version it names**, and only after the trie of every version it makes reachable is admitted. `{H}` is the **follower's** prefix hash. The `{peer_id}` segment is **the responder's peer id, verbatim, as it appears as a namespace root** (`/{peer_id}/…`): the identity the connection authenticated, never a string from `params`. Remote pointers are references of the history: every version they reach is retained (§8.6) and readable as the history is (§9.2).

**Branches.** A branch is a named version pointer. The working head (`system/revision/{H}/head`) tracks whatever branch is currently active. Branch pointers track the tip of each branch's version history.

```
# prefix: "/{peerA}/project/"  →  H = prefix_hash("/{peerA}/project/")
system/revision/{H}/head                       → V7 (current working version)
system/revision/{H}/branches/main              → V7 (main branch, currently active)
system/revision/{H}/branches/feature-login     → V4_x (feature branch)
```

Committing advances the current head AND the active branch pointer. Checkout switches the working head to a different branch's version (applying its trie content to the tree).

**Subscribing to all revision state.** A single subscription on `system/revision/{H}/*` tracks all state changes for a prefix — head advances, branch creation/deletion, tag creation, conflict state, remote updates.

### 3.1.1 Path Inventory

All `system/revision/` tree paths used by this extension. `{H}` denotes `prefix_hash(prefix)` — the hex-encoded ECF content hash of the absolute prefix path, **pinned to the ECFv1-SHA-256 floor** (66 chars beginning `00`, on every peer — *derive-to-meet*, §8.4.6; see §3.1).

**Per-prefix metadata** (under `system/revision/{H}/`):

| Path | Value | Defined in |
|------|-------|------------|
| `system/revision/{H}/head` | version hash (current head) | §3.1 |
| `system/revision/{H}/active-branch` | branch name string | §3.1 |
| `system/revision/{H}/branches/{name}` | version hash | §3.1, §4.4.13 |
| `system/revision/{H}/tags/{name}` | version hash | §4.4.14 |
| `system/revision/{H}/conflicts/{path}` | conflict entity hash | §2.2, §4.4.4 |
| `system/revision/{H}/remotes/{peer_id}` | version hash; written only on evidence the remote holds it | §3.1, §4.4.6, §4.4.8, §4.4.9 |
| `system/revision/{H}/applying` | `system/revision/applying` entity while a transcription applies (§4.4.4) | §4.4.4 |
| `system/revision/{H}/config` | revision config entity (§2.4) | §2.4, §4.4.17 |

**Global configuration** (not prefix-scoped):

| Path | Value | Defined in |
|------|-------|------------|
| `system/revision/config/merge/path/{name}` | merge-config entity (§2.3) | §2.3, §5.1 |
| `system/revision/config/merge/type/{type_name}` | merge-config entity (§2.3) | §2.3, §5.1 |

**Version entities** (`system/revision/entry`) are stored in the content store, not at tree paths. They are referenced by hash from head, branch, tag, and remote pointers listed above.

**Namespace reservation.** The `system/revision/config/` global namespace cannot collide with hash-addressed prefix subtrees: hash segments are **lowercase-hex strings** (`[0-9a-f]+`), while `config` contains non-hex characters. No validation rule is needed — the reservation holds by construction. **The reservation rests on the character set, not on the length.** The length happens to be stable here — §3.1 pins `prefix_hash` to the SHA-256 floor (§8.4.6), so `{H}` is 66 chars on every peer — but keying the reservation on "66 characters" would make it depend on that pin holding forever, when `config` being non-hex is what actually does the work. This extends to any future global namespace added under `system/revision/`.

### 3.2 DAG Traversal

Walking the version DAG from a head. The algorithm uses BFS (breadth-first search) for consistent presentation ordering (closer versions first), but implementations MAY use any DAG traversal that visits each version at most once and respects the `limit` parameter. The traversal order does not affect the version data — only the order in which versions appear in the result.

```
walk_history(version_hash, limit):
  result = []
  queue = [version_hash]     ; BFS shown as reference traversal
  visited = {}

  while queue is not empty and len(result) < limit:
    current_hash = queue.pop_front()
    if current_hash in visited: continue
    visited.add(current_hash)

    version = content_store.get(current_hash)
    if version is null: break
    result.append(version)

    for parent_hash in version.data.parents:
      if parent_hash not in visited:
        queue.append(parent_hash)

  return result
```

### 3.3 Common Ancestor Finding

**The merge base `[MUST]`.** Let *C* be the set of versions that are ancestors of both heads (a head counts as its own ancestor), and *M* the members of *C* that are not an ancestor of another member of *C*: the **maximal common ancestors**. Any walk may be used to find *M*; the answer does not depend on it.

- **One member:** it is the merge base.
- **None:** the histories are independent, and there is no base.
- **More than one** (a criss-cross): the base is a **virtual base**. Order *M* by **root** (the content hash of each member's `root`, compared as unsigned bytes); **members sharing a root are one step**, folded in together. Fold left: the first step is the running base; each next step is folded into it by an **inner merge**, whose own base is found by this same rule over the joint ancestry of the members folded so far and of the step.
- **An inner merge decides nothing `[MUST]`.** At each path the running base binds the members' entity where they bind one entity (or both bind nothing); **the changed member's entity where exactly one differs from the inner base**; and otherwise **the inner base's entity**, or nothing where the inner base binds nothing, with nothing beside it. No strategy, field merge, deletion resolution, rule record or handler runs inside an inner merge, it makes no `.keep-both-` path, and it mints no entity. **Every peer therefore computes one virtual base from the DAG alone**, whatever its rule or its capability. A binding a merge *decided* is evidence of agreement only at a side that ran that merge, and three-way merge is not associative, so a base that held a decided binding would claim an agreement the two sides need not have.
- **Its name** is `{root: <the virtual base's root>, parents: sorted(M)}`, content-addressed, so every peer computes one hash. `find-ancestor` answers it (§4.4.10). A peer **MAY** store it; it **MUST NOT** become a head. The outer merge reads its rule record from the virtual base's root (§5.1 step 0).
- **It ends.** Every member of *M* is a proper ancestor of a head, and each inner merge's base is a proper ancestor of what it folds, so the recursion descends a finite DAG.

**No choice a merge makes reads a version hash `[MUST]`** (§4.4.4, *The order at a path*; §7.2 (g)). A version hash is minted by merging, so it encodes the order merges ran in. Two peers that merge one pair of heads use one base and compute one result (§7.2), and peers that meet the same writes through different pairs read the same entities at each path.

**A shallow boundary is never guessed across `[MUST]`.** A **boundary** is a version a walk reached whose parents are not all held (after a `fetch` with `depth`, §4.4.6, or under a history bound, §8.6). An ancestor relation between two held versions can run through versions not held, so a held *M* can be wrong. A boundary **decides** when it lies outside *C*, or when it is in *C* and some member of the held *M* is neither the boundary nor a held descendant of it. A boundary below every member of the held *M* decides nothing. **When any boundary decides, there is no merge base:** `merge`, `pull`'s merge and `find-ancestor` answer `409 shallow_history`, whose `version` is the smallest deciding boundary, compared as unsigned bytes. This holds at every depth of a virtual base's recursion. `pull` deepens instead (§4.4.8).

```
find_merge_base(side_a, side_b):
  ; A side is a head, or a set of versions (an inner merge's). Returns a
  ; version, null (independent histories), or SHALLOW(version).
  A = held_ancestors(side_a)          ; every held version reachable from the side, its members included
  B = held_ancestors(side_b)
  C = A ∩ B
  M = { c in C : no c2 in C, c2 != c, has c as an ancestor }
  boundaries = { v in A ∪ B : some parent of v is not held }
  deciding = { x in boundaries :
                 x not in C
                 or (exists m in M : m != x and m is not a held descendant of x) }
  if deciding is not empty:
    return SHALLOW(min_bytes(deciding))
  if M is empty:
    return null                        ; independent histories: no common ancestor
  if len(M) == 1:
    return the one member of M
  return virtual_base(M)

virtual_base(M):
  steps = the members of M grouped by root, ordered by root (unsigned bytes)
  folded = steps[0]
  bindings = trie_bindings(steps[0][0])     ; members sharing a root share a tree
  for step in steps[1:]:
    inner = find_merge_base(folded, step)
    if inner is SHALLOW: return inner
    base = trie_bindings(inner) if inner is not null else {}
    bindings = inner_merge(base, bindings, trie_bindings(step[0]))
    folded = folded ∪ step
  return {type: "system/revision/entry",
          data: {root: build_trie(sorted(bindings.items())), parents: sorted(M)}}

inner_merge(base, a, b):
  ; Decides nothing: no strategy, rule, handler or copy.
  out = {}
  for path in keys(base) ∪ keys(a) ∪ keys(b):
    if a.get(path) == b.get(path):      v = a.get(path)
    elif a.get(path) == base.get(path): v = b.get(path)     ; only b changed it
    elif b.get(path) == base.get(path): v = a.get(path)     ; only a changed it
    else:                               v = base.get(path)  ; both changed it
    if v is not null: out[path] = v
  return out
```

`held_ancestors` follows `parents` through held versions only.

### 3.4 Divergence Detection

**A version's place in history is the content versions under it `[MUST]`.** A **cross-link** is a version with two or more parents, each of whose `root` is its own; every other version is a **content version**. The test reads only the version and its parents' entries. The **content versions under** a version: itself, for a content version; for a cross-link, the union of those under its parents, keeping only the members no other member descends from. **`v` is at or behind `h` when every content version under `v` is `h` or an ancestor of `h`.** For content versions this is ancestry.

**Every operation that compares a version with a head, or names one as a position, reads it so `[MUST]`**: the relationship below (and so `merge`'s fast-forward and `push`) and `pull`'s start (§4.4.8). `fetch`'s `since` names what the caller holds, and excludes by ancestry (§4.4.6). A cross-link is named by the set of content versions under it (§4.4.4, *Two heads with one root*), so when that set grows the new cross-link does not descend from the old one. A walk of parents alone would then place a peer that has only learned more as having diverged.

```
under(v):
  if not is_cross_link(v): return {v}
  return maximal(⋃ under(p) for p in v.data.parents)   ; a parent not held: SHALLOW
maximal(S):
  ; the members of S no other member descends from (§3.2's walk;
  ; a shallow boundary answers SHALLOW, as check_relationship does)
  return {m in S : no n in S with n != m and descends_from(n, m)}
at_or_behind(v, h):
  return every u in under(v) has u == h or is_ancestor(u, h)
```

Two versions have diverged when neither is at or behind the other:

```
check_relationship(local_head, remote_head):
  if local_head == remote_head:
    return "in_sync"          ; includes both-null case (neither has versions)

  if remote_head is null:
    return "ahead"            ; remote has no versions, local does — we are ahead

  if local_head is null:
    return "behind"           ; local has no versions, remote does — we are behind

  if at_or_behind(local_head, remote_head):
    return "behind"           ; remote covers local: fast-forward

  if at_or_behind(remote_head, local_head):
    return "ahead"            ; local covers remote

  return "diverged"           ; both have changes since common ancestor
```

```
is_ancestor(potential_ancestor, descendant):
  ; Walk descendant's parent chain, check if potential_ancestor appears
  visited = {}
  queue = [descendant]
  while queue:
    current = queue.pop_front()
    if current == potential_ancestor: return true
    if current in visited: continue
    visited.add(current)
    version = content_store.get(current)
    if version is not null:
      queue.extend(version.data.parents)
  return false
```

**At a shallow boundary the relationship may have no answer `[MUST]`.** `in_sync`, `behind` and `ahead` are found: the walks reach every content version under the version placed, and nothing they did not reach can undo that. `diverged` is an absence, and an absence is an answer only when the walk was complete. So `check_relationship` answers `diverged` only when every version either walk reached whose parents are not all held was reached by both walks: a boundary both walks reached is an ancestor of both heads, and neither head can lie behind it. **Otherwise it has no answer, and an operation that acts on it** (`merge`, and `pull`'s choice of act) **answers `409 shallow_history`**, with `version` the smallest boundary reached by exactly one walk, compared as unsigned bytes. `pull` deepens and asks again (§4.4.8). An answer of `diverged` is true of the whole DAG, so a peer holding more history gives the same answer, or gives one where this peer has none; never a different one. **Two heads with no common ancestor are `diverged`.** `status` walks nothing and does not answer a relationship (§4.4.3).

---

## 4. Handler

**Result path convention.** All path fields in revision result types and conflict entities are trie-relative — they are paths within the version trie, not absolute tree paths. The caller's `prefix` parameter provides the absolute context. This ensures result paths are meaningful across peers regardless of prefix mapping (two peers versioning the same content at different absolute prefixes share the same trie-relative paths).

### 4.1 Handler Manifest

```
system/handler := {
  data: {
    pattern:    "system/revision"
    name:       "version"
    operations: {
      commit:          {input_type: "system/revision/commit-params",          output_type: "system/revision/commit-result"}
      log:             {input_type: "system/revision/log-params",             output_type: "system/revision/log-result"}
      status:          {input_type: "system/revision/status-params",          output_type: "system/revision/status"}
      merge:           {input_type: "system/revision/merge-params",           output_type: "system/revision/merge-result"}
      resolve:         {input_type: "system/revision/resolve-params",         output_type: "system/revision/resolve-result"}
      fetch:           {input_type: "system/revision/fetch-params",           output_type: "system/revision/fetch-result"}
      fetch-entities:  {input_type: "system/revision/fetch-entities-params",  output_type: "system/revision/fetch-entities-result"}
      push:            {input_type: "system/revision/push-params",            output_type: "system/revision/push-result"}
      pull:            {input_type: "system/revision/pull-params",            output_type: "system/revision/merge-result"}
      find-ancestor:   {input_type: "system/revision/ancestor-params",        output_type: "system/revision/ancestor-result"}
      branch:          {input_type: "system/revision/branch-params",          output_type: "system/revision/branch-result"}
      checkout:        {input_type: "system/revision/checkout-params",        output_type: "system/revision/checkout-result"}
      tag:             {input_type: "system/revision/tag-params",             output_type: "system/revision/tag-result"}
      diff:            {input_type: "system/revision/diff-params",            output_type: "system/tree/diff"}
      fetch-diff:      {input_type: "system/revision/fetch-diff-params",      output_type: "system/envelope"}
      cherry-pick:     {input_type: "system/revision/cherry-pick-params",     output_type: "system/revision/cherry-pick-result"}
      revert:          {input_type: "system/revision/revert-params",          output_type: "system/revision/revert-result"}
      config:          {input_type: "system/revision/config-params",          output_type: "system/revision/config-result"}
      merge-config:    {input_type: "system/revision/merge-config-params",    output_type: "system/revision/merge-config-result"}
    }
  }
}
```

Manifest at pattern path `system/revision`. Index entry at `system/handler/system/revision`.

### 4.2 Core and Convenience Operations

Operations are classified as **core** (structural mechanism, MUST implement) or **convenience** (composable from core + tree operations, SHOULD implement).

**Core operations** provide the structural mechanism. They cannot be composed from simpler primitives. Implementations MUST support all core operations.

| Operation | Purpose |
|-----------|---------|
| `commit` | Build trie from current tree state, create version entry, update HEAD |
| `merge` | Three-way merge with type-aware conflict dispatch |
| `resolve` | Put resolved entity at path, remove conflict entry |
| `fetch` | Get version DAG (entries + root trie nodes); with `remote`, follow another peer's history (client mode, §4.4.6) |
| `fetch-entities` | Get entities by hash, validated against version DAG |
| `log` | Walk DAG from HEAD (read-only) |
| `status` | Current HEAD, conflict count, pending changes (read-only) |
| `config` | Validate and write prefix config with tracking-config coordination |

**Convenience operations** compose from core operations + tree operations. Implementations SHOULD support them but MAY expose them through alternative interfaces (CLI, domain handler, library).

| Operation | Decomposition |
|-----------|---------------|
| `push` | Remote status + local trie diff + send envelope + remote merge |
| `branch` | `tree put` / `tree get` on `system/revision/{H}/branches/` paths |
| `tag` | `tree put` / `tree get` on `system/revision/{H}/tags/` paths |
| `checkout` | Get trie root from version entry, batch `tree put` for each binding |
| `diff` | Delegates to tree extension trie diff with two version trie roots |
| `fetch-diff` | Current head + caller's base version → trie roots → tree `compute_trie_diff` + closure bundle (returns `system/envelope`) |
| `cherry-pick` | Diff version against parent + apply delta + commit |
| `revert` | Inverse diff + apply + commit |
| `pull` | `fetch` + incremental `fetch-entities` (trie walk, multiple rounds) + `merge` |
| `find-ancestor` | The merge-base walk on the DAG (§3.3; pure algorithm, no tree modification) |

**Note on `find-ancestor`:** The `merge` core operation MUST determine the common ancestor version entry to identify the base trie root for three-way merge. The merge-base algorithm (§3.3) is therefore required internally by any implementation that supports `merge`. Classifying `find-ancestor` as convenience means the *handler operation* (exposing it to external callers) is optional — the algorithm itself is not. Implementations that support `merge` inherently implement the ancestor-finding algorithm; the convenience operation simply exposes it.

**Implementation sequencing.** Implementations MAY implement core operations first and add convenience operations later. The recommended sequence:

1. **Phase 1 (core versioning):** config, commit, log, status, merge, resolve. Local version control.
2. **Phase 2 (core transfer):** fetch, fetch-entities. Cross-peer sync.
3. **Phase 3 (convenience):** push, branch, tag, checkout, diff, cherry-pick, revert, pull, find-ancestor.

Phase 1 is usable without Phase 2 (local-only versioning). Phase 2 requires Phase 1. Phase 3 requires Phase 1 and benefits from Phase 2 but is independently implementable.

### 4.3 Capability Model

Version operations require capability for the `system/revision` handler plus capability for the prefixes being operated on. For operations that modify the tree (merge, resolve, pull), the caller needs `put` permission on the affected paths.

For cross-peer operations (fetch, pull, push), the caller also needs capability for the remote peer connection.

**Config path ownership.** The revision handler's grant includes `put` access to `system/revision/*`. External callers SHOULD NOT hold direct `put` grants reaching any prefix's `config` binding — config writes route through the `revision/config` operation (§4.4.17), which validates before writing. If an implementation's capability model cannot restrict direct tree.put to handler-owned paths, the §6.1 emit-consumer check serves as defense-in-depth.

### 4.4 Operations

#### 4.4.1 commit

Create a version from the current tree state at a prefix.

```
EXECUTE system/revision  operation: "commit"
  resource: {targets: ["system/revision"]}
  params: {
    type: "system/revision/commit-params"
    data: {
      prefix:  "project/"
      message: "Add login feature"
    }
  }
```

```
system/revision/commit-params := {
  fields: {
    prefix:   {type_ref: "system/tree/path"}
    message:  {type_ref: "primitive/string", optional: true}
               ; Optional commit message. Not stored in the version entry.
               ; The handler MAY store this as a metadata entity in the tree
               ; (application convention, see §1.2).
  }
}
```

**Algorithm:**

```
handle_commit(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)

  ; Build trie from current tree state at prefix.
  ; Apply exclude filters from version configuration if present.
  version_config = find_version_config(prefix)
  if version_config is not null:
    trie_root_hash = build_trie(compute_versioned_bindings(tree, prefix, version_config))
  else:
    trie_root_hash = build_trie(compute_bindings(tree, prefix))

  ; Get current head (parent of new version)
  current_head = tree.get("system/revision/" + prefix_hash + "/head")
  parents = []
  if current_head is not null:
    ; Dedup (§6.2 MUST): a root equal to head's makes no version.
    if content_store.get(current_head).data.root == trie_root_hash:
      return {type: "system/revision/commit-result", data: {version: current_head, root: trie_root_hash}}
    parents = [current_head]

  ; Create version entity (structural — root + sorted parents only)
  version = {
    type: "system/revision/entry"
    data: {
      root:    trie_root_hash
      parents: sorted(parents)
    }
  }
  version_hash = content_store.put(version)

  ; Update head pointer
  tree.put("system/revision/" + prefix_hash + "/head", version_hash)

  ; Advance active branch pointer (if on a branch)
  active_branch = tree.get("system/revision/" + prefix_hash + "/active-branch")
  if active_branch is not null:
    tree.put("system/revision/" + prefix_hash + "/branches/" + active_branch, version_hash)

  return {type: "system/revision/commit-result", data: {version: version_hash, root: trie_root_hash}}
```

#### 4.4.2 log

Walk version history for a prefix.

```
EXECUTE system/revision  operation: "log"
  params: {
    type: "system/revision/log-params"
    data: {
      prefix: "project/"
      limit:  20
    }
  }
```

```
system/revision/log-params := {
  fields: {
    prefix: {type_ref: "system/tree/path"}
    limit:  {type_ref: "primitive/uint", optional: true}    ; Default: 50
    start_at: {type_ref: "system/hash", optional: true}
                     ; INCLUSIVE walk anchor. Listing begins AT this version
                     ; and proceeds toward OLDER versions (reverse-chronological,
                     ; the direction `log` already walks). Absent ⇒ begin at HEAD.
                     ; RENAMED from `since` (0.8.2) — see the note below.
  }
}
```

Returns a `system/envelope` whose root is a `system/revision/log-result` containing version content hashes in reverse chronological order.

**`log` takes `start_at`, not `since`, and the rename is a determinism fix rather than a style call
(0.8.2).** One field name meant **opposite directions** in the two operations that carry it, and the
result sets are not merely off-by-one — they are **disjoint**. Measured on a live engine over a DAG
`v1 → v2 → v3`:

| call | returns | direction |
|---|---|---|
| `fetch(since: v2)` | `[v3]` | **newer** than the anchor, exclusive — a *watermark*: "I have up to v2, send what I lack" |
| `log(since: v2)` | `[v2, v1]` | **older** than the anchor, inclusive — a *cursor*: "start listing here and walk back" |

**Both readings are defensible for their own operation, which is exactly why this could not be fixed by
picking an inclusivity.** `fetch` genuinely wants a watermark; `log` genuinely wants a start cursor.
The defect is the shared name: a caller who learns `since` from one operation and carries the intuition
to the other gets a disjoint answer **with no error**, and no conformance vector distinguishes a peer
that guessed differently from one that is wrong.

So the collision is removed rather than adjudicated: **`fetch` keeps `since`** (exclusive watermark,
walks toward newer — unchanged, §4.4.6), and **`log` takes `start_at`** (inclusive anchor, walks toward
older). Per this ecosystem's no-backward-compatibility rule there is no installed base to migrate; the
old spelling is simply gone. Implementations MUST NOT accept `since` on `log`.

*(This also settles a second, quieter mismatch: §4.4.2's prose read "start after this version" — an
**exclusive** phrasing — while at least one engine returned the anchor itself. `start_at` is
**inclusive**, stated here, and the prose no longer describes a third behavior.)* The envelope's `included` map SHOULD contain the corresponding version entities, keyed by content hash.

#### 4.4.3 status

Current version state for a prefix.

```
EXECUTE system/revision  operation: "status"
  params: { type: "system/revision/status-params", data: { prefix: "project/" } }
```

```
system/revision/status-params := {
  fields: {
    prefix: {type_ref: "system/tree/path"}
  }
}
```

Returns `system/revision/status` with head, remote heads, conflict count, and pending change count. **`status` walks nothing and answers no relationship** `[MUST]`: a read of state does not fail on a walk it does not need. The relationship is observable where something acts on it (`merge`, `pull`, §3.4).

#### 4.4.4 merge

Merge a remote version into the current tree state.

**Deletion-marker semantics (v3.1, Amendment 3 — applies to this operation, to fast-forward, and to all version-transcription operations enumerated below).**

*Three-way merge classification.* The merge classifies each path's (ancestor, local, remote) hash triple. Deletion-marker hashes (i.e., `CANONICAL_DELETION_MARKER_HASH` per ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) are treated as ordinary entity hashes in this classification. The case "path present in ancestor's trie, absent from local's or remote's trie" MUST classify the absent side as NOT having an opinion — the path is preserved from the side that has it. **Deletion requires the deleting side to bind the path to the canonical deletion marker in its trie; mere absence is not deletion.**

*Both-absent fallback.* If a path is present in the ancestor's trie but absent from BOTH local's and remote's tries, the path MUST be treated as preserved-unbound — equivalently, neither side had an opinion, so the merge does not assert anything about the path. Under post-v3.1 operation this case cannot arise, because §6.1 (Amendment 2) ensures every in-scope path in a version trie has an explicit entry (real binding or canonical marker). The fallback is normative because the case CAN arise in cross-version merges with pre-v3.1 versions (which expressed deletes via absence) and with non-conforming implementations.

Because deletion markers are canonical (same hash on every peer), **deletion-vs-deletion is NOT a divergent case** — both sides produce the same hash, classified as "same on both sides," not as "both changed differently."

*Deletion-marker translation at apply.* Version-transcription operations apply merged bindings to the live tree. When the bound entity at a path is `system/deletion-marker`, the operation MUST translate the binding to a live-tree unbind (`tree:put(path, null)`), not a live-tree set. **This preserves the invariant that deletion markers never appear in the live location index.**

*Version-transcription operations in scope (the enumeration is normative; implementations adding new operations MUST extend it when amending the spec):* `merge` (three-way and fast-forward — this operation), the `pull` that wraps it (§4.4.8), `checkout` (§4.4.12), `revision:cherry-pick` (§4.4.15), `revision:revert` (§4.4.16). The apply-translation invariant applies wherever a version's bindings get transcribed to the live tree, regardless of which operation initiates it.

**Explicit non-site (v3.3, P1):** `revision:push` (§4.4.9) is **not** a version-transcription site. Push transfers version metadata + content-store entries and updates the remote-head pointer on the recipient; it does NOT transcribe a version's bindings into the recipient's live tree. Recipient-side transcription happens later when the recipient calls `merge` / fast-forward / `checkout` to integrate the pushed version (one of the enumerated sites above, which then carries this deletion-marker apply-translation requirement). This non-site declaration was originally implied by listing "`revision:push` recipient-side apply" in this enumeration; cross-impl absorption (Go's `handlePush` only binds `remotePath = localHead`) confirmed push has no transcription step. Pattern parallels ENTITY-CORE-PROTOCOL.md §5.8 v7.46's explicit non-site treatment of EXTENSION-COMPUTE reactive re-eval in the cross-peer chain-construction registry.

*Deletion-marker identification.* Determining whether a hash refers to a deletion marker SHOULD use direct hash equality against `CANONICAL_DELETION_MARKER_HASH` — O(1), no I/O. **`CANONICAL_DELETION_MARKER_HASH` is format-relative (V7 v7.70):** it is `content_hash(deletion_marker_entity)` under the **trie's own `content_hash_format`** (ENTITY-NATIVE-TYPE-SYSTEM.md §4.9); `ecf-sha256:689ae4…` is its instance in the SHA-256 address space. Within a single-format network — every trie in one home format, the recommended deployment — the O(1) equality and the "deletion markers are canonical / same hash on every peer" property below hold exactly as before; an implementation computes the marker hash once under its home format and compares. When classifying a **foreign-format** trie (the experimental cross-format case, ENTITY-CORE-PROTOCOL.md §1.2a / §1.5), markers differ like all content and identification MUST fall back to entity-layer recognition (load entity from content store, check `entity.type == "system/deletion-marker"`). The same entity-layer fallback is the path for any implementation supporting non-canonical markers, which this spec version does not introduce.

*Conflict resolution.* When the classification surfaces a deletion-vs-entity divergence (exactly one of local/remote is the canonical marker), the resolution strategy is governed by `merge-config.deletion_resolution` per §2.3 (Amendment 4); default `preserve-on-conflict`.

**Version-transcription invariants (v3.2, A.3 — normative; applies to this operation and to every operation in the enumerated writer list below).**

Three invariants govern any operation that transcribes a version's bindings into the local tree. They land together because F10's six-round investigation surfaced them as one recurring code-pattern (asserting an invariant without enumerating writers/inferrers); each clause's writer enumeration is **load-bearing** — F10 repeatedly bit reviewers who verified the invariant against one writer while a different writer was the actual culprit. This is the same registry pattern ENTITY-CORE-PROTOCOL.md §5.8 v7.46 set for cross-peer chain-construction sites.

*(1) Version-transcription invariant.* Operations transcribing a version's bindings into the local tree (`merge` in any form — this operation; `checkout` §4.4.12; fast-forward — the `relationship == "behind"` branch of this operation; `revision:cherry-pick` §4.4.15; `revision:revert` §4.4.16; **future analogs**) MUST NOT remove paths from the live tree based on the live tree's contents alone.

**Explicit non-site (v3.3, P1):** `revision:push` (§4.4.9) is **not** in this enumeration. Push transfers version metadata + content-store entries and updates the remote-head pointer on the recipient; it does NOT transcribe a version's bindings into the recipient's live tree (the recipient transcribes later via `merge` / fast-forward / `checkout`, which are enumerated above and therefore carry this invariant). Push's apparent listing in earlier drafts was an over-broad enumeration corrected here in v3.3 after cross-impl absorption (Go's `handlePush` only binds `remotePath = localHead`). Same non-site treatment pattern ENTITY-CORE-PROTOCOL.md §5.8 v7.46 applied to EXTENSION-COMPUTE reactive re-eval in the cross-peer chain-construction registry. The set of paths an operation may remove is **exactly** those:

- present in the **source version's trie** (the operation's "from" version — for FF, the local head's version; for checkout, the committed local head's version; for three-way merge, the ancestor version), **AND**
- absent from the **target version's trie** (the operation's "to" version), **AND**
- for which a **deletion marker** (per v3.1 §4.4.4 Amendment 3 + ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) exists in the target version's history (equivalently: the target side bound the canonical deletion marker in its trie, not merely "the path is missing").

Live-tree paths not present in **either** version (in-flight writes pending auto-version capture, untracked paths, prior application state) MUST be preserved through the operation. The live tree is **not** a valid diff baseline for any of these operations.

*(2) Head-write serialization.* **Every writer of a prefix's head pointer `system/revision/{prefix-hash}/head` is serialized against every other writer of that head, from its read of head to its advance `[MUST]`.** A compare-and-swap alone does not meet this: it cannot stop a writer advancing head between a transcription's check and its advance. **Writers in scope (normative enumeration):** auto-version emits (§6.1); `merge` three-way and fast-forward (this operation); `checkout` (§4.4.12); `commit` (§4.4.1); `cherry-pick` (§4.4.15); `revert` (§4.4.16); `revision:push` recipient-side integrate (§4.4.9); future version-transcription operations.

**The serialization MUST NOT deadlock when writers of nested prefixes run at once `[MUST]`**: a writer's own writes may trigger a writer of a covering or a nested prefix, and those run within its section. One section per peer is one conformant way; its cost is that head writers of unrelated prefixes take turns. A section holds only local work (bindings, a trie build, the head write) and never a network wait: a `fetch` or `pull`'s transfer runs outside it.

**A transcription checks that head is still `from` before its first binding, and no writer of that prefix's head advances it between the check and the transcription's own advance `[MUST]`.** A head that moved answers `200` with `status: "stale_local_head_retry"` `[MUST]`, for every writer listed above, names no version, and **applies nothing**. The conditional bind stays: live writes are not head writers, and a user's edit made during the transcription is left alone. **The check and the binding are one step against every other write to that path `[MUST]`: a write that lands after the check is not overwritten.** A write that lands between two paths is seen by the next path's check; one that lands inside one path's read and write is the case this sentence exists for, and only concurrency makes one.

*(3) A merge that reaches an existing root is a cross-link.* Same root with different parents is a **legitimate cross-link version**: the standard CRDT case where two peers reach the same content state via different lineage (parent histories) and need a cross-link to converge their DAGs. Treating it as oscillation aborts the merge and leaves heads stuck at divergent terminals — convergence becomes impossible. **A merge of two heads with different roots whose result reaches an existing root MUST be committed** as `{root, sorted[local, remote]}`; its parents' roots differ, so it is a content version. **Two heads with one root go in by *Two heads with one root* below `[MUST]`**, never by keeping the higher head and never by a cross-link of the two heads themselves. **No merge candidate can repeat an ancestor's full identity**: a candidate names `local_head` as a parent, and a version is named by the hash of content that includes its parents, so no ancestor of `local_head` can do so without a hash cycle. There is no oscillation branch to detect.

**Two heads with one root `[MUST]`.** A cross-link, a content version and the content versions under a version are §3.4's. When `merge` finds the two heads diverged with one root:

1. `N` is the members of the content versions under `local_head` and under the remote head that no other member descends from.
2. The target `X` is `N`'s one member when it has one, and otherwise the version `{root, parents: sorted(N)}`.
3. If `X` is `local_head`, nothing is written. Otherwise `X` is stored and head moves to `X` under invariant (2), binding nothing: both heads have one root, so the live tree already matches.
4. The answer is `200 converged_identical` with `version: X`. Under `dry_run` nothing is stored or moved, and the answer is the same.

`X` is a content-addressed function of `N`, so two peers computing it store one entity, and two peers whose heads cover the same content versions hold the same head, which `check_relationship` answers `in_sync`. A parent this peer does not hold, or a walk that meets a shallow boundary, answers `409 shallow_history` (§3.3). **Why it settles:** every content version under the old head is under the new one, so no lineage is dropped; head moves only when the content versions under it grow, except for one step replacing a cross-link this rule did not build (which may move head to the one content version that cross-link covers: the same content, nothing lost); a stale remote head covers a subset of the fresh one, so it can delay that growth and never fork it. With no writes no content version is made, so the cross-links a peer mints are bounded by the content versions it learns of, never by how often it exchanges. Every follow graph in which each peer reaches each other ends at one head once its heads have one root. `under` and `maximal` are §3.4's.

**Spec house-style commitment (ratified with v3.1 / A.8; extended here).** Any spec amendment introducing a new operation that writes to revision-tracked prefix state MUST extend the writer enumeration in invariants (1) and (2). Implementations adding extension-specific write operations to revision-tracked prefixes MUST surface them for the next cross-impl audit. Reviewers reviewing such amendments MUST verify the enumeration extension is present. This commitment closes the F10 recurring race-class pattern at the spec-process level, parallel to ENTITY-CORE-PROTOCOL.md §5.8 v7.46's cross-peer chain-construction registry.

```
EXECUTE system/revision  operation: "merge"
  params: {
    type: "system/revision/merge-params"
    data: {
      prefix:         "project/"
      remote_version: <hash of remote version to merge>
      strategy:       "three-way"     ; optional per-call override (§5.1)
      dry_run:        false           ; optional: preview without applying
    }
  }
```

```
system/revision/merge-params := {
  fields: {
    prefix:                 {type_ref: "system/tree/path"}
    remote_version:         {type_ref: "system/hash"}
                             ; a version head, a branch, a tag or a remote pointer names
    strategy:               {type_ref: "primitive/string", optional: true}
    deletion_resolution:    {type_ref: "primitive/string", optional: true}
    keep_both_fields:       {array_of: "primitive/string", optional: true}
    keep_both_order:        {type_ref: "primitive/string", optional: true}
    keep_both_order_beside: {type_ref: "primitive/string", optional: true}
    dry_run:                {type_ref: "primitive/bool", optional: true}
  }
}
```

**Per-call values `[MUST]`.** `strategy`, `deletion_resolution` and the three `keep_both_*` fields decide this one merge only, above every other source of rule (§5.1), and are never written. A per-call `strategy` decides every edit-against-edit path, a per-call `deletion_resolution` every delete-against-edit path; a half absent on the call is resolved by §5.1 as if the call named none. **They are validated at call time** by §2.3's rejection contract: a `strategy` outside §2.3's table, or a `deletion_resolution` of `keep-both`, `lww` or any value outside §2.3's table, answers `400 invalid_strategy` before anything is fetched or merged. A per-call value on a prefix other peers also merge voids §7.2's guarantee for that merge.

**Algorithm:**

```
handle_merge(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  remote_version_hash = params.data.remote_version

  validate_per_call_values(params.data)                 ; §2.3's rejection contract: 400 invalid_strategy
  local_head = tree.get("system/revision/" + prefix_hash + "/head")

  ; Check relationship (§3.4). At a shallow boundary it may have no answer.
  relationship = check_relationship(local_head, remote_version_hash)
  if relationship is NO_ANSWER(boundary):
    return error(409, "shallow_history", {version: boundary})

  if relationship == "in_sync":
    return {status: "already_in_sync"}

  if relationship == "behind":
    ; Fast-forward: local is ancestor of remote.
    ;
    ; Diff baseline is the committed local head's trie root, NOT the live tree
    ; (per the Version-transcription invariants block below — v3.2 / A.3).
    ; In-flight live-tree writes pending auto-version capture MUST be
    ; preserved through the operation.
    remote_version = content_store.get(remote_version_hash)
    if not params.data.dry_run:
      ; Compute the local trie baseline.
      if local_head is null:
        ; First-ever sync: local trie is empty, only "set" operations apply.
        local_trie_root = empty_trie_root()
      else:
        local_version = content_store.get(local_head)
        local_trie_root = local_version.data.root

      ; Apply the diff between local and remote tries:
      ;   - set: paths added/changed in remote relative to local
      ;   - remove: paths present in local trie ∧ absent from remote trie
      ;             ∧ have a deletion marker in target version's history
      ;             (per v3.1 deletion-marker semantics — §6.6 retention,
      ;             §4.4.4 Amendment 3 apply translation)
      ; Paths present in the live tree but absent from BOTH local and remote
      ; tries are in-flight writes / untracked paths and MUST be preserved.
      (sets, unbinds) = version_transcription_diff(local_trie_root, remote_version.data.root)
      if transcribe(prefix, local_head, remote_version_hash, sets, unbinds) == STALE:
        return {status: "stale_local_head_retry"}
      record_fast_forward_conflicts(prefix, local_head, remote_version_hash)   ; below
    return {status: "fast_forward", version: remote_version_hash}

  if relationship == "ahead":
    return {status: "already_ahead"}

  ; Diverged — need actual merge

  ; Two heads with one root (MUST; invariant (3)): decided before the merge base.
  local_version = content_store.get(local_head)
  remote_version = content_store.get(remote_version_hash)
  if local_version.data.root == remote_version.data.root:
    N = maximal(under(local_head) ∪ under(remote_version_hash))
    if N is SHALLOW(boundary):
      return error(409, "shallow_history", {version: boundary})
    if len(N) == 1:
      X = the one member of N
    else:
      X = {type: "system/revision/entry", data: {root: local_version.data.root, parents: sorted(N)}}
    X_hash = content_hash(X)
    if X_hash != local_head and not params.data.dry_run:
      content_store.put(X)                            ; when new
      update_head(prefix, X_hash)                     ; invariant (2); binds nothing
    return {status: "converged_identical", version: X_hash}

  ; The order at a path (below): under "deterministic" it is read per path from
  ; the two entities; under "caller-perspective" the caller's side is local.
  version_config = find_version_config(prefix)
  merge_order = "deterministic"
  if version_config is not null and version_config.data.merge_order is not null:
    merge_order = version_config.data.merge_order
  caller_head = local_head
  other_head = remote_version_hash
  caller_version = content_store.get(caller_head)
  other_version = content_store.get(other_head)

  ; The merge base (§3.3): one version or a virtual base, never guessed across
  ; a shallow boundary.
  base = find_merge_base(caller_head, other_head)
  if base is SHALLOW(boundary):
    return error(409, "shallow_history", {version: boundary})
  base_version = base                                    ; null: independent histories
  base_name = content_hash(base_version) if base_version else null

  ; The merge base's rule record (§2.3a, §5.1 step 0), read from its root (a
  ; virtual base's too). A record the base binds and this peer does not hold
  ; is never skipped: 409, naming the base.
  rule_record = read_rule_record(base_version)          ; null when none, or no base
  if rule_record is NOT_HELD:
    return error(409, "shallow_history", {version: base_name})

  ; Get trie root nodes
  caller_root = content_store.get(caller_version.data.root)
  other_root = content_store.get(other_version.data.root)
  base_root = content_store.get(base_version.data.root) if base_version else null

  ; Merge path by path
  ;
  ; Merge tracks two outputs:
  ;   merged_bindings — paths with live entities (for the trie)
  ;   deletions       — paths to remove from the tree (not in the trie)
  ;
  ; A path absent from a trie means it was deleted (or never existed).
  ; Deleted paths are simply absent from the trie.
  ;
  ; Note: Implementations SHOULD use the trie-aware version merge algorithm
  ; (§5.5) for O(changes * depth) performance. This flat algorithm shows
  ; the logical merge; it is equivalent but O(total_paths).

  ; Walk tries to collect all bindings as path → hash maps
  caller_bindings = bindings_map(collect_all_bindings(caller_root, ""))
  other_bindings = bindings_map(collect_all_bindings(other_root, ""))
  base_bindings = bindings_map(collect_all_bindings(base_root, "")) if base_root else {}

  merged_bindings = {}
  deletions = []
  conflicts = []

  all_paths = union(keys(caller_bindings),
                    keys(other_bindings),
                    keys(base_bindings))

  for path in all_paths:
    caller_hash = caller_bindings.get(path)     ; null = absent (deleted or never existed)
    other_hash = other_bindings.get(path)       ; null = absent
    base_entity = base_bindings.get(path)
    (local_hash, remote_hash) = order_at_path(caller_hash, other_hash, merge_order)
    caller_side = "local" if local_hash == caller_hash else "remote"

    if local_hash == remote_hash:
      ; Same on both sides — no conflict (includes both-null = both deleted)
      if local_hash is not null:
        merged_bindings[path] = local_hash
      else:
        deletions.append(path)

    elif local_hash == base_entity:
      ; Only remote changed — take remote (may be a deletion)
      if remote_hash is not null:
        merged_bindings[path] = remote_hash
      else:
        deletions.append(path)

    elif remote_hash == base_entity:
      ; Only local changed — keep local (may be a deletion)
      if local_hash is not null:
        merged_bindings[path] = local_hash
      else:
        deletions.append(path)

    else:
      ; Both changed differently — apply merge strategy
      ;
      ; This includes delete-vs-edit conflicts:
      ;   local_hash is null, remote_hash is not  → local deleted, remote edited
      ;   remote_hash is null, local_hash is not  → remote deleted, local edited
      ;   both non-null but different              → edit-vs-edit conflict
      ;
      ; A side is deleted when its hash is null or a deletion marker
      ; (ENTITY-NATIVE-TYPE-SYSTEM §4.9). A delete against an edit is
      ; decided by deletion_resolution (§2.3, §5.1).
      ; Custom merge handlers decide based on domain semantics.

      strategy = effective_strategy(path, params.data, rule_record)    ; §5.1, for the record
      result = resolve_leaf_conflict(base_entity, local_hash, remote_hash, path,
                                     params.data, rule_record)          ; §5.1

      if result is not null and result.resolved:
        if result.hash is not null:
          merged_bindings[path] = result.hash
        else:
          deletions.append(path)       ; strategy resolved to "delete"
        ; Handle strategies that produce additional bindings (e.g., keep-both)
        if result.additional_bindings is not null:
          for (additional_path, additional_hash) in result.additional_bindings:
            merged_bindings[additional_path] = additional_hash
      else:
        ; Unresolved conflict: `low` at an edit against an edit; the edit at
        ; a delete against an edit (§2.2, §2.3). The bound side is `local`.
        if is_deleted(local_hash):
          (local_hash, remote_hash) = (remote_hash, null)
          caller_side = "local" if local_hash == caller_hash else "remote"
        elif is_deleted(remote_hash):
          remote_hash = null
        merged_bindings[path] = local_hash

        ; Store conflict as side-channel metadata.
        ; If an existing conflict exists at this path (from a prior merge),
        ; the new conflict supersedes it — linking to the old via `supersedes`.
        existing_conflict = tree.get("system/revision/" + prefix_hash + "/conflicts/" + path)

        conflict = {
          type: "system/revision/conflict"
          data: {
            path: path, base: base_entity,
            local: local_hash, remote: remote_hash,
            strategy: strategy.name, caller_side: caller_side,
            version_local:  caller_head if caller_side == "local" else other_head,
            version_remote: other_head if caller_side == "local" else caller_head,
            supersedes: existing_conflict   ; null if no prior conflict
          }
        }
        conflict_hash = content_store.put(conflict)
        tree.put("system/revision/" + prefix_hash + "/conflicts/" + path, conflict_hash)
        conflicts.append(path)

  if params.data.dry_run:
    dry_status = "would_merge" if len(conflicts) == 0 else "would_conflict"
    return {status: dry_status, conflicts: conflicts,
            merged_count: len(merged_bindings), deleted_count: len(deletions)}

  ; Create merge version
  ; The trie contains only live bindings — deletions are absent
  ; Build trie from merged bindings (EXTENSION-TREE.md §3.3)
  trie_root_hash = build_trie(sorted(merged_bindings.items()))

  merge_version = {
    type: "system/revision/entry"
    data: {
      root:    trie_root_hash,
      parents: sorted([caller_head, other_head])
    }
  }
  merge_version_hash = content_store.put(merge_version)

  ; One act, one version: the bindings land conditionally with auto-version
  ; suppressed for this prefix; head and the active branch advance once, last.
  if transcribe(prefix, caller_head, merge_version_hash, merged_bindings, deletions) == STALE:
    return {status: "stale_local_head_retry", conflicts: conflicts}

  return {
    status: "merged" if len(conflicts) == 0 else "merged_with_conflicts",
    version: merge_version_hash,
    conflicts: conflicts
  }

transcribe(prefix, from_head, to_version, sets, unbinds):
  ; Shared by merge (both arms), the pull that wraps it, cherry-pick and revert.
  ; Runs inside the head writers' serialization (invariant (2)), from the head
  ; check to the advance.
  H = prefix_hash(prefix)
  if tree.get_hash(H + "/head") != from_head:
    return STALE                                  ; head moved: apply nothing
  from_trie = trie_bindings(from_head)            ; empty when from_head is null
  if not store_offers_atomic_batch():
    tree.put("system/revision/" + H + "/applying", applying_record(
        prefix: prefix, version: to_version, from: from_head,
        capability: apply_capability(ctx, prefix)))     ; below: the record the apply writes
  with auto_version_suppressed(prefix):           ; §6.1's carve-out
    for (path, hash) in sets:  conditional_bind(prefix + path, from_trie.get(path), hash)
    for path in unbinds:       conditional_bind(prefix + path, from_trie.get(path), null)
  tree.put(H + "/head", to_version)               ; no head writer ran since the check
  advance_active_branch(H, to_version)
  tree.put("system/revision/" + H + "/applying", null)
  return DONE

conditional_bind(path, read_value, target_value):
  ; Compares LIVE values: the live value of a deletion marker is unbound.
  ; One step against every other write to the path (invariant (2)): a
  ; compare-and-swap against live(read_value), or the check and the write
  ; under one hold of the path.
  atomically at path:
    current = tree.get_hash(path)
    if current == live(target_value): return      ; already the target's value
    if current != live(read_value): return        ; a live write: left alone
    tree.put(path, live(target_value))            ; a deletion marker translates to an unbind

live(value):
  return null if value is a deletion marker else value

order_at_path(caller_hash, other_hash, mode):
  ; Reads two entities, never a version hash (§3.3).
  if mode == "caller-perspective":
    return (local: caller_hash, remote: other_hash)
  ; "deterministic": low is the smaller floor-format content hash,
  ; compared as unsigned bytes; absence orders after any entity
  if other_hash is null or (caller_hash is not null and floor_hash(caller_hash) <= floor_hash(other_hash)):
    return (local: caller_hash, remote: other_hash)
  return (local: other_hash, remote: caller_hash)

```

**The order at a path `[MUST]`.** Wherever a merge chooses between the two sides' entities at a path, `order_at_path` names one `local` and one `remote`. Two modes are defined:

- **Deterministic** (default): **`low` is the entity whose content hash is smaller** (the floor format, compared as unsigned bytes) and is `local`; **`high` is the other** and is `remote`. Two different entities have two hashes, so the order is total; two equal entities are not a conflict. It reads the entities, never a version hash: a version hash is minted by merging and encodes the order merges ran in, so a rule that read one would bind different entities wherever the same writes met in a different order. **`keep-both`**: where `keep_both_order` does not decide, `low` keeps the path and `high` goes beside it. **An unresolved conflict**: `low` is bound at the path and is the conflict entity's `local`; `caller_side` says which side was the caller's. **`source-wins` takes `high`, `target-wins` takes `low`**: under `deterministic` they are a fixed pick from content, never *incoming* or *mine*. `deletion_resolution` reads which side deleted, never this order, and a delete against an edit left open binds the edit (§2.3).
- **Caller perspective**: `local` = the caller's side, `remote` = the incoming one. `source-wins` means "incoming wins," `target-wins` means "keep mine." Intuitive for human reasoning. Produces different results on different peers for asymmetric strategies. A deployment that means *incoming wins* uses it with an authoritative peer.

| Mode | Symmetric strategies (field-level, LWW, CRDT) | Asymmetric strategies (source-wins, target-wins) |
|------|-----------------------------------------------|--------------------------------------------------|
| Deterministic | Convergent | Convergent: one entity at a path wherever, and in whatever order, the two sides meet |
| Caller perspective | Convergent | Convergent only with authoritative peer |

**Guidance:** The default `deterministic` mode is appropriate for p2p meshes and auto-versioned prefixes. Deployments with an authoritative peer MAY use `caller-perspective` for git-style caller-centric history. Symmetric strategies converge in both modes — the choice only affects asymmetric strategies.

**Two peers that keep merging each other's merges.** Under the default `deterministic` order, two peers merging one pair of heads make one version (§7.2), and the next pull is a fast-forward. Under `caller-perspective`, with genuine conflicts and an asymmetric strategy (`source-wins`, `target-wins`), they can make a new version each round. **Heads with one root settle by *Two heads with one root*, because a cross-link is named by the content versions under it**, so a stale view of the other side's head makes no new version. Neither needs a detection: no merge candidate can repeat an ancestor's full identity (invariant (3)).

**One act, one version `[MUST]`.** A version is a claim about the tree that a writer made, and a transcription moves the tree from one version to another, so the only version it records is the one it names. `merge`, the `pull` that wraps it, `cherry-pick` and `revert` (each a *transcription*) apply their bindings with auto-version suppressed for their own prefix, inside the per-prefix serialization §6.1 requires. **Head, and the active branch, advance once, after the last binding lands.** Intermediate versions would each bind the paths not yet applied to the deletion marker, which a later merge reads as deletions somebody made, and they cost Θ(N²) for N paths.

- **Each binding is conditional, on first apply and on completion `[MUST]`.** Path *p* is bound only if it still holds the value the transcription read from the head it replaces (`from`'s trie). It is skipped if it already holds the target's value. Otherwise the live write is left alone. Other writers during the apply are serialized behind it (§6.1), and their writes are captured by the next auto-version emit.
- **Where the store offers an atomic batch, the apply SHOULD be one batch**, and no record is written. Otherwise the transcription records what it is applying before its first binding, at `system/revision/{H}/applying`, and removes it after head advances:

  ```
  system/revision/applying := {
    fields: {
      prefix:     {type_ref: "system/tree/path"}   ; absolute: {H} is a hash
      version:    {type_ref: "system/hash"}        ; the version being applied
      from:       {type_ref: "system/hash", optional: true}   ; the head it replaces
      capability: {type_ref: "system/hash", optional: true}   ; the capability the apply ran under
    }
  }
  ```

- **An unfinished transcription is completed or rolled back before the peer serves the prefix** (`SYSTEM-COMPOSITION` §6.7.4.1), and is never captured as a version: **while a record that would arm its completion (below) is bound for a prefix, auto-version records no version under it.** A record that would not arm suppresses nothing.

**Completing an unfinished transcription `[MUST]`.** Completion re-applies the record's version with conditional binds; rollback binds `from`'s values the same way. Either is an access under a capability, never the peer's own act:

- **The record carries `capability`**, the hash of the capability the apply's binding writes were checked against: the caller's verified capability (`ENTITY-CORE-PROTOCOL` §6.8 row 1). The handler keeps its chain as a handler that stores authority keeps one (core §6.5). **An apply the peer made as its own act (a peer-root dispatch) arms a standing capability for it**: granter and grantee the local peer, scope `put` on the bindings of the prefix being applied, no expiry, recorded at issuance (core §5.1, *Issuance records*); the record names it. The handler drops a retained chain when it removes the record.
- **Completion arms only a record the apply itself wrote**, told apart by something a tree `put` cannot produce: the handler kept the record's content hash beside the retained chain when the apply wrote it, where that retention survives a restart, or the record carries the peer's signature. Any other record completes nothing, binds nothing, and is removed under the handler's own grant; head stays where it is. A record with no `capability` completes nothing. A record is never read as the peer's own act because a field is absent. **The proof ends with the record:** every committed write or removal at the record's path, whoever makes it (the transcription's own removal, the handler's replacing write, a start-up sweep, another writer's `put`), withdraws it, so the same bytes bound again arm nothing. A write that binds the hash already bound there changes no binding and ends nothing.
- **Completion is a row-1 access under the standing capability** (core §6.8 row 1): the chain is verified from what was kept, held, unrevoked and valid now, and each binding is checked with `check_caller_path` against it, with the handler's serve bound as the ceiling. **When the capability no longer holds, or does not cover a binding, completion binds nothing more:** the record is removed, head stays at `from`, and the bindings that already landed stay, captured by the next auto-version emit. A completion that has neither the handler's grant nor its serve bound decides nothing and leaves the record.
- **When head is neither the record's version nor `from`**, another act moved the prefix after the apply stopped: the record is removed, nothing more is bound, and head stays where it is.

**Partial application under mid-op failure.** A binding write that returns a non-success status (4xx/5xx) leaves the transcription unfinished: head stays at `from`, and the record is completed or rolled back as above. A cascade halt (207 from `tree.put`) is not a failure of the binding: the binding landed, the transcription continues, and the 207 detail is collected in `cascade_warnings`. `partial_applied` reports that bindings were not written; `cascade_warnings` that some were written and a consumer halted. A result may carry neither, either or both.

**Independent merges across peers.** Two peers that independently merge one pair of heads produce the same version (§7.2), and no other.

**A fast-forward records the follower's own conflicts `[MUST]`.** A peer that fast-forwards over a merge version naming the peer's own previous head as a parent classifies that merge's paths three-way under its own merge configuration, and records a conflict (§2.2) at each path it classifies as conflicted, with `caller_side` naming its own previous head's side. It changes no binding and mints no version. The trigger is the fast-forward's tip. **When a later fast-forward rebinds a path holding a conflict**, by a version that is not a merge leaving that path conflicted, the conflict is settled by that version and removed, whoever recorded it. A settlement that keeps the value the path already binds rebinds nothing, and settles no other peer's conflict by this rule; that peer settles it by its own `resolve`. *(Informative.)* An application that carries a member's settlement may resolve this peer's conflict to the value the path already binds, when this peer is at that member's head and the member's own record says it settled at that head; a member that never wrote a settlement settles nobody.

#### 4.4.5 resolve

Resolve a conflict at a path.

```
EXECUTE system/revision  operation: "resolve"
  params: {
    type: "system/revision/resolve-params"
    data: {
      prefix:   "project/"
      path:     "config.toml"
      resolved: <hash of resolved entity>
    }
  }
```

```
system/revision/resolve-params := {
  fields: {
    prefix:   {type_ref: "system/tree/path"}
               ; Subtree prefix
    path:     {type_ref: "system/tree/path"}
               ; Relative path within prefix where the conflict exists
    resolved: {type_ref: "system/hash", optional: true}
               ; Content hash of the resolved entity to place at the path.
               ; Null means "delete the path" (resolve by removal — neither
               ; side's entity should exist at this path). Valid for
               ; create/delete conflicts where the user decides neither side wins.
  }
}
```

**Algorithm:**

```
handle_resolve(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  path = params.data.path
  full_path = prefix + path
  conflict_path = "system/revision/" + prefix_hash + "/conflicts/" + relative_path

  ; Verify conflict exists
  conflict_hash = tree.get(conflict_path)
  if conflict_hash is null:
    return error(404, "no_conflict", "No conflict at " + full_path)

  ; Verify resolved entity exists in content store (when non-null)
  if params.data.resolved is not null:
    if not content_store.has(params.data.resolved):
      return error(404, "resolved_not_found",
        "Resolved entity hash not found in content store")

  ; Put resolved entity at the original path (null = unbind/delete)
  tree.put(full_path, params.data.resolved)

  ; Remove conflict entry
  tree.put(conflict_path, null)    ; remove binding

  ; Count remaining conflicts for this prefix
  remaining = len(tree.list("system/revision/" + prefix_hash + "/conflicts/"))

  return {
    type: "system/revision/resolve-result",
    data: {path: path, resolved: params.data.resolved, remaining_conflicts: remaining}
  }
```

The resolve operation:
1. Verifies a `system/revision/conflict` entry exists at the system conflict path
2. Verifies the resolved entity hash exists in the content store (when non-null)
3. Puts the resolved entity at the original path (replacing the local version), or unbinds the path (when resolved is null)
4. Removes the conflict entry from `system/revision/conflicts/`
5. Returns the remaining conflict count for the prefix
6. Does NOT create a new version — the caller creates a version when all conflicts are resolved (or whenever they choose)

**Post-resolution commit.** The resolve operation does not create a version. When `remaining_conflicts` reaches zero, the caller SHOULD commit to record the fully-resolved state. Under `auto_version: true`, the tree.put from resolve triggers auto-version — the resolved state is captured automatically. Under `auto_version: false`, the caller is responsible for committing.

#### 4.4.6 fetch

Get version DAG metadata without applying it. The revision handler mediates its own transfer — no content handler dependency. **Served** (no `remote`), `fetch` answers from this peer's history. **In client mode** (`remote` given), this peer runs the transfer against the named remote, as `pull` does, and binds nothing in the live tree: that is **following** (§6.3).

```
EXECUTE system/revision  operation: "fetch"
  params: {
    type: "system/revision/fetch-params"
    data: {
      prefix:  "/{peerD}/"
      since:   [V_a_hash, V_b_hash]  ; what the caller holds (absent for full DAG)
      depth:   50                    ; max versions to return (optional)
    }
  }
```

```
system/revision/fetch-params := {
  fields: {
    prefix:        {type_ref: "system/tree/path"}
                    ; Local prefix — identifies the local revision config
                    ; and metadata subtree
    remote_prefix: {type_ref: "system/tree/path", optional: true}
                    ; Remote peer's prefix for the same content.
                    ; Default: `prefix` as the caller gave it, sent
                    ; unresolved, so the remote resolves it in its own
                    ; frame (see *The remote's prefix* below).
                    ; When set, the handler uses this prefix when querying
                    ; the remote peer's revision handler (status, fetch-entities).
    remote:        {type_ref: "primitive/string", optional: true}
                    ; Client mode: the remote peer to fetch from, as push-params.remote.
    since:         {array_of: {type_ref: "system/hash"}, optional: true}
             ; Stop watermark: the walk returns no member and no ancestor
             ; of one. Absent or empty: the full DAG from HEAD.
    frontier:      {array_of: {type_ref: "system/hash"}, optional: true}
             ; The walk begins AT each listed version, inclusive, instead
             ; of the head. Each listed version is returned, and the walk
             ; from it still stops at `since`.
    depth:  {type_ref: "primitive/uint", optional: true}
             ; Maximum number of versions to fetch from the remote head.
             ; Default: unlimited (fetch entire history). When set, the
             ; DAG walk stops after this many versions. The oldest fetched
             ; version becomes a shallow boundary — its parents may not
             ; be locally available. Subsequent operations (find-ancestor,
             ; merge) that walk past the boundary will see a truncated DAG.
  }
}
```

**Protocol:**

The remote revision handler:
1. Checks capability (does requester have version access for this prefix?).
2. Walks DAG from HEAD (or from each `frontier` version) back to `since` (or root if absent).
3. Collects version entries + the root trie node entity for each version (the node itself, not its children — child node hashes are visible in the root's entries but not resolved).
4. Returns a `system/envelope` result: root is a `system/revision/fetch-result`, included contains the version entries and root trie node entities.

```
Response:
  result: {
    type: "system/envelope"
    data: {
      root: {
        type: "system/revision/fetch-result"
        data: {
          head:     V_head_hash
          versions: [V5_hash, V4_hash, V3_hash]    ; DAG order
          has_more: false                           ; pagination
        }
      }
      included: {
        V5_hash: version_entry_entity
        V4_hash: version_entry_entity
        V3_hash: version_entry_entity
        root_V5_hash: trie_root_node               ; top-level entries + child hashes
        root_V4_hash: trie_root_node
        root_V3_hash: trie_root_node
      }
    }
  }
```

After fetch, the client has:
- The full version DAG structure (version entries with trie root + sorted parents).
- Root trie nodes (depth 1 only) — enough to see which top-level subtrees changed between versions.

The client does NOT yet have the full trie or the data entities. It can see which subtrees changed by comparing root trie node child hashes across versions. The client controls transfer granularity by walking deeper via `fetch-entities` — the server never preemptively sends deeper trie levels.

**The walk `[MUST]`.**
- **Behind `since`** is each member and every version reachable from one by parent links. The returned set is the versions reachable from the walk's start and behind no member. `since` names what the caller **holds**, so it is read by ancestry and not by §3.4's *at or behind*, which says where a version's content is: a caller that holds every content version under a cross-link does not thereby hold the cross-link's own entry.
- **A member that is not a version of the prefix's history** is a watermark the responder cannot place, and **it is dropped alone `[MUST]`**: the walk runs from the rest. With no member left the walk runs as if no `since` were given. `has_more` stays exact. It is not a fault, and it costs only versions the caller already holds; a caller that names content versions (§4.4.8) gives the responder members it can place.
- **`frontier`:** each listed version must be a version of the prefix's history, or the answer is `404 version_not_found`. **A listed version is returned even when it is behind `since` `[MUST]`. The walk from it still stops at `since`.** A responder never refuses an explicit ask because it judges the caller to hold the version: the caller knows what it holds, and `since` is only its summary of that.
- **`has_more` is true exactly when** a version reachable from the walk's start, and either listed in `frontier` or behind no member of `since`, was not returned.
- **The order `[MUST]`.** The responder returns versions so that each comes after every walked version that names it as a parent. Then no returned version is an ancestor of an unreturned one, and no `frontier` page repeats a version. Breadth-first in Kahn's order over the walked set is the reference. §3.2's freedom of traversal order stands for `log`.
- **The frame budget.** The responder returns versions in that order while they fit in one frame, and at least one. A cut sets `has_more`.
- **A prefix that has a history and no head** (a follower that fetched and never went in) is served: `frontier` is checked against the history, the walk runs, and the answer's `head` is absent.

**Client mode `[MUST]`.** With `remote`, this peer fetches from that remote, then `fetch-entities` until every entity the fetched versions' tries name is held, as `pull`'s fetch half does (§4.4.8: every page, the same answers on failure).
- **It is authorized as `pull` is:** a caller holding only `fetch` is refused `403 capability_denied` before any outbound act. A grant of `fetch` is for reading this peer's history, and must not make this peer dial a third peer and write its references.
- **A `frontier` its caller supplied** was declared by no version the remote served, so a `404 version_not_found` to it is the remote answering with an error: `502 remote_refused`, `remote_status` 404, `remote_code` `version_not_found` (§4.4.8's table). Only a frontier a served version declared is an `incomplete_walk`.
- **The remote's prefix `[MUST]`.** The prefix sent to the remote is `remote_prefix`, or else `prefix` **as the caller gave it, never resolved here**. The remote resolves it in its own frame (core §1.4): a peer-relative prefix names the remote's own subtree at that path, and an absolute one names that path as the remote holds it. Resolving it first would ask the remote for its copy of this peer's subtree, a different prefix with its own history. The same holds for `pull` (§4.4.8) and `push` (§4.4.9).
- **It binds nothing in the live tree and does not move `head`.** It writes only the content store and the remote pointer `system/revision/{H}/remotes/{peer_id}` (§3.1), to the head the remote answered, **after the trie of every version the operation makes reachable is admitted**, ancestors included.
- **The answer** is the `system/revision/fetch-result` the remote answered and this peer admitted.
- **A transfer that does not complete keeps nothing it received** and writes no pointer. What a transfer receives is supplied to that operation, as `included` is to a request.

#### 4.4.7 fetch-entities

Get entities by hash, validated against the version DAG. The client identifies missing entities by walking the trie incrementally:

```
EXECUTE system/revision  operation: "fetch-entities"
  params: {
    type: "system/revision/fetch-entities-params"
    data: {
      prefix:   "/{peerD}/"
      snapshot: root_V5_hash                    ; trie root hash from version.data.root
      hashes:   [hash1, hash2, hash3, ...]     ; entity hashes to retrieve
    }
  }
```

```
system/revision/fetch-entities-params := {
  fields: {
    prefix:   {type_ref: "system/tree/path"}
               ; Subtree prefix (for capability check)
    snapshot: {type_ref: "system/hash"}
               ; Trie root hash (from version.data.root) these entities belong to
    hashes:   {array_of: {type_ref: "system/hash"}}
               ; Entity hashes to retrieve
  }
}
```

The remote revision handler:
1. Checks capability for this prefix.
2. Validates `snapshot` is a trie root referenced by a version in this prefix's DAG.
3. Validates each requested hash appears in the trie (at any depth).
4. Returns a `system/envelope` result: root is a `system/revision/fetch-entities-result`, included contains the retrieved entities.

```
Response:
  result: {
    type: "system/envelope"
    data: {
      root: {
        type: "system/revision/fetch-entities-result"
        data: {
          found:   [hash1, hash2]
          missing: [hash3]                ; not in content store (GC'd)
        }
      }
      included: {
        hash1: data_entity_1
        hash2: data_entity_2
      }
    }
  }
```

**Hash validation.** The revision handler MUST validate that each requested hash appears in the specified trie root's trie. This prevents the revision handler from becoming an open proxy to the content store. The `snapshot` parameter (trie root hash from `version.data.root`) scopes the validation — like the content extension's blob hash scoping chunk requests.

The `hashes` field can contain both trie node hashes (for walking deeper into the trie) and data entity hashes (leaf bindings). This allows the client to incrementally walk the trie:

1. Fetch gives root trie nodes.
2. Client compares root nodes, identifies changed subtrees.
3. fetch-entities with trie node hashes for changed subtrees — gets deeper trie nodes.
4. Client finds leaf bindings, identifies missing data entities.
5. fetch-entities with data entity hashes — gets actual content.

Steps 3-5 repeat until the client has everything it needs.

`fetch-entities` SHOULD accept up to 1,000 hashes per request. Clients MAY issue multiple `fetch-entities` requests for the same trie root.

#### 4.4.8 pull

Fetch + incremental fetch-entities (trie walk, multiple rounds) + merge in one operation: following and going in, in one operation (§6.3).

```
system/revision/pull-params := {
  fields: {
    ; every field of system/revision/fetch-params (§4.4.6) except `frontier`,
    ; with the same meaning; `remote` is required
    strategy:               {type_ref: "primitive/string", optional: true}
    deletion_resolution:    {type_ref: "primitive/string", optional: true}
    keep_both_fields:       {array_of: "primitive/string", optional: true}
    keep_both_order:        {type_ref: "primitive/string", optional: true}
    keep_both_order_beside: {type_ref: "primitive/string", optional: true}
  }
}
```

The per-call fields are `merge`'s (§4.4.4) and are passed to its `merge` unchanged; a value absent on `pull` is absent on the `merge`. `frontier` is the cursor `pull` drives itself. An interrupted `pull` does not resume from a caller's cursor: it starts again, keeping nothing it received.

**The fetch half `[MUST]`.**
- **Where to start.** A `pull` whose caller passes no `since` passes, as `fetch`'s `since`, **the content versions under its remote pointer** for `remote` in this prefix's history (§3.4), where it holds one `[MUST]`. A cross-link the remote has since replaced is in no reference's reach there, so the pointer itself may be a member the remote cannot place; the content versions under it never are. A caller that passes a `since` gets that `since`.
- **Every page.** `pull` repeats `fetch` with `frontier` set to the parents named by received versions that are neither received nor in the local history, while `has_more` holds, and merges only after the last page. How many pages a puller asks for is its own resource policy; a `pull` that stops has refused nothing and writes no reference.
- **Deepening.** At `409 shallow_history` from its merge (§3.3, §3.4), `pull` asks the remote's `fetch` for a `frontier` page of the boundary's unheld parents, with no `since`, reads every page, and merges again. The remote pointer stays at the head the first page named. **One deepen per boundary:** if after every page the same boundary still decides, the answer is `502 incomplete_walk`, `missing_hash` the smallest unheld parent and `declared_by` the boundary.
- **The remote pointer** is written as client-mode `fetch` writes it (§4.4.6), before the merge. **A `pull` whose merge half is refused leaves it standing**: following and going in are two acts.

**A failed `pull` says which party failed `[MUST]`.** The remote leg's failures are answered so a caller can tell *try later* from *ask for a grant* from *the remote cannot produce its own history*:

| what happened in the remote leg | the answer `pull` gives |
|---|---|
| **No answer:** the request got no valid response, or a responder refused the connection | that code, as itself: `ENTITY-CORE-PROTOCOL` §6.12's per-request transport codes (`recv_timeout`, `connection_broken`) or §4.7's connection codes |
| **The dial reached no responder:** no transport profile is usable, or none establishes a session | `503 service_unavailable`, with a message that says which |
| **An answer arrived that is not the declared envelope** (not a `system/revision/fetch-result` or the `fetch-entities` result), or an error answer with no `code` | `502 protocol_error` (§6.12) |
| **This peer refused its own outbound act** before anything was sent (its handler grant does not reach the remote) | that refusal, as itself (`403 capability_denied`), never `remote_refused`. A kernel that cannot yet tell its own refusal from the remote's reports `REV-PULL-OWN-GATE` as a row it does not meet |
| **The remote answered with an error** to `fetch` or `fetch-entities` | `502 remote_refused`, whose error entity carries `remote_status` (`primitive/uint`) and `remote_code` (`primitive/string`), copied from the remote's error; never the remote's message |
| **The remote did not serve what its own history declares:** a trie node or entity a fetched version declares comes back `missing`, a `fetch` result omits the entry of the head it names, or the remote answers `404 version_not_found` to any `frontier` that a version the remote served declared | `502 incomplete_walk`, carrying `missing_hash` and `declared_by` (`EXTENSION-TREE` §3.8 R1, R3). Terminal, never retried (R5) |

A failure of the local `merge` keeps the codes §4.4.4 and §9.5 give it. No binding is written by a `pull` whose remote leg failed.

**An empty remote is a result, not an error `[MUST]` (v3.13).** When the remote has no versions at the
requested prefix — the fetched head is the zero hash — `pull` returns **`200`** with
`merge-result.status = "remote_empty"` and `version` absent. It MUST NOT be reported as a `500`:
nothing failed internally, and a peer that answers `500 remote_empty` tells a caller its own machinery
broke when the honest answer is that the remote has nothing to send. The criterion is the same one
`EXTENSION-TYPE` Appendix A applies — ***can the declared result type carry the outcome?*** — and
`merge-result.status` is precisely the field for it, with `version` already specified as absent for the
outcomes that produce no merge.

```
handle_pull(ctx, params):
  fetch_result = handle_fetch(ctx, params)
  if fetch_result.status == "up_to_date":
    return fetch_result

  ; Incrementally fetch entities via trie walk
  ; (implementation walks trie nodes, identifies missing data entities,
  ;  issues fetch-entities requests until all needed entities are local)

  ; fetch_result: every page read; the remote pointer written (§4.4.6)
  merge_result = handle_merge(ctx, {
    prefix: params.data.prefix,
    remote_version: fetch_result.remote_head,
    strategy: params.data.strategy,
    deletion_resolution: params.data.deletion_resolution,
    keep_both_fields: params.data.keep_both_fields,
    keep_both_order: params.data.keep_both_order,
    keep_both_order_beside: params.data.keep_both_order_beside
  })
  ; At 409 shallow_history: deepen once per boundary, merge again (above)

  return {status: merge_result.status, version: merge_result.version, conflicts: merge_result.conflicts}
```

#### 4.4.9 push

Send local versions to a remote peer. Push uses the same trie diff mechanism as fetch — the sender computes the delta between its head and the remote's head, then transfers only the missing entities.

**Capability:** The caller needs local revision read access for the prefix (to read the DAG and trie) and remote revision write access (to send version entries and trigger integration). The remote peer validates the incoming version entries and entities against its own capability and DAG constraints.

```
EXECUTE system/revision  operation: "push"
  params: {
    type: "system/revision/push-params"
    data: {
      prefix:   "/{peerD}/"
    }
  }
```

**Protocol:**

1. Get remote's current head (status call — small, just the head hash).
2. Determine relationship (ahead/behind/diverged/in_sync).
3. If ahead: diff local head's trie against remote head's trie to identify missing entities.
4. Send missing version entries + changed trie nodes + changed data entities in one envelope.
5. Remote integrates (fast-forward or merge).

```
handle_push(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  remote_pfx = params.data.remote_prefix or params.data.prefix   ; as given, resolved at the remote (§4.4.6)
  remote_uri = params.data.remote

  local_head = tree.get("system/revision/" + prefix_hash + "/head")
  if local_head is null:
    return {status: "nothing_to_push"}

  ; Step 1: Get remote's current state
  remote_status = execute_remote(remote_uri, "system/revision", "status", {prefix: remote_pfx})
  remote_head = remote_status.data.head

  ; Step 2: Determine relationship
  relationship = check_relationship(local_head, remote_head)

  if relationship == "in_sync":
    return {status: "up_to_date"}

  if relationship == "behind":
    return {status: "behind", message: "Local is behind remote. Pull first."}

  if relationship == "diverged":
    return {status: "diverged", message: "Pull first to resolve divergence."}

  ; Step 3: relationship == "ahead" — compute delta
  ; Collect missing version entries (DAG walk from remote_head to local_head)
  missing_versions = versions_between(remote_head, local_head)

  ; Diff tries to find missing trie nodes and data entities
  local_version = content_store.get(local_head)
  local_root = content_store.get(local_version.data.root)

  if remote_head is not null:
    remote_version = content_store.get(remote_head)
    remote_root = content_store.get(remote_version.data.root)
  else:
    remote_root = null

  ; Collect entities the remote needs:
  ;   - All missing version entries
  ;   - Trie nodes that differ between remote's root and local's root
  ;   - Data entities at changed leaf bindings
  included = {}

  ; Version entries (small — always include all missing)
  for v_hash in missing_versions:
    v = content_store.get(v_hash)
    included[v_hash] = v

  ; Trie diff: walk both tries, collect nodes/entities that exist in local
  ; but not in remote. Same trie walk logic as diff (§4.3 of EXTENSION-TREE.md)
  ; but collecting entities instead of computing a change list.
  collect_missing_entities(local_root, remote_root, included)

  ; Step 4: Send envelope to remote
  send_result = execute_remote(remote_uri, "system/revision", "integrate", {
    type: "system/revision/push-params"
    data: {
      prefix: prefix,
      head: local_head,
      versions: missing_versions
    }
    included: included
  })

  ; Update the remote pointer: only the remote's answer that it holds
  ; local_head writes it (§3.1)
  if send_result.status != 200 or send_result.head != local_head:
    return error_of(send_result)               ; never "pushed"
  tree.put("system/revision/" + prefix_hash + "/remotes/" + remote_peer_id, local_head)

  return {status: "pushed", versions: len(missing_versions)}

collect_missing_entities(local_node, remote_node, included):
  ; If both are real nodes with same hash, entire subtree is shared — skip
  if local_node is not null and remote_node is not null:
    if is_real(local_node) and is_real(remote_node):
      if hash(local_node) == hash(remote_node):
        return

  ; Include the local node itself (if real and not already included)
  if local_node is not null and is_real(local_node):
    node_hash = hash(local_node)
    if node_hash not in included:
      included[node_hash] = local_node

  ; Include data entity at this node's binding
  if local_node is not null and local_node.binding is not null:
    if local_node.binding not in included:
      entity = content_store.get(local_node.binding)
      if entity is not null:
        included[local_node.binding] = entity

  ; Recurse into children using the same decompose/match logic as trie diff
  if local_node is null:
    return

  local_entries = decompose_entries(local_node.entries)
  remote_entries = decompose_entries(remote_node.entries) if remote_node is not null else {}

  for seg in keys(local_entries):
    (local_rem, local_hash) = local_entries[seg]

    if seg not in remote_entries:
      ; Entire subtree is new — collect all nodes and entities
      collect_missing_entities(content_store.get(local_hash), null, included)
    else:
      (remote_rem, remote_hash) = remote_entries[seg]
      if local_rem == remote_rem:
        if local_hash != remote_hash:
          collect_missing_entities(
            content_store.get(local_hash),
            content_store.get(remote_hash),
            included)
      else:
        ; Compression mismatch — resolve at divergence point and recurse
        ; (same resolve_mismatch logic as diff, but collecting entities)
        collect_missing_entities(
          content_store.get(local_hash),
          content_store.get(remote_hash) if remote_hash else null,
          included)
```

**Remote integration.** The remote peer receives the envelope containing version entries, trie nodes, and data entities. The remote stores the entities in its content store, validates the version DAG chain, and integrates the new head — fast-forward if the pushed head covers the remote's current head (the remote's head is at or behind it, §3.4), or merge if the remote has diverged (concurrent push from another peer).

The remote does not need a separate `integrate` operation — the existing `merge` operation handles both fast-forward and three-way merge. The push envelope provides the entities; the merge operation provides the integration logic.

**The remote pointer after a push `[MUST]`.** `push` writes `remotes/{peer_id}` only after the remote has answered that it holds the pushed head (§3.1). A `push` that has not had that answer writes nothing at the pointer and does not answer `pushed`. **A peer whose `push` cannot send** answers `501 unsupported_operation` (`ENTITY-CORE-PROTOCOL` §3.3) until it can; it never answers `pushed` for a version only it holds.

**Diverged state handling.** When the relationship between the local head and the remote head is `"diverged"` (neither is at or behind the other, §3.4), the push operation MUST NOT send entities to the remote. It MUST return `{status: "diverged"}` and the caller MUST resolve the divergence locally (via pull/fetch + merge) before pushing. Implementations that silently proceed with a diverged push create DAG inconsistency at the remote — the remote may fast-forward to the pushed head, losing its own divergent work.

#### 4.4.10 find-ancestor

Find the common ancestor of two versions.

```
EXECUTE system/revision  operation: "find-ancestor"
  params: {
    type: "system/revision/ancestor-params"
    data: {
      prefix:    "project/",
      version_a: <hash>,
      version_b: <hash>
    }
  }
```

```
system/revision/ancestor-params := {
  fields: {
    prefix:    {type_ref: "system/tree/path"}
                ; the history both versions are read in (§9.2)
    version_a: {type_ref: "system/hash"}
    version_b: {type_ref: "system/hash"}
  }
}
```

Returns the merge base (§3.3): one version, the same at every peer. On a criss-cross it is the virtual base's name, `{root, parents: sorted(M)}`, whether or not this peer stores it. `null` only for two admitted versions with no common ancestor; a version that is not admitted answers `404 version_not_found`. At a shallow boundary that decides, `409 shallow_history` with `version` the smallest deciding boundary.

#### 4.4.11 branch

Create, list, or delete branches.

```
EXECUTE system/revision  operation: "branch"
  params: {
    type: "system/revision/branch-params"
    data: {
      prefix: "project/"
      action: "create"          ; "create", "list", "delete"
      name:   "feature-login"   ; branch name (for create/delete)
      from:   <version hash>    ; optional: create branch from this version (default: current head)
    }
  }
```

```
system/revision/branch-params := {
  fields: {
    prefix: {type_ref: "system/tree/path"}
    action: {type_ref: "primitive/string"}
    name:   {type_ref: "primitive/string", optional: true}
    from:   {type_ref: "system/hash", optional: true}
  }
}
```

**Create:**
```
handle_branch_create(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  name = params.data.name
  from = params.data.from or tree.get("system/revision/" + prefix_hash + "/head")

  ; Store branch pointer
  tree.put("system/revision/" + prefix_hash + "/branches/" + name, from)

  return {status: "created", branch: name, version: from}
```

**List:**
```
handle_branch_list(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  branches = tree.list("system/revision/" + prefix_hash + "/branches/")
  active = tree.get("system/revision/" + prefix_hash + "/active-branch")
  return {branches: branches, active: active}
```

**Delete:**
```
handle_branch_delete(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  name = params.data.name

  ; Cannot delete the active branch
  active = tree.get("system/revision/" + prefix_hash + "/active-branch")
  if active == name:
    return error(400, "active_branch", "Cannot delete the active branch. Checkout a different branch first.")

  ; Verify branch exists
  if tree.get("system/revision/" + prefix_hash + "/branches/" + name) is null:
    return error(404, "branch_not_found")

  tree.put("system/revision/" + prefix_hash + "/branches/" + name, null)
  return {status: "deleted", branch: name}
```

#### 4.4.12 checkout

Switch the working tree to a different branch or version.

```
EXECUTE system/revision  operation: "checkout"
  params: {
    type: "system/revision/checkout-params"
    data: {
      prefix:  "project/"
      branch:  "feature-login"     ; checkout by branch name
      ; OR
      version: <version hash>      ; checkout by specific version
    }
  }
```

```
system/revision/checkout-params := {
  fields: {
    prefix:  {type_ref: "system/tree/path"}
    branch:  {type_ref: "primitive/string", optional: true}
    version: {type_ref: "system/hash", optional: true}
  }
}
```

**Algorithm:**

```
handle_checkout(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)

  ; Resolve target version
  if params.data.branch is not null:
    branch_name = params.data.branch
    target_version_hash = tree.get("system/revision/" + prefix_hash + "/branches/" + branch_name)
    if target_version_hash is null:
      return error(404, "branch_not_found")
  elif params.data.version is not null:
    target_version_hash = params.data.version
    branch_name = null
  else:
    return error(400, "must specify branch or version")

  target_version = content_store.get(target_version_hash)

  ; Get trie root nodes
  target_root = content_store.get(target_version.data.root)

  ; Diff baseline (v3.2 / A.3 — Version-transcription invariant): the committed
  ; local head's trie root, NOT the live tree. Auto-version intermediates that
  ; descend from the committed head represent state captured between commits and
  ; are not relevant to the checkout diff. Live-tree paths not present in either
  ; the committed head's trie or target_version's trie are in-flight writes /
  ; untracked paths and MUST be preserved through the operation.
  local_head = tree.get("system/revision/" + prefix_hash + "/head")
  if local_head is null:
    ; No prior commits — empty baseline; only "set" operations apply.
    current_trie_root_hash = empty_trie_root()
    current_root = empty_trie_node()
  else:
    current_version = content_store.get(local_head)
    current_trie_root_hash = current_version.data.root
    current_root = content_store.get(current_trie_root_hash)

  ; Walk tries to collect bindings as path → hash maps
  current_bindings = bindings_map(collect_all_bindings(current_root, ""))
  target_bindings = bindings_map(collect_all_bindings(target_root, ""))

  ; Advance head and active-branch BEFORE applying bindings (§6.1 structural rule).
  ; Head moves to target_version; under auto-version ON, intermediate writes during
  ; the diff apply will create versions chained from target_version. Under auto-version
  ; OFF, the tree writes don't create versions and head remains at target_version.
  tree.put("system/revision/" + prefix_hash + "/head", target_version_hash)

  ; Update active-branch:
  ;   - Checkout by branch: set active-branch to the branch name.
  ;   - Checkout by version: clear active-branch to null (detached mode per §8.3).
  ; This closes a pre-existing gap where checking out a specific version left
  ; active-branch pointing at the previously-active branch.
  if branch_name is not null:
    tree.put("system/revision/" + prefix_hash + "/active-branch", branch_name)
  else:
    tree.put("system/revision/" + prefix_hash + "/active-branch", null)    ; detached

  ; Compute what needs to change and apply.
  ;
  ; Under auto-version ON: each write creates an intermediate version chained from
  ; the current head. Post-operation head is the final intermediate V_N whose root
  ; matches target_version.root. target_version is reachable via ancestor traversal.
  ; If checkout is by branch, auto-version also advances branches/{name} through the
  ; intermediates — the branch tip ends at V_N, not target_version. This is correct:
  ; the collaborative branch has evolved to match target_version's content.
  ;
  ; Under auto-version OFF: tree writes don't create versions. Head stays at
  ; target_version; if by branch, branches/{name} is also unchanged (target is
  ; already its tip).

  ; Paths in current but not in target → remove. Each bind is conditional on the
  ; committed head's value (§4.4.4 invariant (2)), inside the head writers'
  ; serialization as a merge's apply is: a path whose live value is not the
  ; committed head's is a live write, and is left as it is.
  for (path, hash) in current_bindings:
    if path not in target_bindings:
      conditional_bind(prefix + path, current_bindings.get(path), null)

  ; Paths in target → set (creates or updates)
  for (path, hash) in target_bindings:
    current_hash = current_bindings.get(path)
    if current_hash != hash:
      conditional_bind(prefix + path, current_bindings.get(path), hash)

  ; Read final head — differs from target_version under auto-version ON.
  final_head = tree.get("system/revision/" + prefix_hash + "/head")

  return {
    status:         "checked_out",
    target_version: target_version_hash,    ; what was requested
    head:           final_head,             ; actual post-op head
    branch:         branch_name
  }
```

**What checkout does to the tree.** Checkout computes the diff between the current tree state and the target version's trie, then applies it:
- Paths that exist in the current tree but not the target → removed (binding deleted)
- Paths that exist in the target but not the current tree → created (binding set)
- Paths that differ → updated (binding changed)
- Paths that match → unchanged (no write, no history entry)
- A path whose live value is not the committed head's is left as it is

Each of these writes goes through the normal emit pathway — history records every change, subscriptions fire. The checkout is not "magical" — it's just a batch of puts and deletes on the tree, driven by the diff between current and target state.

**Auto-version OFF vs ON semantics.** Checkout has two distinct semantics depending on the auto-version mode. Both are internally correct; they reflect the different contracts of the two modes.

**Under auto-version OFF (manual commit mode),** checkout is a working-copy switch: head moves to `target_version`, tree bindings are adjusted to match, no new versions are created. This matches classical VCS checkout semantics (git, mercurial).

**Under auto-version ON (CRDT collaborative editing mode),** checkout is a state-restoration operation: the system applies changes to the shared tree state until it matches `target_version`'s content. Each binding change produces a new version entry (per §6.1). The post-operation head is a NEW version descending from `target_version` with matching root — representing "we collectively decided to restore our shared state to match this template." This is semantically equivalent to an auto-generated revert-of-everything-since, which is what "go back" means in a CRDT — there is no time travel, only forward evolution that happens to match a prior state.

Both semantics follow from the same underlying algorithm. The ordering fix (head advance before bindings) is required in both cases to satisfy the no-orphan invariant when auto-version is on.

**Result structure.** The result reports both `target_version` (the requested checkout target) and `head` (the actual post-operation head pointer). Under auto-version OFF they are equal. Under auto-version ON, `head` is a new descendant of `target_version` with matching root. Applications should use `head` to display current position and `target_version` to record what the user asked for.

**Cross-peer propagation under auto-version ON.** The intermediate versions V_1...V_N produced during checkout are regular DAG entries. They propagate via normal sync and are observed by subscribers like any other change. Remote peers receive them as additive edits evolving the shared state toward `target_version`'s content. No special cross-peer signaling is needed — checkout under auto-version is just a sequence of ordinary changes.

**When checkout-by-branch is used under auto-version ON:** the branch pointer advances through the intermediates to V_N. The branch tip ends at V_N (a new version), not at the original branch tip. This is correct: under collaborative CRDT semantics, "switching to feature and restoring its content" IS an evolution of the feature branch.

**Read-only alternatives to checkout under auto-version.** Operators who want to inspect an old state without mutating the tree SHOULD NOT use `checkout` under auto-version ON — that operation is always mutating. Use these read-only paths instead:

- **`revision/diff`** (§4.4.14) to compare the current tree against an older version. Returns the set of bindings that differ, without applying changes.
- **`revision/log`** (§4.4.2) to walk version history and inspect ancestor metadata.
- **`revision/fetch`** (§4.4.6) to download V_old's version entry and trie nodes into the local content store, then walk the trie manually to inspect bindings. The fetched trie root (type `system/tree/snapshot/node`) can be traversed recursively to materialize V_old's bindings without affecting the default tree.

Checkout is a state-mutating operation. Under auto-version ON, mutating operations produce versions — there is no read-only mode of checkout that escapes this. If an operator needs to "undo recent changes to match an old state," they are performing a state-restoration operation, which under CRDT semantics IS a set of forward edits (the generated intermediates) regardless of how the operation is named.

**`checkout_under_auto_version` policy.** Revision config MAY include an optional field `checkout_under_auto_version: "allow" | "warn" | "deny"` (default `"warn"`) to surface this distinction at operation time:

- `"allow"` — checkout proceeds silently under auto-version ON; operator is assumed to understand the semantics.
- `"warn"` (default) — checkout proceeds but the operation result includes an informational field indicating intermediate versions were created.
- `"deny"` — checkout is rejected when auto-version is ON for the prefix; the operator must use read-only alternatives (see above) or disable auto-version first.

Implementations that support policy enforcement MUST use the field name `checkout_under_auto_version` exactly. Implementations that don't support this policy MAY ignore the field — the absence of enforcement does not make the implementation non-conformant; it just means the implementation always behaves as if `"allow"` were set. Specifying the field name here prevents per-implementation divergence (`checkout_policy`, `auto_version_checkout_mode`, etc.) that would make operator config non-portable across peers.

**Partial application.** Partial-application semantics identical to merge (see §4.4.4). Pre-write rejection (4xx/5xx) triggers `partial_applied` with unapplied paths listed. Cascade halt (207) is treated as success — the binding landed; the operation continues. Cascade-halt details are surfaced via `cascade_warnings` in the result. Head is not rolled back in either case.

**Uncommitted changes.** A path whose live value differs from the committed head's is a live write, and checkout leaves it as it is (§4.4.4 invariant (2)). The next version records it. Checkout MUST NOT refuse because the tree holds uncommitted changes. The revision handler MAY warn about them (by comparing current tree state to the head's trie root).

#### 4.4.13 tag

Create, list, or delete tags. Tags are immutable named version pointers — once created, a tag cannot be moved to a different version (unlike branches, which advance on commit).

```
EXECUTE system/revision  operation: "tag"
  params: {
    type: "system/revision/tag-params"
    data: {
      prefix:  "project/"
      action:  "create"
      name:    "v1.0"
      version: <hash>
    }
  }
```

```
system/revision/tag-params := {
  fields: {
    prefix:  {type_ref: "system/tree/path"}
    action:  {type_ref: "primitive/string"}
              ; "create", "list", "delete"
    name:    {type_ref: "primitive/string", optional: true}
              ; Tag name (required for create/delete)
    version: {type_ref: "system/hash", optional: true}
              ; Version to tag (for create). Default: current head.
  }
}
```

Tags are stored at:

```
system/revision/{H}/tags/{tag_name}  →  version hash
```

**Create:**

```
handle_tag_create(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  name = params.data.name
  version = params.data.version or tree.get("system/revision/" + prefix_hash + "/head")

  if version is null:
    return error(400, "no_version", "No version to tag")

  tag_path = "system/revision/" + prefix_hash + "/tags/" + name

  ; Tags are immutable — cannot overwrite
  if tree.get(tag_path) is not null:
    return error(409, "tag_exists", "Tag '" + name + "' already exists")

  tree.put(tag_path, version)
  return {status: "created", tag: name, version: version}
```

**List:**

```
handle_tag_list(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  tags = tree.list("system/revision/" + prefix_hash + "/tags/")
  return {tags: tags}
```

**Delete:**

```
handle_tag_delete(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  name = params.data.name

  if tree.get("system/revision/" + prefix_hash + "/tags/" + name) is null:
    return error(404, "tag_not_found")

  tree.put("system/revision/" + prefix_hash + "/tags/" + name, null)
  return {status: "deleted", tag: name}
```

#### 4.4.14 diff

Compare two versions' trie roots. Returns a tree diff showing what changed between two points in the version DAG.

```
EXECUTE system/revision  operation: "diff"
  params: {
    type: "system/revision/diff-params"
    data: {
      prefix: "project/"
      base:   <hash>
      target: <hash>
    }
  }
```

```
system/revision/diff-params := {
  fields: {
    prefix: {type_ref: "system/tree/path"}
    base:   {type_ref: "system/hash"}
    target: {type_ref: "system/hash"}
  }
}
```

**Algorithm:**

```
handle_diff(ctx, params):
  base_version = content_store.get(params.data.base)
  target_version = content_store.get(params.data.target)

  if base_version is null or target_version is null:
    return error(404, "version_not_found")

  base_root = content_store.get(base_version.data.root)
  target_root = content_store.get(target_version.data.root)

  return compute_trie_diff(base_root, target_root)    ; Returns system/tree/diff
```

Returns `system/tree/diff` — the same diff type used by the tree extension. The revision handler delegates to the tree's trie diff computation. This is a convenience operation: callers could retrieve both versions' trie roots and call tree diff directly, but the version-level operation provides discoverability.

#### 4.4.15 cherry-pick

Apply a specific version's changes to the current tree state. Computes what the version changed relative to its parent, then applies those changes as a three-way merge against the current state.

```
EXECUTE system/revision  operation: "cherry-pick"
  params: {
    type: "system/revision/cherry-pick-params"
    data: {
      prefix:  "project/"
      version: <hash of version to cherry-pick>
    }
  }
```

```
system/revision/cherry-pick-params := {
  fields: {
    prefix:  {type_ref: "system/tree/path"}
    version: {type_ref: "system/hash"}
              ; Version whose changes to apply
    parent:  {type_ref: "system/hash", optional: true}
              ; Parent version hash to use as the merge ancestor.
              ; MUST be one of version.data.parents.
              ; Default: version.data.parents[0] (first in sorted order).
              ; Required when cherry-picking a merge version (2+ parents).
  }
}
```

**Algorithm:**

Cherry-pick reuses the path-by-path merge logic from §4.4.4 with different trie root assignments:

| Merge role | Cherry-pick assignment |
|------------|----------------------|
| ancestor | Cherry-picked version's parent trie root |
| local | Current trie root (what we have now) |
| remote | Cherry-picked version's trie root (what to apply) |

This three-way merge applies "what the version changed relative to its parent" on top of the current state. Paths the version didn't touch are unaffected. Paths the version changed that haven't diverged locally are cleanly applied. Paths that conflict go through the merge strategy framework (§5).

```
handle_cherry_pick(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  target = content_store.get(params.data.version)

  ; Validate
  if target is null: return error(404, "version_not_found")
  if len(target.data.parents) == 0:
    return error(400, "no_parent", "Cannot cherry-pick an initial version")

  if params.data.parent is not null:
    if params.data.parent not in target.data.parents:
      return error(400, "invalid_parent", "Specified parent is not in version's parent list")
    parent_hash = params.data.parent
  elif len(target.data.parents) > 1:
    return error(400, "ambiguous_parent",
      "Merge version has multiple parents — specify which parent to diff against")
  else:
    parent_hash = target.data.parents[0]

  parent = content_store.get(parent_hash)
  if parent is null: return error(404, "version_not_found", "Parent version not available locally")

  local_head = tree.get("system/revision/" + prefix_hash + "/head")
  if local_head is null: return error(400, "no_head", "No versions exist for this prefix")
  local_version = content_store.get(local_head)

  ; Three-way merge: parent is ancestor, current is local, cherry-picked is remote
  ancestor_root = content_store.get(parent.data.root)
  local_root = content_store.get(local_version.data.root)
  remote_root = content_store.get(target.data.root)

  ; Execute the path-by-path merge algorithm (same logic as §4.4.4 merge)
  (merged_bindings, deletions, conflicts) =
    merge_tries(ancestor_root, local_root, remote_root,
                prefix, local_head, params.data.version)

  ; Build trie from computed merged_bindings
  trie_root_hash = build_trie(sorted(merged_bindings.items()))

  ; Create cherry-pick version entity. Parent is current head — NOT the cherry-picked
  ; version. Cherry-pick is a new commit on the current branch that carries the
  ; same changes as the source.
  version = {
    type: "system/revision/entry"
    data: {
      root:    trie_root_hash,
      parents: sorted([local_head])
    }
  }
  version_hash = content_store.put(version)

  ; One act, one version (§4.4.4): conditional binds, head last.
  if transcribe(prefix, local_head, version_hash, merged_bindings, deletions) == STALE:
    return {status: "stale_local_head_retry", source: params.data.version}

  return {
    status: "cherry_picked" if len(conflicts) == 0 else "cherry_picked_with_conflicts",
    version: version_hash, source: params.data.version, conflicts: conflicts
  }
```

**Partial application.** As for merge (§4.4.4): one act, one version, completed or rolled back from its record. A stale head answers `200` with `status: "stale_local_head_retry"` and no `version`.

**Merge versions.** When cherry-picking a merge version (2+ parents), the caller MUST specify which parent to use as the ancestor via the `parent` parameter. Unlike Git's `-m 1` default, the entity system does not assign semantic ordering to hash-sorted parents. Requiring explicit selection avoids silent semantic confusion.

#### 4.4.16 revert

Undo a specific version's changes. Computes the inverse of what the version changed relative to its parent, then applies that inverse as a three-way merge against the current state.

```
EXECUTE system/revision  operation: "revert"
  params: {
    type: "system/revision/revert-params"
    data: {
      prefix:  "project/"
      version: <hash of version to revert>
    }
  }
```

```
system/revision/revert-params := {
  fields: {
    prefix:  {type_ref: "system/tree/path"}
    version: {type_ref: "system/hash"}
              ; Version whose changes to undo
    parent:  {type_ref: "system/hash", optional: true}
              ; Parent version hash to use as the merge ancestor.
              ; MUST be one of version.data.parents.
              ; Default: version.data.parents[0] (first in sorted order).
              ; Required when reverting a merge version (2+ parents).
  }
}
```

**Algorithm:**

Revert is the inverse of cherry-pick. The trie root role assignments are swapped:

| Merge role | Revert assignment |
|------------|-------------------|
| ancestor | Version's trie root (what we're undoing) |
| local | Current trie root (what we have now) |
| remote | Version's parent trie root (what it was before) |

This three-way merge "un-applies" the version's changes. Paths the version changed that haven't diverged locally are cleanly reverted. Paths that have been further modified since the version conflict go through the merge strategy framework.

```
handle_revert(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  target = content_store.get(params.data.version)

  ; Validate
  if target is null: return error(404, "version_not_found")
  if len(target.data.parents) == 0:
    return error(400, "no_parent", "Cannot revert an initial version")

  if params.data.parent is not null:
    if params.data.parent not in target.data.parents:
      return error(400, "invalid_parent", "Specified parent is not in version's parent list")
    parent_hash = params.data.parent
  elif len(target.data.parents) > 1:
    return error(400, "ambiguous_parent",
      "Merge version has multiple parents — specify which parent to diff against")
  else:
    parent_hash = target.data.parents[0]

  parent = content_store.get(parent_hash)
  if parent is null: return error(404, "version_not_found", "Parent version not available locally")

  local_head = tree.get("system/revision/" + prefix_hash + "/head")
  if local_head is null: return error(400, "no_head")
  local_version = content_store.get(local_head)

  ; Inverse three-way merge: version is ancestor, current is local, parent is remote
  ancestor_root = content_store.get(target.data.root)
  local_root = content_store.get(local_version.data.root)
  remote_root = content_store.get(parent.data.root)

  ; Execute the path-by-path merge algorithm (same logic as §4.4.4 merge)
  (merged_bindings, deletions, conflicts) =
    merge_tries(ancestor_root, local_root, remote_root,
                prefix, local_head, params.data.version)

  ; Build trie from computed merged_bindings
  trie_root_hash = build_trie(sorted(merged_bindings.items()))

  ; Create revert version entity. Parent is current head, not the reverted version.
  version = {
    type: "system/revision/entry"
    data: {
      root:    trie_root_hash,
      parents: sorted([local_head])
    }
  }
  version_hash = content_store.put(version)

  ; One act, one version (§4.4.4): conditional binds, head last.
  if transcribe(prefix, local_head, version_hash, merged_bindings, deletions) == STALE:
    return {status: "stale_local_head_retry", reverted: params.data.version}

  return {
    status: "reverted" if len(conflicts) == 0 else "reverted_with_conflicts",
    version: version_hash, reverted: params.data.version, conflicts: conflicts
  }
```

**Partial application.** As for merge (§4.4.4): one act, one version, completed or rolled back from its record. A stale head answers `200` with `status: "stale_local_head_retry"` and no `version`.

**Merge versions.** When reverting a merge version (2+ parents), the caller MUST specify which parent to use as the ancestor via the `parent` parameter. Unlike Git's default of reversing against the first parent, the entity system does not assign semantic ordering to hash-sorted parents. Requiring explicit selection avoids silent semantic confusion. This mirrors the cherry-pick requirement (§4.4.15).

**Revert vs rollback.** Revert (revision extension) undoes a version's changes across all paths it touched, creating a new version in the DAG. Rollback (history extension) restores a single path to a previous state. Revert is version-level undo; rollback is path-level undo.

#### 4.4.17 config

Validate and write prefix configuration with tracking-config coordination.

```
EXECUTE system/revision  operation: "config"
  params: {
    type: "system/revision/config-params"
    data: {
      name:           "my-project"
      action:         "set"
      config: {
        type: "system/revision/config"
        data: {
          prefix:       "project/"
          auto_version: true
          merge_order:  "deterministic"
        }
      }
    }
  }
```

An application prefix such as `project/` encompasses none of §6.1's required subtrees, so it needs no exclude. Deleting the same config names its prefix:

```
EXECUTE system/revision  operation: "config"
  params: {type: "system/revision/config-params",
           data: {name: "my-project", action: "delete", prefix: "project/"}}
```

**Input/output types:**

```
system/revision/config-params := {
  fields: {
    name:           {type_ref: "primitive/string"}
                     ; A label for this config. It addresses nothing; the address is the prefix.
    prefix:         {type_ref: "system/tree/path", optional: true}
                     ; The prefix whose config this addresses, resolved to absolute
                     ; per the Prefix convention. Required when action is "delete".
                     ; On "set", optional; if present it MUST resolve to the same
                     ; absolute path as config.data.prefix.
    action:         {type_ref: "primitive/string"}
                     ; "set" | "delete"
    config:         {type_ref: "system/revision/config", optional: true}
                     ; Required when action is "set". Omit for "delete".
    expected_hash:  {type_ref: "system/hash", optional: true}
                     ; CAS guard on the existing config binding.
  }
}

system/revision/config-result := {
  fields: {
    config_path:              {type_ref: "system/tree/path"}
    config_hash:              {type_ref: "system/hash", optional: true}
    previous_hash:            {type_ref: "system/hash", optional: true}
    tracking_config_path:     {type_ref: "system/tree/path", optional: true}
    tracking_config_action:   {type_ref: "primitive/string", optional: true}
                               ; "created" | "updated" | "deleted" | null
  }
}
```

**Validation rules (set action):**

| ID | Rule | Error code | Status |
|----|------|------------|--------|
| V1 | `prefix` is a valid path ending in `/`; it is resolved to absolute before hashing | `config/invalid-prefix` | 400 |
| V2 | Auto-version excludes include all §6.1 required patterns | `config/missing-required-exclude` | 400 |
| V3 | Auto-version excludes include `system/tree/root/*` when prefix encompasses it | `config/missing-trie-root-exclude` | 400 |
| V4 | `merge_order` is `"deterministic"` or `"caller-perspective"` | `config/invalid-merge-order` | 400 |
| V5 | *Retired in 3.19*: `oscillation_depth` is removed. A config carrying it is not refused, and the member is not read | — | — |
| V6 | Every `exclude` / `exclude_types` pattern is one of §2.4's four forms — at most one `*`, positioned as the whole pattern, the final character after `/`, or the first character | `config/invalid-exclude-pattern` | 400 |
| V7 | `prefix`, if present, resolves to the same absolute path as `config.data.prefix` | `config/invalid-prefix` | 400 |
| CAS | `expected_hash` matches current binding | `config/concurrent-modification` | 409 |

**Validation rules (delete action):**

| ID | Rule | Error code | Status |
|----|------|------------|--------|
| D1 | `prefix` is present and is a valid path | `config/invalid-prefix` | 400 |
| D2 | a config exists at `system/revision/{prefix_hash(prefix)}/config` | `config/not-found` | 404 |
| CAS | `expected_hash` matches current binding | `config/concurrent-modification` | 409 |

**Tracking-config coordination (set action):**

When enabling auto-version (`auto_version: true` and not previously enabled):
1. Write tracking-config FIRST — `ctx.entity_tree.put("system/tree/tracking-config/" + normalize_prefix_key(prefix), tracking_entity)`, where `normalize_prefix_key` is `EXTENSION-TREE` §3.4.1's canonical form.
2. Write revision config — `ctx.entity_tree.put("system/revision/" + prefix_hash + "/config", config)`.

When disabling auto-version (`auto_version` false/absent and previously enabled):
1. Write revision config FIRST (disables auto-version).
2. Delete tracking-config.

Write ordering minimizes the inconsistent window: enable tracking FIRST so reads during the window find a populated tracked root; disable revision config FIRST so auto-version stops reading before tracking is removed.

**Delete action:** deletes the config at `system/revision/{H}/config`, where `{H}` is `prefix_hash` of the request's `prefix` after resolution to absolute. If auto-version was enabled, cleans up the tracking-config.

**Nested cascade handling:** the operation issues up to three tree.put calls. Status 200 and 207 from sub-writes are treated as success (the binding landed). Status 4xx/5xx returns 500 with `config/tracking-config-write-failed` or `config/config-write-failed`.

#### 4.4.18 merge-config

Canonical write path for the merge-config namespace (`system/revision/config/merge/{path,type}/*`). Validates and writes per-path or per-type merge-config entries, enforcing the §2.3 strategy-rejection contract at config-write time.

```
EXECUTE system/revision  operation: "merge-config"
  params: {
    type: "system/revision/merge-config-params"
    data: {
      scope:          "path"                          ; "path" | "type"
      name:           "drafts/*"                      ; pattern (scope=path) or type name (scope=type)
      action:         "set"                           ; "set" | "delete"
      config: {                                       ; required when action=set
        type: "system/revision/merge-config"
        data: {
          pattern:               "drafts/*"
          strategy:              "three-way"
          deletion_resolution:   "preserve-on-conflict"   ; optional
        }
      }
      expected_hash:  <hash>                          ; optional CAS guard
    }
  }
```

```
system/revision/merge-config-params := {
  fields: {
    scope:          {type_ref: "primitive/string"}     ; "path" | "type"
    name:           {type_ref: "primitive/string"}     ; pattern or type name
    action:         {type_ref: "primitive/string"}     ; "set" | "delete"
    config:         {type_ref: "system/revision/merge-config", optional: true}
    expected_hash:  {type_ref: "system/hash", optional: true}
  }
}

system/revision/merge-config-result := {
  fields: {
    path:    {type_ref: "system/tree/path"}            ; binding path that was written or deleted
    hash:    {type_ref: "system/hash", optional: true} ; new entity hash (action=set); absent on delete
    status:  {type_ref: "primitive/string"}            ; "set" | "deleted" | "no_change"
  }
}
```

**Algorithm:**

```
handle_merge_config(ctx, params):
  ; Validate scope
  if params.data.scope not in ("path", "type"):
    return error(400, "invalid_scope")

  ; Compute the canonical write path for this (scope, name).
  ; Merge configs are GLOBAL (not prefix-scoped) per §3.1.1 + §5.1 —
  ; their `pattern` field matches trie-relative paths under any prefix,
  ; so the storage path itself is unscoped.
  if params.data.scope == "path":
    write_path = "system/revision/config/merge/path/" + params.data.name
  else:
    write_path = "system/revision/config/merge/type/" + params.data.name

  ; CAS guard
  if params.data.expected_hash is not null:
    current = tree.get(write_path)
    if hash(current) != params.data.expected_hash:
      return error(409, "stale_expected_hash")

  if params.data.action == "delete":
    tree.put(write_path, null)
    return {path: write_path, status: "deleted"}

  if params.data.action != "set":
    return error(400, "invalid_action")

  ; Validate the config entity
  config = params.data.config
  if config is null:
    return error(400, "missing_config")
  if config.data.deletion_resolution in ("lww", "keep-both"):
    ; §2.3 strategy-rejection contract — these are explicitly invalid for deletion_resolution
    return error(400, "invalid_strategy",
                 reason = "deletion_resolution " + config.data.deletion_resolution
                          + " is not a valid value (see §2.3); use one of "
                          + "preserve-on-conflict | deletion-wins | three-way-fallthrough "
                          + "| deterministic | <handler-path>")
  ; §2.3 sentinel shape [MUST, v3.11] — `handler` is a sentinel, not a path.
  ; A config naming the sentinel without a non-empty companion `handler`
  ; field can never dispatch (§5.2 branches on strategy == "handler" and
  ; passes `handler` as the path), so config-write is the ONLY place the
  ; defect can surface. Refuse it here.
  if config.data.strategy == "handler"
     and (config.data.handler is absent or config.data.handler == ""):
    return error(400, "invalid_strategy",
                 reason = "strategy \"handler\" is a sentinel; the handler path "
                          + "belongs in the companion `handler` field (see §2.3)")

  ; V7 [MUST, v3.12] — `pattern` is one of §2.4's four forms.
  ; Same grammar, same reason, and the same write-time enforcement as
  ; §4.4.17 V6: `pattern` selects the merge strategy, the strategy decides
  ; the merged bytes, and the merged bytes are the version `root`. A pattern
  ; the peer cannot evaluate under the four rules MUST NOT reach the tree —
  ; read-time defensive handling can only collapse it silently.
  if params.data.scope == "path"
     and config.data.pattern is not one of §2.4's four forms:
    return error(400, "config/invalid-merge-pattern",
                 reason = "merge-config `pattern` carries at most one `*`, "
                          + "positioned as the whole pattern, the final character "
                          + "after `/`, or the first character (see §2.4)")

  ; Other field-shape validation per §2.3.

  ; Idempotent: re-writing the same content_hash is a no-op
  config_hash = content_store.put(config)
  current_hash = hash(tree.get(write_path))
  if config_hash == current_hash:
    return {path: write_path, hash: config_hash, status: "no_change"}

  tree.put(write_path, config_hash)
  return {path: write_path, hash: config_hash, status: "set"}
```

**Why a dedicated op (v3.3, D1).** This op exists for a different reason than §4.4.17 `config`. §4.4.17 was driven by real *coordination* need — multi-entity coordinated writes (revision-config + `system/tree/tracking-config/{prefix}` in ordered phases per the auto-version-enable/disable path), V1–V5 validation interacting with §6.1 reentrancy rules, cascade-halt handling. Merge-config has none of those (single-entity write, no tracking-config sibling, no auto-version cascade interaction — merge-config is a passive configuration read by the merge algorithm at merge time). The original v2.6 design correctly didn't create an op for merge-config: there was no coordination need, and validation could happen at resolve time (the lazy / read-defensive pattern). v3.1 / Amendment 4 then added the **write-time strategy-rejection contract** to §2.3 (`lww` and `keep-both` MUST be rejected at config-write time with `400 invalid_strategy`); that contract retroactively *requires* a handler op as the enforcement site, because raw `tree:put` cannot reject at write time — only a handler op can. Amendment 4 focused on the strategy semantics, not on the enforcement mechanism; the contract landed without the op that makes it enforceable. v3.3 closes that gap.

Prior to v3.3 the spec mandated the strategy-rejection outcome but did not pin the mechanism. Implementations diverged: Rust authored a dedicated `merge-config` op; Go and Python wired a read-time defensive `ValidateDeletionResolution()` (collapsing invalid persisted values silently at resolve time rather than rejecting at write time). The §2.3 contract is only enforceable at write time if there IS a canonical write path; otherwise an operator capability granting `system/tree:put` on the merge-config namespace bypasses the rejection check. Anchoring the namespace as handler-owned (§2.3 "Handler-owned namespace" paragraph) + providing this op as the canonical write path gives all three impls the same enforcement site. See `GUIDE-CAPABILITIES.md` §8.1 ("Broad `tree:put` on a system handler namespace") for the operator-cap deployment posture.

**Conformance vectors (cross-impl):**

- `merge_config_set_rejects_deletion_resolution_lww` — action=set, config.deletion_resolution="lww" → `400 invalid_strategy`; no binding lands.
- `merge_config_set_rejects_deletion_resolution_keep_both` — same shape; `400 invalid_strategy`.
- `merge_config_set_accepts_valid_deletion_resolution` — all four valid strategies (`preserve-on-conflict`, `deletion-wins`, `three-way-fallthrough`, `deterministic`) bind successfully.
- `merge_config_set_idempotent` — re-issuing identical config returns `no_change`; no new content-store entry.
- `merge_config_cas_guard` — stale `expected_hash` → `409 stale_expected_hash`; no binding written.
- `merge_config_delete` — action=delete unbinds the path; returns `status: "deleted"`.
- `merge_config_rejects_handler_sentinel_without_path` **[v3.11]** — action=set, `strategy: "handler"` with the companion `handler` field absent or empty → `400 invalid_strategy`; no binding lands. **Control (required):** the same config *with* a non-empty `handler` path is accepted, in both `scope=path` and `scope=type`. A rejection row without its acceptance control passes trivially against a peer that rejects everything (`GUIDE-CONFORMANCE` §2.4a).

> **Why config-write is the only site for the sentinel's shape rule `[v3.11]`.** A sentinel with no companion
> path has no merge-time failure mode distinguishable from an ordinary miss: §5.1 branches on
> `strategy == "handler"` and hands `handler` to the dispatcher, so an empty path falls through to a conflict
> entity — which is also what a handler that legitimately declines produces. The operator would receive a
> conflict and no diagnosis. This is the same structure as §2.3's `lww` / `keep-both` contract, and the
> sentinel is the row that was missing from it.

**Merge-matcher vectors (REQUIRED, `[v3.12]`) — this surface is merge-outcome-determining, so it is not
validated by prose.**

| Vector | Setup | Assert |
|---|---|---|
| `MERGE-PATTERN-REJECT-1` | `scope=path`, `pattern: "**"` (and `"a/**/b"`, `"a*b"`, `"*a*"`) | each `400 config/invalid-merge-pattern`; **no binding lands.** **Control (required):** `pattern: "docs/*"` is accepted |
| `MERGE-PATTERN-SUFFIX-1` | `pattern: "*.lock"` → `source-wins`; conflict at `deep/nested/a.lock` | resolved by `source-wins` — form 3 is a whole-subject byte suffix and reaches any depth. This is §5.1's own worked example and it is **unexpressible** under §5.4 |
| `MERGE-PATTERN-SUBTREE-1` | `pattern: "docs/*"` → `target-wins`; conflicts at `docs/deep/nested/x` and `docsy/x` | first resolved, second **not matched** — form 2 crosses `/` at depth, and the retained `/` blocks the sibling-prefix false positive |
| `MERGE-SPEC-ORDER-1` | `pattern: "docs/*"` → `target-wins` **and** `pattern: "*.lock"` → `source-wins`; conflict at `docs/a.lock` | `target-wins` — rank 2 (anchored subtree) outranks rank 1 (floating suffix). **The row that fails on a first-match-wins implementation** |
| `MERGE-SPEC-ORDER-2` | `pattern: "*"` → `source-wins` **and** `pattern: "a"` → `target-wins`; conflict at `a` | `target-wins` — exact (rank 3) outranks match-all (rank 0) regardless of enumeration order. **The pattern strings are deliberately one character each:** any scorer that ranks by total pattern length rather than by form ties here, and a tie is resolved by store enumeration order |
| `MERGE-SPEC-TIE-1` | two configs, **same** `pattern: "docs/*"`, different `{name}` (`z-cfg` → `source-wins`, `a-cfg` → `target-wins`), written in both orders | `target-wins` **both times** — lexicographic `{name}` breaks the tie, so the result does not depend on `list_entities` order. **The row that catches a peer that kept rank-only comparison** |

**`MERGE-SPEC-ORDER-1` and `MERGE-SPEC-TIE-1` are the load-bearing pair.** Every implementation surveyed
resolves the first matching config it enumerates; both rows pass trivially under a single-config setup and
fail the moment two configs match, which is the configuration an operator reaches as soon as they have both
a location rule and a file-kind rule.

#### 4.4.19 fetch-diff

Incremental content transport: bundle the **content closure** of what changed between a caller-supplied base version and the handler peer's **current head**, in one round trip. **It is not a follow (§6.3): it moves no version, and applying its envelope with `tree:merge` adds and replaces bindings but removes none.** A caller that must see deletions reads the remote's version itself (§6.3) or uses `EXTENSION-SUBSCRIPTION` §2.2's mirror recipe, which carries a removal.

`fetch-diff` is the content-returning sibling of `diff` (§4.4.14): where `diff` returns `system/tree/diff` *metadata* between two explicit versions, `fetch-diff` returns the `system/envelope` *closure* between the caller's base and the handler's current head. The target is **implicit** (the handler peer's current head) — this is what keeps the operation chain-expressible: a standing continuation chain threads a single dynamic field (`base`, from the subscription notification's `previous_hash`) into otherwise-static params. (A two-explicit-version shape would require multi-field injection that the continuation `transform_ops` vocab cannot assemble today.)

```
EXECUTE system/revision  operation: "fetch-diff"
  params: {
    type: "system/revision/fetch-diff-params"
    data: {
      prefix: "project/"
      base:   <version hash the caller already has; zero hash for full closure>
    }
  }
```

```
system/revision/fetch-diff-params := {
  fields: {
    prefix: {type_ref: "system/tree/path"}
    base:   {type_ref: "system/hash"}
             ; Version hash the caller already has. The diff is computed
             ; from this version's trie root to the handler peer's current
             ; head trie root. Zero hash = diff against the empty trie
             ; (full closure — first-time / bootstrap follower).
             ; `target` is NOT a parameter: it is always the handler peer's
             ; current head, which keeps the op single-dynamic-field for
             ; chain expressibility.
  }
}
```

**Algorithm:**

```
handle_fetch_diff(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)

  ; target = current head (implicit)
  head_hash = tree.get("system/revision/" + prefix_hash + "/head")
  if head_hash is null:
    return error(404, "no_local_state", "No version history at prefix")
  target_version = content_store.get(head_hash)
  target_root    = content_store.get(target_version.data.root)

  ; base — caller-supplied version (or zero for full closure)
  if params.data.base == ZERO_HASH:
    base_root = EMPTY_TRIE_ROOT          ; diff-against-empty → full closure
  else:
    base_version = content_store.get(params.data.base)
    if base_version is null:
      return error(404, "base_not_found", "Base version not in content store")
    if not is_version_entry(base_version):
      return error(400, "base_not_a_version", "Base hash does not resolve to a version entry")
    base_root = content_store.get(base_version.data.root)

  ; Diff + bundle the changed closure. compute_trie_diff and the closure-bundle
  ; primitives live in the tree extension (§4.3, §6); the revision handler calls
  ; them downward (revision → tree). No tree-layer op reaches into revision.
  diff = compute_trie_diff(base_root, target_root)        ; tree §4.3
  return build_diff_envelope(target_root, diff)           ; tree §6 closure-bundle:
                                                          ;   root = snapshot(target_root)
                                                          ;   included = added/changed leaves
                                                          ;     + trie nodes from each change to root
```

**Returns:** `system/envelope` — root is a `system/tree/snapshot` of the current-head trie root; `included` carries the added/changed data entities and the trie nodes along the paths from each change to the root. The follower applies it with `tree:merge` (`source_envelope`). Wire-format-identical to a filtered `tree:extract` envelope; only the producer differs.

**Layering.** `fetch-diff` is a revision operation because its inputs are *versions* (revision-layer objects): the caller supplies a version hash, the handler reads its own version head, and dereferencing version → trie root is the revision extension's own knowledge. The diff and closure-bundle computation are tree-layer primitives (`compute_trie_diff` §4.3; the reachable-hash / trie-entity collectors §6) that the revision handler invokes downward. This is the correct dependency direction (revision → tree). The earlier `tree:extract.since` design placed this in the tree layer and was withdrawn (see EXTENSION-TREE.md v3.15 and `proposals/PROPOSAL-TREE-EXTRACT-SINCE.md` Amendment 1) precisely because it forced a tree op to dereference revision version entries.

**Cross-peer dispatch semantics.** `revision:fetch-diff` is **unambiguously executor-local**: under any dispatch shape (in-process L0, local dispatch, or cross-peer wire dispatch), the implicit `target` is the executor peer's current head and the base lookup occurs in the executor peer's content store. This contract is single-valued, so cross-peer invocation is well-defined. Two canonical call patterns:

1. **Local content mirror (push-shaped).** Runs on the mirroring peer; cross-peer subscribes to leader's head, then cross-peer dispatches `revision:fetch-diff` to the leader, then local `tree:merge`. Recipe: `subscribe head@leader → revision:fetch-diff@leader(prefix, base=$notification.previous_hash) → tree:merge@follower`.

2. **Cross-peer pull reconcile.** Caller (A) directly asks the remote executor (B) for B's diff: `peer_at(B).revision_fetch_diff(prefix, base=A.last_seen_head_for(B))`. A then applies the returned envelope locally.

Implementations **MUST NOT** reject cross-peer dispatch of `fetch-diff` (no `400 invalid_dispatch` or analog). Only the error codes in the table below apply. The target-implicit shape is what makes this well-defined: under every dispatch shape the executor's own head and content store are the single-valued referents, so there is no ambiguous-local reading for an implementation to refuse. A hypothetical op that *did* read local state ambiguously under cross-peer dispatch would warrant such a refusal — `fetch-diff` is not one.

Capability requirement under cross-peer dispatch: as with all read ops, caller MUST hold `revision:fetch-diff` (or sufficient revision-read) on the executor's prefix (the `capability_denied/403` row below applies identically under local and cross-peer dispatch). Capability is not affected by call pattern.

**Apply step is content-only.** `fetch-diff` + `tree:merge` mirrors *content* into the follower's namespace (`/{follower}/{prefix}/...`). It does **not** advance the follower's local version DAG. A follower that also wants its DAG to converge calls `revision:merge` (or uses the `RevisionConverge` composition) — a deliberately separate concern.

**Classification:** convenience (composes from a head read + version-entry deref + tree's `compute_trie_diff` + closure bundle). Implementations SHOULD support it; cross-peer revision-follow at scale depends on it (the alternative, full `tree:extract` per commit, is O(workspace) bandwidth).

**Errors:**

| Error Code | Status | Condition |
|-----------|--------|-----------|
| `invalid_params` | 400 | Malformed params (missing `prefix`, etc.) |
| `capability_denied` | 403 | Caller lacks revision-read on the prefix |
| `no_local_state` | 404 | No version head at the prefix |
| `base_not_found` | 404 | `base` (non-zero) not in the handler's content store; caller may retry with a different base or zero |
| `base_not_a_version` | 400 | `base` resolves to a non-version entity |

**Chain-dispatch observability.** When `revision:fetch-diff` is dispatched as a chain step and returns a non-2xx response, the continuation engine binds a chain-error marker per EXTENSION-CONTINUATION.md §3.10.1 with `{reason}` = the `code` value from the errors table above **verbatim** (one of `no_local_state`, `base_not_found`, `base_not_a_version`, `capability_denied`, `invalid_params`). `chain_trace` consumers find the marker at the canonical path `system/runtime/chain-errors/lost/{chain_id}/{step_index}/{code}/{marker_hash}`.

Note that `fetch-diff` produces no executor-side state binding — the diff lands on the *follower* side after the subsequent `tree:merge` chain step applies the returned envelope. The §9 #8 completion contract (per `GUIDE-INSPECTABILITY.md` v1.1 §9 #8) for `fetch-diff`-rooted chains uses the follower-side mirror as the SUCCESS sentinel:

- **SUCCESS** = follower-side tree mutation under `/{follower}/{prefix}/...` after the subsequent `tree:merge` chain step lands.
- **FAILURE** = chain-error marker bound at the canonical path above.
- **ANOMALY** = `fetch-diff` EXECUTE dispatched (visible on dispatch tap) but neither follower-side tree state advanced (no new entities under prefix) nor a chain-error marker bound under the chain's `(chain_id, step_index)`.

Rationale: F-CIMP-7 (Cohort B) was a Python `base_not_a_version` rejection that went undiagnosed because the marker was not at a predictable path for `chain_trace` to find. Silent failure looked identical to "the chain never ran." This paragraph closes that gap by pinning the `code → {reason}` propagation rule and naming the follower-side mirror as the structural SUCCESS sentinel for revision-rooted chains.

**Clarification (v1.2.1, per Core Rust §9 item 2 + synthesis §4.3):** `fetch-diff` itself does NOT emit explicit success-sentinel entities. The SUCCESS condition described above (follower-side tree mutation under `/{follower}/{prefix}/...` after the subsequent `tree:merge` chain step lands) is observable *evidence* that the chain succeeded, captured by inspect tooling walking the follower's tree after the chain completes — it is NOT something `fetch-diff` produces. The handler's contract is: return non-2xx with chain-error marker propagation per the table above on failure; return 2xx with the envelope on success. The SUCCESS sentinel is observed downstream (after `tree:merge` lands), not emitted by `fetch-diff`.

### 4.5 Result Types

```
system/revision/commit-result := {
  fields: {
    version:  {type_ref: "system/hash"}          ; Content hash of the created version entity
    root:     {type_ref: "system/hash"}           ; Content hash of the trie root node
  }
}

system/revision/log-result := {
  fields: {
    prefix:    {type_ref: "system/tree/path"}
    versions:  {array_of: {type_ref: "system/hash"}}
                ; Version content hashes in reverse chronological order (newest first).
                ; Implementations SHOULD include the corresponding version entities
                ; in the result envelope's included map (system/envelope, not outer protocol envelope).
    has_more:  {type_ref: "primitive/bool"}
                ; Whether more versions exist beyond the returned set
  }
}

system/revision/merge-result := {
  fields: {
    status:    {type_ref: "primitive/string"}
                ; "already_in_sync", "fast_forward", "already_ahead",
                ; "merged", "merged_with_conflicts", "would_merge", "would_conflict",
                ; "converged_identical", "stale_local_head_retry",
                ; "remote_empty"  (v3.13 — pull only; the remote has no versions
                ;                  at the requested prefix. `version` absent.)
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the merge version (absent for already_in_sync,
                ; already_ahead and stale_local_head_retry). On converged_identical,
                ; the head after: X (§4.4.4, Two heads with one root)
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; Trie-relative paths with unresolved conflicts
    merged_count:  {type_ref: "primitive/uint", optional: true}
                    ; Number of merged bindings (present for preview)
    deleted_count: {type_ref: "primitive/uint", optional: true}
                    ; Number of deleted bindings (present for preview)
    cascade_warnings: {array_of: {type_ref: "system/revision/cascade-warning"}, optional: true}
                    ; Bindings whose tree.put returned 207 (cascade halted).
                    ; Absent or empty when all cascades completed normally.
  }
}

system/revision/cascade-warning := {
  fields: {
    path:               {type_ref: "system/tree/path"}
                          ; Trie-relative path within the prefix where the cascade halted
    consumer_halted:    {type_ref: "primitive/string"}    ; e.g., "revision/auto-version"
    error_code:         {type_ref: "primitive/string"}    ; from system/protocol/error
  }
}

system/revision/resolve-result := {
  fields: {
    path:               {type_ref: "system/tree/path"}
                          ; Trie-relative path within the prefix that was resolved
    resolved:           {type_ref: "system/hash", optional: true}
                          ; Content hash of the resolved entity.
                          ; Null when resolved by deletion (input was null).
    remaining_conflicts: {type_ref: "primitive/uint"}
                          ; Number of unresolved conflicts remaining for this prefix
                          ; after this resolution. Zero = all conflicts resolved.
  }
}

system/revision/fetch-result := {
  fields: {
    head:      {type_ref: "system/hash", optional: true}
                ; Remote's current HEAD version hash. Absent if no versions.
    versions:  {array_of: {type_ref: "system/hash"}, optional: true}
                ; Version entry hashes in DAG order.
                ; Corresponding entities in the result envelope's included map (system/envelope).
    has_more:  {type_ref: "primitive/bool", optional: true}
                ; Whether more versions exist beyond the depth limit
  }
}

system/revision/fetch-entities-result := {
  fields: {
    found:   {array_of: {type_ref: "system/hash"}}
              ; Entity hashes that were successfully retrieved.
              ; Corresponding entities in the result envelope's included map (system/envelope).
    missing: {array_of: {type_ref: "system/hash"}, optional: true}
              ; Entity hashes not found in content store (GC'd or invalid)
  }
}

system/revision/push-params := {
  fields: {
    remote:         {type_ref: "primitive/string"}
                     ; Remote peer URI
    prefix:         {type_ref: "system/tree/path"}
                     ; Local prefix — identifies the local revision config
                     ; and metadata subtree
    remote_prefix:  {type_ref: "system/tree/path", optional: true}
                     ; Remote peer's prefix for the same content.
                     ; Default: `prefix` as the caller gave it, resolved
                     ; at the remote (§4.4.6, *The remote's prefix*).
    versions: {array_of: {type_ref: "system/hash"}, optional: true}
               ; Version entry hashes to push. Default: HEAD.
               ; Envelope includes version entries + trie nodes + data entities.
  }
}

system/revision/push-result := {
  fields: {
    status:   {type_ref: "primitive/string"}
               ; "up_to_date", "pushed", "behind", "diverged", "nothing_to_push"
    versions: {type_ref: "primitive/uint", optional: true}
               ; Number of versions pushed
    message:  {type_ref: "primitive/string", optional: true}
               ; Explanation (for behind/diverged)
  }
}

system/revision/ancestor-result := {
  fields: {
    ancestor: {type_ref: "system/hash", optional: true}
               ; Common ancestor version hash. Absent if no common ancestor.
  }
}

system/revision/branch-result := {
  fields: {
    status:   {type_ref: "primitive/string", optional: true}
               ; "created", "deleted" (for create/delete actions)
    branch:   {type_ref: "primitive/string", optional: true}
               ; Branch name
    version:  {type_ref: "system/hash", optional: true}
               ; Branch head version (for create)
    branches: {map_of: {type_ref: "system/hash"}, optional: true}
               ; Branch name → version hash (for list action)
    active:   {type_ref: "primitive/string", optional: true}
               ; Active branch name (for list action)
  }
}

system/revision/checkout-result := {
  fields: {
    status:         {type_ref: "primitive/string"}       ; "checked_out"
    target_version: {type_ref: "system/hash"}            ; Version hash requested
    head:           {type_ref: "system/hash"}            ; Actual post-operation head pointer.
                                                         ; Under auto-version OFF, equals target_version.
                                                         ; Under auto-version ON, a new descendant
                                                         ; of target_version with matching root.
    branch:         {type_ref: "primitive/string", optional: true}
                     ; Branch name (absent for detached HEAD checkout)
  }
}

system/revision/tag-result := {
  fields: {
    status:  {type_ref: "primitive/string", optional: true}
              ; "created", "deleted" (for create/delete actions)
    tag:     {type_ref: "primitive/string", optional: true}
              ; Tag name
    version: {type_ref: "system/hash", optional: true}
              ; Tagged version hash (for create)
    tags:    {map_of: {type_ref: "system/hash"}, optional: true}
              ; Tag name → version hash (for list action)
  }
}

system/revision/cherry-pick-result := {
  fields: {
    status:    {type_ref: "primitive/string"}
                ; "cherry_picked", "cherry_picked_with_conflicts",
                ; "stale_local_head_retry"
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the new version created.
                ; Absent for stale_local_head_retry
    source:    {type_ref: "system/hash"}
                ; Content hash of the cherry-picked source version
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; Trie-relative paths with unresolved conflicts
  }
}

system/revision/revert-result := {
  fields: {
    status:    {type_ref: "primitive/string"}
                ; "reverted", "reverted_with_conflicts",
                ; "stale_local_head_retry"
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the new version created.
                ; Absent for stale_local_head_retry
    reverted:  {type_ref: "system/hash"}
                ; Content hash of the reverted version
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; Trie-relative paths with unresolved conflicts
  }
}
```

---

## 5. Merge Strategy Framework

### 5.1 Merge Resolution Cascade

When the version merge encounters a leaf conflict (same path, both sides changed, different hashes), resolution follows this cascade:

0. **The merge base's rule record `[MUST]`.** If the merge base binds `.merge-rule` (§2.3a), the first valid entry whose `pattern` matches the path decides it. The record is read **from the merge base, never from either head**. **Where the base binds a rule record, an edit against an edit at a path that no entry matches takes the default three-way (step 3), never steps 1 and 2; a delete against an edit there is `preserve-on-conflict`.** Peer-local config is never synced: a path the record does not match falling to it would let two peers configured differently merge that path two ways. Where the base binds no rule record, or there is no merge base (independent histories, a first sync into an empty prefix), step 0 is skipped. A fast-forward reads no rule. **Step 0 runs on `merge` and on the `pull` that wraps it only**: a `cherry-pick` or `revert` ancestor is a picked version's parent, which no other peer merges against.

1. **Per-type merge config.** Check `system/revision/config/merge/type/{type_name}` for a type-based strategy. The config can specify a built-in strategy or dispatch to a custom merge handler.

2. **Per-path merge config.** Check `system/revision/config/merge/path/{name}` for a path-pattern-based strategy. Same strategy options.

3. **Default strategy.** Three-way diff3 on entity data (§5.2).

4. **Conflict entity.** If nothing resolves it, create a `system/revision/conflict` entity.

**Precedence, stated once `[MUST]`.** (1) A per-call value (`merge-params`, `pull-params`): `strategy` for every edit-against-edit path, `deletion_resolution` for every delete-against-edit path, and the `keep_both_*` fields; a half absent on the call is decided below. (2) Where the merge base binds a rule record: that record, then the default three-way. (3) Where it binds none: the per-type config, then the per-path config, then the default three-way. (4) A conflict entity. **A delete against an edit never reaches the default three-way `[MUST]`**: a side is deleted when its hash is null or a deletion marker (ENTITY-NATIVE-TYPE-SYSTEM §4.9), and the first `deletion_resolution` found decides it: the per-call value; then, where the base binds a rule record, the matched entry's, or `preserve-on-conflict` when the entry names none or no entry matches; where it binds none, the per-type config's, then the per-path config's, then `preserve-on-conflict` (§2.3). A per-call value, or a peer-local config deciding a path of a prefix that binds no rule record and that other peers merge, voids §7.2's guarantee for that merge.

Merge behavior is configured, not auto-discovered. There is no implicit type → handler lookup. To enable custom merge for a type, an explicit merge config entry must exist. This keeps the merge framework extensible without requiring infrastructure for type-handler discovery.

**Path argument scope.** The `path` argument throughout the merge cascade is trie-relative — it is the path within the version trie, not the absolute tree path. Merge configs stored at `system/revision/config/merge/path/{name}` are global (not prefix-scoped), but their `pattern` field matches against trie-relative paths. A config with `pattern: "*"` matches all paths within any merge, regardless of prefix. A config with `pattern: "docs/*"` matches `docs/` subtrees under any prefix. This is by design — merge strategies are typically path-pattern concerns (e.g., "all `.lock` files use source-wins"), not prefix-specific. Per-type config (step 1) is inherently path-independent.

**Wildcard scope is a peer-wide change — review accordingly (v7.70 Amendment 1; guidance).** The global-vs-prefix design above was reasoned for the *path-pattern* case; the safety of broad wildcards was not. A wildcard config (`pattern: "*"` or `"*"`) with a conflict-suppressing strategy (`keep-both`, `source-wins`, `target-wins`) **silently rewires conflict resolution for every prefix and every future merge on the peer, including prefixes that do not exist yet.** Two consequences operators must account for: (1) installing such a config is a **peer-wide configuration change** and SHOULD be reviewed with the same care as any other peer-config write (a left-behind config behaves identically to an operator-introduced silent regression); (2) **there is no audit signal today** — a config that resolves a conflict via a non-default strategy produces a merge result byte-identical to a genuinely conflict-free merge (`status: merged`, empty `conflicts`), so a subscriber / sync chain / downstream verifier cannot tell a clean merge from a config-suppressed one. Making config-resolved conflicts observable (a merge-result field reporting which configs resolved which paths) is the intended direction but is **not yet specified** — tracked for a holistic pass (WORKSTREAMS W2). No behavior change in this version; this paragraph documents the footgun and the audit-signal gap so implementers and operators are aware while the fix is designed. Wildcard patterns are **not** rejected (a fully-automated peer using `pattern: "*"` + a single strategy is legitimate); the gap is observability, not the knob.

When the config specifies `strategy: "handler"`, the revision handler dispatches to the named handler with a `system/revision/merge-request` and expects a `system/revision/merge-response` (§5.3). The handler can implement any algorithm — field-level merge, text diff3, CRDT, or domain-specific semantics.

**Type matching.** The per-type config lookup checks both sides when types differ — local type first (existing entity), then remote type (incoming). Either config's handler may understand cross-type merge. The handler receives both entity hashes and can inspect types directly. When both entities have the same type, only one lookup occurs. If neither type has a config, per-path config (step 2) handles it — per-path config is type-agnostic and covers cases where type-based dispatch is insufficient.

**The default three-way merges within one type `[MUST]`.** The field-level merge (§5.2) runs only when the ancestor, local and remote entities have the same type; otherwise the path is not resolved, and a cross-type merge is a custom handler's to configure. A field means what its type says it means, and under `deterministic` order `local.type` names whichever side sorts first, not a side anyone chose.

**Strategy lookup algorithm:**

```
resolve_leaf_conflict(base_hash, local_hash, remote_hash, path, per_call, rule_record):
  local = content_store.get(local_hash) if local_hash else null
  remote = content_store.get(remote_hash) if remote_hash else null
  ; A side is deleted when its hash is null or a deletion marker
  ; (ENTITY-NATIVE-TYPE-SYSTEM §4.9; a trie carries markers, §6.1).
  delete_vs_edit = is_deleted(local_hash) != is_deleted(remote_hash)

  ; A delete against an edit is decided by deletion_resolution (§2.3; the
  ; precedence above); only three-way-fallthrough hands it to a strategy,
  ; where a merge of an entity with a marker never resolves.
  if delete_vs_edit:
    resolution = deletion_resolution_for(path, local, remote, per_call, rule_record)
    if resolution == "three-way-fallthrough":
      ; to the path's strategy, as an edit against an edit would go (§2.3);
      ; null leaves it open, and the merge binds the edit (§4.4.4)
      return resolve_by_strategy(base_hash, local_hash, remote_hash, path, per_call, rule_record)
    return apply_deletion_resolution(resolution, local_hash, remote_hash)
  return resolve_by_strategy(base_hash, local_hash, remote_hash, path, per_call, rule_record)

apply_deletion_resolution(resolution, local_hash, remote_hash):
  edit = local_hash if not is_deleted(local_hash) else remote_hash
  if resolution == "preserve-on-conflict": return {resolved: true, hash: edit}
  if resolution == "deletion-wins":        return {resolved: true, hash: null}   ; a deletion
  if resolution == "deterministic":                                              ; §2.3: the lower wins
    return {resolved: true, hash: edit if edit < CANONICAL_DELETION_MARKER_HASH else null}
  return dispatch_deletion_handler(resolution, local_hash, remote_hash)          ; a handler path

resolve_by_strategy(base_hash, local_hash, remote_hash, path, per_call, rule_record):
  local = content_store.get(local_hash) if local_hash else null
  remote = content_store.get(remote_hash) if remote_hash else null

  ; Per-call strategy decides first (§4.4.4 merge-params)
  if per_call.strategy is not null:
    return apply_strategy(per_call.strategy, base_hash, local_hash, remote_hash, path, null, per_call)

  ; Step 0: the merge base's rule record (§2.3a). A handler entry was skipped when read.
  if rule_record is not null:
    entry = first e in valid_entries(rule_record) where glob_match(e.pattern, path)
    if entry is null:
      return default_three_way(base_hash, local_hash, remote_hash, path)  ; never steps 1, 2
    return apply_strategy(entry.strategy, base_hash, local_hash, remote_hash, path, null,
                          merged_keep_both_fields(per_call, rule_record))

  ; Step 1: Per-type merge config
  ; Check local type first (existing entity), then remote type (incoming entity).
  ; When types differ, both configs get a chance — either side's handler may
  ; understand cross-type merge. When types are the same, only one lookup occurs.
  types_to_check = []
  if local is not null:
    types_to_check.append(local.type)
  if remote is not null and (local is null or remote.type != local.type):
    types_to_check.append(remote.type)

  for type_name in types_to_check:
    type_config = tree.get("system/revision/config/merge/type/" + type_name)
    if type_config is not null:
      result = apply_strategy(type_config.data.strategy, base_hash, local_hash, remote_hash, path,
                              type_config.data.handler, keep_both_of(per_call))
      if result is not null:
        return result

  ; Step 2: Per-path merge config
  best_match = path_config_for(path)
  if best_match is not null:
    result = apply_strategy(best_match.data.strategy, base_hash, local_hash, remote_hash, path,
                            best_match.data.handler, keep_both_of(per_call))
    if result is not null:
      return result

  ; Step 3: Default three-way
  return default_three_way(base_hash, local_hash, remote_hash, path)

path_config_for(path):
  ; The most specific per-path merge config whose pattern matches (step 2).
  best_match = null
  best_specificity = -1
  for config in list_entities("system/revision/config/merge/path/"):
    if glob_match(config.data.pattern, path):
      specificity = pattern_specificity(config.data.pattern)
      if specificity > best_specificity:
        best_match = config
        best_specificity = specificity
  return best_match

deletion_resolution_for(path, local, remote, per_call, rule_record):
  ; The first deletion_resolution found (§2.3, the precedence above).
  if per_call.deletion_resolution is not null:
    return per_call.deletion_resolution
  if rule_record is not null:
    entry = first e in valid_entries(rule_record) where glob_match(e.pattern, path)
    return (entry.deletion_resolution if entry is not null else null) or "preserve-on-conflict"
  edited = local if not is_deleted_entity(local) else remote      ; the side that was edited
  type_config = tree.get("system/revision/config/merge/type/" + edited.type)
  if type_config is not null and type_config.data.deletion_resolution is not null:
    return type_config.data.deletion_resolution
  path_config = path_config_for(path)
  if path_config is not null and path_config.data.deletion_resolution is not null:
    return path_config.data.deletion_resolution
  return "preserve-on-conflict"

default_three_way(base_hash, local_hash, remote_hash, path):
  result = three_way_merge(base_hash, local_hash, remote_hash, path)
  if result.resolved:
    return {resolved: true, hash: result.hash}
  return null    ; Step 4: caller creates conflict entity

apply_strategy(strategy, base_hash, local_hash, remote_hash, path, handler_path, keep_both):
  if strategy == "source-wins":
    return {resolved: true, hash: remote_hash}
  elif strategy == "target-wins":
    return {resolved: true, hash: local_hash}
  elif strategy == "three-way":
    ; v3.9: this branch read `strategy == "field-level"`, which is the name of
    ; the *algorithm* (§5.2 field-level comparison), not of the strategy. The
    ; §2.3 built-in table has always called the strategy `three-way`, and it is
    ; the documented default — so a config carrying the spec's own default value
    ; fell to the `else` below and silently became a conflict entity.
    result = three_way_merge(base_hash, local_hash, remote_hash, path)
    if result.resolved:
      return {resolved: true, hash: result.hash}
    return null
  elif strategy == "manual":
    return null    ; always a conflict entity, even when auto-resolvable (§2.3)
  elif strategy == "lww":
    ; v3.10: NAMED and deliberately NOT resolving — never swept into the `else`
    ; arm below. This branch previously read
    ;   return {resolved: true, hash: lww_resolve(local_hash, remote_hash)}
    ; and `lww_resolve` is defined nowhere in the corpus, over a comparison basis
    ; §2.3 says is not spec'd ("real LWW requires commit-metadata not currently
    ; spec'd"). An auto-resolve on an undefined comparison is a convergence bug
    ; per impl; a conflict entity records the divergence instead. See §2.3.
    return null
  elif strategy == "keep-both":
    ; A delete against an edit (reached only through three-way-fallthrough):
    ; the edit holds the path; a deletion marker is never ranked, copied or
    ; bound while an edit is kept (§2.3).
    if is_deleted(local_hash) != is_deleted(remote_hash):
      return {resolved: true, hash: remote_hash if is_deleted(local_hash) else local_hash}
    ; §2.3: field by field first; both kept only on a named field's conflict
    fm = field_merge(base_hash, local_hash, remote_hash)          ; §5.2
    if fm.resolved: return {resolved: true, hash: fm.hash}
    (keeper, other) = rank_sides(local_hash, remote_hash, keep_both) ; keep_both_order, then low (§4.4.4)
    if not fm.conflicting_fields ∩ keep_both.fields:               ; fields absent/malformed: every field
      return {resolved: true, hash: put(take_conflicting_fields_from(keeper, fm))}
    return {
      resolved: true,
      hash: keeper,
      additional_bindings: [(kept_copy_name(path, digest_hex8(other)), other)]
    }
  elif strategy == "handler":
    handler_result = dispatch_merge_handler(handler_path, base_hash, local_hash, remote_hash)
    if handler_result is not null:
      return {resolved: true, hash: handler_result}
    return null
  else:
    return null    ; unknown strategy — fall through to conflict

dispatch_merge_handler(handler_path, base_hash, local_hash, remote_hash):
  result = dispatch(handler_path, "merge", {
    type: "system/revision/merge-request"
    data: { base: base_hash, local: local_hash, remote: remote_hash }
  })
  if result.data.resolved:
    return result.data.entity
  return null
```

**`pattern_specificity` — the total order, pinned `[v3.12]`.** Step 2's pseudocode has called
`pattern_specificity` since this section was written and **the corpus defined it nowhere.** That is the
`EXTENSION-REGISTRY` §6a.9 D10 class — *a normative algorithm may not name a referent the corpus does not
define* — and it is the more consequential of the two merge-config gaps closed in this revision, because it
decides **which config wins** when several match, and the winning config decides the merged bytes.

Ranks, most specific first. `literal` is the pattern with its single `*` removed:

| Rank | Form | Rationale |
|---|---|---|
| 3 | `<literal>` — **exact** | constrains the whole subject; matches exactly one path |
| 2 | `<literal>/*` — **subtree prefix** | anchored at the trie root; longer `literal` ranks above shorter |
| 1 | `*<literal>` — **trailing literal** | unanchored — matches at any depth; longer `literal` ranks above shorter |
| 0 | `*` — **match-all** | constrains nothing |

**Ties are impossible, and that is the requirement `[MUST]`.** Two configs may legitimately carry the same
`pattern` under different `{name}`s, so rank plus literal length is not yet a total order. The remaining
tie is broken by **lexicographic byte order on `pattern`, then on the config's `{name}`** — both are
peer-independent, so every conformant peer selects the same config. The existing `specificity >
best_specificity` comparison keeps whichever config `list_entities` happened to yield first, and
**`list_entities` ordering is unspecified**: two peers with identical configs and identical content could
resolve the same conflict differently, with nothing failing anywhere. That is the same defect class as an
unpinned exclude matcher, one section over.

> **The name is not unique in the corpus, and this definition is revision-local.**
> `EXTENSION-HISTORY` §6.2 calls a function **also named `pattern_specificity`**, over a different
> domain (tree paths, not merge patterns) with a different order (literal *segments*, then depth).
> Neither confers a reading on the other, and an implementation that shares one function between the
> two sites is wrong at whichever site it did not come from. **This note exists because the v3.12 fold
> pinned the name without checking whether the corpus already used it.**

> **Anchored-above-unanchored is the one genuinely chosen rung, and it is recorded as a choice.** Ranks 3
> and 0 are forced. Rank 2 above rank 1 is not: for `docs/a.lock`, `docs/*` and `*.lock` both match and
> neither is contained in the other. Prefix wins because it is anchored at a known position while a suffix
> floats at any depth, so the prefix names a **location the operator has laid out** and the suffix names a
> **file kind that may appear anywhere** — the narrower claim is the located one. An operator who wants the
> kind rule to win inside a subtree writes the exact path or a narrower prefix, which outranks both.

**Strategy result shape.** `apply_strategy` returns a structured result `{resolved, hash, additional_bindings}` or null. Most strategies return a single binding (`additional_bindings` absent). The `keep-both` strategy returns additional bindings. The `additional_bindings` field propagates to every site that calls `apply_strategy` — implementations typically have multiple dispatch sites (binding-at-node, delete-vs-modify, flat snapshot merge). All sites MUST handle `additional_bindings` when present.

**Per-type merge config.** Stored at `system/revision/config/merge/type/{type_name}`:

```
system/revision/config/merge/type/{type_name} := {
  type: "system/revision/merge-config"
  data: {
    strategy: "three-way" | "source-wins" | "target-wins" | "lww" | "keep-both" | "manual" | "handler"
    handler:  system/tree/path (optional, when strategy is "handler")
  }
}
```

This complements the per-path merge config. Type-based config takes priority over path-based config (step 1 before step 2 in the cascade).

**Custom merge handlers are not limited to same-type conflicts.** The handler receives entity hashes and can inspect the entities directly — including their types. A handler configured for one type can handle cross-type conflicts, structural type compatibility, or any domain-specific logic. The configuration maps type → handler; the handler decides what it can resolve.

**Merge handlers can maintain their own state.** The `merge-request` provides base, local, and remote entity hashes. A handler can store operation logs, merge metadata, or convergence state as separate entities in the tree — the merge handler has full tree access through its dispatch context. This supports both stateless merge (compute result from three inputs) and stateful merge (maintain state across merges, e.g., CRDT convergence data, text diff history, schema migration records).

**Commutativity requirement for custom handlers.** Custom merge handlers registered via `system/revision/config/merge/type/*` or `system/revision/config/merge/path/*` MUST satisfy one of: (a) commutativity — `merge(A, B, ancestor) == merge(B, A, ancestor)` for all valid inputs; OR (b) be used only on prefixes configured with `merge_order: "deterministic"`. Non-commutative handlers under `caller-perspective` ordering produce cross-peer divergence and are non-conformant. Implementations SHOULD detect and reject configurations that pair a known non-commutative handler type with `caller-perspective` ordering; operators are responsible for declaring commutativity of their custom handlers.

The built-in strategies of §2.3 are deterministic under `merge_order: deterministic`; the requirement applies only to user-registered handlers.

### 5.2 Built-in Strategy: Three-Way Merge

For structured entities (entities with typed `data` fields):

```
three_way_merge(ancestor_hash, local_hash, remote_hash, path):
  ; Handle delete-vs-edit conflicts.
  ; The merge algorithm (§4.4.4) calls this when both sides changed differently.
  ; Either side may be null (deleted).
  if local_hash is null or remote_hash is null:
    ; One side deleted, other side edited (or both deleted differently — impossible,
    ; both-null is caught by the "same on both sides" check in the merge algorithm).
    ; Delete-vs-edit always produces a conflict in three-way merge.
    return {resolved: false}

  ancestor = content_store.get(ancestor_hash)
  local = content_store.get(local_hash)
  remote = content_store.get(remote_hash)

  if ancestor is null:
    ; Create/create conflict — no common ancestor for these entities
    return {resolved: false}

  ; A field merge exists only within one type, and only over map data
  if not (ancestor.type == local.type == remote.type):
    return {resolved: false}
  if not (is_map(ancestor.data) and is_map(local.data) and is_map(remote.data)):
    return {resolved: false}

  ; Compare field by field. A key's state is (present, value): absent is a
  ; state of a key, not a value, and null is a value. Values are equal when
  ; their ECF encodings are byte-equal.
  merged_data = {}
  conflicts = []

  all_keys = union(keys(local.data), keys(remote.data), keys(ancestor.data))
  for key in all_keys:
    a = state(ancestor.data, key)        ; (present, value)
    l = state(local.data, key)
    r = state(remote.data, key)

    if l == r:            chosen = l
    elif l == a:          chosen = r      ; only remote changed
    elif r == a:          chosen = l      ; only local changed
    else:
      conflicts.append(key)               ; both changed differently
      continue
    if chosen.present:
      merged_data[key] = chosen.value     ; a removed key stays absent

  if len(conflicts) > 0:
    return {resolved: false}

  merged_entity = {type: local.type, data: merged_data}
  merged_hash = hash_of(merged_entity)    ; stored only by a merge that applies:
  return {resolved: true, hash: merged_hash, entity: merged_entity}   ; a dry run stores nothing
```

**The field merge `[MUST]`.** Each key is compared as `(present, value)`; the merged entity binds a key exactly when the chosen side binds it, with that side's value, so a key one side removed and the other left unchanged is absent from the merged data. A side that bound a key to null and a side that removed it wrote two different entities (ECF encodes a null-valued field), and that is a conflict. The field merge runs only when the three entities have one type, and only over map `data`; otherwise the path is not resolved. A dry run stores no merged entity.

### 5.3 Custom Merge Handlers

When the merge strategy names a handler path (e.g., `app/merge/text`), the revision handler delegates:

```
EXECUTE <handler_path>  operation: "merge"
  params: {
    type: "system/revision/merge-request"
    data: {
      base:     <ancestor entity hash>
      local:    <local entity hash>
      remote:   <remote entity hash>
    }
  }
```

> **This example previously carried a fourth field, `path`, that the type block below does not declare
> `[corrected v3.11]`.** The `system/revision/merge-request` declaration and §5.1's `dispatch_merge_handler`
> pseudocode both specify three fields; only this example specified four. **The type block is the contract**
> — per the corpus tie-break that a normative artifact outranks surrounding prose (`ENTITY-CORE-PROTOCOL`
> §5.4a) — so `path` is struck here rather than added there.
>
> The two shapes are **different entity types with different content hashes**, so a merge handler that
> validates the type of its request rejects any peer that read the other site, and the failure surfaces in
> third-party merge drivers. Adding `path` to the type block is a defensible separate change — it is a
> cross-peer field addition and requires a proposal, not an example-block edit.

```
system/revision/merge-request := {
  fields: {
    base:   {type_ref: "system/hash", optional: true}  ; common ancestor (null if no ancestor)
    local:  {type_ref: "system/hash"}                   ; local entity hash
    remote: {type_ref: "system/hash"}                   ; remote entity hash
  }
}

system/revision/merge-response := {
  fields: {
    resolved: {type_ref: "primitive/bool"}
    entity:   {type_ref: "system/hash", optional: true}  ; merged entity hash (if resolved)
    reason:   {type_ref: "primitive/string", optional: true}  ; why not resolved
  }
}
```

A custom merge handler can implement any algorithm: text diff3, CRDT merge, semantic merge for domain-specific entity types. The revision extension provides the framework; the handler provides the intelligence.

**Dispatch authority — the merge handler runs under the *caller's* capability `[MUST, v3.11]`.** The delegated `EXECUTE` is authorized by the capability of the caller whose merge triggered it, **never** by a grant belonging to the revision handler or to the author of the merge config. An implementation MUST NOT widen authority across this delegation.

> **Rationale.** The handler path is application code named by whoever wrote the merge config, and merge
> configs are global (§3.1.1) — so the config author, the handler, and the merging caller may be three
> different principals. Dispatching under the revision handler's own grant would let a config author reach
> paths the merging caller cannot, triggered by a third party's ordinary merge, with no capability the
> affected peer ever granted appearing in the chain. Only the caller's authority is one that peer consented
> to. This introduces no new machinery: it is `ENTITY-CORE-PROTOCOL` §6.8 applied to this delegation
> (*"caller-specified paths … the caller's capability is the authorization"*). It is a MUST rather than a
> SHOULD because the two readings diverge across a peer boundary and the divergent one fails **open**.

### 5.4 CRDT as Merge Strategy

A CRDT merge handler receives base, local, and remote entities. It:

1. Computes operations from base → local (local changes)
2. Computes operations from base → remote (remote changes)
3. Applies both operation sets to a CRDT instance
4. Extracts the merged state
5. Returns a regular entity (not CRDT state)

No CRDT metadata persists. The merged entity is a normal entity. This follows the Eg-walker principle: CRDT is a computational artifact during merge, not a storage format.

### 5.5 Trie-Aware Version Merge

The full version merge algorithm combines trie merge with the type-aware cascade (§5.1). The trie merge extends the tree extension's diff algorithm's compressed key handling to three-way comparison.

**Null node semantics.** A null node represents a subtree that doesn't exist on one side of the merge. The three-way merge must handle all combinations of present/absent nodes across base, local, and remote:

| base | local | remote | result |
|------|-------|--------|--------|
| null | null | exists | take remote (added by remote) |
| null | exists | null | take local (added by local) |
| null | exists | exists | both added — recurse (may conflict at leaves) |
| exists | null | null | both deleted — omit |
| exists | null | exists | local deleted, remote kept — conflict |
| exists | exists | null | local kept, remote deleted — conflict |
| exists | exists | exists | normal three-way — recurse |

Delete/modify conflicts (rows 5-6) are reported at the subtree root path. The implementation MAY report per-leaf conflicts instead by walking the deleted side's subtree.

**Node comparison.** Hash comparison is only valid between two real (stored) nodes. Virtual nodes (constructed during compression mismatch resolution) have no canonical hash. When either node in a comparison is virtual, the algorithm MUST recurse into children rather than comparing hashes.

```
nodes_equal(a, b):
  if a is null and b is null: return true
  if a is null or b is null:  return false
  if is_real(a) AND is_real(b): return hash(a) == hash(b)
  return false   ; virtual nodes — must recurse
```

```
version_merge(base_root, local_root, remote_root):
  return trie_merge(
    base_root,
    local_root,
    remote_root,
    prefix = ""
  )

trie_merge(base, local, remote, path_prefix):
  ; Handle null nodes (subtree absent on one or more sides)
  if local is null and remote is null:
    return null                              ; both deleted — omit subtree
  if base is null and local is null:
    return remote                            ; added by remote only
  if base is null and remote is null:
    return local                             ; added by local only
  if local is null:
    ; local deleted, remote exists — delete/modify conflict
    report_subtree_conflict("local_deleted", path_prefix, base, remote)
    return remote                            ; default: keep remote (configurable)
  if remote is null:
    ; remote deleted, local exists — modify/delete conflict
    report_subtree_conflict("remote_deleted", path_prefix, base, local)
    return local                             ; default: keep local (configurable)

  ; Both sides exist — early exit on equal nodes (real nodes only)
  if nodes_equal(local, remote):  return local     ; both same
  if nodes_equal(local, base):    return remote    ; only remote changed
  if nodes_equal(remote, base):   return local     ; only local changed

  ; Both changed — recurse into children
  result = new_node()

  ; Merge bindings at this node
  result.binding = merge_leaf(
    base.binding if base else null,
    local.binding,
    remote.binding,
    path_prefix
  )

  ; Decompose all three entry maps by first segment
  decomp_base  = decompose_entries(base.entries if base else {})
  decomp_local = decompose_entries(local.entries)
  decomp_remote = decompose_entries(remote.entries)

  all_segments = union(keys(decomp_base), keys(decomp_local), keys(decomp_remote))

  for seg in sorted(all_segments):
    entry_base  = decomp_base.get(seg)      ; (remaining, hash) or null
    entry_local = decomp_local.get(seg)
    entry_remote = decomp_remote.get(seg)

    ; Resolve compression mismatches across all three sides
    ; When remaining paths differ, find divergence point and construct virtual nodes
    child_base, child_local, child_remote, child_prefix =
      resolve_three_way(seg, entry_base, entry_local, entry_remote, path_prefix)

    ; Apply three-way logic on resolved children (using nodes_equal for comparison)
    if nodes_equal(child_local, child_remote):
      if child_local is not null:
        merged_key, merged_hash = store_child(child_local, path_prefix, child_prefix)
        result.entries[merged_key] = merged_hash
    elif nodes_equal(child_local, child_base):
      if child_remote is not null:
        merged_key, merged_hash = store_child(child_remote, path_prefix, child_prefix)
        result.entries[merged_key] = merged_hash
    elif nodes_equal(child_remote, child_base):
      if child_local is not null:
        merged_key, merged_hash = store_child(child_local, path_prefix, child_prefix)
        result.entries[merged_key] = merged_hash
    else:
      ; Both changed — recurse
      merged = trie_merge(child_base, child_local, child_remote, child_prefix)
      if merged is not null:
        merged_key = relative_key(path_prefix, child_prefix)
        ; Recompress at call site — returns (key, node) with key extended
        ; through any collapsed single-child-no-binding chain
        (final_key, final_node) = recompress(merged_key, merged)
        result.entries[final_key] = content_store.put(final_node)

  ; Eliminate empty nodes
  if len(result.entries) == 0 and result.binding is null:
    return null

  ; Return raw result — the caller applies recompress with the correct entry key.
  ; The root node (called from version_merge) is never compressed.
  return result

merge_leaf(base_hash, local_hash, remote_hash, path):
  if local_hash == remote_hash: return local_hash
  if local_hash == base_hash:   return remote_hash
  if remote_hash == base_hash:  return local_hash

  ; Both changed — apply the merge cascade (§5.1), with the merge's per-call
  ; values and the merge base's rule record (both fixed for the whole merge)
  return resolve_leaf_conflict(base_hash, local_hash, remote_hash, path,
                               merge.per_call, merge.rule_record)

store_child(node, parent_prefix, child_prefix):
  ; Store a resolved child node and return (key, hash) for parent's entries map
  ; relative_key strips parent_prefix from child_prefix to get the entry key
  key = relative_key(parent_prefix, child_prefix)
  if is_real(node):
    return (key, hash(node))
  else:
    ; Virtual node — store it (it's now a real merge result)
    return (key, content_store.put(node))
```

**Recompression algorithm.** After merging children, a result node may have gained or lost children, changing which entries should be compressed. The result MUST be recompressed before storing to maintain the path compression invariant.

`recompress` takes a `(key, node)` pair and returns a `(key, node)` pair. When a node is compressible (one child entry, no binding), the node is eliminated and its child's segment is concatenated into the key. The recursion continues until a non-compressible node is reached.

```
recompress(key, node):
  ; If the node has exactly one child entry and no binding, collapse it
  if len(node.entries) == 1 AND node.binding is null:
    child_key = the single key in node.entries
    child_hash = node.entries[child_key]
    child_node = content_store.get(child_hash)
    ; Recurse — the child may also be compressible
    return recompress(key + "/" + child_key, child_node)
  ; Node has multiple children or a binding — not compressible
  return (key, node)
```

The caller uses the returned key as the entry in the parent's entries map and stores the returned node. This ensures the parent's entry key correctly reflects any collapsed intermediate nodes.

Recompression is applied at the recursive call site in `trie_merge`, not at the end of `trie_merge` itself. This is because the entry key (needed for correct compression) is known by the caller, not by the node being returned. The root node (returned to `version_merge`) is never compressed.

**Compressed key handling in three-way merge.** The `resolve_three_way` function extends the tree extension's two-way `resolve_mismatch` to three inputs:

```
resolve_three_way(seg, entry_base, entry_local, entry_remote, path_prefix):
  ; entry_base, entry_local, entry_remote are each (remaining, hash) or null
  ; Returns: (child_base, child_local, child_remote, child_prefix)
  ;   where each child is a node (real or virtual) or null
  ;   and child_prefix is the path prefix for recursion

  ; Collect non-null remaining paths
  remainders = {}
  if entry_base  is not null: remainders["base"]  = entry_base.remaining
  if entry_local is not null: remainders["local"] = entry_local.remaining
  if entry_remote is not null: remainders["remote"] = entry_remote.remaining

  ; If all non-null remainders are the same, no mismatch to resolve
  unique_rems = unique(values(remainders))
  if len(unique_rems) <= 1:
    rem = unique_rems[0] if len(unique_rems) == 1 else ""
    full_key = seg if rem == "" else seg + "/" + rem
    child_prefix = join_path(path_prefix, full_key)
    return (
      content_store.get(entry_base.hash)  if entry_base  else null,
      content_store.get(entry_local.hash) if entry_local else null,
      content_store.get(entry_remote.hash) if entry_remote else null,
      child_prefix
    )

  ; Remainders differ — find longest common prefix across all non-null remainders
  ; Empty remainders become empty lists (side has real node at seg level)
  ; This matches resolve_mismatch which maps "" to []
  all_segs = [rem.split("/") if rem != "" else [] for rem in values(remainders)]
  common_len = 0
  if len(all_segs) > 0:
    min_len = min(len(s) for s in all_segs)
    while common_len < min_len:
      if all(s[common_len] == all_segs[0][common_len] for s in all_segs):
        common_len += 1
      else:
        break

  ; Build divergence path
  if common_len > 0 and len(all_segs) > 0:
    common = "/".join(all_segs[0][:common_len])
    diverge_prefix = join_path(join_path(path_prefix, seg), common)
  else:
    diverge_prefix = join_path(path_prefix, seg)

  ; For each side: resolve to a node at the divergence point
  ; If remaining goes past divergence → virtual node with suffix entry
  ; If remaining stops at divergence → real node from content store
  ; If absent → null (subtree doesn't exist on this side)

  resolve_side(entry, common_len):
    if entry is null: return null
    rem_segs = entry.remaining.split("/") if entry.remaining != "" else []
    suffix_segs = rem_segs[common_len:]
    suffix = "/".join(suffix_segs)
    if suffix == "":
      return content_store.get(entry.hash)           ; real node at divergence point
    else:
      return virtual_node(entries: {suffix: entry.hash}, binding: null)

  return (
    resolve_side(entry_base, common_len),
    resolve_side(entry_local, common_len),
    resolve_side(entry_remote, common_len),
    diverge_prefix
  )
```

This is a direct extension of the two-way mismatch resolution to three inputs. The same virtual node technique applies — when a side compressed past the divergence point, a virtual intermediate node is constructed so the three-way merge can proceed recursively.

The three `nodes_equal` comparisons at the top of `trie_merge` skip entire subtrees — this is what makes merge O(changes) instead of O(total_paths). The null handling ensures subtree additions and deletions are handled correctly without special-casing throughout the algorithm.

---

## 6. Auto-Versioning

### 6.1 Mechanism

Auto-version's contract is CRDT-style collaborative editing. When `auto_version` is enabled for a prefix, every tree write to a matching path produces a version entry. The version DAG converges naturally across peers under entity exchange.

**Per-write creation.** For each tree write event that matches a tracked prefix (and does not match the `exclude` patterns in the prefix's `system/revision/config`), auto-version produces one `system/revision/entry` capturing the tree state after the write, **except a write made by a transcription of this prefix, which the transcription's own version records** (§4.4.4, *One act, one version*). While a transcription record that would arm its completion is bound for the prefix, auto-version records no version under it.

**A configured prefix matches writes to its absolute paths, in whatever namespace it names, by any road `[MUST]`**: a local write and a sync-delivered write alike. A replica's versions are its own view: its head is in its own namespace (§8.7.2), so it never writes the owner's head, and equal version hashes still mean the same state and lineage. An implementation that accepts a prefix in another namespace and never versions under it is non-conformant; one that will not version such a prefix refuses the config. A tracked root is keyed by its absolute prefix (`EXTENSION-TREE` §3.4.1, `normalize_prefix_key`).

**Deletion-marker emission at commit (v3.1, Amendment 2).** When auto-version (or explicit `commit`) emits a new version, the new version's trie MUST include explicit entries for every path that was bound in the parent version's trie. For paths bound in parent and bound in current live state, the entry carries the live binding (or the parent binding if unchanged). For paths bound in parent but unbound in current live state — the path was deleted between the parent and this commit — the entry binds the path to `CANONICAL_DELETION_MARKER_HASH` (ENTITY-NATIVE-TYPE-SYSTEM.md §4.9). This ensures version tries are explicit about every in-scope path; there is no ambiguous absence.

*Efficient diff path.* Implementations SHOULD compute the deletion set via the trie-diff primitive (EXTENSION-TREE.md §5) returning (`added`, `removed`, `changed`) between the parent version's trie root and the current live-tree trie root. The `removed` set is exactly the deletion-marker emission candidate set. Cost is O(changes × depth), not O(total paths in scope).

*Marker-augmentation precedes dedup (v3.3, D3).* Implementations MUST perform the marker-augmentation step (this paragraph and "Efficient diff path" above) BEFORE the dedup-against-prior-head check (the algorithm's `if current_head.data.root == new_trie_root: return current_head without creating a new entry` step). Dedup MUST observe the **post-augmentation** root — otherwise a commit whose only change is a deletion (and therefore whose pre-augmentation diff might appear empty) would be incorrectly suppressed, dropping the explicit deletion-marker entry the new version's trie requires. The ordering is pinned because it is not recoverable downstream: once dedup has suppressed the entry, no
later step can tell a deletion-only commit from a no-op.

*Deletion-marker carry-forward.* Because deletion markers are canonical (same hash every time), a path marked deleted in the parent version remains marked deleted in the new version automatically — the trie entry stays the same; the content store dedups any re-put; no new deletion-marker entity is emitted. Storage is bounded by delete *events*, not delete-times-commits.

*Idempotency on already-unbound paths.* `tree:put(path, null)` when `path` is already unbound is a true no-op. The diff does not classify the path as `removed` (it was not in the parent's trie either); no deletion marker is emitted; no event fires.

*Single-event semantics.* The deletion-marker emission at commit time is a commit-internal trie update; it does NOT fire a separate EXTENSION-HISTORY event. The single `deleted` event for a given logical delete fires at `tree:put(path, null)` time, carrying the `prev_hash` of the entity that was unbound. Subscriptions on `deleted` events therefore fire once per logical delete, not twice. Implementations MUST NOT emit a second `deleted` event when the auto-version commit writes the deletion marker into the new version's trie.

*Synchronous auto-version emit (normative; per-prefix scope).* Auto-version emit MUST be synchronous with the tree write that triggers it, within the prefix's serialization context. Specifically: for a given revision-tracked prefix, implementations MUST ensure that no version-transcription operation can interleave between an unbind on that prefix and the corresponding deletion-marker commit. Operations on different prefixes proceed concurrently — the invariant is per-prefix, not global. A per-prefix mutex satisfies the requirement; a global write-lock satisfies it but is not required and would over-constrain concurrency.

*Nested-prefix coordination.* When multiple revision-tracked prefix configs cover a single path (e.g., a config at `archives/` and a nested config at `archives/notes/`), each config's serialization context is independent. A version-transcription operation holds the coordination context for ITS target prefix; concurrent auto-version emits for COVERING parent configs may execute against partial-state live-tree snapshots and may produce intermediate version entries that don't represent stable tree states. Each config's DAG converges independently and eventually given finite operations and reliable replication. The intermediate partial-state entries are NOT data-corrupting under canonical-deletion-marker semantics (preserve-on-absence handles them correctly during downstream merges).

*Cross-peer-sync visibility window.* During a nested-config in-progress merge, cross-peer syncs of the parent config's DAG may transport an intermediate partial-state version to other peers. The receiving peer's live tree may briefly reflect this partial state until the inner config's DAG separately syncs and propagates the full merge. Both states converge to the same eventual configuration; no manual operator action is required. Implementations and operators should be aware that this window exists.

*Implementation freedom.* Implementations MAY acquire coordination state for all covering prefixes in deterministic order to eliminate partial-state intermediates entirely. This is a quality-of-implementation choice, not a correctness requirement under deletion-marker semantics. Single-threaded implementations satisfy the per-prefix-coordination invariant trivially via their single-threaded execution; the spec's requirement is the *invariant* (per-prefix serialization context exists and is honored), not any particular mechanism.

**Interaction with version-transcription invariants (v3.2, A.3).** Under auto-version ON, in-flight live-tree writes that have not yet been captured by an auto-version emit at the moment a version-transcription operation runs (merge, checkout, fast-forward, push-integrate, cherry-pick, revert) are explicitly preserved by §4.4.4's Version-transcription invariant (1) — they are not in the source version's trie, so they are not in the removable set. After the transcription operation lands and head advances to `target_version`, the next auto-version emit captures the in-flight writes as an intermediate version that descends from `target_version`. The result is a normal CRDT merge state — `target_version → auto_intermediate_with_in_flight_writes` — not a wipe. The head-write atomicity invariant (§4.4.4 invariant (2)) ensures the auto-version emit's CAS sees the head at `target_version`, not at the prior head, so the auto-intermediate correctly chains from `target_version`. The two invariants compose: (2) keeps the auto-version emit from racing the transcription's head advance; (1) keeps the transcription from wiping the writes (2) is protecting.

**Algorithm.**

```
; Invoked once per matching tree write event, after structural summaries
; have updated system/tree/root/{prefix} (see "Emit ordering" below).
auto_version_on_write(event, prefix, version_config):
  ; The emission gate. This suppresses emitting a version FOR an excluded
  ; write; it is NOT the filter that shapes the root (see below).
  if event.path matches version_config.exclude:
    return

  ; The version root is the EXCLUDE-FILTERED trie — the same computation
  ; handle_commit performs (§4.4). It is NOT the raw tracked root.
  ;
  ; Fast path (normative): when version_config.exclude and .exclude_types
  ; are both empty/absent, the filtered trie IS current_tracked_root(prefix)
  ; by construction, and an implementation MAY adopt it directly — the O(1)
  ; case is preserved for every config that does not filter.
  if version_config.exclude is empty and version_config.exclude_types is empty:
    root = current_tracked_root(prefix)        ; from system/tree/root/{prefix}
  else:
    root = build_trie(compute_versioned_bindings(tree, prefix, version_config))

  ; Amendment-2 marker augmentation runs HERE, before the dedup check below
  ; (v3.3 D3 ordering). It is expressible only because a trie is built.
  root = augment_with_deletion_markers(root, parent_version_root(prefix))
  current_head = tree.get("system/revision/" + prefix_hash + "/head")

  if current_head is not null:
    current_version = content_store.get(current_head)
    if current_version.data.root == root:
      return    ; no structural change — no-op suppression

  version = {
    type: "system/revision/entry",
    data: {
      root:    root,
      parents: [current_head] if current_head else [],
    }
  }
  version_hash = content_store.put(version)
  advance_head(prefix, current_head, version_hash)    ; see "Contention handling"

  ; Advance active branch pointer if configured
  active_branch = tree.get("system/revision/" + prefix_hash + "/active-branch")
  if active_branch is not null:
    tree.put("system/revision/" + prefix_hash + "/branches/" + active_branch, version_hash)
```

**The version root is exclude-filtered regardless of which path emitted it (MUST).** A version entry's
identity is its `root`, so a root that depends on *how the version was created* forks the DAG with no
content difference: two peers over identical tree state and identical config produce different
`system/revision/entry` hashes, and entity exchange cannot converge them.

**The emission gate is not the filter, and conflating them is the trap.** Suppressing the version entry
for an excluded write does **not** suppress that path's contribution to the tracked root — so under the
previous formulation the very next *non-excluded* write emitted a version whose root committed to data
the config says is not versioned. **On the auto-version path the exclude did not work at all**, one write
late. The tracked root cannot carry the filter: `system/tree/root/{prefix}` is produced by
`EXTENSION-TREE.md` §3.4.1a's structural-summary consumer from a `system/tree/tracking-config` that has
no knowledge of any revision `exclude`, and TREE states the binding is *"a direct pointer"* with no
filtering stage.

Auto-version does not trigger push to remotes. Cross-peer propagation is not the revision extension's concern — see §6.3 for the subscription+continuation composition.

Version entries carry only structural identity: `root` and `parents`. Per-version timing (when the version was created, by whom, under what capability) is recoverable from the history transition for the write that produced the version — history already records execution context (`clock`, `author`, `capability`, `chain_id`, `parent_chain_id`) per transition. Adding these fields to the version entry itself would cause structurally-identical commits from different peers to produce different content hashes (two peers doing the "same commit" at different clocks would create DAG duplicates). Version identity is therefore kept purely structural; observability metadata lives in history.

**Reentrancy (structural).** Auto-version's own writes target `system/revision/entry/...` (via content_store) and `system/revision/head/*`, `system/revision/branches/*`, `system/revision/active-branch/*` (via tree.put). Configurations MUST include these paths in `exclude` when they would otherwise fall under a tracked prefix, OR auto-version MUST be scoped to prefixes that do not encompass `system/revision/*`. The most common case — auto-version enabled on application prefixes distinct from `system/*` — is self-excluding by construction.

**The required excludes are five subtrees of the local namespace `[MUST]`**, the paths the auto-versioning peer's own engine writes. When auto-version is configured for a prefix that encompasses any of them (e.g., `"/"` for universal-tree versioning, per EXTENSION-TREE.md §3.4.1a), the config MUST exclude each one it encompasses, to prevent reentrancy cascades and meaningless versioning of engine state:

- `/{local}/system/revision/` — auto-version's own entries, head, branches, active-branch, tags, remotes, conflicts, and config paths.
- `/{local}/system/tree/root/` — structural-summary consumer's tracked-root outputs (written on every tree write to a tracked prefix; versioning these creates a self-feeding loop).
- `/{local}/system/tree/tracking-config/` — tracking config entities (meta-config; should not be versioned as data).
- `/{local}/system/history/` — history transition entities (versioning every transition is wasteful and creates compounding growth).
- `/{local}/system/clock/` — clock state advances (high-frequency, meaningless to version).

A prefix in another namespace encompasses none of them and needs no required exclude.

**A config covers a required subtree `r` when every path under both `r` and the prefix is excluded, by §2.4's `glob_match` on the prefix-relative subject `[MUST]`**: the matcher and subject the runtime uses, never a comparison of strings with a list. Under the closed pattern grammar this reduces to: **the prefix is at or above `r`** — let `rel` be `r` relative to the prefix; `r` is covered by `*`, or by `<literal>/*` where `rel` starts with `<literal>/` (when the prefix *is* `r`, only `*` covers it); **the prefix is inside `r`** — only `*` covers it. The trailing-literal and exact forms never cover a subtree. **One reading, every engine `[MUST]`:** the config validator, `compute_versioned_bindings` and the auto-version dispatch apply `exclude` with the same subject, so a config the validator accepted is the config the runtime runs.

| prefix | a covering exclude for `/{local}/system/history/` |
|---|---|
| `/` | `{local}/system/history/*`, `{local}/system/*` or `{local}/*` |
| `/{local}/` | `system/history/*` or `system/*` |
| `/{local}/system/` | `history/*` |
| `/{local}/system/history/sub/` | `*` |

**SHOULD excludes (in addition to MUST).** When the corresponding extension is active on the peer, these paths SHOULD be added to the exclude list:

- `system/inbox/*` — incoming deliveries from subscription fan-out, continuation chains, and async results. High frequency; content-non-unique (many entities per path).
- `system/subscription/*` — subscription configs and token refresh writes.
- `system/continuation/*` — continuation entities, join state, advance-request entities.
- `system/compute/*` — compute process state and reactive result paths.

These are engine-owned state paths written at high frequency during normal operation. Versioning them produces DAG growth without user-meaningful content. They don't create auto-version feedback loops (inbox writes don't trigger auto-version's own work), but they do produce tens or hundreds of entries per minute on an active peer. The shorthand below already covers these; the explicit SHOULD list helps operators who use finer-grained exclude configurations. The grammar has no segment wildcard, so the engine state of *other* namespaces under `/` is not one pattern; excluding it stays a SHOULD, written as one pattern per namespace: that namespace's peer id, then `/system/*`, in the frame of `/`.

The rule of thumb: exclude any path written by a system extension's engine as part of its normal operation. User-application data under `system/` (rare by convention) may be kept included if the operator explicitly wants it versioned.

A shorthand RECOMMENDED exclude is **the local `system/` subtree, in the prefix's frame**: `system/*` for a prefix of `/{local}/`, and `{local}/system/*` for `/`. An application prefix such as `project/` is self-excluding by construction and needs no exclude. The shorthand over-excludes slightly (versioning opportunities in custom application paths under `system/` are lost) but is safe by construction. Implementations **MUST reject at config-write time** any `system/revision/config` with `auto_version: true` whose `prefix` encompasses a required subtree (enumerated above) that the config does not cover, `400 config/missing-required-exclude` (§4.4.17 V2). Rejection is a fail-closed validator, not a runtime check — config writes that would cause cascades are denied at the handler boundary. Implementations MAY offer an explicit operator override flag (warning-with-acceptance) but the default MUST be rejection. This replaces the runtime reentrancy guard from prior drafts — structural exclusion is strictly simpler and has no failure modes.

**Contention handling.** Auto-version's head advance (`tree.put("system/revision/" + prefix_hash + "/head", ...)`) may contend under concurrent writes. The data model stores a single head hash per prefix at `system/revision/{H}/head`, so two unmitigated concurrent advances would overwrite each other — producing an orphan (a version entry in the content store that no head references). Under the no-orphan invariant this is a conformance failure.

Implementations MUST use one of the following mechanisms to satisfy the no-orphan invariant:

- **CAS+retry (unbounded).** Pass `expected_hash` on the `system/tree/put-request` for head advance. On conflict (409), re-read the head, rebuild parents from the new head, retry. Retry is unbounded — implementations MUST NOT bound the retry count and silently drop the version entry on exhaustion. Implementations SHOULD use exponential backoff with jitter to avoid thundering-herd contention. Retry location is implementer choice (caller thread, background worker, dedicated retry queue); implementations SHOULD document the choice because it affects tail-latency characteristics of tree writes under contention. Persistent contention that prevents retry convergence within reasonable operator expectations is observable via telemetry and is the operator's signal to reduce concurrency, not the implementation's signal to skip versions.
- **Single-writer serialization per prefix.** Serialize auto-version head advances per prefix through a single writer. Trivially safe; no CAS needed. Most applicable to single-threaded implementations or implementations that already serialize per-prefix processing.

What is NOT a conformant tactic: no mechanism at all; OR any tactic that may terminate without creating the version entry. Each matching tree write MUST produce a version entry. If the tree write has already landed in the location index (i.e., auto-version has been invoked), the version entry MUST eventually land in the DAG. "Bounded retry then give up" violates this invariant — the tree write is already committed and cannot be rolled back by auto-version, so abandoning version creation leaves the tree in a state where the write has happened but no version records it.

"Siblings are valid under DAG semantics" is a claim about the DAG data model, not about the single-head-binding data model currently defined — siblings can only be expressed with a multi-head data model extension (not part of this amendment). Under the current data model, the head is single-valued and contention MUST be handled via one of the two mechanisms above.

**Internal failure handling.** Beyond CAS contention, auto-version's internal operations (`content_store.put` for the version entry, `tree.put` for the head advance) may fail for non-contention reasons — storage I/O errors, disk-full, content-store unavailability. The "for each write, produce a version" invariant still applies: the tree write has landed, so some DAG entry MUST be produced.

Implementations MUST:
- Retry transient failures (I/O, temporary unavailability) with the same unbounded-retry discipline as CAS.
- On persistent infrastructure failure (disk full, permanent content-store failure), return a non-200 status from the auto-version consumer. Per SYSTEM-COMPOSITION.md §2.7, this halts the cascade — subsequent consumers for this event are skipped. The originating tree.put returns 207 with `system/tree/partial-result` naming `"revision/auto-version"` in `consumers_halted`. This is a consistency-vs-availability trade-off: halting the cascade prevents subsequent writes from compounding the inconsistency; the operator addresses the underlying failure via the peer's audit pathway (SYSTEM-COMPOSITION.md §2.7).
- Implementations MUST NOT silently drop the version entry on failure. The per-write invariant is that each tree write has a corresponding DAG entry; violating this would make the version DAG incomplete without any signal to the operator.

**Consumer name.** Auto-version registers with the stable consumer name `"revision/auto-version"` per SYSTEM-COMPOSITION.md §2.7A. Implementations MUST use this name in cascade-halt responses and peer audit.

**Cascade-halt scope.** "Halts the containing emit cascade" has the semantics defined in SYSTEM-COMPOSITION.md §2.7: subsequent Phase 1 consumers for this event are skipped; the binding update is NOT reversed; the originating tree.put returns status 207 with a `system/tree/partial-result` identifying the halting consumer. In-flight events at other cascade depths are unaffected. See SYSTEM-COMPOSITION.md §2.7-2.7A for the full model.

**Originating tree.put return semantics.** The tree write has already landed in the location index by the time auto-version fires (auto-version is a position-7 consumer, after the write completes). When auto-version's emit consumer returns a non-200 status, the originating tree.put returns status 207 (Multi-Status) with a `system/tree/partial-result` (SYSTEM-COMPOSITION.md §2.7A). The `consumers_halted` field names `"revision/auto-version"` and carries the error detail. Callers can distinguish:

- **200** — tree write landed AND all cascade consumers (including auto-version) completed successfully.
- **207** — tree write landed, but the cascade halted. `consumers_halted` identifies which consumer(s) halted and why. If `"revision/auto-version"` is in the halted list, the tree write has no corresponding DAG entry.
- **4xx/5xx** — tree write was rejected (binding did not land).

**Multi-parent versions.** Auto-version creates single-parent version entries only. Multi-parent versions (merges) are produced exclusively by the `merge` operation (§4.4.4).

A merge of N paths under auto-version produces **one version, the multi-parent `V_merge`**: the merge applies its bindings with auto-version suppressed for its own prefix and advances head once, after the last binding (§4.4.4, *One act, one version*). No intermediate version is recorded. An intermediate would bind the paths not yet applied to the deletion marker, which a later three-way merge reads as deletions somebody made, and two-way sync would carry them to the other peer. Writes other writers make during the merge are serialized behind it and captured by the next auto-version emit, descending from `V_merge`.

**Emit ordering.** The auto-version consumer reads `system/tree/root/{prefix}`, which is maintained by the structural-summaries consumer at SYSTEM-COMPOSITION.md §2.2 position 6. Auto-version MUST fire after position 6; reading the tracked root before position 6 runs yields the pre-write root paired with a post-write head pointer, producing inconsistent version entries.

Within the emit pipeline, auto-version is assigned dedicated position 7, and subscription shifts to position 8. The ordering matters: subscribers listening to `system/revision/head/*` or to paths under tracked prefixes would see ambiguous observations if subscription fired before auto-version — a head change without a corresponding DAG entry yet visible, or a path change with stale head. Placing auto-version strictly before subscription eliminates this race: when subscription fires at position 8, the version entry already exists in content store and head has already been advanced.

Implementations MUST NOT register auto-version at positions ≤ 6 or at the same position as subscription.

**Trie root tracking coordination.** This is a precondition, not a best-effort coordination: the algorithm above reads the tracked root via `current_tracked_root(prefix)` from `system/tree/root/{prefix}`, which is populated only when a `system/tree/tracking-config` exists for the prefix with `enabled: true` (EXTENSION-TREE.md §3.4.1a).

The revision extension MUST ensure a tracking config exists whenever auto-version is enabled for a prefix, and MUST remove or disable the tracking config when auto-version is disabled. Implementations MUST enforce this coordination through the `revision/config` operation (§4.4.17). The operation writes the tracking-config before the revision config when enabling auto-version, and removes the tracking-config after writing the revision config when disabling. See §4.4.17 for the write-ordering rationale.

This is sequenced coordination, not ACID-atomic: the tree layer has no multi-path atomic primitive. The `revision/config` operation orders the writes to minimize the inconsistent window — enable the tracking config FIRST (so reads during the window find a populated tracked root, even if auto-version hasn't been enabled yet), disable the revision config LAST (so auto-version remains disabled once tracking is removed).

Without the tracking config, `current_tracked_root(prefix)` has no binding to read — the algorithm cannot correctly produce version entries. Implementations MUST NOT silently fall back to O(N) full trie rebuilds per write (prohibitively expensive and masks misconfiguration). Implementations **MUST** return an error from auto-version's emit consumer if the coordination invariant is violated (auto-version enabled for a prefix but tracking-config absent or disabled). The consumer returns non-200, halting the cascade per SYSTEM-COMPOSITION.md §2.7. This is a defense-in-depth check: when config writes route through `revision/config` (§4.4.17), the invariant is maintained by construction. The emit-consumer check catches configuration drift from direct tree.put bypass (capability misconfiguration, migration, operator override). Silent degradation — either to no-op or to full-trie rebuild — is non-conformant.

**No chain-completion hook.** Prior drafts referenced an `on_chain_complete` mechanism. That mechanism is not defined in the spec set and is not required by this algorithm. Auto-version fires per tree-write event, inheriting the standard emit pathway lifecycle. No new hook, consumer class, or composition primitive is introduced.

### 6.2 Debounce Interaction

Auto-version fires per tree-write event. It does not itself debounce. Controlling version creation frequency is the responsibility of whatever upstream mechanism produces the tree writes.

**File watcher debounce.** When a file watcher (e.g., DOMAIN-LOCAL-FILES.md §6) produces tree writes, the watcher's own debounce window controls how many tree writes a burst of filesystem events produces. If the watcher coalesces a 2-second burst of saves into one tree write, auto-version creates one version. If the watcher produces one write per save, auto-version creates one version per save.

**Rate limiting.** Implementations concerned about version DAG growth under high write throughput MAY add a rate limiter at the tree write layer, at the auto-version consumer layer, or at a higher-level batching handler (see §6.5 for the higher-layer transactional pattern). This is an operational concern, not part of the auto-version contract.

**Users wanting coarse checkpoints** should use manual `revision/commit` rather than auto-version. Auto-version's contract is per-write; coarse commits are the explicit-commit path. The two modes do not blend — enabling `auto_version: true` commits the prefix to CRDT-style per-write entries regardless of whether callers also issue manual commits.

**`revision/commit` called while auto-version is ON.** The two operations both produce version entries with `root = current trie root, parents = [current_head]`. Under auto-version ON, the current head already reflects the latest write (because auto-version fired on it). Calling `commit` immediately after creates a redundant entry: same root as current_head (the auto-version entry), different parents (commit's has `[current_head]` where current_head IS the auto-version entry). The redundant entry is valid under CRDT but adds no information.

Implementations MUST apply a dedup check in `revision/commit`: if `current_head.data.root == freshly_computed_trie_root`, return `current_head` without creating a new entry. This mirrors the dedup in auto-version's algorithm (§6.1) and prevents trivial no-op commits under auto-version. Callers wanting a "mark this moment" entry distinct from the latest auto-version entry should add metadata via a higher layer (e.g., emit a named-checkpoint entity at a separate path) — modifying commit's entry shape to distinguish user-vs-auto commits is not part of this amendment.

### 6.3 Following another peer's versions

The revision extension does not manage cross-peer synchronization: which loop keeps a prefix current belongs to whatever keeps data current on this peer. What following and going in **are** is this extension's.

**Following `[MUST]`.** Following a prefix of another peer is `fetch` with `remote` (§4.4.6, client mode), then `fetch-entities` until every entity the fetched versions' tries name is held. **Following binds nothing in the live tree and does not move `head`.** It writes only the content store and `system/revision/{H}/remotes/{peer_id}`, where `H` is the **follower's** prefix hash and `peer_id` is the responder's (§3.1). The pointer is written after the trie it names is admitted. A version carries no location (§2.1), so a followed version is usable by any prefix of the follower.

**Going in `[MUST]`.** Going in is `merge` of the remote pointer's version into a prefix of the follower's, at a time the follower chooses (§4.4.4). `merge` admits a version that a remote pointer names, as it admits one that `head`, a branch or a tag names. **`pull` is following and going in, in one operation** (§4.4.8). **Whether a follower goes in automatically is the follower's choice:** no field of the remote's history, grant or notification may cause a merge on the follower.

**The four answers.** A follower decides its next act from `check_relationship(head, remote pointer)` (§3.4):

| `check_relationship` | what the follower has | its next act |
|---|---|---|
| `in_sync` | the same version | none |
| `behind` | the remote is newer | go in by fast-forward, when it chooses |
| `ahead` | the follower is newer | none; the remote follows the follower if it wishes |
| `diverged` | both changed | go in by three-way merge under the effective rule (§5.1), when it chooses |

At a shallow boundary the relationship may have no answer (§3.4), and the follower deepens first. A general keep-current loop cites this table and never restates it.

**The standing part (informative).** Following is triggered, not ruled. The usual trigger: B wants to follow A's `/project/` versions.

1. B creates a subscription on A at `system/revision/{H}/head` (where `{H}` is the prefix hash for A's project prefix) with delivery to B's inbox at `system/inbox/follow-a-project`.
2. A's subscription consumer fires on every head advance (emit position 8 per SYSTEM-COMPOSITION.md §2.2). Notifications land in B's inbox.
3. A standing continuation on B's inbox dispatches a `fetch` naming A (following), or a `pull` against A (`fetch`, then `fetch-entities`, then `merge`, §4.4.8), on B.

Under this composition:

- B decides what it tracks (the subscription's `pattern`) and at what granularity, and whether it goes in.
- B absorbs its own backpressure — if B is overwhelmed, it can unsubscribe, rate-limit the continuation, or drop to periodic manual fetch.
- A doesn't know or care who's watching. Subscription's bounded-fanout dissemination trees (EXTENSION-SUBSCRIPTION v3.5) handle any number of followers.
- No revision-extension knob controls the propagation rate — the subscription and continuation configs do.

**Bidirectional sync.** If A and B both want to follow each other, each peer sets up its own subscription. Each peer fetches what it doesn't have, goes in per its local choice, and advances head; two peers that merge the same pair of heads compute the same version (§7.2). Loops terminate because a head moves only when the content versions under it grow (§4.4.4, *Two heads with one root*), and re-fetching a version already in the content store is a no-op.

**One-shot sync.** For CI pipelines, manual catchup, or scheduled sync, operators call `revision/pull` or a client-mode `revision/fetch` directly. No standing subscription needed.

### 6.4 Interaction with History Extension

When both history and auto-versioning are enabled for a path, each tree write produces:

1. One history transition (per-path, with execution context).
2. One version entry (per-write, with root and parents).

History and auto-version grow at the same per-write rate. Neither supplants the other — history provides per-path detail with full execution context (capability, author, chain_id, clock); the version DAG provides content-addressed multi-path checkpoints suitable for cross-peer exchange and merge.

Prior drafts described history as "per-write detail" and the version DAG as "multi-path checkpoint," implying different granularities. Under the CRDT contract, both are per-write. The distinction is dimensional: history records the transition (what changed at a path); the version DAG records the resulting state (what the whole prefix looks like now, hash-addressable).

### 6.5 Higher-layer batch-complete pattern (informative)

Handlers that perform multi-path batch operations (merge, revert, cherry-pick, compute cascade) can signal batch completion to interested subscribers using existing primitives — a completion entity written to a convention path (e.g., `system/tree/batch-complete/{chain_id}`). Batch-aware subscribers observe the completion entity and take coarse actions; per-write consumers continue firing during the batch.

The batch-complete pattern is **additive, not substitutive**. Operating modes are effectively binary: (a) per-write CRDT auto-version ON — fine-grained DAG, every change captured, intended for collaborative editing; or (b) auto-version OFF and manual/batch commits only — coarse-grained DAG, user controls granularity. A user wanting "only batch-scoped versions with no per-write intermediates" MUST disable auto-version on the tracked prefix and rely exclusively on explicit `revision/commit` plus the batch-complete subscriber. The two granularities do not blend within a single prefix.

This pattern is NOT normative. Implementations MAY adopt a different convention or omit batch signaling entirely.

### 6.6 Deletion-marker retention (v3.1, Amendment 5)

Deletion markers in version tries are pruned when their containing versions fall out of retention under §8.6: a version beyond the peer's history bound. **No separate deletion-marker compaction operation is required or specified — retention at the version level handles deletion-marker storage growth uniformly.**

Implementations MUST NOT attempt to compact or rewrite deletion-marker entries within a retained version's trie. Tries are content-addressed; rewriting trie nodes changes the version's root hash and breaks DAG ancestry. **The only valid mechanism for removing deletion markers from storage is pruning the containing version.**

The live location index is NEVER affected by deletion-marker retention — deletion markers never appear there (per §4.4.4 Amendment 3 apply translation).

---

## 7. Transfer Protocol

### 7.1 Phases

Sync between two peers proceeds in four phases:

**Phase 1: Status Exchange.** Peers exchange version heads for prefixes of interest.

```
Peer A → Peer B: status(prefix: "project/")
Peer B → Peer A: {head: V_b, ...}
Peer A → Peer B: {head: V_a, ...}
```

**Phase 2: Relationship Check.** Each peer determines the relationship between its head and the remote's head (in_sync, ahead, behind, diverged).

**Phase 3: Transfer.** Transfer has two parts, both mediated by the revision handler:

- **Version DAG transfer.** The peer with missing versions uses `fetch` (§4.4.6) to download version entries and root trie nodes from the remote DAG. This is lightweight — version entries are two fields (root + sorted parents).
- **Entity transfer.** For integration (merge, fast-forward, checkout), the actual entities referenced by the version's trie root must be available locally. The client uses `fetch-entities` (§4.4.7) to incrementally walk the trie and retrieve missing entities, validated against the version DAG. Content MAY be fetched lazily — a peer can hold version entries (understanding DAG structure) without immediately fetching all referenced content. Content is transferred when needed for integration or application access. No content handler dependency — the revision handler mediates all transfer.

**Phase 4: Integration.** Fast-forward updates the head pointer. Diverged states invoke the merge operation. Auto-versioning configurations may trigger push of the merge result.

### 7.2 Convergence

The version DAG provides convergence guarantees that subscriptions alone cannot:

- **Content-addressed versions**: if both peers have the same version hash, they're converged. No further sync needed.
- **Ancestor detection**: if the received version is at or behind the local head (§3.4), it's already integrated. No action needed.
- **Merge creates a descendant**: the merge version has both divergent versions as parents. The next sync sees a fast-forward opportunity and converges.

**Non-concurrent case.** When only one side has new changes, sync converges in a single round: the behind peer fast-forwards.

**Concurrent merges converge in O(1).** With structural version entries (root + sorted parents), concurrent merges of the same inputs produce the exact same version entry hash. The second-order divergence that previously required an additional merge round does not occur:

```
1. A commits V_a (parent V0). B commits V_b (parent V0).
2. Both peers follow each other via the §6.3 composition and exchange concurrently.
3. A merges → V_m = {root: trie_merged, parents: sorted([V_a, V_b])}
4. B merges → V_m = {root: trie_merged, parents: sorted([V_a, V_b])}
5. V_m is the same entity on both peers (same hash). check_relationship returns in_sync.
6. Converged. No additional round needed.
```

This works because the version entry contains only deterministic content: the trie root hash (deterministic merge of the same inputs) and sorted parent hashes. No author, timestamp, or message fields differ between peers.

**Conditions `[MUST]`.** Two peers that merge the same pair of heads compute the same version when:
- **(a)** both hold the two heads and their ancestry down to the merge base (§3.3);
- **(b)** the merge base is chosen as §3.3 says, a virtual base on a criss-cross;
- **(c)** the effective rule for every path is the same at both. A rule record in the merge base makes it so by construction (§5.1 step 0, which leaves no path to peer-local config); a per-call value does not, and neither does a peer-local config deciding a path of a prefix that binds no rule record and that other peers merge;
- **(d)** `merge_order` is `deterministic` (§2.4, the default);
- **(e)** every strategy that decides a path is a deterministic function of `(base, local, remote)` under that order. `three-way`, `keep-both`, `manual`, `source-wins` and `target-wins` under `deterministic`, and every `deletion_resolution` value, are. A handler is only if it is written so;
- **(f)** the merge is one act and records one version (§4.4.4);
- **(g)** no choice at a path reads a version hash (§3.3; §4.4.4, *The order at a path*).

Where one of these fails, two peers may compute two versions. The next exchange then sees them diverged, and the guarantee below does not hold for that pair.

**Convergence is guaranteed**, under those conditions, because:
1. Structural entries eliminate second-order divergence — same merge inputs produce the same version hash
2. Each merge round produces a version that is a descendant of all input versions
3. For one pair of heads, the number of distinct heads across the cluster is monotonically non-increasing; heads with one root settle by §4.4.4's *Two heads with one root*
4. Content addressing provides O(1) convergence detection (`check_relationship` compares hashes)

**Three or more peers.** Under (a)–(g), two concurrent writes at one path resolve to one entity wherever, and in whatever order, they meet: `low` at the path, and `high` beside it under `keep-both`. A merge's result reads only the entities in the DAG under its two heads and the prefix's rule, never a hash a merge minted. **Not claimed:** that every order of merging one set of writes reaches one root. Three-way merge is not associative, so a peer that met the same writes through different pairs of heads can still decide a path differently.

**What a pairwise merge costs.** A merge reads what each head *binds* at a path as what was *written* there. So under `keep-both` a criss-cross can make a new copy at a path nobody edited concurrently, and a copy a side deleted after its merge can come back. Under `manual`, a person's newest save can leave both the path and the open conflict entity, and a peer that does not write can lose every conflict entity it holds. **The save stays in every peer's history.** Every such result resolves alike at every peer, so none of them holds the mesh apart. **Not claimed:** that a peer following under `manual` shows a person every save that no other save descends from.

**Asymmetric strategy caveat.** When asymmetric merge strategies (`source-wins`, `target-wins`) are used with `caller-perspective` ordering, different peers may produce different merge results (different trie roots). This is the one case where structural entries do not eliminate divergence. Use `deterministic` merge ordering (§4.4.4) for full convergence in p2p topologies with asymmetric strategies.

### 7.3 Cross-Prefix Import

Version entries are location-independent — the same version entry can be used at any prefix. To import content from one prefix into a different location (analogous to cloning a git repository to a new path):

1. Retrieve the version's trie root from the content store
2. Use tree merge with `source_prefix` / `target_prefix` to place the content at the new location (tree merge is additive — it does not delete existing content at the target)
3. Set the head pointer at the new prefix to the imported version hash — the version entry is shared, only the head pointer path differs
4. Subsequent commits at the new prefix share the DAG with the original

This is the git model: the commit hash does not include the working directory path. The same version entry, the same DAG, different mount points.

---

## 8. Operational Notes

### 8.1 Concurrent Commits

Version-creating operations (commit, merge, cherry-pick, revert, auto-version) that run concurrently against the same prefix contend on `system/revision/{H}/head`. Implementations MUST use one of the mechanisms specified in §6.1 "Contention handling" (CAS+retry, single-writer serialization per prefix, or equivalent) to satisfy the no-orphan invariant: every version entry created MUST remain reachable by parent-pointer traversal from some head pointer.

Implementations that allow concurrent head advances to overwrite each other — orphaning the losing writer's version entry — are non-conformant.

The version hash disambiguates concurrent lineage: even after CAS retry, the retrying writer creates a version entry with the newly-advanced head as parent, so both operations' work lands in the DAG. Implementations MAY surface CAS retries in observability but are not required to.

### 8.2 Nested Prefixes

If `project/` is versioned and `project/frontend/` is independently versioned, their version DAGs are independent. A commit to `project/frontend/` does NOT automatically create a version for `project/`. The parent prefix's trie is only captured when someone explicitly commits at `project/`.

This is the expected behavior — different prefixes represent different versioning granularity. A change under a child prefix makes the parent's trie stale, but staleness is resolved at commit time (the next commit to `project/` captures the current tree state, including any changes under `project/frontend/`).

### 8.3 Detached HEAD

Checking out a specific version (not a branch) results in a detached HEAD — `system/revision/{H}/active-branch` has no value, and the head points to the checked-out version. Subsequent commits create versions that no branch tracks.

The revision handler SHOULD warn (but MUST NOT refuse) when committing in a detached HEAD state. Implementations MAY automatically create a branch from a detached HEAD commit to prevent orphaned versions.

### 8.4 Resolve Without Commit

The resolve operation (§4.4.5) modifies the tree (places the resolved entity, removes the conflict entry) but does NOT create a new version. Resolved-but-uncommitted state is working copy — it is not captured in the version DAG until a commit. If the peer crashes after resolving but before committing, the resolved entities are in the tree but no version records the resolution.

### 8.5 LWW and Clock Skew

The `lww` (last-write-wins) merge strategy compares timestamps from metadata entities in the trie (if the application convention includes them) or timestamps from the entity data itself (if the conflicting entities have timestamp fields). With structural version entries, timestamps are no longer in the version entry. When no timestamp is available, LWW falls through to the next cascade step. Deployments that configure LWW should ensure their entities or tree conventions include comparable timestamps. For multi-peer scenarios where ordering matters, applications should use a domain-specific merge handler with logical clocks or vector clocks rather than relying on `lww`.

### 8.6 Version Retention

**A retained version is retained whole `[MUST]`.** The *closure* of a version is the version entry, the trie root it names, every trie node reachable from that root, every entity a trie bucket names, and every entity reached from any of those through a value its type declares as `system/hash`, at any depth of the type: a field, an element of an `array_of`, a value of a `map_of`, or a field of a nested structure. This applies recursively. It includes a file's blob and a blob's chunks. **The version entry's own `parents` are not followed**: ancestry decides which versions are retained, and closure decides what retaining one means. A peer MUST NOT collect any member of the closure of a version it retains. A member it does not hold is not recoverable, and a host reports a version naming one as **not recoverable**, never as kept.

**A member whose type the peer cannot resolve is not a member that names nothing.** A peer that cannot read a closure member's type cannot compute what it references, and MUST NOT collect on that basis what the member might name. In practice this suspends collection under that version until the type resolves; a host that collects says so when it is suspended.

**Which versions are retained.** Every version named by a head, branch, tag or remote pointer (§3.1) is retained. Its ancestors, reached through `parents`, are retained unless the peer **bounds its history**. A peer MAY cease retaining ancestors beyond a bound it chooses. The oldest version it keeps is then a **shallow boundary**, exactly as after a `fetch` with `depth` (§4.4.6), and the merge base (§3.3) is never guessed across it. A bound:

- **cuts by ancestry only.** It never removes a member of a retained version's closure, and a member shared with a retained version is retained however old the version that introduced it;
- **never rewrites a version and never moves a pointer.** Changing an entry's `parents` changes its hash and every descendant's (§2.1). A bound is a retention floor, not a truncation instruction (cf. `EXTENSION-HISTORY` §3.3);
- **never cuts a merge base.** For every remote pointer this prefix holds, the merge base of the head with that pointer, and every version from it to the head, is retained, so a counterpart this peer merges with finds the same base and computes the same merge. §4.4.4's deletion-marker test reads the target version's own trie, where markers carry forward (§6.1), so it needs nothing older than the merge base;
- **defaults to none.** With no bound, every ancestor of every pointer is retained.

Versions reachable from no pointer, such as a deleted branch's tip or a superseded merge attempt, MAY be collected together with every closure member no retained version shares. Storage pressure is otherwise addressed by shallow sync (§4.4.6) and by the bound above. How a peer chooses and configures a bound is outside this extension.

### 8.7 Versioning Scope in Multi-Peer Environments

#### 8.7.1 The Universal Namespace

The entity tree is a universal namespace: `/{peer_id}/{path}`. A peer's tree contains its own namespace (where it has authority) and local copies of other peers' namespaces (acquired through sync, subscription, or direct fetch).

Versioning applies to prefixes within this namespace. The choice of prefix determines the merge characteristics and operational complexity.

#### 8.7.2 Recommended Versioning Scopes

| Scope | Prefix example | Characteristics |
|-------|---------------|----------------|
| Own namespace | `/{self}/` | Local authority. Linear history unless collaborating. |
| Single foreign namespace | `/{peerD}/` | Tracks local view of one peer's data. May aggregate from multiple sources. |
| Domain subtree | `/{self}/project/` | Focused versioning for a specific concern. |
| Full tree | `"/"` | Captures entire tree state. Requires `system/revision/*` exclude. |

**Per-peer-namespace versioning is the recommended default.** Each peer namespace has its own version DAG. Version metadata is naturally scoped — the head pointer for `/{peerD}/` lives at `/{self}/system/revision/{H}/head` (where `{H}` is the hash of the prefix `/{peerD}/`), outside the versioned prefix.

**Full-tree versioning** is appropriate for milestone snapshots (explicit commits at known-good states) but not recommended for continuous auto-versioning due to reentrancy risk (§6.1 exclude requirement) and cross-namespace merge complexity.

Note: with the trie snapshot format (EXTENSION-TREE.md §3), snapshot creation cost is O(changed_paths * depth) regardless of prefix size. The cost concern that previously applied to large prefixes is resolved. The scope guidance now focuses on merge semantics, not snapshot size.

#### 8.7.3 Independent DAG Merges

When a peer acquires versioned data about a namespace from two sources with independent version histories (no common ancestor), the first merge produces conflicts on every differing path. This is a one-time cost — the merge version permanently grafts the two DAGs together, providing a common ancestor for all subsequent syncs.

Strategies to reduce the graft cost:

- **CRDT merge strategies** (union merge, LWW) for the no-ancestor case.
- **Syncing from the authoritative source first.** If all peers sync from the namespace owner, subsequent cross-peer syncs share a common ancestor.

#### 8.7.4 Raw State Transfer (No Versioning)

Use the tree extension's `extract` and `merge` operations directly for bulk state transfer without version tracking. Appropriate for initial population before establishing version-tracked sync.

---

## 9. Capability Model

### 9.1 Version Handler Capability

Version operations require a grant covering `system/revision` with the requested operation:

```
{handlers: {include: ["system/revision"]}, operations: {include: ["commit", "log", "status"]}}
```

### 9.2 Prefix Scoping

Commit, log, and status operations access tree state at the requested prefix. The caller needs read capability for the prefix (for log/status) or write capability (for commit, merge, resolve).

**A history is readable only to a principal whose `get` of the history's prefix passes `check_caller_path` `[MUST]` (3.17).** A version entity is metadata about the whole prefix: its time, its parents, and a root over every path. So a principal with `get` only under a subtree would otherwise learn that a commit touching only paths it cannot read happened. A principal with `get` under a subtree reads that subtree's states through a history anchored there.

- **The refusal is `403 capability_denied`, decided by the caller's capability alone, before anything is read.** It is the same answer whether or not the history exists, so it discloses nothing.
- **It gates every operation that reads a history's references or walks from them**: `log`, `fetch`, `fetch-diff`, `diff`, `find-ancestor`, `status`, and `branch` and `tag` `list`, which disclose version hashes.
- **Within an admitted history, `diff` and `status` answer per path `[MUST]`.** A version's binding at `{prefix}/x` is readable to a principal exactly when a `get` of `{prefix}/x` by that principal passes `check_caller_path` now. A path the caller cannot `get` does not appear in `added`, `removed`, `changed` or `unchanged`. A capability for this handler's own operations decides whether an operation may be dispatched; it never makes a byte readable.

These are instances of the core rule that a hash the request names is authority to nothing (ENTITY-CORE-PROTOCOL.md §6.8).

### 9.3 View Tree Versioning

The revision extension operates on view trees (tree extension §8). A peer syncing with a remote only sees paths their capability allows. Snapshots, diffs, and merges are computed on the view tree — out-of-scope paths are invisible.

This provides natural sync boundaries:
- Grant Peer B capability for `project/docs/*` → B only syncs docs, not source code
- Grant Peer C capability for `config/public/*` → C only syncs public config, not secrets

### 9.4 Cross-Peer Authorization

Fetch, pull, and push operations require:
1. Local revision handler capability
2. Remote connection capability (from the connection/capability exchange)
3. Remote tree read/write capability (validated by the remote peer)

**The handler's outbound reach `[MUST]`.** The revision handler's own grant declares an outbound entry for `system/revision` `fetch` and `fetch-entities` with `peers: ["*"]`. A pull's remote is its caller's argument and cannot be named when the handler is registered. This widens nothing: the caller's `pull` (or client-mode `fetch`) is checked here before any outbound act (§4.4.6); the remote judges the fetch under what **it** granted this peer, through the session credential, never the local caller's capability, which authorizes nothing there; and what lands is admitted under the caller's capability (§9.5). A peer's owner who wants a narrower reach narrows the stored grant.

### 9.5 Write Authorization

Revision operations produce tree writes in two authorization modes. Writes to the caller's data namespace use the caller's capability. Writes to revision metadata paths use the handler's own grant.

| Operation | Write target | Authorization | Capability recorded |
|-----------|-------------|---------------|-------------------|
| commit (version entry) | content store | Handler grant | Handler grant |
| commit (head pointer) | `system/revision/{H}/head` | Handler grant | Handler grant |
| merge (bindings) | `{prefix}/{path}` per binding | Caller capability | Caller capability |
| merge (head pointer) | `system/revision/{H}/head` | Handler grant | Handler grant |
| merge (conflicts) | `system/revision/{H}/conflicts/{path}` | Handler grant | Handler grant |
| checkout (bindings) | `{prefix}/{path}` per restored binding | Caller capability | Caller capability |
| checkout (head pointer) | `system/revision/{H}/head` | Handler grant | Handler grant |
| branch | `system/revision/{H}/branches/{name}` | Handler grant | Handler grant |
| tag | `system/revision/{H}/tags/{name}` | Handler grant | Handler grant |
| fetch, client mode, and pull (remote pointer) | `system/revision/{H}/remotes/{peer_id}` | Handler grant, after the caller's `pull` authority is checked | Handler grant |
| push (remote pointer) | `system/revision/{H}/remotes/{peer_id}` | Handler grant | Handler grant |
| merge, pull, cherry-pick, revert (`applying` record) | `system/revision/{H}/applying` | Handler grant | Handler grant |
| config (prefix config) | `system/revision/{H}/config` | Handler grant | Handler grant |
| config (tracking config) | `system/tree/tracking-config/{name}` | Handler grant | Handler grant |
| resolve | `system/revision/{H}/conflicts/{path}` | Handler grant | Handler grant |
| cherry-pick (bindings) | `{prefix}/{path}` per applied binding | Caller capability | Caller capability |
| revert (bindings) | `{prefix}/{path}` per reverted binding | Caller capability | Caller capability |

**Caller-authorized writes** (binding writes to data namespace): The handler MUST verify the caller's capability covers each write path, with the handler's serve bound as the ceiling, using `check_caller_path("put", path, capability, ctx.serve_bound, "system/tree", local_peer_id)` (ENTITY-CORE-PROTOCOL.md §6.3). If any path is denied, the entire operation MUST fail — no partial writes (§4.4).

**Handler-authorized writes** (revision metadata at `system/revision/*`): The handler's own grant covers its managed namespace. These writes cannot fail authorization — the handler grant is issued at registration with scope covering `system/revision/*` and `system/tree/tracking-config/*`. **The handler's own grant never authorizes a binding write.**

**An operation that serves nobody binds nothing `[MUST]`.** A revision operation that serves no principal and is not the peer's own act has no authority for its binding writes: it refuses `403 capability_denied` before its first write, and binds nothing. A trigger that lost its principal (a timer, a notification, a continuation) is not a writer. A sub-dispatch carries its operation's principal: a `pull` made for a caller dispatches its `fetch` as that caller, and the peer's own `pull` as the peer's own act. Completing an unfinished transcription is an access under the capability its record keeps (§4.4.4), never an operation that serves nobody.

**Serve bound (`max_scope`).** Caller-authorized binding reads and writes reach wherever the caller directs, beyond the handler's own grant, so the revision handler's manifest MUST declare `max_scope` (ENTITY-CORE-PROTOCOL.md §3.7): `[{handlers: {include: ["system/tree"]}, resources: {include: ["/*/*"]}, operations: {include: ["get", "put"]}}]`. The own grant stays narrow. The bound only narrows and never authorizes: the caller's capability must also cover each path (ENTITY-CORE-PROTOCOL.md §6.8 row 1).

See ENTITY-CORE-PROTOCOL.md §6.8 for the general write authorization model. See EXTENSION-TREE.md §11 for the tree handler's equivalent documentation.

---

## 10. External System Bridge

### 10.1 Git Mapping

The entity version model maps directly to Git's data model:

| Entity Concept | Git Equivalent |
|---------------|----------------|
| `system/revision/entry` | Git commit |
| `system/tree/snapshot` | Git tree (flattened) |
| Entity in content store | Git blob |
| Version parents | Commit parents |
| `system/revision/{H}/head` | Git ref (branch) |
| Version hash | Commit SHA |

**Import from Git:**
1. Walk Git commit DAG
2. For each commit: flatten the Git tree into path → hash bindings → trie root
3. Create version entity with trie root hash, sorted parents (mapped)
4. Store author, timestamp, message as metadata entities at application convention paths (e.g., `.meta/{version_hash}/{peer_id}/`)
5. Store in entity content store

**Export to Git:**
1. Walk entity version DAG
2. For each version: expand trie root bindings into Git tree objects (reconstruct hierarchy)
3. Read metadata from trie content (application convention) for author, timestamp, message
4. Create Git commit with tree, parents (mapped), author, timestamp, message
5. Push to Git repository

The translation is mechanical. The git commit tree hash maps to `root`. Author, timestamp, message are tree content (application convention), not version entry fields. Entity types (typed payloads) vs Git blobs (raw bytes) is the encoding question — the bridge handler decides how to serialize/deserialize entity data.

### 10.2 Bridge Handler Pattern

*This section sketches a bridge; it is not the bridge specification. A Git bridge would land as
`EXTENSION-BRIDGE-GIT.md` **(planned — not yet authored)**, and the seven questions such a
specification answers — authority assignment, capability translation in both directions, namespace
convention, sync-state visibility, cache invalidation, hash-identity translation, egress idempotency
— are in `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md`. **The `app/bridge/` prefix used below is this
sketch's own and is NOT settled**: `bridge/` is the reserved prefix for external system connections
per `GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.1, and the corpus's other bridge references spell
`system/bridge/`. The first bridge specification authored decides it.*

A Git bridge handler at `app/bridge/git` could provide:

| Operation | Description |
|-----------|-------------|
| `import` | Import Git repository into entity tree |
| `export` | Export entity version history to Git |
| `sync` | Bidirectional sync with a Git remote |

The bridge handler uses the revision extension's version DAG and the tree extension's snapshots. It translates between Git's hierarchical tree objects and entity's flat snapshot bindings.

---

## 11. Conformance

### 11.1 Conformance Levels

**Full conformance** requires all core operations (§4.2) and all convenience operations (§4.2).

**Core conformance** requires all core operations only. Implementations at core conformance level SHOULD document which convenience operations they provide through alternative interfaces.

The revision handler interface MUST declare which conformance level is implemented.

### 11.2 Core Requirements

| Requirement | Level |
|-------------|-------|
| Store version entities in content store | MUST |
| Store version heads at `system/revision/{H}/head` (hash-addressed, §3.1) | MUST |
| Version entries contain `root` and `parents` only | MUST |
| `parents` array sorted by hash value (lexicographic binary comparison) | MUST |
| Support core operations: `commit`, `log`, `status`, `merge`, `resolve`, `fetch`, `fetch-entities` | MUST |
| Implement three-way merge as default strategy | MUST |
| Support type-aware merge cascade (§5.1) | MUST |
| Support both `merge_order` modes (`caller-perspective` and `deterministic`) | MUST |
| Support per-path merge configuration | SHOULD |
| Support per-type merge configuration | SHOULD |
| Support custom merge handler delegation | SHOULD |
| Compute prefix hash via `content_hash("system/tree/path", absolute_prefix)` | MUST |
| Resolve prefix to absolute via standard path resolution (ENTITY-CORE-PROTOCOL.md §5.4) in all operations | MUST |
| Two heads with one root go in by the content versions under them (§4.4.4) | MUST |
| Store conflicts at `system/revision/{H}/conflicts/` (side-channel, not at original path) | MUST |
| The `local` side remains at the path during conflict, and the conflict names `caller_side` (§2.2) | MUST |
| Support `exclude` patterns in version configuration | SHOULD |
| Structural reentrancy exclusion via `exclude` config when auto_version enabled | MUST |
| Every required subtree of the local namespace the prefix encompasses (`/{local}/system/revision/`, `…/system/tree/root/`, `…/system/tree/tracking-config/`, `…/system/history/`, `…/system/clock/`) is covered, read in the prefix's frame by the runtime's own matcher (§6.1) | MUST |
| Reject at config-write time any `auto_version: true` config missing the required excludes | MUST |
| Tracking-config coordination (create/enable when auto_version on; remove/disable when off) | MUST |
| Error from auto-version emit consumer when tracking-config is absent or disabled | MUST |
| Contention handling via CAS+retry unbounded, single-writer serialization per prefix, or equivalent | MUST |
| Support auto-versioning | MAY |
| Auto-version registered at SYSTEM-COMPOSITION.md §2.2 position 7 (not ≤ 6, not same as subscription) | MUST |
| A transcription (merge, pull, cherry-pick, revert) is one act and records one version: conditional binds with auto-version suppressed for its prefix, head last; an unfinished one is completed or rolled back from its record before the prefix is served (§4.4.4) | MUST |
| The merge base is the one maximal common ancestor, or on a criss-cross the virtual base, whose inner merges decide nothing; no merge across a deciding shallow boundary (§3.3) | MUST |
| No choice a merge makes at a path reads a version hash: under `deterministic` the order at a path is by content hash (§4.4.4) | MUST |
| A version is placed by the content versions under it: the relationship and `pull`'s start (§3.4) | MUST |
| `fetch`'s `since` excludes each member and its ancestors; a version listed in `frontier` is returned even when behind `since` (§4.4.6) | MUST |
| A transcription's check and binding at a path are one step (§4.4.4 invariant (2)) | MUST |
| The merge base's rule record decides step 0, and a record never names a handler (§2.3a, §5.1) | MUST |
| Following binds nothing; the remote pointer is written only on evidence the remote holds the version (§3.1, §6.3) | MUST |
| `fetch` client mode, authorized as `pull` (§4.4.6) | MUST |
| `pull` reads every page, starts from the content versions under its remote pointer, deepens once per boundary, and answers its remote leg's failures as §4.4.8's table says | MUST |
| Accept per-call `strategy`, `deletion_resolution`, `keep_both_fields`, `keep_both_order` and `keep_both_order_beside` on `pull` and `merge`, validated at call time | MUST |
| A config `delete` names its prefix (§4.4.17) | MUST |
| A configured prefix versions in whatever namespace it names (§6.1) | MUST |
| Default `merge_order` is `"deterministic"` | MUST |
| Custom merge handlers commutative OR restricted to `merge_order: "deterministic"` | MUST |
| Support `dry_run` on merge | SHOULD |
| Support `depth` parameter on fetch | SHOULD |
| Validate `fetch-entities` hashes against version trie | MUST |
| The closure of every retained version (§8.6) is not collected | MUST |
| A history bound cuts by ancestry only — never a retained version's closure, never a version, never a pointer, never a merge base (§8.6) | MUST |
| Tags are immutable — create MUST fail if tag already exists | MUST |
| Warn about detached HEAD on commit | MAY |

**Cascade degradation.** Implementations that do not support per-path or per-type merge configuration (steps 1-2 of §5.1) degrade gracefully: the cascade falls through to the default three-way merge (step 3) and conflict entity creation (step 4) for all conflicts. All merge strategies — including `keep-both`, `source-wins`, `target-wins`, `lww`, and `manual` — remain available via the per-call `strategy` and `deletion_resolution` fields on `system/revision/merge-params` and `pull-params` (§4.4.4, §4.4.8), which take precedence over the cascade. Implementations MUST accept both per-call fields regardless of which cascade steps they support. Step 0 (§5.1) is not a cascade step an implementation may skip. Implementations that skip cascade steps SHOULD document which steps are not supported.

### 11.2a Cross-implementation conformance requirements

**Each requirement is two implementations, wire-observable, unless it says otherwise.** These are the requirements a check set must satisfy; the check set itself is its author's (`GUIDE-EXTENSION-DEVELOPMENT` §7). A row marked *in process* is driven in each implementation's own suite, with the mutation it guards executed, and is reported beside a wire result, never counted as a wire pass (`GUIDE-CONFORMANCE` §5.2b.1).

| id | requirement |
|---|---|
| `REV-FIRST-SYNC` | `pull` into a prefix with no head fast-forwards from the empty trie: head equals the remote's version, the live tree binds its paths, no error |
| `REV-THREE-WAY-FIELDS` | one pair of diverged versions, differing in different fields of one entity: one version hash at each implementation, no conflict entity. **Removal arm:** local removes `a`, remote edits `b`: one hash, no `a`. **Null arm:** local binds `a` to null, remote removes `a`: a conflict. **Type arm:** one side also changes the type: a conflict |
| `REV-FOLLOW-BINDS-NOTHING` | `fetch` with `remote`: the remote pointer names the remote's head; the live tree and `head` are unchanged; a later `merge` of the pointer's version succeeds |
| `REV-DELETE-TRAVELS` | A deletes a path and commits; B follows and goes in: the path is unbound at B. Control: `fetch-diff` + `tree:merge` leaves it bound |
| `REV-CRISS-CROSS` | a DAG with two maximal common ancestors: the same pair of heads merged at each implementation gives one version hash; `find-ancestor` returns one hash at both, the virtual base's name (§3.3, §4.4.10) |
| `REV-SHALLOW-REFUSES` | a follower fetched to depth 1 merges a diverged head: bare `merge` answers `409 shallow_history`; `pull` deepens and gives the version an unbounded peer gives |
| `REV-SHALLOW-COMMON-1` | heads `a → {B, P}`, `b → {B, Q}`, `B → Y1 → (not held) → z`, `P → z`, `Q → z`, built so `z` sorts before `B`: `find-ancestor` and `merge` answer `409 shallow_history`, `version` = `Y1`. Control: `Y1`'s parent held → base `B`. Second control: a boundary below `B` only → base `B`, the merge completes |
| `REV-SHALLOW-RELATION-1` | a follower two versions behind fetches at depth 1 and `merge`s the remote pointer: `409 shallow_history`, `version` the boundary; `status` answers `200`. Control: full depth → `fast_forward` |
| `REV-SHALLOW-RELATION-2` | a follower whose head descends from the remote pointer, its history below the pointer not held: `merge` answers `already_ahead` |
| `REV-SHALLOW-RELATION-3` | two diverged heads over a common `X` whose parent is not held, `X` the only held maximal common ancestor: `merge` merges with base `X`. Control: a boundary only one walk reaches → `409` naming it |
| `REV-SHALLOW-DEEPEN-2` | a remote that serves the deepen page: base found, the merge completes. A remote that serves it without the boundary's parents: `502 incomplete_walk`, `declared_by` the boundary |
| `REV-FETCH-BUDGET-1` | a history larger than one frame, fetched with no `depth`: the first page fits, `has_more` is true, and repeating with `frontier` returns the rest with nothing twice. **The history has merges**, so a breadth-first cut that returns an ancestor before an unreturned descendant shows a repeat (§4.4.6's order) |
| `REV-FETCH-SINCE-MERGE` | a history with a merge whose second parent descends from `since`'s ancestor returns none of `since`'s ancestors |
| `REV-PULL-PAGES` | a history longer than one page pulls to the same head as a short one |
| `REV-PULL-SINCE-POINTER` | A and B both edit and each pulls the other once; A edits again; B pulls A with no `since`: B's `since` is the content versions under the head it last took from A, and A's `fetch` returns only the versions after it. Control: B passes its own head, and the walk returns the whole history to the bound |
| `REV-PULL-UNREACHABLE` | an unreachable remote: §6.12's or §4.7's code, as itself; a remote whose every transport profile refuses: `503 service_unavailable` |
| `REV-PULL-REFUSED` | the remote refuses `fetch` `403 capability_denied`: `502 remote_refused`, `remote_status` 403, `remote_code` `capability_denied`; nothing bound |
| `REV-PULL-WITHHELD` | the remote answers `fetch-entities` with a declared node `missing`: `502 incomplete_walk` with `missing_hash` and `declared_by`; nothing bound. Control: the remote serves everything, and the pull merges |
| `REV-PULL-DEEPEN-404` | a remote whose served version declares a parent it then answers `404` for: `502 incomplete_walk`, `missing_hash` that parent |
| `REV-PULL-OWN-GATE` | a follower whose owner narrowed its stored REVISION grant to name no peers: `403 capability_denied` before any dial; the remote sees no request |
| `REV-PULL-OPEN-ONLY-FIRST` | *Retired in 3.19.* The open-only option and `no_open_connection` left the core at `ENTITY-CORE-PROTOCOL` 0.8.4.15. A peer may keep the option as a local mode of its own dispatcher; no row checks it |
| `REV-PUSH-POINTER-1` | a `push` to a remote that refuses or does not answer: no pointer written, no `pushed`. Control: a `fetch` from the same remote writes the pointer |
| `REV-RULE-FROM-BASE` | two peers with different peer-local merge configs merge one pair of heads whose base binds a `.merge-rule` deciding the conflicting path: one version hash. **Arm 2:** a conflicting path no entry matches: the default three-way at both. **Arm 3:** another type at `.merge-rule`, and the same at `notes/.merge-rule`: neither is a rule. Control: no record gives two hashes |
| `REV-RULE-NAMES-NO-HANDLER` ⛔ | the base's rule record names a handler the follower has installed and configured: the handler receives no `merge-request`, and the result equals the one with that entry removed, at both peers |
| `REV-RULE-CHANGES-AT-BASE` | A changes `.merge-rule` after the base: the first merge reads the old rule at both peers; the next, whose base carries the change, the new one |
| `REV-RULE-MARKER-1` | a merge base binding a deletion marker at `.merge-rule`: step 0 skipped, no `409` |
| `REV-RULE-ORDER-FROM-BASE` | the base's `.merge-rule` carries `keep-both`, `keep_both_order` and `keep_both_order_beside`, no per-call fields; a collision on `content`: both peers put the later declared side at the path, one version hash |
| `REV-THREE-PEERS-CONVERGE` | three peers, each editing and following both others in an arbitrary order, going in on every follow: after the edits stop and every peer has followed every other twice, one head. A set that drives it states which orders it drew, which paths conflicted, and that no handler strategy was exercised |
| `REV-SAME-ROOT-ONE-CROSS-LINK` | two peers with content heads `a`, `b`, one root, neither descending: a merge each way leaves both heads at `{root, sorted[a, b]}`, one hash; the next merge each way answers `in_sync` |
| `REV-SAME-ROOT-STALE` | a head that is a cross-link of `a` and `b0`, where `b0` is an ancestor of `b`, merged with `b`: head is `{root, sorted[a, b]}`, and no version names `b0` beside `b`. **The deterministic row for a cross-link of the two heads**: it builds that mutation's state directly |
| `REV-SAME-ROOT-KEEPS-LINEAGE` | after either merge above, `a` and `b` are both ancestors of head at both peers (red when head moves to the higher of the two) |
| `REV-MUTUAL-FOLLOW-SETTLES` | two mutual standing follows on one auto-versioned prefix under a burst on both sides: after the last write both heads stop changing, are one hash, and the versions minted after the last write are bounded by the content versions the burst wrote. A race-driven row: a set reports it as the rounds run and the red rate under its mutation, never one run |
| `REV-SAME-ROOT-RING` | three members in a chain, each holding a content head of one root: every member ends at one head, with all three content versions under it |
| `REV-CONFIG-ROUNDTRIP` | *one peer.* `config` `set` then `delete` by `prefix`: 200, the config unbound, a second delete `404 config/not-found`, the tracking config removed when auto-version was on |
| `REV-PREFIX-FORM` | *one peer.* A config written peer-relative and one written absolute for the same prefix produce one `{H}`, and an in-prefix write versions under it |
| `REV-REMOTE-PREFIX-AS-GIVEN` | a client-mode `fetch` (or `pull`) with no `remote_prefix`: given `prefix` peer-relative `p/`, the remote pointer names the head of the remote's own `/{remote}/p/`; given `prefix` absolute `/{D}/p/`, it names the remote's head of `/{D}/p/`. **Mutation:** the caller resolves `prefix` before sending (the first case reads the remote's copy of the caller's `/{caller}/p/`) |
| `REV-FOREIGN-PREFIX-FIRES` | a config on `/{other}/data/`; a write sync delivers under it produces a version at the tracking peer's own head |
| `REV-REQEXCL-UNIVERSAL` | *one peer.* Prefix `/` with `exclude: ["system/*"]` and `auto_version: true`: `400 config/missing-required-exclude`; with `["{local}/system/*"]`: accepted, and a `put` at `/{local}/system/history/x` advances no head |
| `REV-REQEXCL-PREFIX-FRAME` | *one peer.* Prefix `system/` with the five excludes in its frame (`revision/*` …): accepted; the same written root-framed: refused |
| `REV-REQEXCL-INSIDE` | *one peer.* Prefix `system/history/sub/` without `*`: refused; with `["*"]`: accepted |
| `REV-REQEXCL-FOREIGN` | *one peer.* Prefix `/{other}/` with no exclude: accepted |
| `REV-PULL-PER-CALL-RULE` | with a match-all `merge-config` of `deletion_resolution: preserve-on-conflict`, a `pull` carrying `deletion-wins` resolves a delete-against-edit as a delete; the next `pull` without it keeps the edit |
| `REV-PER-CALL-OUTRANKS-PATH` | *one peer.* A `path` config on `*.md` with `strategy: manual`; a `merge` carrying `strategy: three-way` merges a non-conflicting `.md` change cleanly |
| `REV-PER-CALL-REJECTS` | *one peer.* `pull` or `merge` with `deletion_resolution: keep-both`: `400 invalid_strategy`, no head moved |
| `REV-COMMIT-MARKS-DELETE` | *one peer, both roads.* Unbind a tracked path and `commit`: the new version binds it to the deletion marker; the same under `auto_version` |
| `REV-KEEP-BOTH-ORDER` | *one peer.* Two records colliding on `content`, the later `modified_at` on the side the hash order ranks second: `keep_both_order: "modified_at"` binds the later one at the path; without it, the hash order's |
| `REV-KEEP-BOTH-ORDER-BESIDE` | *one peer.* Declarations under `.d/{entry_hex}/` beside each side's entry: `keep_both_order_beside: ".d/"` puts the later at the path, per call and from the base's `.merge-rule`; without it, the hash order; two declarations: the smallest key's value; `"../x/"`: read as absent |
| `REV-KEEP-BOTH-THREE-WAY-FIRST` | *one peer.* Equal `content`, different fields changed, `keep_both_fields: ["content"]`: one merged record, no kept copy |
| `REV-KEEP-BOTH-NAME` | *one peer.* `notes.txt` → `notes.keep-both-{hex8}.txt`; `.profile` → `.profile.keep-both-{hex8}`; `Makefile` → `Makefile.keep-both-{hex8}`; at a SHA-256 and a SHA-384 peer, entities whose digests begin `3fa9c0d2` both name the copy `….keep-both-3fa9c0d2…` |
| `REV-KEEP-BOTH-CONVERGES` | two peers each merging the other's pre-merge head under the same fields, per call and beside: one version hash |
| `REV-CONFLICT-CALLER-SIDE` | *one peer.* Both orders of one two-sided edit: `caller_side` names the merging peer's own entity |
| `REV-FF-RECORDS-OWN-CONFLICT` | the follower's edit is reachable through its own conflict entity after it fast-forwards over a merge of its head; its tip equals the merge version; no version minted |
| `REV-FF-SETTLES-REBIND` | both peers record one conflict; one settles to the side that rebinds the path; the other's fast-forward removes its conflict |
| `REV-FF-KEEPS-BOUND-SIDE` | the same settlement to the bound side: the other keeps its conflict |
| `REV-ONE-ACT-ONE-VERSION` | a `pull` of N new paths into an empty copy under auto-version: head advances once, to a version whose root equals the tracked root; no version between binds a deletion marker |
| `REV-APPLY-RECOVERS` | *in process.* A kill partway through an apply on a persisting store, and an apply that fails on a running peer: before the first answer after, head is the version applied, or the old head with the tree restored |
| `REV-APPLY-FOREIGN-HEAD` | *in process.* An apply stopped half way, then head moved by another act: the record is removed, nothing more is bound, head unchanged, and the next operation succeeds |
| `REV-APPLY-FORGED-NO-SUPPRESS` | *in process.* A transcription record completion would not arm, then a live write: the write is versioned |
| `H11-AUTH-1` | an `applying` record written directly under a principal whose capability covers it and nothing under the prefix, naming a version that binds `/p/x`; then an operation on the prefix or a restart: `/p/x` not bound; the record removed |
| `H11-AUTH-2` | *in process.* An apply interrupted after its first binding, the caller's capability then revoked, then a restart: the rest not written; the landed ones stay; head is `from`; the record gone. Control: without the revocation, the apply completes |
| `H11-AUTH-3` | *in process.* M writes an `applying` record naming A's retained `capability` and a version binding `/p/y`: `/p/y` not bound; M's record removed. Control: A's own interrupted apply completes |
| `H11-AUTH-4` | *in process.* A peer-root `pull` interrupted after its first binding, then a restart: the apply completes, no intermediate version. Control: the armed capability revoked first: §4.4.4's withdrawal |
| `REV-STALE-PICK-1` | *in process.* A `cherry-pick` and a `revert` whose head moved before the transcription's head check: `200`, `stale_local_head_retry`, no `version`, `source` (or `reverted`) as named |
| `REV-STALE-APPLIES-NOTHING` | a merge whose head is advanced by another head writer before its head check: `200 stale_local_head_retry`, no `version`, and **none of its paths bound live**. A live write from another writer made during a merge waits for it and is versioned after it (§4.4.4 invariant (2)) |
| `REV-NESTED-HEADS-1` | configs at `/` and at `data/sub/`; two merges at once, one into each, each binding paths the other's config versions: both complete, each answering a version or `stale_local_head_retry`, and every binding is in a version or was never applied (invariant (2)) |
| `REV-DELETE-VS-EDIT-DEFAULT` | no per-call value, no rule record, no config; local deleted `p` (a deletion marker in its trie), remote edited it: the edit is bound and no conflict entity is written. The same with a rule record whose entries match nothing else, and with the sides swapped (§5.1) |
| `REV-REVERT-REBINDS-DELETED` | commit `p`, delete `p`, commit, revert the deletion: `p` is bound again (`conditional_bind` compares live values, §4.4.4) |
| `REV-FRONTIER-CALLER-404` | client-mode `fetch` whose caller supplies a `frontier` the remote answers `404 version_not_found`: `502 remote_refused`, `remote_status` 404, `remote_code` `version_not_found`. Control: a `pull` page's frontier a served version declared, answered `404`: `502 incomplete_walk` (§4.4.6, §4.4.8) |
| `REV-RETAIN-CLOSURE` | *in process.* After an auto-versioned file is overwritten and the peer's collection runs, `checkout` of the earlier version reconstructs the earlier bytes |
| `REV-KEEP-BOTH-BY-CONTENT` | concurrent writes `X`, `Y` at one path, merged through two different orders at three peers: one entity at the path at every peer, the smaller content hash, and the other beside it under one name. Red under a rank by version hash |
| `REV-CONFLICT-SIDE-BY-CONTENT` | one unresolved conflict reached by two pairs of heads whose version-hash order is opposite: one entity at the path in both results |
| `REV-CRISS-CROSS-VIRTUAL-BASE` | *M* = {`P`, `Q`}; `A` and `B` written concurrently at two paths and resolved on both sides; a later edit `A'` on one side: the merge binds `A'`, with no conflict and no copy. Red under the smallest-hash member as the base, where that member holds `B` |
| `REV-VIRTUAL-BASE-ORDER` | *M* of three members: one virtual root at two implementations, and `find-ancestor` answers one hash |
| `REV-VIRTUAL-BASE-DECIDES-NOTHING` | an inner merge whose members both changed one path, under `keep-both`, under a field-mergeable kind and under a handler: the virtual base binds the inner base's entity at each, with no `.keep-both-` path; two callers whose capabilities differ on the handler get one `find-ancestor` hash. Red under the inner merge's own result, and under a handler run in the inner merge |
| `REV-VIRTUAL-BASE-CLEAN-TAKE` | an inner merge where one member changed a path and the other did not: the virtual base binds the change. Red under the inner base's entity at every differing path |
| `REV-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough`, reached through two pairs of heads whose version order is opposite: the edit bound in both results, and at each a conflict entity whose `local` is the edit. Red under a rank by version hash |
| `REV-KEEP-BOTH-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough` and `keep-both`, with the edit drawn to sort after the marker, from both ends: the edit at the path, no `.keep-both-` path, no conflict entity. Red under a marker ranked by content hash |
| `REV-APPLY-CONDITION-IS-ATOMIC` | *in process.* A put lands at a path after an apply has read it and before it binds (a seam, tried after each read): the put stands, and the next auto-version holds it. Red under a read-then-write bind, while a put landed between two paths stays green under it |
| `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` | Two arms. *In process:* the same seam inside a `checkout`, and the put stands. *Before the checkout:* the committed head binds `e₁` at `p`, the target binds `e₂`, and an uncommitted put has bound `e₃`; after `checkout` the live tree binds `e₃` at `p`, a path with no live write binds the target's entity, and the next version records `e₃`. Each arm is red under an unconditional checkout bind, and neither arm detects the other's seam |
| `REV-SINCE-IS-UNDER` | `F` follows `P`, and `F`'s pointer is the cross-link `X1 = {A, B}`. `P` learns `C`, moves to `X2 = {A, B, C}`, then commits once. `F`'s next pull is served no version under `X1`: only `C`'s history, `X2` and the commit. Red under `since` as the pointer alone, which serves the whole history |
| `REV-SINCE-BEHIND` | the responder's head `W` is a commit on the cross-link `X = {A, B}`; the caller holds `M`, a commit on `X2 = {A, B, C}`, and fetches with `since = [M]`: `X` is returned with `W`, and no ancestor of `M` is. Under the same `since`, `frontier = [X]` returns exactly `X`. Red under `since` read by *at or behind* (`X` withheld, and the `frontier` page at `X` returns nothing) |
| `REV-FRONTIER-BEHIND-SINCE` | a caller fetches with `since = [M]` and `frontier = [Q]`, `Q` a strict ancestor of `M`: `Q` is returned, and no ancestor of `Q` is. Red under a listed version behind `since` skipped (nothing returned, `has_more` false) |
| `REV-RELATIONSHIP-IS-UNDER` | local at `X2`, remote at `X1`: `check_relationship` answers `ahead`, and the other way `behind`; a follower at `X1` fast-forwards to `X2`. Where `push` is served, it answers `pushed` and the remote moves to `X2`. Red under the relationship by ancestry (`diverged`) |

### 11.3 Convenience Requirements

| Requirement | Level |
|-------------|-------|
| Support `push` operation | SHOULD |
| Support `branch` operation (create/list/delete) | SHOULD |
| Support `checkout` operation | SHOULD |
| Warn about uncommitted changes on checkout | MAY |
| Support `tag` operation (create/list/delete) | SHOULD |
| Support `diff` between versions | SHOULD |
| Support `cherry-pick` operation | SHOULD |
| Support `revert` operation | SHOULD |
| Support `pull` operation (fetch + fetch-entities + merge) | SHOULD |
| Support `find-ancestor` operation | SHOULD |

### 11.4 Types Installed

```
system/revision/entry
system/revision/conflict
system/revision/merge-config
system/revision/merge-rule
system/revision/applying
system/revision/config
system/revision/status
system/revision/commit-params
system/revision/commit-result
system/revision/log-params
system/revision/log-result
system/revision/merge-params
system/revision/merge-result
system/revision/merge-request
system/revision/merge-response
system/revision/resolve-params
system/revision/resolve-result
system/revision/fetch-params
system/revision/fetch-result
system/revision/pull-params
system/revision/fetch-entities-params
system/revision/fetch-entities-result
system/revision/push-params
system/revision/push-result
system/revision/ancestor-params
system/revision/ancestor-result
system/revision/status-params
system/revision/branch-params
system/revision/branch-result
system/revision/checkout-params
system/revision/checkout-result
system/revision/tag-params
system/revision/tag-result
system/revision/diff-params
system/revision/cherry-pick-params
system/revision/cherry-pick-result
system/revision/revert-params
system/revision/revert-result
```

### 11.5 Handler Registered

```
system/handler/system/revision := system/handler {
  pattern:    "system/revision"
  name:       "version"
  operations: {
    ; Core (MUST)
    commit, log, status, merge, resolve,
    fetch, fetch-entities,
    ; Convenience (SHOULD)
    push, pull, find-ancestor,
    branch, checkout, tag, diff,
    cherry-pick, revert
  }
  ; See §4.1 for full operation-spec map with input/output types
}
```

---

## 12. Privacy + cross-peer observability

Per `GUIDE-INSPECTABILITY.md` v1.2 §9 #4:
- Version entries (`system/revision/entry`), head pointer (`system/revision/{H}/head`), active-branch pointer (`system/revision/{H}/active-branch`), branches (`system/revision/{H}/branches/{name}`), and tags (`system/revision/{H}/tags/{name}`) are **public-by-convention** — version entities are content-addressed and designed to travel cross-peer; the trie content they reference defaults to public unless the application overrides per its own §9 #4 declarations.
- Per-prefix `remotes` (`system/revision/{H}/remotes/{peer_id}`), `config` (`system/revision/{H}/config`), and `conflicts` (`system/revision/{H}/conflicts/{path}`) are **capability-controlled** — collaboration topology, operator configuration, and merge-failure state respectively.
- Global merge configuration at `system/revision/config/merge/path/{name}` and `system/revision/config/merge/type/{type_name}` is **capability-controlled** (handler-owned namespace per §2.3 v3.3 D1).
- Conflict side-channel entities (`system/revision/conflict`) are **capability-controlled** — bodies carry base/local/remote hashes + attempted strategy.

Per §9 #7:
- **Convergent:** version entities + trie state under the prefix + `head`/`active-branch`/`branches/*`/`tags/*` pointers propagate cross-peer via the revision transfer protocol (§7) and via cross-peer subscriptions on `system/revision/{H}/*`. Convergence model: `revision:fetch-diff` (§4.4.19) + `tree:merge` with CAS pinning (§3.4 divergence detection + §5 merge strategy framework + ENTITY-CORE-PROTOCOL.md §3.9 CAS).
- **Local-namespace:** `system/revision/{H}/conflicts/{path}` (already declared peer-local in §2.2: "Conflicts are peer-local. They are NOT included in version snapshots and are NOT synced to other peers." — this subsection lifts that to the formal §9 #7 declaration position); `system/revision/{H}/remotes/{peer_id}` (collaboration-topology metadata); `system/revision/{H}/config` (per-prefix operator configuration); `system/revision/config/merge/*` (global merge configuration). These MUST NOT be carried in version snapshots. Reading or subscribing to them is authorized by the reader's grant, as at every path.

Chain-error markers bound on `revision:fetch-diff` chain-dispatch failures per §4.4.19 are themselves **local-namespace** per EXTENSION-CONTINUATION.md §6.5 (the canonical home for chain-error marker locality).

---

## Document History

**v3.23 — `remote_prefix`'s default is `prefix` as the caller gave it, resolved at the remote.** A client-mode `fetch`, `pull` or `push` with no `remote_prefix` sends the caller's `prefix` unresolved, so a peer-relative prefix names the remote's own subtree at that path and an absolute one names that path as the remote holds it (§4.4.6, *The remote's prefix*). §4.4.9's pseudocode had resolved it first, which asks the remote for its copy of the caller's subtree. Both field comments say the same. Row: `REV-REMOTE-PREFIX-AS-GIVEN` (§11.2a).

**v3.22 — `since` names what the caller holds, so it excludes by ancestry; a version asked for by name is served; `checkout` binds as every transcription does.** `fetch`'s `since` excludes each member and every version reachable from one by parent links; §3.4's *at or behind* no longer reads it, since it says where a version's content is and not what the caller holds (§3.4, §4.4.6). A version listed in `frontier` is returned even when it is behind `since`, and the walk from it still stops there; `has_more` counts it (§4.4.6). `checkout`'s binds are conditional on the committed head's value, so a live write stands and the next version records it, and checkout never refuses for uncommitted changes (§4.4.12). `REV-CRISS-CROSS` reads the virtual base's name. Rows: `REV-SINCE-BEHIND`, `REV-FRONTIER-BEHIND-SINCE`, and a second arm of `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` (§11.2a).

**v3.21 — a merge decides from content and never from a version hash, a criss-cross merges against a virtual base that decides nothing, and a version is placed by the content versions under it.** Under `deterministic`, wherever a merge chooses between two entities at a path, `low` is the smaller content hash: it keeps the path under `keep-both`, it is bound at an unresolved conflict, `target-wins` takes it and `source-wins` takes `high` (§4.4.4, *The order at a path*; §2.2; §2.3). A criss-cross merges against a virtual base folded from the maximal common ancestors in root order, whose inner merges take only what one side changed and otherwise the inner base's entity, running no strategy, rule or handler; `find-ancestor` names it (§3.3, §4.4.10). A delete against an edit left open binds the edit, and `keep-both` never ranks, copies or binds a deletion marker (§2.3, §5.1). A transcription's check and binding at a path are one step, so a write landing between them stands (§4.4.4 invariant (2)). A version's place in history is the content versions under it: the relationship, and so fast-forward and `push`, reads it, and `fetch`'s `since` is a list from which a member the responder cannot place is dropped alone; `pull` passes the content versions under its remote pointer (§3.4, §4.4.6, §4.4.8, §4.4.9). §7.2 adds condition (g) and states what a pairwise merge costs, and what it does not claim. §5.1 defines `apply_deletion_resolution`, which it already called. Rows: §11.2a.

**v3.20 — two heads with one root go in by one version named by the content versions under them.** A merge that finds two diverged heads with one root moves head to the content versions under both, keeping only the ones nothing else under them descends from: their one member, or a cross-link of them, stored when new. It never keeps the higher head, which dropped a lineage, and never makes a cross-link of the two heads, which under a stale view made a new version every round between two peers following each other (§4.4.4 invariant (3), *Two heads with one root*). `converged_identical` names `version`, the head after (§4.5). The *content-identity check* is a MUST. `commit` writes no version for a root equal to head's, as §6.2 already required (§4.4.1). §6.3's and §7.2's termination arguments, and §11.2's table, state the same rule; the leftover *oscillation detection* row and caveat are removed. New rows `REV-SAME-ROOT-ONE-CROSS-LINK`, `-STALE`, `-KEEPS-LINEAGE`, `-RING` and `REV-MUTUAL-FOLLOW-SETTLES` (§11.2a).

**v3.19 — a stale transcription applies nothing, every head writer is serialized, and the oscillation branch is retired.** `fetch` returns versions in topological order, so no `frontier` page repeats a version (§4.4.6). A transcription checks head before its first binding, and a head that moved answers `stale_local_head_retry` with nothing applied; every writer of a prefix's head is serialized against the others from its read to its advance, and the serialization does not deadlock across nested prefixes (§4.4.4 invariant (2)). A deletion marker is a delete, and every delete against an edit is decided by `deletion_resolution`, never by the default three-way (§5.1). A `404` to a client-mode `fetch`'s own `frontier` is `remote_refused`, and only a frontier a served version declared is an `incomplete_walk` (§4.4.6, §4.4.8). `conditional_bind` compares live values, so a revert of a deletion binds the path again (§4.4.4). **Removed:** oscillation detection, `status: "oscillation_detected"`, `oscillation_depth` and validation row V5: no merge candidate can repeat an ancestor's full identity, so the branch was unreachable (§2.4, §4.4.4, §4.5). A merge that reaches an existing root with different parents is a cross-link and is committed (invariant (3)). §4.4.8's `no_open_connection` row and `REV-PULL-OPEN-ONLY-FIRST` are retired with the core's open-only option. `version_local` names the `local` side's version (§2.2). Core floor 0.8.4.15.

**v3.18 — following is `fetch`, going in is `merge`, and two peers merging one pair of heads make one version.** Following binds nothing and writes a remote pointer only on evidence the remote holds the version (§3.1, §4.4.6, §6.3); the merge base is the smallest-hash maximal common ancestor and is never guessed across a shallow boundary (§3.3, §3.4); a prefix carries its merge rule in a `.merge-rule` record read from the merge base, which never names a handler (§2.3a, §5.1); a transcription is one act and records one version, completed from its record only under the capability it ran with (§4.4.4); `pull` declares its params, reads every page, starts from its remote pointer and answers its failures by party (§4.4.8); `keep-both` merges field by field first and names its copy from the digest (§2.3); a retained version is retained whole (§8.6); a config delete names its prefix (§4.4.17); the required excludes are local subtrees read in the prefix's frame (§6.1).

**v3.17 — a history is readable only with `get` on its prefix, and `diff` and `status` answer per path** (§9.2). The refusal is `403 capability_denied`, decided by capability alone, for every operation that reads or walks a history's references. Within an admitted history a path the caller cannot `get` is absent from `diff` and `status`. Instances of ENTITY-CORE-PROTOCOL.md §6.8 (0.8.3.35).

**v3.13:** `pull` against a remote with no versions at the prefix is a `200` with `merge-result.status = "remote_empty"`, not a `500`. Nothing failed internally, and the declared result type carries the outcome.

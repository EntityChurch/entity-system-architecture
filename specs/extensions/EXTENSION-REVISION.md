# System Revision Extension

**Version**: 4.2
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
  `conflict` · `merge-config` · `merge-rule` · `merge-request` / `merge-response` ·
  `cascade-warning` · `status` · plus a params/result pair for each of the nineteen §4 operations.
- **Two trie-relative names at a versioned prefix's top level** — `.merge-rule` (§2.3a) and
  `.conflicts` with every path below it (§2.2). They are inside the prefix, so they travel in every
  version; a convention that projects the prefix as files lists no binding there.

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
> subscriber on `system/revision/{H}/head` sees one advance per act. **Going in decides nothing**
> (§3.6): two peers holding the same writes hold the same version, whatever order they met them in.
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
- **The merge** — each path decided by its own writes; a prefix's rule for the paths left open
- **Conflict representation** — a conflict is recorded inside the version, and a person closes it by writing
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

**Each path is decided by its own writes.** A path's state is a function of the writes to it that no later write to it descends from (§3.5). One such write is the file. Several are an open conflict. Going in decides nothing (§3.6), so two peers holding the same writes hold the same version, in any order and any topology. This is the multi-value register, and the per-file causal test of file synchronizers, with the version history as the clock.

**A conflict travels in the version.** An open conflict is recorded inside the prefix, at `.conflicts/{path}`, so every peer holding the version shows it (§2.2). The entity at the path stays: handlers reading the path get a real entity, never conflict metadata. A person closes a conflict by writing, and that write is the only thing that closes it.

**Prefix-scoped versioning.** Versions cover a subtree prefix, not the entire tree. Different prefixes have independent version histories. You version what matters.

**A field merge as default.** Where concurrent writes to one record change different fields, they merge field by field (§5.2). A prefix's rule record picks another built-in strategy for the paths it names (§2.3a). Code that decides a path, a CRDT computation or a custom handler, runs only as a peer's own write (§5.1).

**CRDT is a merge algorithm, not a storage format.** Entities are regular entities. CRDT logic is invoked to resolve a conflict and its result is an ordinary write. No persistent CRDT metadata.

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
    derived: {type_ref: "primitive/bool", optional: true}
              ; Written only when true: the version is the sync merge
              ; of its parents and writes nothing (§3.6). Absent otherwise.
  }
}
```

The version entry is the minimal structural DAG node: what's in the tree (trie root), what came before (parents), and whether it is a sync merge, which decides nothing.

**`derived` `[MUST]`.** A version §3.6 mints with two or more parents carries `derived: true`. So does any merge, a merge a person asks for included, whose root equals the sync merge of its parents: a merge that decides nothing is the sync merge, whoever asked for it. **No other version carries it.** A version is **derived** when it carries `derived: true`, and **writing** otherwise; nothing is recomputed to classify one. A `derived` member whose value is not `true`, or `derived: true` on a version with fewer than two parents, is a mismatch (§3.7). The mark is in the entry, so two peers minting one derived version mint one hash; it carries no author, time or location, and a marked version that passes §3.7's check decides nothing by construction.

**Content-addressed.** The version's `content_hash` is computed per ENTITY-CORE-PROTOCOL.md §1.2 using the peer's configured `content_hash_format` over the canonical encoding of `{type: "system/revision/entry", data: ...}`. Parents are in data, so they're included in the hash. The version DAG has cryptographic integrity — a version's ancestors cannot be altered without changing its hash. With every field deterministic, two peers using the same `content_hash_format` and performing the same merge produce the exact same version entry hash (two peers on different formats produce different hashes for the same logical version — the v7.66 §5.3 expectation, not a bug).

**Location-independent.** The version entry contains no prefix, author, timestamp, or message. The same content at different mount points (`A/data/project/` and `B/projects/myproject/`) shares version entries and version history. The prefix lives externally in the head pointer (see §3.1). This is the git model — the commit hash does not include the working directory path.

**Metadata is tree content.** Commit metadata (author, timestamp, message) is stored as entities at paths in the tree, managed by application convention. The version system is agnostic to what's in the trie. See §1.2.

**Sorted parents.** The `parents` array MUST be sorted by hash value (lexicographic comparison of binary hash representation). Without sorting, parent order reflects which side was "local" vs "remote" — a per-peer distinction that would produce different hashes for the same merge. The sort is deterministic, simple, and consistent with CBOR array encoding.

**Parent semantics:**

| Parents | Meaning |
|---------|---------|
| `[]` (empty) | Initial version — first commit |
| `[V]` (one) | Linear update — no sorting needed (one element) |
| `[V_a, V_b]` (two, sorted) | Merge — reconciling two divergent branches. With `derived: true`, a sync merge (§3.6); without, a merge a person asked for whose decisions are writes (§5) |
| `[V_a, V_b, V_c, ...]` (n, sorted) | N-way merge — reconciling multiple branches, the same two kinds |

### 2.2 The Conflict Record and the Conflict Unit `[MUST]`

An open conflict at path `p` (§3.5: a frontier the prefix's rule leaves open, §5.1) is recorded **inside the prefix**, at the trie-relative path **`.conflicts/{p}`**. The record is in the version, so **every peer holding the version holds the record** and shows the conflict. The entity at `p` stays bound: handlers reading `p` get a real entity, never conflict metadata.

```
system/revision/conflict := {
  fields: {
    path:     {type_ref: "system/tree/path"}
               ; p, trie-relative within the prefix
    frontier: {array_of: "FrontierWrite"}
               ; every write in p's frontier, sorted by `version`
               ; (unsigned bytes of the floor-format hash)
    shown:    {type_ref: "system/hash", optional: true}
               ; the entity the display binds at p; absent where it binds nothing
  }
}

; FrontierWrite: a CBOR map inside the record's data, not an entity type.
;   version: {type_ref: "system/hash"}                  ; the version that wrote p
;   entity:  {type_ref: "system/hash", optional: true}  ; what it bound; absent for a delete
```

```
; A conflict at project/config.toml, under the prefix /{peerA}/project/:
project/config.toml                     → hash_of_shown_entity  (unchanged)
project/.conflicts/config.toml          → hash_of_conflict_record
project/config.keep-both-3fa9c0d2.toml  → hash_of_the_other_edit   (under keep-both only)
```

**`.conflicts` is reserved as `.merge-rule` is.** At the prefix's top level, `.conflicts` and every path below it are this extension's. A convention that projects the prefix as files lists no binding there and refuses a file or directory of that name at the top level. A `.conflicts` inside a directory (`notes/.conflicts`) is an ordinary path.

**The display.** What an open frontier at `p` shows is computed from the frontier and the rule, and is never a write:

- **The entity bound at `p`:** an edit, never a deletion marker, while any edit is in the frontier. Among edits, `keep_both_order` decides where it is given and decides (§2.3; `keep_both_order_beside` is read from each frontier write's own version), and otherwise **the smallest content hash**, in the floor format, compared as unsigned bytes. It reads entities, never a version hash, so every peer shows one entity.
- **Under `keep-both`:** every other edit in the frontier is bound beside `p`, at §2.3's kept-copy name, which is a function of that entity. A kept copy is bound only where that path's own state is unbound and is not a delete: where the name is also a path some write binds, that write's state stands there.
- **Under any other strategy:** nothing beside.
- **The record**, at `.conflicts/{p}`.

**The conflict unit** of `p` is `p`, its record, and its kept copies. A kept copy is the unit's while it binds the frontier entity its name was made from; a copy a person edited is that person's write. **A write to any member of the unit is a write to `p`** (§3.5), and it supersedes every write in `p`'s frontier, because its version descends from all of them. A person closes a conflict by writing:

- **Accept what is shown:** delete a kept copy, or the record. `p` keeps what it binds.
- **Take the other one:** bind it at `p`, or delete `p` and keep the copy under its own name.
- **Edit the shown file and leave the copy:** the conflict closes, and the copy is from then on an ordinary file the person kept.
- `resolve` (§4.4.5) does either of the first two in one act. The third is a `put` at `p`.

Two people resolving one conflict differently make two writes to `p` that neither descends from: a new open conflict between the two resolutions. A version that writes elsewhere leaves the conflict open.

**Records are computed, never written.** `.conflicts/` is not a frontier path (§3.5). In a derived version the records are exactly those its state implies (§3.6), and a derived root binds under `.conflicts/` only the records it computes, never a marker. **A writing version binds under `.conflicts/` exactly what its base state binds there, less the record of every unit it writes, and binds the canonical deletion marker at `.conflicts/{p}` for each such unit whose record its base state binds** `[MUST]`, whichever member of the unit it wrote. It carries every marker its base state binds under `.conflicts/`, as §6.1 carries any marker. In this equation a marker binds no record, and it is compared as a binding: a marker and an absence are two byte strings for one change. A writer whose live tree holds a record with other bytes than its base state's binds the **base state's** record. §3.7 checks the equation at every peer that receives the version.

**Nothing displayed is a write `[MUST]`.** What a peer shows is never read as a write, by a merge, a commit or a transcription. A write is a binding a person or a writer changed against what was shown.

- **In the live tree, under `.conflicts/`, only the absence of a record that the base state binds is a write**: to `p`, at the entity the version binds at `p` (*accept what is shown*). A commit binds it in the version as the marker. A record the live tree holds where the base state binds none, or binds other bytes, is not a write, is in no version, and is no conflict.
- **In a version, an omitted record is no opinion.** A writing version that omits a record its base state binds, where it wrote no unit, fails the equation above.
- **A version that writes only a member of `p`'s unit and omits `p`** wrote, at `p`, its base state's binding there: the accept holds what was shown. Where neither the version nor its base state binds `p`, the version wrote no unit.
- **A reader shows the records its head binds.** The live tree's `.conflicts/` is a transcription of them, and can lag.

**Keeping the live tree in step `[MUST]`.** A `merge` that moves the head, and `checkout`, bind their version's records under `.conflicts/` and unbind any other there, as §9.5 authorizes their bindings. **`commit` keeps the live tree in step with the version it answers, whether it moved the head or found the head already there** (§6.2), under the caller's capability or as the peer's own act (§9.5, `commit (records)`). Its record steps are checked as `put` under that principal before its first write, and a caller who may not `put` one is refused whole: `403 capability_denied`, no version minted, head unmoved, and the live tree's records as they were. A commit that serves nobody binds nothing (§9.5) and leaves the live tree's records as they were, which by the rule above decides nothing. The revision handler's own grant never binds them. **Auto-version binds nothing under `.conflicts/`** (§6.1): a binding there would be a write made inside its own trigger, at paths its writer never asked to write. The next `commit` or `checkout` keeps the live tree in step, whether or not it moves the head, and so does the next `merge` that moves it. **A `merge` that answers `already_in_sync` or `already_ahead` writes nothing**, under `.conflicts/` or anywhere else (§4.4.4): its answer names no version (§4.5).

**In a transcription** (§4.4.4), a record present under `.conflicts/` is replaced or unbound without the condition of invariant (2), since no present record is anyone's write. A record absent where the local version binds one is a person's accept, and is left alone, as invariant (2) leaves any edit.

**A display that ended is unbound `[MUST]`.** When the target's state no longer shows a kept copy or a record, the display ended, and the apply unbinds it where the live tree still holds the local version's entity there, in one step with that check. A kept copy a person edited is a live write and stands. In the live tree, a kept copy a person has edited and not yet committed is that person's write; **in a version there is no such copy**, since the commit that holds the edit wrote the unit and closed it.

**Which write is *mine* is the reader's, and is computed** *(informative)*. A frontier write is this peer's side when it is reachable from the head this peer held before it went in, and the other side when it is reachable only from the remote head. A write reachable from both has no side. An SDK computes it; nothing of it is on the wire.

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

Stored at `system/revision/config/merge/path/{name}` (per-path) or `system/revision/config/merge/type/{type_name}` (per-type), and carried in a prefix's rule record (§2.3a). **A peer-local entry decides only in that peer's own resolution** (§5.1), never in a sync merge, since it is not in the writes another peer holds. See §3.1.1 for the complete path inventory.

**Built-in strategies.** Each decides an open frontier (§3.5) at a path, as §5.1's table states in full:

| Strategy | Behavior |
|----------|---------|
| `three-way` | The default. The field merge of every write in the frontier against their one per-path base (§5.2). Resolved: its entity, no conflict. Otherwise an open conflict |
| `source-wins` | In a merge a person asks for (§5), the frontier writes reachable only from the remote head. In a sync merge there is no source, and the conflict stays open |
| `target-wins` | In a merge a person asks for, the frontier writes reachable only from the local head. In a sync merge, as `source-wins` |
| `lww` | No comparison basis is specified; an open conflict (below) |
| `keep-both` | The field merge first. Where it leaves conflicts only on fields `keep_both_fields` does not name (default: every field is named), one entity: each such field from the edit the display shows at the path, every other field as the field merge decided. Otherwise an open conflict, displayed with every other edit beside the path (§2.2) |
| `manual` | An open conflict, even where the field merge would resolve it |

**`lww` is accepted and MUST NOT resolve.** No comparison basis for it is specified, and this document's own `deletion_resolution` rejection says real LWW needs commit metadata that is not specified. An operator may write it, and `400 invalid_strategy` does not fire.

- **An accepted strategy that cannot resolve leaves the conflict open `[MUST]`.** It MUST NOT resolve on an unspecified basis, and it MUST NOT be swept into an unknown-strategy default arm. Whether a peer records a conflict or silently picks a side is cross-peer-observable, and it is the difference between a recorded divergence and lost data.
- **`handler`** names code, which is a peer's own configuration: it decides only in that peer's own resolution (§5.1, §5.3), and a rule record that names one is skipped (§2.3a).

**KeepBoth path naming.** The `keep-both` strategy creates a second binding beside the path. Its last segment is `{stem}.keep-both-{hex8}{ext}`, where `{ext}` is the segment's final `.`-suffix, if it has one, and `{stem}` is the rest of the segment; a segment with no `.`, or whose only `.` is its first character, is followed by `.keep-both-{hex8}` (`notes.txt` → `notes.keep-both-{hex8}.txt`; `.profile` → `.profile.keep-both-{hex8}`; `Makefile` → `Makefile.keep-both-{hex8}`). **`hex8` is the first 8 lowercase hex characters of the content hash digest (the bytes after its format code) of the entity that does not keep the path `[MUST]`.** It provides a deterministic, unique suffix independent of peer identity and of hash format. KeepBoth copies only edits. **A deletion marker is never ranked, never copied, and never bound at a path while an edit of that path is in the frontier `[MUST]`**: a delete against an edit that `three-way-fallthrough` leaves open shows the edit at the path, keeps nothing beside it, and records the conflict (§2.2, §5.1). The only content in a delete is the marker.

**A kept copy is a display, not a write.** It is bound inside the prefix, so it is in the version, and it is computed from the frontier (§2.2): it is the unit's while it binds the frontier entity its name was made from, it ends when the conflict closes, and a copy a person edited is that person's file.

**KeepBoth's field merge and order `[MUST]`.** Three fields shape `keep-both`, each read from the prefix's rule record (§2.3a) and, in a merge a person asks for, from the call (§5):

- **`keep_both_fields`** (`array_of: primitive/string`) names the fields whose conflict keeps both. An empty list, or one holding an entry that is not a `primitive/string`, is read as absent: every field. Where the field merge leaves conflicts and none is on a named field, **one entity is bound at the path**: each conflicting field from the side that would keep the path, every other field as the field merge decided. Nothing is kept beside it.
- **`keep_both_order`** (`primitive/string`, a field name). The edit whose rank carries the greatest unsigned value in that field keeps the path. Where the greatest value is not carried by exactly one edit, or an edit lacks the field, or a value is not a `primitive/uint`, **the smallest content hash keeps the path** (§2.2).
- **`keep_both_order_beside`** (`primitive/string`). When given, the rank of an edit is read from the version that wrote it: the entity bound at the smallest key, compared as bytes, under `{prefix}{keep_both_order_beside}{entity_hex}/`, where `{entity_hex}` is the colliding entity's content hash in the floor format, as a derive-to-meet segment (`SPECIFICATION-FORMAT` §8.4.6). Its `data`'s `keep_both_order` field is the rank. When it is not given, the field is read from the colliding entity's own `data`. The value is a path relative to the prefix, ending in `/`, with no empty, `.` or `..` segment and no leading `/`; any other value is read as absent, so the read never leaves the prefix. Nothing under the beside path is merged differently: it is ordinary tree content, decided by its own writes.

**Custom strategies.** `strategy: "handler"` — the sentinel — with the handler path in the companion **`handler`** field (e.g. `{strategy: "handler", handler: "app/merge/text-handler"}`). In a peer's own resolution (§5.1) the revision handler delegates to that handler, which receives the frontier's two entities and their base and returns a merged entity or none (§5.3).

**The sentinel without its companion path MUST be refused at config-write `[v3.11]`.** A config carrying `strategy: "handler"` with the `handler` field absent or empty MUST be rejected with **`400 invalid_strategy`**, and no binding may land. The enforcement site is the §4.4.18 `merge-config` operation — the same write-time site as the `lww` / `keep-both` rejections above, and for the same reason: a config naming the sentinel with no path can never dispatch, and read-time validation can only collapse it silently, never reject it. See §4.4.18 for the pseudocode and the conformance vector.

> **This paragraph previously read *"when `strategy` is a handler path"*, and that reading is retracted.** Two encodings of custom dispatch were live in this document at once: a *closed enumeration plus a `handler` path field*, and *any path string as the strategy value*. §5.2's `apply_strategy(strategy, …, handler_path)` takes the two as separate arguments and branches on `strategy == "handler"`, so the sentinel is the one the algorithm implements — and it is the only one compatible with §2.3's **write-time strategy-rejection contract** (`400 invalid_strategy`), which cannot exist over a value set that admits any path string. The open-value reading is the leg that goes.

**Deletion-vs-entity resolution.** When a path's frontier (§3.5) holds a delete (a binding of the canonical deletion marker, ENTITY-NATIVE-TYPE-SYSTEM.md §4.9 `system/deletion-marker`) and an edit, the `deletion_resolution` applies. Default is `preserve-on-conflict`. Strategies:

| `deletion_resolution` | Behavior |
|---|---|
| `preserve-on-conflict` (default) | The deletes leave the frontier, and the edits decide: one edit is bound, with no record; several go on to the path's strategy. Recommended for collaborative-edit workflows where edit preservation is the priority. |
| `deletion-wins` | The canonical deletion marker is bound; sticky delete; no record. Recommended for security-sensitive workflows where delete intent MUST be respected (access-control revocation, etc.). |
| `three-way-fallthrough` | **An open conflict**: the edit is shown at the path, nothing is kept beside it, and the record names every frontier write, the delete with no `entity` (§2.2). Deleting `p` is a one-step answer to it (`resolve` with no `resolved`). For workflows that want explicit conflict signaling. |
| `deterministic` | The **lowest** of the frontier's entity hashes and `CANONICAL_DELETION_MARKER_HASH`, in the floor format under byte-wise comparison, is bound. Convergent but arbitrary — the winner depends on byte-ordering, not semantics. No record. |
| Custom handler path | Application-defined, in a peer's own resolution only (§5.1); a rule record that names one is skipped (§2.3a). |

**Honest framing.** Neither `preserve-on-conflict` nor `deletion-wins` is "lossless" — both silently drop one operator's signal in concurrent edit-vs-delete: `preserve-on-conflict` drops the DELETE signal (the delete vanishes after the concurrent edit syncs back); `deletion-wins` drops the EDIT signal (the edit vanishes after the concurrent delete syncs in). The default is chosen for collaborative-edit workloads (users actively editing; surprise edit-loss is more disruptive than surprise resurrection). Operators with different priorities pick a different strategy explicitly.

**Rejected values.** `keep-both` is NOT a valid value for `deletion_resolution`. KeepBoth copies only edits; "keeping both" when one side is a deletion is not meaningful. Implementations encountering `deletion_resolution: keep-both` MUST reject with `invalid_strategy` at config-write time. `three-way-fallthrough` provides the recorded conflict operators might have wanted from `keep-both`.

`lww` is NOT a valid value for `deletion_resolution`. Real LWW requires commit-metadata not currently spec'd; canonical deletion markers (ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) cannot carry timestamps without breaking the DAG convergence property. Implementations encountering `deletion_resolution: lww` MUST reject with `invalid_strategy` at config-write time. Application-layer LWW remains available via custom-handler.

**Deletion-vs-deletion at the same path is not a conflict** — both writes bind the same canonical hash (the marker is canonical), so the frontier holds one entity (§3.5).

**Handler-owned namespace (v3.3, D1).** `system/revision/config/merge/{path,type}/*` is a **handler-owned namespace**. The canonical write path is the `merge-config` handler operation (§4.4.18) — that's where the strategy-rejection contract above (`lww` / `keep-both` rejected at config-write time with `400 invalid_strategy`) is enforced, where field-shape validation runs, and where audit / future-evolution hooks live. Operator capabilities granting `system/tree:put` on this namespace are a **deployment misconfiguration** rather than a protocol-supported write path — they bypass the handler op and therefore bypass the strategy-rejection contract, allowing invalid persisted values that read-time defensive validation can only collapse (silently dropping the operator's intent) rather than reject (returning a clear error). Default operator-capability scopes SHOULD NOT include `system/tree:put` on this namespace; see `GUIDE-CAPABILITIES.md` §8.1 ("Broad `tree:put` on a system handler namespace") and §5 ("Per-extension coherent capability checklist") for the deployment posture. This declaration anchors the existing guide guidance to a specific spec namespace.

### 2.3a The Rule Record `[MUST]`

A prefix that more than one peer merges needs one rule for its open frontiers, and peer-local configuration (§2.3's per-path and per-type entries) is never synced, so two peers configured differently would decide one frontier two ways. **A prefix carries its rule inside itself**, in a record every peer holding its history holds:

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
- **Which state supplies it.** A sync merge reads the record from **its own state at `.merge-rule`** (§3.6): `.merge-rule` is decided by its own writes under the default rule, before the paths it rules. Every peer holding the same writes computes that state, so all read one rule with no coordination. A change to the record decides the frontiers that are open when it is read; a decision taken without a record stands under a later rule until someone writes the path (§3.5).
- **What counts.** The record is written by an ordinary tree `put` and arrives inside another peer's versions, so no write-time check can be relied on: **the merge validates it when it reads it.** A record the merge needs and does not hold is never read as absent (§3.7). An entity at `.merge-rule` whose type is not `system/revision/merge-rule` is no rule record. A deletion marker bound there is no rule record. **`.merge-rule` held open is no rule record, to every reader.** While the state binds a record at `.conflicts/.merge-rule`, the entity at `.merge-rule` is its display (§2.2): the sync merge, a merge a person asks for and a peer's own resolution each read no record there, and the default rule decides until the conflict is resolved. An entry that §2.3's rejection contract would refuse is skipped, and so is an entry whose `strategy` is absent or not one §2.3 names. A record whose `rules` is malformed is still a record, and every path takes the default three-way. A `keep_both_*` value of the wrong type, or a `keep_both_order_beside` that §2.3 would read as absent, is read as absent. A skipped entry decides nothing, and the path goes on to the next entry. Every peer skips the same entries, so skipping does not split a merge.
- **An entry that matches the path and names no `deletion_resolution`** decides the path, and a delete-against-edit takes §2.3's default. A later entry is never consulted for a missing field.
- ⛔ **A rule record never names a handler.** An entry with `strategy: "handler"`, an entry carrying a `handler` member whatever its `strategy`, or a `deletion_resolution` that is a handler path, is skipped. The record is data another party wrote into a shared history; a handler path in it would be resolved at the follower and dispatched under the follower's authority, with entity hashes the remote chose. Which handler code runs on a peer is that peer's own configuration, and it decides only in that peer's own resolution (§5.1).
- **Who may write it: whoever may write the prefix.** That is no new power: such a party can already rewrite every path in the prefix. The rule chooses only among deterministic built-in strategies and deletion resolutions, for frontiers concurrent writes left open, in a going-in the follower chose to make (§6.3).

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
   `exclude_types`, and §2.3's **merge-config `pattern`** (§2.3a, §5.1). It confers no reading on `*`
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
               ; Number of records under the prefix's `.conflicts/` in the
               ; live tree, at the paths the caller may read (§2.2)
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

Version heads, branches, tags, remotes, and config all live under the same prefix subtree. A prefix's conflict records and rule record live inside the prefix itself (§2.2, §2.3a), so they travel in its versions:

```
system/revision/{H}/head                →  hash of current version entity
system/revision/{H}/active-branch       →  branch name (e.g., "main")
system/revision/{H}/branches/{name}     →  hash of branch version entity
system/revision/{H}/tags/{name}         →  hash of tag version entity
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

**Subscribing to all revision state.** A single subscription on `system/revision/{H}/*` tracks all state changes for a prefix — head advances, branch creation/deletion, tag creation, remote updates. Conflict state is under the prefix's own `.conflicts/` (§2.2).

### 3.1.1 Path Inventory

All `system/revision/` tree paths used by this extension. `{H}` denotes `prefix_hash(prefix)` — the hex-encoded ECF content hash of the absolute prefix path, **pinned to the ECFv1-SHA-256 floor** (66 chars beginning `00`, on every peer — *derive-to-meet*, §8.4.6; see §3.1).

**Per-prefix metadata** (under `system/revision/{H}/`):

| Path | Value | Defined in |
|------|-------|------------|
| `system/revision/{H}/head` | version hash (current head) | §3.1 |
| `system/revision/{H}/active-branch` | branch name string | §3.1 |
| `system/revision/{H}/branches/{name}` | version hash | §3.1, §4.4.13 |
| `system/revision/{H}/tags/{name}` | version hash | §4.4.14 |
| `system/revision/{H}/remotes/{peer_id}` | version hash; written only on evidence the remote holds it | §3.1, §4.4.6, §4.4.8, §4.4.9 |
| `system/revision/{H}/applying` | `system/revision/applying` entity while a transcription applies (§4.4.4) | §4.4.4 |
| `system/revision/{H}/config` | revision config entity (§2.4) | §2.4, §4.4.17 |

**Inside the prefix** (trie-relative, at the prefix's top level; versioned with it):

| Path | Value | Defined in |
|------|-------|------------|
| `{prefix}.merge-rule` | the rule record (`system/revision/merge-rule`) | §2.3a |
| `{prefix}.conflicts/{path}` | the conflict record of an open conflict at `{path}` (`system/revision/conflict`) | §2.2 |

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

**No merge reads a merge base.** Each path is decided by its own writes (§3.5), and a sync merge reads no common ancestor (§3.6). The merge base below is what `find-ancestor` answers (§4.4.10), a query over the history, and what a history bound retains (§8.6).

**The merge base `[MUST]`.** Let *C* be the set of versions that are ancestors of both heads (a head counts as its own ancestor), and *M* the members of *C* that are not an ancestor of another member of *C*: the **maximal common ancestors**. Any walk may be used to find *M*; the answer does not depend on it.

- **One member:** it is the merge base.
- **None:** the histories are independent, and there is no base.
- **More than one** (a criss-cross): the base is a **virtual base**. Order *M* by **root** (the content hash of each member's `root`, compared as unsigned bytes); **members sharing a root are one step**, folded in together. Fold left: the first step is the running base; each next step is folded into it by an **inner merge**, whose own base is found by this same rule over the joint ancestry of the members folded so far and of the step.
- **An inner merge decides nothing `[MUST]`.** At each path the running base binds the members' entity where they bind one entity (or both bind nothing); **the changed member's entity where exactly one differs from the inner base**; and otherwise **the inner base's entity**, or nothing where the inner base binds nothing, with nothing beside it. No strategy, field merge, deletion resolution, rule record or handler runs inside an inner merge, it makes no `.keep-both-` path, and it mints no entity. **Every peer therefore computes one virtual base from the DAG alone**, whatever its rule or its capability. A binding a merge *decided* is evidence of agreement only at a side that ran that merge, and three-way merge is not associative, so a base that held a decided binding would claim an agreement the two sides need not have.
- **Its name** is `{root: <the virtual base's root>, parents: sorted(M)}`, content-addressed, so every peer computes one hash. `find-ancestor` answers it (§4.4.10). A peer **MAY** store it; it **MUST NOT** become a head.
- **It ends.** Every member of *M* is a proper ancestor of a head, and each inner merge's base is a proper ancestor of what it folds, so the recursion descends a finite DAG.

**No choice a merge makes reads a version hash `[MUST]`** (§2.2, *The display*; §7.2). A version hash is minted by merging, so it encodes the order merges ran in. Where a merge orders entities, it orders them by content hash.

**A shallow boundary is never guessed across `[MUST]`.** A **boundary** is a version a walk reached whose parents are not all held (after a `fetch` with `depth`, §4.4.6, or under a history bound, §8.6). An ancestor relation between two held versions can run through versions not held, so a held *M* can be wrong. A boundary **decides** when it lies outside *C*, or when it is in *C* and some member of the held *M* is neither the boundary nor a held descendant of it. A boundary below every member of the held *M* decides nothing. **When any boundary decides, there is no merge base:** `find-ancestor` answers `409 shallow_history`, whose `version` is the smallest deciding boundary, compared as unsigned bytes. This holds at every depth of a virtual base's recursion. A merge meets a boundary only where a frontier walk does (§3.5).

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

**A version's place in history is its cover `[MUST]`.** A derived version (§2.1) writes nothing, and its parents are its cover (§3.6). The **cover** of a version: itself, for a writing version; for a derived version, the union of the covers of its parents, keeping only the members no other member descends from. The test reads only the version and its parents' entries. **`v` is at or behind `h` when every member of `v`'s cover is `h` or an ancestor of `h`.** For writing versions this is ancestry.

**Every operation that compares a version with a head, or names one as a position, reads it so `[MUST]`**: the relationship below (and so `merge`'s fast-forward and `push`) and `pull`'s start (§4.4.8). `fetch`'s `since` names what the caller holds, and excludes by ancestry (§4.4.6). A derived version is named by its cover, so when a peer goes in twice with no write between, `D1 = {A, B}` and then `D2 = {A, B, C}`, **`D1` is not an ancestor of `D2`**. That is what makes one cover one version. A walk of parents alone would place a peer that has only learned more as having diverged.

```
under(v):
  ; v's cover
  if not is_derived(v): return {v}                     ; §2.1: reads the mark
  return maximal(⋃ under(p) for p in v.data.parents)   ; a parent not held: SHALLOW
maximal(S):
  ; the members of S no other member descends from (descends, below;
  ; a test with no answer answers SHALLOW, as check_relationship does)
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

```
descends(u, t):
  ; yes, no or UNKNOWN (§3.5, At a shallow boundary). Never no for unknown.
  if u == t: return yes
  queue = [u]; seen = {}; unknown = false
  while queue:
    v = queue.pop_front()
    if v in seen: continue
    seen.add(v)
    if v == t: return yes
    if some parent of v is not held:
      if held_path(t, v): continue          ; t descends from v: t lies nowhere below v
      unknown = true                        ; t may lie beyond v; its held parents are still walked
    queue.extend(the held parents of v)
  return UNKNOWN if unknown else no
```

`held_path(t, v)` is `is_ancestor(v, t)` through held versions only.

**At a shallow boundary the relationship may have no answer `[MUST]`.** `in_sync`, `behind` and `ahead` are found: the walks reach every member of the cover of the version placed, and nothing they did not reach can undo that. `diverged` is an absence, and an absence is an answer only when the walk was complete. So `check_relationship` answers `diverged` only when every version either walk reached whose parents are not all held was reached by both walks: a boundary both walks reached is an ancestor of both heads, and neither head can lie behind it. **Otherwise it has no answer, and an operation that acts on it** (`merge`, and `pull`'s choice of act) **answers `409 shallow_history`**, with `version` the smallest boundary reached by exactly one walk, compared as unsigned bytes. `pull` deepens and asks again (§4.4.8). An answer of `diverged` is true of the whole DAG, so a peer holding more history gives the same answer, or gives one where this peer has none; never a different one. **Two heads with no common ancestor are `diverged`.** `status` walks nothing and does not answer a relationship (§4.4.3).


### 3.5 Writes and the Frontier `[MUST]`

**A version's base state** is what its parents give it: nothing, when it has no parent; its one parent's tree, when it has one; **the sync merge of its parents** (§3.6), when it has more.

**A version writes path `p`** when its binding at `p` differs from its base state's binding there. A delete is a write of **the canonical deletion marker**; a version that omits a path its base state binds writes nothing there (absence is no opinion, as §6.1 binds every in-scope path). **A write to any member of a conflict unit is a write to the unit's path** (§2.2). Under `.conflicts/`, only what §2.2 names is a write: `.conflicts/` is not a frontier path. A derived version writes nothing. A **resolution** is a write to `p` in a version whose base state shows `p` as an open conflict.

**The frontier of `p` under a set of heads** is the set of writes to `p` in their combined history that no other write to `p` there descends from. *Descends from* is §3.2's ancestry walk. **A write supersedes only the writes it descends from**: supersession reads ancestry, never content, so two people who save identical bytes apart and then edit concurrently have an open conflict. *(A path's frontier is not `fetch`'s `frontier` parameter, which lists versions a walk begins at, §4.4.6; and a version's cover, §3.4, is not §6.1's verb, where a config covers a subtree.)*

**The per-path base** of a frontier is the set of writes to `p` that every member of the frontier descends from and that no other such write descends from.

**The deciding members at `p`** are the members of a cover (§3.4) that hold every write in `p`'s frontier, or every member where none does. **Where every deciding member binds one entity at `p`, and none binds a record at `.conflicts/{p}`, the state at `p` is that binding, and no frontier is read.** A member that is only behind at `p` shows nothing a person decided, and the member that holds the whole frontier decided it under the rule of its day. So a decision a writing version carries without a record stands under a later rule until someone writes `p`, or a member holding the same frontier carries a different one. Elsewhere the state is read from the frontier:

| frontier | the state at `p` |
|---|---|
| empty | nothing bound |
| one write | its binding: an entity, or the canonical deletion marker for a delete |
| several, one entity among them (concurrent identical writes) | that entity; no conflict |
| several, every one a delete | the canonical deletion marker; no conflict |
| several, otherwise | decided by the rule (§5.1). Where it is left open: the display (§2.2) |

**Where the state at `p` is a delete, the root binds the canonical deletion marker at `p`**, and the live tree unbinds it (§4.4.4). An empty frontier binds nothing.

**At a shallow boundary `[MUST]`.** A boundary (§3.3) stands for the history below it. Of that history a walk knows two things, and nothing else:

1. **Every version in it is an ancestor of the boundary.** So a write that descends from the boundary supersedes every write in it, and a member of the cover that descends from the boundary holds every write in it.
2. **Where the boundary binds `p`** (an entity, or the canonical deletion marker), **the writes to `p` at or below it that no other there descends from are either one write binding what the boundary binds, or several.** The boundary either wrote `p`, or binds what its base state gives there. The walk does not know which, or which writes they are: the base state is below the boundary.

**A descent test has three answers** (`descends`, §3.4). Walking down from `u` for `t`, a line that reaches a version whose parents are not all held ends there. It ends with *no* where `t` descends from that version through held versions, since `t` is then no ancestor of it. Otherwise it ends with no answer. The test answers *yes* where a line finds `t`, and *no* where every line ends without finding `t` and none ends with no answer. Otherwise it has no answer. **An unanswered descent is never *no*.**

**A walk never asks whether a boundary writes `p`.** It finds the state at `p` in three cases, and only in them:

| case | the state at `p` |
|---|---|
| **every boundary the frontier walk reaches is superseded** by a write it finds (fact 1); where the rule reads the per-path base, every boundary its walk reaches is superseded by a write common to the frontier | the table above, over held writes |
| a boundary is not superseded, and **every member of the cover descends from it** and holds every write the walk found | where every member binds one entity at `p` and none binds a record at `.conflicts/{p}`, that binding (*the deciding members*, above). Otherwise there is no answer |
| the frontier is found, the rule reads the per-path base (§5.2's field merge, under `three-way` or `keep-both`; a handler's `base`, §5.1), every write in the frontier descends from **one writing boundary that binds `p`**, and the walk down from the frontier finds no write to `p` and reaches no other boundary before it | decided with the boundary's binding as a base of one member (fact 2). **Where that leaves `p` open, it is the state**, since a base of several members leaves it open too (§5.2). Where it resolves, there is no answer |

**Elsewhere**, and wherever a descent test the state needs has no answer, the walk answers `409 shallow_history`, and `pull` deepens (§4.4.8). A derived boundary is never a base: its tree is unchecked (§3.7). **So a shallow peer's state at `p` is a deep peer's, or none, and never a different one**, as §3.4's relationship is.

**Which boundary it names.** `version` is a boundary a failing case stood on: one not superseded, one the third case could not decide from, or one where an unanswered descent test's line ended. Where several qualify, it is the smallest of them at the first path that fails, compared as unsigned bytes, taking `.merge-rule` first and then every other path in byte order (§3.6). As in §3.3 and §3.4, the name is a function of the history, never of the order a walk met the boundaries. The deciding members are found by reachability from the frontier, which reads nothing below it.

### 3.6 The Sync Merge `[MUST]`

**Going in** (`merge` with no per-call value, §4.4.4; following, §6.3) is a **sync merge**, which decides nothing:

1. **The cover `N`**: `maximal(under(local_head) ∪ under(remote_head))` (§3.4), the writing versions under the two heads that no other one there descends from.
2. **The state** at every path is §3.5's, computed over `N`'s history: first `.merge-rule`, under the default rule (§2.3a), then every other path under the rule that state gives. The records under `.conflicts/` and the kept copies are the display of each path left open (§2.2), computed from the state, and nothing else is bound there.
3. **The version** is `N`'s member when `N` has one, and otherwise `{root: trie(state), parents: sorted(N), derived: true}`. If it is the local head, nothing is written.
4. **The answer** is `merged_with_conflicts` where the version holds a conflict open at a path the merge computes, one where the cover's members differ at the path, at its record or at a kept copy of it, naming those paths in `conflicts`; otherwise `merged`. A conflict every member already binds is inherited and is not counted; a caller that wants every open conflict reads `.conflicts/`. A dry run answers `would_conflict` or `would_merge` by the same test, and applies nothing.

**Why it converges.** The version is a content-addressed function of `N` and the history under it, so two peers holding the same writes compute one hash: **one cover, one version**. A write leaves a path's state only when a later write to that path descends from it, and a sync merge writes nothing, so **no write is lost**. Nothing in steps 1–3 reads which pair met first, a version hash or a merge base, so **order and topology do not enter**: a star, a ring and a mesh holding the same writes hold one version. A derived version adds no write to any frontier, so with no new writes covers stop growing and heads stop moving: **it ends**. *Not claimed:* that peers that are not connected agree, or that a conflict closes without a person.

**Two histories with no common write** go in by this section: each path's frontier is taken over the union of the two histories, and every path the two bind differently is decided by the rule like any other. Whether a standing follow may join two unrelated histories without a person is the follower's consent (§6.3), not a question of what the merge computes.

**What a sync merge reads.** Only what every peer holding the same writes also holds: the writes, and the rule record bound inside them. It never reads peer-local configuration and never dispatches a handler. Whatever one peer adds from its own state, configuration or code is that peer's decision, and a decision is a write (§5.1, *A peer's own resolution*).

### 3.7 What a Version Computes, and Checking It `[MUST]`

Two parts of a version are computed: **a derived version's root** (§3.6) and **every version's records under `.conflicts/`** (§2.2). A peer that goes in, by merge or by fast-forward, checks each part it has not checked before relying on it.

- **A derived version.** Before going in to a version whose history holds a derived version it has not checked, a peer computes that version's sync merge from its parents. **Where the roots differ, the parents are not sorted, a parent descends from another, the mark is on a version with fewer than two parents, or `derived` holds a value other than `true`, going in answers `409 derived_mismatch`**, naming the version and, where the peer holds the claimed tree, the first path in byte order where the two roots differ; a peer does not fetch to name a path. The head does not move.
- **A writing version's records.** Before going in to a version whose history holds a writing version it has not checked, a peer compares that version's bindings under `.conflicts/` with its base state's, less its written units, as §2.2's equation states. **A difference answers `409 derived_mismatch`**, naming the version and the first differing path under `.conflicts/` in byte order.
- **A check is made once per version hash** and may be kept. A peer's own derived versions are checked by being minted.

**Why refuse, and not accept the version as a write.** Either the minting kernel or the checking one is wrong, and only a third tells them apart. Accepted as a write, the difference becomes a person's decision at every peer that receives it, and is never reported. Refused, it stops at the first peer that checks, and names the path.

**A receiver never fetches a derived version's tree: it computes it from its parents.** A tree computed from admitted parents is admitted, so a follow admits a derived version by computing it, then moves the remote pointer (§4.4.6). A writing version stays reachable from every later head, so every tree a receiver fetches stays admitted at the remote (§4.4.7).

**In order.** A receiver computes a derived version before it reads any version whose base state that version is. Oldest first, by generation, satisfies this; `fetch` returns versions in topological order (§4.4.6).

**A read the computation cannot make is no answer.** A computation of a derived tree, a write set, a version's records or a check that reaches an entity the peer does not hold **never reads it as absent**: not as no record, not as the default rule, not as no merge for a field merge or a display. The operation answers **`502 incomplete_walk`**, `missing_hash` the entity and `declared_by` the trie node that names it (`EXTENSION-TREE` §3.8 R3). A result kept by hash is kept only from a complete read, and **a kernel that keeps a computed tree by hash holds its bytes**: a tree computed on a walk and stored by nobody is recomputed where it is needed and never named by a kept hash alone.

**A check that meets a shallow boundary leaves the version unchecked.** Where a check needs history the peer does not hold (a `fetch` with `depth`, or a history bound, §8.6), the version is neither refused nor recorded as checked, and going in proceeds as it would without the mark being read. **An unchecked derived version is checked before anything reads its mark**: the first operation whose walk reaches its parents checks it first. Its tree cannot be computed, so it is fetched (§4.4.8, *A derived head the remote replaced*). A sync merge that needs its cover reaches the boundary and answers `409 shallow_history`, and `pull` deepens. A shallow fetch of a history that holds a merge never becomes a full one because of the check.

---

## 4. Handler

**Result path convention.** All path fields in revision result types and conflict records are trie-relative — they are paths within the version trie, not absolute tree paths. The caller's `prefix` parameter provides the absolute context. This ensures result paths are meaningful across peers regardless of prefix mapping (two peers versioning the same content at different absolute prefixes share the same trie-relative paths).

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

**Note on `find-ancestor`:** No merge reads a merge base (§3.3, §3.6). `find-ancestor` is a query over the history, and a history bound retains what it names (§8.6). Classifying it as convenience means the *handler operation* is optional; an implementation that bounds its history still computes the merge base to know what to retain.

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
  ; Its records are its base state's, less the units it writes (§2.2)
  trie_root_hash = with_writer_records(trie_root_hash, current_head)
  parents = []
  if current_head is not null:
    ; Dedup (§6.2 MUST): a root equal to head's makes no version.
    if content_store.get(current_head).data.root == trie_root_hash:
      keep_records_in_step(ctx, prefix, current_head)   ; §2.2: both roads; 403 refuses whole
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
  keep_records_in_step(ctx, prefix, version)            ; checked before any write (§2.2)
  version_hash = content_store.put(version)

  ; Update head pointer
  tree.put("system/revision/" + prefix_hash + "/head", version_hash)

  ; Advance active branch pointer (if on a branch)
  active_branch = tree.get("system/revision/" + prefix_hash + "/active-branch")
  if active_branch is not null:
    tree.put("system/revision/" + prefix_hash + "/branches/" + active_branch, version_hash)

  return {type: "system/revision/commit-result", data: {version: version_hash, root: trie_root_hash}}
```

**A commit is a writing version, and its records are its base state's `[MUST]`.** The trie a commit builds binds under `.conflicts/` what §2.2's equation says, never what the live tree holds there: its base state's records, less the record of every unit it writes, with the marker at each such unit's record. A record the person removed from the live tree is the accept, and the commit carries it as the marker. **Before the dedup check, and on both of its roads, the commit keeps the live tree in step with the version it answers** (§2.2): it binds that version's records under `.conflicts/` and unbinds any other there, under the caller's capability or as the peer's own act, refused whole where a record step is denied.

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

Merge a remote version into the current tree state. **With no per-call value it is going in: the sync merge (§3.6)**, which decides nothing. With one, it is a merge a person asks for (§5): the sync merge, then the caller's decisions, each a write.

**Deletion-marker semantics (applies to this operation, to fast-forward, and to all version-transcription operations enumerated below).**

*Absence is no opinion.* Deletion-marker hashes (`CANONICAL_DELETION_MARKER_HASH` per ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) are ordinary entity hashes in a frontier. **Deletion requires the deleting version to bind the path to the canonical deletion marker in its trie; mere absence is not deletion**: a version that omits a path its base state binds writes nothing there (§3.5), and §6.1 binds every in-scope path of a version's trie.

Because deletion markers are canonical (same hash on every peer), **deletion-vs-deletion is not a conflict** — both writes bind the same hash (§3.5).

*Deletion-marker translation at apply.* Version-transcription operations apply merged bindings to the live tree. When the bound entity at a path is `system/deletion-marker`, the operation MUST translate the binding to a live-tree unbind (`tree:put(path, null)`), not a live-tree set. **This preserves the invariant that deletion markers never appear in the live location index.**

*Version-transcription operations in scope (the enumeration is normative; implementations adding new operations MUST extend it when amending the spec):* `merge` (three-way and fast-forward — this operation), the `pull` that wraps it (§4.4.8), `checkout` (§4.4.12), `revision:cherry-pick` (§4.4.15), `revision:revert` (§4.4.16). The apply-translation invariant applies wherever a version's bindings get transcribed to the live tree, regardless of which operation initiates it.

**Explicit non-site (v3.3, P1):** `revision:push` (§4.4.9) is **not** a version-transcription site. Push transfers version metadata + content-store entries and updates the remote-head pointer on the recipient; it does NOT transcribe a version's bindings into the recipient's live tree. Recipient-side transcription happens later when the recipient calls `merge` / fast-forward / `checkout` to integrate the pushed version (one of the enumerated sites above, which then carries this deletion-marker apply-translation requirement). This non-site declaration was originally implied by listing "`revision:push` recipient-side apply" in this enumeration; cross-impl absorption (Go's `handlePush` only binds `remotePath = localHead`) confirmed push has no transcription step. Pattern parallels ENTITY-CORE-PROTOCOL.md §5.8 v7.46's explicit non-site treatment of EXTENSION-COMPUTE reactive re-eval in the cross-peer chain-construction registry.

*Deletion-marker identification.* Determining whether a hash refers to a deletion marker SHOULD use direct hash equality against `CANONICAL_DELETION_MARKER_HASH` — O(1), no I/O. **`CANONICAL_DELETION_MARKER_HASH` is format-relative (V7 v7.70):** it is `content_hash(deletion_marker_entity)` under the **trie's own `content_hash_format`** (ENTITY-NATIVE-TYPE-SYSTEM.md §4.9); `ecf-sha256:689ae4…` is its instance in the SHA-256 address space. Within a single-format network — every trie in one home format, the recommended deployment — the O(1) equality and the "deletion markers are canonical / same hash on every peer" property below hold exactly as before; an implementation computes the marker hash once under its home format and compares. When classifying a **foreign-format** trie (the experimental cross-format case, ENTITY-CORE-PROTOCOL.md §1.2a / §1.5), markers differ like all content and identification MUST fall back to entity-layer recognition (load entity from content store, check `entity.type == "system/deletion-marker"`). The same entity-layer fallback is the path for any implementation supporting non-canonical markers, which this spec version does not introduce.

*Conflict resolution.* A frontier holding a delete and an edit is decided by `deletion_resolution` per §2.3 and §5.1; default `preserve-on-conflict`.

**Version-transcription invariants (v3.2, A.3 — normative; applies to this operation and to every operation in the enumerated writer list below).**

Three invariants govern any operation that transcribes a version's bindings into the local tree. They land together because F10's six-round investigation surfaced them as one recurring code-pattern (asserting an invariant without enumerating writers/inferrers); each clause's writer enumeration is **load-bearing** — F10 repeatedly bit reviewers who verified the invariant against one writer while a different writer was the actual culprit. This is the same registry pattern ENTITY-CORE-PROTOCOL.md §5.8 v7.46 set for cross-peer chain-construction sites.

*(1) Version-transcription invariant.* Operations transcribing a version's bindings into the local tree (`merge` in any form — this operation; `checkout` §4.4.12; fast-forward — the `relationship == "behind"` branch of this operation; `revision:cherry-pick` §4.4.15; `revision:revert` §4.4.16; **future analogs**) MUST NOT remove paths from the live tree based on the live tree's contents alone.

**Explicit non-site (v3.3, P1):** `revision:push` (§4.4.9) is **not** in this enumeration. Push transfers version metadata + content-store entries and updates the remote-head pointer on the recipient; it does NOT transcribe a version's bindings into the recipient's live tree (the recipient transcribes later via `merge` / fast-forward / `checkout`, which are enumerated above and therefore carry this invariant). Push's apparent listing in earlier drafts was an over-broad enumeration corrected here in v3.3 after cross-impl absorption (Go's `handlePush` only binds `remotePath = localHead`). Same non-site treatment pattern ENTITY-CORE-PROTOCOL.md §5.8 v7.46 applied to EXTENSION-COMPUTE reactive re-eval in the cross-peer chain-construction registry. The set of paths an operation may remove is **exactly** those:

- present in the **source version's trie** (the operation's "from" version — for FF, for a merge and for checkout, the committed local head's version), **AND**
- absent from the **target version's trie** (the operation's "to" version), **AND**
- for which a **deletion marker** (per v3.1 §4.4.4 Amendment 3 + ENTITY-NATIVE-TYPE-SYSTEM.md §4.9) exists in the target version's history (equivalently: the target side bound the canonical deletion marker in its trie, not merely "the path is missing").

Live-tree paths not present in **either** version (in-flight writes pending auto-version capture, untracked paths, prior application state) MUST be preserved through the operation. The live tree is **not** a valid diff baseline for any of these operations.

*(2) Head-write serialization.* **Every writer of a prefix's head pointer `system/revision/{prefix-hash}/head` is serialized against every other writer of that head, from its read of head to its advance `[MUST]`.** A compare-and-swap alone does not meet this: it cannot stop a writer advancing head between a transcription's check and its advance. **Writers in scope (normative enumeration):** auto-version emits (§6.1); `merge` three-way and fast-forward (this operation); `checkout` (§4.4.12); `commit` (§4.4.1); `cherry-pick` (§4.4.15); `revert` (§4.4.16); `revision:push` recipient-side integrate (§4.4.9); future version-transcription operations.

**The serialization MUST NOT deadlock when writers of nested prefixes run at once `[MUST]`**: a writer's own writes may trigger a writer of a covering or a nested prefix, and those run within its section. One section per peer is one conformant way; its cost is that head writers of unrelated prefixes take turns. A section holds only local work (bindings, a trie build, the head write) and never a network wait: a `fetch` or `pull`'s transfer runs outside it.

**A transcription checks that head is still `from` before its first binding, and no writer of that prefix's head advances it between the check and the transcription's own advance `[MUST]`.** A head that moved answers `200` with `status: "stale_local_head_retry"` `[MUST]`, for every writer listed above, names no version, and **applies nothing**. The conditional bind stays: live writes are not head writers, and a user's edit made during the transcription is left alone. **The check and the binding are one step against every other write to that path `[MUST]`: a write that lands after the check is not overwritten.** A write that lands between two paths is seen by the next path's check; one that lands inside one path's read and write is the case this sentence exists for, and only concurrency makes one.

*(3) One cover, one version.* A sync merge's version is a function of its cover (§3.6): `N`'s one member, or `{root, parents: sorted(N), derived: true}`, which may share its root with a parent or with any existing version and is committed as it is. **Two heads with one root** are the case where every path's deciding members agree (§3.5): the state is that root, the live tree already matches, and head moves to the cover's version, binding nothing. **No merge candidate can repeat an ancestor's full identity**: a version is named by the hash of content that includes its parents, so no ancestor of a version can do so without a hash cycle. There is no oscillation branch to detect.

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

**Per-call values `[MUST]`.** `strategy`, `deletion_resolution` and the three `keep_both_*` fields make this merge **a merge a person asks for** (§5), and are never written. **They are validated at call time** by §2.3's rejection contract: a `strategy` outside §2.3's table, or a `deletion_resolution` of `keep-both`, `lww` or any value outside §2.3's table, answers `400 invalid_strategy` before anything is fetched or merged. **A merge a person asks for never runs on a follow**: a follow goes in by §3.6 only.

**Algorithm:**

```
handle_merge(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  remote = params.data.remote_version
  asked = per_call_values(params.data)                  ; empty: going in (§3.6)
  validate_per_call_values(asked)                       ; §2.3's rejection contract: 400 invalid_strategy

  local_head = tree.get("system/revision/" + prefix_hash + "/head")

  ; The relationship comes first (§3.4), before any per-call value is read.
  relationship = check_relationship(local_head, remote)
  if relationship is NO_ANSWER(boundary):
    return error(409, "shallow_history", {version: boundary})
  ; Nothing comes in: nothing is decided, minted, moved or written, the live tree's
  ; records under .conflicts/ included (§2.2). The answer names no version (§4.5).
  if relationship == "in_sync":  return {status: "already_in_sync"}
  if relationship == "ahead":    return {status: "already_ahead"}

  ; §3.7: each derived version and writing version's records not yet checked
  check_computed(remote)                                ; 409 derived_mismatch · 502 incomplete_walk

  N = maximal(under(local_head) ∪ under(remote))        ; §3.4; SHALLOW → 409
  sync = sync_merge(N)                                  ; §3.6: {version, state, open}
  target = sync.version                                 ; behind: the remote's own version

  if asked is not empty:
    target = asked_decisions(sync, local_head, remote, asked)   ; §5; sync.version when nothing is decided
  elif len(N) > 1:
    target = own_resolution(ctx, sync) or target        ; §5.1: a write on top, or none

  if params.data.dry_run:
    return {status: dry_word(target), conflicts: computed_open(target, N)}   ; applies nothing

  store_when_new(target)
  ; One act, one version: conditional binds, records under .conflicts/ replaced,
  ; ended displays unbound (§2.2); head and the active branch advance once, last.
  (sets, unbinds) = version_transcription_diff(trie_of(local_head), target.root)
  if transcribe(prefix, local_head, target, sets, unbinds) == STALE:
    return {status: "stale_local_head_retry"}
  if relationship == "behind" and target == remote:
    return {status: "fast_forward", version: remote}
  open = computed_open(target, N)                       ; §3.6 step 4
  return {status: "merged" if open is empty else "merged_with_conflicts",
          version: content_hash(target), conflicts: open}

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
    for (path, hash) in sets:  bind_one(prefix, path, from_trie.get(path), hash)
    for path in unbinds:       bind_one(prefix, path, from_trie.get(path), null)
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

bind_one(prefix, path, read_value, target_value):
  if path is under ".conflicts/":                 ; §2.2: no present record is a write
    atomically at prefix + path:
      current = tree.get_hash(prefix + path)
      if current is null and read_value is a record: return   ; a person's accept: left alone
      tree.put(prefix + path, live(target_value))
    return
  conditional_bind(prefix + path, read_value, target_value)   ; an ended display included (§2.2)

live(value):
  return null if value is a deletion marker else value
```

**One act, one version `[MUST]`.** A version is a claim about the tree that a writer made, and a transcription moves the tree from one version to another, so the only version it records is the one it names. `merge`, the `pull` that wraps it, `cherry-pick` and `revert` (each a *transcription*) apply their bindings with auto-version suppressed for their own prefix, inside the per-prefix serialization §6.1 requires. **Head, and the active branch, advance once, after the last binding lands.** Intermediate versions would each bind the paths not yet applied to the deletion marker, which a later merge reads as deletions somebody made, and they cost Θ(N²) for N paths.

- **Each binding is conditional, on first apply and on completion `[MUST]`.** Path *p* is bound only if it still holds the value the transcription read from the head it replaces (`from`'s trie). It is skipped if it already holds the target's value. Otherwise the live write is left alone. Under `.conflicts/` the rule is §2.2's: a present record is replaced or unbound without the condition, and an absent one is left alone. Other writers during the apply are serialized behind it (§6.1), and their writes are captured by the next auto-version emit.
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

**Independent merges across peers.** Two peers that go in over the same writes produce the same version (§3.6), and no other. A peer's own resolution on top of it is that peer's write (§5.1).

**A fast-forward shows the conflicts its version holds.** The records travel in the version (§2.2), so a peer that fast-forwards to another's sync merge holds the same records, and the transcription binds them in its live tree. It records nothing of its own.

#### 4.4.5 resolve

Close the conflict at a path, in the live tree, by one of §2.2's first two acts: accept what is shown, or take another entity the unit shows.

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
               ; The entity to keep at the path: one the unit binds, at the
               ; path or at a kept copy (below). Absent: unbind the path.
  }
}
```

**`resolve` `[MUST]`.**

- **The conflict is the record** the live tree transcribes at `{prefix}.conflicts/{path}` (§2.2). None there answers `404 no_conflict`.
- **`resolved` is admitted only where it is bound at `path` or at a kept copy of the unit**, and, for a principal, where the principal may `get` it there. Otherwise `404 resolved_not_found`, exactly as for a hash not held. The first half holds for every caller, the peer's own act included: it is what `resolve` means, a choice among what the unit shows. The second half is the core's readability rule (`ENTITY-CORE-PROTOCOL` §6.8), which the peer's own act is not judged by. **§2.2's third act, an edit, is a `put` at `path`** and needs no `resolve`.
- **The act** binds `path` to `resolved` (or unbinds it, for none), and unbinds the record and the unit's kept copies, in one act. **Nothing is minted.** The next version records it: the absent record is a write to `path` (§2.2), and its marker at `.conflicts/{path}` closes the conflict at every peer that receives that version.
- **`resolve` ends displays. It never ends a write.** A kept copy is the unit's while it binds the frontier entity its name was made from (§2.2); a copy a person edited is that person's write, and `resolve` leaves it bound.
- **`remaining_conflicts`**, and `status`'s count, are the records under `.conflicts/` at the paths the principal may read.

```
handle_resolve(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  path = params.data.path
  record = tree.get(prefix + ".conflicts/" + path)
  if record is not a system/revision/conflict:
    return error(404, "no_conflict", "No conflict at " + prefix + path)
  unit = {path} ∪ kept_copies_of(record, prefix)     ; copies binding a frontier entity (§2.2)
  if params.data.resolved is not null:
    if not (params.data.resolved is bound at some member of unit
            and (is_peer_own_act(ctx) or readable(ctx, that member))):
      return error(404, "resolved_not_found")
  ; One act, under the caller's capability (§9.5)
  tree.put(prefix + path, params.data.resolved)         ; null unbinds
  tree.put(prefix + ".conflicts/" + path, null)
  for copy in unit - {path}:  tree.put(prefix + copy, null)
  return {
    type: "system/revision/resolve-result",
    data: {path: path, resolved: params.data.resolved,
           remaining_conflicts: count_readable_records(ctx, prefix)}
  }
```

**Post-resolution commit.** The resolve operation does not create a version. The caller commits to record the resolved state, or, under `auto_version: true`, the writes resolve makes are captured automatically; either way the version binds the marker at the record (§2.2).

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
- **Behind `since`** is each member and every version reachable from one by parent links. The returned set is the versions reachable from the walk's start and behind no member. `since` names what the caller **holds**, so it is read by ancestry and not by §3.4's *at or behind*, which says where a version's content is: a caller that holds every member of a derived version's cover does not thereby hold the derived version's own entry.
- **A member that is not a version of the prefix's history** is a watermark the responder cannot place, and **it is dropped alone `[MUST]`**: the walk runs from the rest. With no member left the walk runs as if no `since` were given. `has_more` stays exact. It is not a fault, and it costs only versions the caller already holds; a caller that names its pointer's cover (§4.4.8) gives the responder members it can place.
- **`frontier`:** each listed version must be a version of the prefix's history, or the answer is `404 version_not_found`. **A listed version is returned even when it is behind `since` `[MUST]`. The walk from it still stops at `since`.** A responder never refuses an explicit ask because it judges the caller to hold the version: the caller knows what it holds, and `since` is only its summary of that.
- **`has_more` is true exactly when** a version reachable from the walk's start, and either listed in `frontier` or behind no member of `since`, was not returned.
- **The order `[MUST]`.** The responder returns versions so that each comes after every walked version that names it as a parent. Then no returned version is an ancestor of an unreturned one, and no `frontier` page repeats a version. Breadth-first in Kahn's order over the walked set is the reference. §3.2's freedom of traversal order stands for `log`.
- **The frame budget.** The responder returns versions in that order while they fit in one frame, and at least one. A cut sets `has_more`.
- **A prefix that has a history and no head** (a follower that fetched and never went in) is served: `frontier` is checked against the history, the walk runs, and the answer's `head` is absent.

**Client mode `[MUST]`.** With `remote`, this peer fetches from that remote, then `fetch-entities` until every entity the fetched versions' tries name is held, as `pull`'s fetch half does (§4.4.8: every page, the same answers on failure).
- **It is authorized as `pull` is:** a caller holding only `fetch` is refused `403 capability_denied` before any outbound act. A grant of `fetch` is for reading this peer's history, and must not make this peer dial a third peer and write its references.
- **A `frontier` its caller supplied** was declared by no version the remote served, so a `404 version_not_found` to it is the remote answering with an error: `502 remote_refused`, `remote_status` 404, `remote_code` `version_not_found` (§4.4.8's table). Only a frontier a served version declared is an `incomplete_walk`.
- **The remote's prefix `[MUST]`.** The prefix sent to the remote is `remote_prefix`, or else `prefix` **as the caller gave it, never resolved here**. The remote resolves it in its own frame (core §1.4): a peer-relative prefix names the remote's own subtree at that path, and an absolute one names that path as the remote holds it. Resolving it first would ask the remote for its copy of this peer's subtree, a different prefix with its own history. The same holds for `pull` (§4.4.8) and `push` (§4.4.9).
- **It binds nothing in the live tree and does not move `head`.** It writes only the content store and the remote pointer `system/revision/{H}/remotes/{peer_id}` (§3.1), to the head the remote answered, **after the trie of every version the operation makes reachable is admitted**, ancestors included. **A derived version's tree is admitted by computing it from its parents, never by fetching it** (§3.7), oldest first; only an unchecked one, whose parents lie beyond a shallow boundary, is fetched.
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
2. Validates `snapshot` is a trie root referenced by a version in this prefix's DAG. A receiver computes a derived version's tree (§3.7) and asks only for writing versions' trees, which stay reachable from every later head.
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
- **Where to start.** A `pull` whose caller passes no `since` passes, as `fetch`'s `since`, **its remote pointer's cover** for `remote` in this prefix's history (§3.4), where it holds one `[MUST]`. A derived version the remote has since replaced is in no reference's reach there, so the pointer itself may be a member the remote cannot place; its cover's members never are. A caller that passes a `since` gets that `since`.
- **A derived head the remote replaced `[MUST]`.** A tree `pull` must fetch is a writing version's, or an unchecked derived version's (§3.7). Where the remote answers `404 snapshot_not_found` for an unchecked derived version's tree, the remote replaced that head between `fetch` and `fetch-entities`: `pull` re-reads the remote's head and fetches again, **at most three times**, then answers as the table below says. *Not claimed:* that a shallow follower keeps up with a remote that goes in faster than one round trip.
- **Every page.** `pull` repeats `fetch` with `frontier` set to the parents named by received versions that are neither received nor in the local history, while `has_more` holds, and merges only after the last page. How many pages a puller asks for is its own resource policy; a `pull` that stops has refused nothing and writes no reference.
- **Deepening.** At `409 shallow_history` from its merge (§3.4, §3.5), `pull` asks the remote's `fetch` for a `frontier` page of the boundary's unheld parents, with no `since`, reads every page, and merges again. The remote pointer stays at the head the first page named. **One deepen per boundary:** if after every page the same boundary still decides, the answer is `502 incomplete_walk`, `missing_hash` the smallest unheld parent and `declared_by` the boundary.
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

**Remote integration.** The remote peer receives the envelope containing version entries, trie nodes, and data entities. The remote stores the entities in its content store, validates the version DAG chain, and integrates the new head — fast-forward if the pushed head covers the remote's current head (the remote's head is at or behind it, §3.4), or a sync merge if the remote has diverged (concurrent push from another peer), each after §3.7's check of what the pushed history computes.

The remote does not need a separate `integrate` operation — the existing `merge` operation handles both fast-forward and the sync merge. The push envelope provides the entities; the merge operation provides the integration logic.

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
- Under `.conflicts/`, the target's records are bound and any other there unbound, as every transcription binds them (§2.2), whether or not head moves: checkout makes the live tree the version it names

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

Apply a specific version's changes to the current tree state: what the version changed relative to its parent, applied on top of the local head as the caller's own write.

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
    prefix:   {type_ref: "system/tree/path"}
    version:  {type_ref: "system/hash"}
               ; Version whose changes to apply
    parent:   {type_ref: "system/hash", optional: true}
               ; Parent version hash the change is read against.
               ; MUST be one of version.data.parents.
               ; Default: version.data.parents[0] (first in sorted order).
               ; Required when cherry-picking a merge version (2+ parents).
    strategy: {type_ref: "primitive/string", optional: true}
               ; "source-wins" | "target-wins": the caller's decision at each
               ; path that needs one (below). Validated as merge's (§4.4.4).
  }
}
```

**Algorithm.** The pick reads the change between the **ancestor**, the chosen parent's trie, and the **applied** trie, the picked version's, and applies it on top of the local head (*A pick*, below).

```
handle_cherry_pick(ctx, params):
  prefix = resolve(params.data.prefix, local_peer_id)
  prefix_hash = prefix_hash(prefix)
  target = content_store.get(params.data.version)

  ; Validate
  if target is null: return error(404, "version_not_found")
  if len(target.data.parents) == 0:
    return error(400, "no_parent", "Cannot cherry-pick an initial version")
  validate_pick_strategy(params.data.strategy)            ; 400 invalid_strategy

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

  r = pick(ctx, prefix, local_head, ancestor: parent.data.root, applied: target.data.root,
           strategy: params.data.strategy)
  r.source = params.data.version
  return r with status "cherry_picked" in place of "applied"
```

#### 4.4.16 revert

Undo a specific version's changes: the inverse of what the version changed relative to its parent, applied on top of the local head as the caller's own write.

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
    prefix:   {type_ref: "system/tree/path"}
    version:  {type_ref: "system/hash"}
               ; Version whose changes to undo
    parent:   {type_ref: "system/hash", optional: true}
               ; Parent version hash the change is read against.
               ; MUST be one of version.data.parents.
               ; Default: version.data.parents[0] (first in sorted order).
               ; Required when reverting a merge version (2+ parents).
    strategy: {type_ref: "primitive/string", optional: true}
               ; "source-wins" | "target-wins", as cherry-pick's (§4.4.15)
  }
}
```

**Algorithm.** Revert is the inverse of cherry-pick: the **ancestor** is the reverted version's trie, and the **applied** trie is its chosen parent's. It validates its params as cherry-pick does, then runs *A pick* with those two tries, answering `reverted` with `reverted` naming the version.

**A pick `[MUST]`** (`cherry-pick` and `revert`). A pick mints a version whose one parent is the local head, so it is a writing version, and **every binding it makes that differs from the local head is a write, the caller's.** A pick adds no history beside the local head, so nothing it reads is concurrent with anything: **a pick makes no conflict.**

- **The pick writes `p`** where the entity it would bind at `p` (the applied trie's, the deletion marker included) differs from what the local head's version binds there, at a path the ancestor and applied tries bind differently.
- **A path the pick writes needs the caller's decision** where the local head binds there an entity other than the ancestor binds, or **the local head holds an open conflict there.** A path the pick does not write needs no decision, even over an open conflict: nothing is written there, so the conflict stays open (§2.2).
- **The caller decides by `strategy`.** **`source-wins`** binds what the pick applies and closes an open unit there: its record and its kept copies end, as `resolve` ends them (§4.4.5), and the version binds the marker at the record (§2.2). **`target-wins`** leaves the path as the local head binds it, and an open conflict there stays open. No other value is admitted for a pick (`400 invalid_strategy`).
- **With no `strategy`, a pick that meets such a path writes nothing.** It answers `200` with `status: "undecided"`, no `version`, and in `conflicts` the paths that need a decision **that the principal may read**; where it may read none, `conflicts` is absent. The peer's own act names every path. One act, one version (§4.4.4), or none.
- **A pick does not apply a record, or a kept copy of a unit open in the ancestor or the applied trie.** Every other path, whatever its name, is a file and is applied.
- **A pick reads no rule record and runs no handler**: the rule decides a frontier (§3.5), and a pick makes none. **It binds no record and writes no kept copy.**
- **A pick that writes no path mints no version** and leaves the head where it is. It answers its applied word (`cherry_picked`, `reverted`) with no `version`.
- **In the live tree,** a kept copy a person has edited and not yet committed is that person's write, and the pick leaves it, as every binding of a transcription is conditional on the value it read (§4.4.4).

```
pick(ctx, prefix, local_head, ancestor, applied, strategy):
  head = trie_bindings(local_head)
  A = trie_bindings(ancestor); P = trie_bindings(applied)
  writes = {}; undecided = []
  for p in paths(A) ∪ paths(P):
    if A.get(p) == P.get(p): continue                     ; not in the change
    if is_record(p) or is_kept_copy_of_open_unit(p, A, P): continue
    if P.get(p) == head.get(p): continue                  ; nothing to write
    needs = head.get(p) != A.get(p) or holds_open_conflict(local_head, p)
    if needs and strategy is null:   undecided.append(p); continue
    if needs and strategy == "target-wins": continue
    writes[p] = P.get(p)                                  ; source-wins, or no decision needed
    if holds_open_conflict(local_head, p):
      end_unit(writes, local_head, p)                     ; record → marker, copies unbound
  if undecided:
    return {status: "undecided", conflicts: readable(ctx, undecided) or absent}
  if writes is empty:
    return {status: "applied"}                            ; no version
  version = {type: "system/revision/entry",
             data: {root: build_trie(apply(head, writes)), parents: [local_head]}}
  version_hash = content_store.put(version)
  (sets, unbinds) = version_transcription_diff(local_head's root, version.data.root)
  if transcribe(prefix, local_head, version_hash, sets, unbinds) == STALE:
    return {status: "stale_local_head_retry"}
  return {status: "applied", version: version_hash}
```

**Partial application.** As for merge (§4.4.4): one act, one version, completed or rolled back from its record. A stale head answers `200` with `status: "stale_local_head_retry"` and no `version`.

**Merge versions.** When cherry-picking or reverting a merge version (2+ parents), the caller MUST specify which parent to use via the `parent` parameter. Unlike Git's `-m 1` default and its default of reversing against the first parent, the entity system does not assign semantic ordering to hash-sorted parents. Requiring explicit selection avoids silent semantic confusion.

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
| V4 | *Retired in 4.0*: `merge_order` is removed, since no merge orders sides by it (§2.2, §5). A config carrying it is not refused, and the member is not read | — | — |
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

Canonical write path for the merge-config namespace (`system/revision/config/merge/{path,type}/*`). Validates and writes per-path or per-type merge-config entries, enforcing the §2.3 strategy-rejection contract at config-write time. These entries are the peer's own configuration: they decide only in its own resolution (§5.1), never in a sync merge.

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
                ; "stale_local_head_retry",
                ; "remote_empty"  (v3.13 — pull only; the remote has no versions
                ;                  at the requested prefix. `version` absent.)
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the head after the merge (absent for
                ; already_in_sync, already_ahead and stale_local_head_retry)
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; Trie-relative paths the merge computes open (§3.6 step 4)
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
                          ; Records under the prefix's .conflicts/ after this
                          ; resolution, at the paths the caller may read (§4.4.5)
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
                ; "cherry_picked", "undecided", "stale_local_head_retry"
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the new version created. Absent for
                ; stale_local_head_retry, undecided, and a pick that writes
                ; nothing (§4.4.16, A pick)
    source:    {type_ref: "system/hash"}
                ; Content hash of the cherry-picked source version
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; On undecided: the paths that need a decision, that the
                ; caller may read
  }
}

system/revision/revert-result := {
  fields: {
    status:    {type_ref: "primitive/string"}
                ; "reverted", "undecided", "stale_local_head_retry"
    version:   {type_ref: "system/hash", optional: true}
                ; Content hash of the new version created. Absent for
                ; stale_local_head_retry, undecided, and a pick that writes
                ; nothing (§4.4.16, A pick)
    reverted:  {type_ref: "system/hash"}
                ; Content hash of the reverted version
    conflicts: {array_of: {type_ref: "system/tree/path"}, optional: true}
                ; On undecided: the paths that need a decision, that the
                ; caller may read
  }
}
```

---

## 5. Merge Strategy Framework

### 5.1 What Decides an Open Frontier

A frontier of several writes holding more than one entity (§3.5) is decided in one of three places, and **each reads only what its party may decide from**:

| where | reads | decides |
|---|---|---|
| **a sync merge** (§3.6) | the rule record in the state (§2.3a), else the default | every peer holding the same writes, alike. Nothing is a write |
| **a merge a person asks for** (§4.4.4, per-call values) | the call, then the sync merge's answer | that person's write, on top of the sync merge |
| **a peer's own resolution** | the peer's own configuration (§2.3, §4.4.18) | that peer's write, on top of the derived version |

**In a sync merge `[MUST]`.** At an open frontier `F` at `p`, with per-path base `B` (§3.5), the sync merge applies **the first valid entry of the rule record whose `pattern` matches `p`**, and where no entry matches or no record is bound, the default `three-way` with `preserve-on-conflict`. It never reads peer-local configuration and never dispatches a handler.

| the entry decides by | the state at `p` |
|---|---|
| `F` holds a delete and an edit | the entry's `deletion_resolution` (default `preserve-on-conflict`), as §2.3's table: **`preserve-on-conflict`** removes the deletes from `F` and decides on the edits (one edit: bound, no record) · **`deletion-wins`** the canonical deletion marker, no record · **`three-way-fallthrough`** an open conflict · **`deterministic`** the lowest of `F`'s entity hashes and the canonical marker's, no record |
| `three-way` (the default) | the field merge (§5.2). Resolved: its entity, no record. Otherwise an open conflict |
| `keep-both` | the field merge first. Where it leaves conflicts only on fields `keep_both_fields` does not name: one entity, each such field from the edit the display shows (§2.2). Otherwise the display, with the copies beside |
| `manual` | an open conflict, even where the field merge would resolve it |
| `lww`, `source-wins`, `target-wins` | an open conflict. `lww` has no comparison basis (§2.3). A sync merge has no source and no target |

**A merge a person asks for `[MUST]`.** `merge` or `pull` with a per-call value is the sync merge followed by **the caller's decisions** at the conflicts it leaves open:

- **The relationship is read first** (§4.4.4). In sync or ahead, nothing is decided, minted, moved or written, and the answer is `already_in_sync` or `already_ahead`, whatever the call carries. Where the local head is behind, the cover has one member and something comes in: the decisions run over the conflicts the remote's state holds open, and a call that decides nothing fast-forwards.
- **`source-wins` / `target-wins` take one side's frontier writes where they bind one entity** (the marker for a delete): the writes reachable from the remote head and not from the local one, or the other way. Where that side holds none, or several entities, the conflict stays open. Sides are read by reachability, never by an order of entities.
- **Any other per-call value outranks the rule record's at the paths left open**, and decides only where the rule with that value in it decides without a record. Elsewhere the conflict stays open. **A per-call value never reaches a path the sync merge decided.**
- **A decision is a write.** The version is writing, its parents are `sorted(N)`, it binds the marker at each decided record (§2.2), and the decided unit's kept copies are unbound. A decision that keeps what the sync merge already showed is a write too, since it closes the record. **Nothing decided, no version:** the answer is the sync merge's.

**A peer's own resolution `[MUST]`.** After a sync merge that minted a derived version (a cover of two or more members), a peer whose own configuration resolves an open conflict the sync merge left binds the result in **a version on top of the derived one**: one parent, the derived version; no mark; a write. It is minted in the same going-in, so the live tree and a mirrored disk see one change.

- **Which configuration.** The per-type entry for the frontier's entities (each entity's type, in content order, until one decides), then the most specific per-path entry (`pattern_specificity`, below): a built-in strategy, or `handler` (§5.3).
- **A configuration never answers a resolution.** It resolves an open frontier at `p` only where **no member of the frontier is a resolution** (§3.5); otherwise `p` stays open at that peer for a person. A configuration's own write is a resolution, so each peer's configuration writes at most once per frontier of non-resolutions, and two configurations that disagree end with one open conflict naming both resolutions. A person's resolution and a configuration's are not told apart: a configuration never overrides two people who disagree.
- **What it is handed.** A handler is dispatched only where `F` holds exactly two entities and `B` has at most one member: `local` is the entity whose floor-format content hash is lower, `remote` the other, and `base` is `B`'s member or absent (§5.3). Two peers with one configuration then mint one write. A frontier holding a delete is decided by the peer's own `deletion_resolution` and is never handed to a handler. `source-wins`, `target-wins` and a configured side order leave the path open: a going-in has no caller-chosen side.
- **A handler's answer is one of three `[MUST]`.** A `system/revision/merge-response` with `resolved: true` naming an entity the peer holds **decides**. One with `resolved: false` is **none**: the handler decided from its input that it resolves nothing, every peer serving it decides alike, and the next entry is tried. **Anything else ends the cascade at that entry, and no later entry is tried for that path**: a handler the peer does not serve, a dispatch refused or failed with any status, a response that is not a well-formed `merge-response`, or `resolved: true` naming no entity or one the peer does not hold. Each depends on the peer, never only on the handler's input: a peer that fell through on one would write a resolution that a peer whose handler answered does not, and the person would inherit a conflict between the two. A handler that is handed nothing is not dispatched, and the next entry is tried.
- **A missing handler stops nothing.** A peer without the handler shows that one path open, every other path keeps syncing, and the conflict closes there when a resolution from a peer that has the handler arrives, since it descends from the whole frontier.
- **Authority.** The version entry and head are written under the revision handler's own grant; every binding under the caller's capability, or as the peer's own act when the peer goes in on its own (§9.5).

**Path argument scope.** The `path` a rule matches is trie-relative — the path within the version trie, not the absolute tree path. Merge configs stored at `system/revision/config/merge/path/{name}` are global (not prefix-scoped), but their `pattern` field matches against trie-relative paths. A config with `pattern: "*"` matches all paths within any prefix. A config with `pattern: "docs/*"` matches `docs/` subtrees under any prefix. Per-type config is inherently path-independent.

**Wildcard scope is a peer-wide change — review accordingly** *(guidance)*. A wildcard config (`pattern: "*"`) with a conflict-suppressing strategy rewires this peer's own resolution for every prefix and every future going-in on the peer, including prefixes that do not exist yet. Installing one is a **peer-wide configuration change** and SHOULD be reviewed as any other peer-config write. A resolution it makes is a version of its own on top of the derived one, so it is visible in the history as this peer's write.

**The default field merge runs within one type `[MUST]`.** The field merge (§5.2) runs only when the per-path base and every write in the frontier have one type; otherwise the path is not resolved by it, and a cross-type merge is a handler's to configure.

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

This complements the per-path merge config. In a peer's own resolution, type-based config takes priority over path-based config (§5.1).

**Custom merge handlers are not limited to same-type conflicts.** The handler receives entity hashes and can inspect the entities directly — including their types. A handler configured for one type can handle cross-type conflicts, structural type compatibility, or any domain-specific logic. The configuration maps type → handler; the handler decides what it can resolve.

**Merge handlers can maintain their own state.** The `merge-request` provides base, local, and remote entity hashes. A handler can store operation logs, merge metadata, or convergence state as separate entities in the tree — the merge handler has full tree access through its dispatch context. This supports both stateless merge (compute result from three inputs) and stateful merge (maintain state across merges, e.g., CRDT convergence data, text diff history, schema migration records).

**A handler is deterministic in its input.** A handler's result is a peer's own write, so it need not be associative or commutative. **It needs to be deterministic in its input** for two peers with one configuration to mint one hash, not for any write to be kept.

### 5.2 Built-in Strategy: Three-Way Merge

**The field merge `[MUST]`.** It runs when the per-path base `B` (§3.5) has exactly one member, and that member and every write in the frontier `F` are one type with map `data`. For each key, take each write's state `(present, value)` (absent is a state of a key, not a value, and null is a value; values are equal when their ECF encodings are byte-equal), and collect the distinct states that differ from `B`'s. **None: `B`'s state. Exactly one: that state. More than one: the key conflicts.** The merge resolves when no key conflicts. It reads the set, never an order, so it needs no sort; for two writes it is the classic three-way field merge, key for key. An empty `B` (a create against a create), or a `B` with more than one member, leaves the conflict open.

```
field_merge(B, F):
  ; B: the per-path base's entities; F: the frontier's edits (deletes excluded)
  if len(B) != 1: return UNRESOLVED
  base = B[0]
  if not all(e.type == base.type for e in F): return UNRESOLVED
  if not (is_map(base.data) and all(is_map(e.data) for e in F)): return UNRESOLVED
  merged = {}
  conflicts = []
  for key in keys(base.data) ∪ ⋃ keys(e.data) for e in F:
    b = state(base.data, key)                       ; (present, value)
    changed = { state(e.data, key) for e in F } - {b}
    if len(changed) == 0:   chosen = b
    elif len(changed) == 1: chosen = the one member of changed
    else:                   conflicts.append(key); continue
    if chosen.present: merged[key] = chosen.value     ; a removed key stays absent
  if conflicts: return UNRESOLVED(conflicts)
  return {type: base.type, data: merged}            ; stored only by a merge that applies
```

The merged entity binds a key exactly when the chosen state binds it, with that value, so a key one write removed and the others left unchanged is absent from the merged data. A write that bound a key to null and one that removed it wrote two different entities, and that is a conflict. A dry run stores no merged entity.

### 5.3 Custom Merge Handlers

In a peer's own resolution (§5.1), where the peer's configuration names `strategy: "handler"`, the revision handler delegates:

```
EXECUTE <handler_path>  operation: "merge"
  params: {
    type: "system/revision/merge-request"
    data: {
      base:     <the per-path base's one entity, or absent>
      local:    <the frontier entity whose floor-format hash is lower>
      remote:   <the other>
    }
  }
```

```
system/revision/merge-request := {
  fields: {
    base:   {type_ref: "system/hash", optional: true}  ; the per-path base's one entity (§3.5)
    local:  {type_ref: "system/hash"}                   ; the lower floor-format hash
    remote: {type_ref: "system/hash"}                   ; the other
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

A custom merge handler can implement any algorithm: text diff3, a CRDT computation, semantic merge for domain-specific entity types. Its result is bound as the peer's own resolution, a write, and is never fed into a sync merge.

**Dispatch authority — the merge handler runs under the *caller's* capability `[MUST, v3.11]`.** The delegated `EXECUTE` is authorized by the capability of the caller whose merge triggered it, or is the peer's own act when the peer goes in on its own (§9.5), **never** by a grant belonging to the revision handler or to the author of the merge config. An implementation MUST NOT widen authority across this delegation.

> **Rationale.** The handler path is application code named by whoever wrote the merge config, and merge
> configs are global (§3.1.1) — so the config author, the handler, and the merging caller may be three
> different principals. Dispatching under the revision handler's own grant would let a config author reach
> paths the merging caller cannot, triggered by a third party's ordinary merge, with no capability the
> affected peer ever granted appearing in the chain. Only the caller's authority is one that peer consented
> to. This introduces no new machinery: it is `ENTITY-CORE-PROTOCOL` §6.8 applied to this delegation
> (*"caller-specified paths … the caller's capability is the authorization"*). It is a MUST rather than a
> SHOULD because the two readings diverge across a peer boundary and the divergent one fails **open**.

### 5.4 CRDT as Merge Strategy

A CRDT merge handler, dispatched in a peer's own resolution (§5.1), receives the base and the two concurrent entities. It:

1. Computes operations from base → local
2. Computes operations from base → remote
3. Applies both operation sets to a CRDT instance
4. Extracts the merged state
5. Returns a regular entity (not CRDT state)

No CRDT metadata persists. The merged entity is a normal entity, bound as a write. This follows the Eg-walker principle: CRDT is a computational artifact during merge, not a storage format.

### 5.5 The Cost of Going In

A sync merge reads a frontier only at the paths where the cover's members differ, or where one of them binds a record for the path (§3.5). The trie lets it find those paths as a diff does (`EXTENSION-TREE` §5): a subtree whose node hash is the same in every member is skipped whole, so the members are compared in O(changes × depth), not O(paths).

**A going-in costs the paths whose cover members differ and the walks below them, never the whole history once per path `[SHOULD]`.** The means:

- **Each version's writes are kept by its hash**, computed once, from one diff of its tree against its base state, and only from a complete read (§3.7).
- **A per-path base is found as a merge base is:** paint down from the frontier's members, newest first, and stop at the first writes every member reaches. Collecting every write below each member is quadratic on a file saved at every version.

It is a `[SHOULD]` because two kernels that skip it agree on every root: cost is not visible on the wire. *Not claimed:* that a going-in is independent of history length. A frontier walk goes down to the path's last write, and finding the paths that hold a record reads a member's tree. A kernel may keep each version's open paths by hash, as it keeps its writes.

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

**Auto-version's records `[MUST]`.** An auto-versioned version is a writing version: it binds under `.conflicts/` what §2.2's equation says, its parent's records less the units the write touched, with the marker at each such unit's record, never what the live tree holds there. **It binds nothing in the live tree under `.conflicts/`**: a binding there would be a write made inside its own trigger, at paths the triggering writer never asked to write and need not hold `put` on. What it leaves decides nothing (§2.2). The next `commit` or `checkout` keeps the live tree in step, whether or not it moves the head, and so does the next `merge` that moves it; a `merge` with nothing coming in writes nothing (§2.2).

A merge of N paths under auto-version produces **one version, the multi-parent `V_merge`**: the merge applies its bindings with auto-version suppressed for its own prefix and advances head once, after the last binding (§4.4.4, *One act, one version*). No intermediate version is recorded. An intermediate would bind the paths not yet applied to the deletion marker, which a later merge reads as deletions somebody made, and two-way sync would carry them to the other peer. Writes other writers make during the merge are serialized behind it and captured by the next auto-version emit, descending from `V_merge`.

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
| `diverged` | both changed | go in by the sync merge (§3.6), when it chooses |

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

**Bidirectional sync.** If A and B both want to follow each other, each peer sets up its own subscription. Each peer fetches what it doesn't have, goes in per its local choice, and advances head; two peers that go in over the same writes compute the same version (§3.6). Loops terminate because a derived version writes nothing, so a head moves only when the writes under it grow (§3.6, *It ends*), and re-fetching a version already in the content store is a no-op.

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
- **Going in decides nothing**: the sync merge's version is a function of the cover and the history under it (§3.6). The next exchange sees it in sync, or a fast-forward.

**Non-concurrent case.** When only one side has new changes, sync converges in a single round: the behind peer fast-forwards.

**Concurrent case.**

```
1. A commits V_a (parent V0). B commits V_b (parent V0).
2. Both peers follow each other via the §6.3 composition and exchange concurrently.
3. A goes in → D = {root: state(N), parents: sorted([V_a, V_b]), derived: true}
4. B goes in → the same D: one cover {V_a, V_b}, one state, one hash
5. check_relationship returns in_sync. Converged. No additional round needed.
```

**The guarantee `[MUST]`.** Any number of peers that hold the same writes hold the same version, whatever order and whatever pairs they met them in (§3.6): **one cover, one version; no write lost; order and topology do not enter; it ends.** Each path is decided by its own writes, so a criss-cross, a ring and a mesh need no merge base and no rule about which pair met first. Two things sit outside it, by construction:

- **A peer's own resolution** (§5.1) and **a merge a person asks for** (§5) are writes. Two peers with one configuration mint one resolution; peers whose writes differ hold an open conflict between them, which a person closes. Writes are never lost to them.
- **Code that decides a path** runs only in a peer's own resolution. A sync merge reads only the writes and the rule record inside them, so no peer-local setting splits it.

*Not claimed:* that peers that are not connected agree, or that a conflict closes without a person.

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

The resolve operation (§4.4.5) modifies the live tree (binds the chosen entity, unbinds the record and the unit's kept copies) but does NOT create a new version. Resolved-but-uncommitted state is working copy — it is not captured in the version DAG until a commit, and other peers still show the conflict until a version that closes it reaches them. If the peer crashes after resolving but before committing, the next commit still records the resolution: the absent record is the accept (§2.2).

### 8.5 LWW and Clock Skew

`lww` (last-write-wins) has no specified comparison basis, and it leaves a conflict open (§2.3). The version entry carries no timestamp. A prefix that wants the latest save to keep the name uses `keep-both` with `keep_both_order` over a field its entities carry (§2.3); a peer that wants a timestamp to decide uses its own resolution with a handler (§5.1, §5.3), whose result is a write.

### 8.6 Version Retention

**A retained version is retained whole `[MUST]`.** The *closure* of a version is the version entry, the trie root it names, every trie node reachable from that root, every entity a trie bucket names, and every entity reached from any of those through a value its type declares as `system/hash`, at any depth of the type: a field, an element of an `array_of`, a value of a `map_of`, or a field of a nested structure. This applies recursively. It includes a file's blob and a blob's chunks. **The version entry's own `parents` are not followed**: ancestry decides which versions are retained, and closure decides what retaining one means. A peer MUST NOT collect any member of the closure of a version it retains. A member it does not hold is not recoverable, and a host reports a version naming one as **not recoverable**, never as kept.

**A member whose type the peer cannot resolve is not a member that names nothing.** A peer that cannot read a closure member's type cannot compute what it references, and MUST NOT collect on that basis what the member might name. In practice this suspends collection under that version until the type resolves; a host that collects says so when it is suspended.

**Which versions are retained.** Every version named by a head, branch, tag or remote pointer (§3.1) is retained. Its ancestors, reached through `parents`, are retained unless the peer **bounds its history**. A peer MAY cease retaining ancestors beyond a bound it chooses. The oldest version it keeps is then a **shallow boundary**, exactly as after a `fetch` with `depth` (§4.4.6), and the merge base (§3.3) is never guessed across it. A bound:

- **cuts by ancestry only.** It never removes a member of a retained version's closure, and a member shared with a retained version is retained however old the version that introduced it;
- **never rewrites a version and never moves a pointer.** Changing an entry's `parents` changes its hash and every descendant's (§2.1). A bound is a retention floor, not a truncation instruction (cf. `EXTENSION-HISTORY` §3.3);
- **never cuts a merge base.** For every remote pointer this prefix holds, the merge base of the head with that pointer, and every version from it to the head, is retained, so every write a going-in finds in a frontier where the cover's members differ is held (§3.5). A per-path base below it may lie beyond the bound, and that walk then answers `409 shallow_history`, never a guess: what a walk may read at a boundary is §3.5's *At a shallow boundary*. §4.4.4's deletion-marker test reads the target version's own trie, where markers carry forward (§6.1), so it needs nothing older than the merge base;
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

When a peer acquires versioned data about a namespace from two sources with independent version histories (no common write), going in is the sync merge as for any two heads (§3.6): each path's frontier is taken over the union of the two histories, and every path the two bind differently is decided by the rule. The derived version joins the two DAGs for all subsequent syncs. Whether a standing follow may join two unrelated histories without a person is the follower's consent (§6.3).

To keep the joined conflicts few, **sync from the authoritative source first**: if all peers sync from the namespace owner, their writes share a history.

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
| commit (records) | `{prefix}.conflicts/{path}`, keeping the live tree in step (§2.2) | Caller capability | Caller capability |
| merge (bindings), its records and kept copies included | `{prefix}/{path}` per binding; `{prefix}.conflicts/{path}` | Caller capability | Caller capability |
| merge (head pointer) | `system/revision/{H}/head` | Handler grant | Handler grant |
| a peer's own resolution (bindings) | `{prefix}/{path}` per binding (§5.1) | Caller capability, or the peer's own act | Caller capability |
| checkout (bindings) | `{prefix}/{path}` per restored binding | Caller capability | Caller capability |
| checkout (head pointer) | `system/revision/{H}/head` | Handler grant | Handler grant |
| branch | `system/revision/{H}/branches/{name}` | Handler grant | Handler grant |
| tag | `system/revision/{H}/tags/{name}` | Handler grant | Handler grant |
| fetch, client mode, and pull (remote pointer) | `system/revision/{H}/remotes/{peer_id}` | Handler grant, after the caller's `pull` authority is checked | Handler grant |
| push (remote pointer) | `system/revision/{H}/remotes/{peer_id}` | Handler grant | Handler grant |
| merge, pull, cherry-pick, revert (`applying` record) | `system/revision/{H}/applying` | Handler grant | Handler grant |
| config (prefix config) | `system/revision/{H}/config` | Handler grant | Handler grant |
| config (tracking config) | `system/tree/tracking-config/{name}` | Handler grant | Handler grant |
| resolve | `{prefix}/{path}`, `{prefix}.conflicts/{path}` and the unit's kept copies (§4.4.5) | Caller capability | Caller capability |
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
| Version entries contain `root`, `parents`, and `derived` only where it is true (§2.1) | MUST |
| `parents` array sorted by hash value (lexicographic binary comparison) | MUST |
| Support core operations: `commit`, `log`, `status`, `merge`, `resolve`, `fetch`, `fetch-entities` | MUST |
| Each path is decided by its own writes; going in is the sync merge, which decides nothing and is marked `derived` (§3.5, §3.6) | MUST |
| A sync merge decides an open frontier by the rule record in its state, else the default `three-way` and `preserve-on-conflict`; the field merge reads the frontier as a set (§5.1, §5.2) | MUST |
| Peer-local configuration decides only in the peer's own resolution, a write on top of the derived version, and never answers a resolution (§5.1) | MUST |
| Support per-path merge configuration | SHOULD |
| Support per-type merge configuration | SHOULD |
| Support custom merge handler delegation | SHOULD |
| Compute prefix hash via `content_hash("system/tree/path", absolute_prefix)` | MUST |
| Resolve prefix to absolute via standard path resolution (ENTITY-CORE-PROTOCOL.md §5.4) in all operations | MUST |
| A derived version's parents are its cover; before going in, a peer checks each derived version and each writing version's records it has not checked, and answers `409 derived_mismatch` on a difference (§3.7) | MUST |
| A receiver computes a derived version's tree from its parents, in order, and a read it cannot make answers `502 incomplete_walk` (§3.7) | MUST |
| A conflict is recorded at `.conflicts/{path}` inside the prefix and travels in the version; a writing version's records are its base state's, less the units it writes (§2.2) | MUST |
| The display: an edit at the path, by `keep_both_order` or the smallest content hash; kept copies under `keep-both`; nothing displayed is a write; a display that ended is unbound (§2.2) | MUST |
| `commit` keeps the live tree's records in step on both of its roads, refused whole where a record step is denied; auto-version binds nothing under `.conflicts/` (§2.2, §4.4.1, §6.1) | MUST |
| `resolve` reads the record, admits only an entity the unit shows, ends displays and never a write, and mints nothing (§4.4.5) | MUST |
| A pick is the caller's write: with no `strategy` it answers `undecided` where a path needs a decision, it records no conflict, and a pick that writes nothing mints nothing (§4.4.16) | MUST |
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
| `find-ancestor` answers the one maximal common ancestor, or on a criss-cross the virtual base, whose inner merges decide nothing, and never across a deciding shallow boundary (§3.3) | MUST |
| No choice a merge makes at a path reads a version hash; where it orders entities, it orders them by content hash (§2.2, §3.3) | MUST |
| A version is placed by its cover: the relationship and `pull`'s start (§3.4) | MUST |
| `fetch`'s `since` excludes each member and its ancestors; a version listed in `frontier` is returned even when behind `since` (§4.4.6) | MUST |
| A transcription's check and binding at a path are one step (§4.4.4 invariant (2)) | MUST |
| The rule record is the state at `.merge-rule`, decided under the default rule; held open, it is no rule record to any reader; a record never names a handler (§2.3a) | MUST |
| Following binds nothing; the remote pointer is written only on evidence the remote holds the version (§3.1, §6.3) | MUST |
| `fetch` client mode, authorized as `pull` (§4.4.6) | MUST |
| `pull` reads every page, starts from its remote pointer's cover, deepens once per boundary, re-reads a replaced derived head at most three times, and answers its remote leg's failures as §4.4.8's table says | MUST |
| Accept per-call `strategy`, `deletion_resolution`, `keep_both_fields`, `keep_both_order` and `keep_both_order_beside` on `pull` and `merge`, validated at call time; a per-call value makes a merge a person asks for, whose decisions are writes (§5.1) | MUST |
| A config `delete` names its prefix (§4.4.17) | MUST |
| A configured prefix versions in whatever namespace it names (§6.1) | MUST |
| A peer's own handler is handed exactly two entities in content order, with at most one base (§5.1, §5.3) | MUST |
| A peer's own configuration is read per-type, then per-path; a handler's well-formed none hands the path on, and any answer but that or a held resolution ends the cascade (§5.1) | MUST |
| At a shallow boundary a descent test has three answers and an unanswered one is never *no*; a walk finds the state only in §3.5's three cases, and a `409` names its boundary as a function of the history (§3.4, §3.5) | MUST |
| Support `dry_run` on merge | SHOULD |
| Support `depth` parameter on fetch | SHOULD |
| Validate `fetch-entities` hashes against version trie | MUST |
| The closure of every retained version (§8.6) is not collected | MUST |
| A history bound cuts by ancestry only — never a retained version's closure, never a version, never a pointer, never a merge base (§8.6) | MUST |
| Tags are immutable — create MUST fail if tag already exists | MUST |
| Warn about detached HEAD on commit | MAY |

**Configuration degradation.** An implementation that does not support per-path or per-type merge configuration makes no resolution of its own (§5.1): every conflict the sync merge leaves open stays open for a person. Nothing else changes, since peer-local configuration never enters a sync merge. The rule record (§2.3a) and the per-call values (§5.1) are not optional. Implementations that do not support peer-local configuration SHOULD document it.

### 11.2a Cross-implementation conformance requirements

**Each requirement is two implementations, wire-observable, unless it says otherwise.** These are the requirements a check set must satisfy; the check set itself is its author's (`GUIDE-EXTENSION-DEVELOPMENT` §7). A row marked *in process* is driven in each implementation's own suite, with the mutation it guards executed, and is reported beside a wire result, never counted as a wire pass (`GUIDE-CONFORMANCE` §5.2b.1).

| id | requirement |
|---|---|
| `REV-FIRST-SYNC` | `pull` into a prefix with no head fast-forwards from the empty trie: head equals the remote's version, the live tree binds its paths, no error |
| `REV-THREE-WAY-FIELDS` | one pair of diverged versions, differing in different fields of one entity: one version hash at each implementation, no record. **Removal arm:** local removes `a`, remote edits `b`: one hash, no `a`. **Null arm:** local binds `a` to null, remote removes `a`: an open conflict. **Type arm:** one side also changes the type: an open conflict |
| `REV-FOLLOW-BINDS-NOTHING` | `fetch` with `remote`: the remote pointer names the remote's head; the live tree and `head` are unchanged; a later `merge` of the pointer's version succeeds |
| `REV-DELETE-TRAVELS` | A deletes a path and commits; B follows and goes in: the path is unbound at B. Control: `fetch-diff` + `tree:merge` leaves it bound |
| `REV-CRISS-CROSS` | a DAG with two maximal common ancestors: the same pair of heads merged at each implementation gives one version hash; `find-ancestor` returns one hash at both, the virtual base's name (§3.3, §4.4.10) |
| `REV-SHALLOW-REFUSES` | a follower fetched to depth 1 merges a diverged head: bare `merge` answers `409 shallow_history`; `pull` deepens and gives the version an unbounded peer gives |
| `REV-SHALLOW-COMMON-1` | heads `a → {B, P}`, `b → {B, Q}`, `B → Y1 → (not held) → z`, `P → z`, `Q → z`, built so `z` sorts before `B`: `find-ancestor` answers `409 shallow_history`, `version` = `Y1`. Control: `Y1`'s parent held → `B`. Second control: a boundary below `B` only → `B`. *The `merge` arm retired in 4.0: no merge reads a merge base (§3.3)* |
| `REV-SHALLOW-RELATION-1` | a follower two versions behind fetches at depth 1 and `merge`s the remote pointer: `409 shallow_history`, `version` the boundary; `status` answers `200`. Control: full depth → `fast_forward` |
| `REV-SHALLOW-RELATION-2` | a follower whose head descends from the remote pointer, its history below the pointer not held: `merge` answers `already_ahead` |
| `REV-SHALLOW-RELATION-3` | two diverged heads `a`, `b` over a common `X` whose parent is not held, `X` the only held maximal common ancestor. `p` both wrote, one field changed two ways: the merge completes, `p` open, its record naming the two writes, nothing below `X` read. A path one head wrote: that write. A path neither wrote: the members' binding (§3.5). Control: a boundary only one walk reaches → `409` naming it |
| `REV-SHALLOW-BASE-AT-A-BOUNDARY` | the same heads, each changing a different field of `p` (maps of one type): `409 shallow_history`, `version` = `X`, in two DAGs a deep peer tells apart. In the first, `X` wrote `p` (deep: resolved). In the second, `X` binds what a sync merge below it field-merged from two writes, with no record (deep: open, a base of two members). After `pull` deepens, each gives the deep peer's version. **Mutation:** the boundary's binding read as the base (the second DAG resolves at the shallow peer) |
| `REV-SHALLOW-DESCENT-UNKNOWN` | *in process.* `b → u → a` with `u` not held: `descends(b, a)` has no answer, never *no*; with `u` held, *yes*. Control: `x → u` with `u` not held, and `t` a descendant of `x`: `descends(x, t)` is *no*. **Mutation:** a parent not held read as no parent. *In process because §3.4's relationship and a merge version's own base state refuse first on every wire DAG shown* |
| `REV-SHALLOW-FRONTIER-CUT-AT-A-BOUNDARY` | *in process.* `Z ← u ← Y ← W ← a`, `Y ← Y′`, `Z ← Z2`, `b` derived over `{Z2, Y′}`, `u` not held, `W` and `Z` writing `q`. `descends(W, Z)` ends at `Y` with no answer, so the frontier at `q` has no answer: `409`, `version` = `Y`. A deep peer's frontier is `{W}`. **Mutation:** no descent test between found writes (the frontier `{W, Z}`) |
| `REV-SHALLOW-MAXIMAL-PAST-ITS-LAST-MEMBER` | *in process.* Members `{B, z}`, `z ← … ← X ← Y1 ← B`, `X` not held, `z` held to its root. `maximal({B, z})` has no answer (`descends(B, z)` ends at `Y1`), never `{B, z}`: `409` naming `Y1`. Deep: `{B}`. **Mutation:** a walk ordered by generation that stops once every member has popped. A generation counted over history not held to its roots is no order |
| `REV-SHALLOW-DEEPEN-2` | a remote that serves the deepen page: the merge completes. A remote that serves it without the boundary's parents: `502 incomplete_walk`, `declared_by` the boundary |
| `REV-FETCH-BUDGET-1` | a history larger than one frame, fetched with no `depth`: the first page fits, `has_more` is true, and repeating with `frontier` returns the rest with nothing twice. **The history has merges**, so a breadth-first cut that returns an ancestor before an unreturned descendant shows a repeat (§4.4.6's order) |
| `REV-FETCH-SINCE-MERGE` | a history with a merge whose second parent descends from `since`'s ancestor returns none of `since`'s ancestors |
| `REV-PULL-PAGES` | a history longer than one page pulls to the same head as a short one |
| `REV-PULL-SINCE-POINTER` | A and B both edit and each pulls the other once; A edits again; B pulls A with no `since`: B's `since` is the cover of the head it last took from A, and A's `fetch` returns only the versions after it. Control: B passes its own head, and the walk returns the whole history to the bound |
| `REV-PULL-UNREACHABLE` | an unreachable remote: §6.12's or §4.7's code, as itself; a remote whose every transport profile refuses: `503 service_unavailable` |
| `REV-PULL-REFUSED` | the remote refuses `fetch` `403 capability_denied`: `502 remote_refused`, `remote_status` 403, `remote_code` `capability_denied`; nothing bound |
| `REV-PULL-WITHHELD` | the remote answers `fetch-entities` with a declared node `missing`: `502 incomplete_walk` with `missing_hash` and `declared_by`; nothing bound. Control: the remote serves everything, and the pull merges |
| `REV-PULL-DEEPEN-404` | a remote whose served version declares a parent it then answers `404` for: `502 incomplete_walk`, `missing_hash` that parent |
| `REV-PULL-OWN-GATE` | a follower whose owner narrowed its stored REVISION grant to name no peers: `403 capability_denied` before any dial; the remote sees no request |
| `REV-PULL-OPEN-ONLY-FIRST` | *Retired in 3.19.* The open-only option and `no_open_connection` left the core at `ENTITY-CORE-PROTOCOL` 0.8.4.15. A peer may keep the option as a local mode of its own dispatcher; no row checks it |
| `REV-PUSH-POINTER-1` | a `push` to a remote that refuses or does not answer: no pointer written, no `pushed`. Control: a `fetch` from the same remote writes the pointer |
| `REV-RULE-FROM-BASE` | *Retired in 4.0.* No merge reads a merge base; `REV-RULE-IN-THE-STATE` |
| `REV-RULE-NAMES-NO-HANDLER` ⛔ | the state's rule record names a handler the follower has installed and configured: the handler receives no `merge-request` in the sync merge, and the derived version equals the one with that entry removed, at both peers |
| `REV-RULE-CHANGES-AT-BASE` | *Retired in 4.0.* The rule is read from the state; a rule change is `REV-AGREED-PATH-STANDS` |
| `REV-RULE-MARKER-1` | a state binding a deletion marker at `.merge-rule`: no rule record, the default rule, no `409` |
| `REV-RULE-ORDER-FROM-BASE` | *Retired in 4.0.* `REV-RULE-ORDER-IN-THE-STATE` |
| `REV-THREE-PEERS-CONVERGE` | three peers, each editing and following both others in an arbitrary order, going in on every follow: after the edits stop and every peer has followed every other twice, one head. A set that drives it states which orders it drew, which paths conflicted, and that no peer-local resolution was configured |
| `REV-SAME-ROOT-ONE-CROSS-LINK` | two peers with writing heads `a`, `b`, one root, neither descending: a merge each way leaves both heads at `{root, sorted[a, b], derived: true}`, one hash, answering `merged`; the next merge each way answers `in_sync` |
| `REV-SAME-ROOT-STALE` | a head that is the derived version of `a` and `b0`, where `b0` is an ancestor of `b`, merged with `b`: head is `{root, sorted[a, b], derived: true}`, and no version names `b0` beside `b`. **The deterministic row for a derived version of the two heads**: it builds that mutation's state directly |
| `REV-SAME-ROOT-KEEPS-LINEAGE` | after either merge above, `a` and `b` are both ancestors of head at both peers (red when head moves to the higher of the two) |
| `REV-MUTUAL-FOLLOW-SETTLES` | two mutual standing follows on one auto-versioned prefix under a burst on both sides: after the last write both heads stop changing, are one hash, and the versions minted after the last write are bounded by the writing versions the burst made. A race-driven row: a set reports it as the rounds run and the red rate under its mutation, never one run |
| `REV-SAME-ROOT-RING` | three members in a chain, each holding a writing head of one root: every member ends at one head, with all three writing versions in its cover |
| `REV-CONFIG-ROUNDTRIP` | *one peer.* `config` `set` then `delete` by `prefix`: 200, the config unbound, a second delete `404 config/not-found`, the tracking config removed when auto-version was on |
| `REV-PREFIX-FORM` | *one peer.* A config written peer-relative and one written absolute for the same prefix produce one `{H}`, and an in-prefix write versions under it |
| `REV-REMOTE-PREFIX-AS-GIVEN` | a client-mode `fetch` (or `pull`) with no `remote_prefix`: given `prefix` peer-relative `p/`, the remote pointer names the head of the remote's own `/{remote}/p/`; given `prefix` absolute `/{D}/p/`, it names the remote's head of `/{D}/p/`. **Mutation:** the caller resolves `prefix` before sending (the first case reads the remote's copy of the caller's `/{caller}/p/`) |
| `REV-FOREIGN-PREFIX-FIRES` | a config on `/{other}/data/`; a write sync delivers under it produces a version at the tracking peer's own head |
| `REV-REQEXCL-UNIVERSAL` | *one peer.* Prefix `/` with `exclude: ["system/*"]` and `auto_version: true`: `400 config/missing-required-exclude`; with `["{local}/system/*"]`: accepted, and a `put` at `/{local}/system/history/x` advances no head |
| `REV-REQEXCL-PREFIX-FRAME` | *one peer.* Prefix `system/` with the five excludes in its frame (`revision/*` …): accepted; the same written root-framed: refused |
| `REV-REQEXCL-INSIDE` | *one peer.* Prefix `system/history/sub/` without `*`: refused; with `["*"]`: accepted |
| `REV-REQEXCL-FOREIGN` | *one peer.* Prefix `/{other}/` with no exclude: accepted |
| `REV-PULL-PER-CALL-RULE` | *Retired in 4.0.* A per-call value never reaches a path the sync merge decided (§5.1); `REV-ASKED-MERGE-DECIDES` |
| `REV-PER-CALL-OUTRANKS-PATH` | *Retired in 4.0.* Peer-local configuration never enters a sync merge (§5.1) |
| `REV-PER-CALL-REJECTS` | *one peer.* `pull` or `merge` with `deletion_resolution: keep-both`: `400 invalid_strategy`, no head moved |
| `REV-COMMIT-MARKS-DELETE` | *one peer, both roads.* Unbind a tracked path and `commit`: the new version binds it to the deletion marker; the same under `auto_version` |
| `REV-KEEP-BOTH-ORDER` | *one peer.* Two records colliding on `content` under a rule record of `keep-both`, the later `modified_at` on the edit whose hash is larger: `keep_both_order: "modified_at"` shows the later one at the path; without it, the smaller content hash |
| `REV-KEEP-BOTH-ORDER-BESIDE` | *one peer.* Declarations under `.d/{entry_hex}/` beside each edit, in the version that wrote it: the state's `.merge-rule` with `keep_both_order_beside: ".d/"` shows the later at the path; without it, the smaller content hash; two declarations: the smallest key's value; `"../x/"`: read as absent |
| `REV-KEEP-BOTH-THREE-WAY-FIRST` | *one peer.* Equal `content`, different fields changed, the rule record's `keep_both_fields: ["content"]`: one merged record at the path, no kept copy, no conflict record |
| `REV-KEEP-BOTH-NAME` | *one peer.* `notes.txt` → `notes.keep-both-{hex8}.txt`; `.profile` → `.profile.keep-both-{hex8}`; `Makefile` → `Makefile.keep-both-{hex8}`; at a SHA-256 and a SHA-384 peer, entities whose digests begin `3fa9c0d2…` both name the copy `….keep-both-3fa9c0d2…` |
| `REV-KEEP-BOTH-CONVERGES` | two peers each going in over the other's head under one rule record's `keep-both` fields and order: one version hash |
| `REV-CONFLICT-CALLER-SIDE` | *Retired in 4.0.* The record names versions and entities only; which write is the reader's own is computed (§2.2) |
| `REV-FF-RECORDS-OWN-CONFLICT` | *Retired in 4.0.* Records travel in the version (§2.2); `REV-CONFLICT-TRAVELS` |
| `REV-FF-SETTLES-REBIND` | *Retired in 4.0.* A write closes a conflict at every peer; `REV-RESOLVE-BY-ACCEPT` |
| `REV-FF-KEEPS-BOUND-SIDE` | *Retired in 4.0.* `REV-RESOLVE-BY-ACCEPT` |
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
| `REV-DELETE-VS-EDIT-DEFAULT` | no per-call value, no rule record, no config; local deleted `p` (a deletion marker in its trie), remote edited it: the edit is bound and no record is written. The same with a rule record whose entries match nothing else, and with the sides swapped (§5.1) |
| `REV-REVERT-REBINDS-DELETED` | commit `p`, delete `p`, commit, revert the deletion: `p` is bound again (`conditional_bind` compares live values, §4.4.4) |
| `REV-FRONTIER-CALLER-404` | client-mode `fetch` whose caller supplies a `frontier` the remote answers `404 version_not_found`: `502 remote_refused`, `remote_status` 404, `remote_code` `version_not_found`. Control: a `pull` page's frontier a served version declared, answered `404`: `502 incomplete_walk` (§4.4.6, §4.4.8) |
| `REV-RETAIN-CLOSURE` | *in process.* After an auto-versioned file is overwritten and the peer's collection runs, `checkout` of the earlier version reconstructs the earlier bytes |
| `REV-KEEP-BOTH-BY-CONTENT` | concurrent writes `X`, `Y` at one path, merged through two different orders at three peers: one entity at the path at every peer, the smaller content hash, and the other beside it under one name. Red under a rank by version hash |
| `REV-CONFLICT-SIDE-BY-CONTENT` | one open conflict reached by two pairs of heads whose version-hash order is opposite: one entity at the path and one record, in both results |
| `REV-CRISS-CROSS-VIRTUAL-BASE` | *Retired in 4.0.* No merge reads a merge base; `REV-NO-SPURIOUS-CONFLICT` |
| `REV-VIRTUAL-BASE-ORDER` | *M* of three members: one virtual root at two implementations, and `find-ancestor` answers one hash |
| `REV-VIRTUAL-BASE-DECIDES-NOTHING` | an inner merge whose members both changed one path, under `keep-both`, under a field-mergeable kind and under a handler: the virtual base binds the inner base's entity at each, with no `.keep-both-` path; two callers whose capabilities differ on the handler get one `find-ancestor` hash. Red under the inner merge's own result, and under a handler run in the inner merge |
| `REV-VIRTUAL-BASE-CLEAN-TAKE` | an inner merge where one member changed a path and the other did not: the virtual base binds the change. Red under the inner base's entity at every differing path |
| `REV-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough`, reached through two pairs of heads whose version order is opposite: the edit shown in both results, and one record naming both writes. Red under a rank by version hash |
| `REV-KEEP-BOTH-FALLTHROUGH-EDIT-HOLDS` | a delete and an edit at one path under `three-way-fallthrough` and `keep-both`, with the edit drawn to sort after the marker, from both ends: the edit at the path, no `.keep-both-` path, a record. Red under a marker ranked by content hash |
| `REV-APPLY-CONDITION-IS-ATOMIC` | *in process.* A put lands at a path after an apply has read it and before it binds (a seam, tried after each read): the put stands, and the next auto-version holds it. Red under a read-then-write bind, while a put landed between two paths stays green under it |
| `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` | Two arms. *In process:* the same seam inside a `checkout`, and the put stands. *Before the checkout:* the committed head binds `e₁` at `p`, the target binds `e₂`, and an uncommitted put has bound `e₃`; after `checkout` the live tree binds `e₃` at `p`, a path with no live write binds the target's entity, and the next version records `e₃`. Each arm is red under an unconditional checkout bind, and neither arm detects the other's seam |
| `REV-SINCE-IS-UNDER` | `F` follows `P`, and `F`'s pointer is the derived version `D1 = {A, B}`. `P` learns `C`, goes in to `D2 = {A, B, C}`, then commits once. `F`'s next pull is served no version under `D1`'s cover: only `C`'s history, `D2` and the commit. Red under no `since`, which serves the whole history |
| `REV-SINCE-BEHIND` | the responder's head `W` is a commit on the derived version `X = {A, B}`; the caller holds `M`, a commit on `X2 = {A, B, C}`, and fetches with `since = [M]`: `X` is returned with `W`, and no ancestor of `M` is. Under the same `since`, `frontier = [X]` returns exactly `X`. Red under `since` read by *at or behind* (`X` withheld, and the `frontier` page at `X` returns nothing) |
| `REV-FRONTIER-BEHIND-SINCE` | a caller fetches with `since = [M]` and `frontier = [Q]`, `Q` a strict ancestor of `M`: `Q` is returned, and no ancestor of `Q` is. Red under a listed version behind `since` skipped (nothing returned, `has_more` false) |
| `REV-RELATIONSHIP-IS-UNDER` | local at `D2`, remote at `D1`, both derived, `D2`'s cover holding `D1`'s: `check_relationship` answers `ahead`, and the other way `behind`; a follower at `D1` fast-forwards to `D2`. Where `push` is served, it answers `pushed` and the remote moves to `D2`; a kernel that answers `501` to `push` is not short a row. Red under the relationship by ancestry (`diverged`, and still `diverged` after a pull) |
| `REV-RULE-IN-THE-STATE` | two peers with different peer-local merge configs go in over one pair of heads whose state binds a `.merge-rule` deciding the open path: one derived version hash. **Arm 2:** an open path no entry matches: the default at both. **Arm 3:** another type at `.merge-rule`, and the same at `notes/.merge-rule`: neither is a rule |
| `REV-RULE-ORDER-IN-THE-STATE` | the state's `.merge-rule` carries `keep-both`, `keep_both_order` and `keep_both_order_beside`, no per-call fields; a collision on `content`: both peers show the later declared edit at the path, one version hash |
| `REV-SYNC-ORDER-FREE` | three peers write one path concurrently; their heads are merged in every bracketing at five peers: one version hash at every peer, and one record naming all three writes |
| `REV-SYNC-NO-LOST-WRITE` | at every peer and after every merge, each write is the path's binding, a kept copy, or named in its record, until a write descending from it is present |
| `REV-CONFLICT-TRAVELS` | a peer that only fast-forwards to another's sync merge holds the record. Red under a peer-local store |
| `REV-RESOLVE-BY-ACCEPT` | deleting the kept copy closes the conflict at every peer, with the shown entity at the path |
| `REV-RESOLVE-TWICE` | two peers resolve one conflict differently: a new open conflict between the two resolutions |
| `REV-DERIVED-WRITES-NOTHING` | a commit on top of a sync merge that touches another path leaves the conflict open; the sync merge's own writes are empty |
| `REV-NO-SPURIOUS-CONFLICT` | a criss-cross where both sides settled `doc`, then a later edit `x'`: `x'` bound, no record, no copy. Red under any merge-base rule |
| `REV-ASKED-MERGE-DECIDES` | `pull` with `source-wins` over an open conflict: a writing version; a third peer receiving it shows no conflict |
| `REV-PRESERVE-ON-CONFLICT` | an edit against a delete under `preserve-on-conflict`: the edit bound, no record; under a rule record of `manual` with `three-way-fallthrough`: the edit bound, a record naming both |
| `REV-DERIVED-MARKED` | a sync merge with two parents carries `derived: true` and has one hash at two peers; a commit on top of it carries no mark |
| `REV-DERIVED-MISMATCH-REFUSED` | a peer receives a derived version whose root binds the deletion marker at `p` where the sync merge binds the edit and a record: going in answers `409 derived_mismatch` naming the version and `p`, and the head does not move. **Mutation:** accepting it as a write |
| `REV-FIELD-MERGE-N` | three concurrent writes to one JSON record under the default rule, each changing a different key: one entity holding all three, no record, in every order of meeting. Two of them changing one key to different values: an open conflict |
| `REV-OWN-HANDLER-WRITES` | peer P is configured with a handler that resolves `p`, peer Q is not: P's head is a write on top of the derived version; Q shows `p` open until P's version arrives, then closed; every other path syncs at Q throughout |
| `REV-DIR-ENTRY-BELOW` | one peer empties `d` (its directory entry bound), another adds `d/y`: no record, both bound, and a third peer materializes `d/y` |
| `REV-CONFLICTS-RESERVED` | a file named `.conflicts` at a folder's top level is refused by the files convention; `notes/.conflicts` is an ordinary file |
| `REV-OWN-HANDLERS-DISAGREE-ENDS` | three concurrent edits `a`, `b`, `c` at `p`; `P` meets `a`, `b` and `Q` meets `a`, `c`, each configured to resolve `p` differently: `p` ends open naming the two resolutions, and neither is overridden. **Mutation:** a configuration that answers a resolution (three resolutions, not two) |
| `REV-OWN-HANDLER-REQUEST` | a peer-local handler that returns its `local` entity, at two peers with one configuration: one resolution hash. A frontier of three entities: open at both, the handler never called. **Mutation:** `local` as the peer's own side (two hashes) |
| `REV-OWN-RESOLUTION-WHICH-CONFIG` | a peer whose own configuration holds a per-type entry for `p`'s type and per-path entries `*` and `p`, each naming a handler that resolves `p`'s open conflict to a different entity: its write on top of the derived version is the per-type handler's. Arm: the per-type handler answers `resolved: false` → the `p` entry's, not `*`'s (`pattern_specificity`). Arm: the frontier's two entities are of two types, each with a per-type entry → the entry for the type of the entity first in content order. **No-answer arms:** the per-type handler is not served, answers a 500 or a 403, answers another type, answers `resolved: true` with no entity, or names an entity the peer does not hold: the head is the derived version and `p`'s record names both writes; no later entry is asked. **Wire arm:** the per-type entry names a handler the peer does not serve, `*` is `manual` and `p` is `three-way` over writes to two fields: `p` open, the field merge not written. **Mutations:** path before type; an unserved handler read as none; a refusal read as none; an entity not held read as none; a well-formed none read as no answer |
| `REV-DERIVED-NOT-A-COVER` | a version marked `derived: true` with parents `{A, B}`, `A` under `B`: `409 derived_mismatch` naming the version |
| `REV-DERIVED-SHALLOW-UNCHECKED` | a depth-1 fetch of a history whose head is a derived version: the fast-forward proceeds and the version is unchecked; the deepen that brings its parents checks it |
| `REV-DELETE-IS-THE-MARKER` | one peer deletes `p`, another receives: the derived root binds the canonical marker at `p` at both kernels (one hash); the live tree has no `p`; a version that omits `p` while its base binds it leaves `p` as it was. **Ended-display arm:** under `keep-both`, `p` open with a copy beside it; a commit elsewhere carries the copy; the other writer then saves `p`: the derived root binds nothing at the copy, one hash at both. **Mutations:** an omitted path read as a delete; the marker bound where a writing member binds the path |
| `REV-RECORD-IS-COMPUTED` | a commit on top of a sync merge, through a road that copies the stale record of a conflict another peer has since closed: no conflict at any peer receiving it. **Mutation:** `.conflicts/` read as a frontier path |
| `REV-NEWEST-SAVE-IN-VIEW` | many peers, two writers saving one path over several rounds under `manual`: at the end, at every peer, each write no other descends from is bound at the path or named in the record that peer's head holds. A many-peer row, reported with its red rate under 3.23's pairwise merge as the control |
| `REV-LEFTOVER-RECORD-IS-NOT-A-WRITE` | the live tree holds a record at `.conflicts/p` that its head does not bind; a commit of another path: the version writes nothing at `p`, and a concurrent write to `p` arriving later is shown against `p`'s real frontier. **Mutation:** a present record read as a write. At one peer the row is driven at the writer; the reader's half is reached only by a version fetched from another peer |
| `REV-ACCEPT-IS-AN-ABSENCE` | the live tree lacks a record its base state binds: the commit writes `p` at the entity shown, binds the marker at the record, and the conflict closes at every peer receiving it |
| `REV-COMMIT-KEEPS-RECORDS-IN-STEP` | one arm each: a write at `p`; an edited kept copy; an older record and a stray. A commit under a caller that closes `p`: the live tree's `.conflicts/p` is unbound under the caller's capability. **Dedup arm:** on an auto-versioned prefix the commit finds the head already there, and still keeps the live tree in step. **Refusal arm:** a caller who may not `put` a record is refused whole, `403 capability_denied`, the live records as they were. The same commit serving nobody binds nothing |
| `REV-AUTO-VERSION-KEEPS-NOTHING-IN-STEP` | on an auto-versioned prefix, a write at an open unit's member: the version binds the marker at the record, and the live record stays until the next `commit`, the next `checkout`, or the next `merge` that moves the head |
| `REV-DISPLAY-ENDED-UNBOUND` | under `keep-both`, `p` open with a copy shown; a resolution from another peer arrives: at every peer the copy leaves the live tree and the folders are equal on one head; at a peer whose person edited the copy, the copy stays. **Mutation:** *absence is not deletion* applied to a display |
| `REV-UNRELATED-HISTORIES-SYNC` | two peers each write `p` and `q` before their follows land: going in by §3.6, `p` and `q` are each decided by the rule record, with one version hash at both |
| `REV-PULL-RACES-GOING-IN` | `F` reads `P`'s head `D1`; `P` goes in again before `F` fetches. `F`'s pull completes, no `fetch-entities` request names `D1`'s root, and `F`'s remote pointer is `D1`. **Mutation:** a derived tree fetched |
| `REV-SHALLOW-REREAD` | a depth-1 follower whose remote replaces its unchecked derived head between `fetch` and `fetch-entities`: the pull re-reads and completes. Refused four times running, it answers `502 remote_refused` |
| `REV-AGREED-PATH-STANDS` | an edit against a delete at `p` under `preserve-on-conflict` (the edit, no record); the rule record changes to `deletion-wins`; a concurrent write to `q` makes a two-member cover: `p` keeps the edit at every peer. **Stale-member arm:** the `q`-writer last synced before the delete and the edit: `p` keeps the edit. A later write to `p`, concurrent with a delete, is decided under the new rule. **Mutation:** the frontier read where the deciding members agree |
| `REV-WRITER-RECORDS` | a writing version binding a record its base state does not, or binding none where it wrote no unit and the base binds one: `409 derived_mismatch` naming the version and the path. A writer whose live tree holds other bytes at a record binds the base state's. **Marker arms:** a version that accepts by removing the record binds the marker at `.conflicts/{p}`, and a commit elsewhere on top of it carries the marker. **Mutation:** the writer drops the record, or omits the marker |
| `REV-DERIVED-IN-ORDER` | one transfer carries a writing version `W` above an older derived version `D` that holds an open record. The receiver admits both, and both recompute at every peer. **Mutation:** compute the head first (`409 derived_mismatch` at the other peers) |
| `REV-MISSING-READ-IS-NO-ANSWER` | a computation reaches a record and a rule record that the receiver does not hold: `502 incomplete_walk`, `missing_hash` the entity and `declared_by` the trie node that names it, and nothing is admitted or kept. **Mutation:** a miss read as absent |
| `REV-COST` | *a kernel's own report, not a cross-kernel row.* §5.5's cost at 10,000 writes, for a file saved at every version, a file last written long ago, 20,000 files and two following peers, at a peer that has read the history and at a first read. **And** a differential: the kept writes and the painted base give the same root and the same per-path bases as the uncomputed walk, at every version of random many-peer histories |
| `REV-RESOLVE-EDITED-COPY-STANDS` | under `keep-both`, a person edits the kept copy, then resolves `p` to the shown entity: `p` keeps it, the record is unbound, **the edited copy stays bound**, and the next version binds the marker at the record |
| `REV-RESOLVE-UNIT-ONLY` | `resolve` naming a held entity bound neither at `p` nor at a kept copy of the unit: `404 resolved_not_found`, nothing bound, the record still bound |
| `REV-ASKED-NOTHING-COMING-IN` | A holds `p` open at `D`. An asked `target-wins` merge of `D` answers `already_in_sync`, and of an ancestor of `D` answers `already_ahead`. A's head does not move and `p` stays open |
| `REV-NOTHING-COMING-IN-WRITES-NOTHING` | A holds `p` open at head `D`, and A's live tree binds a record at `.conflicts/q` that `D` does not. Going in (no per-call value) with `D` answers `already_in_sync`, and with an ancestor of `D` answers `already_ahead`: no `version`, head unmoved, the stray still bound, nothing written. **Mutation:** the record steps run before the early return |
| `REV-PICK-DECIDES-OR-WRITES-NOTHING` | `cherry-pick` of a version that changed `p`, where the local head has since bound `p` differently: with no `strategy`, `undecided` naming `p`, no version, head unmoved, nothing bound under `.conflicts/`. With `source-wins`, `p` binds the picked entity; with `target-wins`, `p` is unchanged; neither binds a record. The same for `revert` |
| `REV-PICK-OVER-AN-OPEN-CONFLICT` | `cherry-pick` of a change to `p` where the local head holds `p` open: with no `strategy`, `undecided`; with `source-wins`, the unit is written and the next reader sees no conflict at `p`; with `target-wins`, `p` stays open |
| `REV-PICK-JUDGED-BY-VALUE` | the local head wrote `p` and then wrote back the ancestor's entity; a `cherry-pick` of a change to `p`, with no `strategy`: `cherry_picked`, `p` binds the picked entity. **Mutation:** a history walk (`undecided`) |
| `REV-PICK-APPLIES-AN-EDITED-COPY` | a picked version changed a path named like a kept copy that binds no frontier entity of any unit: the pick applies it. **Mutation:** a name-shaped skip |
| `REV-PICK-ENDS-WHAT-IT-CLOSES` | under `keep-both`, the head holds `p` open with a kept copy; a `source-wins` pick of a change to `p`: the record and the unedited copy are unbound in the version. **Mutation:** the copies left bound |
| `REV-PICK-WRITES-NOTHING` | a `target-wins` pick whose only changed path needs a decision: `cherry_picked`, no `version`, head unmoved. **Mutation:** a version minted |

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
- Per-prefix `remotes` (`system/revision/{H}/remotes/{peer_id}`) and `config` (`system/revision/{H}/config`) are **capability-controlled** — collaboration topology and operator configuration respectively.
- A prefix's conflict records (`{prefix}.conflicts/{path}`) and rule record (`{prefix}.merge-rule`) are **prefix content**: readable as the prefix is, and carried in its versions to every peer that holds them.
- Global merge configuration at `system/revision/config/merge/path/{name}` and `system/revision/config/merge/type/{type_name}` is **capability-controlled** (handler-owned namespace per §2.3 v3.3 D1).
- Conflict records (`system/revision/conflict`) carry the frontier's version and entity hashes and the entity shown: what any reader of the prefix's history can already compute.

Per §9 #7:
- **Convergent:** version entities + trie state under the prefix (its `.conflicts/` and `.merge-rule` included) + `head`/`active-branch`/`branches/*`/`tags/*` pointers propagate cross-peer via the revision transfer protocol (§7) and via cross-peer subscriptions on `system/revision/{H}/*`. Convergence model: `revision:fetch-diff` (§4.4.19) + `tree:merge` with CAS pinning (§3.4 divergence detection + §5 merge strategy framework + ENTITY-CORE-PROTOCOL.md §3.9 CAS).
- **Local-namespace:** `system/revision/{H}/remotes/{peer_id}` (collaboration-topology metadata); `system/revision/{H}/config` (per-prefix operator configuration); `system/revision/config/merge/*` (global merge configuration). These MUST NOT be carried in version snapshots. Reading or subscribing to them is authorized by the reader's grant, as at every path.

Chain-error markers bound on `revision:fetch-diff` chain-dispatch failures per §4.4.19 are themselves **local-namespace** per EXTENSION-CONTINUATION.md §6.5 (the canonical home for chain-error marker locality).

---

## Document History

**v4.2 — at a shallow boundary a walk knows two things of the history below it, and a handler's answer is one of three.** Of the history below a boundary a walk knows that every version there is the boundary's ancestor, and that where the boundary binds `p`, the writes to `p` at or below it are one write binding that, or several. A descent test across a boundary answers *yes*, *no* or nothing, and an unanswered one is never *no* (`descends`, §3.4). A walk finds the state at `p` in three cases only, and elsewhere answers `409 shallow_history`, naming the smallest qualifying boundary at the first failing path, so a shallow peer's state is a deep peer's or none (§3.5, §8.6). In a peer's own resolution, a handler's well-formed `resolved: false` hands the path to the next entry; any other answer that is not a resolution the peer holds, a handler the peer does not serve included, ends the cascade at its entry (§5.1). Rows: `REV-SHALLOW-RELATION-3` restated; `REV-SHALLOW-BASE-AT-A-BOUNDARY`, `REV-SHALLOW-DESCENT-UNKNOWN`, `REV-SHALLOW-FRONTIER-CUT-AT-A-BOUNDARY`, `REV-SHALLOW-MAXIMAL-PAST-ITS-LAST-MEMBER`, `REV-OWN-RESOLUTION-WHICH-CONFIG` (§11.2a).

**v4.1 — a merge with nothing coming in writes nothing, and an open `.merge-rule` gives no rule to any reader.** A `merge` that answers `already_in_sync` or `already_ahead` writes nothing, the live tree's records under `.conflicts/` included: its answer names no version, and going in answers it on most follows. The next `commit` or `checkout` keeps the live tree in step whether or not it moves the head, and so does the next `merge` that moves it (§2.2, §4.4.4, §5.1, §6.1). While the state holds `.merge-rule` open, no reader takes a rule record from it: the sync merge, a merge a person asks for and a peer's own resolution each take the default rule (§2.3a). Row: `REV-NOTHING-COMING-IN-WRITES-NOTHING`; `REV-AUTO-VERSION-KEEPS-NOTHING-IN-STEP` restated (§11.2a).

**v4.0 — each path is decided by its own writes, going in decides nothing, and a conflict travels in the version.** A path's state is a function of its frontier, the writes to it that no later write to it descends from; where the deciding members of the cover agree, it is what they bind (§3.5). Going in is the sync merge: its version is `{root, parents: sorted(cover), derived: true}`, a function of the cover, so peers holding the same writes hold one version in any order and any topology; it reads only the writes and the rule record in its state, never a merge base, a version hash or peer-local configuration (§3.6). The version entry gains `derived`, and a version's place in history is its cover (§2.1, §3.4). A derived version's root and every version's records are computed and checked before going in, `409 derived_mismatch` on a difference; a receiver computes a derived tree, in order, and a read it cannot make is `502 incomplete_walk` (§3.7). An open conflict is a `system/revision/conflict` record at `.conflicts/{path}` inside the prefix, naming the frontier; nothing displayed is a write; a writing version's records are its base state's, less the units it writes; `commit` keeps the live tree's records in step on both of its roads, and auto-version binds none (§2.2, §4.4.1, §6.1). The rule record is the state at `.merge-rule` (§2.3a). A merge a person asks for is the sync merge plus that person's decisions, each a write; a peer's own configuration resolves only as a write on top of the derived version, and never answers a resolution (§5.1). The field merge reads the frontier as a set (§5.2). `resolve` reads the record and ends displays only (§4.4.5). A pick is the caller's write: `strategy` on `cherry-pick` and `revert`, `undecided` where it needs a decision, and no conflict recorded (§4.4.16). **Retired:** the merge base for `merge` (`find-ancestor` keeps it, §3.3), the peer-local conflict store and `caller_side`, the order at a path and `merge_order`, *Two heads with one root* as a separate rule, `converged_identical`, `cherry_picked_with_conflicts`, `reverted_with_conflicts`, a fast-forward's own conflicts, and §7.2's conditions (a)–(g). Rows: §11.2a.

**v3.23 — `remote_prefix`'s default is `prefix` as the caller gave it, resolved at the remote.** A client-mode `fetch`, `pull` or `push` with no `remote_prefix` sends the caller's `prefix` unresolved, so a peer-relative prefix names the remote's own subtree at that path and an absolute one names that path as the remote holds it (§4.4.6, *The remote's prefix*). §4.4.9's pseudocode had resolved it first, which asks the remote for its copy of the caller's subtree. Both field comments say the same. Row: `REV-REMOTE-PREFIX-AS-GIVEN` (§11.2a).

**v3.22 — `since` names what the caller holds, so it excludes by ancestry; a version asked for by name is served; `checkout` binds as every transcription does.** `fetch`'s `since` excludes each member and every version reachable from one by parent links; §3.4's *at or behind* no longer reads it, since it says where a version's content is and not what the caller holds (§3.4, §4.4.6). A version listed in `frontier` is returned even when it is behind `since`, and the walk from it still stops there; `has_more` counts it (§4.4.6). `checkout`'s binds are conditional on the committed head's value, so a live write stands and the next version records it, and checkout never refuses for uncommitted changes (§4.4.12). `REV-CRISS-CROSS` reads the virtual base's name. Rows: `REV-SINCE-BEHIND`, `REV-FRONTIER-BEHIND-SINCE`, and a second arm of `REV-CHECKOUT-LEAVES-A-LIVE-WRITE` (§11.2a).

**v3.21 — a merge decides from content and never from a version hash, a criss-cross merges against a virtual base that decides nothing, and a version is placed by the content versions under it.** Under `deterministic`, wherever a merge chooses between two entities at a path, `low` is the smaller content hash: it keeps the path under `keep-both`, it is bound at an unresolved conflict, `target-wins` takes it and `source-wins` takes `high` (§4.4.4, *The order at a path*; §2.2; §2.3). A criss-cross merges against a virtual base folded from the maximal common ancestors in root order, whose inner merges take only what one side changed and otherwise the inner base's entity, running no strategy, rule or handler; `find-ancestor` names it (§3.3, §4.4.10). A delete against an edit left open binds the edit, and `keep-both` never ranks, copies or binds a deletion marker (§2.3, §5.1). A transcription's check and binding at a path are one step, so a write landing between them stands (§4.4.4 invariant (2)). A version's place in history is the content versions under it: the relationship, and so fast-forward and `push`, reads it, and `fetch`'s `since` is a list from which a member the responder cannot place is dropped alone; `pull` passes the content versions under its remote pointer (§3.4, §4.4.6, §4.4.8, §4.4.9). §7.2 adds condition (g) and states what a pairwise merge costs, and what it does not claim. §5.1 defines `apply_deletion_resolution`, which it already called. Rows: §11.2a.

**v3.20 — two heads with one root go in by one version named by the content versions under them.** A merge that finds two diverged heads with one root moves head to the content versions under both, keeping only the ones nothing else under them descends from: their one member, or a cross-link of them, stored when new. It never keeps the higher head, which dropped a lineage, and never makes a cross-link of the two heads, which under a stale view made a new version every round between two peers following each other (§4.4.4 invariant (3), *Two heads with one root*). `converged_identical` names `version`, the head after (§4.5). The *content-identity check* is a MUST. `commit` writes no version for a root equal to head's, as §6.2 already required (§4.4.1). §6.3's and §7.2's termination arguments, and §11.2's table, state the same rule; the leftover *oscillation detection* row and caveat are removed. New rows `REV-SAME-ROOT-ONE-CROSS-LINK`, `-STALE`, `-KEEPS-LINEAGE`, `-RING` and `REV-MUTUAL-FOLLOW-SETTLES` (§11.2a).

**v3.19 — a stale transcription applies nothing, every head writer is serialized, and the oscillation branch is retired.** `fetch` returns versions in topological order, so no `frontier` page repeats a version (§4.4.6). A transcription checks head before its first binding, and a head that moved answers `stale_local_head_retry` with nothing applied; every writer of a prefix's head is serialized against the others from its read to its advance, and the serialization does not deadlock across nested prefixes (§4.4.4 invariant (2)). A deletion marker is a delete, and every delete against an edit is decided by `deletion_resolution`, never by the default three-way (§5.1). A `404` to a client-mode `fetch`'s own `frontier` is `remote_refused`, and only a frontier a served version declared is an `incomplete_walk` (§4.4.6, §4.4.8). `conditional_bind` compares live values, so a revert of a deletion binds the path again (§4.4.4). **Removed:** oscillation detection, `status: "oscillation_detected"`, `oscillation_depth` and validation row V5: no merge candidate can repeat an ancestor's full identity, so the branch was unreachable (§2.4, §4.4.4, §4.5). A merge that reaches an existing root with different parents is a cross-link and is committed (invariant (3)). §4.4.8's `no_open_connection` row and `REV-PULL-OPEN-ONLY-FIRST` are retired with the core's open-only option. `version_local` names the `local` side's version (§2.2). Core floor 0.8.4.15.

**v3.18 — following is `fetch`, going in is `merge`, and two peers merging one pair of heads make one version.** Following binds nothing and writes a remote pointer only on evidence the remote holds the version (§3.1, §4.4.6, §6.3); the merge base is the smallest-hash maximal common ancestor and is never guessed across a shallow boundary (§3.3, §3.4); a prefix carries its merge rule in a `.merge-rule` record read from the merge base, which never names a handler (§2.3a, §5.1); a transcription is one act and records one version, completed from its record only under the capability it ran with (§4.4.4); `pull` declares its params, reads every page, starts from its remote pointer and answers its failures by party (§4.4.8); `keep-both` merges field by field first and names its copy from the digest (§2.3); a retained version is retained whole (§8.6); a config delete names its prefix (§4.4.17); the required excludes are local subtrees read in the prefix's frame (§6.1).

**v3.17 — a history is readable only with `get` on its prefix, and `diff` and `status` answer per path** (§9.2). The refusal is `403 capability_denied`, decided by capability alone, for every operation that reads or walks a history's references. Within an admitted history a path the caller cannot `get` is absent from `diff` and `status`. Instances of ENTITY-CORE-PROTOCOL.md §6.8 (0.8.3.35).

**v3.13:** `pull` against a remote with no versions at the prefix is a `200` with `merge-result.status = "remote_empty"`, not a `500`. Nothing failed internally, and the declared result type carries the outcome.

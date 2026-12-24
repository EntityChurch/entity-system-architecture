# Host Filesystem Extension — Normative Specification

**Version**: 0.8
**Status**: Active
**Depends**: ENTITY-CORE-PROTOCOL.md (v7.51+), EXTENSION-CONTENT.md (v3.9+), EXTENSION-TREE.md (v3.1+), EXTENSION-SUBSCRIPTION.md (v3.4+)
**Optional**: EXTENSION-REVISION.md (v2.0+) — versioning and cross-peer sync
**Encoding**: ENTITY-CBOR-ENCODING.md (ECF)
**Supersedes**: DOMAIN-LOCAL-FILES.md (v1.6) — the same surface, re-homed at `host/filesystem/`, with §7.1 and §8.4 added

---

> **Placement.** This is an **extension outside the core set** (`SYSTEM-ARCHITECTURE.md` §13.1), of the host kind: it
> reaches the filesystem of the host the peer runs on. Its namespace is under `host/` (`GUIDE-PEER-CONCERNS-AND-NAMESPACES.md`
> §4.1a): the host is the world beneath the protocol for this peer, never published and never travelling, and access to
> it is its own danger class. The family's cross-cutting discipline is `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT.md`.

> **Path notation.** Paths in this document use peer-relative notation (without leading `/{peer_id}/`). All peer-relative paths resolve to the local peer's namespace: `system/tree` means `/{local_peer_id}/system/tree`. Every path in the entity tree is absolute at rest — rooted at a peer identity. See ENTITY-CORE-PROTOCOL.md §1.4 for the path model. Cross-peer examples use absolute paths with explicit peer identities.

## 1. Overview

This extension maps directories of the host's filesystem, each one a **root** the peer's owner names, into the entity tree at `host/filesystem/{root}/`, making filesystem content accessible through the entity protocol. Files become entities; directories become listings. The handler is the translation layer between two worlds: the filesystem and the entity tree. **The filesystem is whatever the operating system presents**: a local disk, a network mount, a removable drive, a userspace filesystem, or in a browser a directory the person picked.

The filesystem handler stores file content via the CONTENT extension's blob/chunk substrate (`system/content/blob` + `system/content/chunk` per `EXTENSION-CONTENT.md` v3.5). File entities carry a `system/hash` reference to the blob; the bytes themselves live in the content store. This unblocks files of any size, enables cross-handler chunk deduplication (the same bytes through any handler produce the same chunk entities at the substrate level), and shifts the cost of an edit from "re-encode the whole file" to "re-chunk via FastCDC and ship the ~1 new chunk."

This domain defines:

- File and content entity model on the CONTENT substrate (file metadata entity carrying a blob hash)
- Handler pattern and operations (`read`, `write`, `list`, `delete`, `watch`)
- Roots: named directories, each configured independently, with per-root descriptor publication (§2.5)
- The authority model: the grant, read as the core reads it (§7.1)
- The exclusion list: what no root serves (§8.4)
- Reverse write via subscription: tree changes produce filesystem writes (sync → disk)
- File watcher: filesystem changes produce tree writes (disk → sync)
- Optional descriptor publication for public/hash-addressable consumption (CONTENT v3.5 §5.3)

### 1.1 Scope

This domain covers files and directories. It does **not** cover:

- Symlinks, device nodes, sockets, or FIFOs (future extension)
- Extended attributes, ACLs, or POSIX permissions beyond basic metadata (future extension)
- Content-type detection or indexing beyond the optional `media_type` field (application-level)
- **Concurrent collaborative edits to the same path** — concurrent writes from multiple peers to the same `host/filesystem/...` path are NOT a CRDT use case for this extension. The §5 reverse-write convergence model is **substrate-level tree convergence** (last-arrival wins under the §5.5 circuit-breaker; both writes hashed identically as blobs and recorded at distinct chain positions; the filesystem reflects the last write to land). This is intentional. **For concurrent collaborative edits, use `EXTENSION-REVISION` instead** (versioned semantics, three-way merge, conflict resolution via revision metadata). This extension is for filesystem-backed content surfaces, not for collaborative-edit semantics.

### 1.1a CRDT-semantics framing

`host/filesystem` content-mode under concurrent same-path writes is **not** a CRDT. The substrate guarantees:

1. **Tree convergence** — both peers' writes produce blob entities at distinct content hashes (because bytes differ); the tree records both as distinct chain events; subscriptions deliver both.
2. **Filesystem partial swap** — the §5 reverse-write pipeline applies the most-recently-arrived write to disk; the on-disk file reflects the last arrival.
3. **No automatic merge** — bytes are not three-way-merged at the substrate level. Operators wanting merge semantics layer it via the revision extension.

This is the right default for filesystem-backed content (matches the rsync / git-checkout mental model — most-recent-write wins at the FS surface). An application that needs collaborative-edit semantics layers `EXTENSION-REVISION` on top; `host/filesystem` does not provide them.

### 1.2 Design Principles

**Substrate-backed content.** File bytes live in the CONTENT substrate as a blob + chunks. The file entity carries only metadata + a hash reference. Every producer chunks with FastCDC at 1 MiB (`EXTENSION-CONTENT` §3.6), so identical bytes through any handler (host/filesystem, media, dataset, …) produce identical chunks and identical blob entities — cross-handler deduplication is structural, not a separate mechanism.

**Filesystem as external state.** The entity tree is the source of truth for protocol operations. The filesystem is external state that the handler translates. Reads project filesystem state into entities. Writes project entity state into the filesystem. The two can diverge — reconciliation is explicit, not automatic (except when the file watcher is running). **What the disk did is recorded on this peer and never travels** (§5.6).

**Handler owns both directions.** The handler translates in both directions: filesystem → tree (via `read` and file watcher) and tree → filesystem (via reverse write subscription). All filesystem I/O goes through the handler. The tree handler (`system/tree`) does not touch the filesystem — it only manages entities. When sync writes a file entity into the tree via `tree put`, the handler's subscription detects the change and writes the file to disk.

**Root isolation.** Each root is independent. A peer can expose `/home/alice/shared/` as the root `shared`, at `host/filesystem/shared/`, and `/var/data/` as the root `data`, at `host/filesystem/data/`, with different grants. Roots cannot overlap in the entity tree, because each is one path segment under `host/filesystem/`.

**Nothing is ambient.** A peer with this extension installed and no root configured exposes nothing, and nothing outside a root's directory is reachable through it (§8.3). **Installing the extension and granting it are two acts by the peer's owner, and neither is implied:** a peer has no filesystem interface until its owner installs this extension and configures a root, and nobody may use a root until the owner grants it (§7.1).

**Locality is never asserted.** A root may be a network mount or a removable drive. A write acknowledges what the operating system reported for this disk and nothing further, and nothing in this extension's records claims the bytes are near.

### 1.3 In a browser

A root is a directory the person handed over through the browser's directory picker, under a name they or the host chose, and nothing else is reachable. The origin's own storage is not a root: it is where the peer keeps its own entities (`GUIDE-PEER-CONCERNS-AND-NAMESPACES.md` §4.1a).

---

## 2. Type Definitions

### 2.1 File Entity

```
host/filesystem/file := {
  fields: {
    path:        {type_ref: "primitive/string"}
                 ; Relative path within the root (e.g., "readme.md", "src/main.rs")
    size:        {type_ref: "primitive/uint"}
                 ; File size in bytes
    modified_at: {type_ref: "primitive/uint", optional: true}
                 ; Filesystem mtime, ms since epoch
    content:     {type_ref: "system/hash"}
                 ; Hash of the system/content/blob carrying the file's bytes.
                 ; The blob's chunk list is the manifest; chunks live in the
                 ; content store under their own hashes (CONTENT v3.5 §2.1–§2.2).
    media_type:  {type_ref: "primitive/string", optional: true}
                 ; IANA media type — handler-aware fast path per
                 ; CONTENT v3.5 A2 §6.5. Optional; absent when the handler
                 ; cannot derive one from the path extension or other source.
                 ; Drift between this field and any published descriptor's
                 ; media_type is consumer policy (CONTENT v3.5 §6.5).
    written:     {type_ref: "primitive/bool", optional: true}
                 ; true in write confirmation responses
  }
}
```

The `path` field stores the relative path within the root, not the full tree path or filesystem path. The tree path is `host/filesystem/{root}/{path}` and the filesystem path is `{filesystem_root}{path}`.

The `content` field is a hash reference to a `system/content/blob` entity in the content store. The blob entity describes the file's chunked content (chunk list, total size, chunking algorithm); the chunks themselves are stored under their own content hashes. See CONTENT v3.5 §1.2 for the content-pattern rationale.

Two files with identical bytes share the same blob entity and the same chunks — deduplication is structural at the substrate level. This applies across handlers: a `host/filesystem/file` and an image-handler entity referencing the same image data share chunks automatically.

### 2.2 Directory Entity

```
host/filesystem/directory := {
  fields: {
    path:        {type_ref: "primitive/string"}
                 ; Relative directory path
    children:    {array_of: {type_ref: "host/filesystem/directory/entry"}, optional: true}
                 ; Populated on list operations: one page (§4.2)
    total:       {type_ref: "primitive/uint", optional: true}
                 ; On list: the count of admitted entries when the page was read
    cursor:      {type_ref: "primitive/string", optional: true}
                 ; On list: present iff entries remain after this page (§4.2)
    modified_at: {type_ref: "primitive/uint", optional: true}
                 ; Directory mtime, ms since epoch
  }
}
```

**One malformed entry costs that entry `[MUST]`.** A reader decoding a `directory` with an entry missing a required member returns every other entry and reports that one. A person cannot tell an empty listing from a failed one.

### 2.3 Directory Entry

```
host/filesystem/directory/entry := {
  fields: {
    name:        {type_ref: "primitive/string"}
                 ; Entry name (filename or subdirectory name)
    entity_path: {type_ref: "system/tree/path"}
                 ; Full tree path to the entity
    entry_type:  {type_ref: "primitive/string"}
                 ; "file", "directory", or "symlink"
    size:        {type_ref: "primitive/uint", optional: true}
                 ; File size (absent for directories)
    modified_at: {type_ref: "primitive/uint", optional: true}
                 ; Entry mtime
  }
}
```

### 2.4 Deleted Entity

```
host/filesystem/deleted := {
  fields: {
    path:    {type_ref: "primitive/string"}
             ; Relative path of the deleted file
    existed: {type_ref: "primitive/bool"}
             ; true if the file existed before deletion
  }
}
```

### 2.5 Root Configuration

```
host/filesystem/root-config := {
  fields: {
    filesystem_root:     {type_ref: "primitive/string"}
                         ; Filesystem path (e.g., "/home/alice/shared/")
    read_only:           {type_ref: "primitive/bool", optional: true}
                         ; If true, handler rejects write/delete operations
    exclude:             {array_of: {type_ref: "primitive/string"}, optional: true}
                         ; Glob patterns to exclude (e.g., [".git", "*.tmp"])
                         ; Applies to files AND directories: matched
                         ; directories are skipped entirely, pruning their
                         ; subtree.
    include:             {array_of: {type_ref: "primitive/string"}, optional: true}
                         ; Glob patterns to include (filename match)
                         ; Applies to files only — never refuses directory
                         ; descent (otherwise an "*.md" filter would skip
                         ; subdirs containing matching files).
                         ; Admission rule: a file is admitted iff
                         ; !matches(exclude) && (include empty || matches(include)).
                         ; Empty include = no positive filter (all
                         ; non-excluded files admitted).
    publish_descriptors: {type_ref: "primitive/bool", optional: true}
                         ; When true, on read the handler publishes a
                         ; system/content/descriptor at
                         ; /{local_peer}/system/content/descriptor/{B_hex}/{D_hex}
                         ; carrying the file's media_type (CONTENT v3.5
                         ; §2.4 + §5.3). Default false.
  }
}
```

**A root's configuration is stored at `system/config/host/filesystem/root/{root}`.** Exposing a root is an act of administering the peer, as installing a handler is. The root's tree prefix is `host/filesystem/{root}/` by construction, so the configuration carries no prefix.

- **`{root}` is a name the peer's owner chose `[MUST]`:** one path segment, lowercase. It names a root, never a peer and never a filesystem path. The filesystem path it maps to is configuration, not visible in the tree. A name that breaks this rule is not configured, and every operation under it answers `404 root_mapping_not_found`.
- **A root may be any directory, the filesystem root included.** Nothing limits where the owner may point a root. A root at `/`, or at a whole data disk, is one root the owner names in one act, reached by the grants that cover its path (§7.1). An operation existing is not an operation granted. **The exclusion list applies to every root, however wide (§8.4).**
- **Writing a root's configuration records the root's identity `[MUST]`** in the disk-state record (§5.6): a value
  that is the same after the same filesystem is mounted again and differs for any other directory. It is what tells a
  root's own directory from another one at the same path (§6.4). *Informative:* on Linux and macOS, `statfs`'s `f_fsid`
  with the root directory's inode number; on Windows, the volume serial number with the directory's file ID. Where the
  platform gives no stable identity, the handler MAY write a marker at `.entity/host-filesystem/identity` (§8.4a) and
  read it back.
- **`exclude` and `include` decide what is listed and watched, never what is refused.** They filter `list` (§4.2) and the watcher (§6). They do not refuse an operation on a path a caller names: a `read` of an excluded name is served. A path kept out of every operation is on the exclusion list (§8.4).

**Knowing what is on a disk is not bringing it in (informative).** `list` stores nothing: names, kinds, sizes and change times, read from the directory. `read` stores one blob entity per file from one hashing pass. A root's watcher, or a copy into the person's files, brings the bytes in. **So a survey of a whole disk is a root at `/` with only `list` granted.**

### 2.6 Watcher Configuration

```
host/filesystem/watcher-config := {
  fields: {
    root_name:      {type_ref: "primitive/string"}
                    ; Name of the root to watch (matches config entity name)
    status:         {type_ref: "primitive/string"}
                    ; "active", "stopped", "error", "held"
    debounce_ms:    {type_ref: "primitive/uint", optional: true}
                    ; Debounce window for coalescing rapid changes (default: 2000)
    error_message:  {type_ref: "primitive/string", optional: true}
                    ; Present when status is "error"
    hold:           {type_ref: "primitive/string", optional: true}
                    ; Written by the handler: the identifier of the current
                    ; held enumeration (§6.4). Present when status is "held"
    held_unbinds:   {type_ref: "primitive/uint", optional: true}
                    ; Written by the handler: how many unbinds the hold holds
    confirm_hold:   {type_ref: "primitive/string", optional: true}
                    ; Written by the owner: releases the hold it names
    max_unbind_fraction: {type_ref: "primitive/float", optional: true}
                    ; Written by the owner: a fraction in (0, 1]. Default 0.5
  }
}
```

Watcher entities are stored at `system/config/host/filesystem/watch/{root}`, a subtree apart from the roots' configuration, so the handler's grant to write them does not write a root's configuration. **The handler's writes keep the fields the owner writes** (`confirm_hold`, `max_unbind_fraction`, `debounce_ms`) unless a rule below clears one.

---

## 3. Handler

### 3.1 Handler Manifest

```
system/handler := {
  pattern:        "host/filesystem"
  name:           "host-filesystem"
  operations: {
    read:   {input_type: null,                        output_type: "host/filesystem/file"}
    write:  {input_type: "host/filesystem/write-request", output_type: "host/filesystem/file"}
    list:   {input_type: "host/filesystem/list-request", output_type: "host/filesystem/directory"}
    delete: {input_type: null,                        output_type: "host/filesystem/deleted"}
    watch:  {input_type: "host/filesystem/watch-request", output_type: "host/filesystem/watcher-config"}
  }
  internal_scope: [
    {handlers: {include: ["system/tree"]},         resources: {include: ["host/filesystem/*"]},               operations: {include: ["get", "put"]}},
    {handlers: {include: ["system/subscription"]}, resources: {include: ["host/filesystem/*"]},               operations: {include: ["subscribe", "unsubscribe"]}},
    {handlers: {include: ["system/content"]},      resources: {include: ["system/content"]},              operations: {include: ["ingest", "get"]}},
    {handlers: {include: ["system/tree"]},         resources: {include: ["system/content/descriptor/*"]}, operations: {include: ["put"]}},
    {handlers: {include: ["system/tree"]},         resources: {include: ["system/config/host/filesystem/root/*"]},  operations: {include: ["get"]}},
    {handlers: {include: ["system/tree"]},         resources: {include: ["system/config/host/filesystem/watch/*"]}, operations: {include: ["get", "put"]}}
  ]
}
```

The handler uses domain operation names (`read`, `write`, `list`, `delete`, `watch`), not entity system names (`get`, `put`). The handler translates between the filesystem domain and the entity tree — its operations belong to the filesystem domain.

The handler entity binds at the literal prefix path `host/filesystem` per `GUIDE-EXTENSION-DEVELOPMENT.md` §4.9; the manifest's `pattern` field is identical advertisement.

The `internal_scope` declares six grants:
- `system/tree` get/put on `host/filesystem/*` — for binding file/directory entities into the tree.
- `system/subscription` subscribe/unsubscribe on `host/filesystem/*` — for the reverse-write subscription (§5).
- `system/content` ingest/get on the `system/content` namespace — for persisting blob + chunks during `read`/`write`/`watcher` and for fetching missing chunks during reverse-write.
- `system/tree:put` on `system/content/descriptor/*` — for descriptor publication (§4.1 + §2.5 `publish_descriptors`). Always declared in the manifest as potential authority; actual use is gated per-root by `RootConfigData.publish_descriptors`. Deployments that never enable descriptor publication never exercise this grant; the cap is declared-but-unused with no observable behavior.
- `system/tree` get on `system/config/host/filesystem/root/*` — for reading a root's configuration (§2.5, §8.1). The handler never writes one.
- `system/tree` get/put on `system/config/host/filesystem/watch/*` — for the watcher state (§2.6, §4.5).

### 3.2 Write Request

```
host/filesystem/write-request := {
  fields: {
    bytes:       {type_ref: "primitive/bytes", optional: true}
                 ; Raw payload — handler chunks via FastCDC and stores
                 ; the blob + chunks under the CONTENT v3.5 substrate.
    content:     {type_ref: "system/hash",     optional: true}
                 ; Existing blob hash — handler resolves the blob in the
                 ; content store, reassembles bytes per CONTENT §3.4, and
                 ; writes to disk. No re-transmit; dedup write path.
    media_type:  {type_ref: "primitive/string", optional: true}
                 ; Optional override; defaults to handler's media-type
                 ; guess from the path extension when absent.
    create_dirs: {type_ref: "primitive/bool",   optional: true}
                 ; Create parent directories if they don't exist (default: false)
  }
}
```

**Presence rule.** Exactly one of `bytes` / `content` MUST be present. Both-set returns **400 `ambiguous_input`**; neither-set returns **400 `missing_input`**. The shape parallels CONTENT §6.3's envelope-or-entity input-mode discipline, and **`EXTENSION-CONTENT` Appendix A is the authority for these two codes** — the condition is the same one, so the spelling is the same one.

**Bytes-mode size constraint.** Bytes-mode carries the full payload in `WriteRequestData.bytes` inside a single EXECUTE envelope. Per `ENTITY-CORE-PROTOCOL.md` §1.1.4, the transport layer applies a frame limit (default ~16 MiB on TCP, negotiable). Bytes-mode write is therefore bounded by the negotiated frame max — a payload exceeding it returns a transport-level error (typically `frame too large`). It is not a capability ceiling; it is the wire-layer constraint at this surface.

**Larger-file pattern (content-mode).** For files exceeding the transport frame max, use content-mode: (1) caller chunks bytes via the shared CONTENT chunker (or a CONTENT-aware client); (2) caller calls `system/content:ingest` with the envelope of chunks + blob per CONTENT v3.5 §6.3 (envelope mode handles chunked ingestion); (3) caller calls `host/filesystem:write` in content-mode with `{content: blob_hash}` — no bytes traverse the wire, only the hash reference. The content store handles the chunked persistence; the file entity references the blob; cross-handler dedup applies as usual. This is the principled path for arbitrary file sizes; bytes-mode is the ergonomic affordance for "small enough to fit in one envelope."

**SDK / client-library affordance (informative).** The two-mode shape is honest at the protocol layer — bytes-mode and content-mode each express a different transport reality. It is not the right shape at the application layer, where the user-mode call is uniformly *"write these bytes to this file."* A client library wrapping `host/filesystem` SHOULD provide a single `write_file(path, bytes, …)` affordance that routes internally: payloads fitting comfortably under the negotiated frame max go through bytes-mode in one call; payloads above route through the SDK's local FastCDC chunker → `system/content:ingest` (envelope mode) → `host/filesystem:write` in content-mode. The caller never sees the routing. This is the GUIDE-EXTENSION-DEVELOPMENT.md §2 layering: *"An extension is NOT an application. Applications consume extensions through the SDK; they don't redefine system semantics."* The protocol exposes both modes precisely so the SDK can route between them; the SDK papers over the distinction. Deployments without an SDK fall back to caller-managed mode selection per the rules above.

### 3.3 Watch Request

```
host/filesystem/watch-request := {
  fields: {
    action:      {type_ref: "primitive/string", optional: true}
                 ; "start" (default) or "stop"
    debounce_ms: {type_ref: "primitive/uint", optional: true}
                 ; Override default debounce window (default: 2000)
  }
}
```

The root to watch is the request's resource (§4.5), never a field of the request.

### 3.4 List Request

```
host/filesystem/list-request := {
  fields: {
    cursor: {type_ref: "primitive/string", optional: true}
            ; The name of the last entry of the previous page (§4.2). Absent: the first page
    limit:  {type_ref: "primitive/uint", optional: true}
            ; Entries per page. Absent: LIST_DEFAULT_LIMIT. Above LIST_MAX_LIMIT: LIST_MAX_LIMIT. 0: 400 invalid_params
  }
}
```

`list`'s params MAY be absent: the first page at the default limit.

---

## 4. Operations

### 4.0 Resource resolution — normative, and it binds every operation below

**Every operation in this section resolves its target through `effective_targets(ctx.resource,
ctx.local_peer_id)` (`ENTITY-CORE-PROTOCOL.md` §5.2) and acts on `effective[0]`. A handler MUST NOT
read `ctx.resource.targets[0]` `[MUST]`.**

`effective_targets` is the targets a request actually names, after the caller's **own** exclusions. The dispatch-level authorizer skips every target the caller excluded; a handler that read `targets[0]` would act on a target the caller named, excluded, and so cleared authorization for vacuously.

**The arity answers per `ENTITY-CORE-PROTOCOL.md` §3.3's 400 row, counted on the EFFECTIVE list:**

```
resolve_target(ctx):
  ; The single shape every op in §4 uses. Stated once here; the blocks below
  ; call it rather than restating it, because a rule restated per operation is
  ; a rule that drifts per operation.
  effective = effective_targets(ctx.resource, ctx.local_peer_id)   ; CORE §5.2
  if len(effective) == 0:
    return error(400, "path_required", "operation requires a resource target")
  if len(effective) != 1:
    return error(400, "ambiguous_resource", "operation requires exactly one resource target")
  if is_pattern(effective[0]):
    return error(400, "malformed_resource", "operation requires a concrete path, not a pattern")
  return effective[0]
```

- **empty** → `400 path_required`. **This IS the absent case** — a request naming one target and
  excluding it asks for nothing.
- **more than one** → `400 ambiguous_resource`. Answering this code for an *absent* resource inverts
  the two and is non-conformant.
- **a single pattern target** → `400 malformed_resource`. These operations take a concrete path.

**When the operating system refuses `[MUST]`.** A grant is an upper bound on a bridge: what a caller can do is its grant intersected with what the operating system lets this process do. Every operation and every callsite §8.3 names answers a refusal by the filesystem of an access the grant covered (permission denied, operation not permitted, a read-only filesystem) with **`403 filesystem_refused`**. That is this extension's domain refusal, not a capability denial. Every other filesystem failure is **`500 io_error`** (`ENTITY-CORE-PROTOCOL.md` §3.3). **A refusal is never `404`:** absent means the operating system said *no such file* (ENOENT, ENOTDIR) and nothing else. A platform `exists()` that answers false on a permission failure does not answer it. `403 read_only_root` (configuration) and `403 filesystem_refused` (the operating system) are different facts, and neither is reported as the other. A host SHOULD configure `read_only` on a root it can tell the process may only read.

**The selection carries the authority; the count is only the ambiguity rule.** `targets:[P,Q] exclude:[P]` with `Q`
in-grant has effective `[Q]`, size one, while `targets[0]` is still `P`.

### 4.1 Read

Read a file from the filesystem, chunk it via FastCDC, persist blob + chunks to the content store, bind the file entity into the tree, and return the file entity. The response envelope's `included` map carries the blob entity always; chunks are included when the blob's `total_size ≤ 64 KiB` (CONTENT v3.5 §4.3).

```
EXECUTE host/filesystem  operation: "read"
  resource: {targets: ["host/filesystem/shared/readme.md"]}
  params: null
```

```
handle_read(ctx):
  tree_path = resolve_target(ctx)          ; §4.0 — effective[0], never targets[0]
  root      = find_root_mapping(tree_path)
  if root is null: return error(404, "root_mapping_not_found")

  relative_path = strip_prefix(tree_path, root_prefix(root))
  fs_path       = root.filesystem_root + relative_path

  if not exists(fs_path):   return error(404, "file_not_found")      ; ENOENT/ENOTDIR only (§4.0)
  if is_directory(fs_path): return error(400, "use_list_for_directories")

  raw_bytes = read_file(fs_path)            ; a refusal is 403 filesystem_refused (§4.0)

  ; CONTENT v3.5 §3.6 — chunk + persist via the shared substrate
  blob, chunks = build_blob_fastcdc(raw_bytes, CHUNK_SIZE)   ; CONTENT §1.3
  for chunk in chunks:
    content_store.put(chunk)
  blob_hash = content_store.put(blob)

  stat = file_stat(fs_path)
  file_entity = {
    type: "host/filesystem/file"
    data: {
      path:        relative_path
      size:        stat.size
      modified_at: stat.mtime_ms
      content:     blob_hash
      media_type:  guess_media_type(relative_path)    ; optional; absent when unknown
    }
  }

  ; Emit to tree — caches the read result; subsequent tree get returns
  ; the cached entity without touching the filesystem. Unchanged bytes
  ; are not a write (§6.2): a path whose bound content is this blob is
  ; not rebound.
  if bound_content(tree_path) != blob_hash:
    ctx.emit(tree_path, file_entity)

  ; CONTENT v3.5 §5.2 MUST: blob always included
  ctx.include(blob_hash, blob)
  ; CONTENT v3.5 §4.3 SHOULD: chunks included when blob fits the inline threshold
  if blob.data.total_size <= INLINE_THRESHOLD:
    for chunk in chunks:
      ctx.include(chunk.content_hash, chunk)

  ; Descriptor publication — gated on per-root flag (§2.5)
  if root.publish_descriptors and file_entity.data.media_type is not null:
    publish_descriptor(blob_hash, file_entity.data.media_type)

  return {status: 200, result: file_entity}
```

`INLINE_THRESHOLD` is the CONTENT constant (64 KiB = 65536 bytes per CONTENT §10.1). The inline-include boundary at `total_size ≤ INLINE_THRESHOLD` is a MUST (see §10 conformance) — making the inline-include boundary cross-impl-uniform avoids divergent wire shapes for the same file across implementations.

`guess_media_type(path)` derives an IANA media type from the path extension via the platform's mime registry (Go's `mime.TypeByExtension`, Python's `mimetypes.guess_type`, equivalent in Rust). Returns absent when the extension is unknown; the `media_type` field stays absent rather than carrying a guessed-wrong value.

`publish_descriptor(blob_hash, media_type)` constructs a `system/content/descriptor` entity per CONTENT v3.5 §2.4 with `content = blob_hash`, computes its content hash to determine `D_hex`, and binds at the canonical path `/{local_peer}/system/content/descriptor/{B_hex}/{D_hex}` via `system/tree:put`. The descriptor body's `content` field carries the blob hash; the path embeds it again — CONTENT v3.5 §5.3's MUST integrity check on the consumer side gates against any path-corruption mismatch.

After a `read`, the file entity is available at the tree path. A subsequent `tree get` at the same path returns the cached entity without touching the filesystem. The entity tree is a projection of the filesystem, not the filesystem itself. The projection is updated by `read`, by the file watcher (§6), or by external writes (sync, remote operations) that the reverse write subscription (§5) translates back to disk.

### 4.2 List

List directory contents from the filesystem, one page at a time.

```
EXECUTE host/filesystem  operation: "list"
  resource: {targets: ["host/filesystem/shared/"]}
  params: null                                   ; or {type: "host/filesystem/list-request", data: {cursor, limit}}
```

**The order is normative `[MUST]`:** entries ascending by the bytes of their name's UTF-8 encoding, as bound (after
§8.5a's normalization). Files and directories are interleaved; how a host presents them is the host's. **The cursor is
the name of the last entry returned `[MUST]`**, and the next page is the admitted entries whose names sort strictly
after it. Any implementation given a cursor another produced returns the same next page. A cursor naming an entry that
has since gone still works, and **a cursor is compared, never resolved as a path.** An entry created behind the cursor
while paging is not returned; the reverse write and a later listing are for that. A handler MAY return fewer than
`limit` entries to fit the frame budget, and **MUST then return a cursor**.

| Constant | Value |
|---|---|
| `LIST_DEFAULT_LIMIT` | 256 |
| `LIST_MAX_LIMIT` | 1000 |

```
handle_list(ctx):
  tree_path = resolve_target(ctx)          ; §4.0 — effective[0], never targets[0]
  root      = find_root_mapping(tree_path)
  if root is null: return error(404, "root_mapping_not_found")

  relative_path = strip_prefix(tree_path, root_prefix(root))
  fs_path       = root.filesystem_root + relative_path

  if not exists(fs_path): return error(404, "directory_not_found")   ; ENOENT/ENOTDIR only (§4.0)

  limit = params.limit or LIST_DEFAULT_LIMIT
  if limit == 0: return error(400, "invalid_params", "limit must be at least 1")
  limit = min(limit, LIST_MAX_LIMIT)

  admitted = []
  for entry in read_dir(fs_path):              ; a refusal is 403 filesystem_refused (§4.0)
    if matches_exclude(entry.name, root.exclude): continue
    ; Include filter applies to files only — never refuses directory
    ; descent (otherwise a "*.md" filter would skip subdirs containing
    ; matching files).
    if not is_directory(entry) and not matches_include(entry.name, root.include): continue

    child = {
      name:        entry.name
      entity_path: tree_path + entry.name
      entry_type:  "directory" if is_directory(entry) else "file"
      size:        entry.size if is_file(entry) else null
      modified_at: entry.mtime_ms
    }
    admitted.append(child)

  sort admitted ascending by utf8_bytes(child.name)
  after    = [c for c in admitted if params.cursor is null or utf8_bytes(c.name) > utf8_bytes(params.cursor)]
  children = after[0:limit]

  dir_entity = {
    type: "host/filesystem/directory"
    data: {path: relative_path, children: children, total: len(admitted)}
  }
  if len(after) > len(children):
    dir_entity.data.cursor = children[len(children)-1].name
  return {status: 200, result: dir_entity}
```

### 4.3 Write

Write content to the filesystem and update the tree. The write request carries either raw `bytes` (handler chunks via FastCDC) or a `content` blob hash (handler reassembles from chunks already in the content store — first-class dedup write path; no re-transmit).

```
EXECUTE host/filesystem  operation: "write"
  resource: {targets: ["host/filesystem/shared/readme.md"]}
  params: {
    type: "host/filesystem/write-request"
    data: {bytes: h'23 48 65 6c 6c 6f 0a'}
  }
```

```
handle_write(ctx, params):
  tree_path     = resolve_target(ctx)      ; §4.0 — effective[0], never targets[0]
  root          = find_root_mapping(tree_path)
  if root is null: return error(404, "root_mapping_not_found")
  if root.read_only: return error(403, "read_only_root")

  relative_path = strip_prefix(tree_path, root_prefix(root))
  fs_path       = root.filesystem_root + relative_path

  has_bytes   = params.bytes is not null    ; presence, not non-emptiness
  has_content = params.content is not null
  if has_bytes and has_content:
    return error(400, "ambiguous_input", "specify bytes or content, not both")
  if not has_bytes and not has_content:
    return error(400, "missing_input", "specify bytes or content")

  ; NOTE: presence test is `params.bytes is not null`, NOT `len > 0`. A zero-byte
  ; write (empty file via bytes-mode) is a legitimate operation. Wire encoding
  ; carries the distinction: absent field decodes to null, present-but-empty to
  ; an empty byte string. The presence check honors that distinction.

  if has_bytes:
    raw_bytes = params.bytes
    blob, chunks = build_blob_fastcdc(raw_bytes, CHUNK_SIZE)   ; CONTENT §1.3
    for chunk in chunks:
      content_store.put(chunk)
    blob_hash = content_store.put(blob)
  else:
    blob_hash = params.content
    blob      = content_store.get(blob_hash)
    if blob is null: return error(404, "content_not_found")
    raw_bytes = reassemble_content(blob)              ; CONTENT v3.5 §3.4

  if params.create_dirs:
    ensure_parent_dirs(fs_path)
  atomic_write_file(fs_path, raw_bytes)               ; MUST per §4.3 below; refusal per §4.0

  stat = file_stat(fs_path)
  file_entity = {
    type: "host/filesystem/file"
    data: {
      path:        relative_path
      size:        stat.size
      modified_at: stat.mtime_ms
      content:     blob_hash
      media_type:  params.media_type or guess_media_type(relative_path)
      written:     true
    }
  }
  if bound_content(tree_path) != blob_hash:           ; unchanged bytes are not a write (§6.2)
    ctx.emit(tree_path, file_entity)

  ctx.include(blob_hash, blob)
  if blob.data.total_size <= INLINE_THRESHOLD:
    for chunk in chunks_of(blob):                     ; bytes-mode: see note below
      ctx.include(chunk.content_hash, chunk)

  return {status: 200, result: file_entity}
```

`chunks_of(blob)` enumerates the blob's chunk list from the content store. In the **dedup-write branch** this is the only available source (the chunks were already there from sync or prior writes). In the **bytes-mode branch** the freshly-built `chunks` collection is still in scope from `build_blob_fastcdc` — implementations MAY reuse that binding directly instead of re-fetching from the content store. Both shapes are conformant; the spec uses `chunks_of(blob)` uniformly for readability.

**What a `200` acknowledges.** A `200` from `write` means the bytes are on this peer's disk, written atomically, and the file entity is bound. It is the only operation here whose acknowledgement is about a disk. A tree write under a root (sync, a remote `tree put`) is acknowledged by the tree; the disk follows by the reverse write (§5), and nothing acknowledges the disk to that writer.

**Atomic write `[MUST]`.** Implementations MUST use an atomic write pattern that ensures a power loss leaves the prior content intact or commits the new content in full. The reference pattern is: open a sibling temp file in the same directory as the target; write all bytes; fsync the temp file; close; rename atomically to the target path; **on POSIX, open the parent directory, fsync it, close — this ensures the directory-entry update for the rename is durable, not merely queued by the kernel.** Without the parent-dir fsync, a power loss within the kernel writeback window can silently drop the rename even though the temp file is durable; per POSIX `fsync(2)` and ext4/xfs/btrfs semantics, `rename()` returning success means the kernel has *queued* the directory-entry update, not that it is on stable storage. On Windows, `MoveFileEx` with `MOVEFILE_REPLACE_EXISTING` provides equivalent semantics without the parent-dir fsync step. The non-atomic alternative (truncate + write in place) is non-conformant: a torn file is read by the watcher as content and synchronized to every peer. The reverse-write path (§5.3) carries the same MUST. The recipe is the implementation's (§10.4); the outcome is not.

**Streaming for large files (SHOULD).** Implementations SHOULD provide streaming reassembly for blob sizes above a threshold (RECOMMENDED: 64 MiB). The reference pattern: instead of materializing the full payload via `reassemble_content(blob)` into a single in-memory buffer, stream chunk-by-chunk from the content store directly into the FS write pipeline. The atomic-write SHOULD above still applies (sibling temp file, fsync, rename, parent-dir fsync on POSIX); the difference is the write phase consumes a stream rather than a buffer.

Implementations SHOULD also provide streaming ingest for the read / bytes-write side: chunk the file via a streaming FastCDC scanner (e.g., the `fastcdc` Rust crate's `v2020::StreamCDC`, or equivalent windowed scanner) instead of `read_file()` + chunker-over-buffer. The cross-impl conformance gate (CONTENT v3.5 §3.6.5 / §3.7 byte-identical chunk boundaries) is unchanged — the same FastCDC algorithm running over windowed input produces the same boundaries as over a full buffer; streaming is wire-conformant.

The 64 MiB threshold is RECOMMENDED, not normative. Implementations MAY stream for all blob sizes; deployments with tight latency requirements on small files MAY in-memory-buffer below their own threshold. Per CONTENT v3.5 §3.4 reassembly is Reference-classified — both in-memory and streaming shapes are conformant.

### 4.4 Delete

Remove a file from the filesystem and the tree.

```
EXECUTE host/filesystem  operation: "delete"
  resource: {targets: ["host/filesystem/shared/old-file.txt"]}
  params: null
```

```
handle_delete(ctx):
  tree_path     = resolve_target(ctx)      ; §4.0 — effective[0], never targets[0]
  root          = find_root_mapping(tree_path)
  if root is null: return error(404, "root_mapping_not_found")
  if root.read_only: return error(403, "read_only_root")

  relative_path = strip_prefix(tree_path, root_prefix(root))
  fs_path       = root.filesystem_root + relative_path

  existed = exists(fs_path)
  if existed:
    delete_file(fs_path)

  ctx.remove(tree_path)

  deleted_entity = {
    type: "host/filesystem/deleted"
    data: {path: relative_path, existed: existed}
  }
  return {status: 200, result: deleted_entity}
```

Deletion of the file entity from the tree leaves the blob + chunks in the content store (CONTENT v3.5 §6.6 persistence-by-default). A subsequent `write` of new content at the same path produces a new blob; both blobs coexist in the content store. The EXTENSION-GC graduation will define the normative reachability contract; until then, the content store grows monotonically by design.

### 4.5 Watch

Start or stop filesystem monitoring for a configured root. The operation manages the watcher configuration entity — creating or updating it at `system/config/host/filesystem/watch/{root}`. See §6 for the watcher behavior.

**The resource names the root `[MUST]`.** `watch`'s target is `host/filesystem/{root}`, resolved by §4.0, so a grant admits `watch` on the roots its `resources` covers, as for every other operation. A target that is not exactly a root's path is `400 invalid_request`.

```
EXECUTE host/filesystem  operation: "watch"
  resource: {targets: ["host/filesystem/shared"]}
  params: {
    type: "host/filesystem/watch-request"
    data: {action: "start"}
  }
```

```
handle_watch(ctx, params):
  target = resolve_target(ctx)                        ; §4.0
  if target is error: return target
  rest = strip_prefix(target, "/" + ctx.local_peer_id + "/host/filesystem/")
  if rest is null or rest is empty or rest contains "/":
    return error(400, "invalid_request", "watch names exactly one root")
  root_name = rest
  action    = params.action or "start"

  config_path = "system/config/host/filesystem/root/" + root_name
  root = ctx.entity_tree.get(config_path)
  if root is null: return error(404, "root_mapping_not_found")

  watcher_path = "system/config/host/filesystem/watch/" + root_name

  if action == "stop":
    existing = ctx.entity_tree.get(watcher_path)
    if existing is null: return error(404, "watcher_not_found")
    stop_platform_watcher(root_name)
    watcher_entity = {
      type: "host/filesystem/watcher-config"
      data: {root_name: root_name, status: "stopped"}
    }
    ctx.entity_tree.put(watcher_path, watcher_entity)
    return {status: 200, result: watcher_entity}

  ; action == "start"
  debounce_ms = params.debounce_ms or 2000
  if root_identity(root) != recorded_identity(root):  ; §6.4: not this root's directory
    write_watcher_error(watcher_path, "root_identity_changed")
    return error(409, "conflict", "root_identity_changed")
  err = start_platform_watcher(root.data.filesystem_root, root.data.exclude)
  if err is null: err = initial_scan(root)            ; §6.2: the root is checked before any walk
  if err is not null:
    watcher_entity = {
      type: "host/filesystem/watcher-config"
      data: {root_name: root_name, status: "error", error_message: err.reason}
    }
    ctx.entity_tree.put(watcher_path, watcher_entity)
    return error(err.status, err.code)                ; 403 filesystem_refused, or 500 io_error (§4.0)
  watcher_entity = {
    type: "host/filesystem/watcher-config"
    data: {root_name: root_name, status: "active", debounce_ms: debounce_ms}
  }
  ctx.entity_tree.put(watcher_path, watcher_entity)
  return {status: 200, result: watcher_entity}
```

**A watch reports what it observed, not what was configured `[MUST]`.** `"active"` is written only after the platform watcher started and the initial scan of the root succeeded. A root the process cannot enumerate is `"error"` with the reason, never a running, empty folder.

---

## 5. Reverse Write (Tree → Filesystem)

When an entity is stored in the tree at a path matching a root prefix — by sync, by a remote peer, by any tree put — the handler detects it via subscription and writes the corresponding file to the filesystem.

This is the mechanism that makes sync produce actual files on disk.

### 5.1 Subscription Setup

On startup, for each configured root, the handler subscribes to tree changes at the root's prefix:

```
setup_reverse_write(root):
  subscribe(
    pattern:       root_prefix(root) + "*"
    events:        ["created", "updated", "deleted"]
    deliver_to:    {uri: "system/inbox/host/filesystem/reverse/" + root.name}
    deliver_token: <handler's deliver token>
  )
```

If EXTENSION-CONTINUATION is installed, a continuation at the inbox path handles the notification automatically. Without it, the handler processes inbox deliveries directly.

**Subscription-mechanism flexibility.** The §10.1 MUST ("Reverse write via subscription on configured root prefixes") pins observable behavior — reverse-write fires for tree changes within configured root prefixes — not the subscription wiring. Implementations MAY satisfy it by (a) calling `system/subscription:subscribe` per-root as shown above, or (b) consuming a single global tree-change event stream and filtering by configured root prefixes in the handler. Both shapes are conformant. The pseudocode shows the per-root form because it composes naturally with the inbox-delivery path; the global-stream form is the simplest shape for a handler that already has tree-change observability for other reasons.

### 5.2 Notification Handler

```
on_tree_change_notification(notification):
  tree_path = notification.uri
  event     = notification.event

  if event == "deleted":
    reverse_delete(tree_path, notification.previous_hash)
    return

  entity = content_store.get(notification.hash)
  if entity is null: return
  if entity.type != "host/filesystem/file": return    ; Only reverse-write file entities

  root = find_root_mapping(tree_path)
  if root is null: return
  if root.read_only: return

  reverse_write(root, tree_path, entity)
```

### 5.3 Write Algorithm

```
reverse_write(root, tree_path, file_entity):
  relative_path      = strip_prefix(tree_path, root_prefix(root))
  fs_path            = root.filesystem_root + relative_path
  incoming_blob_hash = file_entity.data.content

  ; Fetch the incoming blob entity early — its chunking and chunk_size are
  ; required for the circuit-breaker recompute (§5.5) and we'll need the
  ; entity for reassembly.
  blob = content_store.get(incoming_blob_hash)
  if blob is null: return    ; Blob entity not yet arrived; await next sync delivery
  incoming_chunk_size = blob.data.chunk_size         ; CONTENT §3.3 — the author's claim

  ; Loop prevention — early-out when local FS already matches.
  ; The circuit-breaker recompute MUST use the incoming blob's own chunking
  ; and chunk_size (per §5.5), not the consumer's own; otherwise a blob made
  ; at another pair re-chunks the on-disk file wrongly, hashes diverge, and
  ; the circuit-breaker spuriously rewrites identical content. Where they
  ; cannot be chunked at (CONTENT §3.3), the comparison answers differs: write.
  if exists(fs_path):
    current_bytes      = read_file(fs_path)
    current_blob, err  = build_blob(current_bytes, blob.data.chunking,
                                    incoming_chunk_size)
    if err is null and content_hash(current_blob) == incoming_blob_hash:
      return    ; Filesystem already matches — skip

  raw_bytes = reassemble_content(blob)               ; CONTENT v3.5 §3.4
  if raw_bytes is null:
    record_pending(root, tree_path, file_entity)     ; §5.6; runs when the bytes arrive
    return

  ensure_parent_dirs(fs_path)
  err = atomic_write_file(fs_path, raw_bytes)        ; MUST per §4.3
  if err is not null:
    record_pending(root, tree_path, file_entity)     ; §5.6; a refusal is never silent
    record_refusal(root, tree_path, err)
    return
  clear_pending(root, tree_path)
```

Same atomic-write SHOULD as §4.3 applies — including the parent-directory fsync on POSIX after the rename, which is critical for the reverse-write path. The reverse-write path is the more critical one for atomicity, since the input is incoming sync content (not a local user action); a power loss mid-reverse-write produces a half-applied sync, and a lost rename (no parent-dir fsync) silently undoes the sync without a detection signal.

The streaming-reassembly SHOULD from §4.3 applies symmetrically and is **especially load-bearing** for reverse-write: incoming sync payloads can be arbitrarily large (multi-GB syncs are an ordinary case), and the reverse-write path is the more common large-payload site than user-initiated writes. Streaming reassembly directly into the FS write pipeline avoids materializing the full blob in memory; CONTENT v3.5 §3.4 Reference-classification covers both shapes.

If chunks are missing from the local content store (a partial sync delivery), `reassemble_content` returns the canonical `503 blob_pending_sync` error per `EXTENSION-CONTENT.md` §3.4. CONTENT §7.1 / §7.2 govern how missing chunks arrive; reverse-write is the consumer, not the fetcher.

**A reverse write waiting for bytes runs when they arrive `[MUST]`.** A chunk arriving is not a tree change, so no subscription fires for it. A reverse write that returned for absent bytes is pending for that path (§5.6). **The handler is signalled for that path once the file's chunks are all admitted for the write's writer `[MUST]`**, not only held: a reverse write's bytes must be admissible for its writer (`ENTITY-CORE-PROTOCOL` §6.8, *a hash the request names is authority to nothing*), and an ingest binds after it stores, so a signal at *held* would run the write one step early, find it unadmitted, and never fire again. **The signal binds whoever stores the bytes:** the content store's put and a binding at `system/content/{hex}` are each one, and the kernel need not fetch. The handler MAY fetch missing chunks under its own grant (§9). The signal is local to the peer and has no wire form. It is an event, never a poll. A file whose bytes this peer does not keep is never written to the disk, and no placeholder is written.

**A write whose bytes are held but never readable by its writer is pending too `[MUST]`**, until the tree path changes. The tree keeps the binding and the disk keeps its file. It never covers a write the disk already holds: when the disk holds the entity at the path (this peer saw it there, or the disk's bytes are its blob at this peer's chunking), nothing is written and nothing is pending, so a peer's own writes, which come back to the reverse write with no principal, are never frozen as pending.

**A reverse write the filesystem refuses is never silent `[MUST]`.** It has no caller to answer. The tree keeps the incoming entity, the tree and the disk diverge, and the refusal is recorded (§5.6). It is retried on the next notification for that path, when the root's watcher starts, or when whoever runs the peer asks; **never in a loop.**

### 5.4 Reverse Delete

```
reverse_delete(tree_path, previous_hash):
  root = find_root_mapping(tree_path)
  if root is null: return
  if root.read_only: return

  relative_path = strip_prefix(tree_path, root_prefix(root))
  fs_path       = root.filesystem_root + relative_path
  if not exists(fs_path): return

  ; Only what the tree deleted moves. previous_hash is the file entity the
  ; tree held at the path (EXTENSION-SUBSCRIPTION §2).
  deleted = content_store.get(previous_hash) if previous_hash else null
  if deleted is null or deleted.type != "host/filesystem/file":
    keep_as_conflict(root, tree_path); return       ; cannot compare: keep
  blob = content_store.get(deleted.data.content)
  if blob is null:
    keep_as_conflict(root, tree_path); return
  current, err = build_blob(read_file(fs_path), blob.data.chunking,
                            blob.data.chunk_size)   ; as §5.3 compares
  if err is not null or content_hash(current) != deleted.data.content:
    keep_as_conflict(root, tree_path); return       ; differs, or not comparable

  keep_for_recovery(root, fs_path)                   ; never unlink
```

**A deletion that arrives from elsewhere never unlinks `[MUST]`.** It is the one reverse write the tree cannot rebuild:
the file's bytes may be held nowhere else.

- **The file is kept for recovery** in `.entity/host-filesystem/recovery/` under its root (§8.4a). That directory is
  the peer's own state, which no root serves. Its retention is bounded and the owner's to configure; how it is laid
  out and how a file is restored from it are the host's.
- **It moves only when the disk holds what the tree deleted**, compared with the entity at the event's `previous_hash`
  as §5.3's loop prevention compares, under that entity's own chunking. A disk file that differs is a local change that
  raced the deletion.
- **When the comparison cannot be made, the file stays**, exactly as when it differs: the event carries no
  `previous_hash`, this peer does not hold that entity, or it cannot read the entity's content. A comparison that does
  not happen is never read as a match.
- **A file that stays is surfaced as a conflict on that path** (§5.6's last bullet), and the watcher binds it again.

### 5.5 Loop Prevention

The reverse write and the file watcher (§6) can create a feedback loop:

```
file change → watcher → tree put → subscription fires → reverse write → file change → ...
```

The blob-hash comparison in §5.3 is the primary circuit breaker. When the handler writes to the tree (via `read`, `write`, or watcher), the filesystem already has that content. The reverse write detects `current_blob_hash == incoming_blob_hash` and skips. Same bytes ⇒ same FastCDC chunks ⇒ same blob hash — the comparison is sufficient **as long as both sides chunk with the same parameters**.

**Circuit-breaker recompute MUST use the incoming blob's `chunk_size` field (normative).** When the reverse-write handler recomputes the on-disk file's blob hash for the circuit-breaker comparison, it MUST chunk the on-disk file using the `chunk_size` value carried in the incoming blob entity (CONTENT §2.1 — recorded on every `system/content/blob` entity), **not** the consumer's own `CHUNK_SIZE`. It chunks with the incoming blob's `chunking` as well. **Where the recompute cannot run at those parameters, the comparison answers *differs* and the write proceeds `[MUST]`** (CONTENT §3.3). A recompute failure never drops the write. Using its own produces hash divergence whenever the incoming blob was made at another pair (CONTENT §3.3: a reader accepts any declared pair); this breaks cross-peer dedup and triggers unnecessary rewrites that loop the content back to the sender. The pseudocode in §5.3 reflects this — `build_blob(current_bytes, blob.data.chunking, incoming_chunk_size)` reads both off the fetched blob entity and uses them for the recompute. The consumer's `CHUNK_SIZE` is only relevant for forward chunking (the watcher path and user writes when the consumer is producing the blob), never for the circuit-breaker recompute.

For tree deletes → filesystem deletes → watcher detects deletion → tree delete: the second tree delete is a no-op (path already unbound).

Implementations MAY additionally track which tree paths were recently written by the handler itself and skip reverse write for those paths within a short window, as a performance optimization that avoids the cost of read-and-rechunk on the loop-back path. This is not required for correctness — the blob-hash circuit breaker handles it.

### 5.6 The disk-state record `[MUST]`

**The handler keeps, per root, a record of the disk's state.** It is this peer's own state:

- **It is local and never travels.** It is not carried on a bound entity, not bound under a root's prefix, and not under
  any prefix a sync grant covers. A disk's state is a fact about one peer's disk, and one peer's failures are not a
  counterpart's to read.
- **It holds, at least:** the root's identity (§2.5); each pending reverse write, with the path, the entity hash the tree holds there, and what the
  disk held at that path when the write became pending (absent, or the content hash found); the last refusal (path,
  code, time); and each name collision (§8.5a). The watcher's state stays in its configuration entity (§2.6).
- **It is bounded by the host, per root.** At the bound the root's watcher reports `"error"` with the reason, and the
  root stops reconciling until the record is cleared. **A full record never evicts an entry**: a dropped pending write
  reads as *no pending write*, which is the deletion the record exists to prevent.
- **A pending entry clears** when its write lands, when the tree path changes again, or when the path is unbound. It is
  retried as §5.3 says. Clearing it by hand drops the write and leaves the tree and the disk diverged, visibly.
- **A pending entry restored after a restart guards its path `[MUST]`**, and its write lands when the path is written
  again. The writer's admission was the request's own and is not persisted, so the restored write is admitted for
  nobody and fails closed; persisting the admission would arm standing authority from a record.
- **A reconciliation never unbinds or rebinds a path while a pending write is recorded for it and the disk still holds
  what the entry recorded.** Reading that absence as a deletion loses the file from the tree. Re-indexing the old file
  rolls the incoming version back and sends the rollback on.
- **If the disk changed since the entry was recorded**, a real local change raced a pending delivery. It is surfaced as
  a conflict on that path, with both versions kept, and never applied silently in either direction.
- **What this peer last saw on its disk at each path of a root survives a start `[MUST]`.** A start that holds no
  such record cannot tell a write it missed from a local change, and its enumeration would index the old file over the
  tree. It is the root's own state: where the handler keeps it on the disk, it is under §8.4a's directory. How often
  it is written is the host's. **A record older than the disk at a path is evidence that something changed there**,
  read as §5.7 reads a changed path: it never admits the disk's bytes as a local change over a tree that moved. A
  read-only root keeps none across a start: nothing is reverse-written there.

Where the rest of the record is stored is the implementation's.

### 5.7 Reconciling from state `[MUST]`

**A notification is a wake-up, never the record.** What happened is in the tree, and what the disk held is in the
disk-state record (§5.6), so a lost event costs latency, never a file, once the handler reconciles the two. What a lost
event takes with it is the writer, and a write with no writer is admitted for nobody, as a restored pending entry is
(§5.6).

- **A handler that cannot show it received every tree change under a root since it last reconciled it reconciles the
  root from state `[MUST]`:** after a dropped event, a refused or failed delivery, and at every start. Where delivery
  can drop, the drop is detected, as §10.2 requires of the watcher.
- **Reconciling compares, for each path under the root, the entity the tree binds with what this peer last saw on its
  disk there (§5.6):**
  - **The tree changed and the disk still holds what this peer last saw:** an incoming write this peer missed. It is
    recorded pending (§5.6) with no writer, so it guards its path, and **no rescan, enumeration or watcher flush
    indexes the old disk file over it.** It lands when the path is written again, as a restored entry does.
  - **The tree binds a path this peer never saw, and the disk holds nothing there:** a create this peer missed. It is
    pending with no writer, as a missed write is, and guards its path.
  - **This peer last saw the path and the tree no longer binds it:** a deletion this peer missed. It is applied as a
    deletion that arrives is (§5.4): kept for recovery while the disk holds what this peer last saw there, and
    otherwise a conflict, both kept. It writes no bytes and admits nothing.
  - **Both changed:** a conflict (§5.6's last bullet), both kept.
- **The owner's authority is never applied to a found write `[MUST NOT]`.** A party that may bind a hash it cannot
  read could otherwise force a drop, by flooding, and have the owner's authority write those bytes to a disk the party
  can `read`. Admission stays the writer's, or nobody's.
- **A host SHOULD size its delivery so that ordinary pulls do not drop.** That is a mitigation; correctness never rests
  on it, since no delivery survives a restart.

---

## 6. File Watcher (Filesystem → Tree)

The file watcher monitors a filesystem directory for changes and translates them into entity tree writes. This is the mechanism that makes local edits propagate through the entity protocol.

### 6.1 Configuration

The watcher is managed through the `watch` operation (§4.5), which creates and updates configuration entities at `system/config/host/filesystem/watch/{root}`. The configuration entity persists the watcher state across peer restarts.

On startup, implementations MAY scan for existing watcher configuration entities with `status: "active"` and automatically resume those watchers. This behavior is implementation-defined.

### 6.2 Mechanism

The watcher uses platform-native filesystem notification APIs:

| Platform | API |
|----------|-----|
| Linux | inotify |
| macOS | FSEvents / kqueue |
| Windows | ReadDirectoryChangesW |

On detecting a filesystem change:

```
on_fs_change(fs_event_type, fs_path):
  root = find_root_for_fs_path(fs_path)
  if root is null: return

  relative_path = strip_prefix(fs_path, root.filesystem_root)
  if matches_exclude(relative_path, root.exclude): return
  ; Same include-filter discipline as list: applies to files only
  if not is_directory(fs_path) and not matches_include(relative_path, root.include): return

  debounce_buffer.add(root.name, relative_path, fs_event_type)
```

After the debounce window closes:

```
on_debounce_flush(root_name, changes):
  root = get_root_mapping(root_name)

  for (relative_path, event_type) in coalesce(changes):
    tree_path = root_prefix(root) + relative_path

    if pending_for(root, tree_path) and disk_matches_pending(root, tree_path):
      continue                            ; §5.6: a refused delivery is not a local change

    if event_type == "deleted":
      if not root_enumerable(root):       ; §6.4: positive evidence only
        report_watcher_error(root); return
      entity_tree.remove(tree_path)
      continue

    fs_path = root.filesystem_root + relative_path
    if is_directory(fs_path): continue    ; Directories tracked implicitly

    ; CONTENT §3.6 — re-chunk via FastCDC. Edit stability means
    ; small edits produce ~1 new chunk; the rest reuse identically.
    raw_bytes, err = read_file(fs_path)
    if err is not null:                   ; never bind a file it could not read
      record_refusal(root, tree_path, err); continue
    blob, chunks = build_blob_fastcdc(raw_bytes, CHUNK_SIZE)   ; CONTENT §1.3
    for chunk in chunks:
      content_store.put(chunk)
    blob_hash = content_store.put(blob)

    stat = file_stat(fs_path)
    file_entity = {
      type: "host/filesystem/file"
      data: {
        path:        relative_path
        size:        stat.size
        modified_at: stat.mtime_ms
        content:     blob_hash
        media_type:  guess_media_type(relative_path)
      }
    }
    if bound_content(tree_path) != blob_hash:    ; unchanged bytes are not a write
      entity_tree.put(tree_path, file_entity)
```

**An event for a directory is not evidence for each file under it `[MUST]`.** A directory renamed out of a root, or
within it, is one event that names none of the files under it; it is evidence that something under it changed. An
event for a directory that leaves the root or moves within it removes what was bound under it as an enumeration would
(§6.4), under its identity check, its hold and what this peer saw; what moved within the root is bound at its new
paths.

**Unchanged bytes are not a write `[MUST]`.** A watcher flush, a rescan, a `read` or a `write` that indexes a file whose blob equals the `content` already bound at that path does not rebind it. A reverse write's own disk write therefore produces no tree write back, and a time-only change on the disk writes nothing.

**The watcher never binds a file it could not read `[MUST]`** (no empty blob, no stale one), and records the refusal (§5.6). A directory under the root that the walk cannot enter is the same case: recorded, never skipped as if empty.

**Edit-stability payoff.** A 1 GiB file chunked with FastCDC at the 1 MiB target (`EXTENSION-CONTENT` §3.6) has ~1024 chunks; a 1-byte edit typically shifts 1–3 of them and the rest reuse identically. The watcher stores 1–3 new chunks + 1 new blob entity; the other ~1021 chunks are already in the content store. Compared to a re-encode-as-string watcher, the cost reduction is roughly two orders of magnitude for large files with localized edits.

### 6.3 Debounce

Rapid filesystem changes (e.g., editor save-then-reformat, build tools writing multiple files) are coalesced into a single batch of tree writes. The debounce window is configurable per watcher (default: 2000 ms).

Coalescing rules for changes to the same path within one debounce window:

| Sequence | Result |
|----------|--------|
| created → updated | created (final content) |
| created → deleted | no-op |
| updated → updated | updated (final content) |
| updated → deleted | deleted |
| deleted → created | updated (content changed) |

### 6.4 Deletion Detection

When a file is removed from the filesystem, the watcher removes the corresponding tree path binding.

**An unbind needs positive evidence that the file is gone `[MUST]`**: an enumeration of the root the handler actually obtained. **A root that is absent or unreadable is not an empty root.** Reading that as *every file deleted* unbinds the whole root and sends the deletion to every replica. The root is checked before any walk, and **a walk that fails anywhere unbinds nothing**, including what it enumerated before the failure; the watcher reports `"error"`. An unplugged drive and a directory renamed away make the root absent. A mount point with nothing mounted on it, or a directory created at the old name, leaves it present, readable and empty, and only its identity tells it apart.

**An absence is evidence only against what this peer saw on its own disk `[MUST]`.** An absence is evidence only against
the entity this peer saw on its own disk at that path: one it read there or wrote there, as the disk-state record
(§5.6) keeps it. An entity bound at a path under the root that never reached this disk (a delivery a read-only root
never writes, §5.2, or a reverse write still in flight) is not unbound by an enumeration, and is not counted toward a
hold. A file missing from a disk is evidence that it left the disk only if it was there. What this peer saw survives
a start (§5.6), so a file deleted while the peer was down, whose entity this peer had seen there, is unbound by the
start's enumeration, under the identity check and the hold below.

**An enumeration is evidence only of the root it was taken from `[MUST]`.** Before any enumeration counts toward an unbind (at startup, at a rescan, or of an empty root), the root's identity is read again and compared with the one recorded (§2.5). A different identity unbinds nothing and binds nothing, and the watcher reports `"error"` with `error_message: "root_identity_changed"` until the owner writes the root's configuration again, which records the identity anew. A root of the recorded identity that is present, readable and empty is positive evidence, and its unbinds are held as below.

**A rescan reconciles both ways `[MUST]`.** A completed rescan of a root of the recorded identity (§10.2's overflow recovery, or any other) unbinds a file bound under the root, seen on this disk at that path (above), and absent from the enumeration, as a deletion event would, under the hold below.

**A mass unbind waits for the owner `[MUST]`.** An enumeration that would unbind every bound file of a root that has any, or more than `max_unbind_fraction` of them, unbinds nothing:

- **The handler holds it.** The watcher reports `status: "held"`, `held_unbinds` (the count) and `hold`, an identifier the handler has never written for this watcher before, and clears `confirm_hold`. *Informative:* a random value, or a digest of the held set with a counter.
- **The same set is the same hold.** An enumeration that would hold exactly the set the current hold holds (the same paths, each still bound to the same entity) keeps the current `hold` and any `confirm_hold`. A different set gets a new `hold` and clears `confirm_hold`. So a root that stays empty does not win every race with the owner, and a confirmation never releases an unbind of something the owner was not shown.
- **The owner releases it** by writing `confirm_hold` equal to `hold`. The handler applies the held unbinds if the root's identity is unchanged and the hold is still the current one, each held path still bound to the entity it was held with, then clears `confirm_hold`, removes `hold` and `held_unbinds`, and reports `"active"`. A `confirm_hold` naming any other value releases nothing. `held_unbinds` is what a person is shown; it is not what they confirm.
- **Deletions the watcher observed one at a time** (events, §6.2) are not held. Each is its own evidence. An event for
  a directory is not one of them: it names no file, and what it removes is held as an enumeration's is (§6.2).

The blob and chunks of an unbound file remain in the content store (CONTENT v3.5 §6.6 persistence-by-default; EXTENSION-GC will define the normative reachability contract when it lands).

---

## 7. Capability Model

### 7.1 The grant is read as the core reads it `[MUST]`

**A request is admitted by the core's check of the capability it presents (`ENTITY-CORE-PROTOCOL.md` §5.2,
`check_permission`), and the handler applies the terms of the entry that authorized it.** This extension adds no
admission rule. Any further decision the handler makes from a caller's grants goes through the core's checks
(`check_permission`, `check_grant_covers`, `check_path_permission`), never by matching grant fields itself.

**A grant means what it says.** A grant that reaches further than its author meant is fixed in the grant: an
`exclude`, a narrower `include`, or a grant not issued (`ENTITY-CORE-PROTOCOL.md` §3.6). An implementation that refuses
more than its grants allow does so as local policy (`ENTITY-CORE-PROTOCOL.md` §5.10, Layer 2), never as a conformance
requirement.

**A grant over the tree under a root is a grant over its directory.** A `system/tree` `put` under
`host/filesystem/{root}/` is written to disk by the reverse write (§5). That is how sync reaches the disk (§7.4).

**The protocol does not distinguish a caller on this machine from one across the network:** the grant is the only
authority, so a grant to a remote peer is the same act as a grant to a local one.

### 7.2 Handler Capability

The files handler uses the standard capability model (ENTITY-CORE-PROTOCOL.md §5):

```
system/capability/grant-entry := {
  handlers:   {include: ["host/filesystem"]}
  resources:  {include: ["host/filesystem/shared/*"]}
  operations: {include: ["read", "list", "write", "delete"]}
}
```

Grant dimensions:

| Dimension | Scoping |
|-----------|---------|
| `handlers` | `host/filesystem` — the handler pattern |
| `resources` | Path patterns under a root (e.g., `host/filesystem/shared/*`) |
| `operations` | `read`, `list`, `write`, `delete`, `watch` |

### 7.3 Read-Only Access

```
system/capability/grant-entry := {
  handlers:   {include: ["host/filesystem"]}
  resources:  {include: ["host/filesystem/shared/*"]}
  operations: {include: ["read", "list"]}
}
```

### 7.4 Revision Capability

For file sync between peers, grants are needed on the tree and revision handlers. The files handler is not directly involved in sync — the revision extension operates on the tree. The reverse write subscription translates tree changes into filesystem writes automatically.

```
; Tree access for sync
system/capability/grant-entry := {
  handlers:   {include: ["system/tree"]}
  resources:  {include: ["host/filesystem/shared/*"]}
  operations: {include: ["get", "put"]}
}

; Sync handler access
system/capability/grant-entry := {
  handlers:   {include: ["system/revision"]}
  resources:  {include: ["host/filesystem/shared/*"]}
  operations: {include: ["commit", "status", "log", "fetch", "pull", "push"]}
}
```

The remote peer does not need grants on the `host/filesystem` handler for sync. Sync writes through the tree handler; the filesystem handler's subscription handles the translation to disk.

When the remote peer's `host/filesystem/file` entity references a blob hash, the receiving peer fetches the referenced chunks per CONTENT v3.5 §7. The standard transfer pattern uses the sender's content handler under the standard cap; no filesystem-specific grants on the sender side are required for chunk fetch.

---

## 8. Path Resolution

### 8.1 Root Resolution

```
root_prefix(root):
  return "host/filesystem/" + root.name + "/"

find_root_mapping(tree_path):
  ; The root is the first segment under host/filesystem/. One lookup, no
  ; prefix search: roots cannot overlap.
  if not tree_path starts with "host/filesystem/": return null
  name = first_segment(tree_path after "host/filesystem/")
  config = entity_tree.get("system/config/host/filesystem/root/" + name)
  if config is null or config.type != "host/filesystem/root-config": return null
  return {name: name, data: config.data}
```

`root.filesystem_root`, `root.read_only`, `root.exclude`, `root.include` and `root.publish_descriptors` in the pseudocode of this document read `root.data`'s fields. No path under `host/filesystem/` that is not under a configured root reaches anything.

### 8.2 Path Translation

```
Tree path:       host/filesystem/shared/src/main.rs
Root:            shared  (prefix host/filesystem/shared/)
Filesystem root: /home/alice/shared/
Relative path:   src/main.rs
Filesystem path: /home/alice/shared/src/main.rs
```

### 8.3 Path Security

**The containment invariant (MUST) — stated first; the defenses below are ways of achieving it.**

> **The resolved absolute filesystem path MUST be the configured root itself, or lie beneath it at a path-component boundary — and symlink resolution MUST NOT be able to move it outside that set.**

The defenses that follow are the known ways this invariant is broken. **They are not the definition and they are not a complete list**: an escape that satisfies every enumerated defense and still violates the invariant is a defect, and the invariant is what a new implementation and a new audit are measured against.

**Parent-traversal defense (MUST).** Path traversal attacks using `..` segments MUST be rejected:

```
validate_path(root, relative_path):
  canonical      = canonicalize(root.filesystem_root + relative_path)
  canonical_root = canonicalize(root.filesystem_root)
  if not is_within(canonical, canonical_root):
    return error(403, "path_traversal_rejected")

; component-boundary containment — NOT a string prefix test
is_within(path, root):
  return path == root or path starts with (root + PATH_SEPARATOR)
```

**Component-boundary containment (MUST).** The containment comparison MUST be made **on path components, not on the raw string.** A bare prefix test (`path.startswith(root)`, `strings.HasPrefix`) matches mid-component, so a root of `/srv/peerroot` "contains" the unrelated sibling `/srv/peerroot-backup`. **Both other defenses pass this case on purpose** — every component resolves cleanly and the leaf is an ordinary file — and it is reachable two ways: a symlink planted inside the root pointing at the prefix-sharing sibling, or a bare `../peerroot-backup/x` join. Sibling directories that extend a root's name are ordinary in real deployments (`-backup`, `.old`, `2`, `-staging`).

**Leaf-symlink defense (MUST).** Implementations MUST reject leaf symlinks at the resolved target path. The parent-traversal check above defends against `..` segments and parent-component symlinks (when the resolver canonicalizes the parent); it does NOT defend against a symlink at the leaf itself. An authenticated writer with `write` over `host/filesystem/shared/*` could otherwise have a symlink at the target path — placed by a prior write through the same handler, or by an attacker with concurrent access to the configured root — and the subsequent open would follow it to anywhere on disk.

The protocol pins the property — leaf-symlink rejection — but not the mechanism. Reference platform recipes:

- **POSIX baseline.** Open the leaf with `O_NOFOLLOW`; an attempt to open through a leaf symlink fails with `ELOOP`, which the handler surfaces as `path_traversal_rejected`. NOTE: `O_NOFOLLOW` rejects only the *leaf* — intermediate-component symlinks are still followed. Intermediate-component TOCTOU defense requires the kernel-enforced atomic walk-down primitives below.
- **Linux 5.6+ (RECOMMENDED).** `openat2(rootfd, relative_path, &how)` with `how.resolve = RESOLVE_BENEATH | RESOLVE_NO_MAGICLINKS` performs the entire path walk atomically and returns `-EXDEV` on any escape, closing both leaf and intermediate-component TOCTOU windows.
- **Rust ecosystem.** `cap-std` (Bytecode Alliance; used by Wasmtime) provides `cap_std::fs::Dir` over `openat`-based syscalls with `RESOLVE_BENEATH` / `O_NOFOLLOW` semantics — kernel-enforced, no TOCTOU.
- **Windows.** `CreateFileW` with `FILE_FLAG_OPEN_REPARSE_POINT` refuses reparse-point traversal; `GetFinalPathNameByHandleW` normalizes for prefix comparison.

Implementations SHOULD pick the strongest defense their platform / language ecosystem supports. `O_NOFOLLOW` on the leaf is the minimum acceptable mitigation; intermediate-component TOCTOU defense (`openat2(RESOLVE_BENEATH)` or equivalent) is RECOMMENDED for production deployments.

A property-level non-atomic mitigation (`Lstat` the resolved path; reject if symlink; then open) closes the trivial leaf-symlink exploit at the cost of a narrow TOCTOU window between the check and the subsequent open. It is the minimum acceptable where no atomic primitive exists.

**Normative error code (MUST).** Both the parent-traversal defense and the leaf-symlink defense MUST surface failure as **HTTP-style status 403 with error code `path_traversal_rejected`**. The mechanism varies by platform (`O_NOFOLLOW`, `openat2(RESOLVE_BENEATH)`, `cap-std`, `FILE_FLAG_OPEN_REPARSE_POINT`); the wire response shape is uniform.

**All path-resolving callsites MUST satisfy the invariant.** The three defenses above MUST be applied at every callsite that resolves a tree path to a filesystem path — `read`, `write`, `list`, `delete`, the watcher's debounce-flush ingest, and the reverse-write / reverse-delete handlers. A reverse write or reverse delete that derives the filesystem path by a bare join bypasses the resolver and every defense; reverse-write is the more critical path (its input is incoming sync content, not a local action), and the defenses MUST apply there. **§8.4 and §8.4a apply at the same callsites.**

**Implicit dependency on the tree layer (informative).** The filesystem path defenses derive the relative path from the tree path via `strip_prefix(tree_path, root_prefix(root))` (or equivalent). The defenses assume the tree path itself is free of traversal segments — `./` and `../` rejected by ENTITY-CORE-PROTOCOL.md §1.4 + `CleanPath` discipline. If the core ever admitted a `..`-permitting path form, these defenses would silently weaken. Implementations and reviewers SHOULD treat the tree-layer traversal rejection as a load-bearing dependency.

### 8.4 The exclusion list: what no root serves `[MUST]`

**An implementation offers whoever configures the peer an exclusion list:** paths, and file or directory names or
patterns, that no root serves. Whoever configures the peer chooses its contents. It is local configuration, not a root-config field.

- **A path that resolves** (after §8.3's canonicalization, so a symlink does not evade it) **to a listed path or
  beneath it is refused by every operation exactly as a path outside the root is: `403 path_traversal_rejected`.** A
  listing omits it, and a `total` does not count it. A watch never reports it. The reverse write never writes it.
- **The refusal does not name why.** It uses §8.3's code on purpose: a distinct code would tell a caller where the
  listed thing is.
- **The list matches by name.** A file whose bytes are a listed file's under another name, by a copy or a hard link,
  is not on the list.
- **The host account the peer runs as is the layer beneath:** what that account cannot read, no root serves.
- **In a browser** a directory a picker hands over is the root, and the origin's own storage is not one (§1.3).

### 8.4a A root's own state: `.entity/host-filesystem/` `[MUST]`

**A root's own state has one location, fixed by this specification, and no host serves it at any depth.** A host can
exclude only a name it knows. If each host chose where to keep what a reverse delete keeps (§5.4) or a marker (§2.5),
a directory served first by one host and then by another would bind the first host's state as ordinary files, and a
sync would carry every file kept for recovery to every replica as a live one. A host cannot know which hosts served a
directory before it, or which roots they configured, so the name is one and is refused everywhere. The location is
inside the root's directory because what it keeps is moved into it, and a move within one filesystem is a rename.

- **`[MUST]`** A handler keeps the state it holds per root on the disk, and nothing else, in
  **`.entity/host-filesystem/`** directly under the root's `filesystem_root`. What a reverse delete keeps (§5.4) is in
  **`.entity/host-filesystem/recovery/`**. An identity marker, where §2.5 permits one, is
  **`.entity/host-filesystem/identity`**. What each holds, how it is laid out, and how a file is restored are the
  host's.
- **`[MUST]`** **A path in which a segment `.entity` is immediately followed by a segment `host-filesystem`**, under
  any root and at any depth, **is treated as being on the exclusion list (§8.4)**, whether or not this handler wrote
  it and whether or not that segment sits at this root's top. Every operation refuses it `403
  path_traversal_rejected`. A listing omits it and a `total` does not count it. The watcher neither binds nor reports
  it. The reverse write writes nothing to it.
- **`.entity` alone is not reserved.** A repository's own content can live under `.entity/` (a build file at
  `.entity/build.toml`, for one), and a sync must carry it. What else a `.entity/` directory holds is served as any
  file is.
- **`[MUST]`** **A reserved directory that a handler finds and did not write is left alone.** It is neither served nor
  removed.
- **`[MUST]`** **A directory that holds the reserved directory is not empty.** It is never bound as an empty
  directory, and never removed as one, so a deletion that empties its parent of everything else leaves the host's
  state in place.
- §8.5a's names apply. `.entity` and `host-filesystem` are matched exactly, byte for byte, after the NFC check, so
  `.Entity/Host-Filesystem` is not the pair. A disk that folds case therefore holds one directory for both names, and
  that directory is excluded.
- **At a root that is a home directory**, `.entity/` is also the SDK's default configuration directory
  (`SDK-OPERATIONS.md` §15). Its layout names no `host-filesystem`, so the two do not collide, and listing the peer's
  own state on the exclusion list (§8.5) excludes the pair with it.

### 8.5 What to put on the list (informative)

**The peer's own state.** A root that contains the peer's key material, store or configuration serves it to every
grant over the root. Reading the key is acting as the peer. The store is beneath the capability checks, so writing it
writes any tree path. The configuration installs handlers and issues grants. Whoever configures a peer whose roots can
contain its state lists it, and an implementation knows where its own state lives and may offer it as a ready entry.

**Other secrets** commonly listed: an SSH directory, credential files, `*.pem`.

`exclude` and `include` in a root's configuration are not this list: they decide what is listed and watched, and refuse
nothing (§2.5).

### 8.5a Names `[MUST]`

- **A name is bound NFC-normalized** (Unicode UAX #15). A disk on one platform stores the bytes it was given and another
  normalizes, and a root's entries reach peers on both.
- **A name that is not valid UTF-8 is not bound**, and is recorded (§5.6) and reported. ECF requires strict UTF-8.
- **Two disk names that normalize to one name, or that a case-insensitive disk cannot hold apart, are a collision.**
  Neither file is overwritten on the disk or unbound. The name is bound for the file indexed first, and the collision is
  recorded (§5.6) and reported. **"Indexed first" is the first in bytes order of the disk names `[MUST]`:** a
  directory's entries are indexed in that order, and across restarts the record's collision entry decides, never a new
  walk's order.
- **A request naming a path that is not NFC is `400 malformed_resource` `[MUST]`**, on every operation that takes a
  path (§4.1–§4.4). No name is bound in that form, and answering it would serve a disk entry under a second name. The
  handler never normalizes the caller's path itself: the answer would then name a path the caller did not send.
- **A request the disk cannot hold apart from another entry is `409 conflict`, never `404` `[MUST]`.** §4.0 reserves
  `404` for the operating system saying the file does not exist, and here it says the opposite.
- **A name the disk hands back in another form** (a disk that normalizes on write) is mapped to the bound name through
  the stat cache (§10.1). It is not a new file.

---

## 9. Write Authorization

The filesystem handler operates in mixed mode — some writes are caller-authorized, others are handler-authorized or autonomous.

| Operation | Write target | Authorization | Capability recorded |
|-----------|-------------|---------------|-------------------|
| read (lazy populate) | `host/filesystem/{path}` | Handler grant | Handler grant |
| read (content store: blob + chunks) | content store | Handler grant (`system/content:ingest`) | Handler grant |
| read (descriptor publish, when enabled) | `system/content/descriptor/{B_hex}/{D_hex}` | Handler grant (`system/tree:put`) | Handler grant |
| write | `host/filesystem/{path}` | Caller capability | Caller capability |
| write (content store: blob + chunks) | content store | Handler grant (`system/content:ingest`) | Handler grant |
| delete | `host/filesystem/{path}` | Caller capability | Caller capability |
| watch | `system/config/host/filesystem/watch/{root}` | Handler grant | Handler grant |
| reverse write (background) | `host/filesystem/{path}` | Autonomous — handler grant | Handler grant |
| reverse write (content store fetch, when chunks missing) | content store | Handler grant (`system/content:get`) | Handler grant |

**Caller-authorized writes** (write, delete): The caller specifies the file path. The handler MUST verify the caller's capability covers the write path. The root's `read_only` check (§4.3) is an additional domain constraint — it is not a substitute for capability checking. The handler-side `system/content:ingest` for blob/chunk persistence is performed under the handler's own grant — the caller does not need a content-handler cap.

**Handler-authorized writes** (read lazy populate, descriptor publish, watch config, content store writes during read/watcher): The handler decides to cache a file entity, publish a descriptor, store watcher configuration, or land blob/chunk entities. These are handler-managed — the handler's grant authorizes them (the four `internal_scope` grants in §3.1).

**Autonomous writes** (reverse write): Triggered by filesystem events from a remote source (sync notification), not by an external caller. The handler acts under its own grant with the local peer as author. The handler's grant was issued at registration time with scope covering `host/filesystem/*` plus the `system/content` and `system/content/descriptor/*` additions. **The reverse write never writes a path on the exclusion list (§8.4).**

See ENTITY-CORE-PROTOCOL.md §6.8 for the general write authorization model.

## 9a. Lifecycle and retention

### 9a.1 Unconfiguring a root unbinds nothing `[MUST NOT]`

An unbind under a root is a deletion: §5.4 carries it to the disk at every replica whose root is configured, and a sync
carries it to every peer that shares the prefix. A root's configuration is removed for reasons that say nothing about
its files (the directory moved, a grant narrowed, a disk retired), so reading the removal as *every file is gone* is
§6.4's failure reached through the configuration instead of the disk.

- **`[MUST NOT]`** The handler unbinds an entity under `host/filesystem/{root}/` because the root's configuration was
  removed. The projection stays bound. Removing it is the owner's tree removal, a deletion like any other, carried
  wherever the prefix is shared.
- With no configured root, nothing under it reaches the disk, its watcher brings nothing in, and every operation under
  it answers `404 root_mapping_not_found`, **from the removal, not from a restart (§8.1)**, whichever writer unbound
  `system/config/host/filesystem/root/{root}`. A handler that caches its mappings drops one when its configuration is
  unbound and stops that root's watcher. Events the watcher saw while the root was configured may go out in its last
  flush, and none after.

### 9a.2 What a peer may collect (`GUIDE-GC.md` §9)

- **Entities.** The file entity (§2.1), bound at `host/filesystem/{root}/{path}`, and the blob and chunks its `content`
  names. A descriptor `read` publishes (§2.5 `publish_descriptors`) is `EXTENSION-CONTENT`'s, about the blob. The root
  and watcher configurations (§2.5, §2.6). The disk-state record (§5.6) and what is kept for recovery (§5.4, §8.4a) are the peer's own state,
  outside the tree. `list`, `write` and `delete` answer `directory`, `file` and `deleted` entities and store none of
  them.
- **Roots and reachability.** A bound file entity is a root (`GUIDE-GC.md` §2), and its blob and chunks are reachable
  from it. **A file entity is never collected while bound**: unbinding it is a deletion (§9a.1), never housekeeping.
  When a file changes, the blob it named before is referenced by nothing here, and is ordinary unreferenced content
  unless `EXTENSION-REVISION` retains a version that names it (`GUIDE-GC.md` §3.4).
- **Functional state.** The bound projection; a root's configuration and its watcher's while the root is configured;
  the disk-state record while its root is configured (§5.6: a full record never evicts).
- **Historical.** What is kept for recovery. Its retention is bounded and the owner's to configure (§5.4); a file removed from it is
  gone from this peer.
- **After a root is unconfigured.** The projection stays (§9a.1). The disk-state record is the host's to keep or drop.
  A host that drops it and later configures the same root again unbinds nothing on the first enumeration, because no
  entity is recorded as seen on the disk (§6.4).
- **Retention knobs.** None in this extension. The bound on what is kept for recovery is the host's (§5.4).
- **Cross-peer.** A shared prefix's projection is a replica's like any other: a peer that removes it removes it for
  every peer the prefix is shared with. A peer that wants only its own copy gone stops sharing the prefix first. Blobs
  other peers fetched are theirs.
- **Cross-extension.** `EXTENSION-CONTENT` (the blob; a descriptor is its sidecar, `GUIDE-GC.md` §3.7),
  `EXTENSION-REVISION` (versions of the prefix retain earlier file entities by its own rules), and
  `EXTENSION-SUBSCRIPTION` (the reverse-write subscription is runtime state, `GUIDE-GC.md` §3.6).
- **Conformance impact.** `HFS-24` and `HFS-25` (§10.5). Everything else is local.
- **Signatures kept after the request.** None.

---

## 10. Conformance

### 10.1 MUST Implement

- Handler at `host/filesystem` with `read`, `write`, `list`, `delete` operations (§3, §4). The `watch` operation is conditional — see the next bullet.
- **If the handler manifest exposes the `watch` operation, the handler MUST monitor filesystem changes** for the configured roots via a platform-native filesystem-notification API (inotify / FSEvents / kqueue / ReadDirectoryChangesW). A `watch` operation that returns success but does not propagate on-disk edits to the tree within the configured debounce window is non-conformant. Implementations without a watcher implementation MUST omit `watch` from the manifest's `operations` map — a deliberate visible signal (callers receive `501 unsupported_operation` per `ENTITY-CORE-PROTOCOL.md` §3.3 / §6.2) is preferable to an undetectable silent failure of a published capability.
- File entity shape (§2.1): `content` is a `system/hash` to a `system/content/blob`.
- Write-request two-mode shape (§3.2): exactly one of `bytes` / `content` MUST be present.
- Chunking via CONTENT v3.5 §3.6 FastCDC (the protocol default), producing byte-identical chunk boundaries on the same input across implementations.
- Blob and chunk entities persisted to the content store per CONTENT v3.5 §6.
- Response envelope `included` on `read` and `write`: blob always (CONTENT v3.5 §5.2 MUST); chunks when `total_size ≤ INLINE_THRESHOLD` (CONTENT §4.3 SHOULD applied as MUST at this surface so the cross-impl inline-include boundary is deterministic).
- Reverse write via subscription on configured root prefixes (§5). **Reverse-write fires eventually after the producing tree-write commits; implementations MAY satisfy this synchronously or asynchronously. The producing tree-write's emit cascade MUST NOT be blocked on filesystem work — synchronous implementations dispatch the FS work in a way that does not stall the cascade (executor, thread pool, task queue, dedicated goroutine driven by a buffered channel); asynchronous implementations post a notification and complete the FS write when the executor reaches it.** Both shapes are conformant. The §10.2 stat-cache SHOULD makes the FS-work cost cheap in the common case but is not normatively prerequisite for the MUST — the non-blocking property holds regardless of cache presence.
- Blob-hash comparison for loop prevention (§5.5), and **unchanged bytes are not a write** (§6.2).
- **Atomic write** on `write` and the reverse write (§4.3).
- **Refusals by the operating system** answered and recorded per §4.0, §4.5, §5.3 and §6.2: `403 filesystem_refused`, never `404`, never silent.
- **The disk-state record** (§5.6), and **an unbind only on positive evidence** (§6.4), **against an entity this
  peer saw on its disk** (§6.4).
- **Unconfiguring a root unbinds nothing**, and the root answers `404` from the removal (§9a.1).
- **The root's identity** recorded (§2.5) and read again before any enumeration counts (§6.4); **a mass unbind held
  for the owner** and released by naming its hold (§6.4); **a reverse delete that keeps the file for recovery, and only
  what the tree deleted** (§5.4).
- **A root's own state at `.entity/host-filesystem/`**, refused at any depth, and a directory holding it never empty
  (§8.4a).
- **Reconciling from state** after a dropped event, a refused or failed delivery, and at every start (§5.7), with
  what this peer last saw surviving a start (§5.6); **an event for a directory** reconciled as an enumeration (§6.2).
- **A reverse write waiting for bytes runs when they arrive** (§5.3).
- **`list` pages in the normative order** (§4.2), and **names** per §8.5a.
- Path traversal prevention (§8.3) — the containment **invariant**, via parent-traversal, leaf-symlink and component-boundary defense; all required at every path-resolving callsite including reverse-write / reverse-delete.
- **No root, no reach** (§1.2), and admission by the core's check alone (§7.1).
- **The exclusion list** (§8.4) and the reserved directory (§8.4a), at every callsite §8.3 names.
- Root names per §2.5.
- **`HFS-4` (component boundary).** Root `/x/root` with a sibling `/x/root-backup`; reach the sibling both by an in-root symlink and by a bare `../root-backup/f` join, with the leaf an ordinary file. Both MUST be `403 path_traversal_rejected`. **This evidence is a local test per implementation, not a wire probe** — see below.

> **The containment class is not gated by a wire probe.** Each escape in §8.3 (a symlinked parent directory, a leaf
> symlink reached through a trailing slash, the component boundary) needs a planted fixture on the peer's own
> filesystem, which a probe over the wire cannot place. **A wire probe passing is not containment audited.** Evidence
> for §8.3 is a local test per implementation, against the invariant.
- Capability enforcement per standard dispatch chain (§7).
- Handler `internal_scope` covers the six grants in §3.1.
- Root configuration via `system/config/host/filesystem/root/*` entities (§2.5).
- **Stat-cache for reverse-write circuit breaker and watcher fast-path (MUST).** Implementations MUST maintain a path-keyed cache: `path → (dev, ino, mtime_ns, ctime_ns, size, mode_bits, blob_hash)`. The cache-hit predicate is "all stat fields match AND `mtime_ns < cache_write_time_ns`" (Git's racy-clean rule per `git-scm.com/docs/index-format`). When writing a cache entry whose `mtime_ns >= cache_write_time_ns`, the implementation smudges `size = 0` so the next stat is a forced miss. Reverse-write and watcher circuit breakers consult the cache before rechunking; cache hit + stat match ⇒ skip rechunk; cache miss OR stat-changed ⇒ full rechunk + cache update. Cache shape is normative; persistence and eviction policies are implementation-defined.

### 10.2 SHOULD Implement

- File watcher SHOULD be implemented (deployments without filesystem-change propagation lose key sync semantics). When implemented, the watcher MUST follow §10.1 — filesystem monitoring via a platform-native notification API is mandatory for any impl that exposes `watch` in its manifest. When not implemented, the impl MUST omit `watch` from the manifest per §10.1 rather than ship a config-only handler that returns success without monitoring.
- Debounce with configurable window (default 2000 ms).
- Delivery to the reverse write sized so that ordinary pulls do not drop (§5.7); correctness never rests on it.
- `create_dirs` support on write.
- Auto-start watcher based on persisted configuration (§6.1).
- `media_type` derivation from path extension via the platform mime registry when the extension is well-known.
- **Watcher overflow recovery.** Filesystem-notification APIs have bounded internal queues; under burst load (large directory copies, build outputs, recursive deletes) the queue may overflow and the kernel discards events without re-emitting them. **Implementations exposing the `watch` operation MUST detect overflow and recover via full rescan of the watched root** — a watcher that silently desynchronizes after overflow is functionally equivalent to no watcher at all, undermining the §10.1 MUST-iff-declared posture. Implementations that do not expose `watch` are unaffected. Platform overflow signals: Linux inotify `IN_Q_OVERFLOW` event; macOS FSEvents `kFSEventStreamEventFlagMustScanSubDirs` flag; Windows ReadDirectoryChangesW `ERROR_NOTIFY_ENUM_DIR` from the I/O completion port. The rescan re-walks the configured root, seeding the debounce buffer with synthetic Updated events for each regular file, and **when it completes it unbinds what is gone**, under §6.4's identity check and hold. The stat-cache SHOULD above makes rescan cheap in the common case (most files unchanged ⇒ stat-cache hits ⇒ skip rechunk). Without overflow recovery, the watcher's in-memory model silently desynchronizes from disk.

### 10.3 MAY Implement

- Multiple simultaneous roots (§1.2).
- Read-only roots (§2.5).
- Glob-based `exclude` and `include` patterns on roots (§2.5).
- Descriptor publication (§2.5 + §4.1 `publish_descriptors`; gated per-root).
- Directory entity caching in tree (§4.2).
- Recently-written-path tracking for additional loop prevention beyond the blob-hash circuit breaker (§5.5).

### 10.4 Implementation-Defined

- Platform-specific filesystem notification API (inotify / FSEvents / ReadDirectoryChangesW).
- Default debounce window (recommended: 2000 ms).
- The mechanism implementing CONTENT v3.5 §4.4 step 1 (handler-manages-blob check): entity-tree walk, in-memory blob-hash set, or other strategies.
- `media_type` derivation source (mime registry, libmagic, configurable lookup table).
- Atomic-write recipe details (the §4.3 / §5.3 SHOULDs pin outcome, not mechanism — sibling temp + fsync + rename is the reference; alternatives that achieve the same atomicity guarantee on the target platform are conformant).

### 10.5 Cross-impl Conformance Checks

1. **Cross-handler blob-hash convergence.** Same file bytes through `host/filesystem:read` and through any other handler that uses the CONTENT substrate produce byte-identical blob hashes.
2. **Cross-impl chunk-boundary convergence.** Same file bytes chunked by two implementations produce byte-identical chunk boundaries (CONTENT §3.6.5 / §3.7).
3. **Edit-stability chunk reuse.** A 1-byte mid-file edit on a ≥6 MiB body retains ≥75% chunk reuse between pre-edit and post-edit blob chunk lists.
4. **Inline-include boundary at 64 KiB.** `read` of a file with `total_size ≤ 65536` returns blob + all chunks in `included`; `total_size == 65537` returns blob only.
5. **Content-mode dedup write.** A `write` with `content: blob_hash` where the blob already exists produces a file entity whose `content` equals the input `blob_hash`.
6. **V1 — Oversized bytes-mode write returns a graceful error.** A 20 MiB bytes-mode payload returns 400 `invalid_params` or the transport's `frame too large`, never a crash or a hung connection.
7. **V2 — Watcher fires on disk edit.** A file written directly to disk under a watched root appears in the tree within the debounce window. Not applicable if `watch` is absent from the manifest; a failure if it is present.
8. **V3 — Descriptor publication.** With `publish_descriptors: true`, a `read` of a file with a known media type produces the descriptor at its canonical path with the correct `media_type`.
9. **`HFS-1`** no configured root → every operation answers `404 root_mapping_not_found`.
10. **`HFS-2`** a grant `{*, /*/*, *}` admits `read` under a configured root, and so does a literal entry its holder delegated under it (§7.1).
11. **`HFS-4`** §8.3's escapes, per root: `..`, a parent symlink, a leaf symlink, a prefix-sharing sibling. A local test per implementation (§10.1).
12. **`HFS-5`** a root name that is not one lowercase segment is not configured.
13. **`HFS-7`** §8.4 per root: with the peer's store on the exclusion list and inside the root, a `read` and a `write` into it are refused (`403 path_traversal_rejected`), a symlink inside the root pointing at it is refused the same way, and a `list` of its parent omits it. *Control:* a sibling reads. Driven over the wire; a key-material arm is a local test per implementation.
14. **`HFS-8`** a grant whose `resources` is `host/filesystem/a` admits `watch` on root `a`, and is refused on root `b` with `403 capability_denied`, by the core (§4.5). For a peer whose manifest omits `watch`, the row asserts `501 unsupported_operation` (§10.1) and passes: the omission is conformant, never an F and never a skip.
15. **`HFS-9`** a root whose directory is absent, or becomes unreadable, unbinds nothing, and its watcher reports `"error"` (§6.4). *Control:* a present, readable, empty root is positive evidence; its unbinds are held (§6.4).
16. **`HFS-10`** a file bound under a root before its bytes arrive is written to the disk when they arrive, with no tree write in between (§5.3).
17. **`HFS-11`** two implementations paging one directory of NFC names return the same pages (§4.2).
18. **`HFS-12`** a file the process may not read answers `read` with `403 filesystem_refused`, never `404`, and the watcher does not bind it (§4.0, §6.2).
19. **`HFS-13`** a disk rewrite of a file with unchanged bytes writes nothing to the tree (§6.2).
20. **`HFS-14`** events are dropped (an overflow forced) while a bound file is deleted: after the rescan the file is
    unbound (§6.4, §10.2). *Control:* the root made unreadable during the rescan; nothing is unbound.
21. **`HFS-15`** the root's directory is renamed away and an empty one created at its path: startup and a rescan
    unbind nothing, the watcher reports `"error"`, `root_identity_changed`, and `watch` answers `409 conflict`.
    *Control:* the original renamed back resumes with nothing unbound. *Manual form:* a real mount point with nothing
    mounted on it; needs privilege on the test host.
22. **`HFS-16`** a rescan that would unbind every file of a non-empty root unbinds nothing and reports `"held"`,
    `held_unbinds` and a `hold`. *Control:* `confirm_hold` equal to it, and they are unbound and `confirm_hold` is
    cleared. A `confirm_hold` naming an earlier hold releases nothing, and a second hold of the same count after a
    first was confirmed is not released without a new confirmation.
23. **`HFS-17`** a rescan whose walk fails partway unbinds nothing.
24. **`HFS-18`** a tree unbind arriving at a root removes the file from its path and keeps its bytes in
    `.entity/host-filesystem/recovery/` (§8.4a). *Control:* a disk file changed since it was bound is left in place
    and reported as a conflict.
25. **`HFS-19`** a tree unbind arrives whose `previous_hash` names an entity this peer does not hold: the file stays and
    is reported as a conflict. The same with the entity held and its content unreadable.
26. **`HFS-20`** a held root rescanned with nothing changed keeps its `hold`, and a `confirm_hold` written between the
    rescans releases the unbinds. *Control:* one held path rebound to another entity between the rescans → a new
    `hold`, `confirm_hold` cleared, nothing unbound.
27. **`HFS-21`** a `read` naming the decomposed form of a bound NFC name answers `400 malformed_resource`, and nothing is
    bound under the decomposed form (§8.5a).
28. **`HFS-22`** a planted collision (two disk names, one NFC form): a `write` to the unbound one answers `409 conflict`
    (§8.5a). A local test per implementation, as §8.3's containment rows are.
29. **`HFS-23`** a read-only root holding one file; a second file is bound under it by a delivery; a rescan runs: the
    delivery stays bound and nothing is held (§6.4). *Control:* the first file, removed from the disk, is unbound by
    the next rescan.
30. **`HFS-24`** a root holding one file that was read has its configuration removed, by the owner and, as a second
    arm, by a tree unbind of `system/config/host/filesystem/root/{root}`: the file entity is still bound at its tree
    path, no tree change removes it, and from the removal every handler operation under the root answers `404
    root_mapping_not_found` (§9a.1). *Control:* an operation under a root still configured answers `200`.
31. **`HFS-25`** a root whose directory holds, put there on the disk and never by this peer, a file under
    `.entity/host-filesystem/recovery/` and a file under `sub/.entity/host-filesystem/`, beside `a.txt` and
    `.entity/build.toml`. After the root is configured and enumerated, and after a rescan: `a.txt` and
    `.entity/build.toml` are bound and listed, and nothing under either reserved directory is. `list` of the root, of
    `.entity/` and of `sub/` names neither reserved path, and `total` counts neither. `read` of each reserved path
    answers `403 path_traversal_rejected`. A tree `put` under `host/filesystem/{root}/.entity/host-filesystem/` writes
    nothing to the disk. A file a reverse delete moves lands under `.entity/host-filesystem/recovery/`. A `.entity/`
    holding only `host-filesystem/` is never bound as an empty directory, and a deletion from elsewhere that empties
    its parent leaves it in place (§8.4a).
32. **`HFS-26`** two peers keep a root the same by `pull`. Delivery to the receiver's reverse write is dropped for some
    of a 300-file pull (forced, as `HFS-14` forces an overflow), then the receiver's watcher rescans: no bound file's
    entity is replaced by the disk's older bytes, no rollback reaches the sender, and each missed file is pending with
    no writer. A later write of one missed path at the sender lands at the receiver (§5.7). *Start arm:* the receiver
    stops with the pull's events undelivered and starts again, with the same outcome (§5.6).
33. **`HFS-27`** a directory of 30 files renamed out of the root: all 30 are unbound. Renamed within the root: bound at
    the new paths and unbound at the old. A directory holding more than `max_unbind_fraction` of the root renamed out:
    held (§6.2, §6.4).
34. **`HFS-28`** two peers keep a root the same by `pull`. A deletion of some of the files at the sender reaches the
    receiver's tree with its events dropped (forced, as `HFS-26`), then the receiver reconciles: each missed file is
    unbound and in `.entity/host-filesystem/recovery/`, and no file is bound again or sent back to the sender (§5.7).

The architecture team does not pre-author conformance vectors; they emerge from the builds per `GUIDE-EXTENSION-DEVELOPMENT.md` §7.

---

## 11. Types Installed

The handler registers the following types at `system/type/`:

| Type | Description |
|------|-------------|
| `host/filesystem/file` | File metadata entity carrying a `system/content/blob` hash |
| `host/filesystem/directory` | Directory listing entity |
| `host/filesystem/directory/entry` | Directory entry within a listing |
| `host/filesystem/deleted` | Deletion confirmation entity |
| `host/filesystem/root-config` | Root configuration (including `publish_descriptors`) |
| `host/filesystem/watcher-config` | File watcher state |
| `host/filesystem/write-request` | Write operation parameters (two-mode: `bytes` / `content`) |
| `host/filesystem/watch-request` | Watch operation parameters |
| `host/filesystem/list-request` | List operation parameters (`cursor`, `limit`) |

Domain types are not bootstrap types — they are registered at handler installation time.


---

## Appendix A: Error Codes

The `host/filesystem` handler's code set, per `ENTITY-CORE-PROTOCOL` §3.3's default-code force: a
more-specific code is conformant only where a spec code set defines one, and this table is that set
for this handler.

| Operation | Error Code | Status | Description |
|-----------|-----------|--------|-------------|
| (any) | `root_mapping_not_found` | 404 | The target tree path resolves to no configured root (§4, §8.1) |
| `read` | `file_not_found` | 404 | The mapped filesystem path does not exist (§4.1) |
| `read` | `use_list_for_directories` | 400 | The mapped path is a directory; `read` addresses files (§4.1) |
| `list` | `directory_not_found` | 404 | The mapped directory does not exist (§4.2) |
| `write` | `read_only_root` | 403 | The root is configured read-only (§4.3, §9) |
| `write` | `ambiguous_input` | 400 | Both `bytes` and `content` were supplied (§3.2 states the rule, §4.3 the algorithm). **`EXTENSION-CONTENT` Appendix A is the authority for this code** |
| `write` | `missing_input` | 400 | Neither `bytes` nor `content` was supplied (§3.2, §4.3). Authority as above |
| `write` | `content_not_found` | 404 | Content-mode: the referenced blob hash is not in the content store (§4.3) |
| `write` | `invalid_params` | 400 | A bytes-mode payload exceeding the negotiated frame budget, where the transport did not refuse it first (§10.5 V1). `ENTITY-CORE-PROTOCOL` §3.3 enumerates this code |
| `delete` | `read_only_root` | 403 | The root is configured read-only (§4.4) |
| `watch` | `watcher_not_found` | 404 | `action: "stop"` named a watcher that is not running (§4.5) |
| `watch` | `conflict` | 409 | `action: "start"` on a root whose directory is not the one its configuration recorded (§4.5, §6.4); the message names `root_identity_changed`. `ENTITY-CORE-PROTOCOL` §3.3 enumerates this code |
| (any) | `filesystem_refused` | 403 | The operating system refused an access the grant covered (§4.0). Not a capability denial and not `read_only_root` |
| (any) | `io_error` | 500 | Any other filesystem failure (§4.0). `ENTITY-CORE-PROTOCOL` §3.3 enumerates this code |
| `list` | `invalid_params` | 400 | `limit` is 0 (§3.4) |
| (any path) | `malformed_resource` | 400 | The path named is not NFC (§8.5a). Also a pattern target (§4.0). `ENTITY-CORE-PROTOCOL` §3.3 enumerates this code |
| (any path) | `conflict` | 409 | The disk cannot hold the named path apart from another entry (§8.5a). `ENTITY-CORE-PROTOCOL` §3.3 enumerates this code |
| (any) | `path_traversal_rejected` | 403 | The resolved filesystem path escapes the root's `filesystem_root` (§8.3), or reaches a path on the exclusion list (§8.4). One code for both, on purpose |

**404 code naming.** A 404 code is `{noun}_not_found`, the corpus's house form.

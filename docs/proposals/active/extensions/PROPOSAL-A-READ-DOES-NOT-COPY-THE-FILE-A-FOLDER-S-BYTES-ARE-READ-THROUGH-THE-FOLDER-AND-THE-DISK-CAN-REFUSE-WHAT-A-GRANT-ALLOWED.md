# PROPOSAL — `DOMAIN-LOCAL-FILES` v1.6: a read does not copy the file, a folder's bytes are read through the folder, and the disk can refuse what a grant allowed

⛔ **Retargeted 2026-12-13: this folds into `EXTENSION-HOST-FILESYSTEM`, never into `DOMAIN-LOCAL-FILES`, which is frozen** (`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §13.1). The rules below are unchanged. Wherever this document names `DOMAIN-LOCAL-FILES` as its target, read `EXTENSION-HOST-FILESYSTEM` (landed at v0.1; this folds as its next version) at `host/filesystem/`.
⚠ **2026-12-13, against `PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15:** a folder is never a root (`APP-CONVENTION-FILES` Am. 19). Everything here that binds the bridge at a folder's prefix (§11a, the mount; the fold criterion's *mounted folder*) is re-read against that. **L-1 (the bridge binds the person's file record, disk observations in a host-local record) is now §15.3 item 0's open choice**, decided before the link's mechanism.
**Status:** DRAFT 4 — 2026-11-06, **amended 2026-11-26 (§11b: a reverse write waiting for bytes runs when they arrive)** · **amended 2026-12-13 (§11c, the peer's own state outside every root — withdrawn the same day for HOST-FILESYSTEM Am. 3 §14.2's exclusion list)** (DRAFT 3 2026-11-04; §13a lists what DRAFT 4 changed — the bridge becomes the edge
of the person's files, and a disk view it could not complete never unbinds; DRAFT 2 2026-11-03; §14 lists what the first measurement on a real disk changed, §15 what an independent review changed in DRAFT 1). **A prototype specification: build against it, and it is refined by
amendment as implementations build.** It folds once two implementations serve a mounted folder through
it to a reader on another peer.

**Target:** `DOMAIN-LOCAL-FILES` v1.5 → **v1.6** ⚠ **Retargeted 2026-12-09: v1.6 is the CONTENT v3.9 cutover** (`CHUNK_SIZE`, `INLINE_THRESHOLD`, and §5.3/§5.5's recompute by the blob's own `chunking`, answering *differs* where it cannot run). **This folds as v1.7, on that text**; its §5.3 edit is made against v1.6's pseudocode — §1.2, §2.1–§2.5, §3.1–§3.2, §4.1–§4.3, a new §4.6,
§5.3, §6.2, §7.1, §7.3, §9, §10, Appendix A. **And two sentences of** `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT`
§4 (§10.9 below).

**Tier:** `extensions/` — a bridge extension.

**Answers:** the first review of this specification by the two seats that would put an app-facing file
contract on top of it. Both found independently that v1.5 already **is** the file and folder record
(`local/files/file`, `directory`, `directory/entry`, the root mapping, the per-folder grant) and that
they had each been drafting a parallel one. What they could not build on were **seven gaps**, and an
earlier finding about where a mounted file's bytes may be read **is a security defect**, ruled in §3.

**Depends on:** `EXTENSION-CONTENT` §4.2 (the handler `get-request` convention this adopts) and §6.4
(namespace scoping). **`PROPOSAL-APP-CONVENTION-FILES`** (DRAFT 4): the file record this bridge binds is that
convention's `app/files/file`, and a mount is one of a folder's attachments (§11a). **R3 (§4) depends on a companion `EXTENSION-CONTENT` proposal** that records each
chunk's size on the blob; everything else here stands without it.

**Configuration space:** one choice added, one replaced, one removed — none reach-cutting. **Added:**
`retain_content` on a root (§2.2). **Replaced:** `publish_descriptors` becomes `publish_namespace`
(§3.4). **Removed:** the chunk size a producer at this surface may pick (§6). Two peers with different
retention settings still read each other's folders, and the chunk-size removal takes away a choice that
silently cost deduplication.

**Term:** mounted, mounted file — a file under a root mapping (§2.5), whose bytes the disk holds. **The
app tier does not name the same act** — what it calls an *app slot* is a standing grant over a folder the
person chose (`APP-CONVENTION-APPLICATION` §6.2), which binds no disk and moves no bytes. **A mount is one
of a folder's attachments** (§11a); `APP-CONVENTION-FILES` §3's glossary rules the two apart, and nothing
in this fold asserts an equivalence between them.
**Term:** retaining, non-retaining, retaining root, non-retaining root — a root mapping configured `retain_content: true` /
`false` (§2.2 here).
**Terms:** pending reverse write, pending reverse — a reverse write the disk has not yet taken, recorded in the disk-state record (§8 here).
**Terms:** root watcher, disk state, old file — the watcher for one root mapping (v1.5 §2.6); what a peer's disk holds at a path; the file a pending reverse write would replace (§8 here).
**Terms:** disk view — an enumeration of a root the host actually obtained; the only evidence an unbind may rest on (§8)
**Terms:** pending write — a pending reverse write (§8)
**Terms:** stat-cache record, handler record — v1.5 §10.1's per-path handler record; in DRAFT 4 also the home of what the disk observed (§11a L-1)
**Terms:** mapped prefix — a tree prefix a root mapping binds (v1.5 §2.5)
**Term:** disk-state record — the bridge peer's own per-root record of pending reverse writes, the last refusal and the watcher's state; local, never replicated (§8 here).
**Terms:** operating system, peer disk — the platform the bridge runs on, which can refuse what a grant allowed (§9); the filesystem one peer's bridge writes to, as distinct from any other peer's.

---

## §1 Where v1.5 stands

The record is right and it is implemented. What it lacks is what a reader that is not the bridge needs:

| # | Gap | Where | § here |
|---|---|---|---|
| 1 | `read` **imports the file** — every read of a mounted file copies its bytes into the content store | §4.1 | §2 |
| 2 | **A mounted file's bytes have no route a grant can scope.** The handler binds them under no namespace, and §3.1 names the flat `system/content` namespace that `EXTENSION-CONTENT` §6.4.1 forbids as a multi-party default | §3.1, §7.3 | §3 |
| 3 | No **ranged read** | §4 | §4 |
| 4 | `list` returns the whole directory, in no stated order | §4.2 | §5 |
| 5 | The chunk default is stated as **4 MiB** in §6.2's prose and **1 MiB** everywhere else in the corpus | §1.2, §6.2 | §6 |
| 6 | No answer to **what an app compares** for an optimistic write | §3.2 | §7 |
| 7 | No answer to **what a write acknowledges** when the far end is a disk | §4.3, §5 | §8 |
| 8 | No arm for **the operating system refusing** what the grant allowed | §4, §5, §9 | §9 |

**Gaps 7 and 8 are this specification failing two of its own family's questions.**
`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4 says every bridge answers seven questions and that this one,
the family's prior art, answers them. It does not answer question 2 in the reverse direction (*foreign
permission → protocol capability*) or question 4 for the disk end (*sync-state visibility*). §10.9
corrects the guide's sentence.

---

## §2 R1 — a read indexes the file; it does not copy it (gap 1)

**The defect.** §4.1 reads the file, chunks it, **persists every chunk**, binds the file entity and
returns it. A media player with a standing grant on a music folder therefore copies the folder into the
content store by playing it. The bytes are already on the disk, and §1.2 itself calls the filesystem the
external state the handler translates. **A copy is a cache, and a cache is not what a read is for.**

### 2.1 The rule

**A `read` indexes the file and does not copy it `[MUST]`.** Indexing computes the blob (one sequential
read of the file, chunked and hashed), **persists the blob entity**, binds the file entity, and returns
it. **The chunks of a mounted file are NOT persisted to the content store by a read, a watcher flush or
an overflow rescan**, except where §2.2 retains them. The handler serves them on demand by cutting them
from the file (§3.2).

What a first read costs is then **one sequential read of the file to hash it**, never a copy. A
stat-cache hit (§10.1) costs a `stat`. A host that wants the first read to be cheap indexes in the
background with the watcher, which is what the watcher is for.

**The inline-include rule is unchanged:** a blob of `total_size ≤ MIN_CHUNK_SIZE` is returned with its
chunks in `included`, cut from the file.

**A chunk of a blob the handler authored is resolved by cutting it from the path its record names**, on
every internal path that needs bytes. It is never "missing", so `EXTENSION-CONTENT` §3.4's
`503 blob_pending_sync` does not apply to it. That is what keeps a non-retaining root's own blobs from
reading as permanently pending. The current-content computation behind `expected_content` (§7) uses
the stat-cache and indexes **without persisting** when the write that asked is then refused.

### 2.2 Retention is a property of the root, and history requires it

A mounted file's old versions exist only while something holds their chunks. `EXTENSION-REVISION`'s
closure carries tree entities, never chunks, so **a version history layered over a non-retaining root
records versions whose bytes are gone the moment the disk changes.**

- `local/files/root-config` gains **`retain_content`** (optional `primitive/bool`, default `false`).
  When `true`, the handler **also** persists the chunks of every blob it produces for that root, which
  is v1.5's behavior.
- **A root whose prefix a version history covers — `EXTENSION-REVISION` or `EXTENSION-HISTORY` layered
  on it — MUST be configured `retain_content: true` `[MUST]`.** The failure it prevents is silent: a
  recorded version answers `missing` for its own bytes.
- **A root that publishes (§3.4) retains**, whatever the flag says.
- **Syncing a root through `EXTENSION-REVISION` is a version history** — its versions are kept, and a
  three-way merge reads the base — **so a REVISION-synced root retains.**
- **What decides is whether a version history covers the root, never which mechanism delivers to it.**
  Subscription-based sync keeps no versions of its own, but a host that layers `EXTENSION-HISTORY` over a
  subscription-synced root has a version history, and the MUST above applies to it. The non-retaining
  default is for a root **no version history covers**: a live mount read in place (a media folder, a
  viewer), or a sync whose host records no versions.
- **A host MUST NOT report a recorded version as recoverable unless its bytes are resolvable when it
  reports `[MUST]`** — the blob's chunks, not the blob entity alone, which survives its chunks by
  §2.1's design. A rule about configuration alone is satisfied by a host that tells the person running it a lost
  version can be restored.
- `retain_content: false` is the explicit deployment opt-in that `EXTENSION-CONTENT` §6.6 asks for
  before an implementation evicts chunks. **A receiving bridge may evict the chunks it fetched for a
  non-retaining root once the reverse write has landed them on disk.**

**Why `false` is the default.** The two costs are not symmetric in *where* they fall. Copying costs
every deployment, on every read, structurally. Hollow history can only happen where history is layered,
and layering is a deliberate act at which the MUST above applies.

---

## §3 R2 — a mounted file's bytes are read through the folder, and only through it (gap 2) — **a security ruling**

### 3.1 The defect

A finding filed against v1.4 and never ruled: §3.1's third grant gives the handler `system/content`
ingest/get **on the bare `system/content` namespace**, and the handler persists chunks with a direct
content-store put that binds them under **no** namespace. Read against `EXTENSION-CONTENT` §6.4.1, a
deployment has exactly two outcomes and both are wrong:

- **Namespace-scoped topology** (the production default): `system/content:get` serves only bound
  hashes. A mounted file's chunks are bound nowhere, so **no other peer can fetch them at all** — a
  shared folder cannot sync its bytes.
- **Single-trust-domain topology:** every hash resolves for every capable caller. **A peer granted one
  folder can read every mounted file on the peer whose hash it learns** — and a hash is not a secret: a
  directory listing, a sync notification and a published descriptor each carry one.

§7.3 tells the receiving side to fetch through the sender's content handler, so the second outcome is the
one deployments reach. **§6.4.1 calls it out-of-spec and security-defective, and a peer gets there by
following both specifications correctly.**

### 3.2 The ruling — the folder grant is the byte grant

**The authority to read a mounted file's bytes is the authority to read its path.** Nothing else holds
the right relation. The handler is the only component that has both the bytes and the path → grant
relation, and the grant a person issues to share a folder already names the folder.

A derived content namespace per root was considered and is **not** the answer. A root-level namespace
is coarser than the grants it would stand for: a grant over one sub-folder cannot be expressed without a
namespace per directory, a chunk two folders share is bound twice, and every move, rename and delete must
keep a second index coherent with the tree. **That is two authorities for one fact, and the cost of two
authorities is the cases where they disagree** — each of which is a leak.

**So, normatively:**

1. **The handler declares `get-request` `[MUST]`**, the `EXTENSION-CONTENT` §4.2 convention:
   input `local/files/get-request {blob_hash, hashes}`, output `system/content/content-response`.
2. **Its resource is the file's tree path**, resolved through §4.0 like every other operation. The
   caller's capability is checked against that path with operation `get-request`.
3. **The membership check is scoped to that path and made against the handler's own record `[MUST]`.**
   The blob MUST be the one **the handler itself last indexed or wrote at that path** — its stat-cache
   record (§10.1) — and never merely the `content` of whatever entity is bound there. **A binding under a
   mapped prefix is writable by anyone holding `system/tree:put` on it, sync peers included (§7.3)**, so a
   caller could bind a file entity at a path it holds that names another folder's blob, and a check
   against the tree would serve it. `EXTENSION-CONTENT` §4.4 step 1 asks only that the handler *manage*
   content referencing the blob, which for a handler with per-folder grants admits the same read.
   **This handler's answer to step 1 is its own record for the path, and nothing wider.**
4. **No mounted file's chunks are bound under a `system/content` namespace**, except by publication
   (§3.4). Under the namespace-scoped topology, `system/content:get` therefore never serves a mounted
   file. That is the intended state, and `get-request` is the only route.
5. **§7.3 adds the route to the bytes to its sync grants.** A peer that syncs a folder holds `local/files`
   `get-request` on the same prefix as its `system/tree` grant, and fetches chunks through the sending
   peer's `local/files:get-request`. **The sentence *"The remote peer does not need grants on the
   `local/files` handler for sync"* is withdrawn**: it was true only because the bytes were travelling
   by a route no grant scoped.
6. **A hash names bytes; it does not deliver them `[MUST]`.** Every path that turns a hash into bytes on
   this peer's disk sources them only from something the writer can read:
   - **Content-mode `write`** names, beside `content`, a **`source`** — a `local/files` path whose
     handler record (item 3) is that blob and on which the caller holds `get-request` — **or** carries
     the chunks in the request's `included`. A bare hash is refused **`403 capability_denied`**: the
     caller has not shown it may read those bytes.
   - **A reverse write** fetches the blob's chunks **from the peer that authored the tree write**,
     through that peer's `local/files:get-request`, under the grant that peer issued to this one. **The
     fetcher is the receiving peer's `local/files` handler, acting as its peer.** A chunk already held
     locally stands in for a fetch only when a handler record **in the same root** references it.
     Otherwise a forged binding naming another folder's blob would land the bytes of that folder on this disk,
     to be read back through the path the forger holds.
   - **Cost, stated:** transfer deduplication across roots is given up. Storage deduplication is not,
     because the content store still keeps one copy.

### 3.3 What a share then guarantees

**The bytes of a mounted folder are readable by exactly the parties granted `get-request` on a path that
covers them, for as long as the file at that path holds them.** Knowing a hash grants nothing — not to
read (§3.2 item 3), and not to write (item 6). Neither does being able to bind an entity at a path. A version
that has moved on is no longer readable through the path (§3.5), unless it is retained and a version
history serves it under its own grant.

**What a grant cannot do is recall what it delivered.** A recipient's copy is governed by the
recipient's posture, including its own content-handler topology.

### 3.4 Publication is the explicit act that makes bytes hash-addressable

v1.5's `publish_descriptors` publishes a descriptor for a blob. Under the namespace-scoped default,
nothing then serves that blob by hash, so the descriptor describes bytes that cannot be fetched.

**`publish_descriptors` is replaced by `publish_namespace`** (optional `system/tree/path`, under
`system/content/`). When present, the handler (a) **retains** the root's chunks, (b) dispatches
`system/content:ingest` into that namespace for every blob it produces, which binds the blob and its
chunks per `EXTENSION-CONTENT` §6.4.2, and (c) publishes the descriptor. **Publishing a folder is
naming the namespace it is published into.** That is the same line `GUIDE-PEER-CONCERNS-AND-NAMESPACES`
§4.2a draws for a person's files: publication is a separate, explicit act.

§3.1's third grant becomes `system/content` **`ingest` on `system/content/*`**, exercised only for a
root with `publish_namespace`, declared-but-unused otherwise exactly as the descriptor grant is today.
**The `get` half is removed**: the handler never fetches through `system/content`.

### 3.5 `get-request`, as pseudocode

```
handle_get_request(ctx, params):
  tree_path = resolve_target(ctx)                    ; §4.0
  root      = find_root_mapping(tree_path)
  if root is null: return error(404, "root_mapping_not_found")
  fs_path   = validate_path(root, strip_prefix(tree_path, root.prefix))   ; §8.3
  ; A reverse write for this path is pending: the tree is ahead of the disk.
  ; Checked BEFORE the stat: a pending new file is absent from disk, and 404 would
  ; tell a syncing peer to stop waiting (§9 item 3). Never a reason to reindex.
  if reverse_write_pending(tree_path): return error(503, "blob_pending_sync")

  st = stat_or_refusal(fs_path)                      ; §9: EACCES → 403, ENOENT → absent
  if st is refusal: return error(403, "filesystem_refused")
  if st is absent:  return error(404, "file_not_found")
  if st.is_directory: return error(400, "use_list_for_directories")

  ; §3.2 item 3 — the HANDLER's record, never the tree binding.
  record = stat_cache.lookup(fs_path)                ; hit iff stat matches (§10.1)
  if record is miss: record = index_file(root, fs_path)          ; §4.1; may be 403 / 500
  if record.blob_hash != params.blob_hash:
    return error(409, "hash_mismatch", "this path's content is not that blob")

  blob = content_store.get(record.blob_hash)         ; persisted by every index (§2.1)
  if blob is null: return error(500, "storage_error")
  for h in params.hashes:
    if h not in blob.data.chunks:
      return error(400, "invalid_params", "a requested chunk is not in the blob")

  found, missing = [], []
  for h in params.hashes:                             ; request order
    if not fits_frame_budget(ctx, size_of(blob, h)):  ; checked BEFORE any disk read
      missing.append(h); continue                     ; CONTENT §4.2
    chunk = content_store.get(h)                      ; retained, or fetched earlier
    if chunk is null:
      chunk = cut_chunk(fs_path, blob, h)             ; §4.6 — read its byte range from disk
      if chunk is error: return chunk                 ; 403 filesystem_refused | 500 io_error (§9)
      if content_hash(chunk) != h:
        ; The disk moved under the record. Never serve it, never serve a guess.
        stat_cache.invalidate(fs_path)                ; synchronously, so a re-read re-indexes
        schedule_reindex(root, fs_path)               ; rate-limited per path
        return error(409, "hash_mismatch", "the file changed on disk")
    ctx.include(h, chunk)
    found.append(h)
  return {status: 200, result: {found: found, missing: missing}}
```

**`409 hash_mismatch` is `EXTENSION-TREE` Appendix A's code for a content precondition lost to a
concurrent change**, and it is the same failure: the caller named a version, and the path holds another.
**No new code is minted.** The remedy is the caller's: re-`read`, then read the new version.

---

## §4 R3 — a ranged read is a chunk selection (gap 3)

**No ranged operation is added.** A reader holding the blob selects the chunks that cover
`[offset, offset + length)` and asks `get-request` for those. The response is verifiable from the blob
alone: each chunk's hash is in the blob's list, and **the list's order and the chunks' sizes place every
byte.**

⚠ **That last clause is what the companion `EXTENSION-CONTENT` proposal supplies.** Today the blob
carries chunk hashes and a *nominal* `chunk_size`, and FastCDC chunks vary, so a reader without the
earlier chunks cannot locate byte *X* from the blob. A server-supplied offset would not fix it: the
reader could not check one, so a server could misplace a verified chunk. **Until the companion lands, a
ranged read fetches from the start**, which is correct and only slow.

A server-side `{offset, length}` form was considered and rejected for the same reason. **The only range
a reader can trust is one it computed from a signed-over list.**

### Cutting a chunk from the file — the spec's new §4.6, beside §3.5's pseudocode

`cut_chunk(fs_path, blob, h)` reads the byte range of chunk `h` from the file. With chunk sizes on the
blob, the range is the sum of the sizes before it. Without them, the implementation keeps the boundaries
it computed when it indexed (in the stat-cache entry, or beside it). **The cut chunk MUST be verified
against `h` before it is served `[MUST]`**, and a mismatch is §3.5's `409`.

---

## §5 R4 — `list` pages, in one order (gap 4)

`list` takes **`local/files/list-request {cursor?, limit?}`** (params MAY be absent: the first page at
the default limit) and returns `local/files/directory` with two new fields: **`total`** (the count of
admitted entries at the time of the listing) and **`cursor`** (present iff entries remain).

**The order is normative `[MUST]`:** entries ascending by the **bytes of their name's UTF-8 encoding**,
as bound (after the §10.2 NFC normalization where it is applied). Files and directories are interleaved.
How a host presents them is the host's decision. **Without a normative order, two implementations
paging one directory disagree about what page two is**, and paging is unsound even on one peer.

**The cursor is the name of the last entry returned `[MUST]`**, and the next page is the admitted
entries whose names sort strictly after it. It is not opaque on purpose: any implementation, given a
cursor another produced, returns the same next page. A cursor naming an entry that has since gone still
works. **A cursor is compared, never resolved as a path.** An entry created behind the cursor during paging is not returned, which is what the reverse-write
subscription (§5) and a later listing are for.

| Constant | Value |
|---|---|
| `LIST_DEFAULT_LIMIT` | 256 |
| `LIST_MAX_LIMIT` | 1000 — a larger `limit` is treated as 1000 |

⚠ **The order is deterministic across implementations only over names they bind identically.**
§10.2's NFC normalization is a SHOULD, so a peer binding verbatim bytes and a peer binding NFC can order
the same directory differently. **Paging is cross-implementation equal for NFC names**, and that is what
LF-PAGE drives. Promoting §10.2 to MUST would make it unconditional, and is the fold's question.

`limit: 0` is `400 invalid_params`. A handler MAY return fewer than `limit` entries to fit the frame
budget and **MUST then return a cursor**. Every page enumerates the directory's names to sort them, so
`total` costs nothing extra.

---

## §6 R5 — one chunk default, and the dedup sentence made true (gap 5)

**A blob this handler produces is chunked `chunking: 1` (FastCDC) at `chunk_size =
EXTENSION-CONTENT DEFAULT_CHUNK_SIZE` (1 MiB) `[MUST]`.** `EXTENSION-CONTENT` permits other sizes. This
surface does not. It is the same move §10.1 already makes for the 64 KiB inline boundary: a SHOULD
applied as a MUST where the cross-implementation property depends on it. **The reverse-write circuit
breaker keeps reading the incoming blob's `chunk_size` (§5.5)**, because a blob from another producer
may still differ.

- **§6.2's prose is corrected.** *"the default 4 MiB target chunks … ~256 chunks"* becomes 1 MiB and
  ~1024 chunks per GiB, typically 1–3 shifting on a one-byte edit.
- **§1.2's guarantee gets the qualifier that makes it true.** Identical bytes produce identical chunks
  **among producers using the same `(chunking, chunk_size)`** (`EXTENSION-CONTENT` §2.1's
  deduplication identity). This handler uses the corpus default, so its blobs deduplicate with every
  producer that does.
- **The corpus default is `EXTENSION-CONTENT` §10.1's, and it is one value.** The 1 MiB FastCDC that
  `APP-CONVENTION-SEMANTIC-CONTENT-SITE` §6.1 locks is that value, not a second profile. A producer
  elsewhere that chunks differently is conformant and **pays for it in deduplication with every
  producer on this surface**. That is stated cost, not a rule against it.

---

## §7 R6 — the version an app compares is the content hash, and a write may expect one (gap 6)

**The version of a mounted file is its `content` field, the blob hash.** It is identical on every peer
that holds the same bytes. It does not change when only `modified_at` does, and a write of identical
bytes is no new version. **Two values are NOT a version and MUST NOT be offered as one:** the file
entity's own hash, which moves with `modified_at`, and any per-host counter or mtime, which is
meaningless at the far end of a sync chain.

`local/files/write-request` gains **`expected_content`** (optional `system/hash`):

```
  ; in handle_write, after the presence checks and before any filesystem write
  if params.expected_content is not null:
    current = current_content(root, fs_path)    ; stat-cache, else index; ZERO_HASH when absent
    if current != params.expected_content:
      return error(409, "hash_mismatch", "the file's content is not the expected one")
```

**The zero hash means *the file must not exist*.** It is the same marker `system/tree:put`'s
`expected_hash` uses (`ENTITY-CORE-PROTOCOL` §3.9), with the same code.

**What it guarantees, stated exactly.** The check is against the disk at the moment of the check, on
the peer that evaluates it. **A filesystem offers no compare-and-swap**, so a writer outside the entity
system racing that window is not detected, and the watcher reports the later state. **Across peers,
`expected_content` guarantees nothing**: two peers can each pass their own check, and §1.1a's
last-arrival rule decides. Merge and conflict across peers are `EXTENSION-REVISION`'s. This is the
two-windows-on-one-peer guard and nothing more.

---

## §8 R7 — what a write acknowledges (gap 7)

**A `200` from `local/files:write` means the bytes are on this peer's disk**, written atomically where
§4.3's SHOULD is met, and the file entity is bound. It is the only operation in this specification whose
acknowledgement is about a disk.

**A tree write under a mapped prefix (sync, a remote `tree put`) is acknowledged by the tree, and only
by the tree.** The disk follows by reverse write (§5), which §10.1 already requires to be eventual and
never to block the producing write. **Nothing in this specification acknowledges the far-end disk to
the writer, and nothing should.** An app that branches on the state of a disk it cannot see has to
implement sync, and an app-facing *"saved"* is a statement about the tree it was given.

**But the bridge MUST make the disk's state observable at the bridge peer `[MUST]`**, so a host can
show the person what an app cannot be told: writes pending to disk, and the last one the disk refused
(§9). That is `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4's question 4 — *not there* versus *not reached
yet* — answered for the disk end.

**The disk-state record is the bridge peer's own state, per root** `[MUST]`:

- **It is local and never replicated.** **[MUST NOT]** It is carried on the file entity or anywhere a sync
  delivers. A disk's state is a fact about one peer's disk; put on a replicated binding, it would be
  overwritten by a peer that has a different disk, and would disclose one peer's local failures to every
  other.
- **It holds, at least:** each pending reverse write — the path, the entity hash the tree holds there, and
  **what the disk held at that path when the write became pending** (absent, or the content hash found) —
  and the last refusal (path, code, time). **The watcher's state stays where v1.5 §2.6 keeps it**, in the
  root's watcher configuration entity (§9 item 6); the record does not hold a second copy.
- **It is bounded by the host, per root.** When the bound is reached, the root's watcher reports `error` with the
  reason, and no reconciliation of that root unbinds or rebinds anything until the record is cleared — the
  safe direction for a record that is full is to stop changing the tree, never to drop entries silently.
  ⛔ **[MUST NOT] A full record evicts an entry** to make room: a dropped pending write reads to the next
  reconciliation as *no pending write*, which is the deletion the record exists to prevent. A full record
  refuses the new entry, and the root stops reconciling.
- **It is bound where no share reaches** `[MUST]`: never under a mapped prefix, and never under any prefix a
  sync grant covers. A record of one peer's disk failures must not be readable or writable by a counterpart.
- **A pending entry clears** when its write lands, when the tree path changes again (the new entity
  replaces it), **or when the path is unbound** — a pending write whose file the sender has since removed
  names a version no later delivery will bring, and without this discharge the path would be held out of
  reconciliation for good. **It is retried** on the next notification for that path, when the root's watcher starts,
  or when the person running the peer asks — **never in a loop** (§9 item 5). Clearing an entry by hand
  is a separate act: it drops the write and leaves tree and disk diverged, visibly. Without the record a refused write that the
  disk later permits is never replayed, because nothing re-notifies an unchanged path.
- ⛔ **[MUST NOT] A reconciliation that compares the tree with the disk unbinds or rebinds a tree path while
  a pending reverse write is recorded for it and the disk still matches what the entry recorded** — the
  handler's reconciliation, a watcher's rescan, or a host's own. That disk state is a delivery the disk
  refused, not a local change: reading absence as a deletion loses the person's file from the tree, and
  re-indexing the old file rolls the incoming version back and sends the rollback on.
- ⛔ **[MUST NOT] A reconciliation unbinds a path on a disk view it could not complete.** **An unbind needs
  positive evidence that the file is gone**: an enumeration of the root the host actually obtained. A root
  that is absent or unreadable is **not an empty root**. An unplugged drive, an unmounted network share and a
  renamed directory each make it absent, and reading that as *every file deleted* unbinds the whole folder
  and sends the deletion to every replica. **[MUST]** The root is checked before any walk. **[MUST]** Every
  error during the walk ends the reconciliation with the root's watcher in `error` — a path that vanishes
  mid-walk means the view is partial. A root that is present, readable and empty **is** positive evidence,
  and its files are unbound: that is the case a reconciliation exists for.
- **If the disk changed since the entry was recorded** — the old file deleted, or replaced by different
  bytes — that is a real local change racing a pending delivery. **[MUST]** It is surfaced as a conflict
  on that path, with both versions kept, **[MUST NOT]** applied silently in either direction.

**Where the record is bound is pinned at the fold**, from the first implementation that builds it (§13
item 1). The properties above do not wait for it.

---

## §9 R8 — on a bridge, a grant is an upper bound, never a promise (gap 8)

**What a caller can do on a mounted folder is its grant intersected with what the operating system
allows the bridge's own process.** The grant says what the entity system will refuse. Only the host can
refuse the rest: file permissions, a read-only mount, a directory the process cannot enter. §1.1
excludes POSIX permissions from what the handler *models*. It cannot exclude them from what *happens*.

1. **A refusal by the filesystem of an access the grant covered is `403 filesystem_refused` `[MUST]`**,
   at every operation and every callsite §8.3 enumerates: permission denied, operation not permitted,
   read-only filesystem. It is a domain refusal, the extension's own 403. It is not a capability `DENY`
   (core §5.2a) and not `permission_denied` (core §6.8, the handler's own grant).
2. **Every other filesystem failure is `500 io_error`**, which `ENTITY-CORE-PROTOCOL` §3.3 already
   enumerates for exactly this handler. Mapping the foreign vocabulary deliberately is
   `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §5's rule. An unmapped OS error surfacing as a generic failure
   is what it forbids.
3. **Never `404`.** A file the process may not `stat` is not a file that is absent, and answering
   `file_not_found` tells a syncing peer to stop waiting for something that is there. **Absent means the
   OS said *no such file* (ENOENT, ENOTDIR) and nothing else `[MUST]`**. A platform `exists()` that
   returns false on a permission failure does not answer this question.
4. **The watcher MUST NOT bind a file it could not read** (no empty blob, no stale one) and MUST record
   the refusal where §8's record lives. **A directory under the root that the walk cannot enter is the
   same case `[MUST]`**: recorded as a refusal, never skipped as if empty.
5. **A reverse write the filesystem refuses has no caller, so it MUST NOT be silent `[MUST]`.** The
   tree keeps the incoming entity: tree and disk diverge, which §1.2 already admits, and reconciliation
   is explicit. The refusal is recorded per §8. **It is not retried in a loop.** It is retried as §8
   says: on the next notification for that path, when the root's watcher starts, or when the person
   running the peer asks.
6. **A watcher MUST NOT report itself running on a root it could not enumerate `[MUST]`.** Starting a watch
   on a root whose listing the operating system refuses answers `403 filesystem_refused`, and the root's
   watcher configuration entity (v1.5 §2.6) records `status: "error"` with the refusal in
   `error_message` — v1.5 §4.5's pseudocode, which writes `"active"` unconditionally, is amended to write
   it only after the walk and the initial scan succeed. **A watch reports what it observed, not
   what was configured** — a record that says *active* for a folder the peer cannot read tells the person
   their folder is mounted and empty, and it is neither.
7. **`403 read_only_root` and `403 filesystem_refused` are different facts `[MUST]`.** The first is the
   deployer's configuration (§2.5 `read_only`); the second is the operating system. A handler does not
   report either as the other.

**What a root mapping says, then:** *this directory, as far as this process can reach it.* A deployer
who maps a directory the process can only read has made a read-only root whether or not they said
`read_only`, and every write will answer `403 filesystem_refused`. **A host SHOULD set `read_only` when
it can tell.**

---

## §10 The spec delta, by section — what the fold writes

1. **§1.2** — the qualifier from §6 on the deduplication paragraph. Add *"A read indexes; the disk keeps
   the bytes"* to the filesystem-as-external-state paragraph.
2. **§2.2** — `local/files/directory` gains `total` (`primitive/uint`) and `cursor` (`primitive/string`,
   optional). **§2.5** — `root-config` gains `retain_content`, and `publish_descriptors` is replaced by
   `publish_namespace`.
3. **§3.1** — the manifest gains `get-request` and `list`'s `input_type` becomes
   `local/files/list-request`. The third `internal_scope` grant becomes `system/content` `ingest` on
   `system/content/*` (publication only). The bullet list is rewritten to match.
4. **§3.2** — `expected_content`, content-mode's **`source`** (§3.2 item 6 here), and a new **§3.4 List Request** and **§3.5 Get Request** type block.
5. **§4.1** — the prose and pseudocode of §2 here. The pseudocode calls `index_file(root, fs_path)`,
   which persists the blob always and the chunks only when the root retains.
6. **§4.2** — §5's paged pseudocode. **§4.3** — the `expected_content` arm, and the §8 sentence on what a
   `200` means.
7. **new §4.6 Get-request** — §3.5's pseudocode and `cut_chunk`.
8. **§5.3, §6.2** — the §9 refusal arms. §6.2's watcher flush indexes rather than copies, and its 4 MiB
   prose is corrected.
9. **§7.1** — `get-request` joins the operations dimension, **and it is added to §7.1's and §7.2's example grants**:
   a read-only grant is `read, list, get-request`. Without it, a grant reaches only files small enough to
   arrive inline. **§5.3** names the fetcher (§3.2 item 6), and **§9's** *"reverse write (content store
   fetch …) — `system/content:get`"* row becomes the receiving handler's `get-request` call to the
   authoring peer, under that peer's grant. **§7.3** — the sync grant set takes the route
   to the bytes, and the withdrawn sentence goes. **§9** — rows for `get-request` (caller capability on the file
   path) and for the index write (handler grant). **`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §4** — *"it
   answers them"* becomes *"it answers them as of v1.6"*. Question 2 gains: *"Over a bridge, a grant is
   an upper bound: the foreign system can refuse what it allowed, and the refusal is the bridge's own
   code."*
10. **§10** — the conformance deltas in §11 below. **§10.1's** *"Blob and chunk entities persisted to the
    content store"* becomes *"blob entities persisted; chunks per `retain_content` (§2.5)"*. §10.1's
    stat-cache shape gains the chunk boundaries §4.6 may keep. §10.4's *"in-memory blob-hash set"* for
    CONTENT §4.4 step 1 is replaced by the per-path record (§3.2 item 3). The header's
    `Depends: EXTENSION-CONTENT` becomes v3.9+. §10.3's *"Descriptor publication"* MAY becomes
    *"Publication (`publish_namespace`)"*. §10.5 gate 4 also asserts the chunks come from a non-retaining
    root, and V3 asserts the namespace binding.
11. **Appendix A** — new rows: `get-request` → `404 file_not_found` · `409 hash_mismatch` (authority:
    `EXTENSION-TREE` Appendix A) · `400 invalid_params`. `write` → `409 hash_mismatch`. `list` →
    `400 invalid_params`. **(any) → `403 filesystem_refused`**, and the note that `500 io_error` is core
    §3.3's.
12. **§2.5** — the retention bullets of §2.2 here, keyed on a version history covering the root, with the
    reader-side MUST on reporting a version recoverable. **§4.3 / §5** — §8's disk-state record and its
    reconciliation MUST and conflict arm. **§2.6 / §4.5 / §6.2** — §9 items 4 and 6 at the watcher's walk,
    initial scan and start; `"active"` is written only after both succeed.
13. **Document history** — one v1.6 paragraph.
14. *(DRAFT 4)* **§2.1** — `local/files/file` retires as a bound record. The handler binds `app/files/file`
    (`APP-CONVENTION-FILES` F-2). `path`, `modified_at` and `written` move to the stat-cache record (§10.1)
    and to operation results. **§1.1, §1.2** — the placement paragraph says the bridge is the edge of the
    person's files. **§4.1, §4.3, §5.3, §6.2** — the pseudocode binds the new record and skips the bind when the
    content is unchanged (§11a L-2). **§7.3** — the sync grants of §11a L-5. **§8 / §10.2** — the NFC SHOULD
    becomes a MUST, plus the collision and mapping rules of §11a L-4. **§2.2 `directory`** — one malformed entry
    costs that entry (§11a L-6).

---

## §11 What a check set must drive — requirements, not vectors

These are the requirements a conformance check set for v1.6 must satisfy. **The sets themselves come
from implementations exchanging them**, per `GUIDE-EXTENSION-DEVELOPMENT` §7.

- **LF-INDEX** — a `read` of a large file on a non-retaining root leaves **no chunk** of it in the
  content store, and its bytes are still served through `get-request`.
- **LF-PATH-SCOPE** ⭐ — a caller granted `get-request` on folder A, naming the blob of a file in folder
  B with resource A's path, receives **no byte of B**. A caller granted nothing on B receives no byte of
  B by any route, under the namespace-scoped topology. **The security cell, and it is cross-peer
  by nature.**
- **LF-FORGE** ⭐ — a peer holding `system/tree:put` on folder A binds, at a path in A, a file entity
  naming folder B's (retained) blob. (a) Its `get-request` on that path receives none of B, and (b) the
  reverse write it triggers writes none of B to A's disk. **Both halves, because both were open in
  DRAFT 1.**
- **LF-SOURCE** — content-mode `write` with a bare hash is `403`. With a `source` the caller can read, it
  is `200`. With chunks in `included`, it is `200`.
- **LF-CHANGED** — a `get-request` naming a blob the path no longer holds answers `409 hash_mismatch`,
  and so does a chunk cut from a file changed on disk under the index.
- **LF-PAGE** — two implementations paging one directory of names in mixed scripts, at `limit` 3,
  return the same pages, and a cursor from one is valid at the other. *(DRAFT 4: names are NFC by MUST,
  §11a L-4, so the pages are equal over every name, not only NFC ones.)*
- **LF-CHUNK** — every blob this handler produces is `(1, 1 MiB)`.
- **LF-EXPECT** — `expected_content` matching → `200`; not matching → `409`; zero on an existing file
  → `409`; zero on an absent file → `200`.
- **LF-REFUSE** — a root on a directory the process cannot write answers `403 filesystem_refused` to
  `write`, never `404` or `500`. A reverse write into it is recorded and not retried in a loop.
  **This one needs a planted fixture on the bridge's own filesystem**, like §10.1's containment
  evidence, and is per-implementation for the same reason.
- **LF-WATCH-REFUSE** — a watch started on a root the process cannot list answers `403
  filesystem_refused` and its recorded state is not *active*; with the permission restored, a new watch
  ingests the same file (the anti-vacuity arm). Planted fixture, per-implementation.
- **LF-RECONCILE** — a reverse write refused by the disk, then a reconciliation of tree against disk: the
  tree path is still bound to the incoming entity (neither unbound nor rebound to the old file) and the
  pending write is recorded; with the permission restored and the retry triggered, the file reaches the
  disk. **And the race arm:** with a write pending over an existing file, delete the old file on disk — a
  conflict is surfaced with both versions kept, from the remote version deleted or the deletion lost.
- **LF-ABSENT-ROOT** ⛔ — a root pointed at a directory that does not exist, or one it is refused permission to list,
  then reconciled: **zero bindings removed**, the watcher in `error`. The anti-vacuity arm: the same root
  present, readable and empty unbinds its files. Checkable from outside the implementation.
- **LF-FULL-RECORD** — a disk-state record at its bound, and one more refused write: the new entry refused,
  the root's reconciliation stopped, and no earlier entry dropped.
- **LF-RECORD-PORTABLE** — one file, synced to a second peer and mounted on both: one entity hash on both
  sides, and no tree write from either mount after the reverse write lands (`APP-CONVENTION-FILES`
  `FILES-RECORD-PORTABLE`, `FILES-NO-BOUNCE`).
- **LF-NFC** — a disk that hands back decomposed names, and a file created there: bound under its composed
  name; two disk names that compose to one: a conflict reported, both files kept.
- **LF-ROW** — a directory response with one malformed entry: every other entry returned and the one reported,
  from the whole listing failing.
- **LF-RECOVERABLE** — a recorded version whose blob survives and whose chunks are gone is reported as not
  recoverable, and the same version with its chunks back is reported recoverable.

---

## §11a DRAFT 4 — the bridge becomes the edge of the person's files

**`PROPOSAL-APP-CONVENTION-FILES` puts the person's files in the entity system and makes a mount one of a
folder's attachments.** This bridge keeps everything that is about a disk and stops defining what a file is.
The nouns now have a home outside the bridge, and the bridge depends on it.

- **L-1 — the bound record is the convention's `[MUST]`.** At every path under a mapped prefix the handler binds
  an `app/files/file`: `content`, `size`, a `media_type` only if one was declared, and `modified_at` from the
  disk **once, at first index** (`APP-CONVENTION-FILES` F-2). **What the disk observed lives in the stat-cache
  record (§10.1)**, which is host-local: the root-relative path, the disk's modification time, the disk's form of
  the name, and the chunk boundaries §4.6 may keep. `local/files/file` remains the shape of a `read` and `write`
  result only, and is never bound.
- **L-2 — unchanged bytes are not a write `[MUST]`.** A watcher flush, a rescan or a `read` that indexes a file whose
  blob equals the `content` of the record already bound at that path MUST NOT rebind the path. A reverse write's own
  disk write therefore produces no tree write back. *Derived from v1.5's pseudocode, where the watcher rebinds with
  the receiving disk's time and the change returns to the sender once; driven by `LF-RECORD-PORTABLE`.*
- **L-3 — a disk view that could not be completed never unbinds** (§8, and `LF-ABSENT-ROOT`).
- **L-4 — names `[MUST]`.** §10.2's NFC normalization is a **MUST**, because the person's files pin it (F-4). The
  SHOULD deferred the promotion until cross-platform sync showed the divergence. Two conformant peers binding
  differently would show it on the first decomposed name, and a folder now replicates between platforms by
  design. **Two disk names that normalize to one name**, or that a case-insensitive disk cannot hold apart, are a
  **conflict on that path**, with both files kept, never one overwriting the other. **A name the disk hands back in
  another form** is mapped to the bound name through the stat-cache record.
- **L-5 — the sync road.** A share rides `EXTENSION-REVISION`, and a REVISION-synced root retains (§2.2), so its bytes
  are in the content store. **`fetch-entities` serves them, under the revision grant on the prefix, where they are
  delivered into it** (`EXTENSION-REVISION` 3.17 H-3, §8.6a). This handler's indexing is one of §8.6a's roads of
  delivery. So §3.2 item 5 narrows: `get-request` is the road for a mounted file's bytes **outside a version
  history**, such as a live non-retaining mount read in place by an app or a peer. §7.3's example grant set drops
  `system/tree` `put`, which a REVISION share does not use, because each side writes its own tree when it merges. That
  is least authority, not the security rule: §8.6a holds whatever is granted, and `LF-FORGE` keeps both halves for a
  deployment that grants `put`. ⚠ *The `fetch-entities` road waits on `EXTENSION-REVISION` 3.17's H-3, which is not
  ready to build (that proposal's §2.3). Until it is, a share's bytes take this proposal's `get-request` road.*
- **L-6 — one malformed directory entry costs that entry `[MUST]`.** A `directory` result decoded with an entry
  missing a required member returns every other entry and reports that one. The per-field strictness stays; the
  failure policy is per row, because a person cannot tell an empty listing from a failed one (`LF-ROW`).
- **L-7a — `.folder` is reserved at a mapped folder's top** (`APP-CONVENTION-FILES` F-1). A disk entry of that name at
  a mount's root is a conflict the handler reports. It is never indexed as a file, and the folder record is never
  written to disk.
- **L-7 — a mount's name is local.** A folder that travels is identified by its folder id and labelled by its
  folder record, never by a directory's basename. One folder may have two mounts on one host, and each mount's
  root name is that host's.

## §11b Amendment 2026-11-26 — a reverse write waiting for bytes runs when they arrive

**The defect.** §5.3 returns when a file's blob or chunks are not yet in the content store, and it says the write
completes *"when subsequent chunk arrivals fill the gap and the subscription fires again."* **A chunk arriving is not
a tree change, so the subscription never fires again.** Under `APP-CONVENTION-FILES` Amendment 10, a folder's records
arrive by `pull` and its bytes arrive later, by the byte sweep. The tree write that §5.1 subscribes to therefore
happens before the bytes, and the arrival of the bytes produces no notification at all. A mounted folder kept current
that way would list every file and write none of them to the disk.

- **L-8 — a reverse write that returned for absent bytes is pending for that path `[MUST]`.** It is recorded exactly
  as a refused write is (§8's pending record, with the same bounds, clearing and *never in a loop*).
- **L-9 — it runs when the bytes arrive `[MUST]`.** Whatever fetches a file's bytes for a mapped folder signals the
  handler for that path once the file's chunks are all held, and the handler retries the pending write. Under
  `APP-CONVENTION-FILES` that is the byte sweep (A10-1), at the end of a file. The signal is local to the peer and has
  no wire form. **It is an event, not a poll**, so §9 item 5's *never in a loop* holds.
- **A file whose bytes this device does not keep** (`APP-CONVENTION-FILES` F-14) is never written to the disk, and no
  placeholder is written. The pending entry for it clears when the person's keep choice for it is withdrawn.

**Realization.** L-8 rests on §8's pending record. L-9 rests on §5.3's `reverse_write`, re-entered for one path. No
operation is added. **A check set drives `LF-LATE-BYTES`:** a mapped folder pulled before its bytes, with the bytes
fetched by a later sweep, has every kept file on the disk with the right content, and no tree write has happened
since the pull. *Two peers, one with a mount.*

## §11c Amendment 2026-12-13 — the peer's own state is outside every root (a security ruling)

⛔ **WITHDRAWN 2026-12-13, the same day it folded.** It decided what no root may serve, which is for whoever configures the peer to decide, with no setting able to change it. Replaced by HOST-FILESYSTEM Amendment 3 §14.2 (`EXTENSION-HOST-FILESYSTEM` 0.2 §8.4): **an exclusion list whose contents are chosen by whoever configures the peer**; the peer's own state is guidance on what to put in it. The text below is kept as the record of what was withdrawn. The rest of this document is not folded.

**The defect.** §8.3's containment invariant bounds a root from the outside: nothing resolves above it. Nothing bounds
it from the inside. A root is a directory the owner names, and nothing stops the owner from naming one that contains
the peer itself: a home directory, a data disk, or the filesystem root, which the host-filesystem successor's owners
want for a whole-disk view. The peer's own files are then reachable through the root:
- **reading its key material is becoming the peer**: every request it could sign, any grant it could issue;
- **writing its store writes any tree path with no grant checked**, because the store is beneath the capability
  checks;
- **writing its configuration installs handlers and issues grants** (roots themselves are configuration, v1.5 §2.5).

A grant of `read` under such a root is therefore the peer's whole authority, issued by an owner who meant *"let this
peer see my disk"*. That is an escalation, not a misconfiguration: the owner has no way to tell from the grant.

- **L-10 — the peer's own state is never reached through a root `[MUST]`.** The peer's own state is every file and
  directory the peer reads or writes as itself: its key material, its store, its configuration, and the same for any
  other peer the same host runs. A path that resolves (after §8.3's canonicalization, so a symlink does not evade
  it) to that state or beneath it is refused by every operation exactly as a path outside the root is:
  `403 path_traversal_rejected`. **A listing omits it**, and `total` does not count it. A watch never reports it.
- **The refusal does not name why.** It uses §8.3's code on purpose: a distinct code would tell a caller where the
  peer's state lives.
- **Configuration cannot turn it off.** No root setting, `include` pattern or grant admits it. A peer that cannot
  determine where its own state lives refuses to configure a root that could contain it.
- **In a browser** this is already true by construction (the origin's storage is not a directory a picker hands over).

**Why a MUST and not a host's discretion.** The two conformant readings diverge across a peer boundary: a remote
grantee holding `read` gets the peer's identity at one host and a refusal at another, and nothing on the wire tells it
which. The owner's consent is to a directory, never to the peer.

**What it does not do.** It does not bound `host/process` (the process proposal): a process runs as the host account,
reads anything that account reads, and has no containment to apply L-10 to (that proposal's §4.3). There the answer is
disclosure, and that proposal's Amendment 3 states it.

**Realization.** L-10 rests on §8.3's canonicalization and its error code, and on v1.5 §4.2's listing. No operation and
no field is added. **A check set drives `LF-OWN-STATE`:** a root configured to contain the peer's own state directory.
A `read` of its key file and a `write` into its store are `403 path_traversal_rejected`. A symlink inside the root
pointing at the state is refused the same way. A `list` of the state's parent omits it. *Control:* a sibling file
of the state directory reads.

## §12 Not in this amendment

- **Bulk storage outside the entity system** and **a grant's identity across app updates** are the app
  convention's (`APP-CONVENTION-APPLICATION` R17 and R12).
- **A watch anchor** (*"miss nothing between a listing and a watch"*) is `EXTENSION-SUBSCRIPTION`'s
  surface, not this handler's.
- **Streams**, and **a glossary** for *file · folder · sync folder · shared folder*. The last two are
  app-tier concepts, and the glossary lands in the app-facing files document — *DRAFT 4: it is
  `PROPOSAL-APP-CONVENTION-FILES` §3.* **Input received from the
  one desktop implementation that has built all four**, with three distinctions each of which has cost
  it a defect, and the leans they carry: **a file** (this handler's record) is not **a host's projection
  of it** (an app-tier document lifted from it); **a folder** (the root mapping) is not **a folder
  declaration** (the app-tier record a host reconciles to); and **the name of a folder that travels is the
  originating peer's root name** — the receiving peer's mount name is local, and a reader that takes the
  shared name for the local one is right only while two peers happen to agree. A sync folder is
  directional and per counterpart, keyed by both; a shared folder is two grants in opposite directions,
  and the receiver's is the one that is forgotten.
- **The `EXTENSION-CONTENT` §4.4 wording.** §3.2 item 3 closes the cross-folder read for this handler.
  Whether step 1's *"manages"* should read *"referenced at the request's resource"* for **every**
  handler is the companion CONTENT proposal's question.

## §13 Open — what building it has to tell us

1. **Where the disk-state record is bound (§8).** Its properties are ruled in DRAFT 3. **Measured: no
   implementation has one** — a refused reverse write leaves no trace in the handler's whole index, and the
   one built watcher readout cannot reach its own error state from a filesystem refusal. The binding is
   pinned from the first implementation that builds the record.
2. ~~**What the operating system actually returns**~~ — **measured, DRAFT 3.** On one implementation all
   four refusals (read a file, read under a directory, list, write) are `500 io_error` and none is `404`:
   §9's prohibition holds today by one narrow check and its prescription is unbuilt. Nothing in §9
   changes; items 4, 6 and 7 are added.
3. ~~**Whether `retain_content: false` is the right default**~~ — **answered, DRAFT 3: keep it.** Measured
   where history is layered over sync, the default costs a capability (restoring a replaced version),
   not performance, and only where history is layered. The fix was the exemption's wording and the
   reader-side MUST (§2.2), not the default.

4. **`[2026-12-10]` One stale `blob_hash`, two answers on two byte roads.** §3.5 answers a request whose `blob_hash` is not
   the record's with **`409 hash_mismatch`**. `APP-CONVENTION-FILES` A5-1 item 2 answers the same case at `app/files`
   *"exactly as a hash not held, in `missing` … The request is not an error"*. A reader that reaches a folder through
   a mount and through the hub sees two outcomes for one condition. One of the two changes before this folds; which
   one is decided by what each answer discloses to a caller who may already read the path.
5. **`[2026-12-10]` The bound record.** §11a L-1 binds `app/files/file`. `APP-CONVENTION-FILES` Amendment 14
   (2026-12-08) retires it: a person's file is a file-bundle entry `{content, ? executable: true}`, with the
   writer's declarations beside the binding. L-1 and §2.1 follow A14 before this folds as v1.7.

## §13a What changed from DRAFT 3 — the files convention exists, and a disk view that failed is not an empty disk

| change | why |
|---|---|
| ⛔ **a reconciliation MUST NOT unbind on a disk view it could not complete; an absent or unreadable root is not an empty root** (§8, L-3, `LF-ABSENT-ROOT`) | measured in the one desktop implementation: a sweep that tolerated *not found* on the root unbound every file in a folder whose drive was unplugged, reported success, and propagated the deletion. It needed no refusal and no counterpart. The failing shape is a swallowed error, so it is plausibly not one implementation's alone |
| **a full record refuses, never evicts; the record is bound where no share reaches; an unbind discharges a pending entry** (§8) | from the same implementation's record: eviction reads to the next reconciliation as *no pending write*. A record under a shared prefix would hand a counterpart one peer's failures. Without the third discharge, a removed file holds its path out of reconciliation for good |
| **the bound record is `app/files/file`; disk observations move to the stat-cache record** (L-1) | the vocabulary compiled with no disk under it in two implementation languages, and the record carried a disk's time into every replica |
| **unchanged bytes are not a write** (L-2) | derived from v1.5's own watcher pseudocode: a reverse write wakes the watcher, which rebinds with the receiving disk's time, and the change goes back to the sender |
| **NFC is a MUST; collisions are conflicts; a returned form maps back** (L-4) | the files convention replicates folders across platforms, so the deferred divergence is now the design case |
| **the sync road is `fetch-entities` over delivered bytes; `get-request` is for reads outside a history; the sync grant drops `put`** (L-5) | a REVISION-synced root retains, so its bytes are in the store, and REVISION 3.17 serves what is delivered. A forged binding is answered by delivery, not by a grant rule |
| **one malformed directory entry costs that entry** (L-6) | measured at a browser host: one row missing a member emptied the listing |
| **a mount's name is local** (L-7) | the glossary input this amendment recorded in §12, now ruled |

## §14 What changed from DRAFT 2 — the first measurement on a real disk

**Every change came from tests in the one desktop implementation's tree**, run against a root it could not
read or write and against a history layered over sync.

| change | why |
|---|---|
| ⛔ **a reconciliation MUST NOT unbind a path whose disk absence is a recorded refused write** (§8) | measured: a refused reverse write is silent and never replayed, and the host's own tree-against-disk sweep would then read the missing file as stale and remove it from the tree — a refused write becomes the loss of the person's file |
| **the disk-state record's properties ruled**: local, never replicated, never on the file entity; what it holds; how it clears and retries (§8) | no implementation has one; the question underneath was whether a refusal is a fact the tree carries. It is not — it is one peer's disk |
| **a watcher MUST NOT report itself running on a root it could not enumerate; an unenterable directory is a refusal** (§9 items 4, 6) | measured: a watch on an unreadable root answers `200`, records *active*, and ingests nothing, through two swallowed walk errors. A rule about return codes alone is satisfied by that |
| **`read_only_root` and `filesystem_refused` named apart** (§9 item 7) | today a configured read-only root is reported more precisely than a disk that refuses |
| **retention keyed on a version history covering the root, not on the sync mechanism** (§2.2) | measured: a subscription-synced root with `EXTENSION-HISTORY` layered on it is caught by the MUST and let go by the exemption at once |
| **a host MUST NOT report a version recoverable unless its chunks resolve** (§2.2) | measured: with the chunks gone and the blob kept — §2.1's exact shape — a conflict record said recoverable and the restore refused |
| LF-WATCH-REFUSE, LF-RECONCILE, LF-RECOVERABLE (§11); §13 items 2 and 3 answered; §12 records the glossary input | from the same tests |
| ⛔ **an independent review before routing**: the reconciliation rule covers rebinding as well as unbinding, applies only while the disk still matches what the pending entry recorded, and a disk that changed is a conflict; the record is bounded; watcher state stays in v1.5's watcher entity as `error`; §3.5 checks pending before the stat; one retry rule | as first written, the rule could not tell a refused delivery from a local delete made afterwards, so it would have deleted a newer remote version everywhere; a rescan could still roll a sync back by re-indexing; a pending new file answered `404` |

## §15 What changed from DRAFT 1 — an independent review, the same day

**Two of its findings opened the security ruling itself, and both were the same mistake:** treating a
hash, or a binding someone else can write, as possession.

| change | why |
|---|---|
| **Membership is checked against the handler's own record for the path**, never the tree binding (§3.2 item 3, §3.5) | a sync peer holds `system/tree:put` on the prefix (§7.3), so it could bind an entity naming another folder's blob and read it through its own path |
| **A hash names bytes; it does not deliver them** — content-mode `write` needs a readable `source` or carried chunks, and a reverse write fetches from the authoring peer (§3.2 item 6) | v1.5's content-mode write and reverse write reassemble any blob the store holds, so a forged binding or a bare hash wrote another folder's bytes into a path the forger can read |
| **The fetcher is named** (§3.2 item 6, §10 item 9) | DRAFT 1 removed the `system/content:get` route and assigned nobody to call the new one |
| a pending reverse write is `503 blob_pending_sync` and never reindexes; a mismatch invalidates the record synchronously (§3.5) | a get-request on a receiving bridge could have rolled an incoming sync back to the old disk state |
| `get-request` added to read-only grants (§10 item 9) | v1.5's `read, list` grants would silently have stopped reaching any file above the inline size |
| REVISION-synced roots retain (§2.2); own-blob chunks resolve from disk, never as pending (§2.1); §10.1's persistence MUST amended | the non-retaining default did not apply to the main sync shape, and said so nowhere |
| absent is ENOENT/ENOTDIR only; 404s split by cause (§9, §3.5) | `exists()` is false on a permission failure in at least one platform library |
| paging is cross-implementation equal over NFC names; a cursor is compared, never resolved (§5) | §10.2's NFC is a SHOULD |


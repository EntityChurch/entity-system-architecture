# PROPOSAL — `EXTENSION-HOST-FILESYSTEM`: the host's directories as roots the owner names, and the filesystem surface re-homed under `host/`

**Status:** DRAFT 1 — 2026-12-05. **Written by reference, on purpose.** The filesystem surface already exists and is
being built: `DOMAIN-LOCAL-FILES` v1.5 is landed and its v1.6 draft (`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-…`) is the
build target for file synchronization. This document does not restate that surface. It says where the same surface
lives when it is named for what it is, and the few rules that change because of where it lives. A host may build
against it; operation names and fields follow v1.6 and move only when v1.6 does.
**Target:** a new extension, `specs/extra-extensions/EXTENSION-HOST-FILESYSTEM.md` v0.1.
**Tier:** extra extensions — the host kind, *assumed-present* (`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.2).
**Proposes:** the extension; the namespace `host/filesystem/{root}/` (§3); no change to any landed specification.
**Configuration space:** adds three choices a peer makes — which roots exist and what each maps to, whether each is
read-only, and whether the peer issues grants over `host/filesystem/` to identities other than its owner's own peers
(§7). Entered in `docs/CONFIGURATION-SPACE.md` when the extension is folded.
**Rests on:** `DOMAIN-LOCAL-FILES` v1.5 in full, including §8.3's containment invariant · the v1.6 draft's R1–R8 and
§11a · core §5–§6 grants and their scope (the only authority) · core §1.4 (absolute paths; another peer's data is at that
peer's path) · `EXTENSION-CONTENT` (bytes by hash) · `EXTENSION-SUBSCRIPTION` (watching) · `GUIDE-PEER-CONCERNS-AND-NAMESPACES`
§4.1a (`host/` defined) · `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §5, §6.3 · `PROPOSAL-EXTENSION-BRIDGE-PROCESS-…`
Amendment 1 (the sibling host extension, whose consent rule this one shares).

---

## 1. What it reaches, and why a second document

**The technology is the filesystem of the host this peer runs on**: its directories, files and their bytes, reached
through whatever the operating system presents — a local disk, a network mount, a removable drive, a userspace
filesystem, or in a browser a directory the person picked.

**Why a successor rather than a rename.** The filesystem extension that ships, `DOMAIN-LOCAL-FILES`, keeps its state at
`local/files`. Its name asserts *locality*, which a network-mounted filesystem falsifies: the same interface reaches it
and it is not local. Implementations have shipped against `local/files`, so the correction is additive
(`GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.3): this extension is the same surface at a path named for *whose world* it is,
alongside the old one, and the old one is deprecated only once its consumers have somewhere to go.

**Why `host/`.** The host is the world beneath the protocol for this peer, as this peer reaches it
(`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a). The filesystem is the first thing a peer stands on. It is never published
and never travels, and access to it is its own danger class. All three are properties of the prefix, and a reviewer
reading a grant sees them in the path.

## 2. The ladder

| step | what it rests on |
|---|---|
| an extension operation | `DOMAIN-LOCAL-FILES`'s `read`, `write`, `list`, `delete`, `watch` — the operations exist; this places them |
| a composition a spec describes | a folder synchronized across a person's peers: the v1.6 draft §11a, where a mount is one of a folder's attachments |
| a missing binding | none new |
| a convention's record | the files convention's file record (the v1.6 draft binds it); unchanged |
| the host↔app contract | a host's file pane, and in a browser the directory picker; the host's choice |

## 3. Namespace: `host/filesystem/{root}/`

```
host/filesystem/{root}/            the root's directory entity
host/filesystem/{root}/{path…}     a file or directory beneath it
```

- **`{root}` is a name the peer's owner chose**, one path segment, lowercase. It names a root, never a peer and never a
  filesystem path: the filesystem path it maps to is configuration (§7), not visible in the tree.
- **The root is the whole of what is reachable.** There is no path under `host/filesystem/` that is not under a root,
  and nothing outside a root's directory can be reached through it (§4.1).
- **Types and the handler are named for the same prefix:** the handler binds at `host/filesystem`; the types are v1.5's
  with the prefix replaced (`host/filesystem/file`, `…/directory`, `…/directory/entry`, `…/deleted`,
  `…/write-request`, `…/watch-request`, `…/watcher-config`, `…/root-config`). A type name is a value in an entity's
  `type` field and is not a location (`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1); a root named `file` collides with
  nothing.
- **Root configuration** lives at `system/config/host/filesystem/{root}`, as v1.5's lives at
  `system/config/local/files/{name}`: exposing a root is an act of administering the peer, as installing a handler
  is. Its `prefix` field is gone, because the prefix is `host/filesystem/{root}/` by construction.

**Mapping from v1.5 and the v1.6 draft:** every `local/files/…` type, path and operation reads as the same name under
`host/filesystem/…`, with a root's configured `prefix` replaced by `host/filesystem/{root}/`. Nothing else in those
documents changes meaning.

## 4. What is different here

### 4.1 Nothing is ambient, and containment is inherited unchanged

- **[MUST] No root, no reach.** A peer with this extension installed and no root configured exposes nothing.
- **[MUST]** `DOMAIN-LOCAL-FILES` §8.3's containment invariant holds per root, word for word: the resolved absolute
  filesystem path is the root itself or beneath it at a path-component boundary, and symlink resolution cannot move it
  outside that set. Every defense listed there applies.

### 4.2 ⛔ A wildcard never reaches this extension

**[MUST]** Its operations are admitted only by a grant entry that names `host/filesystem/` (or a path beneath it)
literally. A wildcard handler, resource or operation scope — `*`, `/*/*` — does not admit them, and the extension
checks which entry authorized the request. **The reason is consent**, and it is the process extension's reason: a broad
grant issued before this extension was installed was issued by someone who could not have meant an authority that did
not exist yet. Without the rule, installing it widens every broad grant already issued into the host's disk.

*This is the one rule that differs from `local/files`*, where a wildcard grant does reach. It is why a successor is
not only a rename: a broad grant that reaches `local/files` today does not reach `host/filesystem/`.

### 4.3 Installing and granting are two acts, and neither is implied

A peer has no filesystem interface until its owner installs this extension and configures a root; nobody may use a root
until the owner grants it. **The protocol does not distinguish a caller on this machine from one across the network:
the grant is the only authority**, so a grant to a remote peer is the same act as a grant to a local one. Whether a peer
issues such grants beyond its owner's own peers is configuration (§7); the default is that it does not.

### 4.4 Locality is never asserted

A root may be a network mount or a removable drive. **A write acknowledges what the operating system reported for this
disk and nothing further** (the v1.6 draft's R7), a root that is unavailable is reported unavailable rather than empty
(the v1.6 draft §13a), and nothing in this extension's records claims the bytes are near.

### 4.5 One directory, one extension

**[MUST NOT]** A peer configures one filesystem directory as a root of both this extension and `local/files`. Both
write back what changes in the tree (v1.5 §5), and two reverse writers over one directory are each other's change
events: a loop that v1.5 §5.5's loop prevention, scoped to one extension, cannot see.

### 4.6 In a browser

A root is a directory the person handed over through the browser's picker, under a name they or the host chose, and
nothing else is reachable. The origin's own storage is not a root: it is where the peer keeps its own entities
(`GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1a, consequence 1).

## 5. The extension

`DOMAIN-LOCAL-FILES` §2–§8 and the v1.6 draft, read through §3's mapping, with §4's rules added. When v1.6 folds, this
document's fold writes them out in full under the new prefix, so the published specification stands alone; until then
the reference is the text.

## 6. The seven questions

| question | answer |
|---|---|
| **1. Authority assignment** | every operation runs for the caller whose capability admitted it, as the host account the peer runs as; the grant is an upper bound, never a promise (v1.6 R8) |
| **2. Capability translation** | protocol → host: a literal grant over a root or a path beneath it (§4.2). Host → protocol: **none**; file permissions never become a grant |
| **3. Namespace** | `host/filesystem/{root}/{path…}` (§3) |
| **4. Sync-state visibility** | as v1.6: a disk view it could not complete is reported, never an empty directory |
| **5. Cache invalidation** | as v1.5 §6: the watcher; a read indexes and does not copy (v1.6 R1) |
| **6. Hash-identity translation** | a file's bytes are content by our hash; a filesystem's inode or path is never the identity |
| **7. Idempotency on egress** | as v1.6 R6: a write may expect the content hash it replaces |

## 7. Modes and configuration

- **Roots:** each one's name, the filesystem path it maps to, and v1.5 §2.5's `read_only`, `exclude`, `include` and
  `publish_descriptors`.
- **Grants beyond the owner's peers:** whether the peer issues grants over `host/filesystem/` to identities other than
  its owner's own peers. Default: no.
- **Modes:** as `DOMAIN-LOCAL-FILES` — the filesystem reached for callers, and the tree written back to it.

## 8. Conformance — checks to come

Everything v1.5 and the v1.6 draft require, re-homed. And: `HFS-1` no configured root → every operation refused ·
`HFS-2` a wildcard grant (`*` handler, `/*/*` resource, `*` operation) does not admit `read` · `HFS-3` a grant over
`local/files/…` does not admit an operation under `host/filesystem/` · `HFS-4` §8.3's escapes, per root: `..`, a
parent symlink, a leaf symlink, a prefix-sharing sibling · `HFS-5` a root naming a peer id is refused as a root name ·
`HFS-6` a directory configured as a root of both this extension and `local/files` is refused.

## 9. Open — what building it has to tell us

1. **Root configuration's home.** `system/config/host/filesystem/{root}` follows v1.5. The alternative is a record
   beside the root under `host/`, which would keep everything about the host under one prefix.
2. **When `local/files` is deprecated** — once a consumer of each kind (a synchronizing host, a file pane) runs on this
   extension. *(Lean revised 2026-12-11: **cutover, not coexistence.**)* No installed base constrains this extension,
   so the change is written as the only design, with no migration window. Two rules here exist only to manage a
   window: §4.5 and `HFS-6`. While both prefixes are served, whether a wildcard grant reaches a directory depends on
   which prefix its root was configured under, and a reviewer reading the grant cannot tell. The cutover renames the
   prefix at every implementation and adds §4.2's rule; the operations and the v1.6 surface carry over unchanged.
   Removing §4.5 and `HFS-6` is this draft's next amendment, together with the sentence in
   `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.3 that prescribes a successor alongside the old name.
3. **Root names a convention reserves.** None today.

## 10. Not in this proposal

- **The person's files** — the application tier's `files/`, which a root may be attached to (the v1.6 draft §11a).
  They are the person's content; a root is the machine's directory.
- **Processes**, which are `EXTENSION-HOST-PROCESS`; **facts about the machine**, which are `host/platform/`.
- **Any change to `DOMAIN-LOCAL-FILES`.**

## 11. Review — the seven questions

1. **Rules added and removed.** A new extension, by reference. Added over the referenced surface: §4.2's literal-grant
   rule, §4.5's one-directory rule, root names as a closed segment. Nothing removed.
2. **Remove-one.** Without §4.2, installing it widens every broad grant into the host's disk. Without §4.5, two reverse
   writers loop on one directory.
3. **Derivation.** Every operation is v1.5's. The literal-grant rule is a constraint on the extension's own admission,
   the same one the process extension states; it changes no core rule.
4. **Defect first.** The shipped namespace asserts locality that a network mount falsifies, and a broad grant reaches
   the disk with nobody having meant it.
5. **The ledger.** Three new `MUST`s; none removed.
6. **A reduction verdict.** *Already covered by* `DOMAIN-LOCAL-FILES` for every operation — so this document carries
   none of its own.
7. **The band.** Correctness on the containment and consent rules (Band A); the rest is placement.

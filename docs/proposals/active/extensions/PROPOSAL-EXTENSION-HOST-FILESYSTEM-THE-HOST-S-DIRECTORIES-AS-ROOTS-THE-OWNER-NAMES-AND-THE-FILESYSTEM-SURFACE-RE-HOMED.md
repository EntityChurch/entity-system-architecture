# PROPOSAL — `EXTENSION-HOST-FILESYSTEM`: the host's directories as roots the owner names, and the filesystem surface re-homed under `host/`

**Status:** DRAFT 1 — 2026-12-05. ⭐ **Folded 2026-12-13 into `specs/extra-extensions/EXTENSION-HOST-FILESYSTEM.md` v0.1, at the owners' direction:** `DOMAIN-LOCAL-FILES` v1.6 copied and re-homed per §3, with §4.1–§4.4, §4.6, §12.1–§12.2, §13.1–§13.3 and the read-through draft's §11c (L-10) written in. **Removed at the fold, as §13.1 said:** §4.5, `HFS-3`, `HFS-6` (they managed a window of two prefixes, and there is none). **Not folded, still open here:** §9 items 1 and 3, §12.3 items 1–4 (DRAFT 2: the root record, the two views, subtree questions). **Decided at the fold:** a watcher's configuration sits at `system/config/host/filesystem/{root}/watcher`, beside its root's. **Amendment 5 — 2026-12-13 (§16):** the text 0.1 inherited from `DOMAIN-LOCAL-FILES` v1.5, reviewed section by section; the read-through draft's safety rules fold as 0.3. **Amendment 4 — 2026-12-13 (§15):** this extension's tree is `host/filesystem/`, and nothing places a root anywhere else (no `prefix`, no `folder`); a folder and a root are linked by keeping two prefixes the same under grants; what does that is open, and its cost under many file changes decides it. **Amendment 3 — 2026-12-13 (§14):** the grant is read as the core reads it (§4.2 withdrawn), and what roots never serve is a configured exclusion list (L-10 withdrawn); root names lose the peer-id clause; `watch` names its root; root configuration and watcher state are separate subtrees. **Amendment 2 — 2026-12-13 (§13):** ⛔ **`DOMAIN-LOCAL-FILES` is frozen; every filesystem rule lands here.** The drafts written against it retarget to this extension and fold here, never there. L-10 is this extension's rule, with three clarifications, and `exclude` is not access control. **Amendment 1 — 2026-12-13 (§12):** a whole disk is a root like any other; knowing what is on a disk (`list`) is not bringing it in; the peer's own state is outside every root (`HFS-7`); DRAFT 2's additions. **Written by reference, on purpose.** The filesystem surface already exists and is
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

## 12. Amendment 1 — 2026-12-13: a whole disk is a root like any other, knowing what is on a disk is not bringing it in, and the peer's own state is outside every root

*From the owners' review of the host track, relayed by the desktop host that will build it first. Their words: "It's
permission-based. If you don't want to give the permission, don't give it. The functionality existing does not mean
you hand it out to everyone."*

### 12.1 A root may be any directory, the filesystem root included

**Nothing in §4 limits where a root may map.** §4.1's *no root, no reach* says a peer exposes nothing it was not told
to expose. It does not say what the owner may expose. A root at `/` (or at a whole data disk) is one root the owner
names in one act, reached only by a grant naming it literally (§4.2), and installed and granted as two acts (§4.3).
An operation existing is not an operation granted. *A planning note had leaned against "a disk browser outside any
root", reading §4.1 as a limit on the owner. That reading is withdrawn. No text here ever stated it.*

**One bound applies to every root, however wide:** the peer's own state is never reached through it. That rule is
`DOMAIN-LOCAL-FILES` v1.6 draft §11c (L-10), carried here by §5 like the rest of that surface, and driven here as
`HFS-7`.

### 12.2 Knowing what is on a disk is not bringing it into the entity system

The owners want a disk they can **survey without ingesting**: what is there, how big, what kind, what changed. They
want to pull in only what they choose. The surface already draws that line, as three operations an owner grants
separately:

| act | operation | what it stores | grant |
|---|---|---|---|
| **know** | `list` (v1.5 §4.2; paged by v1.6 R4) | nothing. Names, kinds, sizes, change times, read from the directory | `list` alone is the survey grant |
| **index** | `read` (v1.6 R1) | a blob entity per file, from one hashing pass. No chunk is copied | `read` |
| **bring in** | a root with `retain_content` or `publish_namespace` (v1.6 §2.2, §3.4), or copying a file into the person's files (`APP-CONVENTION-FILES`) | the chunks | configuration, or a write the person makes |

**So a whole-disk survey is a root at `/` with `list` granted and nothing else.** No new operation is needed for the
survey itself.

### 12.3 Open for DRAFT 2 — what building it has to tell us

1. **Questions asked of a subtree**: total size, the largest entries, what changed since a time, entries of a kind.
   `list` answers one directory per call, so a survey of a disk is many calls. **Whether a host needs an operation for
   this, or a walk of `list` is enough, is measured by the first host that builds a disk view.** Nothing is designed
   ahead of that build.
2. **A root record that says what the root is**: available or not, size and free space, read-only, how many folders
   mount it. Read-only and beside the root. It rests on v1.6 §13a (*unavailable is not empty*) and `host/platform/`.
3. **Which folders a root backs, and how their syncing is going**: a view over the folders' own records (v1.6 §11a:
   a mount is one of a folder's attachments), with no new record, because the folder is the one home.
4. **Who can reach each root**: a view over the grants that name it.

Items 2–4 are taken for DRAFT 2 at the owners' direction. Item 1 waits for its build.

### 12.4 New check

- **`HFS-7`** L-10 per root: a root configured at a directory containing the peer's own state refuses a `read` of the
  key material and a `write` into the store (`403 path_traversal_rejected`), and its `list` omits the state. *Control:*
  a sibling of the state directory reads.

**Realization.** 12.1 rests on §4.1–§4.3. 12.2 rests on v1.5 §4.2 and v1.6 R1, R4, §2.2, §3.4. 12.4 rests on
v1.6 §11c. No operation and no field is added by this amendment.

## 13. Amendment 2 — 2026-12-13: `DOMAIN-LOCAL-FILES` is frozen, and every filesystem rule lands here

*At the owners' direction: the point of a successor is to stop working on the old extension.*

### 13.1 One extension takes filesystem work, and it is this one `[MUST]`

- **`DOMAIN-LOCAL-FILES` stays at its landed version and takes no further change.** It is not amended, re-versioned
  or clarified. A defect found in it is fixed here.
- **Every open draft written against it retargets to this extension and folds here:** the read-through draft
  (`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-…`, including §11a–§11c) and the root-administration draft
  (`PROPOSAL-WRITING-A-LOCAL-FILES-ROOT-IS-ADMINISTRATION-…`, LF-1 to LF-3). Their rules are unchanged. Only their
  target moves, from `DOMAIN-LOCAL-FILES` to `EXTENSION-HOST-FILESYSTEM` v0.1.
- **§9 item 2 is answered: a cutover, now.** An implementation builds the filesystem surface at `host/filesystem/` and
  builds nothing new at `local/files`. Rules it already built at `local/files` (L-10 among them) move with its code.
  §4.5 and `HFS-6` exist only for a window in which both prefixes are served, so they are removed at DRAFT 2.
- **What is new here, and was never in `DOMAIN-LOCAL-FILES`**: §12.1's whole-disk root, §12.2's survey, and §12.3's
  root record and views.

### 13.2 L-10 is this extension's rule, with three clarifications

L-10 (the read-through draft §11c, `HFS-7`) is unchanged in substance. Three readings, each taken by both builds, are
now text:

1. **A peer that cannot determine where its own state lives configures no root.** *"A root that could contain it"*
   is every root, because an unknown location could be inside any of them. The refusal is local configuration,
   reported to whoever configures the peer, and has no wire code. Assuming the default layout is wrong for any
   deployment that moved the state.
2. **"Any other peer the same host runs" means the peers this deployment runs and knows the state of.** A peer cannot
   know where another implementation keeps its state. Keeping that out is the owner's, by item 3.
3. **L-10 bounds a root by name.** A file whose bytes are the state's under another name, whether by a copy or a hard
   link, is not the state's path and is not refused by L-10. Keeping it out is the owner's. **Guidance:** an
   implementation offers whoever deploys the peer a setting that names further paths, and file or directory names, that no root
   serves. They are judged as L-10 judges the state, refused the same way, and the refusal names no reason. This is
   local configuration, not a root-config field. The host account the peer runs as is the layer beneath: what that
   account cannot read, no root serves.

### 13.3 `exclude` and `include` decide what is listed and watched, never what is refused

A root's `exclude` and `include` patterns filter listings and the watcher. They do not refuse an operation on a path a
caller names: a `read` of an excluded name is served. **An owner who wants a path kept out of every operation uses
13.2 item 3's setting.** *An `exclude: ["*.pem"]` written to protect a key leaves the key unlisted and still
readable.*

### 13.4 `HFS-7` runs on the wire

The harness starts a peer whose store is inside the root it serves, and probes the store's files as the state. Each
implementation keeps the key-material arm in its own tests, because a key file never sits in a test root. A `list`
answer with no `total` has nothing to check for L-10's `total` clause.

**Realization.** 13.1 rests on §1 and §9 here and `GUIDE-BRIDGE-EXTENSION-DEVELOPMENT` §6.3. 13.2 rests on the
read-through draft §11c and v1.5 §8.3. 13.3 rests on v1.5 §2.5 and §4.2. No operation and no field is added.

## 14. Amendment 3 — 2026-12-13: the grant is read as the core reads it, and what roots never serve is a configured list

*An audit of every authorization rule in this extension against the core. §4.2 (folded as §7.1), the folded root-name
rule and L-10 (§12.1, §13.2, folded as §8.4) each decided something a grant, or whoever configures the peer, already decides.
`PROPOSAL-A-GRANT-IS-READ-ONE-WAY-AND-NO-PATH-FAMILY-IS-REFUSED-REGARDLESS-OF-ITS-GRANT` had ruled this line for every
extension: what a principal may do at a path is what its grant says, read the one way the core reads every grant.*

### 14.1 §4.2 is withdrawn: this extension adds no admission rule `[MUST]`

**A request is admitted by the core's check of the capability it presents (core §5.2, `check_permission`), and the
handler applies the terms of the entry that authorized it.** Core §5.2 also says that any further decision a handler
makes from the caller's grants goes through `check_permission`, `check_grant_covers` or `check_path_permission`, *"never
by matching grant fields itself"*. §4.2 had the handler do exactly that, at every link of the chain, refusing entries the
core admits. **An extension that wants to change capability validation proposes a core amendment**
(`GUIDE-EXTENSION-DEVELOPMENT` §2).

§4.2's reason was that a broad grant issued before this extension was installed could not have meant it. **A grant means
what it says.** A grant that reaches further than its author meant is fixed in the grant: an `exclude`, a narrower
`include`, or a grant not issued (core §3.6). An implementation that refuses more than its grants allow does so as
local policy (core §5.10, Layer 2), never as a conformance requirement.

**What a grant writer needs to know here.** A grant of `system/tree` `put` under `host/filesystem/{root}/` writes that
root's directory, through the reverse write (§5). That is the designed path for sync (§7.4 of the specification), so a
grant over the tree under a root is a grant over the directory.

Withdrawn with it: §12.1's *"reached only by a grant naming it literally (§4.2)"*, the specification's §3.1 sentence
*"A wildcard grant never reaches it"*, and `HFS-2`. **§4.3's last sentence is withdrawn too:** which grants a peer
issues, and to whom, is the configuration of the peer (core §6.9a), not this extension's.

### 14.2 L-10 is withdrawn; what roots never serve is a configured exclusion list `[MUST]`

L-10 made the peer's own state unreachable through any root, with no setting able to turn it off, and refused every
root on a peer that could not locate its state. That decided what is for whoever configures the peer to decide. **The mechanism is right; forcing its
contents is not.** §13.2 item 3's setting becomes the rule:

- **An implementation offers whoever configures the peer an exclusion list:** paths, and file or directory names or
  patterns, that no root serves. Whoever configures the peer chooses its contents. It is local configuration, not a root-config field.
- **A path that resolves** (after §8.3's canonicalization, so a symlink does not evade it) **to a listed path or beneath
  it is refused by every operation exactly as a path outside the root is: `403 path_traversal_rejected`.** A listing
  omits it, a `total` does not count it, a watch never reports it, and the reverse write never writes it. The refusal
  does not name why: a distinct code would tell a caller where the listed thing is.
- **Guidance.** A root that contains the peer's own state (its key material, store and configuration) serves that
  state to every grant over the root: reading the key is acting as the peer, and writing the store is beneath the
  capability checks. Whoever configures a peer whose roots can contain it lists it. An implementation knows where its own state
  lives and may offer it as a ready entry. Other common entries are an SSH directory, credential files and `*.pem`.

`HFS-7` reads this section: with the peer's store listed, a `read` and a `write` into it are refused, a symlink inside
the root pointing at it is refused the same way, and a `list` of its parent omits it. *Control:* a sibling reads.

### 14.3 A root name is one lowercase path segment `[MUST]`

The clause *"that does not decode as a peer id"* is withdrawn. It gave no reason, and it refused ordinary names
(`home`, `music`, `backup` decode as base58). A root name sits at a fixed position, `host/filesystem/{root}/`, never in a
path's peer segment. `HFS-5` loses its peer-id arm.

### 14.4 `watch` names its root as its resource `[MUST]`

`watch` was judged at the bare `host/filesystem` with the root in its params, so the core could not scope it, and any
`watch` grant reached every root. **`watch`'s resource is `host/filesystem/{root}`**, resolved by §4.0 like every other
operation. `watch-request.root_name` is removed: the resource names the root.

### 14.5 Root configuration and watcher state are separate subtrees `[MUST]`

The watcher state sat beside the root's configuration, so the handler's own grant for writing it (core §5.4 has no
mid-path wildcard) also wrote every root's configuration, including which directory it maps. Separated, as
`DOMAIN-LOCAL-FILES` had them:

- **a root's configuration** at `system/config/host/filesystem/root/{root}`, written by whoever administers the peer;
- **a root's watcher state** at `system/config/host/filesystem/watch/{root}`, written by the handler.

The handler's `internal_scope` gains `system/tree` `get` on `system/config/host/filesystem/root/*` and `get`, `put` on
`system/config/host/filesystem/watch/*`.

### 14.6 A folder attaches a root by reference; a root is never configured at a folder's prefix

§12.3 item 3's direction, ruled; its details stay open for DRAFT 2. **A root stays at `host/filesystem/{root}/`** (§8.1's
one-segment lookup, and no two roots overlap). A folder that should hold a disk directory's entries names the root it
attaches, and **the entries meet through the tree: they are kept the same under both prefixes, in both directions, by
tree writes under grants that cover both.** An entry under two prefixes is two bindings to one blob (core §1.4: a tree
maps a path to a hash; `EXTENSION-CONTENT` deduplicates), so the cost is a binding per entry, not a copy of its bytes. Where
both prefixes are under `EXTENSION-REVISION` or `EXTENSION-HISTORY`, each records the entry's history, and DRAFT 2 weighs
that.

**Open for DRAFT 2:** which existing mechanism keeps the two prefixes the same (`EXTENSION-REVISION`, the data-exchange
draft `PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`, or a
convention over subscriptions), and where a person's folder keeps what `APP-CONVENTION-FILES` Am. 14 put beside a mounted
entry. Nothing new is designed here before those are read.

### 14.7 Checks

- **`HFS-2`, replaced:** a grant `{*, /*/*, *}` admits `read` under a configured root, and so does a literal entry its
  holder delegated under it.
- **`HFS-8`, new:** a grant whose `resources` is `host/filesystem/a` admits `watch` on root `a` and is refused on root
  `b` (`403 capability_denied`, by the core).

**Realization.** 14.1 rests on core §5.2 (`check_permission`; the authorizing entry), §3.6, §5.10 and
`GUIDE-EXTENSION-DEVELOPMENT` §2. 14.2 rests on §8.3 of the specification and the read-through draft §11c's codes. 14.3
rests on core §1.4. 14.4 rests on core §5.2 `effective_targets` and §4.0 of the specification. 14.5 rests on core §5.4. 14.6 rests on §8.1 here and core §1.4.
No core change.

## 15. Amendment 4 — 2026-12-13: this extension's tree is `host/filesystem/`, and nothing places a root anywhere else

*The filesystem and the person's files are two different extensions. Each takes its own changes in and out and does
not concern itself with the other, and linking them is a sync set up under the grants between them. Two alternatives were
proposed while this was open: a root-config field `folder` that places a root at a person's folder, `files/{id}/`; and
restoring `DOMAIN-LOCAL-FILES`' `prefix`, which places a root at any tree path. Both are declined.*

### 15.1 A root is at `host/filesystem/{root}/` and nowhere else `[MUST]`

- **A root's configuration has no field that places it at another path**: no `prefix`, no `folder`. §8.1's lookup is
  the whole of it.
- **The handler's own grants are what §3.1 declares**, over `host/filesystem/*`, the content store and its two
  configuration subtrees, **and nothing else**.

**Why.** A root placed at another path is written there by the handler: lazily on `read`, by the watcher, and by the
reverse write's subscription. The handler's grant is the ceiling on what it writes (core §6.8) and is declared in its
manifest (§3.1), before any root exists. So a root at a path chosen later needs a handler grant over every path one
might be placed at, which is the whole tree. And a handler that writes under `files/` is writing another extension's
records.

### 15.2 A folder and a root are linked by keeping two prefixes the same, under grants `[direction]`

§14.6 stands, and this is what it means. A disk directory is a root at `host/filesystem/{root}/`. A person's folder is
at `files/{id}/`. **To link them, a caller holding grants over both keeps the two prefixes the same through the tree.**
This extension does nothing new for it. A tree write under the root reaches the disk (§5), and a disk change reaches
the tree (§6), as for any caller.

**The bytes are stored once.** A file under both prefixes names one blob (core §1.4: a tree maps a path to a hash;
`EXTENSION-CONTENT` stores the bytes once). **The entries need not be the same entity**, and as landed they are not
(15.3, item 0, ruled: they are the same).

**Two directories linked to one folder are two roots,** each kept the same as the folder. Nothing overlaps, so the
question of which disk wins a reverse write does not arise.

### 15.3 Open for DRAFT 2: what keeps them the same, and the question that decides it

**0. What entity a root binds — RULED: the file-bundle entry `{content, ? executable: true}`** (with `link` and
`directory`). This is the read-through draft's L-1 as `APP-CONVENTION-FILES` A14-1 restated it. Disk observations
(`size`, mtime, mode bits, inode) stay in §10.2's stat cache, which is already a MUST. `host/filesystem/file` stays only
as the answer `read` and `write` return. The reverse write (§5.2) acts on a bound `app/file-bundle/file`. `executable` is
read by a fresh stat, and a write keeps a file's mode (`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE` §7). These fold as the
next version, with the read-through draft.

- **From first principles.** An entry carrying `path` or a disk's time makes identical files at two paths two entities,
  and makes a time-only change a tree write. A path-free entry does neither (core §1.4: a tree maps a path to a hash;
  `APP-CONVENTION-FILES` F-3: unchanged bytes are not a write). Under many file changes, that is the difference between
  writing what changed and writing what was touched.
- **What was built.** Two implementations already bind it at every file their bridge indexes, flag and links included.
  That is evidence it works, not that it is right; the first-principles argument is the ruling.
- **The tier.** The entry is a file format that a folder, a repository version, a build's output and an app's payload
  all use. Which document defines it is settled at that convention's fold. It is no reason to keep disk observations in
  the tree.

**So the root and the folder hold the same entries, and a link keeps bindings equal.** No translation is needed.

**The candidates, none yet read to a conclusion:**

1. `EXTENSION-REVISION` `pull`/`push` with `remote_prefix` (§4.4.6–4.4.9). Item 0 makes it possible. Its text does not say whether `remote` may be the peer itself, and an implementation's `pull` makes
   outbound calls to the remote.
2. A subscription on one prefix driving tree writes at the other, kept standing as a continuation.
3. `DATA-EXCHANGE` (`PROPOSAL-KEEPING-A-COPY-CURRENT-IS-ONE-MECHANISM-AND-THE-ABSENCE-IT-MUST-EXPLAIN-IS-WHAT-SHAPES-IT`).

**The question that decides between them is operational cost, and nobody has measured it.** The case to measure:
hundreds of file changes, files copied in and out, a `.git` directory inside a root. For that case, the measurement is
the entities written, the time taken, and what grows.

A search for a measurement found none. It covered `specs/`, `guides/`, `docs/proposals/` and `docs/research/` here,
and the `docs/` of two reference implementations, for *churn*, *benchmark* and *throughput* near *revision*. The
pre-split archive and the paper corpus were not searched.

**One thing to weigh, not a ruling.** Keeping B the same as A needs no version history. Versions and merges are needed
only where both sides change while apart.

**The link's design is asked of the implementations that have built disk-backed folder sync. Nothing is chosen before their design and the measurements are in.**

### 15.4 What this changes elsewhere

- **`APP-CONVENTION-FILES` F-7's mount row is withdrawn** (that proposal's Amendment 19). It defined a mount as a root
  whose tree prefix is the folder's.
- **go `A-13k-1` is declined, and `A-13k-3` is moot.** There is no folder-backed root to watch.
- **go `A-13k-2`, accepted as guidance for the next fold:** *a peer that gives every connection a `*` grant serves every
  root, read and write, to whoever connects.* It is the same kind of sentence as §7.1's tree-`put` sentence.

**Realization.** 15.1 rests on §3.1 and §8.1 here and core §6.8 (a handler's grant is the ceiling on what it writes).
15.2 rests on §5 and §6 here, core §1.4, and `EXTENSION-CONTENT`'s storage of bytes by hash. 15.3 names three existing
mechanisms and designs nothing. No core change.

## 16. Amendment 5 — 2026-12-13: the inherited text, reviewed section by section

*0.1 was folded by copying `DOMAIN-LOCAL-FILES` v1.5 and re-homing it. That carried over a bound record that a disk had
observed, a read that copies every file, a deletion on an unplugged drive, a sentence promising a write that never comes,
and no answer when the operating system refuses. Each was already corrected in a draft retargeted here,
`PROPOSAL-A-READ-DOES-NOT-COPY-THE-FILE-A-FOLDER-S-BYTES-ARE-READ-THROUGH-THE-FOLDER-AND-THE-DISK-CAN-REFUSE-WHAT-A-GRANT-ALLOWED`
("the read-through draft"). This amendment reviews every section against the core, `EXTENSION-CONTENT` and the person's
files, and says what folds now, what folds later and why, and what is dropped.*

### 16.1 The review

| § (0.2) | what it says | verdict | why |
|---|---|---|---|
| 1.1a | applications MUST layer REVISION for collaborative edits | **fix**: informative | an extension does not bind an application |
| 1.2 | identical bytes through any handler give identical chunks | **fix**: cite the reason | true because `EXTENSION-CONTENT` §3.6 makes every producer chunk FastCDC at 1 MiB |
| 2.1, 4.1, 4.3, 5.2, 6.2 | the tree binds `host/filesystem/file` with `path`, `size`, `modified_at` | **ruled, folds with the entry's definition** (§15.3 item 0) | the file-bundle entry is defined only in a draft. It lands when that draft's T1 passes (two implementations, one bundle name for one fixture), and this binding folds with it. Until then a path whose bytes did not change is not rebound (16.2 b), which removes the churn the disk's time caused |
| 2.2, 4.2 | `list` returns a whole directory, in no order | **fix**: pages in one order (read-through R4) | a `.git/objects` or `node_modules` directory does not fit one frame, and two peers paging must agree on page two |
| 4.1, 6.2 | a read and a watcher flush persist every chunk | **open, with the link** (read-through R1, §2.2 retention) | whether a root's bytes are copied into the store depends on how a folder linked to it serves bytes to other peers (§15.3). Until then, v1.5's copy stands: it is correct and costs storage |
| 3.1 | the handler's grant on the flat `system/content` namespace | **open, with the link** | `EXTENSION-CONTENT` §6.4.1 makes namespace scoping the multi-party default; the byte route is the same question |
| 4.3, 10.2 | atomic write is a SHOULD, and *"the non-atomic alternative is non-conformant for sync"* | **fix**: MUST | the text contradicted itself. A torn file is read by the watcher as content and synced to every peer |
| 4.3 | what a `200` means | **fix** (read-through R7) | a `write` acknowledges this peer's disk. A tree write is acknowledged by the tree, and the disk follows |
| 4.1–4.5, 5, 6 | nothing when the operating system refuses | **fix** (read-through R8) | a grant is an upper bound on a bridge. A refusal is `403 filesystem_refused`, never `404`, never silent |
| 4.5 | `watch` writes `"active"` unconditionally | **fix** (R8 item 6) | a watcher on a root it cannot enumerate reports an error, not a running empty folder |
| 5.3 | a reverse write missing bytes *"completes when subsequent chunk arrivals … the subscription fires again"* | **fix** (read-through L-8, L-9) | false: a chunk arriving is not a tree change, so nothing fires again. The write stays pending and runs when the bytes arrive |
| 5.3, 6.4 | a watcher deletion, and a reverse write refused, leave no record | **fix**: the disk-state record (read-through R7) | without it, an unplugged drive unbinds every file and sends the deletion to every replica, and a refused write is never replayed |
| 6.2 | *"4 MiB target chunks … ~256 chunks"* | **fix**: 1 MiB, ~1024 per GiB | `EXTENSION-CONTENT` §3.6 |
| 6.2, 4.1 | a re-index of unchanged bytes rebinds | **fix** (read-through L-2) | unchanged bytes are not a write: a reverse write's own disk write otherwise returns to the sender |
| 10.2 | NFC normalization is a SHOULD | **fix**: MUST, collisions kept apart (read-through L-4) | a root's entries are linked to folders on other platforms; two peers binding differently disagree on the first decomposed name |
| — | one malformed directory entry empties a listing | **fix** (read-through L-6) | a person cannot tell an empty listing from a failed one |
| 1.1 | symlinks out of scope | **folds with the entry's definition** | the file-bundle entry carries links, never followed |
| 3.2, 4.3 | no `expected_content` on a write | **open** (read-through R6) | an app's optimistic write; nothing depends on it yet |
| 4.4, 6.4 | *"the content store grows monotonically by design"* | **open**: B-560's track | `GUIDE-GC` §9 is owed here as for host/process |
| — | read-through L-5 (the sync road), L-7, L-7a (a mount's name, `.folder` at a mount's root) | **dropped** | each binds the bridge inside a person's folder, which §15.1 ends |
| 7, 8.3, 8.4, 9, 2.5–2.6, 3.3, 4.0 | the grant, containment, the exclusion list, configuration | **keep** | reviewed at 0.2 (§14) |

### 16.2 What folds as 0.3

The read-through draft's rules, as that draft states them, re-homed to `host/filesystem/`, with these review changes:

- **a. R4 (`list` pages).** `host/filesystem/list-request {cursor?, limit?}`; `total` and `cursor` on the directory. The
  order is unconditional, because NFC is now a MUST (c).
- **b. L-2 (unchanged bytes are not a write)** compares the new blob with the `content` of what is bound, whatever type
  is bound.
- **c. L-4 (names).** NFC is a MUST. Two disk names that normalize to one name, or that a case-insensitive disk cannot
  hold apart, are a collision. Neither file is overwritten on disk or unbound. The name is bound for the file indexed
  first, and the collision is recorded in the disk-state record and reported.
- **d. R7's disk-state record.** Its properties fold. Where it lives is the implementation's, because it is host-local
  state that never travels.
- **e. R8, items 1–7; L-3; L-6; L-8, L-9; R5; atomic write as a MUST.** As stated there.

### 16.3 Checks

- **`HFS-9`:** a root whose directory is absent, or becomes unreadable, unbinds nothing, and its watcher reports
  `error`. *Control:* a present, readable, empty root unbinds its files.
- **`HFS-10`:** a file bound before its bytes arrive is written to disk when they arrive, with no tree write in
  between.
- **`HFS-11`:** two implementations paging one directory of NFC names return the same pages.
- **`HFS-12`:** a file the process may not read answers `403 filesystem_refused`, never `404`, and the watcher does not
  bind it.
- **`HFS-13`:** a disk rewrite of a file with unchanged bytes writes nothing to the tree.

**Realization.** 16.2 rests on the read-through draft's R4, R5, R7, R8, L-2, L-3, L-4, L-6, L-8 and L-9, on
`EXTENSION-CONTENT` §3.6, and on core §3.3 (`io_error`). No core change.

# PROPOSAL — `EXTENSION-HOST-FILESYSTEM`: the host's directories as roots the owner names, and the filesystem surface re-homed under `host/`

**Status:** ⭐ **Amendments 13–15 folded 2026-12-22 as 0.8, carrying 0.7's content in the same edit** (A13-1 as A14-1 and A15-2 amend it: §8.4a, §2.5, §5.4, §9a.2; A14-2, A15-1, A15-3: §5.6, §5.7; A14-3: §6.2, §6.4; `HFS-25`…`HFS-28`), the condition met: each row red under its mutation at go and rust, read in both trees (§28). **Not folded:** A14-2's *Open, not ruled* (a found write landing under a present caller's authority); A14-1's *Old locations* bullet, which describes no obligation beyond A13-1's third; A13-3, recorded and not ruled. · ⭐ **Amendments 11–12 and A13-2's sentence folded 2026-12-21 as 0.6** (§6.4's A11-1 paragraph; §9a *Lifecycle and retention*; `HFS-23`, `HFS-24`), the condition met: each row red under its mutation at go and rust, read in both trees (§27). · **Amendment 15 (2026-12-21, §26): what a peer last saw on its disk survives a start (A15-1); a directory holding the reserved one is not empty (A15-2, with 0.7); a missed deletion is applied as a reverse delete (A15-3); with A14-2 as 0.8, on `HFS-26`'s start arm and `HFS-28`.** · **Amendment 14 (2026-12-21, §25): the reserved unit is `.entity/host-filesystem/`, holding `recovery/` (A14-1; folds with A13-1 as 0.7 on `HFS-25` at its new name); a lost tree event is reconciled from state and admitted for nobody (A14-2, `HFS-26`); a directory's event is not evidence for each file (A14-3, `HFS-27`); both fold as 0.8.** · **Amendment 13 (2026-12-20, §24): a root's own state lives in `.host-filesystem/`, which no host serves at any depth (A13-1, folds as 0.7 on `HFS-25`); an unconfigured root answers `404` from its removal (A13-2, a reading, rides 0.6); candidate 1 measured, and the road it lacks (A13-3).** · **Amendment 12 (2026-12-20, §23): what a peer may collect (`GUIDE-GC` §9); unconfiguring a root unbinds nothing; folds with Amendment 11 as 0.6, which now waits on `HFS-23` and `HFS-24`.** · **Amendment 11 (2026-12-16, §22): an absence is evidence only against what this peer saw on its own disk; folds as 0.6.** · ⭐ **Amendment 10 folded 2026-12-15 as 0.5** (§21: A10-1…A10-5; `HFS-21`, `HFS-22`; `HFS-8` and `HFS-9` corrected), its condition met by A10-4 built at two kernels. **The proposal stays in `active/`** for what is still open here: §9 items 1 and 3, §12.3, §15.3 and §18.4 (DRAFT 2: the root record, the two views, folder sync). DRAFT 1 — 2026-12-05. ⭐ **Folded 2026-12-13 into `specs/extra-extensions/EXTENSION-HOST-FILESYSTEM.md` v0.1, at the owners' direction:** `DOMAIN-LOCAL-FILES` v1.6 copied and re-homed per §3, with §4.1–§4.4, §4.6, §12.1–§12.2, §13.1–§13.3 and the read-through draft's §11c (L-10) written in. **Removed at the fold, as §13.1 said:** §4.5, `HFS-3`, `HFS-6` (they managed a window of two prefixes, and there is none). **Not folded, still open here:** §9 items 1 and 3, §12.3 items 1–4 (DRAFT 2: the root record, the two views, subtree questions). **Decided at the fold:** a watcher's configuration sits at `system/config/host/filesystem/{root}/watcher`, beside its root's. ⭐ **Amendments 6–9 folded 2026-12-14 as 0.4**, fast-tracked at the owners' direction because §6.4 deleted data (§17.1, §18.1–§18.3, §18.5, §19, §20; `watch` on a changed root answers `409 conflict`, §20.3). **Not folded:** §18.4, a direction for DRAFT 2's folder-sync design. **Amendment 9 — 2026-12-14 (§20):** a re-hold of the same set, the same paths bound to the same entities, keeps its `hold`. **Amendment 8 — 2026-12-14 (§19):** a hold is released by naming the hold, not its count; a deleted entity this peer cannot read or compare keeps the file. ⛔ **Amendment 7 — 2026-12-14 (§18): §6.4's premise is false and it deletes data.** A mount point with nothing mounted is present and empty, not absent. An enumeration counts only for the root identity it was taken from; a mass unbind waits for the owner; a reverse delete moves to a trash and only when the disk holds what the tree deleted; deletion travels only as an explicit version. **Amendment 6 — 2026-12-14 (§17):** a rescan after lost events also unbinds what is gone, once it completes (§6.4's evidence). **Amendment 5 — 2026-12-13 (§16):** the text 0.1 inherited from `DOMAIN-LOCAL-FILES` v1.5, reviewed section by section; the read-through draft's safety rules fold as 0.3. **Amendment 4 — 2026-12-13 (§15):** this extension's tree is `host/filesystem/`, and nothing places a root anywhere else (no `prefix`, no `folder`); a folder and a root are linked by keeping two prefixes the same under grants; what does that is open, and its cost under many file changes decides it. **Amendment 3 — 2026-12-13 (§14):** the grant is read as the core reads it (§4.2 withdrawn), and what roots never serve is a configured exclusion list (L-10 withdrawn); root names lose the peer-id clause; `watch` names its root; root configuration and watcher state are separate subtrees. **Amendment 2 — 2026-12-13 (§13):** ⛔ **`DOMAIN-LOCAL-FILES` is frozen; every filesystem rule lands here.** The drafts written against it retarget to this extension and fold here, never there. L-10 is this extension's rule, with three clarifications, and `exclude` is not access control. **Amendment 1 — 2026-12-13 (§12):** a whole disk is a root like any other; knowing what is on a disk (`list`) is not bringing it in; the peer's own state is outside every root (`HFS-7`); DRAFT 2's additions. **Written by reference, on purpose.** The filesystem surface already exists and is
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

## 17. Amendment 6 — 2026-12-14: a rescan after lost events also unbinds what is gone

**Found by building.** §10.2's overflow recovery seeds *Updated* events only, so a file deleted while events were lost
stays bound after the rescan. The rescan's own purpose, as §10.2 states it, is that the watcher's model does not
desynchronize from the disk, and it cannot meet that for deletions.

### 17.1 The rescan reconciles both ways `[MUST]`

§10.2's rescan is an enumeration of the root. **When it completes, it is §6.4's positive evidence**: a file bound under
the root and absent from the enumeration is unbound, as a deletion event would unbind it. **A rescan that does not
complete unbinds nothing** (§6.4: every error during a walk ends it with the watcher in `"error"`), and an absent or
unreadable root is not an empty one.

### 17.2 Check

- **`HFS-14`:** events are dropped (an overflow forced) while a bound file is deleted; after the rescan the file is
  unbound. Control: the root made unreadable during the rescan; nothing is unbound.

**Realization.** 17.1 rests on §6.4 and §10.2 of `EXTENSION-HOST-FILESYSTEM` 0.3. No core change.


## 18. Amendment 7 — 2026-12-14: an enumeration is evidence only of the root it was taken from, a mass unbind waits for the owner, and a deletion from elsewhere never unlinks

*§6.4's premise is false. It says an unmounted network share makes a root absent. On Linux a mount point with nothing
mounted on it is an empty directory on the parent filesystem: present, readable and empty, which §6.4 then calls
positive evidence. Every file under the root is unbound, and §5.4's reverse delete unlinks each one on every replica's
disk, with nothing kept. A share that is down at boot, a drive mounted late, or a directory renamed away and created
again empty does the same. Amendment 6's rescan is a second road to it, mid-session. Found in review by an
implementation. The remedies are ones sync products already rely on: Syncthing's folder marker and trash, and the
mass-deletion confirmation of Dropbox and OneDrive.*

### 18.1 An enumeration is evidence only of the root it was taken from `[MUST]` — §6.4

- **When a root is configured, the handler records its identity** in the disk-state record (§5.6, local, never
  travels): a value that is the same after the same filesystem is mounted again and differs for any other directory.
  *Informative:* on Linux, `statfs`'s `f_fsid` with the root directory's inode number; on Windows, the volume serial
  number with the directory's file ID; on macOS, `f_fsid` with the inode number. Where the platform gives no stable
  identity, the handler MAY write a marker file at the root and read it back.
- **Before any enumeration counts toward an unbind** (at startup, a rescan under Amendment 6, an empty root), **the
  identity is read again.** A different identity unbinds nothing and binds nothing, and the watcher reports `"error"`
  with `error_message: "root_identity_changed"` until the owner writes the root's configuration (§2.5) again, which
  records the identity anew.
- **§6.4's third and fourth sentences** read: *"An unplugged drive and a directory renamed away make it absent. A mount
  point with nothing mounted on it, or a directory created at the old name, leaves it present, readable and empty, and
  only its identity tells it apart (Amendment 7). A root of the recorded identity that is present, readable and empty
  is positive evidence, and its unbinds are held as §18.2 says."*

### 18.2 A mass unbind waits for the owner `[MUST]`

- **An enumeration that would unbind every bound file of a root that has any, or more than `max_unbind_fraction` of
  them, unbinds nothing.** The watcher reports `status: "held"` and `held_unbinds`, the count.
- **The owner releases it** by writing the watcher configuration with `confirm_unbinds` equal to `held_unbinds`. The
  handler then applies the held unbinds if the root's identity is unchanged, and reports `"active"`. A
  `confirm_unbinds` of any other count releases nothing: it confirmed a different hold.
- **Deletions the watcher observed one at a time** (events, §6.2) are not held. Each is its own evidence.
- **§2.6's watcher configuration** gains: `status` value `"held"`; `held_unbinds: uint`, optional, written by the
  handler; `max_unbind_fraction`, optional, a fraction in (0, 1], default one half, written by the owner;
  `confirm_unbinds: uint`, optional, written by the owner.

### 18.3 A deletion that arrives from elsewhere never unlinks `[MUST]` — §5.4

- **§5.4's reverse delete moves the file to a trash this peer keeps for the root**, never unlinks it. The trash is the
  peer's own state, which no root serves (spec §8.4's exclusion list), its retention is bounded and the owner's to configure, and where it is
  and how a file is restored from it are the host's. A deletion is the one reverse write the tree cannot rebuild: the
  file's bytes may be held nowhere else.
- **It moves the file only when the disk holds what the tree deleted.** A removed event carries `previous_hash`
  (`EXTENSION-SUBSCRIPTION` §2): the file entity the tree held there. The handler compares the disk file with that
  entity's `content` as §5.3's loop prevention compares, under the entity's own chunking. **A disk file that differs
  is a local change that raced the deletion:** it is left in place, surfaced as a conflict on that path (§5.6's last
  bullet), and the watcher binds it again.

### 18.4 For the folder-sync design (§15.3): absence is never a deletion `[direction]`

**A deletion travels only as an explicit version that removes the path, authored by the peer that observed it.** A
peer that is unreachable, a listing that lacks a path, or a replica that was offline for a week is never read as a
deletion; replicas merge by versions, never by comparing what each sees now. §15.3's open question is answered inside
this constraint.

### 18.5 Amendment 6 under this amendment

17.1 stands, under 18.1 and 18.2: a completed rescan of a root of the recorded identity unbinds what is gone, and a
rescan that would unbind more than `max_unbind_fraction` is held. **A walk that fails anywhere unbinds nothing**,
including what it enumerated before the failure (17.1's second sentence, restated because an implementation that
discards a walk's error reads a half-finished walk as a complete one).

### 18.6 Checks

- **`HFS-15`:** the root's directory is renamed away and an empty one created at its path: startup and a rescan unbind
  nothing, and the watcher reports `"error"`, `root_identity_changed`. Control: the original renamed back resumes with
  nothing unbound. *Manual form:* a real mount point with nothing mounted on it; needs privilege on the test host.
- **`HFS-16`:** a rescan that would unbind every file of a non-empty root unbinds nothing and reports `"held"` with the
  count. Control: `confirm_unbinds` equal to the count, and they are unbound; a different count, and nothing is.
- **`HFS-17`:** a rescan whose walk fails partway unbinds nothing.
- **`HFS-18`:** a tree unbind arriving at a root removes the file from its path and keeps its bytes in the root's
  trash. Control: a disk file changed since it was bound is left in place and reported as a conflict.
- **`HFS-14`** (Amendment 6) is built under 18.1, 18.2 and 18.5.

**Realization.** 18.1 rests on §2.5, §5.6, §6.4 here and the operating system's filesystem identity. 18.2 rests on
§2.6 and §6.2. 18.3 rests on §5.3, §5.4, §5.6, §8.4 here and `EXTENSION-SUBSCRIPTION` §2's `previous_hash`. 18.4
constrains §15.3. No core change; no new operation: the owner acts by writing configuration it already writes.

## 19. Amendment 8 — 2026-12-14: a hold is released by naming it, and a deletion that cannot be compared keeps the file

*Both found by an implementation building Amendment 7.*

### 19.1 The owner releases a hold by naming it `[MUST]` — replaces 18.2's second and fourth bullets

18.2 released a hold when the owner wrote `confirm_unbinds` equal to `held_unbinds`. **A count is not a
confirmation.** The value stays in the configuration, so a later hold of the same size is released before anyone sees
it: a root of 40 files emptied twice a month apart, or a rescan that holds a different five files between the owner
reading `held_unbinds: 5` and writing the confirmation.

- **Each hold has its own identifier.** When the handler holds an enumeration it writes `hold`, a value it has never
  written for this watcher before, with `held_unbinds`. *Informative:* a random value, or a digest of the held set
  with a counter.
- **The owner releases it** by writing `confirm_hold` equal to that `hold`. The handler applies the held unbinds if the
  root's identity is unchanged and the hold is still the current one, then **clears `confirm_hold`**, removes `hold`
  and `held_unbinds`, and reports `"active"`. A `confirm_hold` naming any other value releases nothing.
- **A new hold replaces the old one** and clears `confirm_hold`. A confirmation is never carried to a hold it did not
  name.
- **`held_unbinds` stays**, as what a person is shown. It is not what they sign.
- **§2.6's watcher configuration** gains `hold: tstr`, optional, written by the handler, and `confirm_hold: tstr`,
  optional, written by the owner. `confirm_unbinds` is withdrawn.

### 19.2 A deletion this peer cannot compare keeps the file `[MUST]` — 18.3's second bullet

18.3 moves a file to the trash only when the disk holds what the tree deleted, compared with the entity at the event's
`previous_hash`. **When that comparison cannot be made, the file stays where it is**, exactly as when it differs: the
event carries no `previous_hash`, this peer does not hold that entity, or it cannot read the entity's content. It is
surfaced as a conflict on that path (§5.6's last bullet), and the watcher binds it again. A deletion is the one reverse
write the tree cannot rebuild, so a comparison that does not happen is never read as a match.

### 19.3 Checks

- **`HFS-16`** is restated: a held rescan reports `"held"`, `held_unbinds` and a `hold`. Control: `confirm_hold`
  equal to it, and they are unbound and `confirm_hold` is cleared. A `confirm_hold` naming an earlier hold releases
  nothing. **A second hold of the same count after a first was confirmed is not released** without a new
  confirmation.
- **`HFS-19`:** a tree unbind arrives whose `previous_hash` names an entity this peer does not hold: the file stays and
  is reported as a conflict. The same with the entity held and its content unreadable.

**Realization.** 19.1 rests on §2.6 and 18.1–18.2 here. 19.2 rests on 18.3, §5.6 here and `EXTENSION-SUBSCRIPTION`
§2's `previous_hash`. No new operation or mechanism; the owner acts by writing configuration it already writes.

## 20. Amendment 9 — 2026-12-14: a re-hold of the same set keeps its hold

*Found by an implementation building Amendment 8.*

### 20.1 The same set is the same hold `[MUST]` — 19.1's first and third bullets

19.1 has every holding enumeration write a `hold` the handler has never written before. A root that stays empty is
held again by every rescan and at every start, and each re-hold replaces `hold` and clears `confirm_hold`. An owner
who reads `hold` and then writes `confirm_hold` can lose that race every time, and the hold is never released.

- **An enumeration that would hold exactly the set the current hold holds keeps the current `hold`**, and keeps
  `confirm_hold` if one was written. **The same set** is the same paths, each still bound to the same entity. A
  different set of paths, or one of them bound to a different entity since the hold was written, is a new hold: it
  gets a new `hold` and clears `confirm_hold`, as 19.1 says.
- **A confirmation still releases only what it named.** The owner confirmed a set of paths, each bound to a particular
  entity. Keeping the identifier only while both are unchanged means a confirmation never releases an unbind of
  something the owner was not shown.
- 19.1's *"a value it has never written for this watcher before"* reads *"a value it has never written for this
  watcher before, unless the set is the one the current hold holds (Amendment 9)"*.

### 20.2 Check

- **`HFS-20`:** a root held under a `hold`, then rescanned with nothing changed: the same `hold`, and a `confirm_hold`
  written between the two rescans releases the unbinds. Control: one of the held files' tree entry rebound to another
  entity between the rescans → a new `hold`, `confirm_hold` cleared, nothing unbound.

### 20.3 `watch` on a root whose identity changed answers `409 conflict` `[MUST]`

18.1 says the watcher reports `root_identity_changed` and names no answer for a `watch` that starts it. `action:
"start"` on such a root writes the watcher's `"error"` and answers `409 conflict` (core §3.3's default code at 409),
naming `root_identity_changed` in the message. The request was well formed and the caller authorized; the root's state
refuses it until the owner writes its configuration again.

**Realization.** 20.1 rests on 19.1 here and the bindings §6.4's enumeration compares. 20.3 rests on core §3.3 and
18.1. No new operation or field.

## 21. Amendment 10 — 2026-12-15: §8.5a's two codes, the order a collision is decided in, and who signals a pending write

**From two kernels' builds of 0.4.** Both built §8.5a, and both came back with the same two readings on the codes.
One reported five readings of its own. Each item states what the builds found. Folds as `EXTENSION-HOST-FILESYSTEM`
0.5 when A10-4, as corrected, is built at two kernels.

### A10-1 A path that is not NFC is `400 malformed_resource`; a name the disk cannot hold apart is `409 conflict` `[MUST]` (§8.5a, §4.0)

- **A request naming a path that is not NFC is `400 malformed_resource`**, on `read`, `write`, `list`, `delete` and
  `get-request`. No name is bound in that form, and answering it would serve a disk entry under a second name (a lazy
  populate on `read` would bind it). It is a request-shape fault, which is how §3 uses `malformed_resource`. The
  handler never normalizes the caller's path itself: the answer would then name a path the caller did not send.
- **A request the disk cannot hold apart from another entry is `409 conflict`, never `404`.** §4.0 reserves `404` for
  the operating system saying the file does not exist, and here it says the opposite. `409 conflict` is the code a
  disk-state conflict already uses.

*Rows.* **`HFS-21`** a `read` naming a decomposed form of a bound NFC name: `400 malformed_resource`, and nothing is
bound under the decomposed form. **`HFS-22`** a planted collision (two disk names, one NFC form): a `write` to the
unbound one is `409 conflict` (local evidence per implementation, as §8.3's containment rows are).

### A10-2 *"The file indexed first"* is the first in bytes order of the disk names `[MUST]` (§8.5a)

One walk can meet both names of a collision, and §8.5a gave no order. **A directory's entries are indexed in the bytes
order of their disk names**, and across restarts the disk-state record's collision entry decides (§5.6), never a new
walk's order. Both kernels already walk this way.

### A10-3 `HFS-9`'s control is evidence, and evidence of every file is held `[Correction]` (§10)

`HFS-9`'s control read *"a present, readable, empty root unbinds its files"*. Amendment 7 holds every all-files
unbind until the owner names the hold (§6.4). **The control reads: *a present, readable, empty root is positive
evidence; its unbinds are held (§6.4).*** No behaviour changes.

### A10-4 The signal fires at admission, whoever stored the bytes; the kernel need not fetch; and a restored pending entry guards its path `[MUST]` (§5.3, §5.6)

⛔ **Corrected the same day.** As first written, this item said a recorded pending write runs after a restart because a
reverse write runs under the handler's grant (§9), so the record held the whole write. **That read §9 without
`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` Amendment 4**, under which a reverse
write's blob must be admitted **for its writer**: held is not admitted. The writer's admission is the request's own and
is not persisted. Persisting it would arm standing authority from a record, which is the shape that amendment's §20
forbids. Both builds read it the second way, and they were right.

- **The signal fires once the file's chunks are admitted for its writer, not only held.** Under binding-admission
  Am. 4 a held hash needs a binding at `system/content/{hex}` the writer may `get`, and an ingest binds after it
  stores. A signal at *held* runs the write one step early, finds it unadmitted, and nothing fires again. The signal is
  local, an event and never a poll: the content store's put and a binding at `system/content/{hex}` are each one.
- **The signal binds whoever stores the bytes.** The kernel need not fetch. A kernel with no fetcher wakes on the store
  and the binding; the handler MAY fetch missing chunks under its own grant (§9's *content store fetch* row).
- **A pending entry restored after a restart guards its path, and its write lands when the path is written again.**
  The record (path, the entity hash the tree holds, what the disk held) keeps the watcher off the path (§5.6). The
  write is not admitted for anyone after the restart, so it fails closed.
- **A write whose bytes are held but never readable by its writer is pending too**, until the tree path changes. The
  tree keeps the binding and the disk keeps its file. **It never covers a write the disk already holds**: when the disk
  holds the entity at the path (this peer saw it there, or the disk's bytes are its blob at this peer's chunking),
  nothing is written and nothing is pending. A peer's own writes come back to the reverse write with no principal, and
  without this they would be frozen as pending.

### A10-5 `HFS-8` on a peer without `watch` asserts §10.1's answer `[Correction]` (§10)

Added at the fold, from a third kernel's full run (py `-15-a`, P-15a-2). §10.1 makes `watch` MUST-iff-declared: a peer
with no watcher omits it from its manifest and is conformant. `HFS-8` expected `200` from `watch` and scored that peer
F. **For a peer whose manifest omits `watch`, `HFS-8` asserts that `watch` answers `501 unsupported_operation`**
(§10.1), and it passes. It is never scored F for the omission, and it is never a skip. No behaviour changes.

### Readings recorded, nothing changed

- §6.4's *"a rescan reconciles both ways"* after a restart: a file deleted while the peer was down is not unbound by
  the first rescan after it, as already ruled conformant. The cost is known.
- §5.4's trash location is the host's, as §5.4 says.

**Realization.** Rests on §3, §4.0, §5.3, §5.6, §6.4, §8.5a and §9 as 0.4 states them. No new operation, field or code;
two codes already in §3's set are named for two conditions.

## 22. Amendment 11 — 2026-12-16: an absence is evidence only against what this peer saw on its own disk

**From a third kernel's build of 0.5's watcher** (py `-16-a`, P-16a-1, SA-PY-183). Folds as `EXTENSION-HOST-FILESYSTEM`
0.6 when `HFS-23` runs red under its mutation at two kernels.

### A11-1 An enumeration unbinds only an entity this peer saw at that path on its disk `[MUST]` (§6.4)

§6.4 takes an enumeration as positive evidence and says a completed rescan *"unbinds a file bound under the root and
absent from the enumeration."* **Bound-and-absent is not deleted when the entity never reached this disk.** A
read-only root never writes a delivery (§5.2 returns first). A reverse write can still be in flight. §5.6's pending
exception covers neither. Read literally, a read-only root's rescan unbinds every delivery bound under it, and the
deletion goes to every replica: §6.4's own failure, reached through a different door.

**From first principles:** a file missing from a disk is evidence that it left the disk. That needs it to have been
there. What this peer never wrote to the disk and never read from it has no evidence either way.

**Added to §6.4, after *"positive evidence that the file is gone"*:** *"An absence is evidence only against the entity
this peer saw on its own disk at that path: one it read there or wrote there. An entity bound at a path under the root
that never reached this disk is not unbound by an enumeration, and is not counted toward a hold."*

Both kernels that built the watcher already guard this (go's `goneFromDisk`; py's disk-seen record). The text now
says what they built.

*Row.* **`HFS-23`** a read-only root holding one file; a second file is bound under it by a delivery; a rescan runs:
the delivery stays bound, nothing is held, and the first file is still unbound if removed from the disk. Red under
*every bound path absent from the enumeration is unbound*.

**Realization.** Rests on §5.2, §5.6 and §6.4 as 0.5 states them, and on the disk-state record (§5.6) as where *this
peer saw it* is kept. No new operation, field or code.

## 23. Amendment 12 — 2026-12-20: what a peer may collect (`GUIDE-GC` §9), and unconfiguring a root unbinds nothing

**From** the GC sweep (backlog B-560, A-13m-3): *nothing says what happens to a root's projection when the root is no
longer configured.* Folds as `EXTENSION-HOST-FILESYSTEM` 0.6, with Amendment 11, as a new §9a *Lifecycle and
retention* placed before §10. The fold condition becomes: **`HFS-23` and `HFS-24` each run red under their mutation at
two kernels.**

### A12-1 Unconfiguring a root unbinds nothing `[MUST NOT]`

**From first principles.** An unbind under a root is a deletion: §5.4 carries it to the disk at every replica whose
root is configured, and a sync carries it to every peer that shares the prefix. A root's configuration is removed for
reasons that say nothing about the files (the owner moves the directory, narrows a grant, retires a disk). Reading the
removal as *every file is gone* is §6.4's failure, an absence taken as evidence, reached through the configuration
instead of the disk.

**[MUST NOT]** The handler unbinds an entity under `host/filesystem/{root}/` because the root's configuration was
removed. The projection stays bound, and with no configured root, nothing under it reaches the disk (§8.1). Removing
it is the owner's tree removal, a deletion like any other, carried wherever the prefix is shared.

Its watcher brings nothing in either way: no path under a root that is not configured reaches anything (§8.1).

*Row.* **`HFS-24`** a root holding one file that was read; its configuration is removed: the file entity is still bound
at its tree path, no tree-change event removes it, and every handler operation under the root answers `404
root_mapping_not_found`. Red under *the projection is unbound when its root is removed*.

### A12-2 The declaration (`GUIDE-GC` §9) — becomes §9a

- **Entities.** The file entity (§2.1), bound at `host/filesystem/{root}/{path}`, and the blob and chunks its `content`
  names. A descriptor `read` publishes (§2.5 `publish_descriptors`) is `EXTENSION-CONTENT`'s, about the blob. The
  root and watcher configurations (§2.5, §2.6). The disk-state record (§5.6) and the trash (§5.4) are the peer's own
  state, outside the tree. `list`, `write` and `delete` answer `directory`, `file` and `deleted` entities and store
  none of them.
- **Roots and reachability.** A bound file entity is a root (`GUIDE-GC` §2), and its blob and chunks are reachable from
  it. **A file entity is never collected while bound**: unbinding it is a deletion (A12-1), never housekeeping. When a
  file changes, the blob it named before is referenced by nothing here, and is ordinary unreferenced content unless
  `EXTENSION-REVISION` retains a version that names it (`GUIDE-GC` §3.4).
- **Functional state.** The bound projection; a root's configuration and its watcher's while the root is configured;
  the disk-state record while its root is configured (§5.6: a full record never evicts).
- **Historical.** The trash. Its retention is bounded and the owner's to configure (§5.4); a file removed from it is
  gone from this peer.
- **After a root is unconfigured.** The projection stays (A12-1). The disk-state record is the host's to keep or drop.
  A host that drops it and later configures the same root again unbinds nothing on the first enumeration, because no
  entity is recorded as seen on the disk (Amendment 11, A11-1).
- **Retention knobs.** None in this extension. The trash's bound is the host's (§5.4).
- **Cross-peer.** A shared prefix's projection is a replica's like any other: a peer that removes it removes it for
  every peer the prefix is shared with. A peer that wants only its own copy gone stops sharing the prefix first.
  Blobs other peers fetched are theirs.
- **Cross-extension.** `EXTENSION-CONTENT` (the blob; a descriptor is its sidecar, `GUIDE-GC` §3.7),
  `EXTENSION-REVISION` (versions of the prefix retain earlier file entities by its own rules), and
  `EXTENSION-SUBSCRIPTION` (the reverse-write subscription is runtime state, `GUIDE-GC` §3.6).
- **Conformance impact.** `HFS-24`. Everything else is local.
- **Signatures kept after the request.** None.

**Realization.** A12-1 rests on §5.4, §6.4 and §8.1 as 0.5 states them, A11-1, and core tree `put` (an unbind is a
change every subscriber and sync sees). A12-2 rests on §2, §5.4, §5.6, `GUIDE-GC` §2, §3.4, §3.6, §3.7 and §9. **One
prohibition and one section; no operation, field or code.**

## 24. Amendment 13 — 2026-12-20: one reserved directory holds a root's own state, at every depth, for every host; a removal takes effect when it is made; and what candidate 1 was measured to take

**From** two kernels serving real directories, each kept the same by `pull` (§15.3's candidate 1). The harness and the
seven legs are one implementation's. The finding in A13-1 is in the text, not in either build.

### A13-1 A root's own state lives in `.host-filesystem/`, and no host serves that name at any depth `[MUST]` (§5.4, §2.5, §8.4)

**The defect.** §5.4 leaves *where* the trash is to the host, and §2.5 lets a handler write an identity marker file
at the root under a name it chooses. Two kernels put the trash in the root under two different names, and each kept
only its own off the root. When one directory is served first by one host and then by another, as when a person
changes apps, each host binds the other's trash as ordinary files. A sync then carries every deleted file to every
replica as a live one. A marker file under a name of the host's own choosing is carried the same way, and to a second
host it is just a file. **A host can exclude only a name it knows, so a location each host chooses cannot be excluded
by any other host.**

**From first principles.** What a trash and a marker must never be is a file of the root. That invariant has to hold
for every host that may ever serve the directory, and a host cannot know which hosts came before it or which roots they
configured. A host that serves `/x` cannot know that another once served `/x/y`. So the location is one name, fixed by
this specification, and refused at any depth. The trash stays inside the root's directory because it is moved into, and
a move within one filesystem is a rename. That is why both kernels chose an in-root trash, and it is kept.

- **`[MUST]`** A handler keeps the state it holds per root on the disk, and nothing else, in a directory named
  **`.host-filesystem`** directly under the root's `filesystem_root`. The trash (§5.4) is **`.host-filesystem/trash/`**.
  An identity marker, where §2.5 permits one, is **`.host-filesystem/identity`**. What each holds, how it is laid out,
  and how a file is restored stay the host's (§5.4).
- **`[MUST]`** **A path any segment of which is `.host-filesystem`**, under any root and at any depth, **is treated as
  being on the exclusion list (§8.4)**, whether or not this handler wrote it and whether or not that segment sits at
  this root's top. Every operation refuses it `403 path_traversal_rejected`. A listing omits it and a `total` does not
  count it. The watcher neither binds nor reports it. The reverse write writes nothing to it.
- **`[MUST]`** A trash or marker that a handler finds and did not write is left alone. It is neither served nor
  removed.
- §8.5a's names apply. `.host-filesystem` is matched exactly, byte for byte, after the NFC check, and `.Host-Filesystem`
  is not it. A disk that folds case therefore holds one directory for both names, and that directory is excluded.
- **Why this name.** It is named for this extension's namespace (`host/filesystem`). It does not use `.entity/`, which
  an open question in the build-file draft would reserve for a repository's own content, content a sync must carry.

*Row.* **`HFS-25`** a root whose directory holds, put there on the disk and never by this peer, a file under
`.host-filesystem/trash/` and a file under `sub/.host-filesystem/`, beside `a.txt`. After the root is configured and
enumerated, and after a rescan: only `a.txt` is bound. `list` of the root and of `sub/` names neither reserved path, and
`total` counts neither. `read` of each reserved path answers `403 path_traversal_rejected`. A tree `put` under
`host/filesystem/{root}/.host-filesystem/` writes nothing to the disk. A file a reverse delete moves lands under
`.host-filesystem/trash/`. **Red under each of two mutations:** *only the reserved directory at the root's top is
excluded* (the nested arm), and *only a trash this handler wrote is excluded* (the planted arm).

### A13-2 Reading recorded: an unconfigured root answers `404` from its removal, never only after a restart (§8.1)

One kernel served a root whose configuration was unbound in the tree, and ran its watcher, until a restart. A second
kernel unmaps a root only when mounting it is refused. The text already decides this. §8.1's `find_root_mapping` reads
the configuration from the tree at every resolution. So a configuration unbound by any writer, the owner's operation or
a tree unbind of `system/config/host/filesystem/root/{root}`, answers `404 root_mapping_not_found` from that moment.
The watcher brings nothing in either way (A12-1). A handler that caches its mappings drops one when its configuration
is unbound, and stops that root's watcher. Events it saw while the root was configured may still go out in the
watcher's last flush, and none after. **No text changes.** When 0.6 folds, §9a carries one sentence: *"from the
removal, not from a restart (§8.1)."* `HFS-24`'s tree-unbind arm drives it.

### A13-3 §15.3's candidate 1, measured: what a pull carries, and the road it lacks `[recorded, not ruled]`

- **Time.** Each step was timed at two kernels, in both directions. The watcher's debounce, about two seconds, is
  nearly all of it. The commit, the pull, carrying 4 MiB and the reverse write each take at most a tenth of a second.
- **A pull carries entries, never bytes.** At the receiver, the reverse write waits for a blob it does not hold
  (§5.3), and no kernel fetches one (A10-4). Something above the kernel carries the bytes, as `APP-CONVENTION-FILES`
  A10-1 says of a folder.
- **A root has no road to a file's bytes as of a version.** A watcher's blob is held and bound at no path. A hash
  inside an entity admits nothing on its own (core `-L` Amendment 5 item 4), so `system/content` `get` does not serve
  the blob to a remote. `get-request` serves chunks. `read` serves the blob, but it reads the disk, not the version. If
  the file changed after the commit, the blob the receiver needs is gone. **A design that picks candidate 1 therefore
  owes a road to a file's bytes as of a version.** The analogue is a folder's, reading through the folder at that
  version (`APP-CONVENTION-FILES` A5, A18). That road is the design to draft at this hole, and nothing is chosen here.
- **A merge between two default builds.** One kernel's default merge of an edit made at both ends records no
  `.conflicts/` entry, and the other kernel refuses that version (REVISION 4.2 §2.2) and, after it, every version
  above it. The per-file build agrees at both, record hash included. This is the case the order of that kernel's
  per-file flip already covers. Nothing changes here.
- **Still owed before §15.3 can decide.** For candidate 1, the case §15.3 names: hundreds of file changes, files copied
  in and out, and a `.git` directory inside a root. For that case the measure is the entities written and what grows,
  as well as the time. Candidates 2 and 3 are not yet measured at all. A measurement of one candidate cannot choose
  between three.

**Folds.** A13-2 is a reading, and its sentence folds with 0.6, whose condition is unchanged: `HFS-23` and `HFS-24`
each red under their mutations at two kernels. **A13-1 folds as 0.7 when `HFS-25` runs red under each of its two
mutations at two kernels.**

**Realization.** A13-1 rests on §5.4 (the trash is the peer's own, and no root serves it), §2.5 (the marker), §8.3 and
§8.4 (the exclusion list's refusal and its code), §8.5a (names), and §6 (the watcher binds only what is admitted). It
adds a fixed location to two things the text already requires, and a name to the exclusion list. A13-2 rests on §8.1
as written. A13-3 rests on §5.3, A10-4, core `-L` Amendment 5, and `APP-CONVENTION-FILES` A5, A10-1 and A18. It designs
nothing. **No operation, field or code. One reserved name.**

## 25. Amendment 14 — 2026-12-21: a root's own state is under `.entity/host-filesystem/`, and what a deletion from elsewhere leaves is kept for recovery; a lost tree event is reconciled from state and written for nobody; one event for a directory is not evidence for each file

**From** a review of where A13-1 put a root's state, and from the first measurement of candidate 1 at §15.3's case:
300 files and a `.git` directory, at two kernels.

### A14-1 The reserved unit is `.entity/host-filesystem/`, and it holds `recovery/` `[MUST]` (amends A13-1)

**The rule.** A folder's entity-system state goes under the one `.entity/` directory the
system already uses, not under a top-level name per extension. A person who finds a directory named for an extension
in their own folder cannot tell what it is or who owns it. **And it is not called *trash*.** A trash holds what a
person chose to discard. This directory holds what a deletion arriving from elsewhere would have destroyed (§5.4, 18.3):
the person chose nothing, so the directory is a safeguard, and it is named for what it is used for.

- **`[MUST]`** A13-1's first bullet reads: a handler keeps the state it holds per root on the disk in
  **`.entity/host-filesystem/`** directly under the root's `filesystem_root`. What a reverse delete moves (§5.4) is
  kept in **`.entity/host-filesystem/recovery/`**. An identity marker, where §2.5 permits one, is
  **`.entity/host-filesystem/identity`**.
- **`[MUST]`** A13-1's second bullet reads: **a path in which a segment `.entity` is immediately followed by a segment
  `host-filesystem`**, under any root and at any depth, is treated as being on the exclusion list (§8.4), with every
  consequence A13-1 states. **`.entity` alone is not reserved.** What else a `.entity/` directory holds is served as any
  file is.
- **Why the pair and not `.entity/`.** A13-1 refused `.entity/` because a repository's own content lives there: the
  build file is `.entity/build.toml` (BUILD-FILE §1), and a sync must carry it. Reserving the pair keeps that true.
  A13-1's *"Why this name"* bullet is withdrawn.
- **At a root that is a home directory**, `.entity/` is also the SDK's default configuration directory
  (`SDK-OPERATIONS` §15). Its layout (`identities/`, `peers/`) names no `host-filesystem`, so the two do not collide.
  §8.5's advice to list the peer's own state on the exclusion list is unchanged, and listing `~/.entity/` excludes the
  pair with it.
- **The concept is renamed with the directory.** At the fold, §5.4's *"moves to a trash this peer keeps for the root"*
  reads *"is kept for recovery in the directory A13-1 fixes"*, and its pseudocode's `move_to_trash` reads
  `keep_for_recovery`. The other homes of the word, each changed in the same edit: §10.1's summary of the reverse delete
  and `HFS-19`'s text (§10.5), A12-2's declaration (*Historical*, *Retention knobs*) as it becomes §9a, and 18.3 here.
- **Old locations.** What a host wrote under a name of its own before this amendment is its own state (§5.4), and how
  it moves is the host's. A13-1's third bullet stands: a reserved directory a handler finds and did not write is
  neither served nor removed.

*Row.* **`HFS-25`** reads at the new name: the planted file is under `.entity/host-filesystem/recovery/`, the nested
one under `sub/.entity/host-filesystem/`, and a reverse delete lands in `.entity/host-filesystem/recovery/`. **One arm
added: a `.entity/build.toml` beside the reserved directory is bound and listed.** **Red under each of three
mutations:** *all of `.entity` reserved* (the new arm), *only at the root's top* (the nested arm), and *only a
directory this handler wrote* (the planted arm).

### A14-2 A lost tree event is reconciled from state, and the write it finds is admitted for nobody `[MUST]` (§5.3, §5.6, §10.2)

**The defect.** The reverse write learns a tree change, and the writer whose authority admits its bytes (§5.3), only
from the event. A consumer with a bounded buffer drops events under a large pull: at one kernel, a 300-file pull wrote
163 files. A restart loses every event in flight the same way. **Nothing recovers the file, and worse, the next rescan
finds a disk file that differs from the tree and indexes it as a local change: the incoming version is rolled back and
the rollback is sent on**, the outcome §5.6 exists to prevent. The watcher already has this rule in the other
direction: an overflow is detected and recovered by a rescan (§10.2). The reverse write has none.

**From first principles.** A notification is a wake-up, never the record. What happened is in the tree, and what the
disk held is in the disk-state record (§5.6, A11-1), so a lost event costs latency, never a file, once the handler
reconciles the two. What a lost event takes with it is the writer, and **§5.6 already rules what a write with no writer
does**: a pending entry restored after a restart *"is admitted for nobody and fails closed; persisting the admission
would arm standing authority from a record."* A write found by reconciliation is the same write.

- **`[MUST]`** A handler that cannot show it received every tree change under a root since it last reconciled it
  **reconciles the root from state**: after a dropped event, a refused or failed delivery, and at every start. Where
  delivery can drop, the drop is detected, as §10.2 requires of the watcher.
- **`[MUST]`** Reconciling compares, for each path under the root, the entity bound in the tree with the disk-state
  record. **A path where the tree changed and the disk still holds what this peer last saw there** is an incoming write
  this peer missed. It is recorded pending (§5.6) with no writer, so it guards its path, and **no rescan, enumeration
  or watcher flush indexes the old disk file over it.** It lands when the path is written again, as a restored entry
  does. **A path where both changed** is a conflict (§5.6's last bullet), both kept.
- **The three shapes go weighed** (`G-20j-1`), and why each is not the rule:
  - *Admit through the writer HISTORY recorded.* That is a persisted admission, which §5.6 forbids, and a capability
    kept past its request; it also makes HISTORY a requirement of an extension that does not depend on it.
  - *The binding carries what admission needs.* A tree is `path → hash` (`EXTENSION-TREE` §1). A writer in the binding
    breaks that and is a persisted admission too.
  - *Delivery that cannot drop.* It cannot cover a restart, so it is not a fix. **A host SHOULD size its delivery so
    that ordinary pulls do not drop**; that is a mitigation, and correctness never rests on it.
- ⛔ **The owner's authority is never applied to a found write automatically.** A party that may bind a hash it cannot
  read could otherwise force a drop, by flooding, and have the owner's authority write those bytes to a disk the party
  can `read`. Admission stays the writer's, or nobody's.

**Open, not ruled.** A road for a present caller to have a found write land under **that caller's** authority,
re-checked at the call, without rewriting the path. Today it lands when the path is written again. Whether that is
enough is the measurement's to show.

*Row.* **`HFS-26`** two peers keep a root the same by `pull`. Delivery to the receiver's reverse write is dropped for
some of a 300-file pull (forced, as `HFS-14` forces an overflow), then the receiver's watcher rescans. **No bound
file's entity is replaced by the disk's older bytes, and no rollback reaches the sender. Each missed file is recorded
pending with no writer.** A later write of one missed path at the sender lands at the receiver. **Mutation:** a
reconciler that reads the dropped paths as local changes (the rescan rolls them back, and the sender receives the old
bytes).

### A14-3 Reading recorded: one event for a directory is not evidence for each file under it (18.2, §6.2)

A directory renamed out of a root, or within it, is **one** event, and it names none of the files under it. 18.2's
*"deletions the watcher observed one at a time … are not held"* covers events that each name their file. **An event
for a directory is evidence that something under it changed. The handler reconciles that subtree as an enumeration
would**, under 18.1's identity check, 18.2's hold and A11-1. One kernel ran it that way; both had first unbound only
the directory's own path. At the fold, §6.2 gains: *"An event for a directory that leaves the root or moves within it
removes what was bound under it as an enumeration would (§6.4)."*

*Row.* **`HFS-27`** a directory of 30 files renamed out of the root: all 30 unbound. Renamed within the root: bound at
the new paths and unbound at the old. A directory holding more than `max_unbind_fraction` of the root renamed out:
held. **Mutation:** only the directory's own path unbound (its files stay bound, and the next rescan unbinds them
outside the hold).

**Folds.** A14-1 folds with A13-1 as **0.7**, when `HFS-25` at its new name is red under each of its three mutations at
two kernels. A14-2 and A14-3 fold as **0.8**, on `HFS-26` and `HFS-27` at two kernels.

**Realization.** A14-1 rests on A13-1 as amended, §8.4, §8.5 and `SDK-OPERATIONS` §15. A14-2 rests on §5.3, §5.6 (the
restored entry, admitted for nobody), A11-1, §10.2 and `EXTENSION-TREE` §1. A14-3 rests on 18.1, 18.2, A11-1 and §6.4.
**One reserved name moved; no operation, field or code.**

## 26. Amendment 15 — 2026-12-21: what a peer last saw survives a start; a directory holding the reserved one is not empty; a missed deletion is applied as a reverse delete

**From** building A14-1 and A14-2 at two kernels. Each item below was built the same way at both, or found at one and
read the same way at the other. Nothing here moves a kernel that built A14 as written.

### A15-1 What this peer last saw on its disk survives a start `[MUST]` (amends A14-2)

A14-2 reconciles *"at every start"*, and compares the tree with what this peer last saw on its disk. **A start that
holds no such record cannot tell a write it missed from a local change**: a pull bound while its events died with the
process meets a disk still holding the old file, and the start's enumeration indexes it over the tree, which is the
rollback A14-2 exists to prevent. It was measured at one kernel, where every such file rolled back before the record
was kept.

- **`[MUST]`** What this peer last saw on its disk at each path of a root is the root's own state (A13-1, as A14-1
  places it), and it survives a start.
- It is host state, never served and never synced, as A13-1 already says of everything there. How often it is written
  is the host's. **A record older than the disk at a path is evidence that something changed there, and is read as
  A14-2 reads a changed path: it never admits the disk's bytes as a local change over a tree that moved.**
- A read-only root keeps none: nothing is reverse-written there.
- With the record kept, A11-1 applies at a start too: a file deleted while the peer was down, whose entity this peer
  had seen there, is unbound by the start's enumeration, under 18.1 and 18.2.

### A15-2 A directory that holds the reserved directory is not empty `[MUST]` (amends A14-1)

The reserved pair is skipped as excluded, so a `.entity/` holding nothing but `host-filesystem/` read as an empty
directory at one kernel, and was bound as an empty-directory entry that every replica would then make. A remote
deletion's cleanup of empty directories could then remove the host's own state with it.

- **`[MUST]`** A directory that holds the reserved directory is not empty. It is never bound as an empty directory,
  and never removed as one.

### A15-3 A deletion this peer missed is applied as a reverse delete `[MUST]` (amends A14-2)

A14-2 rules a found **write**. A found **deletion** is the same defect in the other direction: left alone, the next
enumeration binds the file again and sends the deletion back undone.

- **`[MUST]`** Reconciling, **a path this peer last saw that the tree no longer binds** is a deletion this peer
  missed. It is applied as §5.4 and 18.3 apply a deletion that arrives: kept for recovery while the disk holds what
  this peer last saw there, and otherwise a conflict, both kept. It writes no bytes and admits nothing.
- **Reading confirmed:** a path the tree binds, that this peer never saw, with nothing on the disk, is a create this
  peer missed. It is pending with no writer, as A14-2's found write is, and guards its path.

### A15-4 A mutation an implementation has no code for (A14-1's row)

`HFS-25`'s third mutation, *"only a directory this handler wrote"*, describes an implementation that records what it
wrote and reserves only that. A kernel that reserves by name alone has nothing to mutate, and the planted arm passing
there is the evidence that it does not have that shape. **The fold condition reads: each mutation red at two kernels
where the kernel has code it applies to, and the arm it targets passing at every kernel.** No row form is added.

*Rows.* **`HFS-26` gains a start arm:** the receiver stops with the pull's events undelivered and starts again. No
bound file's entity is replaced by the disk's older bytes, and each missed file is pending with no writer.
**Mutation:** the record of what was last seen kept in memory only. **`HFS-25` gains an arm:** a `.entity/` holding
only `host-filesystem/` is never bound as an empty directory, and a remote deletion that empties its parent leaves it
in place. **Mutation:** the reserved directory read as absent when deciding whether its parent is empty. **`HFS-28`:**
two peers keep a root the same by `pull`; a deletion of some of the files at the sender reaches the receiver's tree
with its events dropped (forced, as `HFS-26`), then the receiver reconciles. Each missed file is in
`.entity/host-filesystem/recovery/` and unbound, and no file is re-bound or sent back to the sender. **Mutation:** a
reconciler that leaves a missed deletion alone (the next rescan re-binds it, and the sender receives it back).

**Folds.** A15-2 folds with A14-1 as **0.7**. A15-1 and A15-3 fold with A14-2 as **0.8**, on `HFS-26` with its start
arm and `HFS-28` at two kernels.

**Realization.** A15-1 rests on A13-1, A14-1, A14-2 and A11-1. A15-2 rests on A14-1 and §6.4. A15-3 rests on §5.4,
18.3, A14-2 and §5.6. **No operation, field, code or reserved name.**

## 27. Fold record — 2026-12-21: 0.6 folded; 0.7 and 0.8 each wait on one row at a second kernel

Each row was read in go's and rust's trees against its fold condition: what the test asserts, and the mutation each
kernel reports running red. A name in both trees proves nothing about what it drives, so every row below was opened.

| row | go | rust |
|---|---|---|
| `HFS-23` | `TestHFS23_AReadOnlyRootsRescanNeverUnbindsADelivery`; mutation *every bound path absent is unbound*, red | `hfs_23_a_read_only_root_never_unbinds_a_delivery_it_never_saw`; the same mutation, red |
| `HFS-24` | `TestHFS24_UnconfiguringARootUnbindsNothing`, both removal roads; mutations *the projection unbound on removal* (each road) and *no tree-driven removal*, red | `hfs_24_an_unconfigured_root_unbinds_nothing_and_answers_404_from_its_removal`, the tree road, every operation; mutations *the removal ignored* and *the projection unbound*, red |
| `HFS-25` at A14-1's name | all three mutations red | *all of `.entity`* and *only at the top* red; *only a directory this handler wrote* has no code to mutate, and the planted arm passes (A15-4) |
| `HFS-25`'s A15-2 arm | `TestHFS26_ADirectoryHoldingOnlyTheHostsStateIsNotAnEmptyDirectory` | **no row.** The code does not skip the reserved directory when deciding emptiness, so it holds by construction; nothing drives it |
| `HFS-26` | in process and on the wire; mutation red | `hfs_26_a_lost_tree_change_is_pending_for_nobody_and_never_rolled_back`; mutation red |
| `HFS-26` start arm | `TestHFS26_AWriteLostAtShutdownIsRecognizedAtTheNextStart` | `hfs_26_start_arm_a_write_missed_while_down_is_pending_and_never_rolled_back`, both start roads; mutation *the record in memory only*, red |
| `HFS-27` | three gates at 30 files; mutation red | three rows; mutation red |
| `HFS-28` | `TestHFS28_AMissedDeletionIsKeptForRecoveryAndNeverSentBack`; the row's mutation red | **at a start only**, inside the start-arm row. The missed-deletion branch it drives is the one a dropped event drives (one reconcile function), but **the row as written, events dropped while running, is not built, and its mutation, *a reconciler that leaves a missed deletion alone*, is not reported run** |

**Folded as 0.6:** A11-1 (§6.4), A12-1 and A13-2's sentence (§9a.1), A12-2 (§9a.2), rows `HFS-23` and `HFS-24`.

**Held:** 0.7 waits on rust's A15-2 arm, and 0.8 on rust's `HFS-28` as written, each red under its mutation. Both are
evidence owed, not a disagreement: rust's code does what both rows assert, by a reading of it, and a reading is not a
row.

## 28. Fold record — 2026-12-22: 0.7 and 0.8 folded together, as 0.8

§27's two held rows were built at rust and read in its tree, and go's rows for the same arms were read again at go's
tip. **0.7's content and 0.8's fold in one edit, at 0.8**: both conditions were met in the same reading, and the
amendments they carry touch the same sections.

| row | go | rust |
|---|---|---|
| `HFS-25`'s A15-2 arm | `TestHFS26_ADirectoryHoldingOnlyTheHostsStateIsNotAnEmptyDirectory` (`hfs26_reconcile_test.go`), present at go's tip | `hfs_25_a15_2_a_directory_holding_only_the_pair_is_never_bound_as_empty` and `hfs_25_a15_2_a_deletion_that_leaves_only_the_pair_leaves_its_parent_in_place` (`a_directory_holding_only_the_hosts_state_is_not_empty.rs`, core-rust 0.12.0). Read: each `.entity` path asserted unbound after the walk and a rescan; the cleanup arm asserts the `seen` record and the recovery copy still on the disk. Mutation, reported by rust: *the reserved directory read as absent* in `entry::dir_is_empty`, both rows red. A second site (`remove_emptied_parents`) cannot be bitten by it, as `remove_dir` refuses a non-empty directory: A15-4's reading |
| `HFS-28` as written | `TestHFS28_AMissedDeletionIsKeptForRecoveryAndNeverSentBack` (`hfs28_missed_delete_test.go`), present at go's tip | `hfs_28_a_deletion_missed_while_running_is_kept_for_recovery_and_never_sent_back` (`a_deletion_missed_while_running_is_kept_and_never_sent_back.rs`, core-rust 0.12.0). Read: 300 files, 200 deletions into an 8-slot broadcast, a probe receiver asserting `Lagged`; each of the 200 asserted unbound, gone from the root and in `recovery/` exactly once; each of the 100 unmoved paths still bound. Mutation, reported by rust: the `seen_under` loop removed, 192 of 200 bound again |

Every other row of 0.7 and 0.8 was read in both trees on 2026-12-21 (§27) and is unchanged.

**Folded as 0.8:** A13-1 at A14-1's name, with A15-2 (§8.4a; §2.5's marker; §5.4 *kept for recovery*, `keep_for_recovery`;
§8.3's callsite sentence; §9a.2); A14-2 with A15-1 and A15-3 (§5.6's last-seen bullet; §5.7); A14-3 (§6.2; §6.4's
event bullet); A15-1's start consequence for §6.4; §10.1, §10.2; rows `HFS-25` to `HFS-28` (§10.5), and `HFS-18` at the
new name. **A15-4** is a fold condition, not text, and folds nowhere.


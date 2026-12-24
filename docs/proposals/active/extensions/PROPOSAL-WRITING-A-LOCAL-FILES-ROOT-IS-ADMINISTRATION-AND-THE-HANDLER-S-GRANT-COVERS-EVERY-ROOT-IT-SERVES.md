# PROPOSAL — `DOMAIN-LOCAL-FILES`: writing a root is administration, and the handler's grant covers every root it serves

⛔ **Retargeted 2026-12-13: this folds into `EXTENSION-HOST-FILESYSTEM`, never into `DOMAIN-LOCAL-FILES`, which is frozen** (`PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §13.1). The rules below are unchanged. Wherever this document names `DOMAIN-LOCAL-FILES` as its target, read `EXTENSION-HOST-FILESYSTEM` (landed at v0.1; this folds as its next version) at `host/filesystem/`.
⚠ **2026-12-13, against `PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15:** **LF-2 is withdrawn**: no root is placed outside `host/filesystem/*`, which the handler's declared grant covers (§15.1). **LF-3 is landed** (`EXTENSION-HOST-FILESYSTEM` 0.2 §3.1). **LF-1 stands** and folds into the next version; 0.2 §2.5 says only that exposing a root is administration. LF-ROOT-COVER-1 goes with LF-2.
**Status:** DRAFT 1 — 2026-12-10. ⛔ **LF-1 states a security property landed text leaves unsaid.** For build. It folds
when two implementations answer LF-ROOT-COVER-1 as ruled.
**Kind**: proposal · **Authority**: non-binding · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Tier:** extension (extra extensions).
**Target:** `DOMAIN-LOCAL-FILES` 1.6 → 1.7: §2.5, §2.6, §3.1, §9. `PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED`
inherits LF-1 and LF-2 at `system/config/host/filesystem/`, as it inherits the rest of the surface.
**Requirement:** a reader of the specification knows what granting write access to a root configuration gives away;
every write the handler makes into a root runs under a grant that covers it; and a root the handler cannot write is
reported, never half-mounted.
**Rests on:** `ENTITY-CORE-PROTOCOL` §6.2 *Writing policy entries* · §6.8 row 2 (*the executing handler's own grant, and
only that*), *Autonomous writes* · `DOMAIN-LOCAL-FILES` §2.5, §2.6, §3.1, §5, §6, §8.3, §9 ·
`PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` §22.0.
**State:** no new type, field or operation.
**Configuration space:** none moves. Who may write a root was always the deployment's grant. LF-1 names what granting
it gives.

---

## §0 The three items

| | what | verdict |
|---|---|---|
| **LF-1** ⛔ | A root configuration at `system/config/local/files/{name}` mounts a host directory, and writes back to it, because the record exists. No operation validates it, and no grant can name a host directory | **The record is the authority, as a core policy entry is. Write authority over `system/config/local/files/` is administration, and the specification says so** |
| **LF-2** | §9 runs the watcher's writes and the reverse write under the handler's own grant. A root's `prefix` may lie outside `local/files/*`, which §3.1's grant covers, and then every such write is refused | **§9 stands. The handler's grant covers the prefix of every root it serves, and a root it does not cover is not mounted and is reported** |
| **LF-3** | §9 assigns the watch-configuration write to the handler's grant, and §3.1 declares no grant for it, nor for reading the root configurations | **§3.1 declares both** |

**Landed:** core §6.2 *Writing policy entries*: direct `tree:put` on core's policy records *"also works"*, and *"write
authority over `system/capability/policy/` … is authority over everything an entry there can grant … Grant it as you
would grant administration."* No content check is added to `tree:put`. Core §6.8 row 2 and *Autonomous writes*: a
write a handler makes on its own behalf runs under its own grant, and only that. `DOMAIN-LOCAL-FILES` §9 already puts
the watcher and the reverse write there. Landed text decides each item. This proposal says what it decides where a
reader of `DOMAIN-LOCAL-FILES` will look.

## §1 LF-1 ⛔ — writing a root is administration

### 1.1 The defect

§2.5 stores a root mapping at `system/config/local/files/{name}`: a tree prefix, and the host directory it maps to. On
startup the handler mounts every root it finds, subscribes to its prefix and writes back to the host directory what
changes there (§5), and with a watcher binds what changes on disk (§6). The specification names no operation that
writes a root, and says nothing about who may. So whoever holds `tree:put` on that path chooses a host directory the
peer will read and write, and the specification never told the deployment that granting `put` there gives that away.
A broad `put` grant that reaches `system/config/` reaches it.

### 1.2 From first principles

A grant names tree paths. A host directory is not one, so no capability can say *this principal may expose that
directory*. The root configuration is therefore not a record that names some stored authority: it **is** the
authority, as a core policy entry is. Core's answer to that kind of record is not a mechanism. Write access to it is
administration, and the specification says so in the place a deployment reads. A validating operation would add
nothing here, because whoever may call it would hold the same administration.

This is the kind §22.0 of `PROPOSAL-A-BINDING-ADMITS-ONLY-WHAT-ITS-CALLER-SUPPLIED-OR-COULD-ALREADY-READ` separates
from the never-armed rule. A root names no capability stored for anyone else. So a planted root borrows nobody's
authority. It is the planter's, and the planter held administration.

### 1.3 Proposed text

§2.5, after *"Root mapping entities are stored at `system/config/local/files/{name}` …"*:

> **Writing a root is administration.** A root mapping is the only authority for the
> host directory it names: no grant can name a host directory. Write authority over `system/config/local/files/`
> is authority to read, write and delete in every host directory a root can name, through the handler, and to have
> whatever is put in its prefix written to that directory (§5). Grant it as you would grant administration
> (`ENTITY-CORE-PROTOCOL.md` §6.2 *Writing policy entries*). A broad `tree:put` grant that reaches `system/config/`
> reaches it.

§2.6 gains the same sentence for `system/config/local/files/watch/`, scoped to starting and stopping a watcher on a root
that already exists.

## §2 LF-2 — the handler's grant covers every root it serves

### 2.1 The defect

§9 runs a watcher's writes and every reverse write under the handler's own grant, with the local peer as author. That
is core §6.8 row 2: no caller asked for them. §3.1's grant covers `local/files/*`. A root's `prefix` is a free choice
(§2.5), and an application that keeps a folder under its own prefix names one outside `local/files/*`. Then every write
the watcher makes into that root is refused, and nothing says so. A tried alternative ran those writes on an outside
principal's stored authority. Nothing stands behind a root but the administrator who wrote it, so no stored authority
exists to run them on.

### 2.2 The rule `[MUST]`

- **§9 stands.** The watcher's writes, the lazy population on `read` and the reverse write run under the handler's own
  grant. That grant MUST cover the prefix of every root the handler serves: `system/tree` `get` and `put`, and
  `system/subscription` `subscribe` and `unsubscribe`, on `{prefix}*`. Extending the grant to a root's prefix is part of
  configuring that root, and is the same administration.
- **A root whose prefix the handler's grant does not cover is not mounted** and nothing of it is served or written.
  Its watcher configuration, where one exists, reads `status: "error"` with an `error_message` that names the prefix.
  The peer never runs a root half-mounted, writing one direction and refused in the other.
- `write` and `delete` keep the caller's capability (§9), unchanged.

### 2.3 Proposed text

§3.1, after the four grants: *"These cover the domain-native prefix `local/files/*`. The handler's grant MUST also cover
the prefix of every root it serves (§2.5), with `system/tree` `get` and `put` and `system/subscription` `subscribe` and
`unsubscribe` on `{prefix}*`. A root whose prefix it does not cover is not mounted (§9)."* §9 gains the second bullet of
§2.2 after its table.

## §3 LF-3 — §3.1 declares the configuration reads and the watch write

§3.1's `internal_scope` gains:

```
    {handlers: {include: ["system/tree"]}, resources: {include: ["system/config/local/files/*"]},       operations: {include: ["get"]}},
    {handlers: {include: ["system/tree"]}, resources: {include: ["system/config/local/files/watch/*"]}, operations: {include: ["put"]}}
```

and the list after it gains *"`system/tree` get on `system/config/local/files/*`: reading the root mappings at startup.
`system/tree` put on `system/config/local/files/watch/*`: the watcher configuration `watch` writes (§9)."*

## §4 Rows

| row | input | expected | control |
|---|---|---|---|
| **LF-ROOT-COVER-1** (LF-2) | a root whose `prefix` lies outside the handler's grant, with a watcher configured on it; a file is created in its host directory | **the root is not mounted**: nothing is bound under its prefix, a `put` under its prefix writes nothing to the host directory, and the watcher configuration reads `status: "error"` naming the prefix | the same root after the handler's grant is extended to the prefix → the file is bound, and a `put` under the prefix reaches the disk |

**Satisfaction mode:** in process, at a peer that installs `DOMAIN-LOCAL-FILES`. A root is configured by the
deployment, and a conformance peer configures its own. LF-1 adds no row: it states what a grant gives, and no answer
moves. LF-3 has no row of its own. LF-ROOT-COVER-1's control runs under it.

## §5 What moves, per implementation

- A kernel that mounts a root its grant does not cover, or moves its watcher onto any authority other than the
  handler's grant, moves to LF-2.
- A kernel whose deployment widened the handler's grant to cover an application's root prefix already answers LF-2's
  control. It also owes the refusal half.
- Every kernel adds LF-3's two entries.

## §6 Review — the seven questions

1. **Rules added and removed.** Added: LF-1's statement (no obligation on a peer), LF-2's
   coverage MUST and its refusal, LF-3's two grant entries. Removed: none.
2. **Remove-one.** Without LF-1, a deployment that grants `put` on `system/config/` gives away the host's disk without
   being told. Without LF-2, a root outside `local/files/*` mounts in one direction and is silently refused in the
   other. Without LF-3, a kernel's declared grant cannot do what §9 assigns it.
3. **Derivation.** Core §6.2's rule for a record that is the authority it confers; §6.8 row 2 for a write no caller
   asked for.
4. **Defect first.** A kernel moved its watcher onto another authority, and the files plane broke. LF-2 is what it
   could not build.
5. **The ledger.** `[MUST]`s: +2 (LF-2). Fields 0. Operations 0. Rows +1.
6. **Reduction verdict.** Statement. No mechanism is added. One rejected alternative (a stored authority behind a root)
   is named, so nobody builds it again.
7. **Band and regime.** Band A, authority. LF-1 is security disclosure in the specification. LF-2 changes what a
   deployment with an application root observes.

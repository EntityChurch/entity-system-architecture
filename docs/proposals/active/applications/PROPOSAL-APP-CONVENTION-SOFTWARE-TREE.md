# PROPOSAL — `APP-CONVENTION-SOFTWARE-TREE`: files, links and empty folders with an executable flag — the tree model version control and builds share — and one name for each tree

**Status:** DRAFT 8 — 2026-12-04. DRAFTs 1–7 were written the same day, DRAFTs 1–4 under other titles (*"one source
tree, one root…"*; *"a folder is named by the tree of its files' blobs…"*; *"a person's file is its bytes, a software
tree is a file-system image…"*), DRAFTs 6–7 as `PROPOSAL-EXTENSION-SOFTWARE-TREE`. Four adversarial reviews broke
DRAFTs 2, 3, 5 and 6. DRAFT 6 moved the model into the system layer and gave it a well-formedness rule and a merge of
its own (§2.1, §4); DRAFT 7 repaired what the fourth review found; **DRAFT 8 returns it to L5 as a convention** (§1a):
the move was wrong; it was amended once the same day (§2.2's rule for a tree as a whole). §11 records every change. It folds when two independent implementations compute one tree name for
every fixture of §9 and merge it as §4 says (T1, T9, T11).

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever turns files into a tree that names software (a repository's contents, a build's input or
output, a package-store path); whoever names, holds, merges or materializes such a tree; whoever writes a bridge or a
build record over one.
**Tier:** applications (`specs/applications/`), an L5 convention (§1a). **Owner segment `app/software-tree/`. Three
entry types, one derived name, one held prefix, one merge handler. No wire change, no change to `EXTENSION-TREE`.**

**Proposes:** a new `specs/applications/APP-CONVENTION-SOFTWARE-TREE.md`, and amendments to the drafts §7 names.

**Rests on:** `ENTITY-CORE-PROTOCOL` §1.2 (home format), §1.4 (path segments) · `ENTITY-NATIVE-TYPE-SYSTEM` §2.4 (null
vs absent) and its validation levels (a peer may validate nothing) · `SYSTEM-ARCHITECTURE` §2 (the stack; Regime III
kept out of Regime I and II structure) · `SPECIFICATION-FORMAT` §8.4.4, §8.4.6 · `EXTENSION-TREE` §3
(the trie; the empty-root node; retention), §6 · `EXTENSION-CONTENT` §1.2, §1.3, §2.1 · `EXTENSION-REVISION` §2.2,
§2.3, §4.4.4 (*"mere absence is not deletion"*; the apply-time translation), §4.4.18, §5.1–§5.3, §6.1 ·
`PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` R16–R19 ·
`REVIEW-2026-11-29-THE-BUILD-SYSTEM-BRIEF-MAPPED-EIGHT-PARTS-ARE-ALREADY-SPECIFIED-AND-SIX-FINDINGS-BITE` §3.1.

**Configuration space:** no change.

**Terms:** software tree — a tree whose entries are §2's three types; a repository version's files, a build's input or
output, a package-store path
**Terms:** tree name — a software tree's name (§2.2): its trie root with deletion markers and redundant `directory`
entries removed, or, for a tree whose root is a file or a link, that entry's hash

---

## §0 The problem, measured

**A build's input and output are each named by a tree.** Two builders can be counted as agreeing only if one artifact
has one name for both, and two artifacts that behave differently have different names. A repository imported from git
and the same repository committed by our own tools are one source only if they have one name.

**Today every tool binds something different at a file's path**, read from source and from the drafts:

| | what is bound at a file's path | what is lost or added |
|---|---|---|
| one version-control prototype | an implementation-specific type with the whole file inline, unchunked | follows symlinks (stores the target's bytes); no mode |
| one browser builder | no tree: a source is a tar named by its sha256; inputs are sha256 over sorted `hash  path` lines | **keeps the paths that have any execute bit in a separate list** and re-applies it next run, because the person's files keep no mode; follows links when copying outputs out |
| a person's files, as drafted | a file record `{content, size, ? media_type, ? modified_at}` | modes and links by design; `modified_at` from the disk |
| a git import (`EXTENSION-REVISION` §10.1) | *"the bridge handler decides"* | undecided |

## §1 Two models, each the one its domain converged on

**A person's file** is bytes the person and their apps keep, move between devices and open. Whether it runs is the
runtime's decision when it is handed to an operating system: a mode bit on Unix, the name's extension on Windows, type
and grant in a browser. The person's-files draft keeps no permission bit, because it is true of one device and false
of the next. **That is right, and nothing here changes it.**

**A software tree** — a repository's contents, a build's input or output, a package-store path — is what source
control and build systems hand between each other. **That domain converged on one model long ago**, and three
independent systems recorded here arrived at it:

| system | an entry is |
|---|---|
| the Nix archive format (NAR) | a regular file (contents and **an executable flag**), a symlink (a target), or a directory of named entries — *"no mtime, no uid/gid, no permission bits beyond the executable flag"* (`PROPOSAL-EXTENSION-BRIDGE-NIX` §4.1) |
| git's tree object | a blob as `100644` or **`100755`**, a symlink `120000`, a subtree `40000`, or a submodule `160000` |
| the build-system brief mapped 2026-11-29 | *"regular-vs-executable bit only, symlinks preserved"* — recorded there as *"the THIRD independent arrival"* at the NAR node set (§3.1) |

**Why the model needs the flag and the links — two mechanisms that fail without them.**

1. **Agreement.** Two build outputs that differ only in whether `bin/tool` is executable, or only in whether
   `lib/libx.so` is a link to `libx.so.1`, behave differently on every system they are for. Under a name without modes
   and links they share one hash, and **a count of agreeing builders counts two disagreeing builds as two agreeing
   ones.**
2. **Confirmable correspondence.** A bridge joins a foreign name to ours. The join is confirmable only if a party
   holding the bytes can recompute both sides. **A git tree id cannot be recomputed from entries that do not carry the
   mode**, nor a NAR hash from entries without the flag.

⇒ **The flag is a property of a software tree's entry, not of a file's bytes.** The bytes are one blob in both models,
so a file moved between a person's folder and a software tree deduplicates as before; only the entry around the blob
differs.

**What a software tree does not carry, and whose it is.** Owner, group, times, setuid/setgid/sticky, extended
attributes, file capabilities, device files, a container layer's whiteouts. None is part of the model the domain
converged on. Where a foreign format holds them (a tar, an OCI layer, a VM's disk), **they are that system's, on the far
side of the boundary**: the bridge that reaches it keeps them in its own records, and an engine that needs them gets
them from its own format. A producer meeting any of them reports it per item (§3).

## §1a Where this sits, and why

**An L5 convention: a data model, which other L5 documents build on.** The bridges that carry a tree to and from git
and Nix need it to lower and raise; the repository and build conventions need it to say what a version holds and what
a build read and wrote. All of them are at L5, and they depend on this document there. **L5 has its own dependency
structure**: conventions already rest on one another (the repository convention on the feed and reference
conventions), and a bridge resting on a data-model convention is the same thing.

**It is not a system extension.** A system extension owns a `system/` segment and is something a peer runs
(`SYSTEM-ARCHITECTURE` §2, L2.5). A software tree is a data model: no peer needs it to run. DRAFTs 6–7 placed it at
L2.5 on a reading of §2's *"applications build UP on the system, bridges reach OUT of it. Neither is built on the
other"* as forbidding a bridge to depend on a convention. That sentence says which way each faces, not what either may
cite.

**Not a change to `EXTENSION-TREE`.** `tree = path → hash` binds any entity at a path. This defines one family of
entities and the rules for a tree made of them; the trie, its encoding and its operations are untouched.

**Not a foreign model grafted in.** The entries carry only what changes what a materialized tree does on every
operating system: its bytes, whether a file may run, whether a path is a link, and whether an empty directory exists.
Everything a particular foreign system adds stays with that system's bridge (§1).

**Why it is specified at all.** Every version-control system, build system and package store hands software trees to
the others, and §0 measured four tools binding four different things at a file's path. Nothing in the corpus says
which is right, so nothing yet gives one tree one name.

## §2 The entries

```cddl
software-tree-file      = { type: "app/software-tree/file",
                            data: { content: content-hash, ? executable: true } }
software-tree-symlink   = { type: "app/software-tree/symlink",   data: { target: bstr } }
software-tree-directory = { type: "app/software-tree/directory", data: {} }
```

- **[MUST]** `file.content` is the `system/content/blob` of the file's bytes (`EXTENSION-CONTENT` §1.2–§1.3).
  `executable` is written only when true. *One encoding per state.* **The type declares what `null` means for it:
  nothing — `executable: null` is refused, not read as absent** (`ENTITY-NATIVE-TYPE-SYSTEM` §2.4 reads a null optional
  field as absent *"except where the field's definition says what null means"*, and a null hashes differently).
- **[MUST]** `symlink.target` is the link's target **as bytes**, exactly as the source holds it, and is never resolved
  or followed by any party that produces, binds or materializes it.
- **[MUST]** A producer binds `directory` **only** at the path of an empty directory, and never at the tree's root.
  Every other directory is inferred from the paths below it. *A merge can leave a `directory` with bindings below it;
  the name, and everything done to the tree as a whole, ignores it (§2.2), so it is redundant, not ill-formed.*
- **[MUST NOT]** An entry carry anything else: no time, owner, other permission bit, attribute, media type or name.
  **The path is the name** (`tree = path → hash`).
- **[MUST]** Every blob is chunked `chunking: 1`, `chunk_size` 1 MiB (`EXTENSION-CONTENT` §2.1), so one file's bytes
  are one blob whoever produced them. A producer holding a blob chunked otherwise re-chunks it before binding.
- **[MUST]** A path segment is the name the source gives, when `ENTITY-CORE-PROTOCOL` §1.4 admits it. **[MUST NOT]** A
  producer normalize or case-fold a name. *Whether a segment may contain `*`, which §1.4 reserves for grant patterns,
  is O5.*

> **Why names are not normalized here when a person's files are.** A person's folder travels between devices whose
> file systems disagree about names, and a person expects one file. A software tree is materialized by tools that
> reference files from inside other files, spelled in the source's own bytes, and git and NAR both keep names as bytes.
> Normalizing would also collapse a tree holding the composed and decomposed spellings of one name into one entry,
> which is a different tree.

### 2.1 A well-formed software tree

A set of bindings is a **software tree** only if all of these hold. Deletion markers in a version's trie are not
bindings of the tree (§2.2) and are ignored here.

| # | rule |
|---|---|
| W1 | every binding is one of §2's three entry types |
| W2 | every entry has exactly its type's fields: no other key, no `null`, no `executable: false` |
| W3 | nothing is bound below the path of a `file` or a `symlink` |
| W4 | no `directory` is bound at the root |
| W5 | every path segment is admitted by `ENTITY-CORE-PROTOCOL` §1.4 |

**[MUST]** A party that **names, holds, raises or materializes** a software tree checks W1–W5 first and **refuses** a
set that fails any of them, with an error naming each failing path and rule. It writes nothing else: the refusal is
the report. *This is where the check lives because nothing earlier makes it:* a tree `put` binds any entity, a peer may
validate no type at all, and a merge works one path at a time (§4).

### 2.2 The tree name

**[MUST]** A software tree's **name** is:

- for a tree rooted at a directory: the trie root (`EXTENSION-TREE` §3) over its bindings **with every
  `system/deletion-marker` binding, and every `directory` entry that has a binding below it, removed**. An empty tree's
  name is `EXTENSION-TREE` §3's empty-root node;
- for a tree that is **one file or one link** (a NAR whose root is not a directory; a build whose output is one file):
  **that entry's hash**.

**Why the markers are removed.** A version's trie carries a deletion marker at every path deleted since any ancestor,
carried forward (`EXTENSION-REVISION` §6.1); the live tree never holds one (§4.4.4's apply-time translation). So two
versions with identical files and different deletion histories have different version roots. **The version root is
the history's identity; the tree name is the files'.**

**Why a redundant `directory` is removed.** One side of a merge deletes the last file in `d/` and its producer binds
`d → directory`; the other adds `d/g`. No path changed on both sides, so the merge is clean, and git merges it cleanly
too. With the entry removed from the name, both peers reach one name with nothing to resolve.

**[MUST] A tree as a whole is the bindings its name is computed over.** Raising a software tree into another system,
serializing it, handing it on and materializing it (§5) work on those bindings, never on a version's trie as it stands:
a deletion marker or a redundant `directory` is never raised, serialized or written. *Otherwise a version holding
`d → directory` and `d/g` would raise two entries named `d`, which git and NAR both reject, and a raiser that dropped one
would reach a different id from one that did not.*

**[MUST] Disposition: derive-to-meet** (`SPECIFICATION-FORMAT` §8.4.6). Two parties compute a tree name independently
and must reach one value, so it is computed in the **floor content-hash format**, over floor hashes all the way down:
each binding's hash is the floor hash of its entry, a `file` entry's `content` is the floor hash of its blob, and the
blob's chunk references are floor hashes of its chunks. A SHA-256-home peer computes this over what it holds. A peer
of another home format re-derives the closure in the floor format to compute the name and stores nothing in that
format (`ENTITY-CORE-PROTOCOL` §1.2: a peer's persistent state is uniformly its home format). **[MUST]** Computing a
tree name therefore requires floor support; a peer without it cannot name a software tree and says so rather than
naming one in its home format.

### 2.3 Holding a tree by its name

A tree name's trie is not, in general, any version's trie, and *"trie nodes not referenced by any version entry or
tracked root MAY be garbage-collected freely"* (`EXTENSION-TREE` §3). A name nobody holds cannot be fetched.

**[MUST]** A party that **names** a software tree to anyone else — in a build record, in a correspondence, to a party
it asks to run work over it — holds it:

- **a tree whose root is a file or a link** (§2.2's second case): the entry is bound at
  **`app/software-tree/held/entry/{name_hex}`**;
- **a tree rooted at a directory**, however few entries it has: its entries are bound, marker-free and without
  redundant `directory` entries, under **`app/software-tree/held/tree/{name_hex}/`**, and that prefix is committed
  as a version with no parent. The version has no markers, so its trie is the tree's, and its nodes are retained as a
  version's are — which `EXTENSION-TREE` §3 makes a SHOULD; **[MUST]** a holder retain them while it names the tree.

The obligation covers a tree **named as a whole** — a build's output or input, a chain's root, a correspondence for a
root. A subtree named only in a correspondence is satisfied by holding its root, through which it is reached.

**Which half is which** (`SPECIFICATION-FORMAT` §8.4.6). The `{name_hex}` segment is **derive-to-meet**: the floor
name, so a fetcher holding only the name finds the prefix. Everything held there — entries, blobs, trie, version — is
the holder's **home format**. On a SHA-256-home peer the held trie's root is the name; on any other, a fetcher checks
what it received by recomputing the floor name over it, and so reads the holder's format.

**Which routes work in which formats.** A read of the held prefix works from any holder. A substitute fetch
(`EXTENSION-SUBSTITUTE` §7.1) verifies bytes against the hash asked for, so **it reaches a held tree only from a holder
whose home format is the floor**. A one-file form (§6) rooted at the name is emitted by a non-floor holder by
re-deriving the closure in the floor format **for that emission only**, storing none of it.

**[MUST]** Reading a held tree is a read of that prefix, authorized as any read is. **Knowing a name authorizes
nothing.**

⚠ **A published name publishes a commitment to exact contents.** A party that can guess a private source can confirm
the guess offline against a name in a published record. Naming a private source in a published record is a
publication act, and a party offering to do it says so.

## §3 Producing a software tree — by whoever holds the information

**Each tree is produced by the party that holds the information it encodes.** None of this is a new operation: each
case is content ingest, tree binds and, where §2.3 applies, a commit.

| source | how each part is produced |
|---|---|
| **a file system read directly that keeps modes** — a mounted directory; the file system a run wrote its output to | bytes from the files; `executable` from a **fresh stat**, by §3.1, **on a file system the producer has probed and found to keep modes** (as git's `core.fileMode` probe does: set a bit, re-read it); a file system that does not (FAT, many network and sync mounts) is the next row; each link **as written** (**[MUST NOT]** a producer follow a link); each empty directory as `directory`; a hard link as a second `file` over the same blob (NAR has no hard links, so the two routes agree). *A cached mode is not a source: a cache may be stale* |
| **a store that keeps no mode** — a person's folder synced to a device that does not hold its mount | bytes and names from the store; `executable` **from the parent tree** — the tree the new one is committed on top of — for a path it already holds, **whether or not the content changed**; otherwise not set, and the path is reported *flag unknown* (O2) |
| **a foreign format** — a git tree, a NAR, a tar | **its bridge**, which lowers to §2 and reports what §2 cannot carry. The lowering table is the bridge's |

**[MUST]** Every producer refuses or reports, per item, what its source holds that §2 cannot carry, and **[MUST]**
report per path which source a flag came from where §3's second row applies. **[MUST]** A producer reading a file
system that normalizes names (one that stores names decomposed, or folds case) reports per path that the name may not
be the source's: two producers reading one source through two such file systems can name it differently, and the
report is how that is told from a different tree.

> **The parent-tree rule is git's behaviour where a file system cannot report modes** (`core.fileMode=false`). It keeps
> a commit from a device that does not hold the mount from clearing every flag the mounted device set: **a folder
> edited on two devices produces one tree name** as long as each commit starts from the last tree **and every write into
> the mounted copy keeps the file's mode** — a writer that replaces a file (write a temporary, rename it over) must carry
> the mode across, or the mounted device's next stat clears it. The first tree of a folder never produced from its
> mount can differ from one produced where it is mounted, and the report says so.

### 3.1 Which bit is "executable"

**[MUST]** Where a file system's mode is read, `executable` is set **if and only if the owner-execute bit is set.**
*Measured for git: files at `0744` and `0700` are recorded `100755`; at `0654`, `0645` and `0611`, `100644`.* That NAR
uses the same rule is unverified here (O6). A builder that tests "any execute bit" — as the deployed builder in §0 does —
produces a different tree for a file at `0611`, so the rule is pinned rather than left to the tool.

### 3.2 The report, and a lossless production

A producer's **report** lists, per path: what was dropped (an owner, a time, a mode bit other than owner-execute), what
was refused (a device, a FIFO, a socket, a name §1.4 does not admit), what was lowered to §2 from a non-canonical
spelling of the same entry, and, under §3's second row, where the flag came from.

**[MUST]** A production whose report lists **nothing dropped, refused or lowered from a non-canonical spelling** is
**lossless**: the source is reproducible from the tree. Any other production is not, and the report is the record of
why. *What a bridge may claim about recomputing a foreign name from our entries rests on this* (§7, the bridge-pair
row).

## §4 Versions and merges

**[MUST]** A software tree may be held in a revision-versioned prefix, and **a version's tree name is §2.2's,
computed from its trie.** A version holding a software tree carries `EXTENSION-REVISION`'s deletion markers **however it
was produced**: a producer writing versions directly, with no live tree to diff, emits them as §6.1 would (§4.4.4,
*"mere absence is not deletion"*; for a version with several parents, `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE`
R18). **[MUST]** A write that changes a `file`'s content in a live prefix holding a software tree keeps its
`executable`.

**REVISION's merge is per path and type-agnostic** (§5.1: *"two entities with different types but overlapping fields
can still merge"*). Unaided, it breaks W1–W4 two ways:

1. **At one path.** A `file` merged with a `symlink` joins their fields into one entity of `local`'s type; a field one
   side removed is written as `null` (R17). Both fail W2.
2. **Across paths.** One side replaces the directory `a/` with a file at `a`; the other adds `a/y`. No path has two
   changes, so nothing conflicts, and the result has a file below a file. It fails W3. *Git reports this as a
   file/directory conflict; a merge that looks at one path at a time cannot see it.*

**The merge handler.** **[MUST]** The convention's merge handler, at the handler path `app/software-tree`, answers `EXTENSION-REVISION` §5.3's `merge` with
one of R16's three results:

| `local`, `remote` | answer |
|---|---|
| two software-tree entries of **different** types (a `file` against a `symlink`) | **conflict** |
| two software-tree entries of **one** type | until R17 folds: **resolved**, by §5.2's field merge with a field whose merged value is absent **omitted**, and a field both sides changed differently a conflict. Once R17 folds: **not applicable**, since REVISION's default then does exactly this |
| any pair with a side that is not a software-tree entry — a deletion marker, another family's type | **not applicable** |

One side setting `executable` and the other changing `content` merge into one entry carrying both, as git merges a mode
change and a content change. The rule is symmetric in `local` and `remote`, so it meets §5.1's commutativity
requirement. *Answering* not applicable *wherever it adds nothing is what leaves the peer's per-path merge configs (a
`*.lock` rule, `deletion-wins` on a secrets path) and `deletion_resolution` in force: a per-type config is consulted
before them (§5.1).*

**[MUST]** A peer that holds software trees in a revision-versioned prefix writes, through `merge-config` (§4.4.18), a per-type merge config for
each of the three entry types with `strategy: "handler"` naming this handler (§2.3, §5.1: merge *"is configured, not
auto-discovered"*).

⚠ **What this rests on that is not in place, and the rule is written against it.** **R16:** today a handler's
*not resolved* falls through to the default three-way merge and there is no *not applicable*; until R16 folds, the
cross-type refusal is not effective. **R19:** `deletion_resolution` has no site in the merge pseudocode, so an
implementation that follows it sends an edit-against-delete to this handler; the handler's *not applicable* is the
answer that lets R19's ordering decide. **§5.3 dispatch** is specified and, by §2.3's own record, built by no
implementation yet.

**[MUST] After every merge into a prefix holding a software tree**, the party that merged checks the resulting version
against W1–W5 before it names, holds, raises or materializes it, and refuses as §2.1 says. With redundant `directory`
entries ignored by the name, the case left is **an entry below a file or a link** (one side makes `a` a file, the other
adds `a/y`), which no per-path merge can see; git reports it as a conflict. The version is not a software tree until a
later version repairs it; *whether REVISION should make the check itself is O11.*

*Two content changes to one file still conflict, where git would merge the text. That is REVISION's existing gap for
file bytes, addressed by its `handler` strategy, and not introduced here.*

## §5 Handing a tree to another party, and materializing it

- **[MUST]** A party asking another to run work over a software tree hands it **by name**, held per §2.3 where the
  receiver may read it. The receiver records that name as its input, so the name it records is the tree it read.
- **[MUST]** A party handing back a tree it produced hands **entries**, flags and links included, or holds them per
  §2.3 and hands the name. *A write of plain files into a store that keeps no mode is not that exchange: the flag is
  lost, which is why the deployed builder in §0 keeps a separate list of executable paths.*
- **[MUST]** A party **materializing** a software tree writes each `file` with its flag where the target file system
  has one, each `symlink` as a link, and each `directory` as an empty directory; refuses a tree that is not well-formed
  (§2.1); and **reports a name collision** on a file system that cannot hold two names apart (case, normalization)
  rather than letting one file overwrite another.

## §6 A software tree's closure

**[MUST]** The closure of a software tree is its trie nodes, its entries, every `file`'s blob, and every blob's chunks.
A one-file form carries all four, canonically encoded, with the tree name as its root.

`tree:extract` over the prefix a tree is held at returns the trie nodes and the entities bound at the leaves
(`EXTENSION-TREE` §6.2) — the entries — and **neither their blobs nor the chunks**. A one-file form is assembled by the
holder from that envelope plus the blobs and chunks.

## §7 What each draft takes on

| draft | change |
|---|---|
| `PROPOSAL-APP-CONVENTION-FILES` | **Q2 answered: a person's file carries no executable bit.** A folder becomes a software tree only through §3 (second row when the folder is synced without its mount, first row where it is mounted and probed). The disk bridge's statement of §3's first row: a fresh stat, never its stat-cache (`DOMAIN-LOCAL-FILES` v1.5 §10.1 keeps `mode_bits` behind a hit predicate); links found by walking the mount, since the disk bridge indexes none (§1.1 scope); **a write into a mounted file keeps its mode**, including a write that replaces the file. F-5 directory records are not carried into a tree. **O4 moves here** (may a person's folder hold a software tree directly) |
| `PROPOSAL-APP-CONVENTION-REPOS` | a repository's versioned prefix holds a software tree (§4); its bundle is §6's closure; *"the importer writes no commit record"* is REPOS's rule alone (§3.3.1 already implies it); nothing in it depends on a bridge's records; a source name is §2.2's |
| `PROPOSAL-EXTENSION-PACKAGE` | **an L5 convention**, target `APP-CONVENTION-BUILDS`: `attested`, `source_ref` and every input are tree names (§2.2); a one-file output or input is its `file` entry, a bare blob only for content that is not a file; the kind name's prefix matches its owner (`EXTENSION-ATTESTATION` §3.2); **the count of agreeing builders is defined there** (a build concept), so it depends on no bridge document; O9 moves there |
| `PROPOSAL-EXTENSION-BRIDGE-GIT` | lowers to `EXTENSION-REVISION` versions holding §2 entries, and rests on this convention for them; the git lowering and raising tables (modes, `40000` for a subtree, the empty tree, non-canonical spellings reported) move in from DRAFT 5 §3–§4; **imports emit deletion markers** (§4); object retention is its own MUST; its own ingress record; O3 for submodules |
| `PROPOSAL-EXTENSION-BRIDGE-NIX` | the NAR lowering (one-to-one) moves in; §4.1's flag is `file.executable`; §5's *"mode bits … no NAR analog"* narrows to §1's list; inputs and outputs are tree names |
| the bridge-pair model | a correspondence's `entity_kind` gains `software-tree`, distinct from a version root; **a tree correspondence is recomputable iff its lowering was lossless (§3.2)**, else it is checked against the retained foreign bytes; a chain's root is a held tree name (§2.3); the count of agreeing builders is cited from PACKAGE |
| `EXTENSION-REVISION` | **§10.1's git mapping moves out with §10.2** into the git bridge, which already supersedes §10.2: REVISION is a system extension and cannot name a convention's entry. R16–R20 filed in `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` |
| the app↔host contract | a runner is handed a tree by name and hands entries back (§5); the requests themselves are that contract's to spell (O8) |

## §8 What each rule rests on

| § | rule | rests on |
|---|---|---|
| §2 | three entry types | `EXTENSION-TREE` §3 bind; `EXTENSION-CONTENT` §1.2, §2.1 |
| §2.1 | well-formed, checked by every party that uses a tree | the W rules; nothing earlier checks (a peer may validate no type) |
| §2.2 | the tree name, floor, all the way down | `EXTENSION-TREE` §3 trie and empty-root node; REVISION §6.1's markers; SPEC-FORMAT §8.4.6 |
| §2.3 | a named tree held at a prefix keyed by its name | `EXTENSION-REVISION` commit; `EXTENSION-TREE` §3 retention; core §1.2 |
| §3 | one producer per source; the report; lossless | content ingest, tree put, a stat, the parent version's trie |
| §4 | markers on every version; the merge handler; the check after a merge | REVISION §4.4.4, §5.1–§5.3, §6.1, §4.4.18; R16–R19 |
| §5 | a tree handed by name; entries handed back; materializing | §2.3; a read under the receiver's grant |
| §6 | the closure | `EXTENSION-TREE` §6.2; `EXTENSION-CONTENT` §2.1–§2.2 |

**One new design: the entries and their rules (§2–§2.1). One handler operation, which is REVISION's `merge`.**

## §9 Conformance — what a check must discriminate

| # | check |
|---|---|
| **T1** | ⭐ **two implementations given one fixture compute one tree name** — the fixture as entries, and as a file system each reads directly. It holds an executable file, a symlink, an empty directory, and a name with a decomposed character |
| **T2** | ⭐ **two trees that differ only in one file's executable flag have two names** — as trees, and as single files |
| T3 | an entry carrying `executable: false`, `executable: null` or an extra key is refused; an entry below a `file` is refused; a `directory` at the root is refused — by each of: naming, holding, materializing |
| T3a | a tree with a `directory` at `d` and a file at `d/g` has the same name as the tree with only `d/g` |
| T3b | the same version materialized writes `d/g` and nothing else at `d`; its one-file form carries no entry at `d` (§2.2) |
| T4 | a link's target is stored as bytes, never followed; a link pointing outside the tree stays a link; a non-UTF-8 target round-trips |
| T5 | a tree holding the composed and decomposed spelling of one name keeps two entries; materializing it on a file system that cannot hold both reports the collision |
| T6 | a file at `0611` is not executable and one at `0744` is, from every producer reading a file system that keeps modes; a producer on a file system that reports every file `0755` probes, finds it does not keep modes, and takes flags from the parent tree |
| T7 | two versions with the same files and different deletion histories — one committed from a live tree, one written directly by a producer that emitted markers — have **one tree name and two version roots** |
| T8 | a folder edited on its mounted device and on a synced device, committing alternately from the last tree, with every write into the mount keeping modes, keeps every flag; a first production from the synced device reports *flag unknown* per path |
| **T9** | ⭐ a SHA-256-home and a SHA-384-home implementation compute one tree name for one fixture, the second storing nothing in the floor format |
| **T11** | ⭐ one side sets `executable`, the other edits `content`: the merge yields one entry carrying both |
| T11a | a `file` on one side and a `symlink` on the other at one path: a conflict entity, never a joined entry *(drivable once R16 folds)* |
| T11b | one side clears `executable`, the other edits `content`: the merged entry carries the new content and omits `executable`, never `executable: null` |
| T11c | one side replaces a directory with a file, the other adds a path below it: the merging party refuses to name that version, naming both paths |
| T11d | one side deletes the last file in `d/` (its producer binds `d` as `directory`), the other adds `d/g`: no conflict, and the merged version's name equals the tree with only `d/g` |
| T11e | an edit against a delete at a software-tree path with no per-path config: `deletion_resolution`'s default keeps the edit, whether the pair reaches the handler (which answers *not applicable*) or R19's step decides it first *(drivable once R16 and R19 fold)* |
| T12 | a tree's one-file form is walked to every chunk with no further fetch; an `extract` envelope alone is not that form |
| T13 | a party asked for a held tree by a requester with no read grant on its prefix does not serve it |
| T14 | a party that named a tree serves it from its held prefix after the version it came from has moved on; a tree whose root is a file from `held/entry/`; **a directory holding one file** from `held/tree/`, its path kept; an empty tree's name is the empty-root node |
| T15 | a party handed a tree by name records that name as its input; an output handed back as entries keeps its flags, and the same output written to a store that keeps no mode does not |
| T16 | a production that dropped an owner, or lowered a non-canonical spelling, is reported as not lossless; one that did neither is lossless |
| T17 | a SHA-384-home holder serves a held tree to a reader of its prefix, refuses nothing it holds, and emits a one-file form rooted at the floor name without storing a floor copy |

**The routes are the bridges' checks.** That a git import and a NAR lowering of one fixture reach T1's name, that a
tree raised to git from entries alone reproduces its tree ids, and that NAR → tree → NAR reproduces the NAR hash are
each bridge's conformance, against this document's name.

⛔ **Not ratifiable on prose.** T1, T2 and T9 are claims about what a name resolves to; only runs between
implementations settle them. **The honest state: authored; not yet exercised.**

## §10 Open questions

| # | question | settled by |
|---|---|---|
| ~~O1~~ | **Settled in DRAFT 8: an L5 convention, `app/software-tree/` (§1a).** DRAFT 5 settled it at L5; DRAFTs 6–7 moved it to L2.5 on a misreading of `SYSTEM-ARCHITECTURE` §2 | — |
| O2 | A first tree from a store whose modes were never observed: produce with *flag unknown* (as drafted), or refuse? | the first build of a synced folder that needs a flag |
| O3 | May an entry name another software tree (a git submodule; a store path referring to another)? Refused or reported until then | a source that needs one; the git bridge |
| ~~O4~~ | **Moved to the person's-files draft (§7)**: whether a person's folder may hold a software tree directly | — |
| O5 | May a path segment contain `*`? `ENTITY-CORE-PROTOCOL` §1.4 reserves it for grant patterns and does not say whether a segment may carry it; git trees can | a core ruling; until then a producer reports such a name |
| O6 | Is NAR's executable flag the owner-execute bit, as git's is? Measured for git only | reading the NAR serializer's source, or a measurement |
| ~~O7~~ | Withdrawn in DRAFT 4's amendment: a machine's root file system is an engine's detail on the far side of the boundary (§1) | — |
| O8 | The requests that carry §5 between an application and its host. Each runner kind wires them differently | the app↔host contract's document |
| ~~O9~~ | **Moved to the build draft (§7)**: who signs a build that ran inside a sandboxed application | — |
| O10 | Who may write `app/software-tree/held/`? A held binding that does not hash to its `{name_hex}` is detectable by any reader, so a wrong write misleads nobody who checks; a grant posture is still owed | the first deployment that holds trees for another party |
| O11 | Should `EXTENSION-REVISION` check a type family's across-path rules at merge, so the merge itself reports §4's across-paths case as a conflict (as git does), instead of every party after it? | a second type family with rules across paths |
| O12 | **A subset of a version's paths.** A subdirectory handed to a run as a root is named re-rooted (`PROPOSAL-EXTENSION-PACKAGE` §3); a repository bundle of a subset (`PROPOSAL-APP-CONVENTION-REPOS` §4.2) keeps `tree:extract`'s keys. Which name a subset has, and what an arbitrary path subset (not one directory) is named | the first build handed a subdirectory of a repository, checked against that repository's bundle |
| O13 | **A redundant `directory` stays in the version.** Two versions with one name can differ under one delete: removing `d/g` leaves an empty folder in one and nothing in the other. Intended (a file system that kept the folder), or does the merging party drop the entry? | the first merge that leaves one, materialized after a later delete |
| O14 | **Holding a subtree a correspondence names.** Under `EXTENSION-TREE`'s hash-routed trie a subtree is not a node of its root's trie, so holding the root does not serve the subtree's name; and *"while it names"* has no end for a signed record. Does a subtree correspondence carry its root's name, or do subtrees get none? When does holding end? | the first bridge that holds what it imports |
| O15 | **When the post-merge check runs.** REVISION's merge has already transcribed and advanced `head` before the party that merged can check; a follower may already hold the version. May an ill-formed version be held and published as history, and what does the live tree hold after a refused name? | the first merge that produces an entry below a file, on a prefix someone follows |
| O16 | **A file system that cannot be probed** (read-only: an image, a mounted build output). The second row loses every flag of an extracted image; reporting *flag unknown* says so without guessing. Which? | the first production from a read-only mount |
| O17 | **Which held prefix a name is at.** A name alone does not say whether it is held under `held/entry/` or `held/tree/`, and neither a build record nor a correspondence says which, so a fetcher probes both. Acceptable, or does the reference carry the kind? | the first fetcher of a held tree |

## §11 What changed

### DRAFT 8, amended 2026-12-04 (from the fifth review)

| finding | amendment |
|---|---|
| ⛔ **a version holding a redundant `directory` raised two entries named `d`** into git and NAR: the bridges raised a version's entries, and only the name dropped it | §2.2: a tree as a whole is the bindings its name is computed over, for every raise, serialization, hand-off and materialization. T3b; the bridges cite it |
| T11e said the handler answers a pair R19 decides before dispatch; the T rows were out of order; §4 called the per-path merge configs a repository's (they are the peer's, REVISION §3.1.1) | T11e holds either way; T14–T17 in order; *the peer's* |
| six findings that would settle a builder's choice in prose before anyone has built it | O12–O17, each with the run that settles it |

### DRAFT 7 → DRAFT 8 (the layer, corrected)

| change | why |
|---|---|
| **an L5 convention again**: `APP-CONVENTION-SOFTWARE-TREE`, types and held prefix under `app/software-tree/`, the merge handler at `app/software-tree` | a software tree is a data model, not something a peer runs. L5 has its own dependency structure, so the bridges and the repository and build conventions rest on it there (§1a) |
| the Tier and `SYSTEM-ARCHITECTURE` §13.2 justification removed | they classify system extensions |
| §7: PACKAGE is the L5 build convention; the git bridge rests on this convention | as the first row |

### DRAFT 6 → DRAFT 7 (fourth adversarial review: 7 breaks, 19 gaps, 16 nits across six drafts)

| finding | DRAFT 7 |
|---|---|
| ⛔ **"one entry" and "one file or one link" were two predicates**: a directory holding one file was held where its name said it was not | §2.3 keys on the root's type. T14 |
| ⛔ **the handler was told deletion-vs-entry pairs never reach it** — REVISION's pseudocode has no site for `deletion_resolution` and dispatches a marker side by type (R19) | §4: three answers (R16, widened); *not applicable* for any pair it does not own |
| ⛔ **a `directory` made ordinary merges conflict where git does not** | §2.2: the name drops a `directory` with bindings below it; W4 is only "not at the root". T3a, T11d |
| the per-type configs overrode every per-path config | once R17 folds, the handler answers only cross-type pairs |
| the post-merge check's report had no shape or site | §2.1: the refusal is the report; no conflict entity |
| a non-floor holder could not serve two of the routes | §2.3: which route works in which format; one-file form re-derived per emission. T17 |
| a file system that fakes modes; a sync client that replaces files; a file system that normalizes names | §3: probe; the mode-keeping write; report per path. T6, T8 |
| holding was owed for every subtree a bridge names | §2.3: a tree named as a whole |
| `executable: null` would be read as absent by a generic validator | §2: the type says what null means |
| TREE §3 was misquoted; version retention is a SHOULD | quoted; a holder retains while it names |
| §10.1 naming this extension's entry would make a cycle | the git row moves out with §10.2 |

### DRAFT 5 → DRAFT 6 (third adversarial review: 12 breaks, 15 gaps, 15 nits across five drafts)

| finding | DRAFT 6 |
|---|---|
| ⛔ **the layer: an L5 convention both bridges depend on** builds bridges on an application convention, which `SYSTEM-ARCHITECTURE` §2 rules out | §1a: a system extension at L2.5, Tier 3; the git and NAR tables move to the bridges, the build rules to PACKAGE, the person's-files specifics to that draft; nothing here names an application or a bridge as a dependency |
| ⛔ **imports skipped deletion markers**, so a file an imported commit deleted would come back on merge (REVISION §4.4.4: *"mere absence is not deletion"*) | §4: every version carries markers, however produced; R18 filed for several parents; T7 restated |
| ⛔ **a merge could produce an entry the model forbids** — REVISION's field merge ignores types (§5.1, §5.2: `merged_entity = {type: local.type, …}`) | §2.1's W rules, checked by every party that uses a tree; §4's merge handler; the across-paths case, which no handler sees, checked after every merge. **Found writing the remedy:** no strategy can end in a conflict under the landed cascade (R16), and a removed field merges as `null` (R17); both filed |
| ⛔ **the name was floor, and DRAFT 5 told a non-floor holder to keep the floor copy too**, against core §1.2 | §2.2–§2.3: the name and the held segment are derive-to-meet; everything held is home format; floor all the way down (blob and chunk hashes inside entries re-derived), stored nowhere |
| ⛔ **a one-entry tree and an empty tree had no place to be held** | §2.3: `held/entry/` and `held/tree/`; §2.2: the empty tree is the empty-root node, never a root `directory` |
| ⛔ **"recomputable" was claimed for every tree correspondence** | §3.2: a production is lossless only if its report is empty of drops, refusals and non-canonical lowerings; the bridge-pair claim rests on that (§7) |
| git spells a subtree `40000` in its object bytes, not `040000` | §1's table; the bridge's table |
| a single-file output and a bare blob were not told apart | §7, PACKAGE row: a file is its `file` entry |
| what a held name authorizes | §2.3: nothing; a read of the prefix under the reader's grant. O10 for who writes it |
| the rung column cited an application-tier guide | §8 states what each rule rests on, without it |

### DRAFT 4 → DRAFT 5 (the layer and the word)

| change | why |
|---|---|
| **an L5 convention, `APP-CONVENTION-SOFTWARE-TREE`, segment `app/software-tree/`** (O1 settled) | the domain's converged model is adopted at the layer that adopts domain models; both bridges asked for it there; `EXTENSION-TREE` unchanged |
| **"image" → "software tree"; "image name" → "tree name"** | *image* is an engine's word (a VM image, an OCI image) and belongs on the far side of the boundary |
| §1 reframed: two models, each the one its domain converged on; **a second mechanism** — a correspondence is confirmable only if recomputable | the bridge-pair principle: any content-addressed structure binds to any other, confirmably |
| §1: what the model does not carry is **the foreign system's**, kept by its bridge — no longer "a different model" to design | engine and foreign detail is not grafted into entity structure (`SYSTEM-ARCHITECTURE` §2) |
| §3 *builder* row → **runner** row: the runner extracts the output from its engine | a runner is whatever engine ran the work |
| §5 cut to what the data model requires: a tree by name in, entries back; the requests are Phase 2's (O8) | data models first; communication after |
| §8: a correspondence states whether it is recomputable; tree correspondences are, commit ones only from retained bytes | basis item 5 of the plan |
| §10: PACKAGE becomes the L5 build convention, convergence key stated | it names software trees, so it cannot sit below them |
| §2.2's held prefix named: `app/software-tree/held/{name_hex}`; T15 uses it; T16 added for §5 | O1's second half |

### DRAFT 4, amended the same day (open questions only)

O1 narrowed by layer (first to L2.5, then reversed to L5); O7 added and withdrawn; O8 and O9 added.

### DRAFT 3 → DRAFT 4 (second adversarial review)

| finding | DRAFT 4 |
|---|---|
| ⛔ **a version's root is not an image** — deletion markers are carried forward in version tries (REVISION §4.4), so a version root depends on deletion history and a git import disagrees with a native commit | §2.1: the **image name** removes markers; it is the files' identity, the version root the history's. T8 |
| ⛔ **a folder's image depended on which host produced it, and a commit from a synced device would clear every flag** | §3.2: file system, else **the parent image's flag**, else reported. T9 |
| ⛔ **single-file outputs and non-directory NAR roots had no image name** | §2.1: named by the entry. T2 covers single files |
| the name was not pinned to a hash format, though two parties derive it independently | §2.1: derive-to-meet, floor format. T10 |
| `*` was said to be forbidden by core §1.4, which only reserves it | §2: core-admitted names; O5 |
| a symlink target as text could not hold what git and NAR allow | `target: bstr` |
| *"a git tree cannot hold an empty directory"* is wrong for the object model (`040000` → the empty tree) | §3, §4: mapped both ways |
| non-canonical git encodings, and a T3 that passes on retention alone | §3: lowered canonical and reported; T3 split into Form C and Form W |
| *"a container layer"* is not an image (owner, setuid, xattrs, capabilities, whiteouts) | §1: removed, and what an image does not carry is stated, refused or reported |
| tar hard links refused while NAR flattens them | §3: a second entry over the same blob |
| the bound image had no grounded place or retention; the cited retention tier was wrong | §2.2: a named image is held at a prefix keyed by its name, committed with no parent (so no markers, and its trie is retained as a version's); §5 uses it |
| the delivery rule omitted F-6's second road and F-6's not-ready status | §5: both stated |
| the ingress equivalence would collide with egress's | §8: a separate ingress record |
| the stat-cache citation was wrong (L-1 has no mode); a cache may be stale | §3.2: a fresh stat; v1.5 §10.1 cited for what it is |
| "owner-execute bit (the rule NAR uses)" was unverified | §3.1: **measured for git**; NAR is O6 |
| a merge regression against git (chmod against an edit) | **not a regression** — REVISION §5.2's built-in three-way merge is field-by-field, so the two changes merge. §6 says so; T11 checks it |
| `fs/` names a domain, not an owner | kept as a labelled placeholder; O1 |
| unamended neighbours: REVISION §10.1's 1:1 row, REPOS §7's foreign id in a commit record, BRIDGE-NIX §5, PACKAGE §3's fetch sentence | §10 |
| no rule for an entry below a file, or for case-insensitive materialization | §2 |

### DRAFT 2 → DRAFT 3 (first adversarial review)

DRAFT 2 said no tree carries an executable bit and named a folder by a derived, unstored tree of its blobs. The review
found that two outputs differing in a mode or a link would share a name (so the witness count would count disagreement
as agreement); that an unstored name cannot be fetched; and that fetching by name alone is the hash-to-bytes path F-6
forbids. DRAFT 3 kept the person's file as it was and gave software trees their own entries. It also reversed DRAFT
1–2's reading of the finding withdrawn as E4: that withdrawal is right for a person's file and wrong for a software tree.

### DRAFT 1 → DRAFT 2

DRAFT 1 bound the bare blob at a file's path in any tree used as a name, contradicting the disk bridge's L-1, and kept
names un-normalized for every tree. DRAFT 2 kept the stored records and derived a name.

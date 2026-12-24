# PROPOSAL — `APP-CONVENTION-FILE-BUNDLE`: one file entry for every file — its bytes, an executable flag, links and empty folders — and one name for each bundle

**Status:** DRAFT 9 — 2026-12-08, **amended the same day (b): W6, a blob that is not canonical is refused where a
bundle is named, and links are carried but never followed; amended 2026-12-09 (c): W5 refuses `.` and `..`, and the
name's derivation is numbered; amended 2026-12-11 (d): §2.4, a bundle's listing, so one directory is one fetch** (§11). **The convention is now `APP-CONVENTION-FILE-BUNDLE`. This document keeps its stem,
`PROPOSAL-APP-CONVENTION-SOFTWARE-TREE`, because other proposals cite it by that stem and by its section numbers, which
are unchanged.** DRAFT 9 makes the software tree of DRAFTs 5–8 the **one** file model: a person's folder, a repository's
version, a build's input and output and an app's payload are each a file bundle (§1). It states the criterion for what
an entry carries, renames the entries, and reverses DRAFT 8's reading that a person's file carries no executable flag.
DRAFTs 1–8 were written 2026-12-04; five adversarial reviews broke DRAFTs 2, 3, 5, 6 and 8. §11 records every change. It folds when two independent implementations compute one
bundle name for every fixture of §9 and merge it as §4 says (T1, T9, T11).

**Kind**: proposal · **Authority**: non-binding until folded · **Governed-by**: `SPECIFICATION-FORMAT.md`
**Audience**: whoever turns files into a bundle (a person's folder, a repository's contents, a build's input or output, a
package-store path, an app payload); whoever names, holds, merges or materializes one; whoever writes a bridge or a build
record over one.
**Tier:** applications (`specs/applications/`), an L5 convention (§1a). **Owner segment `app/file-bundle/`. Three
entry types, one derived name, one held prefix, one merge handler, and one derived listing (§2.4). No wire change, no change to `EXTENSION-TREE`.**

**Proposes:** a new `specs/applications/APP-CONVENTION-FILE-BUNDLE.md`, and amendments to the drafts §7 names.

**Rests on:** `ENTITY-CORE-PROTOCOL` §1.2 (home format), §1.4 (path segments) · `ENTITY-NATIVE-TYPE-SYSTEM` §2.4 (null
vs absent) and its validation levels (a peer may validate nothing) · `SYSTEM-ARCHITECTURE` §2 (the stack; Regime III
kept out of Regime I and II structure) · `SPECIFICATION-FORMAT` §8.4.4, §8.4.6 · `EXTENSION-TREE` §3
(the trie; the empty-root node; retention), §3.7.1 (a subset's root, rebuilt the same by every implementation), §6 ·
`EXTENSION-CONTENT` §1.2, §1.3, §2.1 · `EXTENSION-REVISION` §2.2, §2.3, §4.4.4 (*"mere absence is not deletion"*; the
apply-time translation), §4.4.18, §5.1–§5.3, §6.1 · `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` R16–R19 ·
`REVIEW-2026-11-29-THE-BUILD-SYSTEM-BRIEF-MAPPED-EIGHT-PARTS-ARE-ALREADY-SPECIFIED-AND-SIX-FINDINGS-BITE` §3.1.

**Configuration space:** no change.

**Terms:** file bundle — a set of bindings whose entries are §2's three types: a person's folder, a repository version's
files, a build's input or output, a package-store path, an app payload that is files
**Terms:** bundle name — a file bundle's name (§2.2): its trie root with deletion markers and redundant `directory`
entries removed, or, for a bundle whose root is a file or a link, that entry's hash
**Terms:** declaration — what a writer says about a file that does not change what the file does (when it changed the
content; its media type). Never in an entry (§1)

---

## §0 The problem, measured

**A build's input and output are each named by a bundle.** Two builders can be counted as agreeing only if one artifact
has one name for both, and two artifacts that behave differently have different names. A repository imported from git
and the same repository committed by our own tools are one source only if they have one name. **And a person's folder
of code is the same files as the repository it holds**: it is one bundle only if a file is one entry in both.

**Today every tool binds something different at a file's path**, read from source and from the drafts:

| | what is bound at a file's path | what is lost or added |
|---|---|---|
| one version-control prototype | an implementation-specific type with the whole file inline, unchunked | follows symlinks (stores the target's bytes); no mode |
| one browser builder | no tree: a source is a tar named by its sha256; inputs are sha256 over sorted `hash  path` lines | **keeps the paths that have any execute bit in a separate list** and re-applies it next run, because the person's files keep no mode; follows links when copying outputs out |
| a person's files, as drafted before DRAFT 9 | a file record `{content, size, ? media_type, ? modified_at}` | modes and links by design; `modified_at` from the disk, **so the same bytes are a different entity for every writer whose time differs** |
| a git import (`EXTENSION-REVISION` §10.1) | *"the bridge handler decides"* | undecided |

## §1 One model, by one criterion

⭐ **The criterion. An entry carries exactly what a materialized file system must reproduce for the files to behave the
same**: the bytes, whether a file may run, a link's target, and that an empty directory exists. **Nothing else is in an
entry.** A writer's declarations that do not change what the files do — when the writer changed the content, what media
type it is — **sit beside the binding**, in a record the convention that keeps the bundle defines; a time changes what an
incremental tool decides to redo, never what a file does, and the domain below fixes it to a constant for that reason.

**The domain converged on this model long ago**, and three independent systems recorded here arrived at it:

| system | an entry is |
|---|---|
| the Nix archive format (NAR) | a regular file (contents and **an executable flag**), a symlink (a target), or a directory of named entries — *"no mtime, no uid/gid, no permission bits beyond the executable flag"* (`PROPOSAL-EXTENSION-BRIDGE-NIX` §4.1) |
| git's tree object | a blob as `100644` or **`100755`**, a symlink `120000`, a subtree `40000`, or a submodule `160000` |
| the build-system brief mapped 2026-11-29 | *"regular-vs-executable bit only, symlinks preserved"* — recorded there as *"the THIRD independent arrival"* at the NAR node set (§3.1) |

**Three mechanisms fail without exactly this entry.**

1. **Agreement.** Two build outputs that differ only in whether `bin/tool` is executable, or only in whether
   `lib/libx.so` is a link to `libx.so.1`, behave differently on every system they are for. Under a name without modes
   and links they share one hash, and **a count of agreeing builders counts two disagreeing builds as two agreeing
   ones.**
2. **Confirmable correspondence.** A bridge joins a foreign name to ours. The join is confirmable only if a party
   holding the bytes can recompute both sides. **A git tree id cannot be recomputed from entries that do not carry the
   mode**, nor a NAR hash from entries without the flag.
3. **Deduplication.** Identical files are one entity whoever wrote them (`EXTENSION-CONTENT` §1.2; `tree = path → hash`).
   **A writer's time inside the entry makes the same bytes a different entity for every writer**, and the same folder a
   different bundle on each device that holds it. With declarations beside the binding, the bundle's name is the plain
   root of what is stored (§2.2) and two people's copies of one file are one entity.

**Why a person's file carries the executable flag (DRAFT 9 reverses DRAFTs 3–8).** DRAFT 8 kept a person's file without
the flag, *"because it is true of one device and false of the next."* That joined two facts that are not one: **whether
a disk can represent the bit**, and **what the writer said.** The flag is the writer's statement that the file is a
program, and it changes what the file does wherever it is materialized, so by the criterion it is in the entry. A host
that cannot materialize it — a browser, a file system without modes, an operating system that decides by a name's
extension — **keeps it in the entry exactly as it keeps a media type it cannot display**, and hands it on unchanged; a
host that can, applies it. A disk read is one source of the statement (§3), as a disk's time was one source of a writer's
time. Whether a file *runs* stays the runtime's decision when it is handed to an operating system: the flag records what
the writer declared, never that a host must execute it. **The cost of the old reading was measured**: a developer's folder
of code kept as the person's files lost its flags and links, and the builder of §0 kept a separate list of executable
paths to put them back.

**What a bundle does not carry, and whose it is.** Owner, group, times, setuid/setgid/sticky, extended attributes, file
capabilities, device files, a container layer's whiteouts. None is part of the model. Where a foreign format holds them (a
tar, an OCI layer, a VM's disk), **they are that system's, on the far side of the boundary**: the bridge that reaches it
keeps them in its own records. A producer meeting any of them reports it per item (§3). **A writer's declarations are the
keeping convention's**, beside the binding (for the person's files, `PROPOSAL-APP-CONVENTION-FILES` Amendment 14).

## §1a Where this sits, and why

**An L5 convention: a data model, which other L5 documents build on.** The bridges that carry a bundle to and from git
and Nix need it to lower and raise; the person's-files, repository, build and application conventions need it to say
what a folder, a version, a build and a payload hold. All of them are at L5, and they depend on this document there.
**L5 has its own dependency structure**: conventions already rest on one another (the repository convention on the
feed and reference conventions), and a bridge resting on a data-model convention is the same thing.

**It is not a system extension.** A system extension owns a `system/` segment and is something a peer runs
(`SYSTEM-ARCHITECTURE` §2, L2.5). A file bundle is a data model: no peer needs it to run. DRAFTs 6–7 placed it at L2.5 on
a reading of §2's *"applications build UP on the system, bridges reach OUT of it. Neither is built on the other"* as
forbidding a bridge to depend on a convention. That sentence says which way each faces, not what either may cite.

**Not a change to `EXTENSION-TREE`.** `tree = path → hash` binds any entity at a path, and §3.7.1 already gives any set
of bindings one root, rebuilt the same by every implementation. **A hashed file bundle is a core fact**; this document
defines only which entries a bundle is made of and the rules for one made of them.

**Why it is specified at all.** §0 measured four tools binding four different things at a file's path, and nothing in
the corpus says which is right, so nothing yet gives one bundle one name.

## §2 The entries

```cddl
file-bundle-file      = { type: "app/file-bundle/file",
                          data: { content: content-hash, ? executable: true } }
file-bundle-link      = { type: "app/file-bundle/link",      data: { target: bstr } }
file-bundle-directory = { type: "app/file-bundle/directory", data: {} }
```

- **[MUST]** `file.content` is the `system/content/blob` of the file's bytes (`EXTENSION-CONTENT` §1.2–§1.3).
  `executable` is written only when true. *One encoding per state.* **The type declares what `null` means for it:
  nothing — `executable: null` is refused, not read as absent** (`ENTITY-NATIVE-TYPE-SYSTEM` §2.4 reads a null optional
  field as absent *"except where the field's definition says what null means"*, and a null hashes differently).
- **[MUST]** `link.target` is the link's target **as bytes**, exactly as the source holds it, and is never resolved
  or followed by any party that produces, binds or materializes it.
- **[MUST]** A producer binds `directory` **only** at the path of an empty directory, and never at the bundle's root.
  Every other directory is inferred from the paths below it. *A merge can leave a `directory` with bindings below it;
  the name, and everything done to the bundle as a whole, ignores it (§2.2), so it is redundant, not ill-formed.*
- **[MUST NOT]** An entry carry anything else: no time, owner, other permission bit, attribute, media type, size or
  name. **The path is the name** (`tree = path → hash`); a file's size is its blob's `total_size`.
- **[MUST]** `file.content` is the **canonical blob** of the file's bytes: `chunking: 1`, `chunk_size` 1 MiB, and the
  chunk list `EXTENSION-CONTENT` §3.6.3 yields from those bytes
  (`PROPOSAL-ONE-CHUNKER-FOR-ALL-CONTENT-SO-THE-SAME-BYTES-ARE-ONE-BLOB-WHOEVER-WROTE-THEM`), so one file's bytes are one
  blob whoever produced them. **The rule binds whoever writes a `file` entry, at the write**, including a write into a
  bundle that is kept rather than produced (§3's last row): every write of a file into a person's folder is a production
  of that entry. A writer holding a blob made otherwise re-chunks it before binding. W6 (§2.1) is the check.
- **[MUST]** A path segment is the name the source gives, when `ENTITY-CORE-PROTOCOL` §1.4 admits it. **[MUST NOT]** A
  producer normalize or case-fold a name. *Whether a segment may contain `*`, which §1.4 reserves for grant patterns,
  is O5.*

> **Why a producer does not normalize names, and where a convention may.** Bundles are materialized by tools that
> reference files from inside other files, spelled in the source's own bytes, and git and NAR both keep names as bytes.
> Normalizing would also collapse a bundle holding the composed and decomposed spellings of one name into one entry,
> which is a different bundle. **A convention that keeps bundles under its own prefix may pin a name form for what is
> bound there** — the person's files pin NFC, because a person's folder travels between disks that disagree about names.
> A bundle placed there whose names are not in that form is renamed on placement, its production reports each name as
> lowered (§3.2), and it is a different bundle from its source. *The seam is stated.*

### 2.1 A well-formed file bundle

**A bundle is a set of bindings.** A convention that keeps one under a prefix names any reserved name under the prefix
that is not part of it — the person's files reserve their folder record and everything below it — and every rule here
reads the bundle as the bindings that remain. Deletion markers in a version's trie are not bindings of the bundle (§2.2)
and are ignored here. A set of bindings is a **file bundle** only if all of these hold:

| # | rule |
|---|---|
| W1 | every binding is one of §2's three entry types |
| W2 | every entry has exactly its type's fields: no other key, no `null`, no `executable: false` |
| W3 | nothing is bound below the path of a `file` or a `link` |
| W4 | no `directory` is bound at the root |
| W5 | every path segment is admitted by `ENTITY-CORE-PROTOCOL` §1.4, **and is neither `.` nor `..`** |
| W6 | every `file`'s `content` is a canonical blob (§2): it declares `chunking: 1` and `chunk_size` 1 MiB, and, **where the checking party holds the file's bytes**, its chunk list is the one §3.6.3 yields from them |

**[MUST]** A party that **names, holds, raises or materializes** a file bundle checks W1–W5 first and **refuses** a
set that fails any of them, with an error naming each failing path and rule. It writes nothing else: the refusal is
the report. *This is where the check lives because nothing earlier makes it:* a tree `put` binds any entity, a peer may
validate no type at all, and a merge works one path at a time (§4).

**[MUST]** A party that **names or holds** a bundle (§2.2, §2.3) checks W6 and refuses as above. A party that **raises
or materializes** one reports each W6 failure per path and proceeds: the bytes are correct, and only the name is at
stake.

> **Why W6 refuses, and does not derive a name over re-chunked bytes.** A name computed over a canonical chunking the
> holder does not hold commits to chunks nobody holds. §2.3's held prefix would not be rooted at the name, §6's closure
> under the name could not be fetched from anyone, and a fetcher could not check what it received against the name
> without re-chunking every file. Two stored states would answer to one name. **Nor does a receiver re-chunk on
> receipt:** it would hold, under the bundle, a blob its writer never bound, and its copy of the folder would stop
> being the writer's.
>
> **The repair is a write.** Any party with write authority over the bundle's prefix that holds the bytes rebinds the
> path to the canonical blob, an ordinary write that reaches every holder as any edit does. Canonical chunking is
> deterministic, so two parties repairing one path at once write one entry, and the merge has nothing to resolve.
>
> **A party holding the entries and not the bytes checks the declared pair only.** A chunk list that declares the
> canonical pair and splits otherwise is named by such a party and refused by the first that holds the bytes. Its name
> is still a correct commitment to the chunks it names: a lying split can give one set of files two names, never two
> sets of files one name.

### 2.2 The bundle name

**[MUST]** A file bundle's **name** is:

- for a bundle rooted at a directory: the root `EXTENSION-TREE` §3.7.1 rebuilds over its bindings **with every
  `system/deletion-marker` binding, and every `directory` entry that has a binding below it, removed**. An empty bundle's
  name is `EXTENSION-TREE` §3's empty-root node;
- for a bundle that is **one file or one link** (a NAR whose root is not a directory; a build whose output is one file):
  **that entry's hash**.

**No other projection.** An entry carries only behaviour (§1), so nothing inside one is ignored.

**Why the markers are removed.** A version's trie carries a deletion marker at every path deleted since any ancestor,
carried forward (`EXTENSION-REVISION` §6.1); the live tree never holds one (§4.4.4's apply-time translation). So two
versions with identical files and different deletion histories have different version roots. **The version root is
the history's identity; the bundle name is the files'.**

**Why a redundant `directory` is removed.** One side of a merge deletes the last file in `d/` and its producer binds
`d → directory`; the other adds `d/g`. No path changed on both sides, so the merge is clean, and git merges it cleanly
too. With the entry removed from the name, both peers reach one name with nothing to resolve.

**[MUST] A bundle as a whole is the bindings its name is computed over.** Raising a bundle into another system,
serializing it, handing it on and materializing it (§5) work on those bindings, never on a version's trie as it stands:
a deletion marker, a redundant `directory` or a reserved name (§2.1) is never raised, serialized or written. *Otherwise a
version holding `d → directory` and `d/g` would raise two entries named `d`, which git and NAR both reject, and a raiser
that dropped one would reach a different id from one that did not.*

**[MUST] Disposition: derive-to-meet** (`SPECIFICATION-FORMAT` §8.4.6). Two parties compute a bundle name independently
and must reach one value, so it is computed in the **floor content-hash format**, over floor hashes all the way down:
each binding's hash is the floor hash of its entry, a `file` entry's `content` is the floor hash of its blob, and the
blob's chunk references are floor hashes of its chunks. A SHA-256-home peer computes this over what it holds. A peer
of another home format re-derives the closure in the floor format to compute the name and stores nothing in that
format (`ENTITY-CORE-PROTOCOL` §1.2: a peer's persistent state is uniformly its home format). **[MUST]** Computing a
bundle name therefore requires floor support; a peer without it cannot name a bundle and says so rather than naming one
in its home format.

**[MUST] The derivation is numbered, and this document defines derivation 1.** A bundle name depends on four things:
the entry types (§2), the blob shape (`EXTENSION-CONTENT` v3.9), the canonical chunking (W6) and the projection above.
**Any change to any of them is a new derivation with its own number**, and from that change on every record that carries
a bundle name carries the number it was computed under; a name carried with no number is derivation 1. **Names under
two numbers are never compared.** A name computed before `EXTENSION-CONTENT` v3.9 is no derivation's: it is scratch, and
nothing published carries it. *Otherwise one set of files carries two names that look alike, and a reader of build
records (`PROPOSAL-EXTENSION-PACKAGE` A4-2) reads the difference as a non-deterministic build.*

### 2.3 Holding a bundle by its name

A bundle name's trie is not, in general, any version's trie, and *"trie nodes not referenced by any version entry or
tracked root MAY be garbage-collected freely"* (`EXTENSION-TREE` §3). A name nobody holds cannot be fetched.

**[MUST]** A party that **names** a file bundle to anyone else — in a build record, in a correspondence, to a party
it asks to run work over it — holds it:

- **a bundle whose root is a file or a link** (§2.2's second case): the entry is bound at
  **`app/file-bundle/held/entry/{name_hex}`**;
- **a bundle rooted at a directory**, however few entries it has: its entries are bound, marker-free and without
  redundant `directory` entries, under **`app/file-bundle/held/tree/{name_hex}/`**, and that prefix is committed
  as a version with no parent. The version has no markers, so its trie is the bundle's, and its nodes are retained as a
  version's are — which `EXTENSION-TREE` §3 makes a SHOULD; **[MUST]** a holder retain them while it names the bundle.

The obligation covers a bundle **named as a whole** — a build's output or input, a chain's root, a correspondence for a
root. A subtree named only in a correspondence is satisfied by holding its root, through which it is reached.

**Which half is which** (`SPECIFICATION-FORMAT` §8.4.6). The `{name_hex}` segment is **derive-to-meet**: the floor
name, so a fetcher holding only the name finds the prefix. Everything held there — entries, blobs, trie, version — is
the holder's **home format**. On a SHA-256-home peer the held trie's root is the name; on any other, a fetcher checks
what it received by recomputing the floor name over it, and so reads the holder's format.

**Which routes work in which formats.** A read of the held prefix works from any holder. A substitute fetch
(`EXTENSION-SUBSTITUTE` §7.1) verifies bytes against the hash asked for, so **it reaches a held bundle only from a holder
whose home format is the floor**. A one-file form (§6) rooted at the name is emitted by a non-floor holder by
re-deriving the closure in the floor format **for that emission only**, storing none of it.

**[MUST]** Reading a held bundle is a read of that prefix, authorized as any read is. **Knowing a name authorizes
nothing.**

⚠ **A published name publishes a commitment to exact contents.** A party that can guess a private source can confirm
the guess offline against a name in a published record. Naming a private source in a published record is a
publication act, and a party offering to do it says so.

### 2.4 A bundle's listing — one directory in one fetch *(amendment (d), 2026-12-11)*

**Why it exists.** A bundle's trie is keyed by hash bits, not by path (`EXTENSION-TREE` Appendix B), and a directory is
inferred, never bound (§2). So a reader holding a bundle's root and asking *"what is in `src/net/`?"* walks the whole
bundle. Measured on a statically published repository: one 16-file directory cost **1 → 601 fetches and 1 KB → 298 KB**
as the repository grew 16 → 4096 files, while a point read of a known path stayed at 2 → 4 (`PROPOSAL-APP-CONVENTION-REPOS`
§13.4). A path the reader knows is cheap, and a directory it wants to browse is not. Browsing a repository, a release
payload or a build output on a site is that second case.

**A listing is derived from the bundle, so it designs no authority.** It is a function of the bindings the bundle name
is computed over (§2.2: markers, redundant `directory` entries and reserved names removed), and of nothing else.

```cddl
file-bundle-listing = { type: "app/file-bundle/listing", data: {
  ( entries: [* listing-entry] //       ; a directory of at most 1024 children, sorted by name
    pages:   [2* content-hash] ) } }    ; a larger one: its pages, in order
listing-entry = listing-file / listing-link / listing-dir
listing-file = { name: tstr, content: content-hash, size: uint, ? executable: true }
listing-link = { name: tstr, target: bstr }
listing-dir  = { name: tstr, listing: content-hash }
```

- **[MUST]** A directory's listing holds one entry per child: a `file` entry as `listing-file` (`content` and
  `executable` as the entry has them, `size` its blob's `total_size`), a `link` entry as `listing-link`, and a
  directory, bound empty or inferred, as `listing-dir` naming **that directory's listing**. **[MUST]** Entries are
  sorted by `name` in bytewise order of its UTF-8 encoding, and each name occurs once. An empty directory's listing is
  `entries: []`; so is an empty bundle's.
- **[MUST]** A directory of more than 1024 children carries `pages` instead of `entries`: each page is a listing whose
  `entries` are the next 1024 children in order, the last page holding the rest. **[MUST NOT]** A page carries `pages`,
  and a listing carries both fields. *A fixed split makes the listing one value whoever computes it. An insertion
  rewrites that directory's later pages, never another directory's.*
- **[MUST]** A listing names its children's listings by hash, so **a listing's root is a commitment to the whole
  bundle's paths, as a git tree id is.** Two versions that differ in one file at `a/b/c` differ in three listings
  (`a/b`, `a`, the root) and share every other.
- **Disposition: hold-and-fetch** (`SPECIFICATION-FORMAT` §8.4.6), in the holder's home format. Two parties of one
  home format compute byte-identical listings from one bundle, which makes a listing **re-computable by anyone who
  holds the bundle**: a check, a second publisher, or an aggregator produces the same root or has found a
  disagreement.
- **[MUST]** A holder that publishes a listing binds its root at **`app/file-bundle/listing/{name_hex}`**, `{name_hex}`
  the bundle name (derive-to-meet, as §2.3's), and retains every listing reached from it while it is bound.

**[MUST NOT] A listing is the authority for what a bundle holds.** The bundle's trie is. **[MUST]** A reader that finds
a listing disagreeing with the trie at any path discards that listing and walks the trie. **[MUST]** A reader that
presents a file it reached through a listing as a file **of the bundle**, rather than as listed, has checked it: the
hash of the entry the `listing-file` spells is the hash the trie binds at that path, one point lookup. **[MUST NOT]**
A reader rejects a bundle because a listing omits a path.

> **Why non-authoritative, and why that costs nothing.** A listing that omits a path cannot be told from one that is
> complete without walking the trie, which is the cost the listing exists to avoid. So it is held to what
> `PROPOSAL-APP-CONVENTION-REPOS` §5.2 holds the log to: a reader that needs completeness walks, and gets the same
> answer slower. What a listing cannot do is put a file into a bundle. The point lookup refuses it, and the party
> that signed the listing's record (REPOS §13a) is provably wrong at that path.

**Not `EXTENSION-SUBSTITUTE` §2.4's `path_index`.** That index is flat, path → hash over a whole tree, so one directory
still costs the whole map. It describes the publisher's **current** tree under a `seq`, so it cannot list a directory at
a tag. A listing is per directory, per bundle, and immutable.

**A listing is not part of the name.** §2.2's derivation is unchanged: no entry, blob, chunking or projection moved, so
this amendment needs no new derivation number. A bundle with no listing is unchanged.

## §3 Producing a file bundle — by whoever holds the information

**Each bundle is produced by the party that holds the information it encodes.** None of this is a new operation: each
case is content ingest, tree binds and, where §2.3 applies, a commit.

| source | how each part is produced |
|---|---|
| **a file system read directly that keeps modes** — a mounted directory, a person's folder's mount included (⚠ *2026-12-13: a root of `EXTENSION-HOST-FILESYSTEM`, to which a folder is linked, `PROPOSAL-EXTENSION-HOST-FILESYSTEM-THE-HOST-S-DIRECTORIES-AS-ROOTS-THE-OWNER-NAMES-AND-THE-FILESYSTEM-SURFACE-RE-HOMED` §15; the flag and mode-keeping write this row owes are owed there*); the file system a run wrote its output to | bytes from the files; `executable` from a **fresh stat**, by §3.1, **on a file system the producer has probed and found to keep modes** (as git's `core.fileMode` probe does: set a bit, re-read it); a file system that does not (FAT, many network and sync mounts) is the next row; each link **as written** (**[MUST NOT]** a producer follow a link); each empty directory as `directory`; a hard link as a second `file` over the same blob (NAR has no hard links, so the two routes agree). *A cached mode is not a source: a cache may be stale* |
| **a source that keeps no mode** — a file system the probe finds does not keep modes; a browser's file picker; an upload | bytes and names from the source; `executable` **from the parent bundle** — the bundle the new one is committed on top of — for a path it already holds, **whether or not the content changed**; otherwise not set, and the path is reported *flag unknown* (O2) |
| **a foreign format** — a git tree, a NAR, a tar | **its bridge**, which lowers to §2 and reports what §2 cannot carry. The lowering table is the bridge's |
| **a bundle already kept as one** — a person's folder (`PROPOSAL-APP-CONVENTION-FILES` Amendment 14), a repository's version | **nothing is produced**: its bindings, less its keeping convention's reserved names, are the bundle |

**[MUST]** Every producer refuses or reports, per item, what its source holds that §2 cannot carry, and **[MUST]**
report per path which source a flag came from where §3's second row applies. **[MUST]** A producer reading a file
system that normalizes names (one that stores names decomposed, or folds case) reports per path that the name may not
be the source's: two producers reading one source through two such file systems can name it differently, and the
report is how that is told from a different bundle.

> **The parent-bundle rule is git's behaviour where a file system cannot report modes** (`core.fileMode=false`). It
> keeps a write from a source that cannot report modes from clearing a flag the bundle holds: a person editing a script
> in a browser, or a sync client on a disk without modes, writes new content and the flag stays (§4). **A folder edited
> on two devices keeps one bundle name** as long as each write starts from the last bundle **and every write into a
> mounted copy keeps the file's mode** — a writer that replaces a file (write a temporary, rename it over) must carry the
> mode across, or the mounted device's next stat clears it. The first production of files never held as a bundle, from a
> source that keeps no mode, can differ from one produced where they are mounted, and the report says so.

### 3.1 Which bit is "executable"

**[MUST]** Where a file system's mode is read, `executable` is set **if and only if the owner-execute bit is set.**
*Measured for git: files at `0744` and `0700` are recorded `100755`; at `0654`, `0645` and `0611`, `100644`.* That NAR
uses the same rule is unverified here (O6). A builder that tests "any execute bit" — as the deployed builder in §0 does —
produces a different bundle for a file at `0611`, so the rule is pinned rather than left to the tool.

### 3.2 The report, and a lossless production

A producer's **report** lists, per path: what was dropped (an owner, a time, a mode bit other than owner-execute), what
was refused (a device, a FIFO, a socket, a name §1.4 does not admit), what was lowered to §2 from a non-canonical
spelling of the same entry or to a keeping convention's name form (§2), and, under §3's second row, where the flag came
from.

**[MUST]** A production whose report lists **nothing dropped, refused or lowered** is **lossless**: the source is
reproducible from the bundle. Any other production is not, and the report is the record of why. *What a bridge may
claim about recomputing a foreign name from our entries rests on this* (§7, the bridge-pair row).

## §4 Versions and merges

**[MUST]** A file bundle may be held in a revision-versioned prefix, and **a version's bundle name is §2.2's, computed
from its trie.** A version holding a bundle carries `EXTENSION-REVISION`'s deletion markers **however it was produced**:
a producer writing versions directly, with no live tree to diff, emits them as §6.1 would (§4.4.4, *"mere absence is not
deletion"*; for a version with several parents, `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` R18). **[MUST]** A write
that changes a `file`'s content in a live prefix holding a bundle keeps its `executable`; a write that changes only
`executable` is a write.

**REVISION's merge is per path and type-agnostic** (§5.1: *"two entities with different types but overlapping fields
can still merge"*). Unaided, it breaks W1–W4 two ways:

1. **At one path.** A `file` merged with a `link` joins their fields into one entity of `local`'s type; a field one
   side removed is written as `null` (R17). Both fail W2.
2. **Across paths.** One side replaces the directory `a/` with a file at `a`; the other adds `a/y`. No path has two
   changes, so nothing conflicts, and the result has a file below a file. It fails W3. *Git reports this as a
   file/directory conflict; a merge that looks at one path at a time cannot see it.*

**The merge handler.** **[MUST]** The convention's merge handler, at the handler path `app/file-bundle`, answers
`EXTENSION-REVISION` §5.3's `merge` with one of R16's three results:

| `local`, `remote` | answer |
|---|---|
| two bundle entries of **different** types (a `file` against a `link`) | **conflict** |
| two bundle entries of **one** type | until R17 folds: **resolved**, by §5.2's field merge with a field whose merged value is absent **omitted**, and a field both sides changed differently a conflict. Once R17 folds: **not applicable**, since REVISION's default then does exactly this |
| any pair with a side that is not a bundle entry — a deletion marker, another family's type | **not applicable** |

One side setting `executable` and the other changing `content` merge into one entry carrying both, as git merges a mode
change and a content change. The rule is symmetric in `local` and `remote`, so it meets §5.1's commutativity
requirement. *Answering* not applicable *wherever it adds nothing is what leaves the peer's per-path merge configs (a
`*.lock` rule, `deletion-wins` on a secrets path) and `deletion_resolution` in force: a per-type config is consulted
before them (§5.1).*

**[MUST]** A peer that holds file bundles in a revision-versioned prefix writes, through `merge-config` (§4.4.18), a
per-type merge config for each of the three entry types with `strategy: "handler"` naming this handler (§2.3, §5.1:
merge *"is configured, not auto-discovered"*). **A strategy passed on the `pull` itself outranks the cascade for that
merge** (§4.4.8), so where a keeping convention passes one — the person's files do — this handler is not consulted: under
`keep-both` a cross-type pair keeps both entries whole, and under `three-way` it joins them and the check below refuses
the result. *That convention holds the question* (`PROPOSAL-APP-CONVENTION-FILES` Amendment 14).

⚠ **What this rests on that is not in place, and the rule is written against it.** **R16:** today a handler's
*not resolved* falls through to the default three-way merge and there is no *not applicable*; until R16 folds, the
cross-type refusal is not effective. **R19:** `deletion_resolution` has no site in the merge pseudocode, so an
implementation that follows it sends an edit-against-delete to this handler; the handler's *not applicable* is the
answer that lets R19's ordering decide. **§5.3 dispatch** is specified and, by §2.3's own record, built by no
implementation yet.

**[MUST] After every merge into a prefix holding a file bundle**, the party that merged checks the resulting version
against W1–W5 before it names, holds, raises or materializes it, and refuses as §2.1 says. With redundant `directory`
entries ignored by the name, the case left is **an entry below a file or a link** (one side makes `a` a file, the other
adds `a/y`), which no per-path merge can see; git reports it as a conflict. The version is not a bundle until a
later version repairs it; *whether REVISION should make the check itself is O11.*

*Two content changes to one file still conflict, where git would merge the text. That is REVISION's existing gap for
file bytes, addressed by its `handler` strategy, and not introduced here.*

## §5 Handing a bundle to another party, and materializing it

- **[MUST]** A party asking another to run work over a file bundle hands it **by name**, held per §2.3 where the
  receiver may read it. The receiver records that name as its input, so the name it records is the bundle it read.
- **[MUST]** A party handing back a bundle it produced hands **entries**, flags and links included, or holds them per
  §2.3 and hands the name. *A write of plain files into a store that keeps no mode is not that exchange: the flag is
  lost, which is why the deployed builder in §0 keeps a separate list of executable paths.* A person's folder is not such
  a store: it keeps entries (§3's last row).
- **[MUST]** A party **materializing** a file bundle writes each `file` with its flag where the target file system
  has one, each `link` as a link, and each `directory` as an empty directory; refuses a bundle that is not well-formed
  (§2.1); and **reports a name collision** on a file system that cannot hold two names apart (case, normalization)
  rather than letting one file overwrite another. A target that cannot hold a flag or a link reports each it could not write.
- **[MUST]** A party materializing a bundle, or reading a mounted one (§3), **never follows a link on the disk**: it
  reads a link as a link, and it writes no file through a link, removing a link that a later version replaces with a
  directory before creating the directory. **A host MAY decline to write a link whose target leaves the bundle's root**,
  and reports each one; the link stays in the bundle unchanged, so the name does not move.

> **Why this is enough for containment, and refusing links is not needed.** A link is dangerous to the host that
> follows it: a read that follows one copies bytes from outside the folder into it, and a write that follows one writes
> outside the folder. Never following closes both, and W3 already forbids an entry below a link. **Refusing to carry
> links would lose them from every developer's folder** (§1, the measured cost) to defend against a reader that this
> rule already forbids. What remains is the person's own programs following a link on their own disk, which is what
> any checkout of a repository holding a link does.

## §6 A file bundle's closure

**[MUST]** The closure of a file bundle is its trie nodes, its entries, every `file`'s blob, and every blob's chunks.
A one-file form carries all four, canonically encoded, with the bundle name as its root.

`tree:extract` over the prefix a bundle is held at returns the trie nodes and the entities bound at the leaves
(`EXTENSION-TREE` §6.2) — the entries — and **neither their blobs nor the chunks**. A one-file form is assembled by the
holder from that envelope plus the blobs and chunks.

## §7 What each draft takes on

**Every draft that says *software tree*, *tree name* or `app/software-tree/` reads *file bundle*, *bundle name* and
`app/file-bundle/`, and `symlink` reads `link`. Its mechanics do not change.** The rows say what else each takes on.

| draft | change |
|---|---|
| `PROPOSAL-APP-CONVENTION-FILES` | **Amendment 14: a person's folder is a file bundle.** Its files are §2's entries, bound directly; `app/files/file` and `app/files/directory` retire; `media_type` and `modified_at` move to a declaration beside the binding; the flag and links travel; its Q2 and Q10 (this document's O4) close. The disk bridge's statement of §3's mounted row: a fresh stat, never its stat-cache (`DOMAIN-LOCAL-FILES` v1.5 §10.1 keeps `mode_bits` behind a hit predicate); links found by walking the mount, since the disk bridge indexes none (§1.1 scope); **a write into a mounted file keeps its mode**, including a write that replaces the file |
| `GUIDE-PEER-CONCERNS-AND-NAMESPACES` §4.1b | **the closed `app/` set gains `app/file-bundle`**, declared by this convention: the held prefix (§2.3) and the merge handler (§4) are at it, and an application claiming that app-id would write over them |
| `PROPOSAL-APP-CONVENTION-REPOS` | a repository's versioned prefix holds a file bundle (§4); its bundle is §6's closure; *"the importer writes no commit record"* is REPOS's rule alone (§3.3.1 already implies it); nothing in it depends on a bridge's records; a source name is §2.2's |
| `PROPOSAL-EXTENSION-PACKAGE` | **an L5 convention**, target `APP-CONVENTION-BUILDS`: `attested`, `source_ref` and every input are bundle names (§2.2); a one-file output or input is its `file` entry, a bare blob only for content that is not a file; the kind name's prefix matches its owner (`EXTENSION-ATTESTATION` §3.2); **the count of agreeing builders is defined there**, so it depends on no bridge document; O9 moves there |
| `PROPOSAL-APP-CONVENTION-APPLICATION` | its Amendment 6's payload that is files is a file bundle |
| `PROPOSAL-EXTENSION-BRIDGE-GIT` | lowers to `EXTENSION-REVISION` versions holding §2 entries, and rests on this convention for them; the git lowering and raising tables (modes, `40000` for a subtree, the empty tree, non-canonical spellings reported) move in from DRAFT 5 §3–§4; **imports emit deletion markers** (§4); object retention is its own MUST; its own ingress record; O3 for submodules |
| `PROPOSAL-EXTENSION-BRIDGE-NIX` | the NAR lowering (one-to-one) moves in; §4.1's flag is `file.executable`; §5's *"mode bits … no NAR analog"* narrows to §1's list; inputs and outputs are bundle names |
| the bridge-pair model | a correspondence's `entity_kind` gains `file-bundle`, distinct from a version root; **a bundle correspondence is recomputable iff its lowering was lossless (§3.2)**, else it is checked against the retained foreign bytes; a chain's root is a held bundle name (§2.3); the count of agreeing builders is cited from PACKAGE |
| `EXTENSION-REVISION` | **§10.1's git mapping moves out with §10.2** into the git bridge, which already supersedes §10.2: REVISION is a system extension and cannot name a convention's entry. R16–R20 filed in `PROPOSAL-REVISION-MERGE-DELEGATION-AND-CASCADE` |
| the app↔host contract | a runner is handed a bundle by name and hands entries back (§5); the requests themselves are that contract's to spell (O8) |

## §8 What each rule rests on

| § | rule | rests on |
|---|---|---|
| §1 | the criterion: an entry is behaviour; declarations beside it | what a materialized file system reproduces; the domain's converged model; content dedup |
| §2 | three entry types | `EXTENSION-TREE` §3 bind; `EXTENSION-CONTENT` §1.2, §2.1 |
| §2.1 | well-formed, checked by every party that uses a bundle | the W rules; nothing earlier checks (a peer may validate no type) |
| §2.2 | the bundle name, floor, all the way down | `EXTENSION-TREE` §3.7.1 and §3's empty-root node; REVISION §6.1's markers; SPEC-FORMAT §8.4.6 |
| §2.3 | a named bundle held at a prefix keyed by its name | `EXTENSION-REVISION` commit; `EXTENSION-TREE` §3 retention; core §1.2 |
| §2.4 | a listing per directory, derived from the bundle; never the authority | content put and get by hash; tree put at a keyed path; one `EXTENSION-TREE` point lookup to check an entry. Rung 2, a computation over §2.2's bindings; no operation, no wire form |
| §3 | one producer per source; the report; lossless | content ingest, tree put, a stat, the parent version's trie |
| §4 | markers on every version; the merge handler; the check after a merge | REVISION §4.4.4, §4.4.8, §5.1–§5.3, §6.1, §4.4.18; R16–R19 |
| §5 | a bundle handed by name; entries handed back; materializing | §2.3; a read under the receiver's grant |
| §6 | the closure | `EXTENSION-TREE` §6.2; `EXTENSION-CONTENT` §2.1–§2.2 |

**One new design: the entries and their rules (§2–§2.1). One handler operation, which is REVISION's `merge`.**

## §9 Conformance — what a check must discriminate

| # | check |
|---|---|
| **T1** | ⭐ **two implementations given one fixture compute one bundle name** — the fixture as entries, and as a file system each reads directly. It holds an executable file, a link, an empty directory, and a name with a decomposed character |
| **T2** | ⭐ **two bundles that differ only in one file's executable flag have two names** — as bundles, as single files, and as a person's folder |
| T3 | an entry carrying `executable: false`, `executable: null` or an extra key is refused; an entry below a `file` is refused; a `directory` at the root is refused — by each of: naming, holding, materializing |
| T3a | a bundle with a `directory` at `d` and a file at `d/g` has the same name as the bundle with only `d/g` |
| T3b | the same version materialized writes `d/g` and nothing else at `d`; its one-file form carries no entry at `d` (§2.2) |
| T4 | a link's target is stored as bytes, never followed; a link pointing outside the bundle stays a link; a non-UTF-8 target round-trips |
| T5 | a bundle holding the composed and decomposed spelling of one name keeps two entries; materializing it on a file system that cannot hold both reports the collision |
| T6 | a file at `0611` is not executable and one at `0744` is, from every producer reading a file system that keeps modes; a producer on a file system that reports every file `0755` probes, finds it does not keep modes, and takes flags from the parent bundle |
| T7 | two versions with the same files and different deletion histories — one committed from a live tree, one written directly by a producer that emitted markers — have **one bundle name and two version roots** |
| T8 | a folder edited on its mounted device and from a source that keeps no mode, each write starting from the last bundle, with every write into the mount keeping modes, keeps every flag; a first production from a source that keeps no mode reports *flag unknown* per path |
| **T9** | ⭐ a SHA-256-home and a SHA-384-home implementation compute one bundle name for one fixture, the second storing nothing in the floor format |
| **T11** | ⭐ one side sets `executable`, the other edits `content`: the merge yields one entry carrying both |
| T11a | a `file` on one side and a `link` on the other at one path: a conflict entity, never a joined entry *(drivable once R16 folds)* |
| T11b | one side clears `executable`, the other edits `content`: the merged entry carries the new content and omits `executable`, never `executable: null` |
| T11c | one side replaces a directory with a file, the other adds a path below it: the merging party refuses to name that version, naming both paths |
| T11d | one side deletes the last file in `d/` (its producer binds `d` as `directory`), the other adds `d/g`: no conflict, and the merged version's name equals the bundle with only `d/g` |
| T11e | an edit against a delete at a bundle path with no per-path config: `deletion_resolution`'s default keeps the edit, whether the pair reaches the handler (which answers *not applicable*) or R19's step decides it first *(drivable once R16 and R19 fold)* |
| T12 | a bundle's one-file form is walked to every chunk with no further fetch; an `extract` envelope alone is not that form |
| T13 | a party asked for a held bundle by a requester with no read grant on its prefix does not serve it |
| T14 | a party that named a bundle serves it from its held prefix after the version it came from has moved on; a bundle whose root is a file from `held/entry/`; **a directory holding one file** from `held/tree/`, its path kept; an empty bundle's name is the empty-root node |
| T15 | a party handed a bundle by name records that name as its input; an output handed back as entries keeps its flags, and the same output written to a store that keeps no mode does not |
| T16 | a production that dropped an owner, or lowered a non-canonical spelling or a name to a keeping convention's form, is reported as not lossless; one that did none of these is lossless |
| T17 | a SHA-384-home holder serves a held bundle to a reader of its prefix, refuses nothing it holds, and emits a one-file form rooted at the floor name without storing a floor copy |
| **T18** | ⭐ **a person's folder and the same files produced from a mount or lowered from a git import have one bundle name**, the folder's reserved names excluded; an executable file and a link in the folder travel to a second host and are materialized there with their flag and as a link |
| **T19** | ⭐ **two writers who write the same bytes at different times bind one entry**, and two folders holding only that file have one bundle name |
| **T20** | ⭐ a bundle whose file's blob declares another pair (`chunking: 0`, or `chunk_size` 4 MiB), and one whose blob declares the canonical pair over a different split of the same bytes, are each **refused by a party that names or holds it**, naming the path and W6; a party materializing either writes the bytes and reports the path |
| T21 | two parties repair one W6 failure at once: each writes the canonical blob, the merge has nothing to resolve, and the merged version's name equals the bundle written canonically from the start |
| T23 | a bundle with a path `a/../../x`, one with `a/./b`, and one with a segment `..` alone: each refused by a party that names, holds or materializes it, naming the path and W5; nothing is written outside the root |
| **T24** | ⭐ **two implementations of one home format compute one listing root for one bundle**, for T1's fixture and for a directory of 1025 children, which is two pages split after the 1024th name; two versions with one bundle name have one listing root |
| T25 | a listing carrying both `entries` and `pages`, a page carrying `pages`, or entries out of order or repeated: refused by a reader, which walks the trie |
| T26 | a listing naming a file the trie does not bind, or a wrong `content`: a reader presenting the file as the bundle's checks it, finds the disagreement, discards the listing and walks; it never shows the extra file as the bundle's |
| T27 | a bundle changed at one path three directories deep has exactly three listings its parent version's bundle does not |
| T22 | a version binds `A` to a link pointing outside the root; a later version replaces it with a directory and binds `A/x`; a third bundle binds a link `A` and a file `a/x`. Materialized on a file system that folds case, and on one that does not: **no byte is written outside the root**, the case-fold collision is reported, and the name is unchanged by any declined link |

**The routes are the bridges' checks.** That a git import and a NAR lowering of one fixture reach T1's name, that a
bundle raised to git from entries alone reproduces its tree ids, and that NAR → bundle → NAR reproduces the NAR hash are
each bridge's conformance, against this document's name.

⛔ **Not ratifiable on prose.** T1, T2, T9, T18, T19 and T20 are claims about what a name resolves to; only runs between
implementations settle them. **The honest state: authored; not yet exercised.**

**How T9 and T17 are driven.** An implementation whose home format is fixed per process drives T9 by running at a
SHA-384 home and comparing its floor name with **another implementation's** SHA-256 name; two processes of one code base
would be one oracle measuring itself. T17 needs a holder serving at a non-floor home to a reader; it is not part of the
fold, and is settled by the first deployment that has one.

**The names this convention fixes are computed in the blob shape of `EXTENSION-CONTENT` v3.9**
(`PROPOSAL-THE-BLOB-CARRIES-ITS-CHUNK-SIZES-…` R1 and the one-chunker proposal, one cutover). A fixture corpus computes
its names in that shape from the start, so nothing it pins is computed twice.

## §10 Open questions

| # | question | settled by |
|---|---|---|
| ~~O1~~ | **Settled: an L5 convention (§1a)**, at `app/file-bundle/` since DRAFT 9. DRAFT 5 settled it at L5; DRAFTs 6–7 moved it to L2.5 on a misreading of `SYSTEM-ARCHITECTURE` §2 | — |
| O2 | A first bundle from a source whose modes were never observed: produce with *flag unknown* (as drafted), or refuse? | the first build of files uploaded from a source that keeps no mode, which needs a flag |
| O3 | May an entry name another bundle (a git submodule; a store path referring to another)? Refused or reported until then | a source that needs one; the git bridge |
| ~~O4~~ | **Closed in DRAFT 9: a person's folder IS a file bundle** (`PROPOSAL-APP-CONVENTION-FILES` Amendment 14, its Q10) | — |
| O5 | May a path segment contain `*`? `ENTITY-CORE-PROTOCOL` §1.4 reserves it for grant patterns and does not say whether a segment may carry it; git trees can | a core ruling; until then a producer reports such a name |
| O6 | Is NAR's executable flag the owner-execute bit, as git's is? Measured for git only | reading the NAR serializer's source, or a measurement |
| ~~O7~~ | Withdrawn in DRAFT 4's amendment: a machine's root file system is an engine's detail on the far side of the boundary (§1) | — |
| O8 | The requests that carry §5 between an application and its host. Each runner kind wires them differently | the app↔host contract's document |
| ~~O9~~ | **Moved to the build draft (§7)**: who signs a build that ran inside a sandboxed application | — |
| O10 | Who may write `app/file-bundle/held/`? A held binding that does not hash to its `{name_hex}` is detectable by any reader, so a wrong write misleads nobody who checks; a grant posture is still owed | the first deployment that holds bundles for another party |
| O11 | Should `EXTENSION-REVISION` check a type family's across-path rules at merge, so the merge itself reports §4's across-paths case as a conflict (as git does), instead of every party after it? | a second type family with rules across paths |
| O12 | **A subset of a version's paths.** A subdirectory handed to a run as a root is named re-rooted (`PROPOSAL-EXTENSION-PACKAGE` §3); a repository bundle of a subset (`PROPOSAL-APP-CONVENTION-REPOS` §4.2) keeps `tree:extract`'s keys. Which name a subset has, and what an arbitrary path subset (not one directory) is named | the first build handed a subdirectory of a repository, checked against that repository's bundle |
| O13 | **A redundant `directory` stays in the version.** Two versions with one name can differ under one delete: removing `d/g` leaves an empty folder in one and nothing in the other. Intended (a file system that kept the folder), or does the merging party drop the entry? | the first merge that leaves one, materialized after a later delete |
| O14 | **Holding a subtree a correspondence names.** Under `EXTENSION-TREE`'s hash-routed trie a subtree is not a node of its root's trie, so holding the root does not serve the subtree's name; and *"while it names"* has no end for a signed record. Does a subtree correspondence carry its root's name, or do subtrees get none? When does holding end? | the first bridge that holds what it imports |
| O15 | **When the post-merge check runs.** REVISION's merge has already transcribed and advanced `head` before the party that merged can check; a follower may already hold the version. May an ill-formed version be held and published as history, and what does the live tree hold after a refused name? | the first merge that produces an entry below a file, on a prefix someone follows |
| O16 | **A file system that cannot be probed** (read-only: an image, a mounted build output). The second row loses every flag of an extracted image; reporting *flag unknown* says so without guessing. Which? | the first production from a read-only mount |
| O17 | **Which held prefix a name is at.** A name alone does not say whether it is held under `held/entry/` or `held/tree/`, and neither a build record nor a correspondence says which, so a fetcher probes both. Acceptable, or does the reference carry the kind? | the first fetcher of a held bundle |

## §11 What changed

### DRAFT 9, amended 2026-12-11 (d) — a directory in one fetch

| finding | amendment |
|---|---|
| The first static walk of a repository measured one 16-file directory at 601 fetches once the repository held 4096 files (`PROPOSAL-APP-CONVENTION-REPOS` Q11). The cause is in this convention: a directory is inferred, the trie is hash-keyed, so listing one walks the bundle. A repository, a release payload and a build output all have it | **§2.4: a listing per directory**, derived from the bundle, named by hash, so it commits to the whole bundle's paths and shares every unchanged directory with the parent version. Hold-and-fetch; bound at `app/file-bundle/listing/{name_hex}`; never the authority, and a file presented as the bundle's is checked by one point lookup. The name's derivation is unchanged. T24–T27 |

### DRAFT 9, amended 2026-12-09 (c) — from meta's review of the chain

| finding | amendment |
|---|---|
| `ENTITY-CORE-PROTOCOL` §1.4 admits `.` and `..` as segments, which is right for entity paths. W5 deferred to it, so `a/../../x` was a well-formed bundle that materializes outside its root and cannot be raised to NAR or git. One producer already refused them, citing §1.4, which does not say so: two implementations disagreed (meta MA-08a-1) | **W5 refuses `.` and `..` at the bundle layer** (T23). The core is unchanged: a bundle is a file system's view of paths, and a file system resolves those two segments |
| The floor byte names the hash function and nothing else, and `EXTENSION-CONTENT` v3.9 changes both the blob shape and the chunker. One set of files would carry two names a reader cannot tell apart (MA-08a-2) | **the derivation is numbered; this document is derivation 1**; pre-v3.9 names are scratch (§2.2) |

### DRAFT 9, amended 2026-12-08 (b) — from the first two seats to build the name

| finding | amendment |
|---|---|
| §2's chunking MUST had no check, and a kept folder *"produces nothing"*, so nobody was bound to re-chunk: one folder was a bundle, unnameable, and exempt at once | **W6**; the MUST binds whoever writes a `file` entry, at the write; naming and holding refuse, raising and materializing report; the repair is a write and converges (T20, T21) |
| two leans to weigh: refuse, or name over each file's canonical chunking with the binding unchanged | **refuse**: a name over chunks nobody holds cannot be held or fetched (§2.1's note) |
| a mounted folder's bridge refuses links for containment, so T18's link leg could not be driven | **links are carried and never followed**; a host may decline to write one that leaves the root (§5, T22) |
| T9 and T17 cannot run in one process of an implementation whose home format is per process | T9 across two implementations; T17 leaves the fold (§9) |
| every blob hash changes at `EXTENSION-CONTENT` v3.9 | names are computed in that shape from the start (§9) |

### What DRAFT 9 changed (2026-12-08)

**One file entry for every file.** A review found the two file models inconsistent: the person's-files draft dropped the
executable flag as *a disk's observation* while keeping `modified_at` and `media_type` as *the writer's declarations*,
and the flag is the writer's declaration too. Two ways were weighed: one entry whose name ignores the declarations
inside it, or behaviour in the entry and declarations beside it. **The second is taken**: it removes a rule rather than
adding one, and it keeps the dedup invariant.

| change | why |
|---|---|
| **the convention is `APP-CONVENTION-FILE-BUNDLE`**; the stem and section numbers are kept | other proposals cite both |
| **§1: the criterion** — an entry carries exactly what a materialized file system must reproduce for the files to behave the same | one rule decides every attribute, for every keeping convention |
| **§1: a person's file carries the executable flag** — DRAFTs 3–8 reversed | the flag is the writer's statement; a host that cannot materialize it keeps it as it keeps a media type it cannot display |
| **§1: dedup is the third mechanism**; time and media type sit beside the binding, in the keeping convention's record | a writer's time inside the entry makes the same bytes one entity per writer |
| **entries renamed**: `app/file-bundle/file`, `app/file-bundle/link` (was `symlink`), `app/file-bundle/directory`; held prefix and handler at `app/file-bundle` | the word is the thing: a hashed file bundle, which the core already roots (`EXTENSION-TREE` §3.7.1) |
| §2.1: a bundle is a set of bindings; a keeping convention names the reserved names under its prefix that are not part of it | a person's folder holds its folder record beside its files |
| §2: a convention may pin a name form for its own prefix; a bundle placed there is renamed and reported as lowered | the person's files pin NFC; the seam is stated |
| §3: a bundle already kept as one is not produced again; the no-mode row is a source, no longer a person's folder | the person's folder now keeps entries |
| §4: a write that changes only `executable` is a write; a strategy passed on `pull` outranks this handler | one entry for every file |
| §7: the closed `app/` set gains `app/file-bundle`; every draft reads the new words | an app could claim that app-id |
| T2, T16 widened; **T18, T19** new; O4 closed | a person's folder is a bundle; identical files are one entity |

### DRAFT 8, amended 2026-12-04 (from the fifth review)

| finding | amendment |
|---|---|
| ⛔ **a version holding a redundant `directory` raised two entries named `d`** into git and NAR: the bridges raised a version's entries, and only the name dropped it | §2.2: a bundle as a whole is the bindings its name is computed over, for every raise, serialization, hand-off and materialization. T3b; the bridges cite it |
| T11e said the handler answers a pair R19 decides before dispatch; the T rows were out of order; §4 called the per-path merge configs a repository's (they are the peer's, REVISION §3.1.1) | T11e holds either way; T14–T17 in order; *the peer's* |
| six findings that would settle a builder's choice in prose before anyone has built it | O12–O17, each with the run that settles it |

### DRAFT 7 → DRAFT 8 (the layer, corrected)

**An L5 convention again**, under the `app/` owner segment: a data model, not something a peer runs, and L5 has its own
dependency structure, so the bridges and the repository and build conventions rest on it there (§1a). The Tier and
`SYSTEM-ARCHITECTURE` §13.2 justification removed, as they classify system extensions. §7: PACKAGE is the L5 build
convention; the git bridge rests on this convention.

### DRAFTs 5 → 7 (the third and fourth adversarial reviews)

**DRAFT 6** (12 breaks, 15 gaps, 15 nits across five drafts): imports emit deletion markers, or a file an imported commit
deleted comes back on merge (§4; R18); the W rules, checked by every party that uses a bundle, with §4's handler and the
across-paths check after every merge, because REVISION's field merge ignores types (R16, R17 filed); the name and the
held segment derive-to-meet, everything held in the home format (§2.2–§2.3); `held/entry/` and `held/tree/`, and the
empty bundle as the empty-root node; *lossless* defined by an empty report (§3.2); git's `40000`; a held name authorizes
nothing; the layer moved to L2.5, **reversed in DRAFT 8**. **DRAFT 7** (7 breaks, 19 gaps, 16 nits across six drafts):
§2.3 keys on the root's type (T14); the handler's three answers, *not applicable* for any pair it does not own (R16,
R19); the name drops a `directory` with bindings below it, so ordinary merges do not conflict where git does not (T3a,
T11d); the refusal is the report; which route works in which format (T17); the probe, the mode-keeping write and the
name report (T6, T8); holding covers a bundle named as a whole; the type says what `null` means; the git row of REVISION
§10.1 moves out with §10.2.

### DRAFTs 1 → 5

**DRAFT 1** bound the bare blob at a file's path, contradicting the disk bridge's record, and kept names un-normalized for
every tree. **DRAFT 2** kept the stored records and derived a name; the first adversarial review found that two outputs
differing in a mode or a link would share it, that an unstored name cannot be fetched, and that fetching by name alone
is the hash-to-bytes path the person's-files draft forbids. **DRAFT 3** kept the person's file as it was and gave
software trees their own entries. **DRAFT 4** (second review) removed deletion markers from the name, took a synced
device's flag from the parent tree, named single-file roots by their entry, pinned the floor format, took a link's target
as bytes, mapped git's empty tree, held a named tree at a prefix keyed by its name, and measured the owner-execute rule
for git. **DRAFT 5** settled the layer at L5 and the word *software tree* (*image* is an engine's word); §1 became two
models, each its domain's. **DRAFT 9 makes them one** (above).

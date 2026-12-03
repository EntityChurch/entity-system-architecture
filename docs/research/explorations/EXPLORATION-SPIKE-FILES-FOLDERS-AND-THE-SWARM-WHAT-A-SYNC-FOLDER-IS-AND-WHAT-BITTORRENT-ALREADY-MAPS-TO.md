# EXPLORATION (SPIKE) — files, folders and the swarm: what a sync folder is, and what BitTorrent already maps to

**Status:** SPIKE (2026-10-20). Questions, what exists, a hypothesis each, and the smallest prototypes.
**Nothing here is ruled.** It continues `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-…` §7 (files and
folders), which this document does not repeat.

**The scope.** A files-and-folders convention is mostly **vocabulary and management**: what a file record
is, what a folder is, what a *sync folder* and a *shared folder* are, and how they ride the content and
transfer machinery. The filesystem bridge (`DOMAIN-LOCAL-FILES`) is how real disks are reached. This
convention is how files are treated once they are in the tree. The bridge maps between the two.

---

## §0 The short version

1. **Four nouns cover it**: *file* (a record pointing at a blob), *folder* (a prefix, with an optional
   record), *sync folder* (a folder that several of a person's devices keep the same), and *shared folder*
   (a folder someone else may read). **Only the first is a new type.** The other three are a prefix plus
   things that already exist: subscription, revision, share.
2. **BitTorrent maps almost entirely onto what has landed**: torrent file ↔ blob manifest, piece ↔ chunk,
   web seed ↔ static publication, magnet link ↔ reference atom with hints. **Three parts do not map**: the
   tracker (a provisional proposal), the swarm (unaddressed), and **seeding**, which here is a decision, not
   a side effect (holding is not republishing).
3. **Fetching one file from many holders at once is the only real gap, and most of it is local policy, not
   specification.** Only what crosses between peers needs a spec: asking a holder *which pieces do you
   have*.

---

## §1 The four nouns

| noun | what it is | made of |
|---|---|---|
| **file** | a small record `{media_type, size, ? modified_at, content: blob-hash}`; **its name is its path** | new record type (lean, app exploration §7.3) + `EXTENSION-CONTENT` |
| **folder** | a prefix in the person's `files/` space; optionally a record at its own path for an empty folder, a display name, an icon, sort order | `EXTENSION-TREE` (a path may hold an entity and children) |
| **sync folder** | a folder that several devices of one person keep identical: each subscribes to the others' copy and pulls what changed; concurrent edits resolve last-arrival-wins, or through revision history when it matters | subscription + content closure; `DOMAIN-LOCAL-FILES` §5–§6 where a device mirrors to disk; `PROPOSAL-KEEPING-A-COPY-CURRENT` |
| **shared folder** | a folder with a share record over its prefix, granting a named audience read (or write) | `APP-CONVENTION-SHARE` (target `{prefix}`) |

**Two cautions the corpus already measured:**

- **Two of one person's devices are two writers**, so a sync folder is *shared* authority, not *owned*
  (register AT-73). A device must not use a modification time as a rollback floor; it needs a counter per
  sender and subject, and must say so when it has none (`PROPOSAL-KEEPING-A-COPY-CURRENT` §6.5.2b).
- **A replicated folder has stopped silently before**: 676 of 2,000 files arrived and the transfer ended
  with no error. The fix is a completeness check, not a faster pump (same proposal §8.1).

**Terminology to settle in the convention** (a glossary, so hosts stop re-deriving it): *file, folder,
sync folder, shared folder, import, export, keep a copy, offline copy, conflict*. **And the one word to
avoid for a person's data is *delete*.** Removing a binding unpublishes it; it does not erase copies others
hold (`APP-CONVENTION-FEED` §7.5).

### 1.1 The spike — one file record, two hosts

1. a browser host replaces its four private file types with one file record under `files/`;
2. a desktop host projects its disk mirror (the filesystem bridge) onto the same file records;
3. one sync folder between the two: a file saved by a browser app appears in the desktop's disk folder,
   and a file dropped on the disk appears in the browser's file manager.

**It answers:** does *name = path* survive real filenames (Unicode, length, case-insensitive disks)? Does the
bridge need its own record at all, or can it map? What is the minimum folder record?

---

## §2 What BitTorrent maps to

| BitTorrent | here | state |
|---|---|---|
| **torrent file** (piece hashes + metadata) | `system/content/blob` — the chunk list, **deliberately without a name or type** | landed |
| **info-hash** | the blob hash. **But a lookup keyed by the raw hash is a confirmation oracle** (anyone with the file can ask who has it), so the content-lookup study requires a *derived* key for any lookup service | landed / derived |
| **piece** (fixed size) | **chunk** (content-defined boundaries) — an edit to a file moves only the chunks it touches, so two versions share most chunks. Torrents cannot do this | landed |
| **file within a torrent** | a file record pointing at a blob; **a multi-file torrent is a folder** | this spike |
| **magnet link** | the reference atom's string form, with ordered `via` hints for where to look | landed |
| **web seed** | a static HTTP publication of the chunks. The CDN is not a special category: the same bytes, verified the same way | landed |
| **tracker** | the locator table: *who holds this namespace*, a registry backend plus a substitute delta | **provisional draft** |
| **DHT** | **ruled out** — universal reach and bare-hash answers are excluded by the locator proposal §8 | ruled out |
| **peer exchange** | holder hints in references; reconciling which namespaces a known peer serves, so *who has H* becomes a local query | explored |
| **have-set / bitfield** | Hash Tree Presence: a holder binds each hash it serves at `{namespace}/{hex}`, so *do you have this chunk* is one tree read; *which of these do you have* is a prefix fingerprint | landed (single probe) / explored (fingerprint op missing) |
| **swarm: many holders, rarest first, endgame** | **absent.** Transfer is from one peer in batches, with parallel requests to that same peer | **gap** |
| **seeding** | **republishing — a decision.** A peer that downloaded is not thereby a seeder (holding is not republishing). Seeding a blob is an explicit choice to serve it to the audience of a publication | derived |
| **choking / tit-for-tat** | none, and probably none: the trust model here is grants and audiences, not reciprocity | — |

### 2.1 Where the spec ends and policy begins

Fetching one large file from several holders has two halves:

- **What crosses between peers** — *which chunks do you hold?* and *give me these chunks* — needs a
  specification. The second exists. The first exists for a single chunk (one tree read) and is missing for a
  batch (the fingerprint operation the data-exchange specification lists as open).
- **What happens inside one peer** — which holder to ask for which chunk, how many at once, rarest first,
  when to retry elsewhere — **is local scheduling policy**. Every conformant choice interoperates, so it
  belongs in a guide, not a MUST. Two implementations with different schedulers fetch the same verified
  bytes.

**So "the BitTorrent layer" is not a new convention.** It is one missing operation (batch presence), one
provisional proposal (the locator table), one rule that already exists (seeding is a decision), and a guide.

### 2.2 The spike — one file, three holders

1. three peers hold one large blob (one publisher, two who chose to seed it);
2. a fourth fetches it with a simple scheduler: ask each holder for a chunk range, verify on arrival,
   reassign a range when a holder is slow or missing;
3. measure against single-holder transfer; then remove a holder mid-transfer.

**It answers:** is per-chunk presence enough, or does the batch operation pay for itself? What does a guide
need to say so that independent schedulers do not overload one holder?

---

## §3 Privacy comes from the grant table, and the swarm must keep it there

A content read is capability-gated twice — the handler, then the namespace — and under the namespace-scoped
topology (the production default; a MUST for any multi-party deployment) a read under a namespace returns a
blob only if it is bound there (`EXTENSION-CONTENT` §6.4.1–§6.4.2). **Knowing a hash grants nothing.** A
person's files are readable by exactly the parties granted a namespace their blobs are bound in. Sharing a
folder is granting its namespace, and the grant that reveals the hashes is the grant that delivers the bytes.

**The one thing the swarm must not do is widen that.** A holder that seeds a blob does so inside the
namespace it chose to serve, to the audience that namespace is granted to. A presence answer — *I hold
these chunks* — is given only to a caller who could fetch them anyway. **A lookup service keyed by the raw
hash would break this**, which is why the content-lookup study requires a derived key (§2).

## §4 What this does not establish

- *Name = path* is a lean, and Spike 1.1 tests it.
- No figure in §2 is measured here; the spike produces the first.
- Whether batch presence is an extension operation or a convention-level query is open. It is cross-peer, so
  it is not a guide.

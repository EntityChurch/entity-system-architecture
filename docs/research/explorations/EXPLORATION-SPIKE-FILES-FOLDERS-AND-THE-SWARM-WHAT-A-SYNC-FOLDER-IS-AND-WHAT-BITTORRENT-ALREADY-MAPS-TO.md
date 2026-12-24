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

---

## §5 Revisited 2026-12-08: the file bundle and the swarm are one object graph

**The question asked:** with the file bundle as the one file model, can the same files be deduplicated and shared by
many holders on top of `EXTENSION-CONTENT` without an adapter? **Yes, inside this system, and the binding is
structural rather than a layer**: a bundle's closure *is* what a swarm moves. An adapter is needed only to reach
BitTorrent itself (§5.4).

### 5.1 The mapping, now that a folder is a bundle

| BitTorrent v2 (BEP 52) | here | what is stronger here |
|---|---|---|
| piece | chunk, content-defined | **an edit moves only the chunks it touches**, so two versions of a file share most chunks; pieces cannot |
| a file's `pieces root` (per-file Merkle root) | the file's blob hash | the same idea: per-file identity, so two torrents holding one file share it. **Here any two bundles holding one file share it**, and any two files sharing a run of bytes share those chunks |
| info-hash v2 | the bundle name (`APP-CONVENTION-FILE-BUNDLE` §2.2): a trie root over entries, floor hashes all the way down | it carries the executable flag, links and empty directories (BEP 52's file tree carries none of them) |
| multi-file torrent | a file bundle: a person's folder, a repository version, a build output, an app payload | one model for all four, so a build output kept in a folder and the same output in a release are one closure |

**This holds only if every producer chunks identically.** That is now proposed for all content, not only bundles
(`PROPOSAL-ONE-CHUNKER-FOR-ALL-CONTENT-SO-THE-SAME-BYTES-ARE-ONE-BLOB-WHOEVER-WROTE-THEM`), and a bundle naming a blob
made otherwise is refused where it is named (file bundle W6). Without both, a video kept in a folder and the same video
served by a media handler are two chunk sets, and no holder of one can serve the other.

### 5.2 The four conditions, and where each stands

| # | condition | where it stands |
|---|---|---|
| 1 | **one chunker** for all content | proposed (above); every reference implementation already produces it; **no check compares two implementations' boundaries** — the one-chunker proposal §4 names the rows |
| 2 | **the blob carries its chunk sizes**, so a fetcher assigns byte ranges to holders, a player seeks, and a virtual machine's disk image is read lazily | `PROPOSAL-THE-BLOB-CARRIES-ITS-CHUNK-SIZES-…` R1, one cutover with condition 1. *A swarm can fetch whole chunks without it; ranges, seeking and progress need it* |
| 3 | **one hash format per swarm** | a chunk is fetched by its hash in the holder's home format. The bundle name is computed in the floor format by everyone, so it identifies a bundle across formats, **but its bytes are fetched among holders of one format** (`APP-CONVENTION-FILE-BUNDLE` §2.3). A peer at another home format is in another swarm for the same files |
| 4 | **one name for one set of files** | the file bundle's W1–W6 and T1/T19/T20; the trie key routed by its own bytes (`PROPOSAL-A-TRIE-KEY-IS-ROUTED-BY-ITS-OWN-BYTES-AND-NO-PEER-NORMALIZES-IT`), without which one tree has two roots |

### 5.3 What crosses between peers, and what does not

- **Give me these chunks** — landed (`system/content:get`, a handler's `get-request`).
- **Do you hold this chunk** — one read under Hash Tree Presence (`EXTENSION-CONTENT` §6.4.2). **Which of these do you
  hold** — a snapshot of the presence prefix (`EXTENSION-TREE` §3.2 takes a prefix). Whether that is cheap enough for a
  scheduler is what spike §2.2 measures.
- **Who holds it** — for a person's folder, a share or a group, **the holders are already known: the members**, so no
  tracker is needed. For a release, the publisher's declared sources (`EXTENSION-SUBSTITUTE`) and whoever chose to
  republish. **A lookup by bare hash for a stranger stays out** (§2: a confirmation oracle); the locator's derived key is
  still unspecified.
- **Seeding** — a decision, as §2 says: *what a device keeps current* plus *the audience it serves it to*. These are
  **two declarations, not one record** (data exchange §20-6, ruled the same day): the keep record holds the first,
  and a grant on the namespace the copy is bound in holds the second, each withdrawn without the other.
- **Which holder to ask for which chunk** — local policy, a guide, never a MUST (§2.1).

**So the swarm needs no new extension.** It needs conditions 1–4, the measurement in spike §2.2, and a guide.

### 5.4 BitTorrent itself: an adapter, and a clean one

Joining real BitTorrent swarms needs a bridge, as git and Nix do. The pieces are fixed-size powers of two aligned to
each file, and a chunk's hash is its entity hash, not a hash of its bytes, so no chunk is a piece. **But BEP 52's
per-file `pieces root` is a SHA-256 Merkle tree over 16 KiB blocks of the file's bytes alone, independent of the piece
length**, so a correspondence between a blob and a `pieces root` is recomputable by anyone holding the bytes. Raising a
bundle to a v2 torrent is lossless only for a bundle with no executable flag, no link and no empty directory: BEP 52's
file tree carries none of them, and BEP 47's link targets are relative to the torrent root, where a bundle's are bytes
as written. **Nothing in this system needs the bridge; it is a candidate in the bridge family**, to be written when a
use names it.

### 5.5 The order

1. the chunker check set (the one-chunker proposal §4) — the base of all dedup, and unmeasured;
2. the bundle-name fixtures (the file bundle §9), in the v3.9 blob shape;
3. spike §2.2, one file and three holders, with a holder removed mid-transfer.

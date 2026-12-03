# EXPLORATION — the person's files and apps as one system: one sync road, three app kinds, and the seams to get right

> **Superseded as the tier's map (2026-11-10)** by `PROPOSAL-GUIDE-APPLICATION-COMPOSITION`, which maps every scenario to the
> parts it rests on. Three things here are corrected there: §3's layer table (it omitted the parts a host builds on, and
> its "SDK" row is the app SDK only); §4.1's road, which omits `fetch-entities`; and S8, which is files into and out of
> an app of any kind, a machine being one kind. The scenarios, the words (§2) and the seams (§10) stand.

**Status:** EXPLORATION (2026-11-09). Living, refined in place. **Nothing here is ruled.** Rows marked
**DERIVED** are argued from the invariants and from landed text and await a proposal. Rows marked **OPEN**
are named so they are not lost.

**What this is.** The top-level map of the application tier, as one system a person uses. It does not replace the
studies it rests on; it says how they fit and where the seams are:

- `EXPLORATION-THE-APP-AS-A-TRANSFERABLE-UNIT-ONE-ENVELOPE-PER-PAYLOAD-PROFILE-AND-THE-THREE-THINGS-AN-APP-ASKS-FOR`
  — the app envelope, distribution, requests, and files from the app's side;
- `EXPLORATION-L5-APP-HOSTING-UNIFICATION` — the three axes: payload, isolation, boundary contract;
- `EXPLORATION-GENERIC-HOST-AND-DESCRIPTOR` and `EXPLORATION-BRIDGE-HOST-AND-ANY-NATIVE-COMPUTE` — a host that
  mounts any program, and how it reaches the world;
- `EXPLORATION-MACHINE-BOUNDARY-AND-FULL-STACK-TRAJECTORY` — how little substrate a peer needs;
- `EXPLORATION-SPIKE-FILES-FOLDERS-AND-THE-SWARM-WHAT-A-SYNC-FOLDER-IS-AND-WHAT-BITTORRENT-ALREADY-MAPS-TO`;
- `EXPLORATION-SPIKE-REPO-BUILD-ENVIRONMENT-SOURCE-TO-ARTIFACT-TO-RUNNING-MACHINE-AND-THE-VM-THAT-IS-ALREADY-A-TREE`.

**And the drafts it would feed:**

- `PROPOSAL-APP-CONVENTION-APPLICATION` (the app wrapper);
- `PROPOSAL-APP-CONVENTION-FILES` (the person's files);
- the `DOMAIN-LOCAL-FILES` and `EXTENSION-CONTENT` revisions in progress;
- `PROPOSAL-GUIDE-PUTTING-AN-EXTENSION-IN-FRONT-OF-A-PERSON`.

**Method.** §8 draws on a survey of how existing systems treat a person's files, an app's own data, isolation and sync:
the XDG base directories, Flatpak and its portals, the macOS and iOS sandboxes, Android's storage access framework,
Windows' known folders, the browser's file-system and private-storage APIs, Google Drive, Dropbox, iCloud, Syncthing
and Nextcloud. The survey was made while building a deployed suite of more than fifty web apps against a host that
gives them the person's files. Everything else is read from this corpus and derived from the five load-bearing
invariants: `tree = path → hash`, content dedup, the universal address space with local-view authority, absolute
paths, and the two HTTP mechanisms.

---

## §0 The short version

1. **The tier is a peer-to-peer upgrade of a familiar thing**: files, folders, and apps that open them. A person
   connects their machines however they like, keeps a folder the same on all of them, runs apps from the files in it,
   edits on one machine and continues on another, and takes apps from other people's peers. **Nothing in that list
   needs a new core mechanism.** It needs the right composition of what has landed, and a small number of seams
   pinned so that independent hosts and apps agree.
2. **The tier has two families, on one substrate.** *Files-and-apps* is the person's files and the apps that open
   them. *Data-model apps* are sites, feeds, chat, shares and references, which publish and follow typed entities
   directly. Both are content in the tree, moved by the same machinery. This document is about the first family and
   says where it meets the second (§9).
3. **One sync road** (DERIVED). A folder kept the same across a person's peers is a **prefix whose version DAG each
   peer follows** (`EXTENSION-REVISION` §6.3). Edits, history, conflicts and deletes are one mechanism: a delete is a
   canonical deletion marker in a version, applied as an unbind. A content-only mirror (`fetch-diff` then
   `tree:merge`) is additive by text, so it **cannot** be a sync folder's road. **The one open design question on the
   road** is a prefix that is both auto-versioned by local writes and following another peer's DAG (§4.4).
4. **The person's files ride the content network for free.** A file record points at a chunked, content-addressed
   blob, so identical files dedup and any holder can serve any chunk. Fetching one file from several holders at once
   is the remaining gap, and most of it is local policy (§5).
5. **An app never learns the entity system** (DERIVED). It sees **handles, relative paths, versions and refusals**,
   never a tree path, a peer, a namespace or a hash. **Everything the system adds** — sync, dedup, history,
   capability-checked access, chunked transfer — **reaches the app through the host as ordinary file operations.**
   That includes "show me an earlier version of this file" (§6.3).
6. **An app's access to files is a grant the person made, and should be a capability the host holds** (DERIVED, §6).
   A grant is declared by the app, given by the person's act, held and enforced by the host, keyed by the app's full
   identity, listable and revocable. Mapping each grant onto the capability model — rather than a host's private
   table — is the seam that lets two hosts, or a host and its SDK, agree on what an app may do.
7. **Three kinds of app, one envelope** (§7): a **web document** (running today), an **entity-native program** (a
   compute program the generic host mounts), and a **machine** (a virtual machine with a guest system and its apps).
   **The VM is the portability seam for everything that is not entity-native:** the host carries an engine for its own
   platform, and the app carries a guest built for a generic machine, so an app is never built per operating system and
   instruction set.
8. **Words are a seam too** (§2). The same word means different things in different documents: *workspace* has three
   meanings, *mount* four, *host* four, *device* five. One word per thing, defined once, is part of getting the seams
   right.

---

## §1 What a person does — the scenarios that must work

The tier is judged by these, end to end, across two independent hosts:

| # | the person | what it exercises |
|---|---|---|
| S1 | connects two of their machines, any transport — browser to browser, native to native, mixed | identity (agents of one person), transport |
| S2 | makes a folder and keeps it the same on both | the files record, the sync road (§4) |
| S3 | edits a file on one machine, saves, opens it on the other and continues | sync + an app's save through the host (§6) |
| S4 | deletes a file on one; it is gone on the other, and recoverable from history | deletion markers, retention (§4.3) |
| S5 | asks an app "what did this file look like yesterday?" | history through the host (§6.3) |
| S6 | edits the same file on both while apart; both edits survive the meeting | conflict policy (§4.3) |
| S7 | browses another person's apps, takes one, runs it on files in the synced folder | app envelope, adoption, grants |
| S8 | moves files into and out of a virtual machine, and links a folder to it | the machine kind (§7.3), grants |
| S9 | shares a folder with another person, read-only | share as attachment, grants (§4.5) |
| S10 | fetches a large file a dozen peers hold, quickly | chunked content, multi-holder fetch (§5) |
| S11 | uses a disk folder as a synced folder on a desktop | the disk bridge as the edge (§3) |

**A scenario is not done until two independent hosts run it against each other.** Each one crosses a peer boundary,
which is where a local reading silently collapses distinctions that spring apart.

---

## §2 Words — one per thing

The corpus has grown words faster than it has retired them. A host developer, an app author and a person each meet
the tier through different words, and a collision costs each of them differently. **This table is the proposed single
meaning;** each row's home is where the definition would live.

| word | one meaning | not to be confused with | home |
|---|---|---|---|
| **peer** | a running participant with its own key | — | core |
| **agent** | one of a person's peers, certified by their identity | — | `EXTENSION-IDENTITY` |
| **device** (person-facing) | a person's word for one of their agents — *my laptop* | `system/device` host facts; the "device archetype"; *this device* (below) | presentation; FILES Terms |
| **this device** | the real disk of the machine in front of the person, and nothing else | the person's files that happen to be stored here | FILES Terms (OPEN: add) |
| **host** | the program that frames and runs apps and mediates their access | the generic compute host (below); the machine underneath (*substrate*); the `host/` namespace | APPLICATION Terms |
| **generic host** | the descriptor-driven runner of compute programs | an app host | compute-program draft |
| **the person's files** | the files and folders a person keeps, under `files/` | an app's own data | FILES F-1 |
| **place** | what a picker or Files window shows as one location; a lens, not a folder | a folder | FILES §3 |
| **folder** | a prefix under `files/`, with an optional label record | a disk directory | FILES F-1 |
| **file** | a small record naming a content blob, at a path whose last segment is its name | the blob | FILES F-2 |
| **attachment** | something bound to a folder's prefix: a disk mount, a share, an app slot, history, a publication | — | FILES §0 / F-7 |
| **disk mount** | a folder bound to a directory on a disk, through the disk bridge | an app slot; the generic host's `mount(descriptor)` | FILES Terms |
| **app slot** | a standing folder grant an app names in advance (`mounts` in the manifest) | a disk mount | APPLICATION §6.2 |
| **grant** | what one app identity may read or write of the person's files, held by the host | a capability (§6 asks whether they should be one) | APPLICATION §6 |
| **handle** | the opaque name a host gives an app for a granted file or folder | a path | host↔app contract (OPEN) |
| **app state** | an app's small snapshot, its saves, held by the host | the person's files | APPLICATION R12 |
| **workspace** | an app's own bulk storage, **outside** the entity system, evictable or kept | in-tree per-app UI state (rename it); a disk directory | APPLICATION R17 |
| **draft** | an app's unnamed work, kept as its own until the person first saves it | a version | presentation |
| **version** | one state of a prefix in its DAG | a release of an app | `EXTENSION-REVISION` |
| **release** | one version of one app | a version | APPLICATION §2.1 |

**Two collisions need a decision, not just a definition** (OPEN):

- **workspace** is used for in-tree per-app state in two guides, and for out-of-system storage in the app wrapper. The
  wrapper's sense is the one a person needs to be true: *this does not follow you to another device*. The guides'
  sense wants another name.
- **mount** has four senses. Keep it for the disk binding only, and let the others say *slot*, *descriptor load* and
  *subtree*.

**Words a person sees are the host's, never the app's.** The host tells the app its word for the place (*Files*, *My
files*, *Browser files*), and every app uses it. The research in §8 is unanimous on one point that matters here: the
place gets a proper noun, the local disk gets a demonstrative (*This PC*, *On My iPhone*), and *online-only* is false
on a peer-to-peer system, where the honest phrase is *on your other devices*.

---

## §3 The layers, and what each must not know

| layer | owns | must NOT know |
|---|---|---|
| **0 machine** | disk, OS, hardware | anything above |
| **1 disk bridge** (`DOMAIN-LOCAL-FILES`) | mapping a disk directory to a prefix; watching; writing back; the edge of the person's files | apps; which folder is synced where |
| **2 entity system** (tree, content, revision, identity, capabilities, subscription) | bytes, paths, versions, who may do what, moving things between peers | files as a person thinks of them; apps |
| **3 conventions** (files, app wrapper, share, feed, site, chat) | the record shapes two independent hosts must agree on | any one host's interface |
| **4 host** | enforcement, consent, the picker, the Files window, the app manager, which app kinds it runs | an app's formats |
| **5 host↔app contract** | the messages an app and a host exchange: offer, pick, read, write, watch, versions, refusals | tree paths, peers, hashes |
| **6 SDK** | helping an app speak layer 5 well: file menus, save flows, linked documents | the entity system |
| **7 apps** | their formats | where anything is |

**Three facts the layers rest on, each found more than once from opposite directions:**

- **The vocabulary needs no disk.** The file and folder types compile and run with no file system underneath, in two
  languages and from two directions.
- **A browser is a replica, never a bridge.** No browser engine reports changes to a directory it was given, and a
  sandboxed frame cannot hold private storage. So in a browser, the host keeps everything and the disk is reached by
  import and export.
- **A place is a lens, not a folder.** A folder is a record in the tree; what a disk contributes is a source of rows.

**Layer 5 is the seam with the most traffic and the least text.** The app wrapper declares *what* an app asks for; the
messages by which a web document actually asks are not yet in any convention. A deployed host contract written from
running code and checked by a conformance app is the best evidence available for that text (§10, step 3).

---

## §4 One sync road

### 4.1 A sync folder is a followed prefix

**DERIVED.** A folder the person keeps the same on several of their agents is a prefix under `files/` whose version
DAG each agent follows from the others, using `EXTENSION-REVISION` §6.3's composition: a subscription on the other
peer's head, then `revision/fetch`, then `revision/merge` into the local DAG. That road brings with it:

- **convergence** — content-addressed versions; the same head hash means the same files;
- **history** — every version is kept within the configured retention;
- **conflict handling** — `revision/merge`'s strategies, with `deletion_resolution` for deletes;
- **deletes** — canonical deletion markers (S4);
- **dedup and chunked transfer** — the content store underneath.

**Nothing is a new mechanism.** A sync folder is a configuration of a prefix, and it differs from a folder that is
not synced by **which peers it follows**, never by a different record type.

### 4.2 Why not a content mirror

`revision/fetch-diff` followed by `tree:merge` is a recipe that copies another peer's current files into a prefix. It
is cheap and useful for a read-only mirror. **It is not a sync road:** `EXTENSION-TREE` §5.4 says merge is additive,
so a file deleted on one side stays on the other. It also produces no shared history: the follower's DAG, if it has
one, is re-derived from its own writes rather than shared.

**Nor a disk-level copy.** Copying what a disk bridge ingested, peer to peer, couples sync to whether a disk is
attached. It breaks the moment the same folder lives in a browser on one side, and it carries each file twice (the
bridge's record and the person's file).

### 4.3 Deletes and conflicts are already specified

- **A delete is a binding.** A version's trie binds the path to the canonical deletion marker; *mere absence is not
  deletion*. When a merge applies the marker to the live tree, it becomes an unbind, so markers never appear in the
  live index.
- **Delete against edit** is `deletion_resolution`. The default is `preserve-on-conflict` (the edit survives).
  `deletion-wins` is for revocation-like folders.
- **Recoverable** is retention. A deleted file is in every retained version before the delete. A kept version keeps
  every byte it names, transitively — the rule the REVISION 3.17 draft states (its H-1).
- **Edit against edit** is the merge strategy. Keeping both edits as two files, the behavior people expect from file
  sync, is a strategy a host may configure. **OPEN:** whether *keep both* should be the files convention's default.

### 4.4 The one open question on the road (OPEN, the crux)

A sync folder is written by the person's apps on this agent **and** follows the DAG of their other agents. So the same
prefix is **auto-versioned by local writes and fed by remote merges at once.** The current text treats the two modes
separately. The questions, which the REVISION 3.17 draft has open:

- does a local write landing during a merge make one version or two;
- does an auto-versioned write on a prefix that is mid-follow fork the DAG, and is the fork merged on the next round;
- does *same head hash ⇒ converged* hold when both sides auto-version and follow.

**This is the question every scenario from S2 to S6 depends on.** It is small in text and large in consequence, and it
should be settled by two hosts running S3 and S6 against each other before it is worded.

### 4.5 Sharing is the same road, with someone else's grant

**A shared folder is a followed prefix where the follower is another person's peer.** That peer holds a read grant on
the prefix (and a write grant for two-way sharing). The share record names the folder by its prefix; the grant is
what gives access. A received share becomes the receiver's own new folder, **not** an entry inside some *Shared*
place. That is the files draft's F-7, and it keeps *mine* and *given to me* distinguishable by where they live.

---

## §5 The person's files on the content network

| BitTorrent | here | state |
|---|---|---|
| torrent file | blob manifest (the chunk list) | landed |
| piece | chunk (content-defined, deduplicated) | landed |
| info-hash | the blob's content hash | landed |
| web seed | a static publication of the same bytes | landed |
| magnet link | a reference atom with hints | landed |
| tracker | a locator table | provisional |
| have-set | a presence probe (one hash at a time); a batch fingerprint is missing | partial |
| swarm (fetch from many) | **not specified** | gap |
| seeding | **a decision**: holding is not republishing | DERIVED |

**DERIVED:**

- **A file's bytes travel the same way whether the file is synced, shared, published or attached to an app.** The file
  record names a blob, and the blob is chunks any holder may serve if its grants allow. So the person's files *are*
  content-network content, with no export step.
- **Privacy comes from the grant table, and a swarm must keep it there.** A peer that holds a chunk of a file shared
  with it does not thereby answer strangers who ask for that chunk. Whether it answers is its grant table's decision,
  never a side effect of holding.
- **What crosses peers and needs text** is small: asking a holder *which of these chunks do you have* in one round
  trip, and a ranged read of a chunk. **Which holder to ask for which chunk** is scheduling, a host's policy, guide
  material.
- **Seeking inside a large file** needs a reader to know where each chunk starts without fetching all of them. The
  CONTENT draft that carries chunk sizes on the blob does that. It changes every blob hash once, so it is taken once,
  at a fold.

---

## §6 How an app reaches the person's files — and why it should be the capability model

### 6.1 What an app sees

An app asks for access in its manifest. The person opens a door, and the host answers with handles. **The doors:**

- **Open with** — the person chooses the app for a file in the host's Files window;
- **a pick** — the host's picker, from inside the app;
- **an app slot** — a standing folder the app named in advance;
- **save, save as and export** — from the app to the person's files.

**What the app sees:** a handle, paths relative to it, file contents (ranged), listings, a watch, a version string per
file, and a closed set of refusals. **Nothing it sees names a peer, a tree path or a hash.** Every write carries the
version it expects to replace, so two windows, or two agents, cannot silently overwrite each other.

### 6.2 What a grant is

- **Declared** by the app (nothing is ambient), **made** by the person's act, **held and enforced** by the host.
- **Keyed by the app's full identity**, `{publisher, id}`, never the id alone, so a second publisher's app of the same
  name gets nothing.
- **Listable and revocable**, beside the app's slots.
- **For one use, or kept.** A pick made for one use ends with it. A pick may be **kept** across runs if the app
  declared that it keeps picks and the person was told at the pick. Without that, a document app forgets its file at
  every start; with all four conditions, nothing a per-use rule protects is lost.
- **Not widened by an update** (APPLICATION R6), and **not carried to another app identity** except by the person's
  hand (R18).

### 6.3 The entity system shows through as ordinary file operations

**DERIVED.** Every property the system adds reaches the app as something an app already understands:

| the system gives | the app sees |
|---|---|
| sync across agents | the file changed (a watch event), and its version moved |
| history (REVISION) | a list of earlier versions of a file, and a read of one — **OPEN: a `versions` verb in layer 5** |
| deletes (markers) | the file is gone, and *restore* is a host affordance |
| conflict (merge) | the save's expected version did not match; the host has kept both, or asks |
| dedup | nothing: saving an unchanged file is not a write |
| chunked, multi-holder transfer | a ranged read that is fast |
| capability checks | a refusal with a reason, never a silence |

**So an app gains history, sync and dedup without learning any of it.** This is the strongest argument for keeping
layer 5 free of entity-system words: an app written against it runs unchanged on a host with no entity system at all,
and gains everything on one that has it.

### 6.4 Grants as capabilities (DERIVED; the seam to get right)

Today the app wrapper says a slot's grant **may** be a disk-bridge grant entry, and otherwise each host keeps grants
its own way. That leaves the most security-relevant state in the tier as a private table in each host. **The direction:**

- **A grant is a capability over the granted prefix**, with the operations the mode allows, held by the host for the
  app identity. For an app that is itself a peer (an entity-peer or a machine with its own key), it is an ordinary
  grant to that key.
- **Revocation is capability revocation**, so *take back* has one meaning across hosts and agents.
- **A grant made on one agent can follow the person to their other agents** if the person wants it to, because a
  capability is an entity, unlike a row in a host table. **OPEN:** whether grants should follow.
- **An SDK that runs apps in its own contexts** issues the same capabilities and does not simulate them.

What this does not settle: the attenuation shape for a handle-relative grant, and whether the host or the app peer
holds the key. Those are a proposal's.

---

## §7 Three kinds of app, one envelope

The app wrapper is one envelope — identity, presentation, payload, datasets, requests, `requires` — around a payload
whose **kind** says what can run it. A host that cannot run a kind can still hold, show and pass on the app.

| kind | payload | runs on | reaches the person's files by | state |
|---|---|---|---|---|
| **web document** | HTML, scripts, a file set | any host with a web engine | layer 5 messages (§6) | deployed (more than fifty apps), the convention in draft |
| **entity-native program** | descriptor + step IR + state (a compute program) | the generic host, any runtime | ports bound by `(role, shape)`; files as a port | draft (compute-program proposal) |
| **machine** | an engine + a guest image + a machine description | any host with that engine | a file panel over the guest's own wire (9p, a shared disk); linked folders as kept grants | deployed in the browser (several guest systems), no convention |

### 7.1 Web documents

The kind running today. A host gives it a sandboxed frame with an opaque origin, a policy built from what it declared,
and layer 5. **The host↔app contract is the first piece of layer 5 to write down** (§10).

### 7.2 Entity-native programs

A program *is* entities: descriptor, step, state. The generic host mounts any of them with no per-program code, binding
ports to drivers by role and shape. Moving it between peers is moving entities. **This is the long-run native kind:**
architecture-neutral by construction, because the compute IR is the portable form, and a host that compiles it does so
for its own machine.

### 7.3 Machines — the VM is the portability seam (DERIVED)

**The problem a VM solves:** a native binary is built per operating system and instruction set. One app becomes a
matrix of builds, and every host must pick the right cell.

**The seam:**

- **The host carries the engine.** An emulator or hypervisor is built for the host's own platform, once per platform,
  as part of the host. It runs in a browser (an emulator compiled to WebAssembly) or natively (a hypervisor).
- **The app carries the guest.** A guest system and its programs are built for a generic machine — one instruction
  set chosen for portability — and are the same bytes on every host.
- **The machine description is data.** Engine, memory, disks (each a tree of content-named files fetched lazily), how
  files move in and out, what is saved, what *ready* means. It is the one thing the host reads.
- **Slower is acceptable; running everywhere is the requirement.** Where a host can run the guest natively, it may. The
  app does not change.

**What the deployed machines already show:**

- **A disk image is already a tree.** Booting a large image reads a small fraction of it, fetched on demand by content
  hash, which is the content network's model exactly.
- **Persist the intent, not the bytes.** A machine's package list is a few bytes; a snapshot of the same machine is
  tens of megabytes and is invalidated by the next release of the engine. Saving what to rebuild is portable; saving
  memory is not.
- **A guest's own home stays in the machine.** Mapping a guest's home directory onto the person's files is the clutter
  every platform warns against. Files move out by the person's act, and a linked folder is a kept grant (§6.2).

**Where it meets the corpus:** the build spike's *environment* noun (a content-addressed machine description plus a
state blob), the machine-boundary study's ISAs as typed entities, and the bridge host's determinism boundary. The
engine is a host import on the far side of that boundary. **OPEN:** whether a machine is its own payload kind or a
web document carrying an engine; whether the machine description is a convention; which generic instruction set.

---

## §8 What existing systems teach — and what we take

| system | what it does | what we take |
|---|---|---|
| **XDG base directories** | splits an app's data into config, state, data and cache | an app's **saves** (config + state), **kept workspace** (data), **evictable workspace** (cache); the person's files are none of them |
| **Flatpak + portals** | a per-app home; the person's files only through a portal picker; grants listable and revocable | the closest model: **the picker is the door**, grants are listable, and directory grants are worth the complexity |
| **macOS / iOS sandbox** | per-app containers; security-scoped bookmarks keep a pick across launches | **a kept pick** is a known, safe pattern when the person sees it |
| **Android SAF** | persisted grants, capped, lost when a file moves | **a handle must survive a move**, and a lost grant is a refusal with a reason |
| **Windows known folders** | seeded Documents, Pictures, Music | **seed nothing**: people make their own folders and find things by kind and search |
| **browser FS Access / OPFS** | a picker that works in a frame; private storage that does not | in a browser **the host keeps everything**; a ranged read of a picked file is cheap |
| **Google Drive / Dropbox / iCloud** | one place, location badges, *online-only* | **badges for where a file is**; *online-only* becomes *on your other devices* |
| **Syncthing** | folder × device grid, no server | **the closest sync model**: a folder is shared with devices, and each device decides |
| **Office / macOS untitled** | unsaved work is private until named | **drafts** stay the app's until the first save |
| **file(1), shared-mime-info, UTIs** | type by extension, then content | **extension first; content-based detection is shown, never applied silently** |

**Six principles that hold across all of them, and that the conventions should state:**

1. *An app understands formats; the host owns files.*
2. *Nothing is ambient*; a file crosses only through a door the person opened.
3. *Pay the cost when something becomes the person's*, not on every byte an app touches. Reads never pay it.
4. *Refusal is an answer, never silence.*
5. *The host names things; apps never do.*
6. *An app's own data never becomes the person's files by accident.*

---

## §9 The other family — data-model apps

Sites, feeds, chat, shares and references are **conventions over typed entities**: a feed is items a reader follows, a
site is a published subtree, a chat room is a growing set of messages. They have no *file* and no *Save*. They are
peer-to-peer from the start rather than an upgrade of a desktop model.

**Where the two families meet:**

- **A file can be published** (a site or feed entry naming a blob), and **a published thing can be saved as a file**.
  Both are a person's act across the boundary, never automatic.
- **The same content network carries both.** A video in a feed and a video in a synced folder are the same chunks.
- **An app may be both.** A chat app keeps its rooms as data-model entities and lets the person save an attachment to
  their files.
- **Streams are chunks** in both: a growing set of content blobs, the shape the chat convention already uses.

**DERIVED:** neither family should define a mechanism the other cannot reuse. That is the test for any new record type
in either.

---

## §10 The seams, in the order to get them right

| # | seam | why now | lands as |
|---|---|---|---|
| 1 | **the sync road**: a sync folder is a DAG-followed prefix; the mirror recipe is not sync | every scenario S2–S6 rests on it; it is wording plus a choice, no mechanism | files convention, next draft |
| 2 | **auto-version and follow on one prefix** (§4.4) | the one open design question on the road | REVISION 3.17 draft, after two hosts run S3/S6 |
| 3 | **the host↔app contract** (layer 5): offer, handles, pick, read, write with expected version, watch, refusals, *Open with* | the seam with the most traffic and no convention; deployed evidence exists | a web-document binding of the app wrapper |
| 4 | **grants**: keyed by full identity, kept or per-use, listable, revocable | security-relevant; hosts are building it now | app wrapper, next draft |
| 5 | **grants as capabilities** (§6.4) | decides whether grants are portable across hosts and agents | a proposal, after 4 |
| 6 | **versions through layer 5** (§6.3) | the payoff that makes the system visible to apps | contract, after 3 |
| 7 | **words** (§2) | every later document inherits them | files convention Terms; guide corrections |
| 8 | **multi-holder fetch**: a batch have-probe and a ranged chunk read | S10; the rest is policy | CONTENT, with the chunk-sizes fold |
| 9 | **the machine kind** (§7.3) | deployed without a convention | an exploration, then a draft |
| 10 | **an L5 guide** — the person's files and apps, from the top | the tier is now coherent enough to teach | `guides/`, built from this document once 1–4 hold |

---

## §11 Toward the guide

The guide this document is meant to become, written for someone building a host or an app who has never seen the
corpus. A proposed outline:

1. **What a person gets** — the scenarios of §1, in their words.
2. **The two families** — files-and-apps, data-model apps (§9).
3. **Words** (§2).
4. **The layers** (§3), and which document owns each.
5. **Files and folders** — records, folders, attachments.
6. **Keeping a folder the same** — the sync road, deletes, conflicts, history (§4).
7. **On the content network** — chunks, dedup, holders (§5).
8. **Apps** — the envelope, the three kinds, distribution (§7).
9. **An app and the person's files** — doors, grants, handles, what the app sees (§6).
10. **Building a host** — enforcement, consent, the picker, the Files window, what to put in front of a person (the
    surfaces guide skeleton).
11. **Building an app** — formats only; the contract; testing against a conformance app.
12. **Checking** — the scenarios as cross-host checks.

---

## §12 What this does not establish

- **No rule.** Every DERIVED row awaits its proposal; every OPEN row is a question.
- **No record shapes, message names or field names.** The drafts own those.
- **Not that the scenarios work.** It says what they rest on. They work when two independent hosts run them against
  each other.
- **No choice of guest instruction set, engine, or machine description format.**
- **Nothing about identity's own open questions.** It assumes a person's agents can be recognized as theirs, which
  identity provides and which is still being exercised across implementations.
